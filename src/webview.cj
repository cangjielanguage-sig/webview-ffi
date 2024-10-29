// https://gitcode.com/service/webview-sdk
package webview_sdk

import net.http.*
import std.time.*
import std.sync.*
import std.fs.*

foreign func malloc(size: UIntNative): CPointer<Unit>

foreign func free(ptr: CPointer<Unit>): Unit

var webview_id: UInt32 = 0

public class webview {
    var wid: UInt32 = 0

    var w: CPointer<Unit> = CPointer<Unit>();
    var debug: Int = 0

    var title: String
    var width: Int
    var height: Int

    var hint: Int = 0

    public init(title: String, width: Int, height: Int, debug: Bool) {
        webview_id++
        this.wid = webview_id

        this.title = title
        this.width = width
        this.height = height
        if (debug) {
            this.debug = 1
        }
        this.create();
    }

    //extern webview_t webview_create(int debug, void *window);
    public func create() {
        unsafe {
            this.w = webview_create(this.debug, CPointer<Unit>())

            this.port = this.getPort()
            this.setUrl("http://127.0.0.1:${this.port}/")
        }
    }

    //extern void webview_destroy(webview_t w);
    public func destroy() {
        unsafe {
            webview_destroy(this.w);
        }
    }

    //extern void webview_run(webview_t w);
    public func run() {
        this.setTitle(this.title)
        this.setSize(this.width, this.height, this.hint)

        if (this.root != "") {
            let filePath: Path = Path("${this.root}index.html")
            if (exists(filePath)) {
                this.setHtml(String.fromUtf8(File.readFrom(filePath)))
                spawn {
                    this.httpServer()
                }
            } else {
                println(filePath)
                println("资源目录需要有index.html文件")
            }
        }

        unsafe {
            webview_run(this.w);
        }
    }

    //extern void webview_terminate(webview_t w);
    public func terminate() {
        unsafe {
            webview_terminate(this.w);
        }
    }

    //extern void webview_dispatch(webview_t w, void (*fn)(webview_t w, void *arg), void *arg);
    //extern void *webview_get_window(webview_t w);
    //extern void *webview_get_native_handle(webview_t w, webview_native_handle_kind_t kind);
    //extern void webview_set_title(webview_t w, const char *title);
    public func setTitle(title: String) {
        unsafe {
            let s = LibC.mallocCString(title)
            webview_set_title(this.w, s);
        }
    }

    //extern void webview_set_size(webview_t w, int width, int height, int hints);
    public func setSize(width: Int, height: Int, hints: Int) {
        unsafe {
            webview_set_size(this.w, width, height, hints);
        }
    }

    //extern void webview_navigate(webview_t w, const char *url);
    public func navigate(url: String) {
        unsafe {
            let s = LibC.mallocCString(url)
            webview_navigate(this.w, s)
        }
    }

    // 设置加载的远程 URL
    public func setUrl(url: String) {
        this.navigate(url)
    }

    //extern void webview_set_html(webview_t w, const char *html);
    public func setHtml(html: String) {
        unsafe {
            let s = LibC.mallocCString(html)
            webview_set_html(this.w, s);
        }
    }

    //extern void webview_init(webview_t w, const char *js);
    public func winit(js: String) {
        unsafe {
            let s = LibC.mallocCString(js)
            webview_init(this.w, s);
        }
    }

    //extern void webview_eval(webview_t w, const char *js);
    public func eval(js: String) {
        unsafe {
            let s = LibC.mallocCString(js)
            webview_eval(this.w, s);
        }
    }

    //绑定js函数, 允许在html里，直接调用 cj 函数
    //extern void webview_bind(webview_t w, const char *name, void (*fn)(const char *seq, const char *req, void *arg), void *arg);
    public func bind(name: String, fn: (request: Request) -> Result ) {
        JS.register(name, fn)

        let jsFn: CFunc<(seq: CString, req: CString, arg: CPointer<Context>) -> Unit> = {
            seq, req, arg =>
            unsafe {
                let ctx: Context = arg.read()
                let name = ctx.name
                // let wid = ctx.wid

                let nameStr = name.toString()
                if (nameStr == "") {
                    println("c函数回调, 丢失了函数名称")
                    return
                }
        
                let fn = JS.get(nameStr)

                let request = Request(req.toString())
                let result = fn(request)

                let ret = LibC.mallocCString(result.toString())
                webview_return(ctx.w, seq, 0, ret)
                LibC.free(ret)
            }
        }

        unsafe {
            let nameS = LibC.mallocCString(name)
            var sizeArg: Context = Context(this, this.wid, nameS)

            var mallocC = malloc(sizeOf<Context>())
            var argG = CPointer<Context>(mallocC)
            argG.write(sizeArg)

            webview_bind(this.w, nameS, jsFn, argG);
        }
    
    }

    //extern void webview_unbind(webview_t w, const char *name);
    public func unbind(name: String) {
        unsafe {
            let s = LibC.mallocCString(name)
            webview_unbind(this.w, s);
        }
    }

    //extern void webview_return(webview_t w, const char *seq, int status, const char *result);
    public func wreturn(seq: CString, status: Int, result: CString) {
        unsafe {
            webview_return(this.w, seq, status, result);
        }
    }

    var root: String = ""

    // 设置文件目录, root值需要以 / 结尾
    public func setResources(root: String) {
        this.root = root
    }

    let host = "127.0.0.1"
    var port: UInt16 = 0

    public func setPort(port: UInt16) {
        this.port = port
    }

    public func getPort(): UInt16 {
        // 空闲端口 TODO
        if (this.port == 0) {
            this.port = UInt16(9999)
        }

        this.port
    }

    func httpServer() {
        var build = ServerBuilder().addr(this.host)

        if (this.root != "") {
            build = build.distributor(StaticDistributor(this.root)) // 默认分发器
        }

        this.port = this.getPort()

        build.port(this.port).build().serve()
    }
}

@C
public struct Context {
    var w: CPointer<Unit>
    let wid: UInt32
    var name: CString

    public init(w: webview, wid: UInt32, name: CString) {
        this.w = w.w
        this.name = name
        this.wid = wid
    }
}

// https://gitcode.com/service/webview-sdk
package webview_sdk

import net.http.*
import std.collection.HashMap
import std.fs.*

public class StaticDistributor <: HttpRequestDistributor {
    let root: String

    public init(root: String) {
        this.root = root
    }

    let map = HashMap<String, HttpRequestHandler>()
    public func register(path: String, handler: HttpRequestHandler): Unit {
        map.put(path, handler)
    }

    public func distribute(path: String): HttpRequestHandler {
        let uri: String
        if (path == "" || path == "/") {
            uri = "${this.root}/index.html"
        } else {
            uri = "${this.root}/${path}"
        }

        return PageHandler(uri)
    }
}

// 返回一个简单的 HTML 页面
class PageHandler <: HttpRequestHandler {
    let uri: String

    public init(uri: String) {
        this.uri = uri
    }

    public func handle(ctx: HttpContext): Unit {
        let res = ctx.responseBuilder

        let pathStr: String = this.uri

        let filePath: Path = Path(pathStr)
        if (!exists(filePath)) {
            res.status(404)
            return;
        }

        match (filePath.extensionName) {
            case "html" => res.header("Content-Type", "text/html; charset=utf-8")
            case "js" => res.header("Content-Type", "application/javascript; charset=utf-8")
            case "css" => res.header("Content-Type", "text/css; charset=utf-8")
            case "png" => res.header("Content-Type", "image/png")
            case "jpg" => res.header("Content-Type", "image/jpeg")
            case "jpeg" => res.header("Content-Type", "image/jpeg")
            case "gif" => res.header("Content-Type", "image/gif")
            case "svg" => res.header("Content-Type", "image/svg+xml")
            case "json" => res.header("Content-Type", "application/json; charset=utf-8")
            case "txt" => res.header("Content-Type", "text/plain; charset=utf-8")
            case "ttf" => res.header("Content-Type", "application/font-sfnt")
            case "otf" => res.header("Content-Type", "font/otf")
            case "woff" => res.header("Content-Type", "application/font-woff")
            case "woff2" => res.header("Content-Type", "application/font-woff2")

            case _ => res.header("Content-Type", "application/octet-stream")
        }

        res.body(File.readFrom(filePath))
    }
}
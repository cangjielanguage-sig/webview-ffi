// https://gitcode.com/service/webview-sdk
package webview_sdk

// extern webview_t webview_create(int debug, void *window);
foreign func webview_create(debug: Int, wnd: CPointer<Unit>): CPointer<Unit>

// extern void webview_destroy(webview_t w);
foreign func webview_destroy(w: CPointer<Unit>): Int

// extern void webview_run(webview_t w);
foreign func webview_run(w: CPointer<Unit>): Int

// extern void webview_terminate(webview_t w);
foreign func webview_terminate(w: CPointer<Unit>): Int

// extern void webview_dispatch(webview_t w, void (*fn)(webview_t w, void *arg), void *arg);
foreign func webview_dispatch(w: CPointer<Unit>, fn: CFunc<(CPointer<Unit>, CPointer<Unit>)->Unit>, arg: CPointer<Unit>): Int

// extern void *webview_get_window(webview_t w);
foreign func webview_get_window(w: CPointer<Unit>): Int

// extern void *webview_get_native_handle(webview_t w, webview_native_handle_kind_t kind);
foreign func webview_get_native_handle(w: CPointer<Unit>, kind: Int): CPointer<Unit>

// extern void webview_set_title(webview_t w, const char *title);
foreign func webview_set_title(w: CPointer<Unit>, title: CString): Int

// extern void webview_set_size(webview_t w, int width, int height, int hints);
foreign func webview_set_size(w: CPointer<Unit>, width: Int, height: Int, hints: Int): Int

// extern void webview_navigate(webview_t w, const char *url);
foreign func webview_navigate(w: CPointer<Unit>, url: CString): Int

// extern void webview_set_html(webview_t w, const char *html);
foreign func webview_set_html(w: CPointer<Unit>, title: CString): Int

// extern void webview_init(webview_t w, const char *js);
foreign func webview_init(w: CPointer<Unit>, js: CString): Int

// extern void webview_eval(webview_t w, const char *js);
foreign func webview_eval(w: CPointer<Unit>, js: CString): Int

// extern void webview_bind(webview_t w, const char *name, void (*fn)(const char *seq, const char *req, void *arg), void *arg);
foreign func webview_bind(w: CPointer<Unit>, name: CString,
    fn: CFunc<(seq: CString, req: CString, arg: CPointer<Context>) -> Unit>, arg: CPointer<Context>): Unit

// extern void webview_unbind(webview_t w, const char *name);
foreign func webview_unbind(w: CPointer<Unit>, name: CString): Int

// extern void webview_return(webview_t w, const char *seq, int status, const char *result);
foreign func webview_return(w: CPointer<Unit>, seq: CString, status: Int, result: CString): Unit

package test

import webview_sdk.*
import encoding.json.*
import std.collection.*

main(): Int64 {
    let w = webview("cangjie webview demo", 630, 500, false)

    w.setResources("./resources/")

    w.bind("hello", { _ =>
        var result: JsonValue = JsonInt(1)
        Result(result)
    })

    // 加载远程页面
    // w.setUrl("https://www.bilibili.com/")

    w.run()
    w.destroy()

    return 0
}

# TIP

测试和验证 webview 的使用

## 示例

https://gitcode.com/Cangjie-SIG/webview-ffi/tree/main/test

```bash
package test

import webview_sdk.*
import encoding.json.*
import std.collection.*

main(): Int64 {
    let w = webview("仓颉 webview 例子", 630, 500, true)

    // 本地 WEB UI, 目录使用了 cdn 资源，可能会白屏一下
    w.setResources("./resources/")

    // 绑定一个函数，用于保存数据
    let list: ArrayList<JsonValue> = ArrayList<JsonValue>()
    w.bind("save", { request =>
        let jsName = request.getArgString(0)
        let jsLastname = request.getArgString(1)

        var map = JsonObject()
        map.put("name", JsonString(jsName))
        map.put("lastname", JsonString(jsLastname))
        list.append(map)
        var result: JsonValue = JsonArray(list)
        Result(result)
    })

    w.bind("getList", { request =>
        var result: JsonValue = JsonArray(list)
        Result(result)
    })

    // 加载远程页面
    // w.setUrl("https://www.bilibili.com/")

    w.run()
    w.destroy()

    return 0
}

```

### Mac 安装依赖

目录可以修改, 但是需要同步到 cjpm.toml

```bash
cp library/mac/libwebview.dylib /usr/local/lib/
```

### Windows 安装依赖

复制 library/webview.dll 到 C:\Windows\System32;

## 运行

WIN 打包时自己加去黑窗参数 -subsystem windows

link-option = "-subsystem windows"

```bash

cjpm run
```

## TODO

- 仓颉和 JS 互相调用
- 仓颉绑定 js 运行

<img src="https://raw.gitcode.com/service/webview-sdk/blobs/b5f22b1846f608ad54451dd4a590e7a9eb5ad437/blibli.png" width="300px" />

<img src="https://raw.gitcode.com/service/webview-sdk/blobs/30426b6a940cddc92d193aa1cd288e3bc585abc3/win.png" width="300px" />

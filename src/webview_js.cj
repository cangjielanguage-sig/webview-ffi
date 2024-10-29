package webview_sdk

import std.collection.HashMap
import encoding.json.*

public class JS {
    public static var map = HashMap<String, (Request)-> Result>()

    public static func register(path: String, handler: (Request)-> Result) {
        map.put(path, handler)
    }

    public static func get(path: String) : (Request)-> Result {
        map[path]
    }
}

// 接收 js 参数
public class Request <: ToString {
    var v: JsonArray
    // str = ["", ""]
    public init(str: String) {
        this.v = JsonValue.fromStr(str).asArray()
    }

    // 获取第几个参数
    public func getArgString(index: Int64): String {
        let s = this.v.get(index)
        match (s) {
            case str: ToString => str.toString()
        }
    }

    public func toString() : String {
        return this.v.toJsonString()
    }
}

public class Result <: ToString {
    var v: JsonValue

    public init(v: JsonValue) {
        this.v = v
    }

    public func toString() : String {
        return this.v.toString()
    }
}
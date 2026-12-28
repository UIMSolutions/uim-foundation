// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.json.patch;
import std.json : JSONValue, JSONType;
import std.exception : enforce;
import std.math : isFinite, trunc;
import uim.foundation.json.pointer : pointerTokens, resolve, arrayIndex;
import uim.foundation.json.value : requireMember, requireString;

/// Recursively isolate object/array storage without a text round trip.
JSONValue cloneDocument(JSONValue value,size_t depth=64) {
    if(value.type==JSONType.object) {
        enforce(depth>0,"Document depth exceeded");
        JSONValue[string] items;
        foreach(k,v;value.object)items[k]=cloneDocument(v,depth-1);
        return JSONValue(items);
    }
    if(value.type==JSONType.array) {
        enforce(depth>0,"Document depth exceeded");
        JSONValue[] items;
        foreach(v;value.array)items~=cloneDocument(v,depth-1);
        return JSONValue(items);
    }
    return value;
}
private enum Edit { add, remove, replace }
private JSONValue edit(JSONValue doc,string[] path,Edit operation,JSONValue value) {
    if(path.length==0) {
        enforce(operation!=Edit.remove,"Root removal unsupported");
        return value;
    }
    auto token=path[0];
    if(doc.type==JSONType.object) {
        auto items=doc.object;
        auto found=token in items;
        if(path.length>1) {
            enforce(found !is null,"Missing parent");
            items[token]=edit(*found,path[1..$],operation,value);
        } else if(operation==Edit.add)items[token]=value;
        else {
            enforce(found !is null,"Missing patch target");
            if(operation==Edit.remove)items.remove(token);
            else items[token]=value;
        }
        return JSONValue(items);
    }
    if(doc.type==JSONType.array) {
        auto items=doc.array;
        auto i=arrayIndex(token,items.length,path.length==1&&operation==Edit.add);
        if(path.length>1)items[i]=edit(items[i],path[1..$],operation,value);
        else if(operation==Edit.add)items=items[0..i]~[value]~items[i..$];
        else if(operation==Edit.remove)items=items[0..i]~items[i+1..$];
        else items[i]=value;
        return JSONValue(items);
    }
    throw new Exception("Patch parent is scalar");
}
private bool numeric(JSONType t) {
    return t==JSONType.integer||t==JSONType.uinteger||t==JSONType.float_;
}
private bool floatEqualsInteger(double f,JSONValue integer) {
    if(!isFinite(f)||trunc(f)!=f)return false;
    if(integer.type==JSONType.integer) {
        if(f < -9223372036854775808.0 || f >= 9223372036854775808.0)return false;
        return cast(long)f==integer.integer;
    }
    if(f<0||f>=18446744073709551616.0)return false;
    return cast(ulong)f==integer.uinteger;
}
/// Logical equality within the numeric representation of std.json.
bool jsonEqual(JSONValue a,JSONValue b,size_t depth=64) {
    if(numeric(a.type)&&numeric(b.type)) {
        if(a.type==JSONType.float_&&b.type==JSONType.float_)return a.floating==b.floating;
        if(a.type==JSONType.float_)return floatEqualsInteger(a.floating,b);
        if(b.type==JSONType.float_)return floatEqualsInteger(b.floating,a);
        if(a.type==b.type)return a==b;
        auto s=a.type==JSONType.integer?a:b;
        auto u=a.type==JSONType.uinteger?a:b;
        return s.integer>=0&&cast(ulong)s.integer==u.uinteger;
    }
    if(a.type!=b.type)return false;
    if(a.type==JSONType.object) {
        enforce(depth>0,"Equality depth exceeded");
        if(a.object.length!=b.object.length)return false;
        foreach(k,v;a.object) {
            auto found=k in b.object;
            if(found is null||!jsonEqual(v,*found,depth-1))return false;
        }
        return true;
    }
    if(a.type==JSONType.array) {
        enforce(depth>0,"Equality depth exceeded");
        if(a.array.length!=b.array.length)return false;
        foreach(i,v;a.array)if(!jsonEqual(v,b.array[i],depth-1))return false;
        return true;
    }
    return a==b;
}
JSONValue applyPatch(JSONValue document,JSONValue patch,size_t maxOperations=1024,size_t maxDepth=64) {
    enforce(patch.type==JSONType.array,"Expected patch array");
    enforce(patch.array.length<=maxOperations,"Patch operation limit exceeded");
    auto result=cloneDocument(document,maxDepth);
    foreach(operation;patch.array) {
        auto kind=requireString(requireMember(operation,"op"));
        auto path=pointerTokens(requireString(requireMember(operation,"path")),maxDepth);
        switch(kind) {
            case "add":
                result=edit(result,path,Edit.add,cloneDocument(requireMember(operation,"value"),maxDepth));
                break;
            case "replace":
                result=edit(result,path,Edit.replace,cloneDocument(requireMember(operation,"value"),maxDepth));
                break;
            case "remove":
                result=edit(result,path,Edit.remove,JSONValue.init);
                break;
            case "test":
                enforce(jsonEqual(resolve(result,path),requireMember(operation,"value"),maxDepth),"Patch test failed");
                break;
            case "copy":
            case "move":
                auto from=pointerTokens(requireString(requireMember(operation,"from")),maxDepth);
                auto value=cloneDocument(resolve(result,from),maxDepth);
                if(kind=="move") {
                    if(from==path)break;
                    enforce(!(path.length>from.length&&path[0..from.length]==from),"Cannot move into descendant");
                    result=edit(result,from,Edit.remove,JSONValue.init);
                }
                result=edit(result,path,Edit.add,value);
                break;
            default: throw new Exception("Unknown patch operation");
        }
        // Check the combined depth and retain isolated storage.
        result=cloneDocument(result,maxDepth);
    }
    return result;
}
unittest {
    import std.json : parseJSON;
    import std.exception : assertThrown;
    auto doc=parseJSON(`{"a":[1,2],"b":{"x":3},"n":null}`);
    auto patch=parseJSON(`[
        {"op":"test","path":"/a/0","value":1.0},
        {"op":"add","path":"/a/-","value":4},
        {"op":"copy","from":"/b","path":"/c"},
        {"op":"replace","path":"/c/x","value":8},
        {"op":"move","from":"/a/0","path":"/a/2"},
        {"op":"remove","path":"/n"}
    ]`);
    auto updated=applyPatch(doc,patch);
    assert(jsonEqual(updated,parseJSON(`{"a":[2,4,1],"b":{"x":3},"c":{"x":8}}`)));
    assert(jsonEqual(doc,parseJSON(`{"a":[1,2],"b":{"x":3},"n":null}`)));
    assertThrown(applyPatch(doc,parseJSON(`[{"op":"replace","path":"/b/x","value":9},{"op":"remove","path":"/missing"}]`)));
    assert(doc["b"]["x"].integer==3);
    assertThrown(applyPatch(doc,parseJSON(`[{"op":"move","from":"/b","path":"/b/child"}]`)));
    assertThrown(applyPatch(doc,parseJSON(`[{"op":"test","path":"/a/0","value":2}]`)));
    assert(!jsonEqual(JSONValue(9007199254740993L),JSONValue(9007199254740992.0)));
    assert(applyPatch(doc,parseJSON(`[{"op":"replace","path":"","value":null}]`)).type==JSONType.null_);
}

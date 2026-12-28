// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.json.pointer;
import std.json : JSONValue, JSONType;
import std.exception : enforce;
import std.conv : to;

string[] pointerTokens(string path, size_t maxTokens=64) {
    if(path.length==0)return [];
    enforce(path[0]=='/',"Invalid JSON pointer");
    string[] result;
    size_t start=1;
    for(size_t end=1;end<=path.length;++end) {
        if(end<path.length && path[end]!='/')continue;
        auto raw=path[start..end];
        start=end+1;
        enforce(result.length<maxTokens,"Pointer depth exceeded");
        string token;
        for(size_t i=0;i<raw.length;++i) {
            if(raw[i]!='~')token~=raw[i];
            else {
                enforce(i+1<raw.length,"Invalid pointer escape");
                ++i;
                enforce(raw[i]=='0'||raw[i]=='1',"Invalid pointer escape");
                token~=raw[i]=='0'?'~':'/';
            }
        }
        result~=token;
    }
    return result;
}
package size_t arrayIndex(string token,size_t length,bool append=false) {
    if(append&&token=="-")return length;
    enforce(token.length>0&&(token.length==1||token[0]!='0'),"Invalid array index");
    foreach(c;token)enforce(c>='0'&&c<='9',"Invalid array index");
    auto index=token.to!size_t;
    enforce(append?index<=length:index<length,"Array index out of bounds");
    return index;
}
package JSONValue resolve(JSONValue value,string[] tokens) {
    foreach(token;tokens) {
        if(value.type==JSONType.object) {
            auto found=token in value.object;
            enforce(found !is null,"Missing pointer member");
            value=*found;
        } else if(value.type==JSONType.array)
            value=value.array[arrayIndex(token,value.array.length)];
        else throw new Exception("Pointer traverses scalar");
    }
    return value;
}
/// Returned container is a shallow JSONValue view; use cloneDocument for isolation.
JSONValue getPointer(JSONValue value,string path,size_t maxTokens=64) {
    return resolve(value,pointerTokens(path,maxTokens));
}
bool tryPointer(JSONValue value,string path,ref JSONValue result,size_t maxTokens=64) {
    try { auto found=getPointer(value,path,maxTokens); result=found; return true; }
    catch(Exception) { return false; }
}
unittest {
    import std.json : parseJSON;
    import std.exception : assertThrown;
    auto doc=parseJSON(`{"a/b":{"~key":[null,3]},"":1,"~1":2}`);
    assert(getPointer(doc,"/a~1b/~0key/1").integer==3);
    assert(pointerTokens("/")==[""]);
    assert(pointerTokens("//")==["",""]);
    assert(pointerTokens("/a/")==["a",""]);
    assert(getPointer(doc,"/").integer==1);
    assert(getPointer(doc,"/~01").integer==2);
    assert(getPointer(doc,"")==doc);
    JSONValue outValue=JSONValue(8);
    assert(!tryPointer(doc,"/a~1b/~0key/01",outValue)&&outValue.integer==8);
    assert(tryPointer(doc,"/a~1b/~0key/0",outValue)&&outValue.type==JSONType.null_);
    assertThrown(getPointer(doc,"/~2"));
    assertThrown(getPointer(doc,"/a~1b/~0key/-"));
}

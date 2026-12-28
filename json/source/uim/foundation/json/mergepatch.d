// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.json.mergepatch;
import std.json : JSONValue, JSONType;
import std.exception : enforce;
import uim.foundation.json.patch : cloneDocument;

/// RFC 7396: object null members remove keys; non-object patches replace the target.
JSONValue applyMergePatch(JSONValue target,JSONValue patch,size_t maxDepth=64) {
    return merge(cloneDocument(target,maxDepth),cloneDocument(patch,maxDepth),maxDepth);
}
private JSONValue merge(JSONValue target,JSONValue patch,size_t depth) {
    if(patch.type!=JSONType.object)return patch;
    enforce(depth>0,"Merge patch depth exceeded");
    JSONValue[string] items;
    if(target.type==JSONType.object)items=target.object;
    foreach(key,value;patch.object) {
        if(value.type==JSONType.null_)items.remove(key);
        else {
            auto found=key in items;
            auto old=found is null?JSONValue.init:*found;
            items[key]=merge(old,value,depth-1);
        }
    }
    return JSONValue(items);
}
unittest {
    import std.json : parseJSON;
    import uim.foundation.json.patch : jsonEqual;
    auto doc=parseJSON(`{"a":"b","c":{"d":"e","f":"g"},"arr":[1,2]}`);
    auto patch=parseJSON(`{"a":"z","c":{"f":null},"arr":[3]}`);
    auto result=applyMergePatch(doc,patch);
    assert(jsonEqual(result,parseJSON(`{"a":"z","c":{"d":"e"},"arr":[3]}`)));
    assert(doc["c"]["f"].str=="g");
    assert(applyMergePatch(doc,JSONValue.init).type==JSONType.null_);
    assert(jsonEqual(applyMergePatch(JSONValue(4),parseJSON(`{"a":1}`)),parseJSON(`{"a":1}`)));
}

// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.yaml.serializer;
import uim.foundation.json : JSONValue, JSONType, serializeDocument;
import uim.foundation.yaml.parser : YamlLimits;
import std.array : appender;
import std.algorithm : sort;
import std.exception : enforce;
import std.math : isFinite;

/// Deterministic block output. All strings and keys use JSON quoting.
/// Empty collections use [] and {}; no tags or aliases are emitted.
string serializeYaml(JSONValue value,YamlLimits limits=YamlLimits.init){
    auto output=appender!string();
    size_t nodes;
    void put(string text){
        enforce(text.length<=limits.maxBytes-output.data.length,"YAML output byte limit");
        output.put(text);
    }
    bool nonempty(JSONValue v){
        return v.type==JSONType.array&&v.array.length>0||v.type==JSONType.object&&v.object.length>0;
    }
    void indent(size_t level){foreach(i;0..level)put("  ");}
    void emit(JSONValue v,size_t level){
        enforce(nodes<limits.maxNodes,"YAML output node limit");++nodes;
        if(v.type==JSONType.array||v.type==JSONType.object)
            enforce(level<limits.maxDepth,"YAML output depth limit");
        if(v.type==JSONType.float_)enforce(isFinite(v.floating),"Nonfinite YAML number");
        if(!nonempty(v)){put(serializeDocument(v));put("\n");return;}
        if(v.type==JSONType.object){
            auto keys=v.object.keys;keys.sort;
            foreach(key;keys){
                indent(level);put(serializeDocument(JSONValue(key)));put(":");
                auto child=v.object[key];put(nonempty(child)?"\n":" ");emit(child,level+1);
            }
        }else{
            foreach(child;v.array){
                indent(level);put("-");
                put(nonempty(child)?"\n":" ");emit(child,level+1);
            }
        }
    }
    emit(value,0);return output.data;
}
unittest{
    import uim.foundation.yaml.parser : parseYaml;
    import uim.foundation.json : parseDocument, jsonEqual;
    import std.exception : assertThrown;
    auto doc=parseDocument(`{"z":[{"name":"a:b # c"},null,[],{}],"a":true,"text":"yes","empty":""}`);
    auto yaml=serializeYaml(doc);
    assert(jsonEqual(doc,parseYaml(yaml)));
    assert(yaml==serializeYaml(doc));
    assertThrown(serializeYaml(doc,YamlLimits(5,64,100)));
}

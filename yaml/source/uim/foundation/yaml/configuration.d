// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.yaml.configuration;

import uim.foundation.json : JSONValue, JSONType, cloneDocument, generateSchema, validateSchema, fromJSON, toJSON;
import uim.foundation.yaml.parser : parseYaml, YamlLimits;
import uim.foundation.yaml.serializer : serializeYaml;
import std.exception : enforce;

/// All roots must be mappings. Later values replace earlier values, except
/// object/object pairs are merged recursively. Null is a value, not deletion.
/// Arrays replace wholesale. Inputs and returned document do not alias.
JSONValue overlayConfigurations(JSONValue[] layers,YamlLimits limits=YamlLimits.init) {
    enforce(layers.length>0&&layers.length<=64,"Configuration layer limit");
    JSONValue[string] empty;
    JSONValue result=JSONValue(empty);
    foreach(layer;layers){
        // Clone via the bounded serializer/parser to enforce limits and isolate storage.
        auto isolated=parseYaml(serializeYaml(layer,limits),limits);
        enforce(isolated.type==JSONType.object,"Configuration root must be a mapping");
        result=merge(result,isolated,limits.maxDepth);
        // Check combined output after each overlay, before continuing.
        auto checked=serializeYaml(result,limits);
        enforce(checked.length<=limits.maxBytes,"Configuration output limit");
    }
    return result;
}
private JSONValue merge(JSONValue earlier,JSONValue later,size_t depth){
    if(earlier.type!=JSONType.object||later.type!=JSONType.object)return later;
    enforce(depth>0,"Configuration overlay depth limit");
    auto result=earlier.object;
    foreach(key,value;later.object){
        auto old=key in result;
        if(old is null)result[key]=value;
        else result[key]=merge(*old,value,depth-1);
    }
    return JSONValue(result);
}

/// Parse caller-supplied document contents in precedence order.
/// No filesystem reads, environment lookup, network or secret resolution.
JSONValue loadConfiguration(string[] documents,YamlLimits limits=YamlLimits.init){
    enforce(documents.length>0&&documents.length<=64,"Configuration layer limit");
    JSONValue[] layers;
    size_t bytes;
    foreach(document;documents){
        enforce(document.length<=limits.maxBytes-bytes,"Configuration input byte budget");
        bytes+=document.length;
        layers~=parseYaml(document,limits);
    }
    return overlayConfigurations(layers,limits);
}

/// Named profiles are selected explicitly in caller-specified order.
/// Missing or repeated profile names are rejected.
JSONValue selectConfiguration(string base,string[string] profiles,string[] selected,YamlLimits limits=YamlLimits.init){
    enforce(selected.length<64,"Configuration layer limit");
    string[] documents=[base];
    bool[string] seen;
    foreach(name;selected){
        enforce(name.length>0&&(name in seen)is null,"Invalid or duplicate configuration profile");
        seen[name]=true;
        auto found=name in profiles;
        enforce(found !is null,"Unknown configuration profile");
        documents~=*found;
    }
    return loadConfiguration(documents,limits);
}

/// DTO mapping uses the same @JsonObject and field UDAs as JSON.
T fromYaml(T)(JSONValue document){return fromJSON!T(document);}
T fromYaml(T)(string document,YamlLimits limits=YamlLimits.init){
    return fromJSON!T(parseYaml(document,limits),limits.maxDepth);
}
string toYaml(T)(T value,YamlLimits limits=YamlLimits.init){
    return serializeYaml(toJSON(value,limits.maxDepth),limits);
}
/// Validate the generated structural schema first, then perform checked
/// decoding. Semantic/domain validation remains the caller's responsibility.
T decodeConfiguration(T)(JSONValue document,size_t maxDepth=64){
    auto report=validateSchema(document,generateSchema!T(maxDepth),maxDepth);
    enforce(report.isValid,"Configuration schema validation failed");
    return fromJSON!T(document,maxDepth);
}
unittest{
    import std.exception : assertThrown;
    import uim.foundation.json : JsonObject, JsonRequired, Minimum, parseDocument, jsonEqual;
    import uim.foundation.types : Decimal;
    auto defaults="service:\n  port: 8080\n  enabled: true\n  tags:\n    - base\n";
    auto prod="service:\n  port: 8443\n  tags:\n    - prod\n";
    auto offline="service:\n  enabled: false\n";
    auto config=selectConfiguration(defaults,["production":prod,"standalone":offline],["production","standalone"]);
    assert(config["service"]["port"].integer==8443);
    assert(config["service"]["enabled"].type==JSONType.false_);
    assert(config["service"]["tags"].array.length==1&&config["service"]["tags"].array[0].str=="prod");
    auto first=parseYaml("a:\n  x: 1\n  y: 2");
    auto second=parseYaml("a:\n  x: null");
    auto combined=overlayConfigurations([first,second]);
    assert(combined["a"]["x"].type==JSONType.null_&&combined["a"]["y"].integer==2);
    combined["a"]["y"]=JSONValue(9);
    assert(first["a"]["y"].integer==2);
    assert(second["a"]["x"].type==JSONType.null_);
    assertThrown(loadConfiguration(["a: 1","- 2"]));
    assertThrown(selectConfiguration(defaults,["production":prod],["missing"]));
    assertThrown(selectConfiguration(defaults,["production":prod],["production","production"]));
    @JsonObject struct Settings{
        @JsonRequired @Minimum(1) int port;
        Decimal price;
    }
    auto settings=decodeConfiguration!Settings(parseYaml("port: 8080\nprice: \"1.25\""));
    assert(settings.port==8080&&settings.price.raw==1_250_000);
    assert(fromYaml!Settings(toYaml(settings)).price.raw==settings.price.raw);
    assertThrown(decodeConfiguration!Settings(parseYaml("port: 0")));
    assertThrown(decodeConfiguration!Settings(parseYaml("port: 1\nprice: \"invalid\"")));
}

// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.json.codec;
import std.json : JSONValue, JSONType, parseJSON;
import std.exception : enforce;
import std.utf : validate;

/// Bound container nesting before recursive parsing; quoted brackets are ignored.
/// Phobos remains responsible for complete syntax validation.
private void checkDepth(string text, size_t maxDepth) {
    size_t depth;
    bool quoted, escaped;
    foreach(c; text) {
        if(quoted) {
            if(escaped) escaped=false;
            else if(c=='\\') escaped=true;
            else if(c=='"') quoted=false;
        } else if(c=='"') quoted=true;
        else if(c=='{' || c=='[') {
            enforce(depth<maxDepth,"JSON nesting limit exceeded");
            ++depth;
        } else if(c=='}' || c==']') {
            enforce(depth>0,"Unbalanced JSON container");
            --depth;
        }
    }
}
/// Thin Phobos adapter with byte and container nesting limits.
JSONValue parseDocument(string text, size_t maxBytes = 1_048_576, size_t maxDepth = 64) {
    enforce(text.length <= maxBytes, "JSON document exceeds byte limit");
    validate(text);
    checkDepth(text,maxDepth);
    return parseJSON(text);
}
string serializeDocument(JSONValue value) { return value.toString(); }
/// Output is unchanged on parse failure.
bool tryParseDocument(string text, ref JSONValue result, size_t maxBytes = 1_048_576, size_t maxDepth = 64) {
    try {
        auto parsed = parseDocument(text, maxBytes, maxDepth);
        result = parsed;
        return true;
    } catch (Exception) { return false; }
}
unittest {
    auto value = parseDocument("{\"name\":\"Müller\",\"enabled\":true}");
    assert(value["name"].str=="Müller");
    assert(parseDocument(serializeDocument(value))==value);
    JSONValue output = JSONValue(42);
    assert(!tryParseDocument("{",output) && output.integer==42);
    assert(!tryParseDocument("1234",output,3) && output.integer==42);
    assert(!tryParseDocument("[[0]]",output,100,1));
    assert(parseDocument(`["[{}]"]`,100,1).array[0].str=="[{}]");
    assert(tryParseDocument("null",output) && output.type==JSONType.null_);
}

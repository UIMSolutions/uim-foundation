// SPDX-License-Identifier: Apache-2.0
module uim.foundation.json.codec;
import std.json : JSONValue, JSONType, parseJSON;
import std.exception : enforce;
import std.utf : validate;

/// Thin Phobos adapter, not a new parser. Byte limit is not a nesting limit.
JSONValue parseDocument(string text, size_t maxBytes = 1_048_576) {
    enforce(text.length <= maxBytes, "JSON document exceeds byte limit");
    validate(text);
    return parseJSON(text);
}
string serializeDocument(JSONValue value) { return value.toString(); }
/// Output is unchanged on parse failure.
bool tryParseDocument(string text, ref JSONValue result, size_t maxBytes = 1_048_576) {
    try {
        auto parsed = parseDocument(text, maxBytes);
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
    assert(tryParseDocument("null",output) && output.type==JSONType.null_);
}

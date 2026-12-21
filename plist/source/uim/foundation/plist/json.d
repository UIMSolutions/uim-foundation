// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.foundation.plist.json;

import uim.foundation.plist.value : PlistType, PlistValue;
import uim.foundation.json : JSONValue, JSONType, parseDocument, serializeDocument;
import std.exception : enforce;
import std.base64 : Base64;

/// Plain JSON cannot represent plist dates or binary directly. Strict is the
/// default; callers must opt in to a lossy ISO/base64 string projection.
enum JsonProjection { strict, stringifyExtended }

private PlistValue decode(JSONValue value, size_t depth) {
    enforce(depth > 0, "Property list JSON depth exceeded");
    switch (value.type) {
        case JSONType.string: return PlistValue(value.str);
        case JSONType.integer: return PlistValue(value.integer);
        case JSONType.uinteger:
            enforce(value.uinteger <= cast(ulong) long.max, "Property list integer overflow");
            return PlistValue(cast(long) value.uinteger);
        case JSONType.float_: return PlistValue(value.floating);
        case JSONType.true_: return PlistValue(true);
        case JSONType.false_: return PlistValue(false);
        case JSONType.array:
            PlistValue[] items;
            foreach (item; value.array) items ~= decode(item, depth - 1);
            return PlistValue(items);
        case JSONType.object:
            PlistValue[string] entries;
            foreach (key, item; value.object) entries[key] = decode(item, depth - 1);
            return PlistValue(entries);
        default: throw new Exception("JSON null or unsupported property list type");
    }
}

/// Plain JSON projection, no inference of dates, data, IDs or booleans from text.
PlistValue parsePlistJson(string text, size_t maxBytes = 1_048_576, size_t maxDepth = 64) {
    enforce(maxDepth > 0, "Property list JSON depth required");
    return decode(parseDocument(text, maxBytes, maxDepth), maxDepth);
}

private JSONValue encode(const PlistValue value, JsonProjection projection, size_t depth) {
    enforce(depth > 0 && value.isAssigned, "Property list JSON depth or value");
    final switch (value.type) {
        case PlistType.unassigned: throw new Exception("Unassigned property list value");
        case PlistType.string_: return JSONValue(value.asString);
        case PlistType.integer: return JSONValue(value.asInt);
        case PlistType.floating: return JSONValue(value.asFloat);
        case PlistType.boolean: return JSONValue(value.asBool);
        case PlistType.date:
            enforce(projection == JsonProjection.stringifyExtended, "Date has no JSON type");
            return JSONValue(value.asDate.toUTC().toISOExtString());
        case PlistType.data:
            enforce(projection == JsonProjection.stringifyExtended, "Data has no JSON type");
            return JSONValue(Base64.encode(value.asData));
        case PlistType.array:
            JSONValue[] items;
            foreach (i; 0 .. value.arrayLength) items ~= encode(value.arrayItem(i), projection, depth - 1);
            return JSONValue(items);
        case PlistType.dictionary:
            JSONValue[string] entries;
            foreach (key; value.memberKeys) entries[key] = encode(value.memberValue(key), projection, depth - 1);
            return JSONValue(entries);
    }
}

string serializePlistJson(PlistValue value, JsonProjection projection = JsonProjection.strict,
    size_t maxDepth = 64) {
    return serializeDocument(encode(value, projection, maxDepth));
}

unittest {
    import std.exception : assertThrown;
    import std.datetime : SysTime;
    auto value = parsePlistJson(`{"id":"001","zero":0,"arr":[false,1.25,""],"dict":{}}`);
    auto result = parsePlistJson(serializePlistJson(value)).asDict;
    assert(result["id"].asString == "001" && result["zero"].asInt == 0);
    assert(!result["arr"].asArray[0].asBool && result["arr"].asArray[1].asFloat == 1.25);
    assert(result["dict"].asDict.length == 0);
    assertThrown(parsePlistJson("null"));
    assertThrown(parsePlistJson(`{"x":null}`));
    assertThrown(parsePlistJson("18446744073709551615"));
    assertThrown(parsePlistJson("[[1]]", 100, 1));
    auto date = PlistValue(SysTime.fromISOExtString("2026-12-20T14:30:00Z"));
    ubyte[] data = [0, 1, 255];
    assertThrown(serializePlistJson(date));
    assertThrown(serializePlistJson(PlistValue(data)));
    assert(parsePlistJson(serializePlistJson(date, JsonProjection.stringifyExtended)).type == PlistType.string_);
    assert(parsePlistJson(serializePlistJson(PlistValue(data), JsonProjection.stringifyExtended)).asString == "AAH/");
}

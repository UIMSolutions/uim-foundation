// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.json.value;
public import std.json : JSONValue, JSONType, JSONException;
import std.exception : enforce;

/// Missing key is distinct from an explicitly present JSON null.
bool tryMember(JSONValue object, string key, ref JSONValue result) {
    if (object.type != JSONType.object) return false;
    auto found = key in object.object;
    if (found is null) return false;
    result = *found;
    return true;
}
JSONValue requireMember(JSONValue object, string key) {
    JSONValue result;
    enforce!JSONException(tryMember(object, key, result), "Required JSON member missing");
    return result;
}
string requireString(JSONValue value) {
    enforce!JSONException(value.type == JSONType.string, "Expected JSON string");
    return value.str;
}
unittest {
    import std.exception : assertThrown;
    JSONValue object = JSONValue(["null": JSONValue.init, "text": JSONValue("x")]);
    JSONValue output = JSONValue("original");
    assert(!tryMember(object,"missing",output) && output.str=="original");
    assert(tryMember(object,"null",output) && output.type==JSONType.null_);
    assert(requireString(requireMember(object,"text"))=="x");
    assertThrown(requireString(output));
    assertThrown(requireMember(object,"missing"));
}

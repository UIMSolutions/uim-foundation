/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.datatypes.uuids.convert;
import std.uuid : UUID;
import std.string : strip;
import uim.foundation.core.datatypes.uuids.uuid : compactUuid;
import uim.foundation.core.datatypes.uuids.nulls : isUUID;

@safe:
string[] toString(UUID[] ids) {
    auto result = new string[ids.length];
    foreach (i, id; ids) result[i] = id.toString;
    return result;
}
string toStringCompact(UUID id) { return compactUuid(id); }
string[] toStringCompact(UUID[] ids) {
    auto result = new string[ids.length];
    foreach (i, id; ids) result[i] = id.toStringCompact;
    return result;
}
UUID toUUID(string id) { return UUID(id.strip); }
UUID[] toUUID(string[] ids) {
    auto result = new UUID[ids.length];
    foreach (i, id; ids) result[i] = toUUID(id);
    return result;
}
/// On failure, leave the output unchanged.
bool tryParseUUID(string input, ref UUID result) {
    auto value = input.strip;
    if (!isUUID(value, false)) return false;
    result = UUID(value);
    return true;
}
unittest {
    enum text = "12345678-1234-1234-1234-123456789abc";
    auto id = toUUID(text);
    assert(id.toString == text);
    assert(toStringCompact(id) == "12345678123412341234123456789abc");
    assert(toString([id]) == [text]);
    assert(toUUID([text]) == [id]);
    assert(toStringCompact([id])[0].length == 32);
    UUID parsed;
    assert(tryParseUUID(text, parsed) && parsed == id);
    assert(!tryParseUUID("invalid", parsed) && parsed == id);
}

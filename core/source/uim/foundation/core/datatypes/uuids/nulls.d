/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.datatypes.uuids.nulls;
import std.uuid : UUID;
import std.string : strip;

@safe:
enum NULLID = "00000000-0000-0000-0000-000000000000";
enum NULLUUID = UUID(NULLID);

bool isNullUUID(UUID id) pure nothrow @nogc { return id == UUID.init; }
bool isNull(UUID id) pure nothrow @nogc { return isNullUUID(id); }

/// Checks canonical hexadecimal UUID syntax, not version or variant.
bool isUUID(string value, bool stripInput = true) {
    if (stripInput) value = value.strip;
    if (value.length != 36) return false;
    foreach (i, c; value) {
        if (i == 8 || i == 13 || i == 18 || i == 23) {
            if (c != '-') return false;
        } else if (!((c >= '0' && c <= '9') ||
                     (c >= 'a' && c <= 'f') ||
                     (c >= 'A' && c <= 'F'))) return false;
    }
    return true;
}

unittest {
    assert(isNullUUID(UUID.init));
    assert(isNull(NULLUUID));
    assert(isUUID(NULLID));
    assert(isUUID("  " ~ NULLID ~ " "));
    assert(!isUUID(" " ~ NULLID, false));
    assert(isUUID("ABCDEF12-3456-7890-ABCD-EF1234567890"));
    assert(!isUUID("GBCDEF12-3456-7890-ABCD-EF1234567890"));
    assert(!isUUID("ABCDEF12_3456-7890-ABCD-EF1234567890"));
    assert(!isUUID(""));
}

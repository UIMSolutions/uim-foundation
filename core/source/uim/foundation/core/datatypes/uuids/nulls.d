// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.core.datatypes.uuids.nulls;

import std.uuid : UUID;
import std.string : strip;
import uim.foundation.core.datatypes.uuids.uuid : isUuidText, isNilUuid;

@safe:
enum NULLID = "00000000-0000-0000-0000-000000000000";
enum NULLUUID = UUID(NULLID);

bool isNullUUID(UUID id) pure nothrow @nogc { return isNilUuid(id); }
bool isNull(UUID id) pure nothrow @nogc { return isNullUUID(id); }

/// Checks canonical hexadecimal UUID syntax, not version or variant.
bool isUUID(string value, bool stripInput = true) {
    if (stripInput) value = value.strip;
    return isUuidText(value);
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

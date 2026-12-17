// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.datatypes.uuids.uuid;

import std.uuid : UUID, randomUUID;

/// Injectable identifier source. Identifiers are not authentication tokens.
interface IIdGenerator {
    string newId() @safe;
}

/// Central random UUID source backed by Phobos.
UUID generateUuid() @safe { return randomUUID(); }

/// Generate a textual random UUID using Phobos.
class UuidGenerator : IIdGenerator {
    string newId() @safe {
        return generateUuid().toString();
    }
}

@safe unittest {
    import std.uuid : UUID;
    IIdGenerator generator = new UuidGenerator;
    auto id = generator.newId();
    assert(id.length == 36);
    assert(UUID(id).toString() == id);
}

// Adapted from uim/core UUID validation and uim-framework UUID helpers.
// Copyright (c) 2018-2026 Ozan Nurettin Süel (UI Manufaktur).
// SPDX-License-Identifier: Apache-2.0

/// Check canonical UUID text (8-4-4-4-12 ASCII hex digits).
/// Strict by default: whitespace, braces and compact text are rejected.
/// This is a syntax check, not a version, variant or security check.
bool isUuidText(string text) @safe pure nothrow @nogc {
    if (text.length != 36)
        return false;
    foreach (i, c; text) {
        if (i == 8 || i == 13 || i == 18 || i == 23) {
            if (c != '-')
                return false;
        } else if (!((c >= '0' && c <= '9') ||
                     (c >= 'a' && c <= 'f') ||
                     (c >= 'A' && c <= 'F'))) {
            return false;
        }
    }
    return true;
}

/// Format UUID as 32 lowercase hexadecimal digits, without hyphens.
string compactUuid(UUID id) @safe {
    auto canonical = id.toString();
    char[32] result;
    size_t index;
    foreach (c; canonical)
        if (c != '-')
            result[index++] = c;
    return result.idup;
}

/// True for the all-zero UUID; does not mean an arbitrary Id is empty.
bool isNilUuid(UUID id) @safe pure nothrow @nogc {
    return id == UUID.init;
}

@safe unittest {
    import std.uuid : UUID;
    enum canonical = "123e4567-e89b-12d3-a456-426614174000";
    enum nil = "00000000-0000-0000-0000-000000000000";
    static assert(isUuidText(canonical));
    assert(isUuidText("123E4567-E89B-12D3-A456-426614174000"));
    assert(isUuidText(nil));
    assert(!isUuidText(""));
    assert(!isUuidText(" " ~ canonical));
    assert(!isUuidText(canonical ~ " "));
    assert(!isUuidText("{" ~ canonical ~ "}"));
    assert(!isUuidText("123e4567_e89b-12d3-a456-426614174000"));
    assert(!isUuidText("g23e4567-e89b-12d3-a456-426614174000"));
    assert(!isUuidText("123e4567e89b12d3a456426614174000"));
    assert(!isUuidText("123e4567-e89b-12d3-a456-42661417400"));
    assert(!isUuidText("123e4567-e89b-12d3-a456-4266141740000"));
    assert(compactUuid(UUID(canonical)) == "123e4567e89b12d3a456426614174000");
    assert(compactUuid(UUID(nil)) == "00000000000000000000000000000000");
    assert(isNilUuid(UUID(nil)));
    assert(!isNilUuid(UUID(canonical)));
    auto generated = (new UuidGenerator).newId();
    assert(isUuidText(generated));
    assert(!isNilUuid(UUID(generated)));
}

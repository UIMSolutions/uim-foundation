// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.enums;

import std.traits : EnumMembers;
import std.ascii : toLower;
import std.string : strip;

private bool equalFoldAscii(string a, string b) @safe pure nothrow @nogc {
    if (a.length != b.length)
        return false;
    foreach (i; 0 .. a.length)
        if (toLower(a[i]) != toLower(b[i]))
            return false;
    return true;
}

/// Parse a declared enum name, ignoring ASCII case and surrounding whitespace.
/// Numeric ordinals and unknown text are not accepted. Failure resets result.
bool tryParseEnumName(E)(string text, out E result) @safe
if (is(E == enum)) {
    auto key = text.strip();
    static foreach (name; __traits(allMembers, E)) {
        static if (is(typeof(__traits(getMember, E, name)) == E)) {
            if (equalFoldAscii(key, name)) {
                result = __traits(getMember, E, name);
                return true;
            }
        }
    }
    return false;
}

/// Explicit fallback for non-security-sensitive callers.
E parseEnumName(E)(string text, E fallback) @safe
if (is(E == enum)) {
    E value;
    return tryParseEnumName(text, value) ? value : fallback;
}

@safe unittest {
    enum Status { pending, ready, failed }
    Status value;
    assert(tryParseEnumName(" READY ", value));
    assert(value == Status.ready);
    assert(!tryParseEnumName("1", value));
    assert(value == Status.init);
    assert(!tryParseEnumName("missing", value));
    assert(parseEnumName("missing", Status.failed) == Status.failed);
    enum Label : string { ready = "R", failed = "F" }
    Label label;
    assert(tryParseEnumName("ready", label) && label == Label.ready);
    assert(!tryParseEnumName("R", label));
}

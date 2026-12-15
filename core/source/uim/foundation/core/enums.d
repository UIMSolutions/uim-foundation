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

/// Metadata for each declared member, including aliases, in declaration order.
struct EnumMemberInfo(E) if (is(E == enum)) {
    string name;
    E value;
}

/// Return declared names and values without conflating aliases.
EnumMemberInfo!E[] enumMemberInfo(E)() @safe
if (is(E == enum)) {
    EnumMemberInfo!E[] result;
    static foreach (name; __traits(allMembers, E)) {
        static if (is(typeof(__traits(getMember, E, name)) == E))
            result ~= EnumMemberInfo!E(name, __traits(getMember, E, name));
    }
    return result;
}

/// Check membership, not merely whether the value fits the underlying type.
bool isDeclaredEnumValue(E)(E value) @safe
if (is(E == enum)) {
    foreach (member; EnumMembers!E)
        if (value == member) return true;
    return false;
}

/// Canonical declared name: the first declaration wins for aliases.
/// An undeclared value returns false and clears output.
bool tryEnumName(E)(E value, out string output) @safe
if (is(E == enum)) {
    static foreach (name; __traits(allMembers, E)) {
        static if (is(typeof(__traits(getMember, E, name)) == E)) {
            if (value == __traits(getMember, E, name)) {
                output = name;
                return true;
            }
        }
    }
    return false;
}

/// Exact, case-sensitive wire value for string-backed enums only.
/// Names and wire values are separate; whitespace is not trimmed.
bool tryParseEnumWire(E)(string text, out E result) @safe
if (is(E == enum) && is(E : string)) {
    foreach (member; EnumMembers!E) {
        if (text == cast(string)member) {
            result = member;
            return true;
        }
    }
    return false;
}

/// Serialize only declared string-backed values.
bool tryEnumWire(E)(E value, out string output) @safe
if (is(E == enum) && is(E : string)) {
    if (!isDeclaredEnumValue(value))
        return false;
    output = cast(string)value;
    return true;
}

@safe unittest {
    enum Status : int { pending = 1, ready = 7, aliasReady = 7, version_ = 9 }
    auto members = enumMemberInfo!Status();
    assert(members.length == 4);
    assert(members[0].name == "pending" && members[0].value == Status.pending);
    assert(members[2].name == "aliasReady" && members[2].value == Status.ready);
    string text;
    assert(tryEnumName(Status.aliasReady, text) && text == "ready");
    assert(tryEnumName(Status.version_, text) && text == "version_");
    assert(!tryEnumName(cast(Status)2, text) && text is null);
    assert(isDeclaredEnumValue(Status.ready));
    assert(!isDeclaredEnumValue(cast(Status)2));
    enum Classification : string { open = "offen", restricted = "VS-NfD", secret = "geheim" }
    Classification value;
    assert(tryParseEnumWire("VS-NfD", value) && value == Classification.restricted);
    assert(!tryParseEnumWire("vs-nfd", value) && value == Classification.init);
    assert(!tryParseEnumWire(" restricted ", value));
    assert(!tryParseEnumWire(" VS-NfD ", value));
    assert(tryEnumWire(Classification.secret, text) && text == "geheim");
    assert(!tryEnumWire(cast(Classification)"unknown", text) && text is null);
    assert(tryParseEnumName(" RESTRICTED ", value) && value == Classification.restricted);
    assert(!tryParseEnumName("VS-NfD", value));
}

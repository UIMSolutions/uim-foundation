// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.enumerations.conversion;
import std.traits : OriginalType;
import std.conv : to;
import std.string : icmp;

/// Use the first declared name for aliases. Strip a trailing underscore for numeric enums.
string enumText(E)(E value) if (is(E == enum)) {
    static if (is(OriginalType!E == string)) {
        return cast(string) value;
    } else {
        static foreach (name; __traits(allMembers, E)) {
            static if (__traits(compiles, { E v = __traits(getMember, E, name); })) {
                if (value == __traits(getMember, E, name)) {
                    static if (name.length && name[$-1] == '_') return name[0 .. $-1];
                    else return name;
                }
            }
        }
        return to!string(value);
    }
}
/// Parse declared names and their external text case-insensitively.
bool tryParseEnum(E)(string input, ref E result) if (is(E == enum)) {
    static foreach (name; __traits(allMembers, E)) {
        static if (__traits(compiles, { E v = __traits(getMember, E, name); })) {
            if (icmp(input, name) == 0 || icmp(input, enumText(__traits(getMember, E, name))) == 0) {
                result = __traits(getMember, E, name);
                return true;
            }
        }
    }
    return false;
}
E parseEnum(E)(string input, E fallback) if (is(E == enum)) {
    E result = fallback;
    tryParseEnum(input, result);
    return result;
}
unittest {
    enum State { pending, active, final_ }
    enum Wire : string { ready = "R", stopped = "S" }
    assert(enumText(State.final_) == "final");
    assert(parseEnum("ACTIVE", State.pending) == State.active);
    assert(parseEnum("final_", State.pending) == State.final_);
    assert(parseEnum("final", State.pending) == State.final_);
    assert(parseEnum("missing", State.pending) == State.pending);
    assert(enumText(Wire.ready) == "R");
    assert(parseEnum("r", Wire.stopped) == Wire.ready);
    State state = State.active;
    assert(!tryParseEnum("missing", state) && state == State.active);
}

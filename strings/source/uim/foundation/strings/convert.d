/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.strings.convert;

import std.algorithm : map;
import std.array : array;
import std.conv : to;
import std.traits : isArray;

@safe:
/// Converts each array element using Phobos std.conv.to!string, preserving order.
/// Empty arrays produce an empty result; conversion errors propagate.
string[] toString(T)(T values) if (isArray!T) {
    return values.map!(v => to!string(v)).array;
}
///
unittest {
    assert(toString([1, 2, 3]) == ["1", "2", "3"]);
    assert(toString(cast(int[]) null).length == 0);
    assert(toString([-1, 0, 1]) == ["-1", "0", "1"]);
    assert(toString(["", "alpha", "alpha"]) == ["", "alpha", "alpha"]);
    immutable int[] values = [42, -42];
    assert(toString(values) == ["42", "-42"]);
}

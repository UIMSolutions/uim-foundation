/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.datatypes.strings.convert;
import std.algorithm : map;
import std.array : array;
import std.conv : to;
import std.traits : isArray;

@safe:
string[] toString(T)(T values) if (isArray!T) {
    return values.map!(v => to!string(v)).array;
}
unittest {
    assert(toString([1, 2, 3]) == ["1", "2", "3"]);
}

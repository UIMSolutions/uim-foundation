/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.arrays.flatten;

import std.array : appender;
/// Concatenate one nesting level, preserving order; empty input is valid.
T[] flatten(T)(T[][] values) {
    auto result = appender!(T[])();
    foreach (row; values) result.put(row);
    return result.data;
}
unittest {
    assert(flatten([[1, 2], [3, 4]]) == [1, 2, 3, 4]);
    int[][] empty;
    assert(flatten(empty).length == 0);
    int[][] mixed = [[], [1, 2], [], [3]];
    assert(flatten(mixed) == [1, 2, 3]);
    assert(flatten([["a"], ["b"]]) == ["a", "b"]);
}

/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.         *
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.arrays.unique;

import std.algorithm : canFind;
/// Remove all repeated values, preserving first occurrence and equality semantics.
/// Linear search permits equality-comparable values without hash support.
T[] unique(T)(T[] values) {
    T[] result;
    foreach (value; values)
        if (!result.canFind(value)) result ~= value;
    return result;
}
unittest {
    assert(unique([1, 2, 1, 3, 2]) == [1, 2, 3]);
    assert(unique!int([]).length == 0);
    assert(unique(["a", "b", "a"]) == ["a", "b"]);
}

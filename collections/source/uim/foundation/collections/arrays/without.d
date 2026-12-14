/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.arrays.without;

import std.algorithm : filter, canFind;
import std.array : array;
/// Return a new array without occurrences of value.
T[] without(T)(T[] values, T value) {
    return values.filter!(v => v != value).array;
}
/// Return a new array without any of the excluded values.
T[] withoutMany(T)(T[] values, T[] toRemove) {
    return values.filter!(v => !toRemove.canFind(v)).array;
}
unittest {
    auto input = [1, 2, 3, 2, 4];
    assert(without(input, 2) == [1, 3, 4]);
    assert(withoutMany(input, [2, 4]) == [1, 3]);
    assert(withoutMany(input, cast(int[]) null) == input);
    assert(input == [1, 2, 3, 2, 4]);
    assert(without!int([], 1).length == 0);
}

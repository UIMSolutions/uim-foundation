/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.arrays.deduplicate;

import std.algorithm : unique;
import std.array : array;
/// Collapse consecutive equal values (legacy behavior), not global duplicates.
T[] deduplicate(T)(T[] values) {
    return values.dup.unique.array;
}
unittest {
    assert(deduplicate([1, 1, 2, 1, 1]) == [1, 2, 1]);
    assert(deduplicate!int([]).length == 0);
}

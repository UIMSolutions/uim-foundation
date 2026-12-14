/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.         *
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.arrays.compact;

/// Remove null references; empty but non-null arrays are retained.
T[] compact(T)(T[] values) if (__traits(compiles, T.init is null)) {
    T[] result;
    foreach (value; values)
        if (value !is null) result ~= value;
    return result;
}
unittest {
    Object first = new Object;
    Object second = new Object;
    Object[] values = [first, null, second, null];
    assert(compact(values) == [first, second]);
    assert(compact!Object([]).length == 0);
    string[] text = ["a", null, "b"];
    assert(compact(text) == ["a", "b"]);
    static assert(!__traits(compiles, compact([1, 2])));
}

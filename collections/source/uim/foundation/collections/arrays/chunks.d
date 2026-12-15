/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.arrays.chunks;

/// Split into views of the input. Zero size returns an empty result.
T[][] chunks(T)(T[] values, size_t chunkSize) {
    T[][] result;
    if (chunkSize == 0) return result;
    size_t i = 0;
    while (i < values.length) {
        const remaining = values.length - i;
        const count = chunkSize < remaining ? chunkSize : remaining;
        result ~= values[i .. i + count];
        i += count;
    }
    return result;
}
unittest {
    auto values = [1, 2, 3, 4, 5];
    assert(chunks(values, 2) == [[1, 2], [3, 4], [5]]);
    assert(chunks(values, 0).length == 0);
    assert(chunks(values, size_t.max) == [values]);
    assert(chunks!int([], 2).length == 0);
    auto views = chunks(values, 2);
    views[0][0] = 9;
    assert(values[0] == 9);
}

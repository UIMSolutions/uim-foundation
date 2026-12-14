/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.arrays.duplicates;

/// Count repeat occurrences (total minus one); only repeated keys returned.
/// Requires keys supported by D associative arrays. Their equality/hash semantics apply.
size_t[T] duplicates(T)(T[] values) {
    size_t[T] counts;
    foreach (value; values) ++counts[value];
    size_t[T] result;
    foreach (value, count; counts)
        if (count > 1) result[value] = count - 1;
    return result;
}
/// Count repeat occurrences of a particular value using equality.
size_t duplicates(T)(T[] values, T search) {
    size_t count;
    foreach (value; values)
        if (value == search) ++count;
    return count > 0 ? count - 1 : 0;
}
unittest {
    auto counts = duplicates([1, 2, 2, 3, 3, 3]);
    assert(counts.length == 2 && counts[2] == 1 && counts[3] == 2);
    assert(duplicates!int([]).length == 0);
    assert(duplicates([1, 2, 1], 1) == 1);
    assert(duplicates([1, 2, 1], 9) == 0);
    assert(duplicates(["a", "b", "a"])["a"] == 1);
}

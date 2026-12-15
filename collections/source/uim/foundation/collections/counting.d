// Copyright (c) 2018-2026 Ozan Nurettin Süel (UI Manufaktur).
// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.counting;

/// Total occurrences per key, including singletons. Empty input yields an
/// empty map. Keys must obey D associative-array equality/hash contracts.
size_t[T] frequencies(T)(T[] values) @safe {
    size_t[T] result;
    foreach (value; values)
        ++result[value];
    return result;
}

/// Only repeated keys, mapped to occurrences beyond the first.
/// Expected linear time with ordinary hash distribution.
size_t[T] duplicateCounts(T)(T[] values) @safe {
    auto counts = frequencies(values);
    size_t[T] result;
    foreach (key, count; counts)
        if (count > 1)
            result[key] = count - 1;
    return result;
}

@safe unittest {
    assert(frequencies!int(null).length == 0);
    assert(frequencies([1, 2, 1, 3, 1]) == [1: size_t(3), 2: size_t(1), 3: size_t(1)]);
    assert(frequencies(["a", "b", "a"]) == ["a": size_t(2), "b": size_t(1)]);
    assert(duplicateCounts!int(null).length == 0);
    assert(duplicateCounts([1, 2, 3]).length == 0);
    assert(duplicateCounts([1, 2, 1, 1, 2]) == [1: size_t(2), 2: size_t(1)]);
}

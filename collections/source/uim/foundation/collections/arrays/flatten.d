// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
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

// Copyright (c) 2018-2026 Ozan Nurettin Süel (UI Manufaktur).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.collections.arrays.distinct;

/// Globally deduplicate while retaining the first occurrence of each key.
/// Returns a new outer array; reference-valued elements are shallow copies.
T[] distinctStable(T)(T[] values) @safe {
    bool[T] seen;
    T[] result;
    foreach (value; values) {
        if (value !in seen) {
            seen[value] = true;
            result ~= value;
        }
    }
    return result;
}

/// Map each key to its zero-based positions, in input order.
size_t[][T] indexPositions(T)(T[] values) @safe {
    size_t[][T] result;
    foreach (index, value; values) {
        auto positions = result.get(value, null);
        positions ~= index;
        result[value] = positions;
    }
    return result;
}

@safe unittest {
    assert(distinctStable!int(null).length == 0);
    auto input = [3, 1, 3, 2, 1];
    auto distinct = distinctStable(input);
    assert(distinct == [3, 1, 2]);
    distinct[0] = 99;
    assert(input == [3, 1, 3, 2, 1]);
    assert(distinctStable(["b", "a", "b"]) == ["b", "a"]);
    assert(indexPositions!int(null).length == 0);
    auto positions = indexPositions(input);
    assert(positions[3] == [size_t(0), size_t(2)]);
    assert(positions[1] == [size_t(1), size_t(4)]);
    assert(positions[2] == [size_t(3)]);
    assert(9 !in positions);
}

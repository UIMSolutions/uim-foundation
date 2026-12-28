// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.collections.arrays.deduplicate;

import std.algorithm : uniq;
import std.array : array;
/// Collapse consecutive equal values (legacy behavior), not global duplicates.
T[] deduplicate(T)(T[] values) {
    return values.dup.uniq.array;
}
unittest {
    assert(deduplicate([1, 1, 2, 1, 1]) == [1, 2, 1]);
    assert(deduplicate!int([]).length == 0);
}

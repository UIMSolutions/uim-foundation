// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.collections.maps.set;

/// Return a shallow copy with the entry added or replaced.
V[K] setValue(K,V)(V[K] items, K key, V value) {
    auto result = items.dup;
    result[key] = value;
    return result;
}
unittest {
    auto items = ["a":1];
    auto result = setValue(items,"a",2);
    assert(items["a"]==1 && result["a"]==2);
    result = setValue(items,"b",3);
    assert(result.length==2 && items.length==1);
    int[string] empty;
    assert(setValue(empty,"a",1)["a"]==1);
}

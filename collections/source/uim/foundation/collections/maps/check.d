// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.collections.maps.check;

/// Null and empty are distinct checks.
bool isNull(K,V)(V[K] items) { return items is null; }
bool isEmpty(K,V)(V[K] items) { return items.length == 0; }
bool isSingle(K,V)(V[K] items) { return items.length == 1; }
bool isMulti(K,V)(V[K] items) { return items.length > 1; }
unittest {
    int[string] items;
    assert(isNull(items) && isEmpty(items));
    items["a"] = 0;
    assert(!isNull(items) && isSingle(items));
    items["b"] = 2;
    assert(isMulti(items));
}

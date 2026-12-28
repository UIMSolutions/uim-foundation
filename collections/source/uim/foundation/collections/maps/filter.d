// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.collections.maps.filter;

import std.algorithm : canFind;
import uim.foundation.collections.maps.keys : selectKeys;

/// Returns a shallow copy of entries matching predicate.
/// Iteration order is unspecified.
V[K] filterMap(K,V)(V[K] items, bool delegate(K,V) @safe predicate) {
    V[K] result;
    foreach (key,value; items) if (predicate(key,value)) result[key]=value;
    return result;
}

/// Returns a shallow copy containing only the requested existing keys.
/// Missing and duplicate keys are ignored.
V[K] filterKeys(K,V)(V[K] items, K[] keys) {
    return selectKeys(items,keys);
}

/// Returns a shallow copy containing entries whose values occur in values.
V[K] filterValues(K,V)(V[K] items, V[] values) {
    return filterMap(items,(K key,V value) @safe => values.canFind(value));
}
unittest {
    auto items = ["a":1,"b":2,"c":2];
    assert(filterKeys(items,["a","missing"])==["a":1]);
    assert(filterValues(items,[2])==["b":2,"c":2]);
    assert(filterMap(items,(string k,int v) @safe => v>1).length==2);
    assert(items.length==3);
    assert(filterKeys(items,cast(string[]) null).length==0);
}

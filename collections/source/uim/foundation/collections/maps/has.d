// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.collections.maps.has;

/// True when key exists in items.
bool hasKey(K,V)(V[K] items, K key) { return (key in items) !is null; }

/// True when at least one map value equals search.
bool hasValue(K,V)(V[K] items, V search) {
    foreach (value; items) if (value == search) return true;
    return false;
}

/// True when key exists and its value equals value.
bool hasKeyValue(K,V)(V[K] items, K key, V value) {
    auto found = key in items;
    return found !is null && *found == value;
}

/// True only when every key exists.
/// An empty key array always satisfies this check.
bool hasAllKey(K,V)(V[K] items, K[] keys) {
    foreach (key; keys) if (!hasKey(items,key)) return false;
    return true;
}

/// True when at least one key exists.
/// An empty key array never satisfies this check.
bool hasAnyKey(K,V)(V[K] items, K[] keys) {
    foreach (key; keys) if (hasKey(items,key)) return true;
    return false;
}

/// True only when every value occurs in the map.
/// An empty value array always satisfies this check.
bool hasAllValue(K,V)(V[K] items, V[] values) {
    foreach (value; values) if (!hasValue(items,value)) return false;
    return true;
}

/// True when at least one value occurs in the map.
/// An empty value array never satisfies this check.
bool hasAnyValue(K,V)(V[K] items, V[] values) {
    foreach (value; values) if (hasValue(items,value)) return true;
    return false;
}

/// True when at least one key-value pair satisfies predicate.
bool hasItem(K,V)(V[K] items, bool delegate(K,V) @safe predicate) {
    foreach (key,value; items) if (predicate(key,value)) return true;
    return false;
}
unittest {
    auto items = ["a": 0, "b": 2];
    assert(hasKey(items,"a") && !hasKey(items,"c"));
    assert(hasValue(items,0) && !hasValue(items,1));
    assert(hasKeyValue(items,"a",0) && !hasKeyValue(items,"c",0));
    assert(hasAllKey(items, cast(string[]) null));
    assert(!hasAnyKey(items, cast(string[]) null));
    assert(hasAllKey(items,["a","b"]) && !hasAllKey(items,["a","z"]));
    assert(hasAnyKey(items,["z","b"]));
    assert(hasAllValue(items,[0,2]) && !hasAllValue(items,[0,3]));
    assert(hasAnyValue(items,[1,2]));
    assert(hasItem(items,(string k,int v) @safe => k=="a" && v==0));
}

// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.collections.maps.remove;

import std.algorithm : canFind;
import uim.foundation.collections.maps.keys : omitKeys;
import uim.foundation.collections.maps.filter : filterMap;
/// Non-mutating removal; missing keys are ignored.
V[K] removeKeys(K,V)(V[K] items,K[] keys) {
    return omitKeys(items,keys);
}
V[K] removeValue(K,V)(V[K] items,V[] values) {
    return filterMap(items,(K k,V v) @safe => !values.canFind(v));
}
V[K] removeMap(K,V)(V[K] items,bool delegate(K,V) @safe predicate) {
    return filterMap(items,(K k,V v) @safe => !predicate(k,v));
}
unittest {
    auto items=["a":1,"b":2,"c":2];
    assert(removeKeys(items,["b","missing"])==["a":1,"c":2]);
    assert(removeValue(items,[2])==["a":1]);
    assert(removeMap(items,(string k,int v) @safe => k=="a").length==2);
    assert(items.length==3);
}

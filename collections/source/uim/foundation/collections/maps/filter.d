/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.maps.filter;

import std.algorithm : canFind;
/// Return a shallow copy of matching entries. Iteration order is unspecified.
V[K] filterMap(K,V)(V[K] items, bool delegate(K,V) @safe predicate) {
    V[K] result;
    foreach (key,value; items) if (predicate(key,value)) result[key]=value;
    return result;
}
V[K] filterKeys(K,V)(V[K] items, K[] keys) {
    V[K] result;
    foreach (key; keys) {
        auto found = key in items;
        if (found !is null) result[key]=*found;
    }
    return result;
}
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

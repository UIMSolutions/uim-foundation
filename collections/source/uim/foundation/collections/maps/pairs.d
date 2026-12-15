/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.maps.pairs;

/// Legacy API: each entry is a one-element map; order unspecified.
V[K][] pairs(K,V)(V[K] items) {
    V[K][] result;
    foreach (key,value; items) result ~= [key:value];
    return result;
}
V[K][] pairsMany(K,V)(V[K][] maps) {
    V[K][] result;
    foreach (items; maps) result ~= pairs(items);
    return result;
}
K[] pairKeys(K,V)(V[K][] maps) {
    K[] result;
    foreach (items; maps) result ~= items.keys;
    return result;
}
V[] pairValues(K,V)(V[K][] maps) {
    V[] result;
    foreach (items; maps) result ~= items.values;
    return result;
}
/// Typed alternative without allocating one associative array per entry.
struct MapEntry(K,V) {
    K key;
    V value;
}
MapEntry!(K,V)[] entries(K,V)(V[K] items) {
    MapEntry!(K,V)[] result;
    foreach (key,value; items) result ~= MapEntry!(K,V)(key,value);
    return result;
}
unittest {
    auto items=["a":1,"b":2];
    auto legacy=pairs(items);
    assert(legacy.length==2 && pairKeys(legacy).length==2);
    assert(pairValues(legacy).length==2);
    assert(pairsMany([items,items]).length==4);
    foreach (entry; entries(items)) assert(items[entry.key]==entry.value);
    int[string] empty;
    assert(entries(empty).length==0);
}

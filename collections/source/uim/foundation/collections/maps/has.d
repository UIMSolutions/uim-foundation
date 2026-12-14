/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.maps.has;

bool hasKey(K,V)(V[K] items, K key) { return (key in items) !is null; }
bool hasValue(K,V)(V[K] items, V search) {
    foreach (value; items) if (value == search) return true;
    return false;
}
bool hasKeyValue(K,V)(V[K] items, K key, V value) {
    auto found = key in items;
    return found !is null && *found == value;
}
bool hasAllKey(K,V)(V[K] items, K[] keys) {
    foreach (key; keys) if (!hasKey(items,key)) return false;
    return true;
}
bool hasAnyKey(K,V)(V[K] items, K[] keys) {
    foreach (key; keys) if (hasKey(items,key)) return true;
    return false;
}
bool hasAllValue(K,V)(V[K] items, V[] values) {
    foreach (value; values) if (!hasValue(items,value)) return false;
    return true;
}
bool hasAnyValue(K,V)(V[K] items, V[] values) {
    foreach (value; values) if (hasValue(items,value)) return true;
    return false;
}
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

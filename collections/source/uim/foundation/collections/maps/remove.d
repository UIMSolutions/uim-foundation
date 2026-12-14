/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.maps.remove;

import std.algorithm : canFind;
import uim.foundation.collections.maps.filter : filterMap;
/// Non-mutating removal; missing keys are ignored.
V[K] removeKeys(K,V)(V[K] items,K[] keys) {
    auto result=items.dup;
    foreach (key; keys) result.remove(key);
    return result;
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

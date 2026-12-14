/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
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

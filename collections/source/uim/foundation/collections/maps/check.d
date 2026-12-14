/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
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

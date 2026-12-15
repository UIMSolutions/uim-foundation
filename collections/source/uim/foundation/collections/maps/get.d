/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.maps.get;

/// Return the supplied fallback (T.init by default) only when the key is missing.
V getValue(K,V)(V[K] items, K key, V fallback = V.init) {
    auto found = key in items;
    return found is null ? fallback : *found;
}
/// On failure, leave the output unchanged.
bool tryGetValue(K,V)(V[K] items, K key, ref V result) {
    auto found = key in items;
    if (found is null) return false;
    result = *found;
    return true;
}
unittest {
    auto items = ["a": 0];
    assert(getValue(items, "a", 9) == 0);
    assert(getValue(items, "b", 9) == 9);
    int result = 5;
    assert(!tryGetValue(items, "b", result) && result == 5);
    assert(tryGetValue(items, "a", result) && result == 0);
    int[string] empty;
    assert(getValue(empty, "a", 7) == 7);
}

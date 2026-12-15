/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.maps.every;

/// Callback order is unspecified. Do not structurally mutate the input during iteration.
void every(K,V)(V[K] items,void delegate(K,V) @safe action) {
    foreach (key,value; items) action(key,value);
}
void every(K,V)(V[K] items,void delegate(V) @safe action) {
    foreach (value; items) action(value);
}
void everyKey(K,V)(V[K] items,void delegate(K) @safe action) {
    foreach (key,value; items) action(key);
}
void everyValue(K,V)(V[K] items,void delegate(V) @safe action) {
    foreach (value; items) action(value);
}
unittest {
    auto items=["a":1,"b":2];
    int sum=0;
    every(items,(string k,int v) @safe { sum+=v; });
    assert(sum==3);
    everyValue(items,(int v) @safe { sum+=v; });
    assert(sum==6);
    size_t count=0;
    everyKey(items,(string k) @safe { ++count; });
    assert(count==2);
}

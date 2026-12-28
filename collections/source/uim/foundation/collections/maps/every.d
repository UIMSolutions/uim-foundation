// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.collections.maps.every;

/// Callback order is unspecified. Do not structurally mutate the input during iteration.
/// Calls action once for every key-value pair.
void every(K,V)(V[K] items,void delegate(K,V) @safe action) {
    foreach (key,value; items) action(key,value);
}

/// Calls action once for every value.
void every(K,V)(V[K] items,void delegate(V) @safe action) {
    foreach (value; items) action(value);
}

/// Calls action once for every key.
void everyKey(K,V)(V[K] items,void delegate(K) @safe action) {
    foreach (key,value; items) action(key);
}

/// Calls action once for every value.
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

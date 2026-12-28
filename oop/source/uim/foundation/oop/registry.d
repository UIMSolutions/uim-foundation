// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.oop.registry;
import std.exception : enforce;

/// Explicit instance ownership. No singleton and no implicit synchronization.
final class Registry(K,V) {
    private V[K] items;
    bool register(K key, V value) {
        if (has(key)) return false;
        items[key] = value;
        return true;
    }
    void set(K key, V value) { items[key] = value; }
    bool has(K key) { return (key in items) !is null; }
    bool tryGet(K key, ref V value) {
        auto found = key in items;
        if (found is null) return false;
        value = *found;
        return true;
    }
    V get(K key) {
        auto found = key in items;
        enforce(found !is null, "Registry key not found");
        return *found;
    }
    bool remove(K key) { return items.remove(key); }
    void clear() { items = null; }
    size_t count() { return items.length; }
    K[] keys() { return items.keys; }
}
unittest {
    import std.exception : assertThrown;
    auto first = new Registry!(string,int);
    auto second = new Registry!(string,int);
    assert(first.register("a",0));
    assert(!first.register("a",1));
    assert(first.get("a")==0 && !second.has("a"));
    int value=9;
    assert(!first.tryGet("missing",value) && value==9);
    first.set("a",2);
    assert(first.tryGet("a",value) && value==2);
    assertThrown(first.get("missing"));
    assert(first.remove("a") && !first.remove("a"));
    first.set("b",3);
    first.clear();
    assert(first.count()==0);
}

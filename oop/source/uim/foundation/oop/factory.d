// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.oop.factory;
import uim.foundation.oop.registry : Registry;
import std.exception : enforce;

/// Creation with an explicitly injected callback.
final class Factory(T) {
    alias Creator = T delegate();
    private Creator creator;
    this(Creator createValue) {
        enforce(createValue !is null, "Creator required");
        creator = createValue;
    }
    T create() { return creator(); }
}

/// Keyed creation; duplicate registration rejected, replacement explicit.
final class KeyedFactory(K,V) {
    alias Creator = V delegate();
    private Registry!(K,Creator) registry;
    this() { registry = new Registry!(K,Creator); }
    bool register(K key, Creator creator) {
        enforce(creator !is null, "Creator required");
        return registry.register(key,creator);
    }
    void replace(K key, Creator creator) {
        enforce(creator !is null, "Creator required");
        registry.set(key,creator);
    }
    bool has(K key) { return registry.has(key); }
    bool remove(K key) { return registry.remove(key); }
    V create(K key) { auto creator = registry.get(key); return creator(); }
    bool tryCreate(K key, ref V value) {
        Creator creator;
        if (!registry.tryGet(key,creator)) return false;
        value = creator();
        return true;
    }
}
unittest {
    import std.exception : assertThrown;
    int calls=0;
    auto factory = new Factory!int(() { return ++calls; });
    assert(factory.create()==1 && factory.create()==2);
    assertThrown(new Factory!int(null));
    auto keyed = new KeyedFactory!(int,int);
    assert(keyed.register(1, () => 0));
    assert(!keyed.register(1, () => 2));
    int value=7;
    assert(!keyed.tryCreate(2,value) && value==7);
    assert(keyed.tryCreate(1,value) && value==0);
    keyed.replace(1, () => 3);
    assert(keyed.create(1)==3);
    assertThrown(keyed.create(9));
    assertThrown(keyed.register(3,null));
}

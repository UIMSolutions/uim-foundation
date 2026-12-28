// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.collections.maps.keys;

/// Select existing keys into a new map. Missing keys are ignored.
/// The map is independent; reference-valued entries remain shallow copies.
V[K] selectKeys(K, V)(V[K] source, K[] keys) @safe {
    V[K] result;
    foreach (key; keys)
        if (key in source)
            result[key] = source[key];
    return result;
}

/// Copy the map once, then remove requested keys. Missing keys are ignored.
/// Reference-valued entries remain shallow copies.
V[K] omitKeys(K, V)(V[K] source, K[] keys) @safe {
    auto result = source.dup;
    foreach (key; keys)
        result.remove(key);
    return result;
}

@safe unittest {
    auto source = ["a": 0, "b": 2, "c": 3];
    auto selected = selectKeys(source, ["a", "missing", "a"]);
    assert(selected == ["a": 0]);
    selected["a"] = 99;
    assert(source["a"] == 0);
    auto omitted = omitKeys(source, ["b", "missing", "b"]);
    assert(omitted == ["a": 0, "c": 3]);
    omitted["a"] = 77;
    assert(source.length == 3 && source["a"] == 0);
    string[] empty;
    assert(selectKeys(source, empty).length == 0);
    auto copy = omitKeys(source, empty);
    copy["a"] = 42;
    assert(source["a"] == 0);
    int[string] absent;
    assert(omitKeys(absent, ["a"]).length == 0);
    assert(selectKeys(absent, ["a"]).length == 0);
}

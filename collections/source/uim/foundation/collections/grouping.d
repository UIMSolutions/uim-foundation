// Copyright (c) 2018-2026 Ozan Nurettin Süel (UI Manufaktur).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.collections.grouping;

/// Group projected values by key, including nonadjacent equal keys.
/// Preserves input order within each bucket; map iteration order is unspecified.
/// Selectors are evaluated once per item. Elements are copied shallowly.
auto groupCollect(alias keyOf, alias valueOf, T)(T[] values) @safe {
    alias K = typeof(keyOf(T.init));
    alias V = typeof(valueOf(T.init));
    V[][K] result;
    foreach (item; values) {
        K key = keyOf(item);
        V value = valueOf(item);
        auto bucket = result.get(key, null);
        bucket ~= value;
        result[key] = bucket;
    }
    return result;
}

@safe unittest {
    struct Product {
        string category;
        string name;
    }
    auto products = [Product("A", "first"), Product("B", "second"),
                     Product("A", "third")];
    auto result = groupCollect!(p => p.category, p => p.name)(products);
    assert(result.length == 2);
    assert(result["A"] == ["first", "third"]);
    assert(result["B"] == ["second"]);
    Product[] empty;
    assert(groupCollect!(p => p.category, p => p.name)(empty).length == 0);
}

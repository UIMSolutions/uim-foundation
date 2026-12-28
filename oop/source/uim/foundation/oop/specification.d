// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.oop.specification;
import std.exception : enforce;

/// Reusable predicate. Default value is unassigned and cannot be evaluated.
struct Specification(T) {
    alias Predicate = bool delegate(T);
    private Predicate predicate;
    this(Predicate evaluate) {
        enforce(evaluate !is null, "Predicate required");
        predicate=evaluate;
    }
    bool isAssigned() { return predicate !is null; }
    bool isSatisfiedBy(T value) {
        enforce(isAssigned(), "Unassigned specification");
        return predicate(value);
    }
    Specification andAlso(Specification other) {
        enforce(isAssigned() && other.isAssigned(), "Unassigned specification");
        auto left=predicate, right=other.predicate;
        return Specification((T v) => left(v) && right(v));
    }
    Specification orElse(Specification other) {
        enforce(isAssigned() && other.isAssigned(), "Unassigned specification");
        auto left=predicate, right=other.predicate;
        return Specification((T v) => left(v) || right(v));
    }
    Specification negate() {
        enforce(isAssigned(), "Unassigned specification");
        auto original=predicate;
        return Specification((T v) => !original(v));
    }
}
unittest {
    import std.exception : assertThrown;
    int calls=0;
    auto positive=Specification!int((int x) => x>0);
    auto even=Specification!int((int x) { ++calls; return x%2==0; });
    auto both=positive.andAlso(even);
    assert(!both.isSatisfiedBy(-2) && calls==0);
    assert(both.isSatisfiedBy(2) && calls==1);
    assert(positive.orElse(even).isSatisfiedBy(3) && calls==1);
    assert(positive.negate().isSatisfiedBy(0));
    auto unset=Specification!int.init;
    assertThrown(unset.isSatisfiedBy(1));
}

// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.oop.strategy;
import std.exception : enforce;

/// An explicitly injected algorithm, independent of domain and infrastructure.
struct Strategy(Input,Output) {
    alias Algorithm = Output delegate(Input);
    private Algorithm algorithm;
    this(Algorithm executeValue) {
        enforce(executeValue !is null, "Algorithm required");
        algorithm=executeValue;
    }
    bool isAssigned() { return algorithm !is null; }
    Output execute(Input input) {
        enforce(isAssigned(), "Unassigned strategy");
        return algorithm(input);
    }
}
unittest {
    import std.exception : assertThrown;
    int factor=2;
    auto strategy=Strategy!(int,int)((int x) => x*factor);
    assert(strategy.execute(3)==6);
    factor=4;
    assert(strategy.execute(3)==12);
    auto unset=Strategy!(int,int).init;
    assertThrown(unset.execute(1));
}

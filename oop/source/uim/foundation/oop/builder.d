// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.oop.builder;
import std.exception : enforce;

/// Builder with an explicit initial state and final construction callback.
/// Shallow value semantics: callbacks must manage nested references themselves.
final class Builder(State, Product) {
    private State state;
    private Product delegate(State) finish;
    this(State initial, Product delegate(State) construct) {
        enforce(construct !is null, "Construction callback required");
        state=initial;
        finish=construct;
    }
    Builder configure(void delegate(ref State) change) {
        enforce(change !is null, "Configuration callback required");
        change(state);
        return this;
    }
    Product build() { return finish(state); }
}
unittest {
    struct Settings { int size; string name; }
    auto builder = new Builder!(Settings,string)(Settings.init,
        (Settings s) { import std.exception : enforce; enforce(s.size>0); return s.name; });
    import std.exception : assertThrown;
    assertThrown(builder.build());
    builder.configure((ref Settings s) { s.size=1; s.name="A"; });
    assert(builder.build()=="A");
    builder.configure((ref Settings s) { s.name="B"; });
    assert(builder.build()=="B");
}

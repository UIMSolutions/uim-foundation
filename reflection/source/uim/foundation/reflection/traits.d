// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.reflection.traits;
import std.traits : isCallable, Unqual, isInstanceOf;
import std.typecons : Nullable;

/// Legacy broad symbol predicate, including constants and static variables.
/// Use fieldNames for actual aggregate instance fields.
template isField(alias symbol) {
    enum isField = !is(symbol) && !isCallable!symbol &&
        __traits(compiles, { alias Temp = typeof(symbol); }) &&
        !__traits(isTemplate, symbol);
}
/// Recognize Phobos Nullable specifically, not arbitrary lookalike protocols.
enum isNullable(T) = isInstanceOf!(Nullable, Unqual!T);

unittest {
    struct Sample {
        int value;
        static int staticValue;
        enum constant = 1;
        int propertyValue() @property { return 1; }
    }
    static assert(isField!(Sample.value));
    static assert(isField!(Sample.staticValue));
    static assert(isField!(Sample.constant));
    static assert(!isField!(Sample.propertyValue));
    static assert(!isField!int);
    static assert(isNullable!(Nullable!int));
    static assert(isNullable!(const(Nullable!string)));
    static assert(!isNullable!int);
}

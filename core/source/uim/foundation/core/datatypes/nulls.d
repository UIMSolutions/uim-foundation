// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.core.datatypes.nulls;
import std.traits : isFloatingPoint;

/// Typed default; floating point defaults retain legacy zero semantics.
/// This is not a nullable-value abstraction.
T Null(T)() {
    static if (isFloatingPoint!T) return T(0);
    else return T.init;
}
unittest {
    import std.uuid : UUID;
    static assert(is(typeof(Null!ubyte()) == ubyte));
    static assert(is(typeof(Null!long()) == long));
    static assert(is(typeof(Null!double()) == double));
    assert(Null!bool() == false);
    assert(Null!double() == 0);
    assert(Null!string() is null);
    assert(Null!(int[])() is null);
    assert(Null!UUID() == UUID.init);
    assert(Null!Object() is null);
}

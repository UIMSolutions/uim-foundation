/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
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

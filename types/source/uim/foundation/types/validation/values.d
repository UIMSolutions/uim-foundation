// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.types.validation.values;
import std.traits : isIntegral, isFloatingPoint;
import std.math : isFinite;
import std.exception : enforce;

/// Default is explicitly unassigned; empty text is never a valid assigned value.
struct NonEmptyString {
    private string data;
    this(string value) {
        enforce(value.length != 0, "Empty string");
        data = value;
    }
    bool isAssigned() const pure nothrow @nogc { return data.length != 0; }
    string value() const { enforce(isAssigned(), "Unassigned string"); return data; }
}

/// Default is unassigned. Only finite strictly positive values can be assigned.
struct Positive(T) if (isIntegral!T || isFloatingPoint!T) {
    private T data = 0;
    private bool assigned = false;
    this(T value) {
        static if (isFloatingPoint!T) enforce(isFinite(value), "Nonfinite value");
        enforce(value > 0, "Value must be positive");
        data = value;
        assigned = true;
    }
    bool isAssigned() const pure nothrow @nogc { return assigned; }
    T value() const { enforce(assigned, "Unassigned positive value"); return data; }
}

/// Default zero is valid. Only finite nonnegative values are supported.
struct NonNegative(T) if (isIntegral!T || isFloatingPoint!T) {
    private T data = 0;
    this(T value) {
        static if (isFloatingPoint!T) enforce(isFinite(value), "Nonfinite value");
        enforce(value >= 0, "Value must be nonnegative");
        data = value;
    }
    T value() const pure nothrow @nogc { return data; }
}
unittest {
    import std.exception : assertThrown;
    assert(!NonEmptyString.init.isAssigned());
    assert(NonEmptyString("abc").value() == "abc");
    assertThrown(NonEmptyString(""));
    assertThrown(NonEmptyString.init.value());
    assert(!Positive!int.init.isAssigned());
    assert(Positive!int(1).value() == 1);
    assertThrown(Positive!int(0));
    assertThrown(Positive!double(double.infinity));
    assertThrown(Positive!int.init.value());
    assert(NonNegative!double.init.value() == 0);
    assertThrown(NonNegative!int(-1));
    assertThrown(NonNegative!double(double.nan));
}

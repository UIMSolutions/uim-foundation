// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.types.numeric.range;
import std.traits : isIntegral, isFloatingPoint;
import std.math : isFinite;
import std.exception : enforce;

/// Closed, finite numeric interval. Default is the valid interval [0,0].
struct NumericRange(T) if (isIntegral!T || isFloatingPoint!T) {
    private T lower = 0;
    private T upper = 0;
    this(T minimum, T maximum) {
        static if (isFloatingPoint!T)
            enforce(isFinite(minimum) && isFinite(maximum), "Nonfinite range endpoint");
        enforce(minimum <= maximum, "Reversed range");
        lower = minimum;
        upper = maximum;
    }
    T minimum() const pure nothrow @nogc { return lower; }
    T maximum() const pure nothrow @nogc { return upper; }
    bool contains(T value) const pure nothrow @nogc {
        return value >= lower && value <= upper;
    }
}
unittest {
    import std.exception : assertThrown;
    auto range = NumericRange!int(-2,3);
    assert(range.contains(-2) && range.contains(3) && !range.contains(4));
    assert(NumericRange!double.init.contains(0));
    assert(!NumericRange!double(0,1).contains(double.nan));
    assertThrown(NumericRange!int(2,1));
    assertThrown(NumericRange!double(0,double.infinity));
}

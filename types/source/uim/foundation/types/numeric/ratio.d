// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.types.numeric.ratio;
import uim.foundation.types.numeric.decimal : FixedDecimal, RoundingMode;
import std.exception : enforce;

/// Exact signed numerator with positive denominator. Default is 0/1.
/// Fractions are not canonicalized; no equality/hash contract for equivalent fractions.
struct Ratio {
    private long n = 0;
    private long d = 1;
    this(long numerator, long denominator) {
        enforce(denominator > 0, "Ratio denominator must be positive");
        n = numerator;
        d = denominator;
    }
    long numerator() const pure nothrow @nogc { return n; }
    long denominator() const pure nothrow @nogc { return d; }
    FixedDecimal!Scale apply(uint Scale)(FixedDecimal!Scale value, RoundingMode mode) const {
        return value.multiplyRatio(n, d, mode);
    }
}
unittest {
    import std.exception : assertThrown;
    assert(Ratio.init.denominator == 1);
    auto ratio = Ratio(1, 3);
    assert(ratio.apply(FixedDecimal!2.parse("1"), RoundingMode.halfEven).raw == 33);
    assert(ratio.apply(FixedDecimal!2.parse("1"), RoundingMode.ceiling).raw == 34);
    assertThrown(Ratio(1, 0));
    assertThrown(Ratio(1, -2));
}

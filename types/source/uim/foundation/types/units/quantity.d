// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.types.units.quantity;

import uim.foundation.types.units.unit : isUnit;
import uim.foundation.types.numeric.decimal : FixedDecimal, RoundingMode, DecimalException;
import std.bigint : BigInt;
import std.conv : to;
import std.exception : enforce;

/// Signed fixed-decimal quantity. Same-unit arithmetic only.
struct Quantity(U, uint Scale = 6) if (isUnit!U && Scale <= 18) {
    alias UnitType = U;
    alias Value = FixedDecimal!Scale;
    Value value;
    enum unitSymbol = U.symbol;

    static Quantity parse(string text) { return Quantity(Value.parse(text)); }
    string toString() const { return value.toString() ~ " " ~ U.symbol; }

    Quantity opBinary(string op)(Quantity other) const if (op == "+" || op == "-") {
        static if (op == "+") return Quantity(value + other.value);
        else return Quantity(value - other.value);
    }

    /// Convert using a reduced exact rational factor and one rounding step.
    /// Factors that cannot fit a signed 64-bit integer after reduction are rejected.
    Quantity!(Target, Scale) convert(Target)(RoundingMode mode) const
    if (isUnit!Target && U.dimension == Target.dimension) {
        BigInt n = BigInt(U.numerator) * Target.denominator;
        BigInt d = BigInt(U.denominator) * Target.numerator;
        BigInt a = n, b = d;
        while (b != 0) { BigInt remainder = a % b; a = b; b = remainder; }
        n /= a;
        d /= a;
        enforce!DecimalException(n <= BigInt(long.max) && d <= BigInt(long.max),
            "Reduced unit conversion factor exceeds supported range");
        return Quantity!(Target, Scale)(value.multiplyRatio(n.to!long, d.to!long, mode));
    }
}

unittest {
    import uim.foundation.types.units.unit : Meter, Kilometer, Kilogram, Gram, Hour, Minute, Unit, Dimension;
    import std.exception : assertThrown;
    auto distance = Quantity!Meter.parse("1500");
    auto km = distance.convert!Kilometer(RoundingMode.halfEven);
    assert(km.value.raw == 1_500_000);
    assert(km.toString() == "1.500000 km");
    assert(km.convert!Meter(RoundingMode.halfEven).value.raw == distance.value.raw);
    assert((distance + Quantity!Meter.parse("2")).value.raw == 1_502_000_000);
    assert(Quantity!Kilogram.parse("75.5").convert!Gram(RoundingMode.halfEven).value.toString() == "75500.000000");
    assert(Quantity!Hour.parse("1.5").convert!Minute(RoundingMode.halfEven).value.toString() == "90.000000");
    static assert(!__traits(compiles, distance.convert!Kilogram(RoundingMode.halfEven)));
    static assert(!__traits(compiles, distance + Quantity!Kilogram.init));
    static assert(!__traits(compiles, distance + km));
    alias ThirdMeter = Unit!(Dimension.length, "third-m", 1, 3);
    auto third = Quantity!(ThirdMeter, 2).parse("1");
    assert(third.convert!Meter(RoundingMode.halfEven).value.raw == 33);
    assert(third.convert!Meter(RoundingMode.ceiling).value.raw == 34);
    assert(Quantity!(Meter, 2).parse("-1.25").convert!Kilometer(RoundingMode.floor).value.raw == -1);
    assertThrown!DecimalException(Quantity!Kilometer(FixedDecimal!6.fromRaw(long.max)).convert!Meter(RoundingMode.halfEven));
}

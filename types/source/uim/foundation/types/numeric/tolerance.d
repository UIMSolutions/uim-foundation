// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.types.numeric.tolerance;
import uim.foundation.types.numeric.decimal : FixedDecimal;
import std.bigint : BigInt;
import std.exception : enforce;

/// Symmetric absolute tolerance for exact decimals. Default permits no deviation.
struct Tolerance(uint Scale = 6) if (Scale <= 18) {
    alias Value = FixedDecimal!Scale;
    private Value deviation;
    this(Value maximumDeviation) {
        enforce(maximumDeviation.raw >= 0, "Negative tolerance");
        deviation = maximumDeviation;
    }
    Value maximumDeviation() const { return deviation; }
    bool contains(Value expected, Value actual) const {
        BigInt delta = BigInt(expected.raw) - actual.raw;
        if (delta < 0) delta = -delta;
        return delta <= BigInt(deviation.raw);
    }
}
unittest {
    import std.exception : assertThrown;
    alias D = FixedDecimal!2;
    auto tolerance = Tolerance!2(D.parse("0.05"));
    assert(tolerance.contains(D.parse("1"), D.parse("1.05")));
    assert(!tolerance.contains(D.parse("1"), D.parse("1.06")));
    assert(!tolerance.contains(D.fromRaw(long.min), D.fromRaw(long.max)));
    assertThrown(Tolerance!2(D.parse("-0.01")));
}

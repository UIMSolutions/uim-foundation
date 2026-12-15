// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.types.numeric.decimal;

import std.bigint : BigInt;
import std.conv : to;
import std.exception : enforce;

enum RoundingMode { towardZero, awayFromZero, floor, ceiling, halfUp, halfEven }

class DecimalException : Exception {
    this(string message, string file = __FILE__, size_t line = __LINE__) {
        super(message, file, line);
    }
}

private BigInt power10(uint exponent) {
    BigInt result = 1;
    foreach (i; 0 .. exponent) result *= 10;
    return result;
}

private long checkedLong(BigInt value) {
    enforce!DecimalException(value >= BigInt(long.min) && value <= BigInt(long.max),
        "Decimal coefficient overflow");
    return value.to!long;
}

private BigInt roundedDivide(BigInt numerator, BigInt denominator, RoundingMode mode) {
    enforce!DecimalException(denominator != 0, "Division by zero");
    if (denominator < 0) { numerator = -numerator; denominator = -denominator; }
    const negative = numerator < 0;
    BigInt magnitude = negative ? -numerator : numerator;
    BigInt quotient = magnitude / denominator;
    BigInt remainder = magnitude % denominator;
    bool increment = false;
    if (remainder != 0) {
        final switch (mode) {
            case RoundingMode.towardZero: break;
            case RoundingMode.awayFromZero: increment = true; break;
            case RoundingMode.floor: increment = negative; break;
            case RoundingMode.ceiling: increment = !negative; break;
            case RoundingMode.halfUp: increment = remainder * 2 >= denominator; break;
            case RoundingMode.halfEven:
                increment = remainder * 2 > denominator ||
                    (remainder * 2 == denominator && quotient % 2 != 0);
                break;
        }
    }
    if (increment) ++quotient;
    return negative ? -quotient : quotient;
}

/// Signed 64-bit coefficient, fixed compile-time scale; no implicit floating conversion.
struct FixedDecimal(uint Scale) if (Scale <= 18) {
    private long coefficient;
    enum uint scale = Scale;

    static FixedDecimal fromRaw(long raw) {
        FixedDecimal result;
        result.coefficient = raw;
        return result;
    }
    long raw() const pure nothrow @nogc { return coefficient; }

    /// Strict ASCII decimal syntax, at most Scale fractional digits, no exponent.
    static FixedDecimal parse(string text) {
        enforce!DecimalException(text.length > 0 && text.length <= 64, "Invalid decimal length");
        size_t pos = 0;
        bool negative = false;
        if (text[0] == '-' || text[0] == '+') {
            negative = text[0] == '-'; ++pos;
        }
        BigInt magnitude = 0;
        uint fractional = 0;
        size_t wholeDigits = 0;
        bool dot = false;
        for (; pos < text.length; ++pos) {
            char c = text[pos];
            if (c == '.' && !dot && wholeDigits > 0) { dot = true; continue; }
            enforce!DecimalException(c >= '0' && c <= '9', "Invalid decimal syntax");
            if (dot) {
                enforce!DecimalException(fractional < Scale, "Too many fractional digits");
                ++fractional;
            } else ++wholeDigits;
            magnitude = magnitude * 10 + (c - '0');
        }
        enforce!DecimalException(wholeDigits > 0 && (!dot || fractional > 0), "Missing decimal digits");
        magnitude *= power10(Scale - fractional);
        return fromRaw(checkedLong(negative ? -magnitude : magnitude));
    }

    string toString() const {
        // BigInt handles the magnitude of long.min safely.
        BigInt magnitude = coefficient;
        if (magnitude < 0) magnitude = -magnitude;
        string digits = magnitude.to!string;
        static if (Scale > 0) {
            while (digits.length <= Scale) digits = "0" ~ digits;
            digits = digits[0 .. $ - Scale] ~ "." ~ digits[$ - Scale .. $];
        }
        return coefficient < 0 ? "-" ~ digits : digits;
    }

    FixedDecimal opBinary(string op)(FixedDecimal other) const if (op == "+" || op == "-") {
        static if (op == "+") return fromRaw(checkedLong(BigInt(coefficient) + other.coefficient));
        else return fromRaw(checkedLong(BigInt(coefficient) - other.coefficient));
    }
    FixedDecimal opUnary(string op)() const if (op == "-") {
        return fromRaw(checkedLong(-BigInt(coefficient)));
    }
    int opCmp(ref const FixedDecimal other) const pure nothrow @nogc {
        return coefficient < other.coefficient ? -1 : (coefficient > other.coefficient ? 1 : 0);
    }
    bool opEquals(ref const FixedDecimal other) const pure nothrow @nogc {
        return coefficient == other.coefficient;
    }
    FixedDecimal multiply(FixedDecimal other, RoundingMode mode) const {
        return fromRaw(checkedLong(roundedDivide(BigInt(coefficient) * other.coefficient,
            power10(Scale), mode)));
    }
    FixedDecimal divide(FixedDecimal other, RoundingMode mode) const {
        return fromRaw(checkedLong(roundedDivide(BigInt(coefficient) * power10(Scale),
            BigInt(other.coefficient), mode)));
    }
    /// Multiply by an exact rational factor, rounding once at the final scale.
    FixedDecimal multiplyRatio(long numerator, long denominator, RoundingMode mode) const {
        return fromRaw(checkedLong(roundedDivide(BigInt(coefficient) * numerator,
            BigInt(denominator), mode)));
    }
    FixedDecimal!Target rescale(uint Target)(RoundingMode mode) const if (Target <= 18) {
        static if (Target >= Scale)
            return FixedDecimal!Target.fromRaw(checkedLong(BigInt(coefficient) * power10(Target - Scale)));
        else
            return FixedDecimal!Target.fromRaw(checkedLong(roundedDivide(BigInt(coefficient),
                power10(Scale - Target), mode)));
    }
}

/// Initial Foundation default: six decimal places, not an arbitrary-precision decimal.
alias Decimal = FixedDecimal!6;

unittest {
    import std.exception : assertThrown;
    alias D = FixedDecimal!2;
    auto a = D.parse("0.10"), b = D.parse("0.20");
    assert((a+b).toString() == "0.30");
    assert((b-a).raw == 10);
    assert(D.init.toString() == "0.00");
    assert(D.fromRaw(long.min).toString() == "-92233720368547758.08");
    assert(D.parse("-92233720368547758.08").raw == long.min);
    assert(D.parse("92233720368547758.07").raw == long.max);
    assertThrown!DecimalException(D.parse("92233720368547758.08"));
    assertThrown!DecimalException(D.fromRaw(long.max)+D.fromRaw(1));
    assertThrown!DecimalException(-D.fromRaw(long.min));
    assertThrown!DecimalException(D.parse("1.234"));
    assertThrown!DecimalException(D.parse("1."));
    assertThrown!DecimalException(D.parse(".1"));
    assertThrown!DecimalException(D.parse("1e2"));
    assertThrown!DecimalException(D.parse(" 1"));
    assert(D.parse("-0.00").raw == 0);
    assert(D.parse("1.25").multiply(D.parse("2.00"), RoundingMode.halfEven).raw == 250);
    assert(D.parse("1").divide(D.parse("8"), RoundingMode.halfEven).raw == 12);
    assert(D.parse("1").divide(D.parse("8"), RoundingMode.halfUp).raw == 13);
    assert(D.parse("-1").divide(D.parse("8"), RoundingMode.floor).raw == -13);
    assert(D.parse("-1").divide(D.parse("8"), RoundingMode.ceiling).raw == -12);
    assert(D.parse("-1").divide(D.parse("8"), RoundingMode.awayFromZero).raw == -13);
    assert(D.parse("-1").divide(D.parse("8"), RoundingMode.towardZero).raw == -12);
    assertThrown!DecimalException(D.parse("1").divide(D.init,RoundingMode.halfEven));
    assert(D.parse("1.25").rescale!1(RoundingMode.halfEven).raw == 12);
    assert(D.parse("1.35").rescale!1(RoundingMode.halfEven).raw == 14);
    assert(D.parse("1.25").rescale!3(RoundingMode.halfEven).raw == 1250);
}

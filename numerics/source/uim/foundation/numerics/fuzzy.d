// Copyright (c) 2018-2026 Ozan Nurettin Süel (UI Manufaktur).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.numerics.fuzzy;

import std.math : isFinite;
import uim.foundation.numerics.ranges : tryNormalize;

/// Valid finite membership degree.
bool isMembership(double degree) @safe pure nothrow @nogc {
    return isFinite(degree) && degree >= 0 && degree <= 1;
}

/// Checked complement, without silently treating missing data as zero.
bool tryComplement(double degree, out double result) @safe pure nothrow @nogc {
    result = double.nan;
    if (!isMembership(degree)) return false;
    result = 1 - degree;
    return true;
}

/// Triangle with optional shoulders; all-equal knots are invalid.
bool tryTriangularMembership(double value, double left, double peak, double right,
                             out double result) @safe pure nothrow @nogc {
    return tryTrapezoidalMembership(value, left, peak, peak, right, result);
}

/// Trapezoid with optional shoulders; a nonzero support interval is required.
bool tryTrapezoidalMembership(double value, double left, double leftTop,
                              double rightTop, double right, out double result)
    @safe pure nothrow @nogc {
    result = double.nan;
    if (!isFinite(value) || !isFinite(left) || !isFinite(leftTop) ||
        !isFinite(rightTop) || !isFinite(right) ||
        left >= right || left > leftTop || leftTop > rightTop || rightTop > right)
        return false;
    if (value >= leftTop && value <= rightTop) {
        result = 1;
        return true;
    }
    if (value <= left || value >= right) {
        result = 0;
        return true;
    }
    if (value < leftTop)
        return tryNormalize(value, left, leftTop, result);
    double degree;
    if (!tryNormalize(value, rightTop, right, degree)) return false;
    result = 1 - degree;
    return true;
}

@safe unittest {
    import std.math : isNaN;
    double result;
    assert(isMembership(0) && isMembership(1) && isMembership(0.5));
    assert(!isMembership(double.nan) && !isMembership(double.infinity));
    assert(!isMembership(-0.1) && !isMembership(1.1));
    assert(tryComplement(0.25, result) && result == 0.75);
    assert(!tryComplement(double.nan, result) && isNaN(result));
    assert(tryTriangularMembership(2.5, 0, 5, 10, result) && result == 0.5);
    assert(tryTriangularMembership(7.5, 0, 5, 10, result) && result == 0.5);
    assert(tryTriangularMembership(0, 0, 0, 10, result) && result == 1);
    assert(tryTriangularMembership(10, 0, 10, 10, result) && result == 1);
    assert(!tryTriangularMembership(1, 1, 1, 1, result) && isNaN(result));
    assert(tryTrapezoidalMembership(5, 0, 2, 8, 10, result) && result == 1);
    assert(tryTrapezoidalMembership(9, 0, 2, 8, 10, result) && result == 0.5);
    assert(tryTrapezoidalMembership(-1, 0, 2, 8, 10, result) && result == 0);
    assert(!tryTrapezoidalMembership(5, 0, 8, 2, 10, result) && isNaN(result));
    assert(!tryTrapezoidalMembership(double.infinity, 0, 2, 8, 10, result) && isNaN(result));
}

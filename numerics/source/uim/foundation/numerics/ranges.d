// Copyright (c) 2018-2026 Ozan Nurettin Süel (UI Manufaktur).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.numerics.ranges;

import std.math : isFinite;

/// Normalize finite values to [0, 1], saturating outside the input interval.
/// Invalid inputs return false and reset result to NaN, including in release mode.
bool tryNormalize(double value, double lower, double upper, out double result)
    @safe pure nothrow @nogc {
    result = double.nan;
    if (!isFinite(value) || !isFinite(lower) || !isFinite(upper) || lower >= upper)
        return false;
    if (value <= lower) {
        result = 0;
        return true;
    }
    if (value >= upper) {
        result = 1;
        return true;
    }
    // Halving before subtraction avoids overflow for opposite extreme bounds.
    if (lower < 0 && upper > 0 && upper > double.max + lower)
        result = (value * 0.5 - lower * 0.5) / (upper * 0.5 - lower * 0.5);
    else
        result = (value - lower) / (upper - lower);
    if (result < 0) result = 0;
    if (result > 1) result = 1;
    return true;
}

/// Map finite input to a finite, strictly increasing output interval.
/// Saturates at the endpoints. No implicit integral conversion or rounding.
bool tryMapRange(double value, double lower, double upper,
                 double targetLower, double targetUpper, out double result)
    @safe pure nothrow @nogc {
    result = double.nan;
    if (!isFinite(targetLower) || !isFinite(targetUpper) || targetLower >= targetUpper)
        return false;
    double degree;
    if (!tryNormalize(value, lower, upper, degree))
        return false;
    if (degree == 0) result = targetLower;
    else if (degree == 1) result = targetUpper;
    else if (targetLower < 0 && targetUpper > 0)
        result = (1 - degree) * targetLower + degree * targetUpper;
    else
        result = targetLower + degree * (targetUpper - targetLower);
    if (!isFinite(result)) {
        result = double.nan;
        return false;
    }
    if (result < targetLower) result = targetLower;
    if (result > targetUpper) result = targetUpper;
    return true;
}

@safe unittest {
    import std.math : isNaN;
    double result;
    assert(tryNormalize(15, 10, 20, result) && result == 0.5);
    assert(tryNormalize(0, 10, 20, result) && result == 0);
    assert(tryNormalize(30, 10, 20, result) && result == 1);
    assert(tryNormalize(0, -double.max, double.max, result) && result == 0.5);
    assert(!tryNormalize(double.nan, 0, 1, result) && isNaN(result));
    assert(!tryNormalize(double.infinity, 0, 1, result) && isNaN(result));
    assert(!tryNormalize(0, -double.infinity, 1, result) && isNaN(result));
    assert(!tryNormalize(0, 1, 1, result) && isNaN(result));
    assert(!tryNormalize(0, 2, 1, result) && isNaN(result));
    assert(tryMapRange(15, 10, 20, 0, 100, result) && result == 50);
    assert(tryMapRange(0.5, 0, 1, -double.max, double.max, result) && result == 0);
    assert(tryMapRange(-1, 0, 1, -10, 10, result) && result == -10);
    assert(tryMapRange(2, 0, 1, -10, 10, result) && result == 10);
    assert(!tryMapRange(0, 0, 1, 5, 5, result) && isNaN(result));
    assert(!tryMapRange(0, 0, 1, 0, double.infinity, result) && isNaN(result));
}

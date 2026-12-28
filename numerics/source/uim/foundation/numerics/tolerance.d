// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.numerics.tolerance;
import std.math : isFinite, abs;

/// Validate finite, nonnegative absolute and relative tolerances.
bool validTolerance(real absoluteTolerance,real relativeTolerance=0)
    @safe pure nothrow @nogc {
    return isFinite(absoluteTolerance)&&absoluteTolerance>=0&&
        isFinite(relativeTolerance)&&relativeTolerance>=0;
}
/// Symmetric approximate comparison. Invalid inputs return false.
/// Relative distance uses the larger operand magnitude; no narrowing to double.
bool approximatelyEqual(real actual,real expected,real absoluteTolerance,
    real relativeTolerance=0) @safe pure nothrow @nogc {
    if(!validTolerance(absoluteTolerance,relativeTolerance)||
        !isFinite(actual)||!isFinite(expected))return false;
    if(actual==expected)return true;
    auto scale=abs(actual)>abs(expected)?abs(actual):abs(expected);
    auto difference=abs(actual-expected);
    if(difference<=absoluteTolerance)return true;
    if(relativeTolerance==0||scale==0)return false;
    // Use direct subtraction where representable, avoiding premature rounding
    // of individually normalized operands. Otherwise normalize before subtraction.
    auto relativeDistance=isFinite(difference)?difference/scale:
        abs(actual/scale-expected/scale);
    return relativeDistance<=relativeTolerance;
}
unittest {
    assert(validTolerance(0,0));
    assert(!validTolerance(-1,0));
    assert(!validTolerance(0,real.infinity));
    assert(approximatelyEqual(0.1L+0.2L,0.3L,0.00001L));
    assert(approximatelyEqual(100,101,0,0.01L));
    assert(!approximatelyEqual(100,101,0,0.001L));
    assert(!approximatelyEqual(real.nan,real.nan,1));
    assert(!approximatelyEqual(real.infinity,real.infinity,1));
    assert(!approximatelyEqual(1,1,-1));
    assert(!approximatelyEqual(real.max,-real.max,real.max,1));
    assert(approximatelyEqual(real.max,-real.max,0,2));
    assert(!approximatelyEqual(1,1+real.epsilon,0,0));
    assert(approximatelyEqual(0,-0.0L,0));
}

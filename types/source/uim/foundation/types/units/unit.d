// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.types.units.unit;

/// Distinct dimensions are intentionally incompatible.
enum Dimension { length, mass, duration, volume, count }

/// Scale relative to the dimension's reference unit: m, kg, s, L, piece.
/// Positive rational factors only; no affine conversions.
struct Unit(Dimension D, string Symbol, long Numerator = 1, long Denominator = 1)
if (Symbol.length > 0 && Numerator > 0 && Denominator > 0) {
    enum dimension = D;
    enum symbol = Symbol;
    enum numerator = Numerator;
    enum denominator = Denominator;
}

import std.traits : isInstanceOf;
enum isUnit(T) = isInstanceOf!(Unit, T);

alias Meter = Unit!(Dimension.length, "m");
alias Kilometer = Unit!(Dimension.length, "km", 1000);
alias Centimeter = Unit!(Dimension.length, "cm", 1, 100);
alias Millimeter = Unit!(Dimension.length, "mm", 1, 1000);
alias Kilogram = Unit!(Dimension.mass, "kg");
alias Gram = Unit!(Dimension.mass, "g", 1, 1000);
alias Tonne = Unit!(Dimension.mass, "t", 1000);
alias Second = Unit!(Dimension.duration, "s");
alias Minute = Unit!(Dimension.duration, "min", 60);
alias Hour = Unit!(Dimension.duration, "h", 3600);
alias Liter = Unit!(Dimension.volume, "L");
alias Milliliter = Unit!(Dimension.volume, "mL", 1, 1000);
alias CubicMeter = Unit!(Dimension.volume, "m3", 1000);
alias Piece = Unit!(Dimension.count, "pc");

unittest {
    static assert(isUnit!Meter && !isUnit!int);
    static assert(Meter.dimension == Kilometer.dimension);
    static assert(Meter.dimension != Kilogram.dimension);
    static assert(!__traits(compiles, Unit!(Dimension.mass, "bad", 0)));
}

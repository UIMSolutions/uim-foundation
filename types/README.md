# uim-foundation:types

Experimental portable types. No external dependencies. Geographic calculations use a spherical Earth approximation and degrees/meters, not ellipsoidal geodesy; altitude is not included in distance. Public coordinate fields can hold invalid values; validate first. Colors provide RGBA, RGBA8 and HSVA conversion; nonfinite hue and NaN channels normalize to zero. Time uses Phobos SysTime, explicit UTC for Unix seconds; ISO input without zone follows Phobos local-time behavior. JSON adapters excluded. Money and checked nanosecond timestamps are not implemented.

Build/test: `dub build :types --compiler=ldc2`, `dub test :types --compiler=ldc2`.

## Numeric types

`FixedDecimal!Scale`, `Decimal` (scale 6), `RoundingMode`, `DecimalException`, and `NumericRange!T` are experimental. See [Decimal Specification 0.1](../docs/architecture/decimal-specification-0.1.md). Exact fixed-point arithmetic with checked final coefficients and explicit rounding for multiply/divide/rescale; no binary float conversion.

## Quantities and units

`Quantity!Meter.parse("1500").convert!Kilometer(RoundingMode.halfEven)` yields 1.500000 km. Same-dimension explicit conversions and same-unit arithmetic only. See [Quantity and Units Specification 0.1](../docs/architecture/quantity-units-specification-0.1.md).

## Extended value types

Strong UUID Identifier tags, signed Percentage points, exact Ratio factors, absolute decimal Tolerance, NonEmptyString, Positive and NonNegative. Identifier, NonEmptyString and Positive default to explicit unassigned states; access rejects them. NonNegative and Tolerance default to zero. See [Value Types Specification 0.1](../docs/architecture/value-types-specification-0.1.md).

# Quantity and Units Specification 0.1

Experimental technical contract. Quantity!(Unit, Scale) stores FixedDecimal!Scale; default scale six, signed values allowed. Unit tags contain dimension, symbol and positive rational factor relative to reference units (metre, kilogram, second, litre, piece). Fourteen built-in unit tags. Custom tags are supported; symbols are not globally registered or guaranteed unique.

Conversion factor is source numerator × target denominator / (source denominator × target numerator). Reduce using exact BigInt arithmetic; reject factors exceeding signed 64-bit bounds after reduction. FixedDecimal.multiplyRatio applies the rational factor with exact intermediate arithmetic and one explicitly chosen rounding step. Final coefficient overflow throws DecimalException. Conversion preserves scale; no implicit floating arithmetic.

Different dimensions cannot convert or add. Addition/subtraction require identical unit and scale; convert explicitly first. No dimensional multiplication, affine temperature, currency, density-dependent conversion, unit parsing, fractional-piece validation or automatic business rounding. These are separate design decisions. Negative quantities are permitted technically; domain rules enforce nonnegative values where required. No external dependencies.

Tests cover round trips, rational rounding, invalid dimensions, mixed-unit addition, overflow. Existing Decimal spec remains valid; multiplyRatio is an additive API extension. No Framework or AIS changes.

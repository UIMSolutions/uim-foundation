# UIM Decimal Specification 0.1

Status: experimental technical contract, not an AIS language specification or accounting certification.

- Representation: signed 64-bit coefficient c, compile-time scale s in [0,18], exact value c × 10^-s. FixedDecimal!s. Default Decimal alias uses s=6 (provisional). Range at scale 6: -9223372036854.775808 through 9223372036854.775807.
- Default is zero. No NaN, infinity, signed zero, binary floating input, or implicit mixed-scale arithmetic.
- Input: ASCII [+-]?[0-9]+(\.[0-9]+)?; no whitespace/exponents; at most s fractional digits, maximum 64 input bytes. Reject excess digits rather than silently round.
- Output: canonical ASCII sign when negative, integer part, dot and exactly s digits (no dot at scale zero). Use string serialization to preserve precision. No locale dependence.
- Addition, subtraction and negation exact; coefficient overflow throws DecimalException. Multiplication and division require explicit rounding and return same scale. Rescale requires explicit rounding for both scale directions. Divide by zero throws DecimalException. BigInt intermediates avoid fixed-width overflow; final coefficient checked.
- Rounding: towardZero truncates magnitude; awayFromZero increments magnitude for any remainder; floor toward negative infinity; ceiling toward positive infinity; halfUp nearest with ties away from zero; halfEven nearest with ties to even coefficient.
- No implicit currency, tax, measurement or business rounding policy. Consumers must select scale and rounding. No claims of arbitrary precision, IEEE decimal interchange, SQL DECIMAL(38), or allocation-free operations. BigInt is Phobos; no external package required.
- NumericRange is a closed finite interval for built-in integral or floating types, not yet Decimal.

Release gates: compiler matrix, boundaries, negative values, ties, overflow, parse rejection, division by zero, rescale. Future: property tests, performance, serialization adapters, arbitrary precision evaluation, checked integer primitives and quantity design.

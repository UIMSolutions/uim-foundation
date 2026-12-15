# Extended Value Types Specification 0.1

Experimental. Identifier!Tag wraps UUID; distinct string tags produce distinct types, no implicit conversion. Nil UUID is reserved for unassigned default; explicit construction rejects nil. No ordering or persistent hash contract. Tag names must be governed by consumers.

Percentage!Scale stores signed percentage points; 100 means one, values beyond 100 and negative values permitted. asFraction explicitly rounds once at the same scale. Ratio stores signed long numerator and positive long denominator; defaults to 0/1; applies an exact factor via Decimal.multiplyRatio. No normalization, mathematical equality or hash contract. Tolerance!Scale is a nonnegative symmetric absolute decimal deviation, inclusive; BigInt difference prevents overflow. No relative uncertainty model.

NonEmptyString rejects zero length (whitespace allowed); Positive!T rejects zero, negatives and nonfinite values. Both default to explicitly unassigned, with checked value access. NonNegative!T defaults to zero and rejects negative and nonfinite values. Positive and NonNegative initially support built-in integral/floating types only. No hidden implicit conversion or mutation of validated fields.

Measurement and semantic Version deferred to separate contracts; existing FoundationVersion unchanged. No business rules, external dependencies, Framework or AIS changes. CI required.

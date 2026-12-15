# Legacy numerics consolidation — Phase 2, slice 3

Source baselines: [Legacy floating](https://github.com/UIMSolutions/uim/blob/62ca6be30b0e44ec542df46ab64c1aba9af0189f/baselevel/core/uim/core/datatypes/floating.d), [Legacy integral](https://github.com/UIMSolutions/uim/blob/62ca6be30b0e44ec542df46ab64c1aba9af0189f/baselevel/core/uim/core/datatypes/integral.d), [Framework fuzzy](https://github.com/UIMSolutions/uim-framework/blob/17f367de7604be61e919a3eaa17935577b0acf6b/core/source/uim/core/datatypes/doubles/fuzzy.d). Apache-2.0 and original attribution retained.

| Source function | Decision |
|---|---|
| fuzzy, toFuzzy, transform | Replace in new API with tryNormalize and tryMapRange; avoid legacy integer division, percentage quantization, signed overflow and implicit conversion. |
| limits | Prefer Phobos clamp for already validated bounds. |
| isLess, isGreater | Prefer all from Phobos. |
| integral toString | Prefer standard formatting. |
| Null | Do not conflate zero with missing values. |
| clampFuzzy | Do not silently convert NaN into zero; checked normalization instead. |
| isFuzzy | isMembership, finite and within [0,1]. |
| fuzzyNot | tryComplement, validates degree. |
| fuzzyAnd, fuzzyOr | Defer dedicated API; Phobos min/max for validated degrees. |
| triangularMembership, trapezoidalMembership | Checked variants, including shoulders and extreme finite bounds. |
| JSON integer/double helpers | Outside numerics scope. |

## Contracts

Double-only approximate arithmetic, no financial decimal or lossless 64-bit integer conversion guarantee. Callers must explicitly decide rounding and conversion; no automatic integral cast. All nonfinite inputs and invalid bounds rejected, even in release mode. Failed calls reset output to NaN; caller must check boolean result. Finite values outside input range saturate, descending or degenerate ranges rejected. Membership permits shoulders but not zero-width support. No new external dependencies. Old APIs unchanged pending compatibility migration.

Unit tests exercise endpoints, saturation, NaN, infinity, reversed/equal bounds, extreme finite spans, shoulders and public exports. CI builds/tests root and numerics with LDC and DMD. No local execution claimed. This is a selected numerical slice, not a complete audit of every core helper.

# Linear algebra migration from uim-base

Source: [uim-base numerical package at f9b94257](https://github.com/UIMSolutions/uim-base/tree/f9b94257c6d14305c1091f103fb99d6613f17ff5/numerical). Original Apache-2.0 notices retained. Foundation had no corresponding linear algebra modules at 5c9b49157686f007c4bad1fc3a6875178d65cec2; Framework main had no such source modules either.

## Ownership and migration
| Legacy | Canonical Foundation replacement |
|---|---|
| Vector.dot | tryVectorDot |
| Vector.norm | tryVectorNorm |
| Vector.normalized | tryNormalizeVector |
| Vector.cross | tryCrossProduct |
| Matrix * Matrix | tryMatrixMultiply |
| Matrix * Vector | tryMatrixVectorMultiply |
| Matrix.transpose | tryTranspose |
| solveLinearSystem | trySolveLinearSystem |
| Vector/Matrix storage, multiplication by scalar, element-wise +/- | Native D arrays/array operations; avoid a second mutable container/unchecked operators. |
| sum, mean, min, max, range construction | Evaluate Phobos before adding any wrappers. |
| determinant, LU, trace, matrix norm, row/column helpers | Deferred; previous LU lacked pivoting; do not copy it unchanged. |
| statistics and optimization | Separate migration review. |

## Contracts
- Nonempty vectors/matrices; rectangular rows; compatible dimensions; only finite double input. Scalar outputs NaN and arrays null on failure. No partially constructed results published. Caller may retain legacy wrappers after compatibility tests.
- Arrays are read-only input views; successful aggregate results independently allocated. No file, network, vibe.d or other external dependency. Use native arrays rather than mutable dimensions that can disagree with storage.
- Norm/normalization scale by maximum absolute coordinate; normalization can succeed when the full norm cannot be represented as double. Dot/cross/multiply/solve use wider real intermediates where available, with nonfinite detection; results and exact rounding depend on the target's real representation. No exact arithmetic claim.
- Gaussian elimination uses scaled partial pivoting (row scale is initial largest absolute coefficient) and row swaps. Explicit finite relativePivotTolerance in [0,1); pivot ratio at or below tolerance is rejected, including singular zero pivots. A zero tolerance selects zero-pivot-only testing; this is not a condition-number estimator or a guarantee of accuracy for ill-conditioned systems. Validate application-specific residuals; use a dedicated validated numerical library for demanding large systems.
- Complexity O(rows*inner*cols) for matrix product and O(n^3) for solve; caller controls dimensions and memory/work. Element size overflow checks are not a full memory budget; allocation failure is not converted into false. Underflow may round to zero.
- No changes to legacy Base implementations in this PR. After verified merge, adapter migration can preserve old type/signature contracts, with documented failure behavior, rather than duplicate algorithms.

Regression tests include mismatched dimensions, ragged/empty inputs, nonfinite values, overflow, tiny/huge vector norms, zero normalization, cross product, transpose, rectangular multiplication, row-pivot solving, scaled systems, near-singular and singular rejection and input preservation. Existing numerics DMD/LDC CI covers them.

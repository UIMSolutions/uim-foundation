# UIM Base adaptive integration migration

Source: [uim-base main 8ac97beb](https://github.com/UIMSolutions/uim-base/blob/8ac97beb1ffd88886f2afb9b337d7cfd2685ac96/numerical/source/uim/numerical/integration.d).
The original Apache-2.0 attribution in the existing integration module is retained.
No new dependency, companion numerical package or legacy class hierarchy.

| Legacy function | Foundation disposition |
| --- | --- |
| adaptiveSimpson | `tryAdaptiveSimpson(f,a,b,absoluteTolerance,maxDepth,maxEvaluations,result)` |
| romberg | `tryRomberg(f,a,b,absoluteTolerance,maxLevels,maxEvaluations,result)` |
| trapezoid, simpson, derivativeCentral | Existing checked Foundation APIs; do not duplicate. |
| derivative, secondDerivative | Deferred: explicitly handle finite representable sample coordinates and error behavior. |
| monteCarloIntegration | Deferred: require explicit random source, finite bounds and evaluation/memory budget. |

Both new functions return false and NaN on invalid input, nonfinite sample or
intermediate, collapsed sampling, or exhaustion without satisfying the requested
estimate criterion. A callback exception propagates, not converted to numerical
failure. Inputs must be finite and tolerance must be positive. Reverse intervals
change sign; valid equal endpoints return zero without evaluating the callback.
No partial result is published. Only scalar delegates that are safe and pure
are accepted; no hidden randomness or global state.

Adaptive Simpson evaluates each sample once per refinement node, shares one
callback budget across all recursive branches (minimum five), and distributes
the absolute tolerance across subdivisions. Includes the Richardson correction.
At depth zero, the initial refinement must meet its error estimate; a maximum
depth of 32 bounds recursion. The initial or subdivided estimate can fail
independently of the evaluation budget. Romberg incrementally reuses trapezoidal
samples, limits the extrapolation table to 2–16 levels, requires at least three
evaluations, and compares successive diagonals. It does not silently return the
last unconverged extrapolation or index outside a fixed table like the old code.

These are floating point approximations, not certified quadrature/error bounds.
Both may miss narrow/discontinuous features or alias oscillations. Precision
and representability depend on the target's double/real format; convergence
criteria are heuristic. Do not use for exact business decimal arithmetic, and
validate results for the intended application.

Tests cover exact low-degree polynomials, fourth-power refinement, reverse and
zero-width intervals, invalid bounds/tolerance/limits, collapsed coordinates,
nonfinite interior samples and failure on depth/level/evaluation exhaustion.
Existing dual-compiler CI builds/tests the active numerics subpackage. No Base
adapter/source change until the exact Foundation candidate is validated and a
compatible published version is available.

# UIM Base open root solvers migration

Source: UIMSolutions/uim-base main `f9b94257c6d14305c1091f103fb99d6613f17ff5`;
compatibility branch candidate `4ab8ad16f48579fbd3103279cb91ac91553534d6`,
`numerical/source/uim/numerical/solvers.d`. Attribution retained in the existing
Apache-2.0 roots module.

| Legacy name | Canonical Foundation implementation |
|---|---|
| newton(f, df, x0, tol, maxIter) | tryNewton(f, df, x0, residualTolerance, stepTolerance, maxIterations, result) |
| secant(f, x0, x1, tol, maxIter) | trySecant(f, x0, x1, residualTolerance, stepTolerance, maxIterations, result) |

Foundation remains transport-independent. Both methods return bool and reset the
output to NaN on failure. Exact sampled zeros succeed even with zero residual
tolerance. Otherwise success requires both a small attempted/representable step
and a residual within the explicit tolerance. A residual or step alone is not
evidence of convergence. Reject invalid arguments, nonfinite points/samples,
zero derivative or collapsed secant, stagnation without convergence, and
exhausted iteration budgets. Callback exceptions propagate. The algorithms
do not establish a positional error bound; use bracketing where possible.
Newton uses real intermediates; secant scales residuals before subtraction.
Overflow, underflow, limited precision and conditioning remain limitations.

After verified Foundation main CI, Base adapters can pass the previous single
positive tol as both tolerances (same signatures/defaults). Legacy convergence
now returns NaN on failure rather than an unchecked estimate; zero/negative
legacy tol remains invalid. No Framework duplicate is introduced. Gradient
descent and other remaining algorithms require separate review.

# UIM Base statistics and optimization migration

Source: UIMSolutions/uim-base main `f9b94257c6d14305c1091f103fb99d6613f17ff5`,
`numerical/source/uim/numerical/statistics.d` and `solvers.d`.
Original Apache-2.0 attribution retained. Canonical implementations belong to
Foundation numerics, not Framework, and require only Phobos.

| Legacy | Foundation owner |
|---|---|
| mean, variance, standardDeviation | tryMean, tryVariance, tryStandardDeviation |
| covariance, correlation | tryCovariance, tryCorrelation |
| linearRegression, rSquared | tryLinearRegression, tryRSquared |
| median, percentile, quartiles | tryMedian, tryPercentile, tryQuartiles |
| goldenSectionSearch | tryGoldenSectionMinimum |

Statistics accept read-only arrays, reject empty/nonfinite data and invalid
sample sizes or mismatched lengths; all numerical failure outputs are NaN.
Variance is population or sample, explicitly chosen by the caller. Pearson
and regression R² reject constant series; OLS rejects constant x but supports
constant y. Regression returns [intercept, slope]. Percentiles use linear
type-7 interpolation on a Phobos-sorted copy; quartiles sort once.
Scaled two-pass moments with real intermediates reduce overflow and cancellation;
conditioning, underflow and target-dependent real precision remain limitations.
These are floating-point algorithms, not exact business decimal arithmetic.

Golden-section search requires a finite ordered bracket, positive positional
tolerance, positive iteration limit and continuous unimodal objective.
It evaluates at most twice the iteration budget plus one final evaluation.
It rejects nonfinite samples and cannot establish global optimality.
Callback exceptions propagate; numerical failure returns false with NaN.
No unbounded legacy loop is retained in Foundation.

After verified Foundation main CI, Base can forward original Vector-based
signatures and translate checked failures to NaN; retain legacy package/type
names and pin the verified revision. No direct Framework dependency is added.
Newton/secant, gradient descent, other vector operations and collections
require separate review; no Phobos sorting or generic collection duplicates.

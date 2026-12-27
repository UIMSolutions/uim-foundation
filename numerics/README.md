# uim-foundation:numerics

Dependency-free checked numeric algorithms: normalization, mapping, fuzzy membership, symmetric approximate comparison and tolerance validation. Exact business decimal arithmetic belongs to types.

Build/test: dub build :numerics --compiler=ldc2; dub test :numerics --compiler=ldc2.

See [Numerics and Types consolidation](../docs/architecture/numerics-types-consolidation-0.1.md).

Checked linear algebra: vector dot/norm/normalization/cross product, rectangular matrix multiplication, matrix-vector multiplication, transpose, and a scaled-partial-pivot linear-system solver. See [linear algebra migration](../docs/architecture/uim-base-linear-algebra-migration.md) for checked failure contracts and numerical limitations.


Checked descriptive statistics, paired covariance/correlation, simple OLS,
percentiles and bounded golden-section minimization use portable native arrays
and scalar delegates. See [migration and numerical contracts](../docs/architecture/uim-base-statistics-optimization-migration.md).

Open scalar root finders Newton and secant also live in numerics.roots and
require an explicit residual tolerance, step tolerance and bounded iteration
budget. See [migration and contracts](../docs/architecture/uim-base-open-root-solvers-migration.md).

Adaptive Simpson and Romberg integration use explicit absolute estimate tolerance,
refinement bounds and callback-evaluation budgets. See [migration and numerical
contracts](../docs/architecture/uim-base-adaptive-integration-migration.md).

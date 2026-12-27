/// Checked portable numerical operations.
module uim.foundation.numerics;
public import uim.foundation.numerics.ranges : tryNormalize, tryMapRange;
public import uim.foundation.numerics.fuzzy : isMembership, tryComplement,
    tryTriangularMembership, tryTrapezoidalMembership;

public import uim.foundation.numerics.tolerance : validTolerance, approximatelyEqual;

public import uim.foundation.numerics.integration : tryTrapezoid, trySimpson,
    tryCentralDerivative, tryAdaptiveSimpson, tryRomberg;
public import uim.foundation.numerics.roots : tryBisection, tryNewton, trySecant;

@safe unittest {
    double result;
    double delegate(double) @safe pure f = (double x) => x;
    assert(trySimpson(f, 0, 2, 2, result));
    assert(approximatelyEqual(result, 2, 1e-12));
    assert(tryBisection(f, -1, 1, 1e-6, 32, result) && result == 0);
}

public import uim.foundation.numerics.vectors : tryVectorDot, tryVectorNorm,
    tryNormalizeVector, tryCrossProduct;
public import uim.foundation.numerics.matrices : tryMatrixMultiply,
    tryMatrixVectorMultiply, tryTranspose, trySolveLinearSystem;

@safe unittest {
    double[] result;
    assert(trySolveLinearSystem([[2.0]], [4.0], 1e-12, result) && result == [2.0]);
}

public import uim.foundation.numerics.statistics : tryMean, tryVariance,
    tryStandardDeviation, tryMedian, tryCovariance, tryCorrelation,
    tryLinearRegression, tryRSquared, tryPercentile, tryQuartiles;
public import uim.foundation.numerics.optimization : tryGoldenSectionMinimum;

@safe unittest {
    double result;
    assert(tryMean([1.0, 3.0], result) && result == 2);
}

@safe unittest {
    double result;
    double delegate(double) @safe pure f = (double x) => x - 1;
    double delegate(double) @safe pure df = (double x) => 1;
    assert(tryNewton(f, df, 0, 0, 1e-12, 1, result) && result == 1);
    assert(trySecant(f, 0, 2, 0, 1e-12, 1, result) && result == 1);
}

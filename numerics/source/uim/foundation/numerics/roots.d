/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.foundation.numerics.roots;

import std.math : isFinite;

/// Find a root bracketed by a continuous function on an ordered finite interval.
/// Exact endpoint roots succeed (including a degenerate interval). Otherwise
/// opposite endpoint signs are required. The result is a midpoint whose
/// distance to either bracket endpoint is no larger than absoluteTolerance,
/// or an exact sampled root. The caller bounds midpoint evaluations.
/// Failure (including nonconvergence) resets the output to NaN. Callback
/// exceptions propagate; numerical failure does not throw.
bool tryBisection(scope double delegate(double) @safe pure f,
                  double lower, double upper, double absoluteTolerance,
                  size_t maxIterations, out double result) @safe pure {
    result = double.nan;
    if (f is null || !isFinite(lower) || !isFinite(upper) ||
        lower > upper || !isFinite(absoluteTolerance) ||
        absoluteTolerance <= 0 || maxIterations == 0)
        return false;

    double fl = f(lower);
    if (!isFinite(fl)) return false;
    if (fl == 0) {
        result = lower;
        return true;
    }
    if (lower == upper) return false;
    double fu = f(upper);
    if (!isFinite(fu)) return false;
    if (fu == 0) {
        result = upper;
        return true;
    }
    // Avoid multiplying endpoint values, which can underflow to zero.
    if ((fl < 0) == (fu < 0)) return false;

    foreach (i; 0 .. maxIterations) {
        double middle = lower < 0 && upper > 0
            ? lower * 0.5 + upper * 0.5
            : lower + (upper - lower) * 0.5;
        double fm = f(middle);
        if (!isFinite(fm)) return false;
        if (fm == 0 || (middle - lower <= absoluteTolerance &&
                        upper - middle <= absoluteTolerance)) {
            result = middle;
            return true;
        }
        // Rounding can leave no interior representable double.
        if (middle == lower || middle == upper) return false;
        if ((fl < 0) == (fm < 0)) {
            lower = middle;
            fl = fm;
        } else {
            upper = middle;
        }
    }
    return false;
}

@safe unittest {
    import std.math : isNaN;
    import uim.foundation.numerics.tolerance : approximatelyEqual;
    double result;
    double delegate(double) @safe pure polynomial = (double x) => x * x - 2;
    double delegate(double) @safe pure identity = (double x) => x;
    double delegate(double) @safe pure tiny = (double x) => x * 1e-200;
    double delegate(double) @safe pure bad = (double x) => double.nan;
    double delegate(double) @safe pure missing;

    assert(tryBisection(polynomial, 0, 2, 1e-12, 100, result));
    assert(approximatelyEqual(result, 1.414213562373095, 1e-12));
    assert(tryBisection(identity, 0, 1, 1e-12, 10, result) && result == 0);
    assert(tryBisection(identity, -1, 0, 1e-12, 10, result) && result == 0);
    assert(tryBisection(identity, 0, 0, 1e-12, 10, result) && result == 0);
    assert(tryBisection(tiny, -1, 1, 1e-12, 10, result) && result == 0);
    assert(tryBisection(identity, -double.max, double.max, 1e-12, 10, result)
        && result == 0);
    assert(!tryBisection(polynomial, 2, 3, 1e-12, 100, result) && isNaN(result));
    assert(!tryBisection(polynomial, 2, 0, 1e-12, 100, result) && isNaN(result));
    assert(!tryBisection(polynomial, 0, 2, 0, 100, result) && isNaN(result));
    assert(!tryBisection(polynomial, 0, 2, 1e-12, 0, result) && isNaN(result));
    assert(!tryBisection(polynomial, 0, 2, 1e-12, 1, result) && isNaN(result));
    assert(!tryBisection(bad, 0, 2, 1e-12, 100, result) && isNaN(result));
    assert(!tryBisection(missing, 0, 2, 1e-12, 100, result) && isNaN(result));
}

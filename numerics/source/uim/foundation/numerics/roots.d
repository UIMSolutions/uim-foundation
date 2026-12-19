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

/// Open root finders require a finite residual tolerance and positive step
/// tolerance. Success means an exact sampled zero or a sufficiently small
/// representable step AND a residual within the requested tolerance. This
/// is not a bracket and does not guarantee a positional root error bound.
private bool validOpenRootArguments(double absoluteResidualTolerance,
                                    double absoluteStepTolerance,
                                    size_t maxIterations) @safe pure nothrow {
    return isFinite(absoluteResidualTolerance) && absoluteResidualTolerance >= 0 &&
        isFinite(absoluteStepTolerance) && absoluteStepTolerance > 0 &&
        maxIterations > 0;
}

/// Newton's method; separate residual and positional step tolerances.
/// Evaluates the initial point plus at most maxIterations updates. A zero
/// derivative, nonfinite sample/update, stagnation without satisfying both
/// tolerances or exhausted budget returns false, with result reset to NaN.
/// Callbacks must describe a differentiable function and its derivative;
/// exceptions propagate. Convergence depends on the initial point.
bool tryNewton(scope double delegate(double) @safe pure f,
               scope double delegate(double) @safe pure df,
               double initial, double absoluteResidualTolerance,
               double absoluteStepTolerance, size_t maxIterations,
               out double result) @safe pure {
    import std.math : abs;
    result = double.nan;
    if (f is null || df is null || !isFinite(initial) ||
        !validOpenRootArguments(absoluteResidualTolerance, absoluteStepTolerance,
                                maxIterations)) return false;

    double x = initial, fx = f(x);
    if (!isFinite(fx)) return false;
    if (fx == 0) { result = x; return true; }
    foreach (iteration; 0 .. maxIterations) {
        double derivative = df(x);
        if (!isFinite(derivative) || derivative == 0) return false;
        real correction = cast(real)fx / cast(real)derivative;
        real candidate = cast(real)x - correction;
        if (!isFinite(correction) || !isFinite(candidate)) return false;
        double next = cast(double)candidate;
        if (!isFinite(next)) return false;
        double fn = f(next);
        if (!isFinite(fn)) return false;
        // Check the mathematical correction as well as the representable
        // change: rounding alone must not disguise a large proposed step.
        if (fn == 0 ||
            (abs(correction) <= absoluteStepTolerance &&
             abs(cast(real)next - cast(real)x) <= absoluteStepTolerance &&
             abs(fn) <= absoluteResidualTolerance)) {
            result = next;
            return true;
        }
        if (next == x) return false;
        x = next;
        fx = fn;
    }
    return false;
}

/// Secant root finder. Same convergence/failure contract as tryNewton.
/// Evaluates at most two initial points and maxIterations updates. Normalize
/// residuals before subtraction to avoid an avoidable overflowing denominator.
/// Equal nonzero sampled values or identical starting points cannot define a
/// secant; an exact sampled zero always succeeds. Exceptions propagate.
bool trySecant(scope double delegate(double) @safe pure f,
               double first, double second, double absoluteResidualTolerance,
               double absoluteStepTolerance, size_t maxIterations,
               out double result) @safe pure {
    import std.math : abs;
    result = double.nan;
    if (f is null || !isFinite(first) || !isFinite(second) ||
        !validOpenRootArguments(absoluteResidualTolerance, absoluteStepTolerance,
                                maxIterations)) return false;

    double x0 = first, x1 = second;
    double f0 = f(x0);
    if (!isFinite(f0)) return false;
    if (f0 == 0) { result = x0; return true; }
    if (x0 == x1) return false;
    double f1 = f(x1);
    if (!isFinite(f1)) return false;
    if (f1 == 0) { result = x1; return true; }

    foreach (iteration; 0 .. maxIterations) {
        real scale = abs(cast(real)f0) > abs(cast(real)f1)
            ? abs(cast(real)f0) : abs(cast(real)f1);
        real a = cast(real)f0 / scale, b = cast(real)f1 / scale;
        real denominator = b - a;
        if (denominator == 0) return false;
        real spacing = cast(real)x1 - cast(real)x0;
        real correction = (b / denominator) * spacing;
        real candidate = cast(real)x1 - correction;
        if (!isFinite(correction) || !isFinite(candidate)) return false;
        double next = cast(double)candidate;
        if (!isFinite(next)) return false;
        double fn = f(next);
        if (!isFinite(fn)) return false;
        if (fn == 0 ||
            (abs(correction) <= absoluteStepTolerance &&
             abs(cast(real)next - cast(real)x1) <= absoluteStepTolerance &&
             abs(fn) <= absoluteResidualTolerance)) {
            result = next;
            return true;
        }
        if (next == x1) return false;
        x0 = x1;
        f0 = f1;
        x1 = next;
        f1 = fn;
    }
    return false;
}

@safe unittest {
    import std.math : isNaN, abs;
    double result;
    double delegate(double) @safe pure polynomial = (double x) => x*x - 2;
    double delegate(double) @safe pure derivative = (double x) => 2*x;
    double delegate(double) @safe pure identity = (double x) => x;
    double delegate(double) @safe pure one = (double x) => 1.0;
    double delegate(double) @safe pure flat = (double x) => 0.0;
    double delegate(double) @safe pure invalid = (double x) => double.nan;
    double delegate(double) @safe pure huge = (double x) => x*1e308;
    double delegate(double) @safe pure missing;
    assert(tryNewton(polynomial, derivative, 1, 1e-12, 1e-12, 100, result)
        && abs(result*result - 2) <= 1e-12);
    assert(trySecant(polynomial, 1, 2, 1e-12, 1e-12, 100, result)
        && abs(result*result - 2) <= 1e-12);
    assert(tryNewton(identity, flat, 0, 0, 1e-12, 1, result) && result == 0);
    assert(trySecant(identity, 0, 0, 0, 1e-12, 1, result) && result == 0);
    assert(trySecant(identity, 1, 0, 0, 1e-12, 1, result) && result == 0);
    assert(trySecant(huge, -1, 1, 0, 1e-12, 1, result) && result == 0);
    assert(!tryNewton(polynomial, flat, 1, 1e-12, 1e-12, 100, result) && isNaN(result));
    assert(!tryNewton(polynomial, invalid, 1, 1e-12, 1e-12, 100, result) && isNaN(result));
    assert(!tryNewton(invalid, one, 1, 1e-12, 1e-12, 100, result) && isNaN(result));
    assert(!tryNewton(polynomial, derivative, 1, 1e-12, 1e-12, 1, result) && isNaN(result));
    assert(!trySecant(one, 0, 1, 1e-12, 1e-12, 100, result) && isNaN(result));
    assert(!trySecant(identity, 1, 1, 1e-12, 1e-12, 100, result) && isNaN(result));
    assert(!trySecant(polynomial, 1, 2, 1e-12, 1e-12, 1, result) && isNaN(result));
    assert(!trySecant(invalid, 0, 1, 1e-12, 1e-12, 100, result) && isNaN(result));
    assert(!tryNewton(identity, one, double.infinity, 1e-12, 1e-12, 10, result) && isNaN(result));
    assert(!tryNewton(identity, missing, 1, 1e-12, 1e-12, 10, result) && isNaN(result));
    assert(!trySecant(missing, 1, 2, 1e-12, 1e-12, 10, result) && isNaN(result));
    assert(!trySecant(identity, 1, 2, -1, 1e-12, 10, result) && isNaN(result));
    assert(!tryNewton(identity, one, 1, 1e-12, 0, 10, result) && isNaN(result));
    assert(!trySecant(identity, 1, 2, 1e-12, 1e-12, 0, result) && isNaN(result));
    // A tiny step with a large residual must not be reported as convergence.
    assert(!tryNewton(one, (double x) => 1e308, 1, 1e-12, 1e-12, 10, result)
        && isNaN(result));
}

/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.foundation.numerics.integration;

import std.math : isFinite;

/// Fixed-step composite trapezoidal integration. A negative interval
/// integrates in reverse; a zero-width interval returns zero. The caller
/// bounds work by the positive number of panels. On invalid input,
/// nonfinite sampled values or unrepresentable output, return false and NaN.
/// Exceptions from the supplied function propagate.
bool tryTrapezoid(scope double delegate(double) @safe pure f,
                  double a, double b, size_t panels, out double result)
    @safe pure {
    return integrateComposite!false(f, a, b, panels, result);
}

/// Composite Simpson integration. Requires a positive, even panel count.
/// The remaining input and failure contracts match tryTrapezoid.
bool trySimpson(scope double delegate(double) @safe pure f,
                double a, double b, size_t panels, out double result)
    @safe pure {
    return integrateComposite!true(f, a, b, panels, result);
}

private bool integrateComposite(bool simpson)(
    scope double delegate(double) @safe pure f,
    double a, double b, size_t panels, out double result) @safe pure {
    result = double.nan;
    if (f is null || panels == 0 || !isFinite(a) || !isFinite(b))
        return false;
    static if (simpson) {
        if (panels % 2 != 0) return false;
    }
    if (a == b) {
        result = 0;
        return true;
    }

    // Compute the step in a wider intermediate where available. Do not
    // silently accept a collapsed or unrepresentable sampling interval.
    real width = cast(real)b - cast(real)a;
    real step = width / cast(real)panels;
    if (!isFinite(width) || !isFinite(step) || step == 0) return false;

    double first = f(a);
    double last = f(b);
    if (!isFinite(first) || !isFinite(last)) return false;

    // Multiply by the panel width before accumulation so that a finite
    // integral is not rejected solely because an unscaled sample sum overflows.
    real factor = simpson ? step / 3 : step;
    if (!isFinite(factor) || factor == 0) return false;
    real sum = simpson ? factor * first + factor * last
                        : (factor * 0.5L) * first + (factor * 0.5L) * last;
    double previous = a;
    foreach (i; 1 .. panels) {
        double x = cast(double)(cast(real)a + cast(real)i * step);
        if (!isFinite(x) || (a < b ? (x <= previous || x >= b)
                                  : (x >= previous || x <= b)))
            return false;
        previous = x;
        double sampled = f(x);
        if (!isFinite(sampled)) return false;
        static if (simpson)
            sum += (factor * sampled) * (i % 2 == 0 ? 2 : 4);
        else
            sum += factor * sampled;
        if (!isFinite(sum)) return false;
    }
    double converted = cast(double)sum;
    if (!isFinite(converted)) return false;
    result = converted;
    return true;
}

/// Estimate the first derivative with a central finite difference.
/// Reject invalid steps, collapsed sample points and nonfinite values.
/// Uses the actual difference between representable sample coordinates.
bool tryCentralDerivative(scope double delegate(double) @safe pure f,
                          double x, double step, out double result)
    @safe pure {
    result = double.nan;
    if (f is null || !isFinite(x) || !isFinite(step) || step <= 0)
        return false;
    double lo = x - step;
    double hi = x + step;
    if (!isFinite(lo) || !isFinite(hi) || !(lo < x && x < hi))
        return false;
    double lowValue = f(lo);
    double highValue = f(hi);
    if (!isFinite(lowValue) || !isFinite(highValue)) return false;
    real span = cast(real)hi - cast(real)lo;
    real difference = cast(real)highValue - cast(real)lowValue;
    if (!isFinite(span) || !isFinite(difference) || span <= 0) return false;
    double converted = cast(double)(difference / span);
    if (!isFinite(converted)) return false;
    result = converted;
    return true;
}

@safe unittest {
    import std.math : isNaN;
    import uim.foundation.numerics.tolerance : approximatelyEqual;

    double result;
    double delegate(double) @safe pure linear = (double x) => 2 * x + 1;
    double delegate(double) @safe pure square = (double x) => x * x;
    double delegate(double) @safe pure bad = (double x) => double.infinity;
    double delegate(double) @safe pure missing;

    assert(tryTrapezoid(linear, 0, 2, 8, result));
    assert(approximatelyEqual(result, 6, 1e-12));
    assert(tryTrapezoid(linear, 2, 0, 8, result));
    assert(approximatelyEqual(result, -6, 1e-12));
    assert(tryTrapezoid(linear, 1, 1, 1, result) && result == 0);
    assert(trySimpson(square, 0, 3, 10, result));
    assert(approximatelyEqual(result, 9, 1e-12));
    assert(trySimpson(square, 3, 0, 10, result));
    assert(approximatelyEqual(result, -9, 1e-12));
    assert(!trySimpson(square, 0, 1, 3, result) && isNaN(result));
    assert(!trySimpson(square, 0, 1, 0, result) && isNaN(result));
    assert(!tryTrapezoid(linear, 0, 1, 0, result) && isNaN(result));
    assert(!tryTrapezoid(missing, 0, 1, 1, result) && isNaN(result));
    assert(!tryTrapezoid(linear, double.nan, 1, 1, result) && isNaN(result));
    assert(!trySimpson(bad, 0, 1, 2, result) && isNaN(result));
    assert(!tryTrapezoid(linear, 1, 1 + double.epsilon, 4, result)
        && isNaN(result));
    assert(tryCentralDerivative(square, 3, 1e-4, result));
    assert(approximatelyEqual(result, 6, 1e-8));
    assert(!tryCentralDerivative(square, 3, 0, result) && isNaN(result));
    assert(!tryCentralDerivative(square, 3, -1, result) && isNaN(result));
    assert(!tryCentralDerivative(square, 1, double.epsilon * 0.125, result)
        && isNaN(result));
    assert(!tryCentralDerivative(bad, 1, 0.5, result) && isNaN(result));
}

/// Adaptive Simpson integration with an absolute local-error estimate.
/// The estimate is not a certified error bound: the integrand may contain
/// unresolved features. Work is bounded by both depth (0..32) and the
/// total number of callback evaluations (at least five). Failure, including
/// exhausted budget before the estimate is met, resets result to NaN.
/// Reversed and zero-width intervals follow trySimpson's convention.
bool tryAdaptiveSimpson(scope double delegate(double) @safe pure f,
    double a, double b, double absoluteTolerance, size_t maxDepth,
    size_t maxEvaluations, out double result) @safe pure {
    result = double.nan;
    if (f is null || !isFinite(a) || !isFinite(b) ||
        !isFinite(absoluteTolerance) || absoluteTolerance <= 0 ||
        maxDepth > 32 || maxEvaluations < 5)
        return false;
    if (a == b) {
        result = 0;
        return true;
    }
    bool reverse = a > b;
    if (reverse) {
        double oldA = a;
        a = b;
        b = oldA;
    }
    double mid;
    if (!integrationMidpoint(a, b, mid)) return false;
    double fa, fm, fb;
    if (!integrationSample(f, a, maxEvaluations, fa) ||
        !integrationSample(f, mid, maxEvaluations, fm) ||
        !integrationSample(f, b, maxEvaluations, fb))
        return false;
    real estimate;
    if (!simpsonEstimate(a, b, fa, fm, fb, estimate)) return false;
    real refined;
    if (!adaptiveRefine(f, a, mid, b, fa, fm, fb, estimate,
            absoluteTolerance, maxDepth, maxEvaluations, refined))
        return false;
    double converted = cast(double)(reverse ? -refined : refined);
    if (!isFinite(converted)) return false;
    result = converted;
    return true;
}

private bool integrationMidpoint(double a, double b, out double mid)
    @safe pure {
    real width = cast(real)b - cast(real)a;
    if (!isFinite(width) || width <= 0) return false;
    mid = cast(double)(cast(real)a + width / 2);
    return isFinite(mid) && a < mid && mid < b;
}

private bool integrationSample(scope double delegate(double) @safe pure f,
    double x, ref size_t remaining, out double value) @safe pure {
    if (remaining == 0) return false;
    --remaining;
    value = f(x);
    return isFinite(value);
}

private bool simpsonEstimate(double a, double b, double fa, double fm,
    double fb, out real estimate) @safe pure {
    real factor = (cast(real)b - cast(real)a) / 6;
    if (!isFinite(factor) || factor <= 0) return false;
    estimate = factor * fa + (factor * fm) * 4 + factor * fb;
    return isFinite(estimate);
}

private bool adaptiveRefine(scope double delegate(double) @safe pure f,
    double a, double mid, double b, double fa, double fm, double fb,
    real estimate, real tolerance, size_t depthRemaining,
    ref size_t evaluationsRemaining, out real result) @safe pure {
    import std.math : abs;
    double leftMid, rightMid;
    if (!integrationMidpoint(a, mid, leftMid) ||
        !integrationMidpoint(mid, b, rightMid))
        return false;
    double fl, fr;
    if (!integrationSample(f, leftMid, evaluationsRemaining, fl) ||
        !integrationSample(f, rightMid, evaluationsRemaining, fr))
        return false;
    real left, right;
    if (!simpsonEstimate(a, mid, fa, fl, fm, left) ||
        !simpsonEstimate(mid, b, fm, fr, fb, right))
        return false;
    real combined = left + right;
    if (!isFinite(combined)) return false;
    real correction = (combined - estimate) / 15;
    if (!isFinite(correction)) return false;
    if (abs(correction) <= tolerance) {
        result = combined + correction;
        return isFinite(result);
    }
    if (depthRemaining == 0 || tolerance / 2 == 0) return false;
    real refinedLeft, refinedRight;
    if (!adaptiveRefine(f, a, leftMid, mid, fa, fl, fm, left,
            tolerance / 2, depthRemaining - 1, evaluationsRemaining, refinedLeft) ||
        !adaptiveRefine(f, mid, rightMid, b, fm, fr, fb, right,
            tolerance / 2, depthRemaining - 1, evaluationsRemaining, refinedRight))
        return false;
    result = refinedLeft + refinedRight;
    return isFinite(result);
}

/// Romberg integration with a bounded extrapolation table. A successive
/// diagonal difference no larger than absoluteTolerance is the acceptance
/// criterion, not a certified error bound. At most 16 levels and the caller's
/// callback budget; at least two levels and three evaluations are required.
/// Nonconvergence, invalid/nonfinite inputs or collapsed sampling return
/// false and NaN. No unchecked estimate is returned on budget exhaustion.
bool tryRomberg(scope double delegate(double) @safe pure f,
    double a, double b, double absoluteTolerance, size_t maxLevels,
    size_t maxEvaluations, out double result) @safe pure {
    import std.math : abs;
    result = double.nan;
    if (f is null || !isFinite(a) || !isFinite(b) ||
        !isFinite(absoluteTolerance) || absoluteTolerance <= 0 ||
        maxLevels < 2 || maxLevels > 16 || maxEvaluations < 3)
        return false;
    if (a == b) {
        result = 0;
        return true;
    }
    bool reverse = a > b;
    if (reverse) {
        double oldA = a;
        a = b;
        b = oldA;
    }
    real width = cast(real)b - cast(real)a;
    if (!isFinite(width) || width <= 0) return false;
    double fa, fb;
    if (!integrationSample(f, a, maxEvaluations, fa) ||
        !integrationSample(f, b, maxEvaluations, fb))
        return false;
    real[16] previous, current;
    previous[0] = (width / 2) * fa + (width / 2) * fb;
    if (!isFinite(previous[0])) return false;
    foreach (level; 1 .. maxLevels) {
        size_t panels = cast(size_t)1 << level;
        real step = width / cast(real)panels;
        if (!isFinite(step) || step <= 0) return false;
        real sum = 0;
        foreach (index; 0 .. panels / 2) {
            size_t odd = 2 * index + 1;
            double lo = odd == 1 ? a :
                cast(double)(cast(real)a + cast(real)(odd - 1) * step);
            double x = cast(double)(cast(real)a + cast(real)odd * step);
            double hi = odd + 1 == panels ? b :
                cast(double)(cast(real)a + cast(real)(odd + 1) * step);
            if (!isFinite(lo) || !isFinite(x) || !isFinite(hi) ||
                !(a <= lo && lo < x && x < hi && hi <= b))
                return false;
            double sample;
            if (!integrationSample(f, x, maxEvaluations, sample)) return false;
            sum += step * sample;
            if (!isFinite(sum)) return false;
        }
        current[0] = previous[0] / 2 + sum;
        if (!isFinite(current[0])) return false;
        real power = 1;
        foreach (column; 1 .. level + 1) {
            power *= 4;
            current[column] = current[column - 1] +
                (current[column - 1] - previous[column - 1]) / (power - 1);
            if (!isFinite(current[column])) return false;
        }
        real difference = current[level] - previous[level - 1];
        if (!isFinite(difference)) return false;
        if (abs(difference) <= absoluteTolerance) {
            double converted = cast(double)(reverse ? -current[level] : current[level]);
            if (!isFinite(converted)) return false;
            result = converted;
            return true;
        }
        previous = current;
    }
    return false;
}

@safe unittest {
    import std.math : isNaN;
    import uim.foundation.numerics.tolerance : approximatelyEqual;
    double result;
    double delegate(double) @safe pure linear = (double x) => x;
    double delegate(double) @safe pure square = (double x) => x * x;
    double delegate(double) @safe pure fourth = (double x) => x * x * x * x;
    double delegate(double) @safe pure badQuarter =
        (double x) => x == 0.25 ? double.infinity : x * x;
    double delegate(double) @safe pure missing;

    assert(tryAdaptiveSimpson(square, 0, 3, 1e-12, 0, 5, result));
    assert(approximatelyEqual(result, 9, 1e-12));
    assert(tryAdaptiveSimpson(fourth, 0, 1, 1e-10, 20, 2000, result));
    assert(approximatelyEqual(result, 0.2, 1e-9));
    assert(tryAdaptiveSimpson(square, 3, 0, 1e-12, 0, 5, result));
    assert(approximatelyEqual(result, -9, 1e-12));
    assert(tryAdaptiveSimpson(square, 1, 1, 1e-12, 0, 5, result) && result == 0);
    assert(!tryAdaptiveSimpson(fourth, 0, 1, 1e-12, 0, 100, result)
        && isNaN(result));
    assert(!tryAdaptiveSimpson(fourth, 0, 1, 1e-12, 10, 5, result)
        && isNaN(result));
    assert(!tryAdaptiveSimpson(square, 0, 1, 0, 10, 100, result)
        && isNaN(result));
    assert(!tryAdaptiveSimpson(square, 0, 1, 1e-12, 33, 100, result)
        && isNaN(result));
    assert(!tryAdaptiveSimpson(square, 0, 1, 1e-12, 0, 4, result)
        && isNaN(result));
    assert(!tryAdaptiveSimpson(badQuarter, 0, 1, 1e-12, 10, 100, result)
        && isNaN(result));
    assert(!tryAdaptiveSimpson(square, double.nan, 1, 1e-12, 10, 100, result)
        && isNaN(result));
    assert(!tryAdaptiveSimpson(missing, 0, 1, 1e-12, 10, 100, result)
        && isNaN(result));
    assert(!tryAdaptiveSimpson(square, 1, 1 + double.epsilon, 1e-12, 10, 100, result)
        && isNaN(result));

    assert(tryRomberg(linear, 0, 2, 1e-12, 2, 3, result) && result == 2);
    assert(tryRomberg(square, 0, 1, 1e-12, 8, 257, result));
    assert(approximatelyEqual(result, 1.0 / 3, 1e-12));
    assert(tryRomberg(fourth, 1, 0, 1e-12, 8, 257, result));
    assert(approximatelyEqual(result, -0.2, 1e-12));
    assert(tryRomberg(square, 1, 1, 1e-12, 2, 3, result) && result == 0);
    assert(!tryRomberg(fourth, 0, 1, 1e-12, 2, 100, result) && isNaN(result));
    assert(!tryRomberg(square, 0, 1, 1e-12, 8, 3, result) && isNaN(result));
    assert(!tryRomberg(square, 0, 1, 1e-12, 17, 100, result) && isNaN(result));
    assert(!tryRomberg(square, 0, 1, -1, 8, 100, result) && isNaN(result));
    assert(!tryRomberg(badQuarter, 0, 1, 1e-12, 8, 100, result) && isNaN(result));
    assert(!tryRomberg(square, 0, double.infinity, 1e-12, 8, 100, result)
        && isNaN(result));
    assert(!tryRomberg(missing, 0, 1, 1e-12, 8, 100, result) && isNaN(result));
    assert(!tryRomberg(square, 1, 1 + double.epsilon, 1e-12, 8, 100, result)
        && isNaN(result));
}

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

/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.foundation.numerics.statistics;

import std.math : abs, isFinite, sqrt;
import std.algorithm : sort;

@safe pure:

private struct Moments {
    real scale = 1;
    real mean = 0;
    real squares = 0;
}

// Scale before summation; compensate mean accumulation. Center in a second pass.
private bool moments(const(double)[] values, out Moments m) nothrow {
    if (!values.length) return false;
    real scale = 0;
    foreach (v; values) {
        if (!isFinite(v)) return false;
        if (abs(cast(real)v) > scale) scale = abs(cast(real)v);
    }
    if (scale != 0) m.scale = scale;
    real sum = 0, correction = 0;
    foreach (v; values) {
        real term = cast(real)v / m.scale - correction;
        real next = sum + term;
        correction = (next - sum) - term;
        sum = next;
    }
    m.mean = sum / cast(real)values.length;
    foreach (v; values) {
        real delta = cast(real)v / m.scale - m.mean;
        m.squares += delta * delta;
    }
    return true;
}

private bool paired(const(double)[] x, const(double)[] y,
                    out Moments mx, out Moments my, out real cross) nothrow {
    cross = 0;
    if (x.length != y.length || !moments(x, mx) || !moments(y, my))
        return false;
    foreach (i; 0 .. x.length)
        cross += (cast(real)x[i] / mx.scale - mx.mean) *
                 (cast(real)y[i] / my.scale - my.mean);
    return true;
}

private bool checked(real value, out double result) nothrow {
    result = double.nan;
    auto narrowed = cast(double)value;
    if (!isFinite(value) || !isFinite(narrowed)) return false;
    result = narrowed;
    return true;
}

/// Finite nonempty sample; NaN on failure.
bool tryMean(const(double)[] values, out double result) nothrow {
    result = double.nan;
    Moments m;
    return moments(values, m) && checked(m.mean * m.scale, result);
}

/// Sample (n - 1) or population (n) variance. Reject insufficient observations.
bool tryVariance(const(double)[] values, bool sample, out double result) nothrow {
    result = double.nan;
    Moments m;
    if ((sample && values.length < 2) || !moments(values, m)) return false;
    real factor = m.squares / cast(real)(values.length - (sample ? 1 : 0));
    return checked((factor * m.scale) * m.scale, result);
}

/// Scale after the square root, so a representable deviation need not have
/// a representable variance.
bool tryStandardDeviation(const(double)[] values, bool sample, out double result) nothrow {
    result = double.nan;
    Moments m;
    if ((sample && values.length < 2) || !moments(values, m)) return false;
    return checked(sqrt(m.squares / cast(real)(values.length - (sample ? 1 : 0))) *
        m.scale, result);
}

/// Paired sample or population covariance; lengths must agree.
bool tryCovariance(const(double)[] x, const(double)[] y, bool sample,
                   out double result) nothrow {
    result = double.nan;
    Moments mx, my;
    real cross;
    if ((sample && x.length < 2) || !paired(x, y, mx, my, cross)) return false;
    real factor = cross / cast(real)(x.length - (sample ? 1 : 0));
    // Multiply by the smaller scale first to avoid an avoidable overflow.
    if (mx.scale <= my.scale) return checked((factor * mx.scale) * my.scale, result);
    return checked((factor * my.scale) * mx.scale, result);
}

/// Pearson coefficient; constant series have no defined correlation.
bool tryCorrelation(const(double)[] x, const(double)[] y, out double result) nothrow {
    result = double.nan;
    Moments mx, my;
    real cross;
    if (x.length < 2 || !paired(x, y, mx, my, cross) ||
        mx.squares <= 0 || my.squares <= 0) return false;
    real r = (cross / sqrt(mx.squares)) / sqrt(my.squares);
    if (!isFinite(r)) return false;
    if (r > 1) r = 1;
    if (r < -1) r = -1;
    return checked(r, result);
}

/// Ordinary least-squares line [intercept, slope]. Reject constant x.
bool tryLinearRegression(const(double)[] x, const(double)[] y,
                         out double[2] result) nothrow {
    result = [double.nan, double.nan];
    Moments mx, my;
    real cross;
    if (x.length < 2 || !paired(x, y, mx, my, cross) || mx.squares <= 0)
        return false;
    real slope = cross / mx.squares;
    double physicalSlope, intercept;
    if (!checked((slope * my.scale) / mx.scale, physicalSlope) ||
        !checked((my.mean - slope * mx.mean) * my.scale, intercept)) return false;
    result = [intercept, physicalSlope];
    return true;
}

/// R-squared for simple OLS with intercept; undefined for constant x or y.
bool tryRSquared(const(double)[] x, const(double)[] y, out double result) nothrow {
    result = double.nan;
    double r;
    if (!tryCorrelation(x, y, r)) return false;
    result = r * r;
    return true;
}

private bool sortedCopy(const(double)[] values, out double[] sorted) {
    if (!values.length) return false;
    foreach (v; values) if (!isFinite(v)) return false;
    sorted = values.dup;
    sort(sorted);
    return true;
}

private bool percentileSorted(const(double)[] sorted, double p, out double result) {
    if (p == 0 || sorted.length == 1) return checked(sorted[0], result);
    if (p == 100) return checked(sorted[$ - 1], result);
    real index = (cast(real)p / 100) * cast(real)(sorted.length - 1);
    auto lower = cast(size_t)index;
    if (lower >= sorted.length - 1) return checked(sorted[$ - 1], result);
    real fraction = index - cast(real)lower;
    return checked(cast(real)sorted[lower] * (1 - fraction) +
        cast(real)sorted[lower + 1] * fraction, result);
}

/// Type-7 linear percentile (0..100 inclusive); input remains unchanged.
bool tryPercentile(const(double)[] values, double p, out double result) {
    result = double.nan;
    double[] sorted;
    return isFinite(p) && p >= 0 && p <= 100 && sortedCopy(values, sorted) &&
        percentileSorted(sorted, p, result);
}

/// Median (50th percentile).
bool tryMedian(const(double)[] values, out double result) {
    return tryPercentile(values, 50, result);
}

/// [Q1, Q2, Q3] using one sorted copy. All NaN on failure.
bool tryQuartiles(const(double)[] values, out double[3] result) {
    result = [double.nan, double.nan, double.nan];
    double[] sorted;
    double[3] candidate;
    if (!sortedCopy(values, sorted)) return false;
    foreach (i; 0 .. 3)
        if (!percentileSorted(sorted, cast(double)((i + 1) * 25), candidate[i]))
            return false;
    result = candidate;
    return true;
}

unittest {
    import std.math : isNaN;
    import uim.foundation.numerics.tolerance : approximatelyEqual;
    double[] x = [4.0, 1.0, 3.0, 2.0], y = [9.0, 3.0, 7.0, 5.0];
    double value;
    assert(tryMean(x, value) && approximatelyEqual(value, 2.5, 1e-12));
    assert(tryVariance(x, false, value) && approximatelyEqual(value, 1.25, 1e-12));
    assert(tryVariance(x, true, value) && approximatelyEqual(value, 5.0/3, 1e-12));
    assert(tryStandardDeviation(x, true, value) && approximatelyEqual(value, sqrt(5.0/3), 1e-12));
    assert(tryCovariance(x, y, false, value) && approximatelyEqual(value, 2.5, 1e-12));
    assert(tryCorrelation(x, y, value) && approximatelyEqual(value, 1, 1e-12));
    assert(tryCorrelation(x, [-9.0, -3.0, -7.0, -5.0], value) &&
        approximatelyEqual(value, -1, 1e-12));
    double[2] line;
    assert(tryLinearRegression(x, y, line) && approximatelyEqual(line[0], 1, 1e-12) &&
        approximatelyEqual(line[1], 2, 1e-12));
    assert(tryRSquared(x, y, value) && approximatelyEqual(value, 1, 1e-12));
    assert(tryMedian(x, value) && value == 2.5);
    assert(tryPercentile(x, 0, value) && value == 1);
    assert(tryPercentile(x, 100, value) && value == 4);
    double[3] quarters;
    assert(tryQuartiles(x, quarters) && quarters == [1.75, 2.5, 3.25]);
    assert(x == [4.0, 1.0, 3.0, 2.0]);
    assert(tryVariance([5.0], false, value) && value == 0);
    assert(!tryVariance([5.0], true, value) && isNaN(value));
    assert(!tryMean([], value) && isNaN(value));
    assert(!tryMean([1.0, double.infinity], value) && isNaN(value));
    assert(!tryCovariance(x, [1.0], false, value) && isNaN(value));
    assert(!tryCorrelation([1.0, 1.0], [1.0, 2.0], value) && isNaN(value));
    assert(!tryRSquared([1.0, 2.0], [1.0, 1.0], value) && isNaN(value));
    assert(!tryLinearRegression([1.0, 1.0], [1.0, 2.0], line) &&
        isNaN(line[0]) && isNaN(line[1]));
    assert(tryLinearRegression([1.0, 2.0], [7.0, 7.0], line) &&
        line[0] == 7 && line[1] == 0);
    assert(!tryPercentile(x, double.nan, value) && isNaN(value));
    assert(!tryPercentile(x, 101, value) && isNaN(value));
    assert(!tryQuartiles([], quarters) && isNaN(quarters[0]) && isNaN(quarters[2]));
    assert(tryMean([double.max, double.max], value) && value == double.max);
    assert(tryStandardDeviation([-1e200, 1e200], false, value) &&
        approximatelyEqual(value, 1e200, 0, 1e-12));
    assert(!tryVariance([-1e200, 1e200], false, value) && isNaN(value));
    assert(tryCorrelation([-1e200, 1e200], [-1e-200, 1e-200], value) &&
        approximatelyEqual(value, 1, 1e-12));
    assert(tryMedian([-double.max, double.max], value) && value == 0);
}

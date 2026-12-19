/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.foundation.numerics.optimization;

import std.math : isFinite;

/// Bounded golden-section minimization of a continuous unimodal objective.
/// Success means the remaining interval is within absoluteTolerance.
/// Invalid inputs, nonfinite evaluations, collapsed interior points and
/// exhausted iterations return false and NaN. Callback exceptions propagate.
bool tryGoldenSectionMinimum(scope double delegate(double) @safe pure f,
    double lower, double upper, double absoluteTolerance, size_t maxIterations,
    out double result) @safe pure {
    result = double.nan;
    if (f is null || !isFinite(lower) || !isFinite(upper) ||
        lower > upper || !isFinite(absoluteTolerance) ||
        absoluteTolerance <= 0 || maxIterations == 0) return false;

    immutable real ratio = 0.6180339887498948482L;
    foreach (iteration; 0 .. maxIterations) {
        if (cast(real)upper - cast(real)lower <= absoluteTolerance) break;
        double left = cast(double)(ratio * lower + (1 - ratio) * upper);
        double right = cast(double)((1 - ratio) * lower + ratio * upper);
        if (!(lower < left && left < right && right < upper)) return false;
        double fl = f(left), fr = f(right);
        if (!isFinite(fl) || !isFinite(fr)) return false;
        if (fl <= fr) upper = right;
        else lower = left;
    }
    if (cast(real)upper - cast(real)lower > absoluteTolerance) return false;
    double candidate = cast(double)(cast(real)lower / 2 + cast(real)upper / 2);
    if (!isFinite(candidate) || !isFinite(f(candidate))) return false;
    result = candidate;
    return true;
}

@safe unittest {
    import std.math : isNaN, abs;
    double delegate(double) @safe pure parabola = (double x) => (x-2)*(x-2);
    double delegate(double) @safe pure identity = (double x) => x;
    double delegate(double) @safe pure invalid = (double x) => double.nan;
    double result;
    assert(tryGoldenSectionMinimum(parabola, -4, 10, 1e-9, 100, result)
        && abs(result - 2) < 1e-8);
    assert(tryGoldenSectionMinimum(identity, 0, 10, 1e-9, 100, result)
        && abs(result) < 1e-9);
    assert(tryGoldenSectionMinimum(identity, 2, 2, 1e-9, 1, result) && result == 2);
    assert(!tryGoldenSectionMinimum(identity, 2, 1, 1e-9, 100, result) && isNaN(result));
    assert(!tryGoldenSectionMinimum(identity, 0, 1, 0, 100, result) && isNaN(result));
    assert(!tryGoldenSectionMinimum(identity, 0, 1, 1e-9, 0, result) && isNaN(result));
    assert(!tryGoldenSectionMinimum(identity, 0, 1, 1e-9, 1, result) && isNaN(result));
    assert(!tryGoldenSectionMinimum(invalid, 0, 1, 1e-9, 100, result) && isNaN(result));
    assert(!tryGoldenSectionMinimum(null, 0, 1, 1e-9, 100, result) && isNaN(result));
}

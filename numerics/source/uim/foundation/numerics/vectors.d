/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.foundation.numerics.vectors;

import std.math : abs, sqrt, isFinite;

@safe pure:

/// Checked dot product of nonempty vectors of equal length. Numerical
/// failure (including a nonfinite input or output) returns false and NaN.
bool tryVectorDot(const(double)[] lhs, const(double)[] rhs, out double result) {
    result = double.nan;
    if (lhs.length == 0 || lhs.length != rhs.length) return false;
    real sum = 0;
    foreach (i; 0 .. lhs.length) {
        if (!isFinite(lhs[i]) || !isFinite(rhs[i])) return false;
        sum += cast(real)lhs[i] * cast(real)rhs[i];
        if (!isFinite(sum)) return false;
    }
    const converted = cast(double)sum;
    if (!isFinite(converted)) return false;
    result = converted;
    return true;
}

private bool scaledLength(const(double)[] vector, out real scale, out real length) {
    scale = 0;
    length = 0;
    if (vector.length == 0) return false;
    foreach (value; vector) {
        if (!isFinite(value)) return false;
        real magnitude = abs(cast(real)value);
        if (magnitude > scale) scale = magnitude;
    }
    if (scale == 0) return true;
    real squares = 0;
    foreach (value; vector) {
        real relative = cast(real)value / scale;
        squares += relative * relative;
    }
    length = sqrt(squares);
    return isFinite(length);
}

/// Euclidean norm with scaling to avoid squaring huge or tiny inputs.
bool tryVectorNorm(const(double)[] vector, out double result) {
    result = double.nan;
    real scale, length;
    if (!scaledLength(vector, scale, length)) return false;
    const converted = cast(double)(scale * length);
    if (!isFinite(converted)) return false;
    result = converted;
    return true;
}

/// Normalize without first converting the full norm to double. Zero,
/// empty and nonfinite vectors fail with a null output.
bool tryNormalizeVector(const(double)[] vector, out double[] result) {
    result = null;
    real scale, length;
    if (!scaledLength(vector, scale, length) || scale == 0 || length == 0)
        return false;
    auto values = new double[vector.length];
    foreach (i, value; vector) {
        values[i] = cast(double)((cast(real)value / scale) / length);
        if (!isFinite(values[i])) return false;
    }
    result = values;
    return true;
}

/// Cross product for two three-dimensional vectors.
bool tryCrossProduct(const(double)[] lhs, const(double)[] rhs, out double[] result) {
    result = null;
    if (lhs.length != 3 || rhs.length != 3) return false;
    foreach (i; 0 .. 3)
        if (!isFinite(lhs[i]) || !isFinite(rhs[i])) return false;
    auto values = new double[3];
    foreach (i; 0 .. 3) {
        const j = (i + 1) % 3;
        const k = (i + 2) % 3;
        values[i] = cast(double)(cast(real)lhs[j] * rhs[k] -
                                 cast(real)lhs[k] * rhs[j]);
        if (!isFinite(values[i])) return false;
    }
    result = values;
    return true;
}

@safe unittest {
    import std.math : isNaN;
    import uim.foundation.numerics.tolerance : approximatelyEqual;
    double scalar;
    double[] vector;
    assert(tryVectorDot([1.0, 2.0], [3.0, 4.0], scalar) && scalar == 11);
    assert(!tryVectorDot([1.0], [1.0, 2.0], scalar) && isNaN(scalar));
    assert(!tryVectorDot([double.infinity], [0.0], scalar) && isNaN(scalar));
    assert(!tryVectorDot([double.max], [2.0], scalar) && isNaN(scalar));
    assert(tryVectorNorm([3.0, 4.0], scalar) && scalar == 5);
    assert(tryVectorNorm([0.0, 0.0], scalar) && scalar == 0);
    assert(tryVectorNorm([1e-300, 1e-300], scalar) &&
           approximatelyEqual(scalar, 1.414213562373095e-300, 0, 1e-14));
    assert(!tryVectorNorm([double.max, double.max], scalar) && isNaN(scalar));
    assert(!tryVectorNorm([], scalar) && isNaN(scalar));
    assert(tryNormalizeVector([double.max, double.max], vector));
    assert(approximatelyEqual(vector[0], sqrt(0.5), 1e-14));
    assert(approximatelyEqual(vector[1], sqrt(0.5), 1e-14));
    assert(!tryNormalizeVector([0.0, 0.0], vector) && vector is null);
    assert(!tryNormalizeVector([double.nan], vector) && vector is null);
    assert(tryCrossProduct([1.0, 0.0, 0.0], [0.0, 1.0, 0.0], vector)
           && vector == [0.0, 0.0, 1.0]);
    assert(!tryCrossProduct([1.0], [2.0], vector) && vector is null);
}

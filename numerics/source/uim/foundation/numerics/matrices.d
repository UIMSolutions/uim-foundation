/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.foundation.numerics.matrices;

import std.math : abs, isFinite;

@safe pure:

// Validate rectangular, nonempty, finite input before allocating output.
private bool matrixShape(const(double[][]) matrix, out size_t rows, out size_t cols) {
    rows = matrix.length;
    cols = 0;
    if (rows == 0) return false;
    cols = matrix[0].length;
    if (cols == 0) return false;
    foreach (row; matrix) {
        if (row.length != cols) return false;
        foreach (value; row)
            if (!isFinite(value)) return false;
    }
    return true;
}

/// Rectangular matrix multiplication. Incompatible, ragged, empty,
/// nonfinite or unrepresentable result: false and null output.
bool tryMatrixMultiply(const(double[][]) lhs, const(double[][]) rhs,
                       out double[][] result) {
    result = null;
    size_t rows, inner, rhsRows, cols;
    if (!matrixShape(lhs, rows, inner) ||
        !matrixShape(rhs, rhsRows, cols) || inner != rhsRows) return false;
    // Guard element count overflow (not a general memory budget).
    if (rows > size_t.max / cols / double.sizeof) return false;
    auto values = new double[][](rows, cols);
    foreach (i; 0 .. rows) {
        foreach (j; 0 .. cols) {
            real sum = 0;
            foreach (k; 0 .. inner) {
                sum += cast(real)lhs[i][k] * rhs[k][j];
                if (!isFinite(sum)) return false;
            }
            values[i][j] = cast(double)sum;
            if (!isFinite(values[i][j])) return false;
        }
    }
    result = values;
    return true;
}

/// Matrix times column vector; same checked contract.
bool tryMatrixVectorMultiply(const(double[][]) matrix, const(double)[] vector,
                             out double[] result) {
    import uim.foundation.numerics.vectors : tryVectorDot;
    result = null;
    size_t rows, cols;
    if (!matrixShape(matrix, rows, cols) || cols != vector.length) return false;
    auto values = new double[rows];
    foreach (i; 0 .. rows)
        if (!tryVectorDot(matrix[i], vector, values[i])) return false;
    result = values;
    return true;
}

/// Return an independently allocated transpose.
bool tryTranspose(const(double[][]) matrix, out double[][] result) {
    result = null;
    size_t rows, cols;
    if (!matrixShape(matrix, rows, cols) ||
        rows > size_t.max / cols / double.sizeof) return false;
    auto values = new double[][](cols, rows);
    foreach (i; 0 .. rows)
        foreach (j; 0 .. cols)
            values[j][i] = matrix[i][j];
    result = values;
    return true;
}

/// Solve a nonempty square linear system using scaled partial pivoting.
/// A pivot ratio at or below relativePivotTolerance is rejected (zero
/// tolerance rejects only zero pivots). Tolerance is finite in [0,1).
/// Inputs are not mutated. Failure returns false and a null solution.
/// Approximate floating-point solution; not a condition-number estimator.
bool trySolveLinearSystem(const(double[][]) matrix, const(double)[] rhs,
                          double relativePivotTolerance, out double[] solution) {
    solution = null;
    size_t n, cols;
    if (!matrixShape(matrix, n, cols) || n != cols || rhs.length != n ||
        !isFinite(relativePivotTolerance) || relativePivotTolerance < 0 ||
        relativePivotTolerance >= 1 ||
        n > size_t.max / n / real.sizeof) return false;

    auto work = new real[][](n, n);
    auto values = new real[n];
    auto scales = new real[n];
    foreach (i; 0 .. n) {
        if (!isFinite(rhs[i])) return false;
        values[i] = rhs[i];
        real scale = 0;
        foreach (j; 0 .. n) {
            work[i][j] = matrix[i][j];
            real magnitude = abs(work[i][j]);
            if (magnitude > scale) scale = magnitude;
        }
        if (scale == 0) return false;
        scales[i] = scale;
    }

    foreach (k; 0 .. n) {
        size_t pivot = k;
        real best = 0;
        foreach (i; k .. n) {
            real ratio = abs(work[i][k]) / scales[i];
            if (!isFinite(ratio)) return false;
            if (ratio > best) {
                best = ratio;
                pivot = i;
            }
        }
        if (best <= relativePivotTolerance) return false;
        if (pivot != k) {
            auto row = work[k]; work[k] = work[pivot]; work[pivot] = row;
            auto value = values[k]; values[k] = values[pivot]; values[pivot] = value;
            auto scale = scales[k]; scales[k] = scales[pivot]; scales[pivot] = scale;
        }
        foreach (i; k + 1 .. n) {
            real factor = work[i][k] / work[k][k];
            if (!isFinite(factor)) return false;
            work[i][k] = 0;
            foreach (j; k + 1 .. n) {
                work[i][j] -= factor * work[k][j];
                if (!isFinite(work[i][j])) return false;
            }
            values[i] -= factor * values[k];
            if (!isFinite(values[i])) return false;
        }
    }

    auto x = new real[n];
    auto converted = new double[n];
    foreach_reverse (i; 0 .. n) {
        real remainder = values[i];
        foreach (j; i + 1 .. n) {
            remainder -= work[i][j] * x[j];
            if (!isFinite(remainder)) return false;
        }
        x[i] = remainder / work[i][i];
        converted[i] = cast(double)x[i];
        if (!isFinite(x[i]) || !isFinite(converted[i])) return false;
    }
    solution = converted;
    return true;
}

@safe unittest {
    import uim.foundation.numerics.tolerance : approximatelyEqual;
    double[][] matrix;
    double[] vector;
    assert(tryMatrixMultiply([[1.0, 2.0], [3.0, 4.0]],
                             [[2.0], [1.0]], matrix));
    assert(matrix == [[4.0], [10.0]]);
    assert(!tryMatrixMultiply([[1.0, 2.0]], [[2.0]], matrix) && matrix is null);
    assert(!tryMatrixMultiply([[1.0], [2.0, 3.0]], [[1.0]], matrix)
           && matrix is null);
    assert(!tryMatrixMultiply([[double.max]], [[2.0]], matrix) && matrix is null);
    assert(!tryMatrixMultiply([], [[1.0]], matrix) && matrix is null);
    assert(tryMatrixVectorMultiply([[1.0, 2.0], [3.0, 4.0]], [2.0, 1.0], vector)
           && vector == [4.0, 10.0]);
    assert(!tryMatrixVectorMultiply([[1.0]], [double.nan], vector) && vector is null);
    assert(tryTranspose([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]], matrix)
           && matrix == [[1.0, 4.0], [2.0, 5.0], [3.0, 6.0]]);
    assert(!tryTranspose([[1.0], []], matrix) && matrix is null);

    double[][] a = [[0.0, 2.0], [1.0, 3.0]];
    double[] b = [4.0, 5.0];
    assert(trySolveLinearSystem(a, b, 1e-12, vector));
    assert(approximatelyEqual(vector[0], -1, 1e-12));
    assert(approximatelyEqual(vector[1], 2, 1e-12));
    assert(a == [[0.0, 2.0], [1.0, 3.0]] && b == [4.0, 5.0]);
    assert(tryMatrixVectorMultiply(a, vector, b));
    assert(approximatelyEqual(b[0], 4, 1e-12) && approximatelyEqual(b[1], 5, 1e-12));
    assert(trySolveLinearSystem([[1e-200, 0.0], [0.0, 1e200]],
                                [2e-200, 3e200], 1e-12, vector));
    assert(approximatelyEqual(vector[0], 2, 1e-12) && approximatelyEqual(vector[1], 3, 1e-12));
    assert(!trySolveLinearSystem([[1.0, 2.0], [2.0, 4.0]],
                                 [3.0, 6.0], 1e-12, vector) && vector is null);
    assert(!trySolveLinearSystem([[1.0, 1.0], [1.0, 1.0 + 1e-14]],
                                 [2.0, 2.0], 1e-12, vector) && vector is null);
    assert(!trySolveLinearSystem([[1.0]], [1.0], double.nan, vector) && vector is null);
    assert(!trySolveLinearSystem([[0.0]], [0.0], 0, vector) && vector is null);
    assert(!trySolveLinearSystem([[1.0, 2.0]], [1.0], 0, vector) && vector is null);
}

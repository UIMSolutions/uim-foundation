/****************************************************************************************************************
* Copyright: © 2018-2025 Ozan Nurettin Süel (aka UIManufaktur)                                                  *
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.         *
* Authors: Ozan Nurettin Süel (aka UIManufaktur)                                                                *
*****************************************************************************************************************/
module uim.foundation.types.images.raster;

import std.exception : enforce;

/// Row-major pixel buffer, independent of rendering, codecs and color representation.
/// Copying the struct shares its backing array; use dup for an independent buffer.
/// Element values themselves follow the normal D copy semantics of T.
struct Raster(T) {
    private size_t columns, rows;
    private T[] pixels;

    this(size_t width, size_t height) {
        pixels = new T[checkedArea(width, height)];
        columns = width;
        rows = height;
    }

    /// Copies the provided pixels; no alias to the caller's array is retained.
    static Raster fromData(T[] data, size_t width, size_t height) {
        enforce(data.length == checkedArea(width, height), "Raster shape mismatch");
        Raster result;
        result.columns = width;
        result.rows = height;
        result.pixels = data.dup;
        return result;
    }

    size_t width() const { return columns; }
    size_t height() const { return rows; }

    /// Independent pixel buffer (not a deep copy of objects referenced by pixels).
    Raster dup() {
        return fromData(pixels, columns, rows);
    }

    T opIndex(size_t x, size_t y) {
        return pixels[offset(x, y)];
    }

    const(T) opIndex(size_t x, size_t y) const {
        return pixels[offset(x, y)];
    }

    void opIndexAssign(T value, size_t x, size_t y) {
        pixels[offset(x, y)] = value;
    }

    void fill(T value) {
        pixels[] = value;
    }

    private size_t offset(size_t x, size_t y) const {
        enforce(x < columns && y < rows, "Raster index out of bounds");
        return y * columns + x;
    }

    private static size_t checkedArea(size_t width, size_t height) {
        enforce(height == 0 || width <= size_t.max / height, "Raster area overflow");
        auto area = width * height;
        enforce(area <= size_t.max / T.sizeof, "Raster byte size overflow");
        return area;
    }
}

unittest {
    import std.exception : assertThrown;
    auto image = Raster!int(3, 2);
    image.fill(7);
    image[2, 1] = 9;
    assert(image.width == 3 && image.height == 2);
    assert(image[0, 0] == 7 && image[2, 1] == 9);
    auto copy = image.dup;
    copy[2, 1] = 4;
    assert(image[2, 1] == 9);
    int[] input = [1, 2, 3, 4];
    auto custom = Raster!int.fromData(input, 2, 2);
    input[0] = 99;
    assert(custom[0, 0] == 1 && custom[0, 1] == 3);
    const fixedImage = custom;
    assert(fixedImage[1, 1] == 4);
    assertThrown(custom[2, 0]);
    assertThrown(custom[0, 2] = 1);
    assertThrown(Raster!int.fromData(input, 3, 2));
    assertThrown(Raster!int(size_t.max, 2));
    auto empty = Raster!int(0, 2);
    assert(empty.width == 0 && empty.height == 2);
    assertThrown(empty[0, 0]);
}

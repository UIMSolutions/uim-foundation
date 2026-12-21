// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.foundation.plist.value;

import std.datetime : SysTime;
import std.exception : enforce;
import std.math : isFinite;

/// Explicit unassigned state; empty string, zero, false and empty containers are values.
enum PlistType { unassigned, string_, integer, floating, boolean, date, data, array, dictionary }

/// Native property-list value. Accessors are strict; no implicit type coercion.
/// Containers are encapsulated: input containers are copied and no mutable view
/// of internal storage is exposed. Use copy() for an independent recursive copy.
struct PlistValue {
    private PlistType kind;
    private string text;
    private long number;
    private double fraction;
    private bool flag;
    private SysTime time;
    private ubyte[] bytes;
    private PlistValue[] items;
    private PlistValue[string] members;

    this(string value) { kind = PlistType.string_; text = value; }
    this(int value) { kind = PlistType.integer; number = value; }
    this(long value) { kind = PlistType.integer; number = value; }
    this(double value) {
        enforce(isFinite(value), "Property list requires a finite real");
        kind = PlistType.floating;
        fraction = value;
    }
    this(bool value) { kind = PlistType.boolean; flag = value; }
    this(SysTime value) { kind = PlistType.date; time = value; }
    this(ubyte[] value) { kind = PlistType.data; bytes = value.dup; }
    this(PlistValue[] value) {
        foreach (item; value) enforce(item.isAssigned(), "Unassigned array item");
        kind = PlistType.array;
        items = value.dup;
    }
    this(PlistValue[string] value) {
        foreach (item; value) enforce(item.isAssigned(), "Unassigned dictionary member");
        kind = PlistType.dictionary;
        members = value.dup;
    }

    PlistType type() const { return kind; }
    bool isAssigned() const { return kind != PlistType.unassigned; }
    string asString() const { enforce(kind == PlistType.string_, "Expected string"); return text; }
    long asInt() const { enforce(kind == PlistType.integer, "Expected integer"); return number; }
    double asFloat() const { enforce(kind == PlistType.floating, "Expected real"); return fraction; }
    bool asBool() const { enforce(kind == PlistType.boolean, "Expected boolean"); return flag; }
    SysTime asDate() const { enforce(kind == PlistType.date, "Expected date"); return time; }
    ubyte[] asData() const { enforce(kind == PlistType.data, "Expected data"); return bytes.dup; }

    PlistValue[] asArray() const {
        enforce(kind == PlistType.array, "Expected array");
        PlistValue[] result;
        foreach (item; items) result ~= item.copy();
        return result;
    }

    PlistValue[string] asDict() const {
        enforce(kind == PlistType.dictionary, "Expected dictionary");
        PlistValue[string] result;
        foreach (key, item; members) result[key] = item.copy();
        return result;
    }

    // Package-private read-only traversal for bounded serializers. This avoids
    // recursively copying an entire subtree before checking the next depth.
    package size_t arrayLength() const { return items.length; }
    package const(PlistValue) arrayItem(size_t index) const { return items[index]; }
    package string[] memberKeys() const { return members.keys; }
    package const(PlistValue) memberValue(string key) const { return members[key]; }

    /// Missing and unassigned are not the same as an assigned zero or false.
    /// On absence the output remains unchanged.
    bool tryMember(string key, ref PlistValue result) const {
        enforce(kind == PlistType.dictionary, "Expected dictionary");
        auto found = key in members;
        if (found is null) return false;
        result = (*found).copy();
        return true;
    }

    PlistValue copy() const {
        final switch (kind) {
            case PlistType.unassigned: return PlistValue.init;
            case PlistType.string_: return PlistValue(text);
            case PlistType.integer: return PlistValue(number);
            case PlistType.floating: return PlistValue(fraction);
            case PlistType.boolean: return PlistValue(flag);
            case PlistType.date: return PlistValue(asDate());
            case PlistType.data: return PlistValue(asData());
            case PlistType.array: return PlistValue(asArray());
            case PlistType.dictionary: return PlistValue(asDict());
        }
    }
}

unittest {
    import std.exception : assertThrown;
    assert(!PlistValue.init.isAssigned());
    assert(PlistValue("").isAssigned && PlistValue("").asString == "");
    assert(PlistValue(0).asInt == 0 && !PlistValue(false).asBool);
    assert(PlistValue(1.25).asFloat == 1.25);
    assertThrown(PlistValue("001").asInt());
    assertThrown(PlistValue(0).asBool());
    assertThrown(PlistValue(double.nan));
    assertThrown(PlistValue([PlistValue.init]));
    assertThrown(PlistValue(["x": PlistValue.init]));
    ubyte[] raw = [0, 1, 255];
    auto data = PlistValue(raw);
    raw[0] = 9;
    auto returned = data.asData;
    returned[1] = 9;
    assert(data.asData == [0, 1, 255]);
    PlistValue[] array = [data];
    PlistValue[string] dict = ["empty": PlistValue(0), "nested": PlistValue(array)];
    auto root = PlistValue(dict);
    dict["empty"] = PlistValue(7);
    array[0] = PlistValue("other");
    auto result = PlistValue("unchanged");
    assert(!root.tryMember("missing", result) && result.asString == "unchanged");
    assert(root.tryMember("empty", result) && result.asInt == 0);
    auto copied = root.copy().asDict;
    auto nested = copied["nested"].asArray;
    auto returnedBytes = nested[0].asData;
    returnedBytes[2] = 0;
    assert(root.asDict["nested"].asArray[0].asData == [0, 1, 255]);
}

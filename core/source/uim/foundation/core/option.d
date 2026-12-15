// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.option;

/// An explicitly optional value. Default construction yields none.
/// Access is checked even in release builds.
struct Option(T) {
    private bool present;
    private T payload;

    static Option some(T value) {
        Option result;
        result.payload = value;
        result.present = true;
        return result;
    }

    static Option none() {
        return Option.init;
    }

    bool hasValue() const @safe pure nothrow @nogc {
        return present;
    }

    T get() {
        if (!present)
            throw new Exception("Option has no value");
        return payload;
    }

    T valueOr(T fallback) {
        return present ? payload : fallback;
    }
}

@safe unittest {
    auto absent = Option!int.none();
    assert(!absent.hasValue);
    assert(absent.valueOr(42) == 42);
    auto zero = Option!int.some(0);
    assert(zero.hasValue && zero.get() == 0);
    assert(zero.valueOr(42) == 0);
    auto empty = Option!string.some("");
    assert(empty.hasValue && empty.get() == "");
    bool rejected;
    try absent.get();
    catch (Exception) rejected = true;
    assert(rejected);
}

// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.result;

/// Explicit outcome. Default construction is uninitialized, never success.
/// Both payloads must be default-initializable and assignable.
struct Result(T, E) {
    private enum State : ubyte { unset, success, failure }
    private State state;
    private T payload;
    private E problem;

    static Result ok(T value) {
        Result result;
        result.payload = value;
        result.state = State.success;
        return result;
    }

    static Result err(E error) {
        Result result;
        result.problem = error;
        result.state = State.failure;
        return result;
    }

    bool isInitialized() const @safe pure nothrow @nogc {
        return state != State.unset;
    }

    bool isOk() const @safe pure nothrow @nogc {
        return state == State.success;
    }

    bool isErr() const @safe pure nothrow @nogc {
        return state == State.failure;
    }

    T value() {
        if (!isOk)
            throw new Exception("Result does not contain a success value");
        return payload;
    }

    E error() {
        if (!isErr)
            throw new Exception("Result does not contain an error");
        return problem;
    }
}

@safe unittest {
    alias R = Result!(int, string);
    R initial;
    assert(!initial.isInitialized && !initial.isOk && !initial.isErr);
    auto success = R.ok(0);
    assert(success.isInitialized && success.isOk && success.value() == 0);
    auto failure = R.err("invalid");
    assert(failure.isInitialized && failure.isErr && failure.error() == "invalid");
    bool rejected;
    try failure.value();
    catch (Exception) rejected = true;
    assert(rejected);
    rejected = false;
    try initial.error();
    catch (Exception) rejected = true;
    assert(rejected);
    auto same = Result!(string, string).ok("value");
    assert(same.isOk && same.value() == "value");
}

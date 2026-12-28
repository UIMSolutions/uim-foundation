// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.errors.result;
import uim.foundation.errors.error : ErrorInfo, ErrorCode, ErrorCategory;
import std.exception : enforce;

enum ResultState { uninitialized, success, failure }

/// Explicit three-state result. No implicit success from T.init.
/// Initial contract: copyable, default-initializable value types and references.
struct Result(T) if (!is(T == void) && __traits(compiles, { T value = T.init; T copy = value; })) {
    private ResultState status;
    private T data;
    private ErrorInfo problem;
    static Result success(T value) {
        Result result;
        result.data = value;
        result.status = ResultState.success;
        return result;
    }
    static Result failure(ErrorInfo error) {
        enforce(error.isAssigned(), "Failure requires an error");
        Result result;
        result.problem = error;
        result.status = ResultState.failure;
        return result;
    }
    ResultState state() const { return status; }
    bool isSuccess() const { return status == ResultState.success; }
    bool isFailure() const { return status == ResultState.failure; }
    T value() { enforce(isSuccess(), "Result has no success value"); return data; }
    ErrorInfo error() const { enforce(isFailure(), "Result has no failure value"); return problem; }
    /// Callback exceptions propagate. A failure is forwarded without calling the callback.
    auto map(F)(F transform) {
        alias U = typeof(transform(data));
        enforce(status != ResultState.uninitialized, "Uninitialized result");
        if (isFailure()) return Result!U.failure(problem);
        return Result!U.success(transform(data));
    }
}

/// Explicit result for operations without a payload.
struct UnitResult {
    private Result!bool inner;
    static UnitResult success() { return UnitResult(Result!bool.success(true)); }
    static UnitResult failure(ErrorInfo error) { return UnitResult(Result!bool.failure(error)); }
    ResultState state() const { return inner.state; }
    bool isSuccess() const { return inner.isSuccess; }
    bool isFailure() const { return inner.isFailure; }
    ErrorInfo error() const { return inner.error; }
}
unittest {
    import std.exception : assertThrown;
    auto error = ErrorInfo(ErrorCode("product.missing"), "Not found", ErrorCategory.notFound);
    auto ok = Result!int.success(0);
    assert(ok.isSuccess && ok.value == 0);
    auto bad = Result!int.failure(error);
    assert(bad.isFailure && bad.error.code.value == "product.missing");
    assertThrown(bad.value());
    assertThrown(ok.error());
    Result!int unset;
    assert(unset.state == ResultState.uninitialized && !unset.isSuccess && !unset.isFailure);
    assertThrown(unset.value());
    assertThrown(Result!int.failure(ErrorInfo.init));
    assert(ok.map((int x) => x + 1).value == 1);
    assert(bad.map((int x) => x + 1).isFailure);
    int calls = 0;
    auto increment = (int x) { ++calls; return x + 2; };
    assert(ok.map(increment).value == 2 && calls == 1);
    assert(bad.map(increment).isFailure && calls == 1);
    assertThrown(unset.map(increment));
    assert(calls == 1);
    assert(UnitResult.success().isSuccess);
    assert(UnitResult.failure(error).isFailure);
}

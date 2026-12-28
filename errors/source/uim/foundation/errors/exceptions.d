// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.errors.exceptions;
import uim.foundation.errors.error : ErrorInfo;
import std.exception : enforce;

/// Catchable technical exception. Do not expose source locations or stack traces to clients.
class FoundationException : Exception {
    private ErrorInfo details;
    this(ErrorInfo error, string file = __FILE__, size_t line = __LINE__) {
        super("Foundation operation failed", file, line);
        enforce(error.isAssigned(), "Exception requires an error");
        details = error;
    }
    ErrorInfo error() const { return details; }
}
unittest {
    import uim.foundation.errors.error : ErrorCode;
    auto ex = new FoundationException(ErrorInfo(ErrorCode("internal.failure"), "Internal detail"));
    assert(ex.error.code.value == "internal.failure");
    assert(ex.msg == "Foundation operation failed");
}

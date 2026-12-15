// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.errors.error;
import std.exception : enforce;

enum ErrorCategory { unspecified, validation, notFound, conflict, permission, unavailable, internal }
enum Severity { error, warning, info, critical }

/// A stable machine-readable code; default is explicitly unassigned.
struct ErrorCode {
    private string data;
    this(string text) {
        enforce(text.length > 0 && text.length <= 128, "Invalid error code length");
        foreach (c; text)
            enforce((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') ||
                (c >= '0' && c <= '9') || c == '.' || c == '_' || c == '-',
                "Invalid error code character");
        data = text;
    }
    bool isAssigned() const { return data.length != 0; }
    string value() const { return data; }
}

/// Transport-neutral value. Message is explicitly chosen by the producer,
/// never populated automatically from an exception or stack trace.
struct ErrorInfo {
    private ErrorCode errorCode;
    private string text;
    private ErrorCategory kind;
    private Severity level;
    this(ErrorCode code, string message,
         ErrorCategory category = ErrorCategory.unspecified,
         Severity severity = Severity.error) {
        enforce(code.isAssigned(), "Error code required");
        errorCode = code;
        text = message;
        kind = category;
        level = severity;
    }
    bool isAssigned() const { return errorCode.isAssigned(); }
    ErrorCode code() const { return errorCode; }
    string message() const { return text; }
    ErrorCategory category() const { return kind; }
    Severity severity() const { return level; }
}
unittest {
    import std.exception : assertThrown;
    assert(!ErrorInfo.init.isAssigned());
    assertThrown(ErrorCode("bad code"));
    assertThrown(ErrorCode(""));
    assertThrown(ErrorInfo(ErrorCode.init, "message"));
    auto error = ErrorInfo(ErrorCode("product.missing"), "Not found", ErrorCategory.notFound);
    assert(error.code.value == "product.missing");
    assert(error.category == ErrorCategory.notFound);
}

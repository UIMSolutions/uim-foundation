// Copyright (c) 2018-2026 Ozan Nurettin Süel (UI Manufaktur).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.core.errors;

import uim.foundation.core.result : Result;
import uim.foundation.core.validation : ValidationResult, ValidationIssue;

/// Stable namespaced ASCII code, e.g. "inventory.item_not_found".
/// Default construction is invalid. No automatic normalization.
struct ErrorCode {
    private string text;

    static bool tryCreate(string input, out ErrorCode output)
        @safe pure nothrow @nogc {
        if (input.length == 0) return false;
        bool start = true;
        foreach (c; input) {
            if (start) {
                if (c < 'a' || c > 'z') return false;
                start = false;
            } else if (c == '.') {
                start = true;
            } else if (!((c >= 'a' && c <= 'z') ||
                         (c >= '0' && c <= '9') || c == '_')) {
                return false;
            }
        }
        if (start) return false;
        output.text = input;
        return true;
    }

    bool isValid() const @safe pure nothrow @nogc {
        return text.length != 0;
    }

    string toString() const @safe pure nothrow @nogc {
        return text;
    }
}

/// Semantic category, independent of protocols and logging severity.
enum ErrorCategory : string {
    unknown = "unknown",
    validation = "validation",
    notFound = "not_found",
    conflict = "conflict",
    forbidden = "forbidden",
    unauthenticated = "unauthenticated",
    unavailable = "unavailable",
    timeout = "timeout",
    internal = "internal"
}

/// Minimal diagnostic context. No arbitrary request data or stack traces.
/// Callers must still ensure that these values are suitable for their audience.
struct ErrorContext {
    string operation;
    string correlationId;
}

/// Value-like error descriptor. Message is a diagnostic, not trusted UI text.
/// Default construction is invalid. No clock, logging or transport dependency.
struct ErrorInfo {
    private ErrorCode errorCode;
    private ErrorCategory errorCategory;
    private string diagnostic;
    private ErrorContext errorContext;
    private ValidationIssue[] validationEntries;

    static bool tryCreate(ErrorCode code, ErrorCategory category,
                          string message, out ErrorInfo output,
                          ErrorContext context = ErrorContext.init) @safe {
        import uim.foundation.core.enums : isDeclaredEnumValue;
        if (!code.isValid || !isDeclaredEnumValue(category) ||
            category == ErrorCategory.unknown || message.length == 0)
            return false;
        output.errorCode = code;
        output.errorCategory = category;
        output.diagnostic = message;
        output.errorContext = context;
        return true;
    }

    bool isValid() const @safe pure nothrow @nogc {
        return errorCode.isValid;
    }

    ErrorCode code() const @safe { return errorCode; }
    ErrorCategory category() const @safe { return errorCategory; }
    string message() const @safe { return diagnostic; }
    ErrorContext context() const @safe { return errorContext; }

    /// Independent snapshot; callers cannot mutate the stored issues.
    ValidationIssue[] issues() const @safe {
        return validationEntries.dup;
    }
}

/// Reuse existing Result instead of introducing a competing outcome type.
alias Outcome(T) = Result!(T, ErrorInfo);

/// Convert invalid validation results into structured errors.
/// Valid results (including warning-only results) return false.
bool tryValidationError(const ref ValidationResult validation,
                        out ErrorInfo output,
                        ErrorContext context = ErrorContext.init) @safe {
    if (validation.isValid) return false;
    ErrorCode code;
    if (!ErrorCode.tryCreate("foundation.validation_failed", code))
        return false;
    if (!ErrorInfo.tryCreate(code, ErrorCategory.validation,
                             "Validation failed", output, context))
        return false;
    output.validationEntries = validation.issues;
    return true;
}

@safe unittest {
    ErrorCode code;
    assert(!code.isValid);
    assert(ErrorCode.tryCreate("inventory.item_not_found", code));
    assert(code.toString() == "inventory.item_not_found");
    foreach (invalid; ["", ".a", "a.", "a..b", "A.b", "1a", "a b", "a-b", "a.1b", "grö ße"]) {
        assert(!ErrorCode.tryCreate(invalid, code));
        assert(!code.isValid);
    }
    assert(ErrorCode.tryCreate("inventory.item_not_found", code));
    ErrorInfo info;
    assert(!info.isValid);
    assert(ErrorInfo.tryCreate(code, ErrorCategory.notFound, "Item not found",
                               info, ErrorContext("load", "request-1")));
    assert(info.isValid && info.code.toString() == "inventory.item_not_found");
    assert(info.category == ErrorCategory.notFound);
    assert(info.message == "Item not found");
    assert(info.context.correlationId == "request-1");
    auto failed = Outcome!int.err(info);
    assert(failed.isErr && failed.error().category == ErrorCategory.notFound);
    auto success = Outcome!int.ok(42);
    assert(success.isOk && success.value() == 42);
    assert(!ErrorInfo.tryCreate(code, ErrorCategory.unknown, "x", info));
    assert(!info.isValid);
    assert(!ErrorInfo.tryCreate(code, cast(ErrorCategory)"invalid", "x", info));
    assert(!ErrorInfo.tryCreate(code, ErrorCategory.internal, "", info));
    assert(!ErrorInfo.tryCreate(ErrorCode.init, ErrorCategory.internal, "x", info));

    ValidationResult validation;
    validation.addWarning("length", "name", "Short name");
    assert(!tryValidationError(validation, info));
    assert(!info.isValid);
    validation.addError("required", "id", "Required");
    assert(tryValidationError(validation, info, ErrorContext("create", "request-2")));
    assert(info.category == ErrorCategory.validation);
    assert(info.code.toString() == "foundation.validation_failed");
    assert(info.issues.length == 2);
    auto copy = info.issues;
    copy[0].message = "Changed";
    assert(info.issues[0].message == "Short name");
    validation.addError("other", "name", "Invalid");
    assert(info.issues.length == 2);
}

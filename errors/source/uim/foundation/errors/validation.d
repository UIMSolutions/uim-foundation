// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.errors.validation;
import uim.foundation.errors.error : ErrorCode, ErrorInfo, ErrorCategory, Severity;
import std.exception : enforce;

struct ValidationIssue {
    string path;
    ErrorInfo error;
}

/// Empty report is valid. Warnings and info do not block validation.
/// Copies use independent array storage on append.
struct ValidationResult {
    private ValidationIssue[] items;
    void add(string path, ErrorInfo error) {
        enforce(error.isAssigned(), "Validation issue requires an error");
        items = items.dup;
        items ~= ValidationIssue(path, error);
    }
    /// Convenience methods for structured validation diagnostics. Codes are
    /// checked by ErrorCode; an invalid code leaves the report unchanged.
    void addError(string code, string path, string message) {
        add(path, ErrorInfo(ErrorCode(code), message, ErrorCategory.validation, Severity.error));
    }
    void addWarning(string code, string path, string message) {
        add(path, ErrorInfo(ErrorCode(code), message, ErrorCategory.validation, Severity.warning));
    }

    /// Append another report in order, preserving severity, category and path.
    /// The source and existing report copies remain independent, including self-merge.
    void merge(const ref ValidationResult other) {
        if (other.items.length == 0) return;
        items = items.dup;
        items ~= other.items;
    }

    ValidationIssue[] issues() const { return items.dup; }
    bool isValid() const {
        foreach (ref issue; items)
            if (issue.error.severity == Severity.error || issue.error.severity == Severity.critical)
                return false;
        return true;
    }
}
unittest {
    import uim.foundation.errors.error : ErrorCode, ErrorCategory;
    ValidationResult report;
    assert(report.isValid);
    report.add("name", ErrorInfo(ErrorCode("name.short"), "Short name", ErrorCategory.validation, Severity.warning));
    assert(report.isValid);
    auto copy = report;
    report.add("id", ErrorInfo(ErrorCode("id.required"), "Required", ErrorCategory.validation));
    assert(!report.isValid && copy.isValid);
    auto snapshot = report.issues();
    snapshot[0].path = "changed";
    assert(report.issues()[0].path == "name");
}

unittest {
    import std.exception : assertThrown;
    ValidationResult warnings;
    warnings.addWarning("name.short", "name", "Short name");
    assert(warnings.isValid);
    ValidationResult report;
    report.addError("id.required", "id", "Required");
    auto before = report;
    report.merge(warnings);
    assert(!report.isValid && warnings.isValid);
    assert(before.issues().length == 1 && warnings.issues().length == 1);
    auto entries = report.issues();
    assert(entries.length == 2);
    assert(entries[0].path == "id" && entries[0].error.code.value == "id.required");
    assert(entries[1].path == "name" && entries[1].error.severity == Severity.warning);
    assert(entries[1].error.category == ErrorCategory.validation);
    assertThrown(report.addError("bad code", "id", "Invalid"));
    assert(report.issues().length == 2);
    ValidationResult empty;
    report.merge(empty);
    assert(report.issues().length == 2);
    report.merge(report);
    assert(report.issues().length == 4 && report.issues()[2].path == "id");
    assert(report.issues()[3].path == "name" && warnings.issues().length == 1);
}

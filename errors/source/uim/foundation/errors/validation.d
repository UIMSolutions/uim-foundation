// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.errors.validation;
import uim.foundation.errors.error : ErrorInfo, Severity;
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

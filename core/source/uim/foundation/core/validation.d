// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.validation;

enum ValidationSeverity : ubyte {
    error,
    warning
}

/// Stable machine-readable code and human-readable diagnostic.
/// Field may be empty for an object-level issue.
struct ValidationIssue {
    string code;
    string field;
    string message;
    ValidationSeverity severity = ValidationSeverity.error;
}

/// Accumulates independent validation issues. Warnings do not invalidate.
struct ValidationResult {
    private ValidationIssue[] entries;

    void add(ValidationIssue issue) @safe {
        entries ~= issue;
    }

    void addError(string code, string field, string message) @safe {
        add(ValidationIssue(code, field, message, ValidationSeverity.error));
    }

    void addWarning(string code, string field, string message) @safe {
        add(ValidationIssue(code, field, message, ValidationSeverity.warning));
    }

    bool isValid() const @safe pure nothrow @nogc {
        foreach (ref const issue; entries)
            if (issue.severity == ValidationSeverity.error)
                return false;
        return true;
    }

    /// Return a snapshot, not mutable access to internal storage.
    ValidationIssue[] issues() const @safe {
        return entries.dup;
    }

    void merge(const ref ValidationResult other) @safe {
        entries ~= other.entries;
    }
}

@safe unittest {
    /// 
    ValidationResult result;
    assert(result.isValid);
    result.addWarning("length", "name", "Name is short");
    assert(result.isValid);

    /// 
    ValidationResult errors;
    errors.addError("required", "id", "Identifier required");
    result.merge(errors);
    assert(!result.isValid && result.issues.length == 2);

    ///
    auto snapshot = result.issues;
    snapshot[1].severity = ValidationSeverity.warning;
    assert(!result.isValid);
}

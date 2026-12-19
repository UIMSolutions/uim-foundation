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


/// Length of well-formed UTF-8 in Unicode scalar values, not bytes or grapheme clusters.
/// Invalid UTF-8 throws UTFException; no trimming or normalization is performed.
size_t unicodeScalarLength(string value) @safe {
    import std.utf : validate, count;
    validate(value);
    return count(value);
}

/// Inclusive text length constraint. Reversed bounds are a configuration error.
/// Spaces, combining marks, and embedded NUL are counted as individual scalars.
bool textLengthBetween(string value, size_t minimum, size_t maximum) @safe {
    import std.exception : enforce;
    enforce(minimum <= maximum, "Invalid text length bounds");
    const length = unicodeScalarLength(value);
    return length >= minimum && length <= maximum;
}

@safe unittest {
    import std.exception : assertThrown;
    import std.utf : UTFException;
    assert(unicodeScalarLength("") == 0);
    assert(textLengthBetween("", 0, 0));
    assert(!textLengthBetween("", 1, 3));
    assert(textLengthBetween("A B", 3, 3));
    assert(textLengthBetween("\u00C4\u00F6", 2, 2));
    assert(textLengthBetween("\U0001F600", 1, 1));
    assert(unicodeScalarLength("e\u0301") == 2);
    assert(unicodeScalarLength("a\0b") == 3);
    assert(!textLengthBetween("abc", 0, 2));
    assertThrown(textLengthBetween("abc", 3, 2));
    assertThrown!UTFException(unicodeScalarLength("\xFF"));
    assertThrown!UTFException(textLengthBetween("abc\xFF", 0, 1));
}

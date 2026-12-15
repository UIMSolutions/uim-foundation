/// Public convenience entry point.
module uim.foundation;

public import uim.foundation.core : FoundationVersion, foundationVersion, IClock, SystemClock, FixedClock,
    Id, IIdGenerator, UuidGenerator, tryParseEnumName, parseEnumName,
    Option, Result, ValidationSeverity, ValidationIssue, ValidationResult;

unittest {
    assert(foundationVersion == FoundationVersion(0, 1, 0));
}

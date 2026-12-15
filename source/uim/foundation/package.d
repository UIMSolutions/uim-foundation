/// Public convenience entry point.
module uim.foundation;

public import uim.foundation.core : FoundationVersion, foundationVersion, IClock, SystemClock, FixedClock,
    Id, IIdGenerator, UuidGenerator, tryParseEnumName, parseEnumName,
    Option, Result, ValidationSeverity, ValidationIssue, ValidationResult,
    Id, IIdGenerator, UuidGenerator, tryParseEnumName, parseEnumName, isUuidText, compactUuid, isNilUuid;

unittest {
    assert(foundationVersion == FoundationVersion(0, 1, 0));
}

@safe unittest {
    import std.uuid : UUID;
    assert(isUuidText("00000000-0000-0000-0000-000000000000"));
    assert(isNilUuid(UUID()));
    assert(compactUuid(UUID()) == "00000000000000000000000000000000");
}

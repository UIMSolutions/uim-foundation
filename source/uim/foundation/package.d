/// Public convenience entry point.
module uim.foundation;

public import uim.foundation.core : FoundationVersion, foundationVersion, IClock, SystemClock, FixedClock,
    Id, IIdGenerator, UuidGenerator, tryParseEnumName, parseEnumName,
    Option, Result, ValidationSeverity, ValidationIssue, ValidationResult,
    unicodeScalarLength, textLengthBetween,
    isUuidText, compactUuid, isNilUuid;

unittest {
    assert(foundationVersion == FoundationVersion(0, 1, 0));
}

@safe unittest {
    import std.uuid : UUID;
    assert(isUuidText("00000000-0000-0000-0000-000000000000"));
    assert(isNilUuid(UUID()));
    assert(compactUuid(UUID()) == "00000000000000000000000000000000");
}

public import uim.foundation.collections : distinctStable, indexPositions, frequencies,
    duplicateCounts, groupCollect, selectKeys, omitKeys;

@safe unittest {
    assert(distinctStable([1, 2, 1]) == [1, 2]);
    assert(frequencies([1, 1])[1] == 2);
}

public import uim.foundation.numerics : tryNormalize, tryMapRange, isMembership,
    tryComplement, tryTriangularMembership, tryTrapezoidalMembership;

@safe unittest {
    double result;
    assert(tryMapRange(5, 0, 10, 0, 100, result) && result == 50);
}

public import uim.foundation.core : EnumMemberInfo, enumMemberInfo, isDeclaredEnumValue,
    tryEnumName, tryParseEnumWire, tryEnumWire;

@safe unittest {
    enum State : string { ready = "R" }
    State value;
    string text;
    assert(tryParseEnumWire("R", value));
    assert(tryEnumName(value, text) && text == "ready");
    assert(enumMemberInfo!State().length == 1);
}

public import uim.foundation.strings : NameStyle, tryFormatName;

@safe unittest {
    string result;
    assert(tryFormatName("CloudPlatform", NameStyle.snake, result));
    assert(result == "cloud_platform");
}

public import uim.foundation.core : ErrorCode, ErrorCategory, ErrorContext, ErrorInfo,
    Outcome, tryValidationError;

@safe unittest {
    ErrorCode code;
    assert(ErrorCode.tryCreate("foundation.test", code));
    ErrorInfo info;
    assert(ErrorInfo.tryCreate(code, ErrorCategory.internal, "Test", info));
    assert(Outcome!int.err(info).isErr);
}

@safe unittest {
    assert(textLengthBetween("\u00E4", 1, 1));
    assert(unicodeScalarLength("e\u0301") == 2);
}

/// Minimal portable foundation API.
module uim.foundation.core;

public import uim.foundation.core.versioning : FoundationVersion, foundationVersion;

public import uim.foundation.core.clock : IClock, SystemClock, FixedClock;

public import uim.foundation.core.identifiers : Id;
public import uim.foundation.core.uuid : IIdGenerator, UuidGenerator, isUuidText, compactUuid, isNilUuid;
public import uim.foundation.core.enums : tryParseEnumName, parseEnumName;

public import uim.foundation.core.option : Option;
public import uim.foundation.core.result : Result;
public import uim.foundation.core.validation : ValidationSeverity, ValidationIssue, ValidationResult;

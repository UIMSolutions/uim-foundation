/// Minimal portable foundation API.
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core;

public: 
    import uim.foundation.core.versioning : FoundationVersion, foundationVersion;

    import uim.foundation.core.clock : IClock, SystemClock, FixedClock;

    import uim.foundation.core.identifiers : Id;
    import uim.foundation.core.uuid : IIdGenerator, UuidGenerator, isUuidText, compactUuid, isNilUuid;
    import uim.foundation.core.enums : tryParseEnumName, parseEnumName, EnumMemberInfo, enumMemberInfo,
        isDeclaredEnumValue, tryEnumName, tryParseEnumWire, tryEnumWire;

    import uim.foundation.core.option : Option;
    import uim.foundation.core.result : Result;
    import uim.foundation.core.validation : ValidationSeverity, ValidationIssue, ValidationResult;

    import uim.foundation.core.errors : ErrorCode, ErrorCategory, ErrorContext, ErrorInfo, Outcome, tryValidationError;

public import uim.foundation.core.constants.sort : SORTORDERS, NOSORT, ASCENDING, ASC, DESCENDING, DESC;
public import uim.foundation.core.datatypes.booleans.toggle : toggle;
public import uim.foundation.core.datatypes.booleans.translate : translateTo;
public import uim.foundation.core.datatypes.strings.startswith : allStartsWith, anyStartsWith;
public import uim.foundation.core.datatypes.strings.endswith : allEndsWith, anyEndsWith;
public import uim.foundation.core.datatypes.strings.camelize : camelize;
public import uim.foundation.core.datatypes.strings.capitalize : capitalize;
public import uim.foundation.core.datatypes.strings.classify : classify;
public import uim.foundation.core.datatypes.strings.pascalize : pascalize;
public import uim.foundation.core.datatypes.strings.humanize : humanize;
public import uim.foundation.core.datatypes.strings.underscore : underscore;
public import uim.foundation.core.datatypes.strings.pluralize : pluralize, pluralizeCount;
public import uim.foundation.core.datatypes.strings.singularize : singularize;
public import uim.foundation.core.datatypes.strings.lower : lower;
public import uim.foundation.core.datatypes.strings.delimit : delimit;
public import uim.foundation.core.datatypes.nulls : Null;
public import uim.foundation.core.datatypes.uuids.nulls : NULLID, NULLUUID, isNull, isNullUUID, isUUID;
public import uim.foundation.core.datatypes.uuids.convert : toUUID, toStringCompact, tryParseUUID;
public import uim.foundation.core.enumerations.conversion : enumText, parseEnum, tryParseEnum;

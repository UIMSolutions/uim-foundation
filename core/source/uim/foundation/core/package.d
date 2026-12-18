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
    import uim.foundation.core.datatypes.uuids.uuid : IIdGenerator, UuidGenerator, isUuidText, compactUuid, isNilUuid;
    import uim.foundation.core.datatypes.identifiers.typed : TypedIdentifier, StringId, IntId, LongId, ULongId, UuidId;
    import uim.foundation.core.datatypes.identifiers.generators : IIdentifierGenerator, TypedUuidGenerator, FixedIdGenerator, SequenceGenerator, PrefixedIdGenerator;
    import uim.foundation.core.enums : tryParseEnumName, parseEnumName, EnumMemberInfo, enumMemberInfo,
        isDeclaredEnumValue, tryEnumName, tryParseEnumWire, tryEnumWire;

    import uim.foundation.core.option : Option;
    import uim.foundation.core.result : Result;
    import uim.foundation.core.validation : ValidationSeverity, ValidationIssue, ValidationResult;

    import uim.foundation.core.errors : ErrorCode, ErrorCategory, ErrorContext, ErrorInfo, Outcome, tryValidationError;

    import uim.foundation.core.constants.sort : SORTORDERS, NOSORT, ASCENDING, ASC, DESCENDING, DESC;
    import uim.foundation.core.datatypes.booleans.toggle : toggle;
    import uim.foundation.core.datatypes.booleans.translate : translateTo;
    import uim.foundation.core.datatypes.strings.startswith : allStartsWith, anyStartsWith;
    import uim.foundation.core.datatypes.strings.endswith : allEndsWith, anyEndsWith;
    import uim.foundation.core.datatypes.strings.camelize : camelize;
    import uim.foundation.core.datatypes.strings.capitalize : capitalize;
    import uim.foundation.core.datatypes.strings.classify : classify;
    import uim.foundation.core.datatypes.strings.pascalize : pascalize;
    import uim.foundation.core.datatypes.strings.humanize : humanize;
    import uim.foundation.core.datatypes.strings.underscore : underscore;
    import uim.foundation.core.datatypes.strings.pluralize : pluralize, pluralizeCount;
    import uim.foundation.core.datatypes.strings.singularize : singularize;
    import uim.foundation.core.datatypes.strings.lower : lower;
    import uim.foundation.core.datatypes.strings.delimit : delimit;
    import uim.foundation.core.datatypes.nulls : Null;
    import uim.foundation.core.datatypes.identifiers.generators : IIdentifierGenerator, TypedUuidGenerator, FixedIdGenerator, SequenceGenerator, PrefixedIdGenerator;
    import uim.foundation.core.datatypes.identifiers.identifier : Identifier;
    import uim.foundation.core.datatypes.identifiers.typed : TypedIdentifier, StringId, IntId, LongId, ULongId, UuidId;

    import uim.foundation.core.datatypes.uuids.nulls : NULLID, NULLUUID, isNull, isNullUUID, isUUID;
    import uim.foundation.core.datatypes.uuids.convert : toUUID, toStringCompact, tryParseUUID;
    import uim.foundation.core.enumerations.conversion : enumText, parseEnum, tryParseEnum;

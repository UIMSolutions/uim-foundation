/// Portable foundation API.
module uim.foundation.core;

public import uim.foundation.core.versioning : FoundationVersion, foundationVersion;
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

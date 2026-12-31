/// Portable technical name transformations.
module uim.foundation.strings;
public import uim.foundation.strings.naming : NameStyle, tryFormatName;

public import uim.foundation.strings.camelize : camelize;
public import uim.foundation.strings.capitalize : capitalize;
public import uim.foundation.strings.classify : classify;
public import uim.foundation.strings.delimit : delimit;
public import uim.foundation.strings.endswith : allEndsWith, anyEndsWith;
public import uim.foundation.strings.humanize : humanize;
public import uim.foundation.strings.lower : lower;
public import uim.foundation.strings.pascalize : pascalize;
public import uim.foundation.strings.pluralize : pluralize, pluralizeCount;
public import uim.foundation.strings.singularize : singularize;
public import uim.foundation.strings.startswith : allStartsWith, anyStartsWith;
public import uim.foundation.strings.underscore : underscore;
public import uim.foundation.strings.upper : upper;
public import uim.foundation.strings.striptext : stripText, stripTextLeft, stripTextRight;
public import uim.foundation.strings.keys : isRelativeAsciiKey;

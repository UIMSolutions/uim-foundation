/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.foundation.ini.model;

/// Deliberately small, string-valued INI model. An empty section argument
/// denotes global properties; an empty *named* section is not valid.
/// Associative arrays may share storage when copied; no deep-copy guarantee.
struct IniDocument {
    string[string] globals;
    string[string][string] sections;

    /// Missing and present-but-empty are distinct. Clears value on failure.
    bool tryGet(string section, string key, out string value) @safe {
        value = "";
        if (section.length == 0) {
            if (auto found = key in globals) {
                value = *found;
                return true;
            }
        } else if (auto entries = section in sections) {
            if (auto found = key in *entries) {
                value = *found;
                return true;
            }
        }
        return false;
    }
}

/// Zero limits are allowed (e.g. no named sections or no properties).
struct IniLimits {
    size_t maxBytes = 1_048_576;
    size_t maxLineBytes = 16_384;
    size_t maxSections = 1_024;
    size_t maxProperties = 16_384;
    bool allowGlobals = true;
}

class IniException : Exception {
    /// Physical, one-based input line for parse errors; zero for output errors.
    immutable size_t lineNumber;
    this(string reason, size_t lineNumber = 0) @safe {
        import std.conv : to;
        super(lineNumber == 0 ? reason :
            "INI line " ~ lineNumber.to!string ~ ": " ~ reason);
        this.lineNumber = lineNumber;
    }
}

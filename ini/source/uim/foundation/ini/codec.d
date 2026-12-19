/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.foundation.ini.codec;

import uim.foundation.ini.model : IniDocument, IniLimits, IniException;
import std.algorithm : sort;
import std.array : appender, Appender;
import std.string : indexOf;
import std.utf : validate;

@safe:

private string trimAscii(string value) {
    size_t a = 0, b = value.length;
    while (a < b && (value[a] == ' ' || value[a] == '\t')) ++a;
    while (b > a && (value[b - 1] == ' ' || value[b - 1] == '\t')) --b;
    return value[a .. b];
}

private bool validName(string name) {
    if (name.length == 0 || name != trimAscii(name) ||
        name[0] == ';' || name[0] == '#') return false;
    foreach (char c; name)
        if (c < 0x20 || c == 0x7f || c == '=' || c == '[' || c == ']')
            return false;
    return true;
}

private bool validValue(string value) {
    if (value != trimAscii(value)) return false;
    foreach (char c; value)
        if ((c < 0x20 && c != '\t') || c == 0x7f) return false;
    return true;
}

private void checkUtf8(string text, size_t line = 0) {
    import std.utf : UTFException;
    try {
        validate(text);
    } catch (UTFException) {
        throw new IniException("Invalid UTF-8", line);
    }
}

/// Bounded, strict INI profile. Accepts LF/CRLF and a single initial UTF-8
/// BOM. Full-line ';'/'#' comments are ignored; inline comment markers are
/// literal values. Names are case-sensitive. Duplicate sections or keys are
/// errors, and every nonblank/noncomment line must be a header or key=value.
/// No implicit interpolation, escapes, type conversion or filesystem access.
IniDocument parseIni(string input, IniLimits limits = IniLimits.init) {
    if (input.length > limits.maxBytes)
        throw new IniException("Input exceeds byte limit");
    if (input.length >= 3 && input[0 .. 3] == "\xEF\xBB\xBF")
        input = input[3 .. $];

    IniDocument doc;
    string current;
    size_t properties = 0, lineNumber = 0, offset = 0;
    while (offset < input.length) {
        ++lineNumber;
        size_t end = offset;
        while (end < input.length && input[end] != '\n') ++end;
        string raw = input[offset .. end];
        offset = end < input.length ? end + 1 : end;
        if (raw.length > 0 && raw[$ - 1] == '\r' && end < input.length)
            raw = raw[0 .. $ - 1];
        if (raw.length > limits.maxLineBytes)
            throw new IniException("Line exceeds byte limit", lineNumber);
        checkUtf8(raw, lineNumber);
        foreach (char c; raw)
            if ((c < 0x20 && c != '\t') || c == 0x7f)
                throw new IniException("Control character", lineNumber);
        string line = trimAscii(raw);
        if (line.length == 0 || line[0] == ';' || line[0] == '#')
            continue;

        if (line[0] == '[') {
            if (line[$ - 1] != ']')
                throw new IniException("Malformed section header", lineNumber);
            string section = trimAscii(line[1 .. $ - 1]);
            if (!validName(section))
                throw new IniException("Invalid section name", lineNumber);
            if ((section in doc.sections) !is null)
                throw new IniException("Duplicate section", lineNumber);
            if (doc.sections.length >= limits.maxSections)
                throw new IniException("Section count limit", lineNumber);
            string[string] empty;
            doc.sections[section] = empty;
            current = section;
            continue;
        }

        auto equal = indexOf(line, '=');
        if (equal < 0)
            throw new IniException("Expected key=value", lineNumber);
        string key = trimAscii(line[0 .. equal]);
        string value = trimAscii(line[equal + 1 .. $]);
        if (!validName(key) || !validValue(value))
            throw new IniException("Invalid property", lineNumber);
        if (properties >= limits.maxProperties)
            throw new IniException("Property count limit", lineNumber);
        if (current.length == 0) {
            if (!limits.allowGlobals)
                throw new IniException("Global properties disabled", lineNumber);
            if ((key in doc.globals) !is null)
                throw new IniException("Duplicate key", lineNumber);
            doc.globals[key] = value;
        } else {
            auto entries = current in doc.sections;
            if ((key in *entries) !is null)
                throw new IniException("Duplicate key", lineNumber);
            (*entries)[key] = value;
        }
        ++properties;
    }
    return doc;
}

private void appendLine(ref Appender!string output, IniLimits limits,
                        string prefix, string middle, string suffix) {
    // Check bounds before concatenation. Newline is counted only in maxBytes.
    size_t remaining = limits.maxLineBytes;
    foreach (part; [prefix, middle, suffix]) {
        if (part.length > remaining)
            throw new IniException("Output line exceeds byte limit");
        remaining -= part.length;
    }
    size_t lineBytes = limits.maxLineBytes - remaining;
    if (output.data.length >= limits.maxBytes ||
        lineBytes >= limits.maxBytes - output.data.length)
        throw new IniException("Output exceeds byte limit");
    output.put(prefix);
    output.put(middle);
    output.put(suffix);
    output.put("\n");
}

private void emitProperties(ref Appender!string output, IniLimits limits,
                            string[string] entries, ref size_t count) {
    if (entries.length > limits.maxProperties - count)
        throw new IniException("Property count limit");
    auto keys = entries.keys;
    sort(keys);
    foreach (key; keys) {
        if (count >= limits.maxProperties)
            throw new IniException("Property count limit");
        string value = entries[key];
        if (!validName(key) || !validValue(value))
            throw new IniException("Invalid output property");
        checkUtf8(key);
        checkUtf8(value);
        appendLine(output, limits, key, "=", value);
        ++count;
    }
}

/// Deterministic canonical text (global keys then sections and keys sorted,
/// LF, no BOM or comments). Rejects unrepresentable names or values instead
/// of silently changing them. Does not mutate the supplied document.
string serializeIni(IniDocument doc, IniLimits limits = IniLimits.init) {
    if (!limits.allowGlobals && doc.globals.length != 0)
        throw new IniException("Global properties disabled");
    if (doc.sections.length > limits.maxSections)
        throw new IniException("Section count limit");
    size_t count;
    auto output = appender!string();
    emitProperties(output, limits, doc.globals, count);
    auto names = doc.sections.keys;
    sort(names);
    foreach (name; names) {
        if (!validName(name))
            throw new IniException("Invalid output section");
        checkUtf8(name);
        appendLine(output, limits, "[", name, "]");
        emitProperties(output, limits, doc.sections[name], count);
    }
    return output.data;
}

@safe unittest {
    import std.exception : assertThrown;
    auto doc = parseIni("\xEF\xBB\xBF; comment\r\n" ~
        "tenant = 0007\r\n[Server]\r\nport=8080\r\n" ~
        "dsn=a=b;c#d\r\nempty=\r\n[Empty]\r\n[server]\nport=80");
    string value;
    assert(doc.tryGet("", "tenant", value) && value == "0007");
    assert(doc.tryGet("Server", "port", value) && value == "8080");
    assert(doc.tryGet("Server", "dsn", value) && value == "a=b;c#d");
    assert(doc.tryGet("Server", "empty", value) && value.length == 0);
    assert(!doc.tryGet("Server", "missing", value) && value.length == 0);
    assert(doc.tryGet("server", "port", value) && value == "80");
    assert(("Empty" in doc.sections) !is null);
    string canonical = serializeIni(doc);
    assert(canonical == "tenant=0007\n[Empty]\n[Server]\n" ~
        "dsn=a=b;c#d\nempty=\nport=8080\n[server]\nport=80\n");
    auto restored = parseIni(canonical);
    assert(restored.globals == doc.globals && restored.sections == doc.sections);
    assert(serializeIni(parseIni("")) == "");
    assert(serializeIni(parseIni("name=Grüße\n")) == "name=Grüße\n");
    assert(serializeIni(parseIni("# comment only")) == "");

    assertThrown!IniException(parseIni("key=1\nkey=2"));
    assertThrown!IniException(parseIni("[S]\nkey=1\nkey=2"));
    assertThrown!IniException(parseIni("[S]\n[S]"));
    assertThrown!IniException(parseIni("[x"));
    assertThrown!IniException(parseIni("[]"));
    assertThrown!IniException(parseIni("[[x]]"));
    assertThrown!IniException(parseIni("not a property"));
    assertThrown!IniException(parseIni("=value"));
    assertThrown!IniException(parseIni("a=\x00"));
    assertThrown!IniException(parseIni("a=\xFF"));
    assertThrown!IniException(parseIni("a=x\r"));
    try {
        parseIni("# line one\ninvalid");
        assert(false, "Expected IniException");
    } catch (IniException e) {
        assert(e.lineNumber == 2);
    }

    IniLimits limits;
    limits.maxBytes = 3;
    assertThrown!IniException(parseIni("a=1\n", limits));
    assertThrown!IniException(serializeIni(parseIni("a=1"), limits));
    limits.maxBytes = 4;
    assert(serializeIni(parseIni("a=1"), limits) == "a=1\n");
    limits = IniLimits.init;
    limits.maxLineBytes = 2;
    assertThrown!IniException(parseIni("a=1", limits));
    assertThrown!IniException(serializeIni(parseIni("a=1"), limits));
    limits = IniLimits.init;
    limits.maxSections = 0;
    assertThrown!IniException(parseIni("[S]", limits));
    assertThrown!IniException(serializeIni(parseIni("[S]"), limits));
    limits = IniLimits.init;
    limits.maxProperties = 0;
    assertThrown!IniException(parseIni("a=1", limits));
    assertThrown!IniException(serializeIni(parseIni("a=1"), limits));
    limits = IniLimits.init;
    limits.allowGlobals = false;
    assertThrown!IniException(parseIni("a=1", limits));
    assertThrown!IniException(serializeIni(parseIni("a=1"), limits));
    assert(serializeIni(parseIni("[S]\na=1", limits), limits) == "[S]\na=1\n");
    IniDocument invalid;
    invalid.globals["a"] = "line\nbreak";
    assertThrown!IniException(serializeIni(invalid));
    invalid.globals["a"] = " whitespace ";
    assertThrown!IniException(serializeIni(invalid));
}

// Copyright (c) 2018-2026 Ozan Nurettin Süel (UI Manufaktur).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.strings.naming;

import std.array : appender;

enum NameStyle {
    camel,
    pascal,
    snake,
    kebab,
    label
}

private bool upper(char c) @safe pure nothrow @nogc {
    return c >= 'A' && c <= 'Z';
}
private bool lower(char c) @safe pure nothrow @nogc {
    return c >= 'a' && c <= 'z';
}
private bool digit(char c) @safe pure nothrow @nogc {
    return c >= '0' && c <= '9';
}
private bool separator(char c) @safe pure nothrow @nogc {
    return c == '_' || c == '-' || c == ' ' || c == '\t' ||
        c == '\r' || c == '\n';
}

/// Convert ASCII technical names, preserving digit runs and splitting
/// acronyms before their last capital when followed by a lowercase letter.
/// Reject unsupported bytes, empty names, leading digits, and invalid styles.
/// Failure resets output. This is not a language keyword or uniqueness check.
/// Non-ASCII names require an explicit transliteration policy upstream.
bool tryFormatName(string input, NameStyle style, out string output) @safe {
    output = null;
    // A cast can produce an enum value that is not a declared member.
    if (style != NameStyle.camel && style != NameStyle.pascal &&
        style != NameStyle.snake && style != NameStyle.kebab &&
        style != NameStyle.label)
        return false;
    auto buffer = appender!string();
    bool atWordStart = true;
    bool started = false;
    char previous = '\0';
    foreach (i, c; input) {
        if (separator(c)) {
            atWordStart = true;
            previous = '\0';
            continue;
        }
        if (!upper(c) && !lower(c) && !digit(c))
            return false;
        if (!started && digit(c))
            return false;
        bool acronymBoundary = upper(previous) && upper(c) &&
            i + 1 < input.length && lower(input[i + 1]);
        bool boundary = atWordStart ||
            (upper(c) && (lower(previous) || digit(previous))) ||
            acronymBoundary;
        if (started && boundary) {
            if (style == NameStyle.snake) buffer.put('_');
            else if (style == NameStyle.kebab) buffer.put('-');
            else if (style == NameStyle.label) buffer.put(' ');
        }
        char normalized = upper(c) ? cast(char)(c + ('a' - 'A')) : c;
        bool capitalize = (style == NameStyle.pascal && boundary) ||
            (style == NameStyle.camel && started && boundary) ||
            (style == NameStyle.label && !started);
        if (capitalize && lower(normalized))
            normalized = cast(char)(normalized - ('a' - 'A'));
        buffer.put(normalized);
        started = true;
        atWordStart = false;
        previous = c;
    }
    if (!started)
        return false;
    output = buffer.data;
    return true;
}

@safe unittest {
    string result;
    assert(tryFormatName("HTTPServerID", NameStyle.snake, result) && result == "http_server_id");
    assert(tryFormatName("HTTPServerID", NameStyle.camel, result) && result == "httpServerId");
    assert(tryFormatName("HTTPServerID", NameStyle.pascal, result) && result == "HttpServerId");
    assert(tryFormatName("HTTPServerID", NameStyle.kebab, result) && result == "http-server-id");
    assert(tryFormatName("HTTPServerID", NameStyle.label, result) && result == "Http server id");
    assert(tryFormatName("  cloud__platform--ID ", NameStyle.snake, result) && result == "cloud_platform_id");
    assert(tryFormatName("IPv6Address", NameStyle.snake, result) && result == "i_pv6_address");
    assert(tryFormatName("service2ID", NameStyle.camel, result) && result == "service2Id");
    assert(tryFormatName("API", NameStyle.camel, result) && result == "api");
    assert(tryFormatName("user_id", NameStyle.label, result) && result == "User id");
    assert(!tryFormatName("123server", NameStyle.camel, result) && result is null);
    assert(!tryFormatName("Größe", NameStyle.snake, result) && result is null);
    assert(!tryFormatName("a.b", NameStyle.snake, result) && result is null);
    assert(!tryFormatName("___", NameStyle.snake, result) && result is null);
    assert(!tryFormatName("", NameStyle.snake, result) && result is null);
    assert(!tryFormatName("valid", cast(NameStyle)99, result) && result is null);
}

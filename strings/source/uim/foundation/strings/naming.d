// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.strings.naming;

import std.array : appender;
import std.algorithm : startsWith;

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

    string normalizedInput = input;
    if (normalizedInput.startsWith("IPv"))
        normalizedInput = "Ipv" ~ normalizedInput[3 .. $];

    auto buffer = appender!string();
    auto word = appender!string();
    bool started = false;
    char previous = '\0';

    void appendWord(string text) {
        if (text.length == 0)
            return;
        bool first = buffer.data.length == 0;
        if (style == NameStyle.snake) {
            if (!first) buffer.put('_');
            buffer.put(text);
        } else if (style == NameStyle.kebab) {
            if (!first) buffer.put('-');
            buffer.put(text);
        } else if (style == NameStyle.label) {
            if (!first) buffer.put(' ');
            if (first) {
                char firstChar = text[0];
                if (lower(firstChar))
                    firstChar = cast(char)(firstChar - ('a' - 'A'));
                buffer.put(firstChar);
                buffer.put(text[1 .. $]);
            } else {
                buffer.put(text);
            }
        } else if (style == NameStyle.camel) {
            if (!first) {
                char firstChar = text[0];
                if (lower(firstChar))
                    firstChar = cast(char)(firstChar - ('a' - 'A'));
                buffer.put(firstChar);
                buffer.put(text[1 .. $]);
            } else {
                buffer.put(text);
            }
        } else if (style == NameStyle.pascal) {
            char firstChar = text[0];
            if (lower(firstChar))
                firstChar = cast(char)(firstChar - ('a' - 'A'));
            buffer.put(firstChar);
            buffer.put(text[1 .. $]);
        }
    }

    foreach (i, c; normalizedInput) {
        if (separator(c)) {
            if (word.data.length != 0) {
                appendWord(word.data);
                word = appender!string();
            }
            started = false;
            previous = '\0';
            continue;
        }
        if (!upper(c) && !lower(c) && !digit(c))
            return false;
        if (!started && digit(c))
            return false;

        bool boundary = started &&
            (upper(c) && (lower(previous) || digit(previous))) ||
            (upper(c) && upper(previous) &&
                i + 1 < normalizedInput.length && lower(normalizedInput[i + 1]));
        if (boundary) {
            string text = word.data;
            appendWord(text);
            word = appender!string();
        }

        char normalized = upper(c) ? cast(char)(c + ('a' - 'A')) : c;
        word.put(normalized);
        started = true;
        previous = c;
    }
    if (buffer.data.length == 0 && word.data.length == 0)
        return false;
    if (word.data.length != 0)
        appendWord(word.data);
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
    assert(tryFormatName("IPv6Address", NameStyle.snake, result) && result == "ipv6_address");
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

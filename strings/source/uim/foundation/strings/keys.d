// SPDX-License-Identifier: Apache-2.0
module uim.foundation.strings.keys;

/// Lexical check for slash-separated ASCII keys. The caller supplies its byte
/// limit after decoding. Storage adapters still enforce root and reserved names.
bool isRelativeAsciiKey(scope const(char)[] key, size_t maxBytes) @safe pure nothrow @nogc {
    if (!key.length || key.length > maxBytes)
        return false;
    size_t start;
    foreach (i, char c; key) {
        if (c == '/') {
            if (!validSegment(key[start .. i]))
                return false;
            start = i + 1;
        } else if (!(c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z' ||
                     c >= '0' && c <= '9' || c == '-' || c == '_' || c == '.'))
            return false;
    }
    return validSegment(key[start .. $]);
}

private bool validSegment(scope const(char)[] part) @safe pure nothrow @nogc {
    return part.length != 0 && part != "." && part != "..";
}

@safe unittest {
    assert(isRelativeAsciiKey("A_1/b-2.txt", 11));
    assert(!isRelativeAsciiKey("A_1/b-2.txt", 10));
    assert(isRelativeAsciiKey("a..b", 4));
    foreach (s; ["", "/", "/x", "x/", "a//b", ".", "..", "a/../b", "a/.",
                "a\\b", "a:b", "%2e", "a\0", "a\n", "ä"])
        assert(!isRelativeAsciiKey(s, 255));
}

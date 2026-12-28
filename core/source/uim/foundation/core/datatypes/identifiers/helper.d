// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.core.datatypes.identifiers.helper;

import std.uuid : UUID;
import std.string : strip;
import uim.foundation.core.datatypes.uuids.uuid : generateUuid, compactUuid;
import std.traits : isIntegral, Fields;
import std.meta : allSatisfy;
import std.exception : enforce;

@safe:

// Restrict composite keys to explicitly opted-in, flat value records.
enum isKeyField(T) = is(T == string) || isIntegral!T || is(T == UUID);

template isCompositeKey(T) {
    static if (is(T == struct) && __traits(hasMember, T, "isIdentifierKey")) {
        static if (__traits(compiles, { enum bool optedIn = T.isIdentifierKey; }))
                    enum isCompositeKey = T.isIdentifierKey && Fields!T.length > 0
                        && allSatisfy!(isKeyField, Fields!T);
        else
                    enum isCompositeKey = false;
                    } else
                enum isCompositeKey = false;
                }


enum size_t maxIdLength = 64;

/// A new identifier for server generated resources: 16 lowercase hex
/// characters (short enough for URLs, logs and keys). Preserves the legacy
/// truncated UUID format; it is not a full UUID, a uniqueness guarantee or
/// an authentication token.
string newResourceId() @safe {
  return compactUuid(generateUuid())[0 .. 16];
}

/// [A-Za-z0-9] followed by up to 63 of [A-Za-z0-9._-].
bool isValidId(string id) pure {
  if (id.length == 0 || id.length > maxIdLength)
    return false;
  foreach (i, c; id) {
    auto alnum = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9');
    if (i == 0 && !alnum)
      return false;
    if (!alnum && c != '.' && c != '_' && c != '-')
      return false;
  }
  return true;
}

void requireId(string id, string field) {
  if (!isValidId(id))
    enforce(false, "Invalid identifier for field '" ~ field ~ "': '" ~ id ~ "'");
}

/// A requested id, or a generated one.
string idOrNew(string requested, string field = "id") {
  auto id = requested.strip;
  if (id.length == 0)
    return newResourceId();
  requireId(id, field);
  return id;
}

unittest {
  import std.exception : assertThrown;

  enum maxLengthId = "abcdefgh" ~ "abcdefgh" ~ "abcdefgh" ~ "abcdefgh" ~
                     "abcdefgh" ~ "abcdefgh" ~ "abcdefgh" ~ "abcdefgh";
  static assert(maxLengthId.length == maxIdLength);
  assert(isValidId("A"));
  assert(isValidId("0"));
  assert(isValidId("000123"));
  assert(isValidId("v1.2_a-0"));
  assert(isValidId(maxLengthId));
  assert(!isValidId(maxLengthId ~ "x"));
  foreach (invalid; ["", "-a", ".a", "_a", "a b", "a/b", "a\t", "ä"]) {
    assert(!isValidId(invalid));
    assertThrown(requireId(invalid, "resource"));
  }

  assert(idOrNew("000123") == "000123");
  assert(idOrNew("  my-id  ") == "my-id");
  assertThrown(idOrNew("a/b"));

  // No probabilistic uniqueness assertion: only the documented wire format.
  foreach (generated; [newResourceId(), idOrNew(""), idOrNew(" \t ")]) {
    assert(generated.length == 16);
    assert(isValidId(generated));
    foreach (c; generated)
      assert((c >= '0' && c <= '9') || (c >= 'a' && c <= 'f'));
  }
}

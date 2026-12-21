// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.core.datatypes.identifiers.helper;

import std.uuid : UUID;
import std.string : strip;
import std.array : replace;
import uim.foundation.core.datatypes.uuids.uuid : isNilUuid;
import std.traits : isIntegral, Fields;
import std.meta : allSatisfy;
import std.exception : enforce;
import std.conv : to;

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
/// characters (short enough for URLs, logs and keys).
string newResourceId() @trusted {
  import std.uuid : randomUUID;

  return randomUUID().toString.replace("-", "")[0 .. 16];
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


// unittest {
//   auto a = newResourceId();
//   assert(a.length == 16 && a != newResourceId());
//   assert(BrokerServiceId("a").value == "a" && EventQueueId.init.isNull);
//   assert(TenantId("t") == TenantId("t") && TenantId("t") != TenantId("u"));
//   bool[TenantId] set;
//   set[TenantId("t")] = true;
//   assert(TenantId("t") in set);
//   assert(isValidId("orders") && isValidId("v1.2_a") && !isValidId("-a") && !isValidId("a b") && !isValidId(""));
//   assert(idOrNew("").length == 16 && idOrNew("my-id") == "my-id");
//   assert(failsWith(EventMeshErrorKind.invalid, () { idOrNew("a/b"); }));
// }
// 
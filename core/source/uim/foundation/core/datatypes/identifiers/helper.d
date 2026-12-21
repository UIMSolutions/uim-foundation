// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.core.datatypes.identifiers.helper;

import std.uuid : UUID;
import uim.foundation.core.datatypes.uuids.uuid : isNilUuid;
import std.traits : isIntegral, Fields;
import std.meta : allSatisfy;
import std.exception : enforce;
import std.conv : to;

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

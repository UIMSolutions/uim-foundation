// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.core.datatypes.identifiers.generators;

import uim.foundation.core.datatypes.identifiers.typed : TypedIdentifier, UuidId;
import uim.foundation.core.datatypes.uuids.uuid : generateUuid;
import std.exception : enforce;
import std.uuid : UUID;
import std.traits : isIntegral;
import std.conv : to;

/// Creates assigned identifiers for a specific domain tag and representation.
interface IIdentifierGenerator(string Tag, T) {
    /// Creates and returns a new assigned identifier.
    TypedIdentifier!(Tag, T) newId();
}

/// Stateless UUID generator for a tagged domain.
/// This is an identifier source, not an authentication-token generator.
class TypedUuidGenerator(string Tag) : IIdentifierGenerator!(Tag, UUID) {
    /// Generates a random, assigned UUID identifier.
    UuidId!Tag newId() {
        return UuidId!Tag.fromValue(generateUuid());
    }
}

/// Deterministic test double that returns the same assigned ID repeatedly.
class FixedIdGenerator(string Tag, T) : IIdentifierGenerator!(Tag, T) {
    private TypedIdentifier!(Tag, T) fixed;

    /// Constructs a fixed generator from an assigned identifier.
    this(TypedIdentifier!(Tag, T) value) {
        enforce(value.isAssigned, "Fixed identifier must be assigned");
        fixed = value;
    }

    /// Returns the fixed identifier.
    TypedIdentifier!(Tag, T) newId() { return fixed; }
}

/// Process-local, single-owner numeric sequence.
/// No persistence or concurrency guarantees are provided.
class SequenceGenerator(string Tag, T) : IIdentifierGenerator!(Tag, T)
if (isIntegral!T) {
    private T next;
    private bool exhausted;

    /// Starts the sequence at first.
    this(T first) { next = first; }

    /// Returns the next assigned numeric identifier.
    /// Throws when the representation's maximum value has already been used.
    TypedIdentifier!(Tag, T) newId() {
        enforce(!exhausted, "Identifier sequence exhausted");
        auto result = TypedIdentifier!(Tag, T).fromValue(next);
        if (next == T.max) exhausted = true;
        else ++next;
        return result;
    }
}

/// Adds a literal prefix to an injected integral sequence.
/// No padding or persistence is provided.
class PrefixedIdGenerator(string Tag, T) : IIdentifierGenerator!(Tag, string)
if (isIntegral!T) {
    private string prefix;
    private IIdentifierGenerator!(Tag, T) source;

    /// Constructs a prefixed generator backed by source.
    this(string prefix, IIdentifierGenerator!(Tag, T) source) {
        enforce(source !is null, "Identifier source required");
        this.prefix = prefix;
        this.source = source;
    }

    /// Generates the source identifier and prepends the configured prefix.
    TypedIdentifier!(Tag, string) newId() {
        return TypedIdentifier!(Tag, string).fromValue(prefix ~ to!string(source.newId().value));
    }
}

unittest {
    import std.exception : assertThrown;
    import uim.foundation.core.datatypes.identifiers.typed : StringId, LongId;
    
    IIdentifierGenerator!("Record", long) seq = new SequenceGenerator!("Record", long)(0);
    assert(seq.newId().value == 0);
    assert(seq.newId().value == 1);
    auto edge = new SequenceGenerator!("Record", long)(long.max);
    assert(edge.newId().value == long.max);
    assertThrown(edge.newId());

    auto fixed = new FixedIdGenerator!("Material", string)(StringId!"Material".parse("000123"));
    assert(fixed.newId() == fixed.newId());
    assertThrown(new FixedIdGenerator!("Material", string)(StringId!"Material".init));

    auto prefixed = new PrefixedIdGenerator!("Order", long)("ORD-", new SequenceGenerator!("Order", long)(42));
    assert(prefixed.newId().value == "ORD-42");

    auto uuid = new TypedUuidGenerator!"Event";
    assert(uuid.newId().isAssigned);
}

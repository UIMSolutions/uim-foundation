// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.core.datatypes.identifiers.generators;

import uim.foundation.core.datatypes.identifiers.typed : TypedIdentifier, UuidId;
import uim.foundation.core.datatypes.uuids.uuid : generateUuid;
import std.exception : enforce;
import std.uuid : UUID;
import std.traits : isIntegral;
import std.conv : to;

interface IIdentifierGenerator(string Tag, T) {
    TypedIdentifier!(Tag, T) newId();
}

/// Stateless UUID generator; not an authentication-token generator.
class TypedUuidGenerator(string Tag) : IIdentifierGenerator!(Tag, UUID) {
    UuidId!Tag newId() {
        return UuidId!Tag.fromValue(generateUuid());
    }
}

/// Deterministic test double. Repeated calls intentionally return the same ID.
class FixedIdGenerator(string Tag, T) : IIdentifierGenerator!(Tag, T) {
    private TypedIdentifier!(Tag, T) fixed;
    this(TypedIdentifier!(Tag, T) value) {
        enforce(value.isAssigned, "Fixed identifier must be assigned");
        fixed = value;
    }
    TypedIdentifier!(Tag, T) newId() { return fixed; }
}

/// Process-local, single-owner sequence. No persistence or concurrency guarantees.
class SequenceGenerator(string Tag, T) : IIdentifierGenerator!(Tag, T)
if (isIntegral!T) {
    private T next;
    private bool exhausted;
    this(T first) { next = first; }
    TypedIdentifier!(Tag, T) newId() {
        enforce(!exhausted, "Identifier sequence exhausted");
        auto result = TypedIdentifier!(Tag, T).fromValue(next);
        if (next == T.max) exhausted = true;
        else ++next;
        return result;
    }
}

/// Adds a literal prefix to an injected integer sequence. No padding or persistence.
class PrefixedIdGenerator(string Tag, T) : IIdentifierGenerator!(Tag, string)
if (isIntegral!T) {
    private string prefix;
    private IIdentifierGenerator!(Tag, T) source;
    this(string prefix, IIdentifierGenerator!(Tag, T) source) {
        enforce(source !is null, "Identifier source required");
        this.prefix = prefix;
        this.source = source;
    }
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

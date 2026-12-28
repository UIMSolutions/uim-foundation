// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.core.datatypes.identifiers.identifier;

import std.uuid : UUID;
import uim.foundation.core.datatypes.uuids.uuid : generateUuid, isNilUuid;
import std.exception : enforce;
import uim.foundation.core.datatypes.identifiers.typed : UuidId;

/// Strongly typed UUID. Default initialization represents an unassigned ID.
struct Identifier(string Tag) if (Tag.length > 0) {
    private UuidId!Tag id;
    enum tag = Tag;
    static Identifier fromUUID(UUID value) {
        Identifier result;
        result.id = UuidId!Tag.fromValue(value);
        return result;
    }
    static Identifier parse(string text) { return fromUUID(UUID(text)); }
    static Identifier generate() { return fromUUID(generateUuid()); }
    bool isAssigned() const { return id.isAssigned; }
    UUID value() const { return id.value; }
    string toString() const { return id.toString(); }
    bool opEquals(ref const Identifier other) const { return id == other.id; }
    /// Explicit value migration; no ABI or historical layout guarantee.
    UuidId!Tag toTyped() const {
        return isAssigned() ? UuidId!Tag.fromValue(id.value()) : UuidId!Tag.init;
    }

    static Identifier fromTyped(UuidId!Tag source) {
        return source.isAssigned ? fromUUID(source.value()) : Identifier.init;
    }
}
///
unittest {
    import std.exception : assertThrown;

    alias ProductId = Identifier!"Product";
    alias MaterialId = Identifier!"Material";
    static assert(!is(ProductId == MaterialId));

    auto product = ProductId.parse("12345678-1234-1234-1234-123456789abc");
    assert(product.isAssigned());
    assert(product.toString() == "12345678-1234-1234-1234-123456789abc");
    assert(!ProductId.init.isAssigned());
    assertThrown(ProductId.init.value());
    assertThrown(ProductId.fromUUID(UUID.init));
    static assert(!__traits(compiles, { ProductId a; MaterialId b; a = b; }));
    assert(ProductId.generate().isAssigned());
}

unittest {
    alias Old = Identifier!"Product";
    auto old = Old.parse("12345678-1234-1234-1234-123456789abc");
    auto restored = Old.fromTyped(old.toTyped());
    assert(restored == old);
    assert(restored.toString() == old.toString());
    assert(!Old.init.toTyped().isAssigned);
    assert(!Old.fromTyped(Old.init.toTyped()).isAssigned);
    static assert(!__traits(compiles, Old.fromTyped(UuidId!"Other".init)));
}

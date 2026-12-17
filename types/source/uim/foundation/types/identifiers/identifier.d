// SPDX-License-Identifier: Apache-2.0
module uim.foundation.types.identifiers.identifier;
import std.uuid : UUID;
import uim.foundation.core.uuid : generateUuid, isNilUuid;
import std.exception : enforce;

/// Strongly typed UUID. Default initialization represents an unassigned ID.
struct Identifier(string Tag) if (Tag.length > 0) {
    private UUID id;
    enum tag = Tag;
    static Identifier fromUUID(UUID value) {
        enforce(!isNilUuid(value), "Identifier cannot be nil");
        Identifier result;
        result.id = value;
        return result;
    }
    static Identifier parse(string text) { return fromUUID(UUID(text)); }
    static Identifier generate() { return fromUUID(generateUuid()); }
    bool isAssigned() const { return !isNilUuid(id); }
    UUID value() const { enforce(isAssigned(), "Unassigned identifier"); return id; }
    string toString() const { return value().toString(); }
    bool opEquals(ref const Identifier other) const { return id == other.id; }
}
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

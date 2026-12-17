// SPDX-License-Identifier: Apache-2.0
module uim.foundation.types.identifiers.identifier;
import std.uuid : UUID;
import uim.foundation.core.uuid : generateUuid;
import uim.foundation.core.typedidentifier : UuidId;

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

unittest {
    alias Legacy = Identifier!"Material";
    auto a = Legacy.parse("12345678-1234-1234-1234-123456789abc");
    auto b = Legacy.fromUUID(a.value());
    assert(a == b);
    assert(a.toString() == b.toString());
    Legacy emptyA, emptyB;
    assert(emptyA == emptyB);
    assert(emptyA != a);
}

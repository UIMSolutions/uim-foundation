// SPDX-License-Identifier: Apache-2.0
module uim.foundation.core.typedidentifier;

import std.uuid : UUID;
import std.traits : isIntegral;
import std.exception : enforce;
import std.conv : to;

/// Experimental canonical value type. Explicit assignment state allows zero
/// as an integer key. Text must be nonempty and UUID must be non-nil.
struct TypedIdentifier(string Tag, T = UUID)
if (Tag.length > 0 && (is(T == UUID) || is(T == string) || isIntegral!T)) {
    private T stored;
    private bool assigned;
    enum tag = Tag;
    alias Representation = T;

    static TypedIdentifier fromValue(T value) {
        static if (is(T == UUID))
            enforce(value != UUID.init, "Identifier cannot be nil");
        else static if (is(T == string))
            enforce(value.length != 0, "Identifier cannot be empty");
        TypedIdentifier result;
        result.stored = value;
        result.assigned = true;
        return result;
    }

    bool isAssigned() const @safe pure nothrow @nogc {
        return assigned;
    }

    T value() const {
        enforce(assigned, "Unassigned identifier");
        return stored;
    }

    static TypedIdentifier parse(string text) {
        static if (is(T == UUID))
            return fromValue(UUID(text));
        else static if (is(T == string))
            return fromValue(text);
        else
            return fromValue(to!T(text));
    }

    string toString() const {
        static if (is(T == UUID))
            return value().toString();
        else
            return to!string(value());
    }
}

unittest {
    import std.exception : assertThrown;
    alias Product = TypedIdentifier!"Product";
    alias Customer = TypedIdentifier!"Customer";
    alias Material = TypedIdentifier!("Material", string);
    alias Order = TypedIdentifier!("Order", ulong);
    static assert(!is(Product == Customer));
    static assert(!__traits(compiles, { Product p; Customer c; p = c; }));
    assert(!Product.init.isAssigned);
    assertThrown(Product.init.value());
    assertThrown(Product.fromValue(UUID.init));
    auto p = Product.parse("12345678-1234-1234-1234-123456789abc");
    assert(p.isAssigned);
    assert(p.toString() == "12345678-1234-1234-1234-123456789abc");
    assert(p == Product.parse(p.toString()));
    assert(Material.parse("000123").toString() == "000123");
    assertThrown(Material.fromValue(""));
    assert(!Order.init.isAssigned);
    assert(Order.fromValue(0).isAssigned);
    assert(Order.fromValue(0) != Order.init);
    assert(Order.parse("42").value == 42);
    assertThrown(Order.parse("invalid"));
    assertThrown(Order.parse("18446744073709551616"));
}

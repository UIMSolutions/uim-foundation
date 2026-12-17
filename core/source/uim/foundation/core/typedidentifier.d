// SPDX-License-Identifier: Apache-2.0
module uim.foundation.core.typedidentifier;

import std.uuid : UUID;
import std.traits : isIntegral;
import std.exception : enforce;
import std.conv : to;

/// Experimental canonical value type. Explicit assignment state allows zero
/// as an integer key. Text must be nonempty and UUID must be non-nil.
struct TypedIdentifier(string Tag, T)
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

/// Convenience aliases; all share the same implementation.
alias StringId(string Tag) = TypedIdentifier!(Tag, string);
alias IntId(string Tag) = TypedIdentifier!(Tag, int);
alias LongId(string Tag) = TypedIdentifier!(Tag, long);
alias ULongId(string Tag) = TypedIdentifier!(Tag, ulong);
alias UuidId(string Tag) = TypedIdentifier!(Tag, UUID);

unittest {
    import std.exception : assertThrown;
    alias Product = UuidId!"Product";
    alias Customer = UuidId!"Customer";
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
    static assert(is(StringId!"Material" == Material));
    static assert(is(ULongId!"Order" == Order));
    static assert(!is(StringId!"Order" == Order));
    static assert(!is(IntId!"Order" == LongId!"Order"));
    assert(LongId!"Record".parse("-42").value == -42);
    assert(IntId!"Record".fromValue(0).isAssigned);
    assert(StringId!"Personnel".parse("00000000").value == "00000000");
    assertThrown(Order.parse("invalid"));
    assertThrown(Order.parse("18446744073709551616"));
}

/// Regression coverage for compiler-generated structural equality and hashing.
/// Do not introduce custom hash algorithms where D already supplies them.
unittest {
    import object : hashOf;
    alias Material = StringId!"Material";
    alias Record = LongId!"Record";
    alias Event = UuidId!"Event";

    auto a = Material.parse("000123");
    auto b = Material.fromValue("000123");
    auto c = Material.parse("123");
    assert(a == b);
    assert(a != c);
    assert(hashOf(a) == hashOf(b));
    assert(Material.init == Material.init);
    assert(hashOf(Material.init) == hashOf(Material.init));

    int[Material] materials;
    materials[a] = 1;
    materials[b] = 2;
    materials[c] = 3;
    assert(materials.length == 2);
    assert(materials[a] == 2 && materials[c] == 3);

    auto zero = Record.fromValue(0);
    assert(zero != Record.init);
    int[Record] records;
    records[Record.init] = 1;
    records[zero] = 2;
    records[Record.fromValue(-1)] = 3;
    assert(records.length == 3);
    assert(records[Record.parse("0")] == 2);
    assert(records[Record.init] == 1);

    auto event = Event.parse("12345678-1234-1234-1234-123456789abc");
    auto equivalent = Event.parse("12345678-1234-1234-1234-123456789ABC");
    assert(event == equivalent);
    assert(hashOf(event) == hashOf(equivalent));
    int[Event] events;
    events[event] = 1;
    events[equivalent] = 2;
    assert(events.length == 1 && events[event] == 2);
}

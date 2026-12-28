// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.core.datatypes.identifiers.typed;

import std.uuid : UUID;
import uim.foundation.core.datatypes.uuids.uuid : isNilUuid;
import std.traits : isIntegral, Fields;
import std.meta : allSatisfy;
import std.exception : enforce;
import std.conv : to;
import uim.foundation.core.datatypes.identifiers.helper : isCompositeKey;

/// Experimental canonical value type. Explicit assignment state allows zero
/// as an integer key. Text must be nonempty and UUID must be non-nil.
struct TypedIdentifier(string Tag, T)
        if (Tag.length > 0 && (is(T == UUID) || is(T == string) || isIntegral!T || isCompositeKey!T)) {
    private T stored;
    private bool assigned;

    /// Domain name that is part of the identifier's type.
    enum tag = Tag;

    /// Underlying key representation.
    alias Representation = T;

    /// Constructs an assigned identifier from a representation value.
    this(T initValue) {
        this.value(initValue);
    }

    /// Validates and constructs an assigned identifier.
    static TypedIdentifier fromValue(T value) {
        TypedIdentifier result;
        result.value(value);
        return result;
    }

    /// Assigns a representation value to this identifier.
    void opAssign(T newValue) {
        value(newValue);
    }

    /// True for the default-unassigned state or false for an assigned value.
    bool isNull() const {
        return stored == T.init && !assigned;
    }

    /// True when this identifier has an assigned representation value.
    bool isAssigned() const @safe pure nothrow @nogc {
        return assigned;
    }

    /// Applies the same invariant as fromValue before changing state.
    /// Assigning the default-initialized identifier clears assignment state.
    void value(T newValue) {
        static if (is(T == UUID))
            enforce(!isNilUuid(newValue), "Identifier cannot be nil");
        else static if (is(T == string))
            enforce(newValue.length != 0, "Identifier cannot be empty");
        stored = newValue;
        assigned = true;
    }

    /// Returns the assigned representation value.
    /// Throws if this identifier is unassigned.
    T value() const {
        enforce(assigned, "Unassigned identifier");
        return stored;
    }

    static if (!isCompositeKey!T) {
        /// Parses a wire or text representation into an assigned identifier.
        /// Composite keys do not provide a generic parser.
        static TypedIdentifier parse(string text) {
            static if (is(T == UUID))
                return fromValue(UUID(text));
            else static if (is(T == string))
                return fromValue(text);
            else
                return fromValue(to!T(text));
        }

        /// Converts this assigned identifier to text.
        /// Composite keys do not provide a generic string representation.
        string toString() const {
            static if (is(T == UUID))
                return value().toString();
            else
                return to!string(value());
        }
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

unittest {
    alias Material = StringId!"Material";
    alias Record = LongId!"Record";
    alias Event = UuidId!"Event";
    int[Material] materials;
    materials[Material.parse("000123")] = 1;
    materials[Material.fromValue("000123")] = 2;
    materials[Material.parse("123")] = 3;
    assert(materials.length == 2);
    assert(materials[Material.parse("000123")] == 2);
    int[Record] records;
    records[Record.init] = 1;
    records[Record.fromValue(0)] = 2;
    records[Record.fromValue(-1)] = 3;
    assert(records.length == 3 && records[Record.parse("0")] == 2);
    auto a = Event.parse("12345678-1234-1234-1234-123456789abc");
    auto b = Event.parse("12345678-1234-1234-1234-123456789ABC");
    assert(a == b);
    int[Event] events;
    events[a] = 1;
    events[b] = 2;
    assert(events.length == 1 && events[a] == 2);
}

unittest {
    import std.exception : assertThrown;

    struct MaterialKey {
        enum isIdentifierKey = true;
        string client;
        string materialNumber;
    }

    struct UnsupportedKey {
        enum isIdentifierKey = true;
        int[] mutableValues;
    }

    struct UnmarkedKey {
        string code;
    }

    alias Material = TypedIdentifier!("Material", MaterialKey);
    alias Other = TypedIdentifier!("Other", MaterialKey);
    static assert(!is(Material == Other));
    static assert(!is(TypedIdentifier!("Bad", UnsupportedKey)));
    static assert(!is(TypedIdentifier!("Bad", UnmarkedKey)));
    static assert(!__traits(hasMember, Material, "parse"));
    static assert(!__traits(hasMember, Material, "toString"));
    auto a = Material.fromValue(MaterialKey("100", "000123"));
    auto b = Material.fromValue(MaterialKey("200", "000123"));
    assert(a != b && a.isAssigned);
    assert(a.value.materialNumber == "000123");
    assertThrown(Material.init.value());
    int[Material] index;
    index[a] = 1;
    index[b] = 2;
    index[Material.fromValue(MaterialKey("100", "000123"))] = 3;
    assert(index.length == 2 && index[a] == 3);
}

unittest {
    import std.exception : assertThrown;

    struct Key {
        enum isIdentifierKey = true;
        string company;
        ushort year;
    }

    alias DocumentId = TypedIdentifier!("Document", Key);
    auto a = DocumentId.fromValue(Key("1000", 2026));
    auto b = DocumentId.fromValue(Key("1000", 2026));
    auto c = DocumentId.fromValue(Key("1000", 2027));
    assert(a == b && a != c);
    assert(a.value.company == "1000" && a.value.year == 2026);
    int[DocumentId] index;
    index[a] = 1;
    index[b] = 2;
    index[c] = 3;
    assert(index.length == 2 && index[a] == 2 && index[c] == 3);
}

/// Convert a single business text ID without numeric coercion.
StringId!Tag toStringId(string Tag)(string value) {
    return StringId!Tag.fromValue(value);
}
///
unittest {
    auto id = toStringId!"Material"("000456");
    assert(id.value == "000456");
}

/// Convert business text IDs in input order using the same invariant.
StringId!Tag[] toStringId(string Tag)(string[] values) {
    import std.algorithm : map;
    import std.array : array;
    return values.map!(value => toStringId!Tag(value)).array;
}
///
unittest {
    auto ids = toStringId!"Material"(["000123", "000456"]);
    assert(ids.length == 2 && ids[0].value == "000123" && ids[1].value == "000456");
    import std.exception : assertThrown;
    assert(toStringId!"Material"(cast(string[]) null).length == 0);
    assertThrown(toStringId!"Material"(""));
    assertThrown(toStringId!"Material"(["000123", ""]));
    static assert(is(typeof(ids) == StringId!"Material"[]));
}

unittest {
    import std.exception : assertThrown;

    alias Material = StringId!"Material";
    alias Event = UuidId!"Event";

    Material material;
    assertThrown(material.value(""));
    assert(!material.isAssigned);
    assertThrown(material = "");
    assert(!material.isAssigned);
    material = "000123";
    assert(material.isAssigned && material.value() == "000123");
    assertThrown(material.value(""));
    assertThrown(material = "");
    assert(material.value() == "000123");
    material.value("000456");
    assert(material.value() == "000456");

    Event event;
    assertThrown(event.value(UUID.init));
    assertThrown(event = UUID.init);
    assert(!event.isAssigned);
    auto uuid = UUID("12345678-1234-1234-1234-123456789abc");
    event = uuid;
    assertThrown(event.value(UUID.init));
    assertThrown(event = UUID.init);
    assert(event.isAssigned && event.value() == uuid);

    LongId!"Record" numeric;
    numeric = 0L;
    assert(numeric.isAssigned && numeric.value() == 0);
    numeric.value(-1);
    assert(numeric.value() == -1);
    ULongId!"Record" large;
    large.value(ulong.max);
    assert(large.isAssigned && large.value() == ulong.max);

    // Explicit reset by assigning the default identifier still works.
    material = Material.init;
    event = Event.init;
    assert(!material.isAssigned && !event.isAssigned);
}

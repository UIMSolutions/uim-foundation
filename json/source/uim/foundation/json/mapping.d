// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.json.mapping;
import std.json : JSONValue, JSONType;
import std.traits : isIntegral, isDynamicArray, isAssociativeArray, KeyType, ValueType, isFloatingPoint, isInstanceOf;
import std.math : isFinite;
import std.uuid : UUID;
import uim.foundation.core.datatypes.identifiers.typed : TypedIdentifier;
import std.conv : to;
import std.exception : enforce;
import uim.foundation.reflection : fieldNames, hasUDA, getUDAValue, FieldName;
import uim.foundation.types : FixedDecimal, Identifier, Quantity;
import uim.foundation.json.conversion : encodeDecimal, decodeDecimal, encodeIdentifier, decodeIdentifier, encodeQuantity, decodeQuantity;
import uim.foundation.json.value : requireString, tryMember;

struct JsonIgnore {}
struct JsonRequired {}
/// Explicit opt-in for each aggregate, including nested aggregates.
/// Only public instance fields are mapped.
struct JsonObject {}

JSONValue toJSON(T)(T value, size_t maxDepth = 64) {
    return encode(value, maxDepth);
}
T fromJSON(T)(JSONValue value, size_t maxDepth = 64) {
    return decode!T(value, maxDepth);
}

// Only called for representations admitted by TypedIdentifier.
private JSONValue encodeTypedKey(T)(T value, size_t depth) {
    static if (is(T == UUID)) return JSONValue(value.toString());
    else static if (is(T == struct)) {
        enforce(depth > 0, "Mapping depth exceeded");
        JSONValue[string] fields;
        static foreach (name; fieldNames!T) {{
            static assert(__traits(getProtection, __traits(getMember,T,name)) == "public",
                "Composite JSON keys require public fields");
            fields[name] = encodeTypedKey(__traits(getMember,value,name), depth-1);
        }}
        return JSONValue(fields);
    } else return encode(value, depth);
}

private T decodeTypedKey(T)(JSONValue value, size_t depth) {
    static if (is(T == UUID)) return UUID(requireString(value));
    else static if (is(T == struct)) {
        enforce(depth > 0 && value.type == JSONType.object, "Expected composite key object");
        enforce(value.object.length == fieldNames!T.length, "Unexpected composite key fields");
        T result;
        static foreach (name; fieldNames!T) {{
            static assert(__traits(getProtection, __traits(getMember,T,name)) == "public",
                "Composite JSON keys require public fields");
            JSONValue item;
            enforce(tryMember(value,name,item), "Missing composite key field");
            __traits(getMember,result,name) = decodeTypedKey!(typeof(__traits(getMember,result,name)))(item,depth-1);
        }}
        return result;
    } else return decode!T(value,depth);
}

private JSONValue encode(T)(T value, size_t depth) {
    static if (is(T == string)) return JSONValue(value);
    else static if (is(T == bool)) return JSONValue(value);
    else static if (is(T == enum)) return JSONValue(value.to!string);
    else static if (isIntegral!T) return JSONValue(value);
    else static if (isFloatingPoint!T) {
        enforce(isFinite(value), "Nonfinite JSON number");
        return JSONValue(cast(double)value);
    } else static if (isInstanceOf!(FixedDecimal,T)) return encodeDecimal(value);
    else static if (isInstanceOf!(Identifier,T)) return encodeIdentifier(value);
    else static if (isInstanceOf!(TypedIdentifier,T)) return encodeTypedKey(value.value(), depth);
    else static if (isInstanceOf!(Quantity,T)) return encodeQuantity(value);
    else static if (isDynamicArray!T) {
        enforce(depth>0,"Mapping depth exceeded");
        JSONValue[] items;
        foreach (item; value) items ~= encode(item,depth-1);
        return JSONValue(items);
    } else static if (isAssociativeArray!T && is(KeyType!T == string)) {
        enforce(depth>0,"Mapping depth exceeded");
        JSONValue[string] items;
        foreach (key,item; value) items[key]=encode(item,depth-1);
        return JSONValue(items);
    } else static if (is(T == struct) && hasUDA!(T,JsonObject)) {
        enforce(depth>0,"Mapping depth exceeded");
        JSONValue[string] items;
        static foreach (name; fieldNames!T) {{
            alias member=__traits(getMember,T,name);
            static if (!hasUDA!(member,JsonIgnore) && __traits(getProtection,member)=="public") {
                enum key=getUDAValue!(member,FieldName,name);
                enforce((key in items) is null,"Duplicate mapped field");
                items[key]=encode(__traits(getMember,value,name),depth-1);
            }
        }}
        return JSONValue(items);
    } else static assert(false,"Unsupported JSON mapping type: "~T.stringof);
}

private T decode(T)(JSONValue value,size_t depth) {
    static if (is(T == string)) return requireString(value);
    else static if (is(T == bool)) {
        enforce(value.type==JSONType.true_ || value.type==JSONType.false_,"Expected boolean");
        return value.type==JSONType.true_;
    } else static if (is(T == enum)) {
        import std.traits : EnumMembers;
        auto text=requireString(value);
        foreach (member; EnumMembers!T) if(member.to!string==text)return member;
        throw new Exception("Unknown enum value");
    } else static if (isIntegral!T) {
        if(value.type==JSONType.integer)return value.integer.to!T;
        if(value.type==JSONType.uinteger)return value.uinteger.to!T;
        throw new Exception("Expected integral JSON number");
    } else static if (isFloatingPoint!T) {
        double number;
        if(value.type==JSONType.float_)number=value.floating;
        else if(value.type==JSONType.integer)number=cast(double)value.integer;
        else if(value.type==JSONType.uinteger)number=cast(double)value.uinteger;
        else throw new Exception("Expected JSON number");
        auto result=cast(T)number;
        enforce(isFinite(result),"Nonfinite JSON number");
        return result;
    } else static if (isInstanceOf!(FixedDecimal,T)) return decodeDecimal!(T.scale)(value);
    else static if (isInstanceOf!(Identifier,T)) return decodeIdentifier!(T.tag)(value);
    else static if (isInstanceOf!(TypedIdentifier,T)) return T.fromValue(decodeTypedKey!(T.Representation)(value, depth));
    else static if (isInstanceOf!(Quantity,T)) return decodeQuantity!(T.UnitType,T.Value.scale)(value);
    else static if (isDynamicArray!T) {
        enforce(depth>0 && value.type==JSONType.array,"Expected array within depth limit");
        T result;
        foreach(item;value.array)result~=decode!(typeof(T.init[0]))(item,depth-1);
        return result;
    } else static if (isAssociativeArray!T && is(KeyType!T == string)) {
        enforce(depth>0 && value.type==JSONType.object,"Expected object within depth limit");
        T result;
        foreach(key,item;value.object)result[key]=decode!(ValueType!T)(item,depth-1);
        return result;
    } else static if (is(T == struct) && hasUDA!(T,JsonObject)) {
        enforce(depth>0 && value.type==JSONType.object,"Expected object within depth limit");
        T result;
        bool[string] known;
        static foreach(name;fieldNames!T) {{
            alias member=__traits(getMember,T,name);
            static if(!hasUDA!(member,JsonIgnore) && __traits(getProtection,member)=="public") {
                enum key=getUDAValue!(member,FieldName,name);
                enforce((key in known) is null,"Duplicate mapped field");
                known[key]=true;
                JSONValue item;
                if(tryMember(value,key,item))
                    __traits(getMember,result,name)=decode!(typeof(__traits(getMember,result,name)))(item,depth-1);
                else static if(hasUDA!(member,JsonRequired))
                    throw new Exception("Required mapped field missing");
            }
        }}
        foreach(key,item;value.object)enforce((key in known) !is null,"Unknown mapped field");
        return result;
    } else static assert(false,"Unsupported JSON mapping type: "~T.stringof);
}

unittest {
    import std.exception : assertThrown;
    import uim.foundation.types : Decimal, Meter;
    import uim.foundation.json.codec : parseDocument, serializeDocument;
    @JsonObject struct Nested { int count; }
    @JsonObject struct Material {
        @JsonRequired @FieldName("material_id") Identifier!"Material" id;
        string name;
        Decimal price;
        Quantity!Meter length;
        Nested details;
        int[] counts;
        string[string] labels;
        @JsonIgnore string secret;
    }
    Material m;
    m.id=Identifier!"Material".parse("12345678-1234-1234-1234-123456789abc");
    m.price=Decimal.fromRaw(long.max);
    m.length=Quantity!Meter.parse("12.5");
    m.details.count=7;
    m.counts=[1,2];
    m.labels=["a":"b"];
    m.secret="internal";
    auto json=toJSON(m);
    assert(("secret" in json.object) is null);
    assert(json["material_id"].str==m.id.toString());
    auto restored=fromJSON!Material(parseDocument(serializeDocument(json)));
    assert(restored.price.raw==long.max && restored.length.value.raw==m.length.value.raw);
    assert(restored.details.count==7 && restored.counts==[1,2] && restored.labels["a"]=="b");
    assert(restored.secret is null);
    assertThrown(fromJSON!Material(parseDocument("{}")));
    assertThrown(fromJSON!Material(parseDocument("{\"material_id\":null}")));
    assertThrown(toJSON(m,1));
    assertThrown(fromJSON!Material(json,1));
    assertThrown(fromJSON!ubyte(JSONValue(256)));
    assertThrown(fromJSON!int(JSONValue(1.5)));
    assertThrown(toJSON(double.infinity));
    struct PrivateModel { int field; }
    static assert(!__traits(compiles,toJSON(PrivateModel.init)));
}

unittest {
    import std.exception : assertThrown;
    import uim.foundation.core.datatypes.identifiers.typed : StringId, LongId, ULongId, UuidId;
    import uim.foundation.json.codec : parseDocument, serializeDocument;
    alias Material = StringId!"Material";
    alias Record = LongId!"Record";
    alias Unsigned = ULongId!"Record";
    alias Event = UuidId!"Event";
    assert(toJSON(Material.parse("000123")).str == "000123");
    assert(fromJSON!Material(JSONValue("000123")).value == "000123");
    assert(fromJSON!Record(toJSON(Record.fromValue(0))).value == 0);
    assert(fromJSON!Unsigned(parseDocument(serializeDocument(toJSON(Unsigned.fromValue(ulong.max))))).value == ulong.max);
    assertThrown(fromJSON!Material(JSONValue(123)));
    assertThrown(fromJSON!Record(JSONValue("123")));
    assertThrown(fromJSON!Record(JSONValue(1.5)));
    assertThrown(fromJSON!Record(JSONValue.init));
    assertThrown(toJSON(Material.init));
    auto event = Event.parse("12345678-1234-1234-1234-123456789abc");
    assert(fromJSON!Event(toJSON(event)) == event);
    struct Key {
        enum isIdentifierKey = true;
        string company;
        ushort year;
        string document;
    }
    alias Document = TypedIdentifier!("Document", Key);
    auto doc = Document.fromValue(Key("1000", 2026, "0004711"));
    auto wire = toJSON(doc);
    assert(wire["document"].str == "0004711");
    assert(fromJSON!Document(parseDocument(serializeDocument(wire))) == doc);
    assertThrown(fromJSON!Document(parseDocument(`{"company":"1000","year":2026}`)));
    assertThrown(fromJSON!Document(parseDocument(`{"company":"1000","year":2026,"extra":"x"}`)));
    assertThrown(fromJSON!Document(wire,0));
    assertThrown(toJSON(doc,0));
}

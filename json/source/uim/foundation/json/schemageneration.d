// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.json.schemageneration;

import std.json : JSONValue, JSONType;
import std.traits : isIntegral, isFloatingPoint, isDynamicArray, isAssociativeArray, KeyType, ValueType, isInstanceOf, EnumMembers;
import std.conv : to;
import std.uuid : UUID;
import uim.foundation.core.datatypes.identifiers.typed : TypedIdentifier;
import std.meta;
import std.exception : enforce;
import uim.foundation.reflection : fieldNames, hasUDA, attributesOf, getUDAValue, FieldName;
import uim.foundation.types : FixedDecimal, Identifier, Quantity;
import uim.foundation.json.mapping : JsonObject, JsonIgnore, JsonRequired;

struct MinLength { size_t value; }
struct MaxLength { size_t value; }
struct Minimum { long value; }
struct Maximum { long value; }
struct MinItems { size_t value; }
struct MaxItems { size_t value; }

private JSONValue typed(string name) {
    return JSONValue(["type":JSONValue(name)]);
}
private void addBounds(F)(ref JSONValue schema) {
    // All bounds must be supported by the existing binary64 validator.
    static if (isIntegral!F && F.sizeof < 8) {
        schema.object["minimum"]=JSONValue(cast(long)F.min);
        schema.object["maximum"]=JSONValue(cast(long)F.max);
    }
}
private void applyConstraint(ref JSONValue schema,string keyword,string expected,long bound) {
    enforce(schema.object["type"].str==expected,"Constraint incompatible with field wire type");
    auto existing=keyword in schema.object;
    if(existing !is null) {
        auto old=existing.integer;
        if(keyword=="minimum")bound=bound>old?bound:old;
        else if(keyword=="maximum")bound=bound<old?bound:old;
    }
    schema.object[keyword]=JSONValue(bound);
}
private void checkConstraints(ref JSONValue schema) {
    foreach(pair; [["minLength","maxLength"],["minItems","maxItems"],["minimum","maximum"]]) {
        auto lo=pair[0] in schema.object, hi=pair[1] in schema.object;
        if(lo !is null && hi !is null)
            enforce(lo.integer<=hi.integer,"Contradictory schema bounds");
    }
}
/// Generates only keywords understood by validateSchema; schema is not a
/// replacement for checked decoding or domain validation.
JSONValue generateSchema(T)(size_t maxDepth=64) {
    return generate!T(maxDepth);
}
private JSONValue generateTypedKey(T)(size_t depth) {
    static if (is(T == UUID)) return typed("string");
    else static if (is(T == struct)) {
        enforce(depth>0,"Schema generation depth exceeded");
        JSONValue[string] properties;
        JSONValue[] required;
        static foreach(name;fieldNames!T) {{
            static assert(__traits(getProtection, __traits(getMember,T,name)) == "public",
                "Composite JSON keys require public fields");
            properties[name]=generateTypedKey!(typeof(__traits(getMember,T.init,name)))(depth-1);
            required~=JSONValue(name);
        }}
        return JSONValue(["type":JSONValue("object"),"properties":JSONValue(properties),
            "required":JSONValue(required),"additionalProperties":JSONValue(false)]);
    } else return generate!T(depth);
}

private JSONValue generate(T)(size_t depth) {
    static if(is(T==string))return typed("string");
    else static if(is(T==bool))return typed("boolean");
    else static if(is(T==enum)) {
        auto result=typed("string");
        JSONValue[] values;
        foreach(member;EnumMembers!T)values~=JSONValue(member.to!string);
        result.object["enum"]=JSONValue(values);
        return result;
    } else static if(isIntegral!T) {
        auto result=typed("integer");
        addBounds!T(result);
        return result;
    } else static if(isFloatingPoint!T)return typed("number");
    else static if(isInstanceOf!(FixedDecimal,T)||isInstanceOf!(Identifier,T))return typed("string");
    else static if(isInstanceOf!(TypedIdentifier,T)) return generateTypedKey!(T.Representation)(depth);
    else static if(isInstanceOf!(Quantity,T)) {
        enforce(depth>0,"Schema generation depth exceeded");
        return JSONValue(["type":JSONValue("object"),
            "properties":JSONValue(["value":typed("string"),
                "unit":JSONValue(["const":JSONValue(T.UnitType.symbol)])]),
            "required":JSONValue([JSONValue("value"),JSONValue("unit")]),
            "additionalProperties":JSONValue(false)]);
    } else static if(isDynamicArray!T) {
        enforce(depth>0,"Schema generation depth exceeded");
        return JSONValue(["type":JSONValue("array"),"items":generate!(typeof(T.init[0]))(depth-1)]);
    } else static if(isAssociativeArray!T && is(KeyType!T==string)) {
        enforce(depth>0,"Schema generation depth exceeded");
        return JSONValue(["type":JSONValue("object"),"additionalProperties":generate!(ValueType!T)(depth-1)]);
    } else static if(is(T==struct)&&hasUDA!(T,JsonObject)) {
        enforce(depth>0,"Schema generation depth exceeded");
        JSONValue[string] properties;
        JSONValue[] required;
        static foreach(name;fieldNames!T) {{
            alias member=__traits(getMember,T,name);
            static if(!hasUDA!(member,JsonIgnore)&&__traits(getProtection,member)=="public") {
                enum key=getUDAValue!(member,FieldName,name);
                enforce((key in properties) is null,"Duplicate mapped field");
                auto child=generate!(typeof(__traits(getMember,T.init,name)))(depth-1);
                static foreach(Attr; std.meta.AliasSeq!(MinLength,MaxLength,Minimum,Maximum,MinItems,MaxItems)) {{
                    static if(hasUDA!(member,Attr)) {
                        static assert(attributesOf!(member,Attr).length==1,"Duplicate schema constraint");
                        enum raw=attributesOf!(member,Attr)[0].value;
                        static if(is(Attr==Minimum)||is(Attr==Maximum)) {
                            static assert(raw>=-9007199254740991L && raw<=9007199254740991L,
                                "Bound exceeds validator integer comparison range");
                            auto kind=child.object["type"].str;
                            enforce(kind=="integer"||kind=="number","Numeric constraint on nonnumeric field");
                            static if(is(Attr==Minimum)) applyConstraint(child,"minimum",kind,raw);
                            else applyConstraint(child,"maximum",kind,raw);
                        } else {
                            static assert(raw<=long.max,"Length constraint exceeds supported range");
                            static if(is(Attr==MinLength)) applyConstraint(child,"minLength","string",cast(long)raw);
                            else static if(is(Attr==MaxLength)) applyConstraint(child,"maxLength","string",cast(long)raw);
                            else static if(is(Attr==MinItems)) applyConstraint(child,"minItems","array",cast(long)raw);
                            else applyConstraint(child,"maxItems","array",cast(long)raw);
                        }
                    }
                }}
                checkConstraints(child);
                properties[key]=child;
                static if(hasUDA!(member,JsonRequired))required~=JSONValue(key);
            }
        }}
        return JSONValue(["type":JSONValue("object"),"properties":JSONValue(properties),
            "required":JSONValue(required),"additionalProperties":JSONValue(false)]);
    } else static assert(false,"Unsupported schema type: "~T.stringof);
}

unittest {
    import std.json : parseJSON;
    import std.exception : assertThrown;
    import uim.foundation.types : Decimal, Meter;
    import uim.foundation.json.mapping : toJSON, fromJSON;
    import uim.foundation.json.schema : validateSchema;
    enum Status { draft, ready }
    @JsonObject struct Nested { int count; }
    @JsonObject struct Material {
        @JsonRequired @FieldName("material_id") Identifier!"Material" id;
        @JsonRequired @MinLength(2) @MaxLength(20) string name;
        @Minimum(0) int stock;
        Decimal price;
        Quantity!Meter length;
        Status status;
        Nested details;
        @MaxItems(3) int[] counts;
        string[string] labels;
        @JsonIgnore string secret;
    }
    auto schema=generateSchema!Material();
    Material m;
    m.id=Identifier!"Material".parse("12345678-1234-1234-1234-123456789abc");
    m.name="Material";
    m.price=Decimal.fromRaw(long.max);
    m.length=Quantity!Meter.parse("1");
    m.counts=[1,2];
    m.labels=["a":"b"];
    auto doc=toJSON(m);
    assert(validateSchema(doc,schema).isValid);
    assert(fromJSON!Material(doc).price.raw==long.max);
    assert(!validateSchema(parseJSON("{}"),schema).isValid);
    assert(!validateSchema(parseJSON(`{"material_id":"x","name":"a","stock":-1}`),schema).isValid);
    assert(!validateSchema(parseJSON(`{"material_id":"x","name":"ok","secret":"x"}`),schema).isValid);
    assert(!validateSchema(parseJSON(`{"material_id":"x","name":"ok","length":{"value":"1","unit":"kg"}}`),schema).isValid);
    assert(!validateSchema(JSONValue(256),generateSchema!ubyte()).isValid);
    assertThrown(generateSchema!Material(0));
    @JsonObject struct Contradiction { @MinLength(3) @MaxLength(1) string name; }
    assertThrown(generateSchema!Contradiction());
}

unittest {
    import uim.foundation.core.datatypes.identifiers.typed : StringId, LongId;
    import uim.foundation.json.mapping : toJSON;
    import uim.foundation.json.schema : validateSchema;
    struct Key {
        enum isIdentifierKey = true;
        string company;
        ushort year;
    }
    alias Document = TypedIdentifier!("Document", Key);
    assert(generateSchema!(StringId!"Material")()["type"].str == "string");
    assert(generateSchema!(LongId!"Record")()["type"].str == "integer");
    auto doc = Document.fromValue(Key("1000",2026));
    auto schema = generateSchema!Document();
    assert(validateSchema(toJSON(doc),schema).isValid);
    assert(!validateSchema(JSONValue(["company":JSONValue("1000")]),schema).isValid);
}

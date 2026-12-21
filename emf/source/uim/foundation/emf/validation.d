// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.emf.validation;
import uim.foundation.emf.attributes : Entity, Identity, Required, ReadOnly, ModelIgnore;
import uim.foundation.emf.metadata : describeEntity;
import uim.foundation.emf.constraints;
import uim.foundation.reflection : fieldNames, hasUDA, attributesOf;
import uim.foundation.types : Identifier, FixedDecimal, Quantity;
import uim.foundation.core.datatypes.identifiers.typed : TypedIdentifier;
import uim.foundation.errors : ValidationResult, ErrorInfo, ErrorCode, ErrorCategory;
import std.traits : isIntegral, isDynamicArray, isAssociativeArray, isInstanceOf;
import std.bigint : BigInt;
import uim.foundation.core.validation : unicodeScalarLength;
import std.exception : enforce;

private void issue(ref ValidationResult report,string path,string code,string message){
    report.add(path,ErrorInfo(ErrorCode("emf."~code),message,ErrorCategory.validation));
}
private bool assigned(T)(T value){
    static if(isInstanceOf!(Identifier,T)||isInstanceOf!(TypedIdentifier,T))return value.isAssigned;
    else static if(is(T==string)||isDynamicArray!T||isAssociativeArray!T)return value.length!=0;
    else static if(is(T==class)||is(T==interface)||is(T==P*,P))return value !is null;
    else return true; // Value fields always present; zero and false are legitimate.
}
private int compareBound(T)(T value,long bound){
    static if(isInstanceOf!(Quantity,T))return compareBound(value.value,bound);
    else static if(isInstanceOf!(FixedDecimal,T)){
        BigInt rhs=bound;
        foreach(i;0..T.scale)rhs*=10;
        BigInt lhs=value.raw;
        return lhs<rhs?-1:lhs>rhs?1:0;
    }else static if(isIntegral!T&&!is(T==bool)&&!is(T==enum)){
        BigInt lhs=value,rhs=bound;
        return lhs<rhs?-1:lhs>rhs?1:0;
    }else static assert(false,"Unsupported EMF numeric constraint type");
}
/// Validate declared public model fields. No implicit recursive traversal.
ValidationResult validateEntity(T)(T value) if(is(T==struct)){
    describeEntity!T();
    ValidationResult report;
    static foreach(name;fieldNames!T) {{
        alias member=__traits(getMember,T,name);
        static if(__traits(getProtection,member)=="public"&&!hasUDA!(member,ModelIgnore)){
            auto field=__traits(getMember,value,name);
            alias F=typeof(field);
            static if(hasUDA!(member,Identity)){
                // Raw integral fields are always present, including zero.
                // Typed identifiers distinguish a valid zero from unassigned.
                if(!assigned(field))issue(report,name,"identity","Identity must be assigned");
            }else static if(hasUDA!(member,Required)){
                if(!assigned(field))issue(report,name,"required","Required value missing");
            }
            static if(hasUDA!(member,EntityMinLength)||hasUDA!(member,EntityMaxLength)){
                static assert(is(F==string),"Length constraint requires string");
                auto length=unicodeScalarLength(field);
                static foreach(A; AliasSeq!(EntityMinLength,EntityMaxLength)) {{
                    static if(hasUDA!(member,A)){
                        static assert(attributesOf!(member,A).length==1,"Duplicate length constraint");
                        enum limit=attributesOf!(member,A)[0].value;
                        static if(is(A==EntityMinLength)){
                            if(length<limit)issue(report,name,"minLength","Text too short");
                        }else if(length>limit)issue(report,name,"maxLength","Text too long");
                    }
                }}
                static if(hasUDA!(member,EntityMinLength)&&hasUDA!(member,EntityMaxLength))
                    static assert(attributesOf!(member,EntityMinLength)[0].value<=attributesOf!(member,EntityMaxLength)[0].value,"Contradictory length constraints");
            }
            static foreach(A; AliasSeq!(EntityMinimum,EntityMaximum)) {{
                static if(hasUDA!(member,A)){
                    static assert(attributesOf!(member,A).length==1,"Duplicate numeric constraint");
                    enum bound=attributesOf!(member,A)[0].value;
                    auto comparison=compareBound(field,bound);
                    static if(is(A==EntityMinimum)){
                        if(comparison<0)issue(report,name,"minimum","Value below minimum");
                    }else if(comparison>0)issue(report,name,"maximum","Value above maximum");
                }
            }}
            static if(hasUDA!(member,EntityMinimum)&&hasUDA!(member,EntityMaximum))
                static assert(attributesOf!(member,EntityMinimum)[0].value<=attributesOf!(member,EntityMaximum)[0].value,"Contradictory numeric constraints");
            static if(hasUDA!(member,EntityNonNegative)){
                if(compareBound(field,0)<0)issue(report,name,"nonNegative","Negative value");
            }
        }
    }}
    return report;
}
import std.meta : AliasSeq;

/// Compare caller-provided independent before/after snapshots. Identity is
/// immutable on update even without ReadOnly. Not an authorization check.
ValidationResult validateUpdate(T)(T before,T after) if(is(T==struct)){
    auto report=validateEntity(after);
    static foreach(name;fieldNames!T) {{
        alias member=__traits(getMember,T,name);
        static if(__traits(getProtection,member)=="public"&&!hasUDA!(member,ModelIgnore)&&(hasUDA!(member,Identity)||hasUDA!(member,ReadOnly))){
            auto old=__traits(getMember,before,name);
            auto current=__traits(getMember,after,name);
            alias F=typeof(old);
            static if(isInstanceOf!(Identifier,F)) {
                bool changed=old.isAssigned!=current.isAssigned;
                if(old.isAssigned&&current.isAssigned)changed=old.toString()!=current.toString();
            }else static if(isInstanceOf!(Quantity,F)) {
                bool changed=old.value.raw!=current.value.raw;
            }else {
                static assert(__traits(compiles,old==current),"Read-only field requires equality");
                bool changed=old!=current;
            }
            if(changed)issue(report,name,"readOnly","Immutable field changed");
        }
    }}
    return report;
}
/// Explicit caller-provided cross-field validators append structured issues.
/// Exceptions propagate; callbacks are not stored or executed implicitly.
alias EntityValidator(T)=void delegate(ref const T,ref ValidationResult);
ValidationResult validateWith(T)(T value,void delegate(ref const T,ref ValidationResult)[] validators) {
    auto report=validateEntity(value);
    foreach(validator;validators){
        enforce(validator !is null,"Missing custom validator");
        validator(value,report);
    }
    return report;
}
unittest{
    import uim.foundation.types : Decimal, Piece;
    @Entity("Material") struct Material{
        @Identity Identifier!"Material" id;
        @Required @EntityMinLength(2) @EntityMaxLength(20) string name;
        @EntityNonNegative Decimal price;
        @EntityMaximum(100) Quantity!Piece stock;
        @ReadOnly int revision;
    }
    Material m;
    assert(!validateEntity(m).isValid);
    m.id=Identifier!"Material".generate();
    m.name="Äö";
    m.price=Decimal.parse("0.01");
    m.stock=Quantity!Piece.parse("100");
    assert(validateEntity(m).isValid);
    auto changed=m;changed.price=Decimal.parse("-0.01");
    changed.stock=Quantity!Piece.parse("100.000001");changed.revision=1;
    auto report=validateUpdate(m,changed);
    assert(!report.isValid&&report.issues().length==3);
    changed=m;changed.id=Identifier!"Material".init;
    assert(!validateUpdate(m,changed).isValid);
    EntityValidator!Material custom=(ref const Material item,ref ValidationResult result){
        if(item.price.raw<1000000)issue(result,"price","custom","Minimum business price");
    };
    assert(!validateWith(m,[custom]).isValid);
    assert(!validateWith!Material(m,[custom]).isValid);
    assert(validateWith!Material(m,[]).isValid);
    @Entity("Composite") struct Composite { @Identity int id; @Identity string site; @Required bool active; }
    assert(validateEntity(Composite(1,"A",false)).isValid);
    assert(validateEntity(Composite(0,"A",false)).isValid);
    assert(validateEntity(Composite(-1,"A",false)).isValid);
    assert(!validateEntity(Composite(0,"",false)).isValid);
    assert(validateUpdate(Composite(0,"A",false),Composite(0,"A",true)).isValid);
    assert(!validateUpdate(Composite(0,"A",false),Composite(1,"A",false)).isValid);
}

unittest {
    import uim.foundation.core.datatypes.identifiers.typed : LongId,StringId,TypedIdentifier;
    struct Key { enum isIdentifierKey=true; string company; ushort year; }
    alias DocumentId=TypedIdentifier!("Document",Key);
    @Entity("erp.Record") struct Record {
        @Identity LongId!"Record" id;
        @Required StringId!"Material" material;
        @Required DocumentId document;
    }
    Record r;
    assert(!validateEntity(r).isValid);
    r.id=LongId!"Record".fromValue(0);
    r.material=StringId!"Material".parse("000123");
    r.document=DocumentId.fromValue(Key("1000",2026));
    assert(validateEntity(r).isValid);
    auto changed=r;
    changed.id=LongId!"Record".fromValue(1);
    assert(!validateUpdate(r,changed).isValid);
    assert(validateUpdate(r,r).isValid);
}

unittest {
    import std.exception : assertThrown;
    import std.utf : UTFException;
    @Entity("TextModel") struct TextModel {
        @Identity int id;
        @EntityMinLength(2) @EntityMaxLength(3) string text;
    }
    assert(validateEntity(TextModel(1, "e\u0301")).isValid);
    assert(validateEntity(TextModel(1, "\U0001F600 x")).isValid);
    assert(!validateEntity(TextModel(1, "\U0001F600")).isValid);
    assert(!validateEntity(TextModel(1, "abcd")).isValid);
    assertThrown!UTFException(validateEntity(TextModel(1, "\xFF")));
}


unittest {
    import uim.foundation.core.datatypes.identifiers.typed : IntId, UuidId, StringId;

    @Entity("erp.RawSigned") struct RawSigned { @Identity long id; }
    @Entity("erp.RawUnsigned") struct RawUnsigned { @Identity ulong id; }
    @Entity("erp.RawText") struct RawText { @Identity string id; }
    assert(validateEntity(RawSigned.init).isValid);
    assert(validateEntity(RawSigned(long.min)).isValid);
    assert(validateEntity(RawSigned(long.max)).isValid);
    assert(validateEntity(RawUnsigned.init).isValid);
    assert(validateEntity(RawUnsigned(ulong.max)).isValid);
    assert(!validateEntity(RawText.init).isValid);
    assert(validateEntity(RawText("000123")).isValid);
    assert(!validateUpdate(RawText("000123"), RawText("123")).isValid);

    @Entity("erp.Assigned") struct Assigned {
        @Identity IntId!"Record" id;
        @Identity StringId!"Material" material;
        @Identity UuidId!"Document" document;
    }
    Assigned record;
    assert(!validateEntity(record).isValid);
    record.id=IntId!"Record".fromValue(0);
    record.material=StringId!"Material".fromValue("000123");
    assert(!validateEntity(record).isValid); // UUID still unassigned.
    record.document=UuidId!"Document".parse("12345678-1234-1234-1234-123456789abc");
    assert(validateEntity(record).isValid);
    auto changed=record;
    changed.id=IntId!"Record".init;
    assert(!validateEntity(changed).isValid);
    assert(!validateUpdate(record,changed).isValid);
    assert(validateUpdate(record,record).isValid);

    // Explicit domain constraints remain authoritative.
    @Entity("erp.PositiveKey") struct PositiveKey {
        @Identity @EntityMinimum(1) long id;
    }
    @Entity("erp.NonNegativeKey") struct NonNegativeKey {
        @Identity @EntityNonNegative long id;
    }
    assert(!validateEntity(PositiveKey(0)).isValid);
    assert(!validateEntity(PositiveKey(-1)).isValid);
    assert(validateEntity(PositiveKey(1)).isValid);
    assert(validateEntity(NonNegativeKey(0)).isValid);
    assert(!validateEntity(NonNegativeKey(-1)).isValid);
}

unittest {
    // Replace Base Required/MinLength/MaxLength/Pattern rules on typed
    // fields: reuse EMF constraints and Phobos for a model-local pattern.
    import std.regex : regex, matchFirst;
    @Entity("erp.MaterialCode") struct MaterialCode {
        @Identity int id;
        @Required @EntityMinLength(3) @EntityMaxLength(12) string code;
    }
    EntityValidator!MaterialCode codePattern =
        (ref const MaterialCode item,ref ValidationResult report) {
            if(matchFirst(item.code,regex(r"^[A-Z][A-Z0-9]+$")).empty)
                issue(report,"code","pattern","Invalid material code");
        };
    assert(validateWith(MaterialCode(0,"A001"),[codePattern]).isValid);
    assert(!validateWith(MaterialCode(0,"a001"),[codePattern]).isValid);
    assert(!validateWith(MaterialCode(0,"A"),[codePattern]).isValid);
    assert(!validateWith(MaterialCode(0,""),[codePattern]).isValid);
}

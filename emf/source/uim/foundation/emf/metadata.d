// SPDX-License-Identifier: Apache-2.0
module uim.foundation.emf.metadata;
import std.exception : enforce;
import std.traits : isIntegral, isFloatingPoint, isDynamicArray, isAssociativeArray, isInstanceOf;
import uim.foundation.types : Identifier, FixedDecimal, Quantity;
import uim.foundation.reflection : fieldNames, fieldTypes, hasUDA, attributesOf, getUDAValue, Identity, FieldName;
import uim.foundation.emf.attributes : Entity, Required, Label, Description, ReadOnly, ModelIgnore;

enum FieldKind { unknown, text, boolean, integer, floating, enumeration, identifier, decimal, quantity, sequence, dictionary, aggregate }
struct EntityField {
    string name;
    string externalName;
    string typeName;
    FieldKind kind;
    bool identity;
    bool required;
    bool readOnly;
    string labelKey;
    string descriptionKey;
}
struct EntityMetadata {
    string name;
    string typeName;
    EntityField[] fields;
    string[] identityFields() const {
        string[] result;
        foreach(field;fields)if(field.identity)result~=field.name;
        return result;
    }
    bool tryField(string name,ref EntityField result) const {
        foreach(field;fields)if(field.name==name){result=field;return true;}
        return false;
    }
}
package bool validName(string name) {
    if(name.length==0||name.length>256)return false;
    bool segmentStart=true;
    foreach(c;name){
        if(c=='.'){
            if(segmentStart)return false;
            segmentStart=true;continue;
        }
        bool letter=c>='a'&&c<='z'||c>='A'&&c<='Z'||c=='_';
        if(!letter&&(segmentStart||c<'0'||c>'9'))return false;
        segmentStart=false;
    }
    return !segmentStart;
}
private FieldKind classify(T)(){
    static if(is(T==string))return FieldKind.text;
    else static if(is(T==bool))return FieldKind.boolean;
    else static if(is(T==enum))return FieldKind.enumeration;
    else static if(isIntegral!T)return FieldKind.integer;
    else static if(isFloatingPoint!T)return FieldKind.floating;
    else static if(isInstanceOf!(Identifier,T))return FieldKind.identifier;
    else static if(isInstanceOf!(FixedDecimal,T))return FieldKind.decimal;
    else static if(isInstanceOf!(Quantity,T))return FieldKind.quantity;
    else static if(isDynamicArray!T)return FieldKind.sequence;
    else static if(isAssociativeArray!T)return FieldKind.dictionary;
    else static if(is(T==struct))return FieldKind.aggregate;
    else return FieldKind.unknown;
}
package void validateMetadata(EntityMetadata metadata){
    enforce(validName(metadata.name),"Invalid entity name");
    enforce(metadata.fields.length>0&&metadata.fields.length<=4096,"Invalid entity field count");
    bool[string] names,externalNames;
    size_t identities;
    foreach(field;metadata.fields){
        enforce(validName(field.name)&&field.externalName.length>0&&field.externalName.length<=256,"Invalid field name");
        enforce((field.name in names)is null,"Duplicate entity field");
        enforce((field.externalName in externalNames)is null,"Duplicate external field name");
        names[field.name]=true;externalNames[field.externalName]=true;
        if(field.identity){
            ++identities;
            enforce(field.kind==FieldKind.identifier||field.kind==FieldKind.integer||field.kind==FieldKind.text,"Unsupported identity type");
            enforce(field.required,"Identity field must be required");
        }
    }
    enforce(identities>0,"Entity requires an identity field");
}
/// Only public, nonignored instance fields participate. Identity implies required.
/// Composite identity metadata follows field declaration order.
EntityMetadata describeEntity(T)() if(is(T==struct)){
    static assert(hasUDA!(T,Entity),"Entity requires @Entity");
    static assert(attributesOf!(T,Entity).length==1,"Duplicate Entity attribute");
    EntityMetadata result;
    result.name=attributesOf!(T,Entity)[0].name;
    result.typeName=T.stringof;
    static foreach(i,name;fieldNames!T) {{
        alias member=__traits(getMember,T,name);
        static if(__traits(getProtection,member)=="public"&&!hasUDA!(member,ModelIgnore)){
            alias F=fieldTypes!T[i];
            enum identity=hasUDA!(member,Identity);
            result.fields~=EntityField(name,getUDAValue!(member,FieldName,name),
                F.stringof,classify!F(),identity,identity||hasUDA!(member,Required),
                hasUDA!(member,ReadOnly),getUDAValue!(member,Label,""),
                getUDAValue!(member,Description,""));
        }else static if(hasUDA!(member,Identity)){
            static assert(false,"Identity field cannot be private or ignored");
        }
    }}
    validateMetadata(result);
    return result;
}
unittest{
    import uim.foundation.types : Decimal, Piece;
    import std.exception : assertThrown;
    @Entity("logistics.Material") struct Material{
        @Identity Identifier!"Material" id;
        @Required @Label("material.name") string name;
        Decimal price;
        Quantity!Piece stock;
        @ModelIgnore string internalNote;
    }
    auto m=describeEntity!Material();
    assert(m.name=="logistics.Material"&&m.fields.length==4);
    assert(m.identityFields()==["id"]&&m.fields[0].required);
    assert(m.fields[0].kind==FieldKind.identifier&&m.fields[2].kind==FieldKind.decimal);
    assert(m.fields[1].labelKey=="material.name");
    @Entity("Composite") struct Composite { @Identity int a; @Identity string b; }
    assert(describeEntity!Composite().identityFields()==["a","b"]);
    @Entity("Bad") struct Bad { string name; }
    assertThrown(describeEntity!Bad());
    @Entity("Duplicate") struct Duplicate { @Identity int a; @FieldName("a") string b; }
    assertThrown(describeEntity!Duplicate());
}

// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.xml.mapping;
import std.traits : isIntegral, isDynamicArray, isInstanceOf, EnumMembers;
import std.conv : to;
import std.uuid : UUID;
import uim.foundation.core.datatypes.identifiers.typed : TypedIdentifier;
import std.exception : enforce;
import std.string : indexOf;
import uim.foundation.reflection : fieldNames, hasUDA, attributesOf, getUDAValue, FieldName;
import uim.foundation.types : FixedDecimal, Identifier, Quantity;
import uim.foundation.xml.model;
import uim.foundation.xml.parser : checkName, checkCharacters;
import uim.foundation.xml.navigation : directText;

struct XmlObject { string name; }
struct XmlAsAttribute {}
struct XmlIgnore {}
struct XmlRequired {}

private template scalarIdentifier(T) {
    static if (isInstanceOf!(TypedIdentifier,T))
        enum scalarIdentifier = __traits(hasMember,T,"parse");
    else
        enum scalarIdentifier = false;
}
private enum scalar(T) = is(T == string) || is(T == bool) || is(T == enum) ||
    isIntegral!T || isInstanceOf!(FixedDecimal,T) || isInstanceOf!(Identifier,T) || scalarIdentifier!T || is(T == UUID);
private enum quantity(T) = isInstanceOf!(Quantity,T);
private enum sequence(T) = isDynamicArray!T && !is(T == string);
private string checkedName(string name) {
    checkName(name);
    enforce(name.indexOf(':')<0 && name!="xmlns","Mapping requires unqualified XML names");
    return name;
}
private string objectName(T)() {
    static assert(hasUDA!(T,XmlObject),"XML mapping requires @XmlObject");
    static assert(attributesOf!(T,XmlObject).length==1,"Duplicate XmlObject");
    return checkedName(attributesOf!(T,XmlObject)[0].name);
}
private string scalarText(T)(T value) {
    static if(is(T==string))return value;
    else static if(is(T==bool))return value?"true":"false";
    else static if(is(T==enum)) {
        foreach(member;EnumMembers!T)if(value==member)return member.to!string;
        throw new Exception("Invalid enum");
    } else static if(isIntegral!T)return value.to!string;
    else static if(isInstanceOf!(FixedDecimal,T)||isInstanceOf!(Identifier,T))return value.toString();
    else static if(scalarIdentifier!T || is(T == UUID))return value.toString();
    else static assert(false,"Unsupported XML scalar");
}
private T readScalar(T)(string text) {
    static if(is(T==string))return text;
    else static if(is(T==bool)){
        enforce(text=="true"||text=="false","Expected boolean");return text=="true";
    } else static if(is(T==enum)){
        foreach(member;EnumMembers!T)if(member.to!string==text)return member;
        throw new Exception("Unknown enum");
    } else static if(isIntegral!T)return text.to!T;
    else static if(isInstanceOf!(FixedDecimal,T)||isInstanceOf!(Identifier,T))return T.parse(text);
    else static if(scalarIdentifier!T)return T.parse(text);
    else static if(is(T == UUID))return UUID(text);
    else static assert(false,"Unsupported XML scalar");
}
private bool whitespace(string text){
    foreach(c;text)if(c!=' '&&c!='\n'&&c!='\r'&&c!='\t')return false;
    return true;
}
private void checkContainer(XmlElement node){
    enforce(node !is null,"Missing XML element");
    foreach(c;node.content)if(c.element is null && c.kind!=XmlContentKind.comment)
        enforce(whitespace(c.text),"Unexpected mixed text");
}
private string leafText(XmlElement node){
    foreach(c;node.content)enforce(c.element is null,"Unexpected nested element");
    return directText(node);
}
private XmlElement encode(T)(T value,string name,size_t depth){
    enforce(depth>0,"XML mapping depth exceeded");
    auto node=new XmlElement(checkedName(name));
    static if(scalar!T){
        auto text=scalarText(value);checkCharacters(text);node.addText(text);
    } else static if(isInstanceOf!(TypedIdentifier,T)){
        auto key=value.value();
        alias R=T.Representation;
        static foreach(field;fieldNames!R) {{
            static assert(__traits(getProtection,__traits(getMember,R,field))=="public",
                "Composite XML keys require public fields");
            node.addChild(encode(__traits(getMember,key,field),field,depth-1));
        }}
    } else static if(quantity!T){
        node.attributes~=XmlAttribute("unit",T.UnitType.symbol);
        node.addText(value.value.toString());
    } else static if(sequence!T){
        foreach(item;value)node.addChild(encode(item,"item",depth-1));
    } else static if(is(T==struct)&&hasUDA!(T,XmlObject)){
        objectName!T();
        bool[string] known;
        static foreach(field;fieldNames!T) {{
            alias member=__traits(getMember,T,field);
            static if(!hasUDA!(member,XmlIgnore)&&__traits(getProtection,member)=="public"){
                auto key=checkedName(getUDAValue!(member,FieldName,field));
                enforce((key in known)is null,"Duplicate mapped XML name");known[key]=true;
                alias F=typeof(__traits(getMember,value,field));
                static if(hasUDA!(member,XmlAsAttribute)){
                    static assert(scalar!F,"XML attribute must be scalar");
                    auto text=scalarText(__traits(getMember,value,field));
                    checkCharacters(text);node.attributes~=XmlAttribute(key,text);
                } else node.addChild(encode(__traits(getMember,value,field),key,depth-1));
            }
        }}
    } else static assert(false,"Unsupported XML mapping type: "~T.stringof);
    return node;
}
private T decode(T)(XmlElement node,size_t depth){
    enforce(depth>0&&node !is null,"XML mapping depth exceeded or missing element");
    static if(scalar!T){
        enforce(node.attributes.length==0,"Unexpected scalar attribute");
        return readScalar!T(leafText(node));
    } else static if(isInstanceOf!(TypedIdentifier,T)){
        enforce(node.attributes.length==0,"Unexpected composite key attribute");
        checkContainer(node);
        XmlElement[string] children;
        foreach(c;node.content)if(c.element !is null){
            enforce((c.element.name in children)is null,"Duplicate composite key field");
            children[c.element.name]=c.element;
        }
        alias R=T.Representation;
        R key;
        static foreach(field;fieldNames!R) {{
            static assert(__traits(getProtection,__traits(getMember,R,field))=="public",
                "Composite XML keys require public fields");
            auto found=field in children;
            enforce(found !is null,"Missing composite key field");
            __traits(getMember,key,field)=decode!(typeof(__traits(getMember,key,field)))(*found,depth-1);
            children.remove(field);
        }}
        enforce(children.length==0,"Unknown composite key field");
        return T.fromValue(key);
    } else static if(quantity!T){
        string unit;
        enforce(node.attributes.length==1&&node.tryAttribute("unit",unit)&&unit==T.UnitType.symbol,"Quantity unit mismatch");
        return T.parse(leafText(node));
    } else static if(sequence!T){
        enforce(node.attributes.length==0,"Unexpected array attribute");checkContainer(node);
        T result;
        foreach(c;node.content)if(c.element !is null){
            enforce(c.element.name=="item","Unexpected array element");
            result~=decode!(typeof(T.init[0]))(c.element,depth-1);
        }
        return result;
    } else static if(is(T==struct)&&hasUDA!(T,XmlObject)){
        objectName!T();checkContainer(node);
        string[string] attrs;
        XmlElement[string] children;
        foreach(a;node.attributes){
            enforce((a.name in attrs)is null,"Duplicate XML attribute");attrs[a.name]=a.value;
        }
        foreach(c;node.content)if(c.element !is null){
            enforce((c.element.name in children)is null,"Duplicate XML element");
            children[c.element.name]=c.element;
        }
        T result;
        bool[string] known;
        static foreach(field;fieldNames!T) {{
            alias member=__traits(getMember,T,field);
            static if(!hasUDA!(member,XmlIgnore)&&__traits(getProtection,member)=="public"){
                auto key=checkedName(getUDAValue!(member,FieldName,field));
                enforce((key in known)is null,"Duplicate mapped XML name");known[key]=true;
                alias F=typeof(__traits(getMember,result,field));
                static if(hasUDA!(member,XmlAsAttribute)){
                    static assert(scalar!F,"XML attribute must be scalar");
                    if(auto found=key in attrs){
                        __traits(getMember,result,field)=readScalar!F(*found);attrs.remove(key);
                    } else static if(hasUDA!(member,XmlRequired))throw new Exception("Required XML attribute missing");
                } else {
                    if(auto found=key in children){
                        __traits(getMember,result,field)=decode!F(*found,depth-1);children.remove(key);
                    } else static if(hasUDA!(member,XmlRequired))throw new Exception("Required XML element missing");
                }
            }
        }}
        enforce(attrs.length==0&&children.length==0,"Unknown XML field");
        return result;
    } else static assert(false,"Unsupported XML mapping type: "~T.stringof);
}
XmlDocument toXML(T)(T value,size_t maxDepth=64){
    return XmlDocument(encode(value,objectName!T(),maxDepth));
}
T fromXML(T)(XmlDocument doc,size_t maxDepth=64){
    enforce(doc.root !is null&&doc.root.name==objectName!T(),"Unexpected XML root");
    return decode!T(doc.root,maxDepth);
}
unittest {
    import std.exception : assertThrown;
    import uim.foundation.types : Decimal, Meter;
    import uim.foundation.xml.parser : parseXml;
    import uim.foundation.xml.serializer : serializeXml;
    @XmlObject("Details") struct Details { int count; }
    @XmlObject("Material") struct Material {
        @XmlAsAttribute @XmlRequired Identifier!"Material" id;
        @FieldName("Name") @XmlRequired string name;
        Decimal price;
        Quantity!Meter length;
        Details details;
        int[] counts;
        @XmlIgnore string secret;
    }
    Material m;
    m.id=Identifier!"Material".parse("12345678-1234-1234-1234-123456789abc");
    m.name="Ä & <";
    m.price=Decimal.fromRaw(long.max);
    m.length=Quantity!Meter.parse("12.5");
    m.details.count=7;
    m.counts=[1,2];
    m.secret="hidden";
    auto restored=fromXML!Material(parseXml(serializeXml(toXML(m))));
    assert(restored.id.toString()==m.id.toString()&&restored.name==m.name);
    assert(restored.price.raw==long.max&&restored.length.value.raw==m.length.value.raw);
    assert(restored.details.count==7&&restored.counts==[1,2]&&restored.secret is null);
    assertThrown(fromXML!Material(parseXml("<Material/>")));
    assertThrown(fromXML!Material(parseXml("<Wrong/>")));
    assertThrown(fromXML!Material(parseXml("<Material xmlns='urn:x'/>")));
    assertThrown(toXML(m,1));
    @XmlObject("Small") struct Small { @XmlRequired ubyte n; }
    assertThrown(fromXML!Small(parseXml("<Small><n>256</n></Small>")));
    assertThrown(fromXML!Small(parseXml("<Small><n>1</n><n>2</n></Small>")));
    assertThrown(fromXML!Small(parseXml("<Small><n>1</n><unknown/></Small>")));
    assertThrown(fromXML!Small(parseXml("<Small xmlns='urn:x'><n>1</n></Small>")));
    assertThrown(fromXML!Small(parseXml("<Small><n><x/></n></Small>")));
}

unittest {
    import std.exception : assertThrown;
    import uim.foundation.core.datatypes.identifiers.typed : StringId, LongId, UuidId, ULongId;
    import uim.foundation.xml.parser : parseXml;
    import uim.foundation.xml.serializer : serializeXml;
    struct Key {
        enum isIdentifierKey = true;
        string company;
        ushort year;
        string document;
    }
    alias DocumentId = TypedIdentifier!("Document",Key);
    @XmlObject("Record") struct Record {
        @XmlAsAttribute @XmlRequired StringId!"Material" material;
        @XmlRequired LongId!"Record" number;
        @XmlRequired ULongId!"Counter" counter;
        @XmlRequired UuidId!"Event" event;
        @XmlRequired DocumentId document;
    }
    auto r=Record(StringId!"Material".parse("000123"),LongId!"Record".fromValue(0),
        ULongId!"Counter".fromValue(ulong.max),
        UuidId!"Event".parse("12345678-1234-1234-1234-123456789abc"),
        DocumentId.fromValue(Key("1000",2026,"0004711")));
    auto wire=serializeXml(toXML(r));
    auto restored=fromXML!Record(parseXml(wire));
    assert(restored==r);
    auto invalid=r;
    invalid.material=StringId!"Material".init;
    assertThrown(toXML(invalid));
    assertThrown(toXML(r,2));
    @XmlObject("Doc") struct Doc { @XmlRequired DocumentId id; }
    assertThrown(fromXML!Doc(parseXml("<Doc><id><company>1000</company><year>2026</year></id></Doc>")));
    assertThrown(fromXML!Doc(parseXml("<Doc><id><company>1000</company><year>2026</year><document>1</document><extra/></id></Doc>")));
    assertThrown(fromXML!Doc(parseXml("<Doc><id><company>1000</company><company>2000</company><year>2026</year><document>1</document></id></Doc>")));
}

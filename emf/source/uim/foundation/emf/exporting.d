// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.emf.exporting;
import uim.foundation.emf.metadata : EntityMetadata,EntityField,validateMetadata;
import uim.foundation.emf.registry : ModelRegistry;
import uim.foundation.emf.relationships : RelationshipKind;
import uim.foundation.json : JSONValue,JSONType,serializeDocument;
import std.conv : to;
import std.algorithm : sort;
import std.array : appender;
import std.exception : enforce;

/// Export stable descriptor vocabulary. Compiler type strings are display-only.
JSONValue exportEntity(EntityMetadata model){
    validateMetadata(model);
    JSONValue[] fields;
    foreach(field;model.fields){
        JSONValue[string] f;
        f["name"]=JSONValue(field.name);
        f["externalName"]=JSONValue(field.externalName);
        f["typeName"]=JSONValue(field.typeName);
        f["kind"]=JSONValue(field.kind.to!string);
        f["identity"]=JSONValue(field.identity);
        f["required"]=JSONValue(field.required);
        f["readOnly"]=JSONValue(field.readOnly);
        if(field.labelKey.length)f["labelKey"]=JSONValue(field.labelKey);
        if(field.descriptionKey.length)f["descriptionKey"]=JSONValue(field.descriptionKey);
        if(field.identifierTag.length)f["identifierTag"]=JSONValue(field.identifierTag);
        if(field.identifierType.length)f["identifierType"]=JSONValue(field.identifierType);
        if(field.hasScale)f["scale"]=JSONValue(field.scale);
        if(field.unitSymbol.length)f["unit"]=JSONValue(field.unitSymbol);
        JSONValue[string] constraints;
        auto c=field.constraints;
        if(c.hasMinLength)constraints["minLength"]=JSONValue(c.minLength);
        if(c.hasMaxLength)constraints["maxLength"]=JSONValue(c.maxLength);
        if(c.hasMinimum)constraints["minimum"]=JSONValue(c.minimum);
        if(c.hasMaximum)constraints["maximum"]=JSONValue(c.maximum);
        if(c.nonNegative)constraints["nonNegative"]=JSONValue(true);
        f["constraints"]=JSONValue(constraints);
        auto rel=field.relationship;
        if(rel.kind!=RelationshipKind.none){
            JSONValue[string] relationship;
            relationship["kind"]=JSONValue(rel.kind.to!string);
            relationship["target"]=JSONValue(rel.target);
            relationship["identifierTag"]=JSONValue(rel.identifierTag);
            if(rel.identifierType.length)relationship["identifierType"]=JSONValue(rel.identifierType);
            relationship["multiple"]=JSONValue(rel.multiple);
            f["relationship"]=JSONValue(relationship);
        }
        fields~=JSONValue(f);
    }
    JSONValue[] identities;
    foreach(name;model.identityFields())identities~=JSONValue(name);
    JSONValue[string] result;
    result["name"]=JSONValue(model.name);
    result["typeName"]=JSONValue(model.typeName);
    result["identityFields"]=JSONValue(identities);
    result["fields"]=JSONValue(fields);
    return JSONValue(result);
}
/// Entities are sorted by model name; fields retain declaration order.
/// Strict by default: dangling or incompatible relationships reject export.
JSONValue exportModelRegistry(ModelRegistry registry,bool requireValidRelationships=true){
    enforce(registry !is null,"Model registry required");
    if(requireValidRelationships)
        enforce(registry.validateRelationships().isValid,"Invalid model relationships");
    JSONValue[] models;
    foreach(name;registry.names())models~=exportEntity(registry.get(name));
    JSONValue[string] result;
    result["format"]=JSONValue("uim.emf.model-catalog");
    result["schemaVersion"]=JSONValue("0.1");
    result["entities"]=JSONValue(models);
    return JSONValue(result);
}
/// Deterministic compact encoding of exported descriptors, not RFC 8785.
/// Sort all object keys; array ordering is significant.
string serializeModelCatalog(ModelRegistry registry,bool requireValidRelationships=true,size_t maxBytes=16_777_216){
    auto document=exportModelRegistry(registry,requireValidRelationships);
    auto output=appender!string();
    void put(string s){
        enforce(s.length<=maxBytes-output.data.length,"Model catalog output limit");
        output.put(s);
    }
    void emit(JSONValue value){
        if(value.type==JSONType.object){
            put("{");
            auto keys=value.object.keys;keys.sort;
            foreach(i,key;keys){
                if(i)put(",");
                put(serializeDocument(JSONValue(key)));put(":");emit(value.object[key]);
            }
            put("}");
        }else if(value.type==JSONType.array){
            put("[");
            foreach(i,item;value.array){if(i)put(",");emit(item);}
            put("]");
        }else put(serializeDocument(value));
    }
    emit(document);return output.data;
}
unittest{
    import uim.foundation.emf.attributes : Entity,Identity,Required,Label,ModelIgnore;
    import uim.foundation.emf.constraints : EntityMinLength,EntityMaximum,EntityNonNegative;
    import uim.foundation.emf.relationships : ManyToOne;
    import uim.foundation.types : Identifier,Decimal,Quantity,Piece;
    import uim.foundation.json : parseDocument,jsonEqual;
    import std.exception : assertThrown;
    @Entity("org.Unit") struct Unit { @Identity Identifier!"Unit" id; }
    @Entity("logistics.Material") struct Material{
        @Identity Identifier!"Material" id;
        @Required @EntityMinLength(2) @Label("material.name") string name;
        @EntityNonNegative Decimal price;
        @EntityMaximum(100) Quantity!Piece stock;
        @ManyToOne("org.Unit") Identifier!"Unit" unitId;
        @ModelIgnore string secret;
    }
    auto registry=new ModelRegistry();
    assert(registry.register!Material());
    assertThrown(exportModelRegistry(registry));
    assert(exportModelRegistry(registry,false)["entities"].array.length==1);
    assert(registry.register!Unit());
    auto doc=exportModelRegistry(registry);
    auto model=doc["entities"].array[0];
    assert(model["name"].str=="logistics.Material");
    auto fields=model["fields"].array;
    assert(fields.length==5);
    assert(jsonEqual(fields[1]["constraints"]["minLength"],JSONValue(2)));
    assert(fields[1]["constraints"]["minLength"].type==JSONType.uinteger);
    assert(jsonEqual(fields[2]["scale"],JSONValue(6)));
    assert(fields[2]["scale"].type==JSONType.uinteger);
    assert(fields[3]["unit"].str=="pc");
    assert(fields[3]["constraints"]["maximum"].integer==100);
    assert(fields[4]["relationship"]["target"].str=="org.Unit");
    auto second=new ModelRegistry();
    second.register!Unit();second.register!Material();
    assert(serializeModelCatalog(registry)==serializeModelCatalog(second));
    assert(jsonEqual(doc,parseDocument(serializeModelCatalog(registry))));
    assertThrown(serializeModelCatalog(registry,true,10));
}

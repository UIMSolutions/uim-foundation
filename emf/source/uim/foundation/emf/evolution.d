// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.emf.evolution;
import uim.foundation.emf.registry : ModelRegistry;
import uim.foundation.emf.exporting : serializeModelCatalog,exportEntity;
import uim.foundation.json : JSONValue,jsonEqual;
import std.digest.sha : sha256Of;
import std.digest : toHexString;
import std.exception : enforce;

/// SHA-256 of the versioned deterministic catalog bytes, including display metadata.
/// Not a signature or a cross-compiler compatibility guarantee.
string modelFingerprint(ModelRegistry registry,bool requireValidRelationships=true){
    return toHexString(sha256Of(serializeModelCatalog(registry,requireValidRelationships))).idup;
}
enum ModelChangeKind { entityAdded, entityRemoved, entityTypeChanged, fieldAdded, fieldRemoved, fieldChanged, fieldOrderChanged, identityChanged }
struct ModelChange {
    ModelChangeKind kind;
    string entityName;
    string fieldName;
    string propertyName;
    JSONValue previous;
    JSONValue current;
}
struct ModelDifference {
    ModelChange[] changes;
    bool hasChanges()const{return changes.length!=0;}
}
/// Compare declared model and field names, without guessing renames.
/// Report descriptor changes, not a backward compatibility verdict.
ModelDifference compareModels(ModelRegistry previous,ModelRegistry current,bool requireValidRelationships=true){
    enforce(previous !is null&&current !is null,"Both model registries required");
    if(requireValidRelationships)
        enforce(previous.validateRelationships().isValid&&current.validateRelationships().isValid,"Invalid model relationships");
    ModelDifference result;
    foreach(name;previous.names()){
        import uim.foundation.emf.metadata : EntityMetadata;
        EntityMetadata next;
        auto old=previous.get(name);
        auto before=exportEntity(old);
        if(!current.tryGet(name,next)){
            result.changes~=ModelChange(ModelChangeKind.entityRemoved,name,"","",before,JSONValue.init);
            continue;
        }
        auto after=exportEntity(next);
        if(!jsonEqual(before["typeName"],after["typeName"]))
            result.changes~=ModelChange(ModelChangeKind.entityTypeChanged,name,"","typeName",before["typeName"],after["typeName"]);
        if(!jsonEqual(before["identityFields"],after["identityFields"]))
            result.changes~=ModelChange(ModelChangeKind.identityChanged,name,"","identityFields",before["identityFields"],after["identityFields"]);
        JSONValue[string] oldFields,newFields;
        string[] oldOrder,newOrder;
        foreach(f;before["fields"].array){
            auto key=f["name"].str;oldFields[key]=f;oldOrder~=key;
        }
        foreach(f;after["fields"].array){
            auto key=f["name"].str;newFields[key]=f;newOrder~=key;
        }
        foreach(key;oldOrder){
            auto f=oldFields[key];
            auto n=key in newFields;
            if(n is null){
                result.changes~=ModelChange(ModelChangeKind.fieldRemoved,name,key,"",f,JSONValue.init);
                continue;
            }
            // All exported properties, including future descriptor additions.
            import std.algorithm : sort;
            bool[string] properties;
            foreach(k;f.object.keys)properties[k]=true;
            foreach(k;n.object.keys)properties[k]=true;
            auto keys=properties.keys;keys.sort;
            foreach(prop;keys){
                auto a=prop in f.object,b=prop in n.object;
                if(a is null||b is null||!jsonEqual(*a,*b))
                    result.changes~=ModelChange(ModelChangeKind.fieldChanged,name,key,prop,
                        a is null?JSONValue.init:*a,b is null?JSONValue.init:*b);
            }
        }
        foreach(key;newOrder)if((key in oldFields)is null)
            result.changes~=ModelChange(ModelChangeKind.fieldAdded,name,key,"",JSONValue.init,newFields[key]);
        string[] sharedOld,sharedNew;
        foreach(key;oldOrder)if((key in newFields)!is null)sharedOld~=key;
        foreach(key;newOrder)if((key in oldFields)!is null)sharedNew~=key;
        if(sharedOld!=sharedNew)
            result.changes~=ModelChange(ModelChangeKind.fieldOrderChanged,name,"","fields",JSONValue(sharedOld),JSONValue(sharedNew));
    }
    foreach(name;current.names()){
        import uim.foundation.emf.metadata : EntityMetadata;
        EntityMetadata ignored;
        if(!previous.tryGet(name,ignored))
            result.changes~=ModelChange(ModelChangeKind.entityAdded,name,"","",JSONValue.init,exportEntity(current.get(name)));
    }
    return result;
}
unittest{
    import uim.foundation.emf.attributes : Entity,Identity,Required;
    import uim.foundation.emf.constraints : EntityMinLength;
    import std.exception : assertThrown;
    @Entity("Material") struct Material{
        @Identity int id;
        @EntityMinLength(2) string name;
        int obsolete;
    }
    @Entity("Warehouse") struct Warehouse{ @Identity int id; }
    auto first=new ModelRegistry();
    first.register!Material();first.register!Warehouse();
    auto second=new ModelRegistry();
    second.register!Warehouse();second.register!Material();
    assert(modelFingerprint(first).length==64);
    assert(modelFingerprint(first)==modelFingerprint(second));
    assert(!compareModels(first,second).hasChanges);
    auto metadata=first.get("Material");
    metadata.fields[1].constraints.minLength=3;
    metadata.fields[1].required=true;
    metadata.fields=metadata.fields[0..2];
    auto added=metadata.fields[1];
    added.name="description";added.externalName="description";
    metadata.fields~=added;
    auto third=new ModelRegistry();third.register(metadata);
    auto diff=compareModels(first,third);
    assert(diff.hasChanges&&diff.changes.length==5);
    assert(diff.changes[0].kind==ModelChangeKind.fieldChanged);
    assert(diff.changes[0].propertyName=="constraints");
    assert(diff.changes[1].propertyName=="required");
    assert(diff.changes[2].kind==ModelChangeKind.fieldRemoved);
    assert(diff.changes[3].kind==ModelChangeKind.fieldAdded);
    assert(diff.changes[4].kind==ModelChangeKind.entityRemoved);
    assert(modelFingerprint(first)!=modelFingerprint(third));
    assert(compareModels(third,first).changes[$-1].kind==ModelChangeKind.entityAdded);
    assertThrown(compareModels(null,first));
}

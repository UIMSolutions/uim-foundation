// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.emf.registry;
import uim.foundation.emf.metadata : EntityMetadata, describeEntity, validateMetadata;
import std.exception : enforce;
import uim.foundation.emf.relationships : RelationshipKind;
import uim.foundation.emf.metadata : FieldKind;
import uim.foundation.errors : ValidationResult, ErrorInfo, ErrorCode, ErrorCategory;
import std.algorithm : sort;
/// Instance-owned registry. Copies field arrays on both ingress and egress.
/// Configure before publication or synchronize externally.
final class ModelRegistry {
    private EntityMetadata[string] models;
    private static EntityMetadata snapshot(EntityMetadata model){
        model.fields=model.fields.dup;return model;
    }
    bool register(EntityMetadata model){
        validateMetadata(model);
        if((model.name in models)!is null)return false;
        enforce(models.length<10000,"Model registry limit");
        models[model.name]=snapshot(model);return true;
    }
    bool register(T)(){return register(describeEntity!T());}
    bool tryGet(string name,ref EntityMetadata model){
        auto found=name in models;
        if(found is null)return false;
        model=snapshot(*found);return true;
    }
    EntityMetadata get(string name){
        EntityMetadata model;
        enforce(tryGet(name,model),"Unknown entity model");
        return model;
    }
    string[] names(){
        auto result=models.keys;result.sort;return result;
    }
    size_t count()const{return models.length;}
    /// Validate references after all models have been registered.
    /// No instance existence, graph cycle, or database checks.
    ValidationResult validateRelationships(){
        ValidationResult report;
        void problem(string path,string code,string message){
            report.add(path,ErrorInfo(ErrorCode(code),message,ErrorCategory.validation));
        }
        foreach(name;names()){
            auto model=models[name];
            foreach(field;model.fields){
                auto rel=field.relationship;
                if(rel.kind==RelationshipKind.none)continue;
                auto path=name~"."~field.name;
                auto target=rel.target in models;
                if(target is null){
                    problem(path,"emf.relationship.target","Relationship target not registered");
                    continue;
                }
                size_t count;
                bool compatible;
                foreach(id;target.fields)if(id.identity){
                    ++count;
                    compatible=id.kind==FieldKind.identifier&&id.identifierTag==rel.identifierTag&&id.identifierType==rel.identifierType;
                }
                if(count!=1||!compatible)
                    problem(path,"emf.relationship.identity","Target requires matching single typed identity");
            }
        }
        return report;
    }
}
unittest{
    import uim.foundation.emf.attributes : Entity, Identity;
    import std.exception : assertThrown;
    @Entity("example.Product") struct Product { @Identity int id; string name; }
    auto registry=new ModelRegistry();
    auto metadata=describeEntity!Product();
    assert(registry.register(metadata));
    metadata.fields[0].name="changed";
    assert(registry.get("example.Product").fields[0].name=="id");
    auto result=registry.get("example.Product");result.fields[0].name="changed";
    assert(registry.get("example.Product").fields[0].name=="id");
    assert(!registry.register!Product());
    assert(registry.names()==["example.Product"]&&registry.count==1);
    assertThrown(registry.get("missing"));
}

unittest{
    import uim.foundation.emf.attributes : Entity,Identity;
    import uim.foundation.emf.relationships : ManyToOne,OneToMany,ManyToMany,OneToOne,Composition,RelationshipKind;
    import uim.foundation.types : Identifier;
    @Entity("org.Unit") struct Unit{
        @Identity Identifier!"Unit" id;
        @ManyToOne("org.Unit") Identifier!"Unit" parentId;
        @OneToMany("org.Unit") Identifier!"Unit"[] childIds;
    }
    @Entity("org.Person") struct Person{
        @Identity Identifier!"Person" id;
        @ManyToOne("org.Unit") Identifier!"Unit" unitId;
        @OneToOne("org.Unit") Identifier!"Unit" primaryUnit;
        @ManyToMany("org.Unit") Identifier!"Unit"[] units;
        @Composition("org.Unit") Identifier!"Unit"[] parts;
    }
    auto registry=new ModelRegistry();
    assert(registry.register!Person());
    assert(registry.validateRelationships().issues().length==4);
    assert(registry.register!Unit());
    assert(registry.validateRelationships().isValid);
    auto info=registry.get("org.Unit");
    assert(info.fields[1].relationship.kind==RelationshipKind.manyToOne);
    assert(info.fields[2].relationship.multiple);
    @Entity("org.Bad") struct Bad{
        @Identity Identifier!"Bad" id;
        @ManyToOne("org.Unit") Identifier!"Wrong" unitId;
    }
    assert(registry.register!Bad());
    assert(registry.validateRelationships().issues().length==1);
}

unittest {
    import uim.foundation.emf.attributes : Entity,Identity;
    import uim.foundation.emf.relationships : ManyToOne,OneToMany;
    import uim.foundation.core.datatypes.identifiers.typed : StringId,LongId,TypedIdentifier;
    @Entity("erp.Material") struct Material { @Identity StringId!"Material" id; }
    @Entity("erp.Stock") struct Stock {
        @Identity LongId!"Stock" id;
        @ManyToOne("erp.Material") StringId!"Material" material;
        @OneToMany("erp.Material") StringId!"Material"[] alternatives;
    }
    @Entity("erp.BadStock") struct BadStock {
        @Identity LongId!"Stock" id;
        @ManyToOne("erp.Material") LongId!"Material" material;
    }
    auto registry=new ModelRegistry();
    assert(registry.register!Material());
    assert(registry.register!Stock());
    assert(registry.validateRelationships().isValid);
    assert(registry.register!BadStock());
    assert(registry.validateRelationships().issues().length==1);
}

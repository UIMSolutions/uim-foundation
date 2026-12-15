// SPDX-License-Identifier: Apache-2.0
module uim.foundation.emf.registry;
import uim.foundation.emf.metadata : EntityMetadata, describeEntity, validateMetadata;
import std.exception : enforce;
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

// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.emf.compatibility;
import uim.foundation.emf.evolution : ModelChange, ModelChangeKind, compareModels;
import uim.foundation.emf.registry : ModelRegistry;
import uim.foundation.json : JSONValue, JSONType;
import std.bigint : BigInt;

enum CompatibilityLevel { compatible, reviewRequired, breaking }
struct CompatibilityFinding {
    ModelChange change;
    CompatibilityLevel level;
    string reason;
}
struct CompatibilityReport {
    CompatibilityFinding[] findings;
    bool hasBreakingChanges()const{
        foreach(ref f;findings)if(f.level==CompatibilityLevel.breaking)return true;
        return false;
    }
    bool requiresReview()const{
        foreach(ref f;findings)if(f.level==CompatibilityLevel.reviewRequired)return true;
        return false;
    }
    /// Only descriptor policy; not proof of wire or database compatibility.
    bool isBackwardCompatible()const{return !hasBreakingChanges&&!requiresReview;}
}
private BigInt exactInteger(JSONValue value){
    if(value.type==JSONType.integer)return BigInt(value.integer);
    return BigInt(value.uinteger);
}
private bool integral(JSONValue v){
    return v.type==JSONType.integer||v.type==JSONType.uinteger;
}
private bool truth(JSONValue v){return v.type==JSONType.true_;}
/// Distinguish effective lower numeric bound from a redundant nonNegative flag.
private bool numericMinimum(JSONValue obj,ref BigInt result){
    bool present;
    auto bound="minimum" in obj.object;
    if(bound !is null){result=exactInteger(*bound);present=true;}
    auto flag="nonNegative" in obj.object;
    if(flag !is null&&truth(*flag)){
        if(!present||result<0)result=0;
        present=true;
    }
    return present;
}
private CompatibilityLevel constraintLevel(JSONValue before,JSONValue after){
    if(before.type!=JSONType.object||after.type!=JSONType.object)
        return CompatibilityLevel.reviewRequired;
    // Reject unknown future constraints rather than silently accepting them.
    foreach(obj;[before,after]){
        foreach(key,v;obj.object){
            switch(key){
                case "minLength":case "maxLength":case "minimum":case "maximum":
                    if(!integral(v))return CompatibilityLevel.reviewRequired;
                    break;
                case "nonNegative":
                    if(v.type!=JSONType.true_&&v.type!=JSONType.false_)return CompatibilityLevel.reviewRequired;
                    break;
                default:return CompatibilityLevel.reviewRequired;
            }
        }
    }
    BigInt oldMin,newMin;
    bool had=numericMinimum(before,oldMin),has=numericMinimum(after,newMin);
    if(has&&(!had||newMin>oldMin))return CompatibilityLevel.breaking;
    foreach(key;["minLength","maxLength","maximum"]){
        auto a=key in before.object,b=key in after.object;
        if(b is null)continue;
        if(a is null){
            if(key=="minLength"&&exactInteger(*b)==0)continue;
            return CompatibilityLevel.breaking;
        }
        auto x=exactInteger(*a),y=exactInteger(*b);
        if(key=="minLength"?y>x:y<x)return CompatibilityLevel.breaking;
    }
    return CompatibilityLevel.compatible;
}
private CompatibilityFinding classify(ModelChange change){
    alias L=CompatibilityLevel;
    alias K=ModelChangeKind;
    CompatibilityFinding result=CompatibilityFinding(change,L.reviewRequired,"Manual review required");
    void assign(L level,string reason){result.level=level;result.reason=reason;}
    final switch(change.kind){
        case K.entityAdded:assign(L.compatible,"Additional entity");break;
        case K.entityRemoved:assign(L.breaking,"Entity removed");break;
        case K.entityTypeChanged:assign(L.reviewRequired,"Compiler display type changed");break;
        case K.identityChanged:assign(L.breaking,"Identity contract changed");break;
        case K.fieldRemoved:assign(L.breaking,"Field removed");break;
        case K.fieldOrderChanged:assign(L.reviewRequired,"Field order may affect positional consumers");break;
        case K.fieldAdded:
            if(truth(change.current["required"])||truth(change.current["identity"]))
                assign(L.breaking,"New required or identity field");
            else assign(L.reviewRequired,"Optional field may affect strict consumers");
            break;
        case K.fieldChanged:
            switch(change.propertyName){
                case "labelKey":case "descriptionKey":
                    assign(L.compatible,"Presentation metadata changed");break;
                case "required":case "readOnly":
                    if(truth(change.current))assign(L.breaking,"Field restriction strengthened");
                    else assign(L.compatible,"Field restriction relaxed");
                    break;
                case "constraints":
                    auto level=constraintLevel(change.previous,change.current);
                    assign(level,level==L.breaking?"Constraint tightened":level==L.compatible?"Constraint unchanged or relaxed":"Unknown constraint semantics");
                    break;
                case "externalName":case "identity":case "kind":case "identifierTag":case "identifierType":case "scale":case "unit":case "relationship":
                    assign(L.breaking,"Structural field contract changed");break;
                case "typeName":
                    assign(L.reviewRequired,"Compiler display type changed; type compatibility unproven");break;
                default:break;
            }
            break;
    }
    return result;
}
/// Conservative policy on exported descriptors, not a full migration engine.
CompatibilityReport analyzeCompatibility(ModelRegistry previous,ModelRegistry current,bool requireValidRelationships=true){
    CompatibilityReport report;
    auto diff=compareModels(previous,current,requireValidRelationships);
    foreach(change;diff.changes)report.findings~=classify(change);
    return report;
}
unittest{
    import uim.foundation.emf.attributes : Entity,Identity;
    import uim.foundation.emf.constraints : EntityMinLength,EntityMinimum,EntityNonNegative;
    @Entity("Material") struct Material{
        @Identity int id;
        @EntityMinLength(2) string name;
        @EntityMinimum(-10) @EntityNonNegative int stock;
    }
    auto previous=new ModelRegistry();previous.register!Material();
    auto same=analyzeCompatibility(previous,previous);
    assert(same.isBackwardCompatible&&same.findings.length==0);
    auto m=previous.get("Material");
    m.fields[1].constraints.minLength=3;
    auto next=new ModelRegistry();next.register(m);
    auto report=analyzeCompatibility(previous,next);
    assert(report.hasBreakingChanges&&!report.isBackwardCompatible);
    assert(report.findings[0].reason=="Constraint tightened");
    assert(analyzeCompatibility(next,previous).isBackwardCompatible);
    m=previous.get("Material");
    m.fields[2].constraints.minimum=0; // redundant with nonNegative
    auto equivalent=new ModelRegistry();equivalent.register(m);
    assert(analyzeCompatibility(previous,equivalent).isBackwardCompatible);
    m=previous.get("Material");
    auto extra=m.fields[1];extra.name="description";extra.externalName="description";
    m.fields~=extra;
    auto optional=new ModelRegistry();optional.register(m);
    report=analyzeCompatibility(previous,optional);
    assert(report.requiresReview&&!report.hasBreakingChanges&&!report.isBackwardCompatible);
    m.fields[$-1].required=true;
    auto required=new ModelRegistry();required.register(m);
    assert(analyzeCompatibility(previous,required).hasBreakingChanges);
    m=previous.get("Material");m.fields[1].labelKey="material.name";
    auto labels=new ModelRegistry();labels.register(m);
    assert(analyzeCompatibility(previous,labels).isBackwardCompatible);
    m=previous.get("Material");m.fields[1].externalName="title";
    auto renamed=new ModelRegistry();renamed.register(m);
    assert(analyzeCompatibility(previous,renamed).hasBreakingChanges);
}

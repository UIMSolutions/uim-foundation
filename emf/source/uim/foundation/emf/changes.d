// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.emf.changes;

import uim.foundation.emf.attributes : Identity, ReadOnly, ModelIgnore;
import uim.foundation.emf.metadata : describeEntity;
import uim.foundation.reflection : fieldNames, hasUDA;
import uim.foundation.types : Identifier, FixedDecimal, Quantity;
import uim.foundation.core.datatypes.identifiers.typed : TypedIdentifier;
import std.traits : isIntegral, isFloatingPoint, isDynamicArray, isStaticArray, isAssociativeArray, isInstanceOf;
import std.exception : enforce;

/// Change tracking deliberately supports a bounded set of value types.
/// No generic class/pointer copying or arbitrary struct memory comparison.
private enum supported(T) = is(T == string) || is(T == bool) ||
    is(T == enum) || isIntegral!T || isFloatingPoint!T ||
    isInstanceOf!(Identifier,T) || isInstanceOf!(TypedIdentifier,T) || isInstanceOf!(FixedDecimal,T) ||
    isInstanceOf!(Quantity,T);

private T copyValue(T)(T value,size_t depth){
    enforce(depth>0,"Snapshot depth limit");
    static if(supported!T)return value;
    else static if(isDynamicArray!T){
        T result;
        result.length=value.length;
        foreach(i,item;value)result[i]=copyValue(item,depth-1);
        return result;
    }else static if(isStaticArray!T){
        T result;
        foreach(i,item;value)result[i]=copyValue(item,depth-1);
        return result;
    }else static if(isAssociativeArray!T){
        static assert(is(typeof(T.init.keys[0])==string),"Snapshot map requires string keys");
        T result;
        foreach(key,item;value)result[key]=copyValue(item,depth-1);
        return result;
    }else static assert(false,"Unsupported tracked field type: "~T.stringof);
}

private bool equalValue(T)(T a,T b,size_t depth){
    enforce(depth>0,"Comparison depth limit");
    static if(isInstanceOf!(Identifier,T)){
        if(a.isAssigned!=b.isAssigned)return false;
        return !a.isAssigned||a.toString()==b.toString();
    }else static if(isInstanceOf!(FixedDecimal,T))return a.raw==b.raw;
    else static if(isInstanceOf!(Quantity,T))return a.value.raw==b.value.raw;
    else static if(is(T==string))return a==b;
    else static if(isFloatingPoint!T){
        import std.math : isNaN;
        return a==b||(isNaN(a)&&isNaN(b));
    }else static if(supported!T)return a==b;
    else static if(isDynamicArray!T||isStaticArray!T){
        if(a.length!=b.length)return false;
        foreach(i,item;a)if(!equalValue(item,b[i],depth-1))return false;
        return true;
    }else static if(isAssociativeArray!T){
        if(a.length!=b.length)return false;
        foreach(key,item;a){
            auto found=key in b;
            if(found is null||!equalValue(item,*found,depth-1))return false;
        }
        return true;
    }else static assert(false,"Unsupported tracked field type: "~T.stringof);
}

/// Snapshot only modeled fields. Ignored and private fields retain T.init.
T snapshotEntity(T)(T value,size_t maxDepth=64) if(is(T==struct)){
    describeEntity!T();
    T result;
    static foreach(name;fieldNames!T) {{
        alias member=__traits(getMember,T,name);
        static if(__traits(getProtection,member)=="public"&&!hasUDA!(member,ModelIgnore)){
            __traits(getMember,result,name)=copyValue(__traits(getMember,value,name),maxDepth);
        }
    }}
    return result;
}

enum EntityState { uninitialized, unchanged, modified, added, deleted }
struct FieldChange {
    string fieldName;
    bool identity;
    bool readOnly;
}
/// Changes hold isolated typed snapshots, not lossy strings or serialized DTOs.
struct ChangeSet(T) if(is(T==struct)){
    private T before_,after_;
    private FieldChange[] fields_;
    private EntityState state_;
    private size_t depth_=64;
    EntityState state()const{return state_;}
    bool hasChanges()const{return state_==EntityState.modified||state_==EntityState.added||state_==EntityState.deleted;}
    FieldChange[] fields()const{return fields_.dup;}
    T original(){
        enforce(state_!=EntityState.uninitialized&&state_!=EntityState.added,"No original snapshot");
        return snapshotEntity(before_,depth_);
    }
    T current(){
        enforce(state_!=EntityState.uninitialized&&state_!=EntityState.deleted,"No current snapshot");
        return snapshotEntity(after_,depth_);
    }
    /// Compile-time field selection preserves the exact D type.
    auto oldValue(string name)(){
        static assert(__traits(hasMember,T,name),"Unknown entity field");
        alias member=__traits(getMember,T,name);
        static assert(__traits(getProtection,member)=="public"&&!hasUDA!(member,ModelIgnore),"Field is not tracked");
        auto value=original();
        return copyValue(__traits(getMember,value,name),depth_);
    }
    auto newValue(string name)(){
        static assert(__traits(hasMember,T,name),"Unknown entity field");
        alias member=__traits(getMember,T,name);
        static assert(__traits(getProtection,member)=="public"&&!hasUDA!(member,ModelIgnore),"Field is not tracked");
        auto value=current();
        return copyValue(__traits(getMember,value,name),depth_);
    }
}

private FieldChange[] changedFields(T)(T before,T after,size_t depth,bool all=false){
    FieldChange[] result;
    static foreach(name;fieldNames!T) {{
        alias member=__traits(getMember,T,name);
        static if(__traits(getProtection,member)=="public"&&!hasUDA!(member,ModelIgnore)){
            if(all||!equalValue(__traits(getMember,before,name),__traits(getMember,after,name),depth))
                result~=FieldChange(name,hasUDA!(member,Identity),hasUDA!(member,Identity)||hasUDA!(member,ReadOnly));
        }
    }}
    return result;
}

/// Explicit lifecycle; accepting changes advances the baseline only on request.
struct ChangeTracker(T) if(is(T==struct)){
    private T baseline;
    private EntityState state_;
    private size_t depth_=64;
    this(T value,size_t maxDepth=64){
        baseline=snapshotEntity(value,maxDepth);
        depth_=maxDepth;
        state_=EntityState.unchanged;
    }
    static ChangeTracker added(T value,size_t maxDepth=64){
        auto result=ChangeTracker(value,maxDepth);
        result.state_=EntityState.added;
        return result;
    }
    ChangeSet!T detectChanges(T value){
        enforce(state_==EntityState.unchanged||state_==EntityState.added,"Tracker has no active baseline");
        ChangeSet!T result;
        result.depth_=depth_;
        result.after_=snapshotEntity(value,depth_);
        if(state_==EntityState.added){
            result.state_=EntityState.added;
            result.fields_=changedFields(result.after_,result.after_,depth_,true);
        }else{
            result.before_=snapshotEntity(baseline,depth_);
            result.fields_=changedFields(result.before_,result.after_,depth_);
            result.state_=result.fields_.length?EntityState.modified:EntityState.unchanged;
        }
        return result;
    }
    ChangeSet!T detectDeletion(){
        enforce(state_==EntityState.unchanged,"Deletion requires an existing entity baseline");
        ChangeSet!T result;
        result.depth_=depth_;
        result.before_=snapshotEntity(baseline,depth_);
        result.state_=EntityState.deleted;
        result.fields_=changedFields(result.before_,result.before_,depth_,true);
        return result;
    }
    void acceptChanges(T value){
        enforce(state_==EntityState.unchanged||state_==EntityState.added,"Tracker has no active baseline");
        auto next=snapshotEntity(value,depth_);
        baseline=next;state_=EntityState.unchanged;
    }
    void acceptDeletion(){
        enforce(state_==EntityState.unchanged,"Deletion requires an existing entity baseline");
        baseline=T.init;state_=EntityState.deleted;
    }
}

unittest{
    import uim.foundation.emf.attributes : Entity;
    import uim.foundation.types : Decimal, Piece;
    import std.exception : assertThrown;
    @Entity("Material") struct Material{
        @Identity Identifier!"Material" id;
        string name;
        Decimal price;
        Quantity!Piece stock;
        string[] labels;
        int[][string] nested;
        @ReadOnly int revision;
        @ModelIgnore string secret;
    }
    Material m;
    m.id=Identifier!"Material".generate();
    m.name="Old";m.price=Decimal.parse("1.25");
    m.labels=["a","b"];m.nested=["a":[1,2]];m.secret="ignored";
    auto tracker=ChangeTracker!Material(m);
    assert(!tracker.detectChanges(m).hasChanges);
    m.name="New";m.price=Decimal.parse("1.26");m.labels[0]="changed";
    m.nested["a"][0]=9;m.revision=1;
    auto changes=tracker.detectChanges(m);
    assert(changes.state==EntityState.modified&&changes.fields.length==5);
    assert(changes.oldValue!"name"()=="Old");
    assert(changes.newValue!"price"().raw==1_260_000);
    assert(changes.original().labels==["a","b"]);
    assert(changes.original().nested["a"]==[1,2]);
    assert(changes.original().secret is null);
    auto copy=changes.original();copy.labels[0]="tampered";
    assert(changes.original().labels[0]=="a");
    m.labels[0]="later";
    assert(changes.current().labels[0]=="changed");
    tracker.acceptChanges(m);
    assert(!tracker.detectChanges(m).hasChanges);
    auto deletion=tracker.detectDeletion();
    assert(deletion.state==EntityState.deleted);
    assertThrown(deletion.current());
    tracker.acceptDeletion();
    assertThrown(tracker.detectChanges(m));
    auto insertion=ChangeTracker!Material.added(m).detectChanges(m);
    assert(insertion.state==EntityState.added&&insertion.fields.length==7);
    assertThrown(insertion.original());
}

unittest {
    import uim.foundation.emf.attributes : Entity;
    import uim.foundation.core.datatypes.identifiers.typed : TypedIdentifier;
    struct Key { enum isIdentifierKey=true; string company; ushort year; }
    alias DocumentId=TypedIdentifier!("Document",Key);
    @Entity("erp.Document") struct Document { @Identity DocumentId id; string text; }
    auto d=Document(DocumentId.fromValue(Key("1000",2026)),"old");
    auto tracker=ChangeTracker!Document(d);
    assert(!tracker.detectChanges(d).hasChanges);
    d.id=DocumentId.fromValue(Key("2000",2026));
    auto changes=tracker.detectChanges(d);
    assert(changes.fields.length==1 && changes.fields[0].identity);
    assert(changes.oldValue!"id"().value.company=="1000");
}

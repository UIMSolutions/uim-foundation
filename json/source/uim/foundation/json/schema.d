// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.json.schema;
import std.json : JSONValue, JSONType;
import std.exception : enforce;
import std.conv : to;
import std.utf : validate;
import std.math : isFinite, trunc;
import std.algorithm : canFind;
import std.string : replace;
import uim.foundation.errors : ValidationResult, ErrorInfo, ErrorCode, ErrorCategory;
import uim.foundation.json.patch : jsonEqual;
import uim.foundation.json.value : tryMember, requireString;

private bool isNumber(JSONValue v) {
    return v.type==JSONType.integer || v.type==JSONType.uinteger ||
        (v.type==JSONType.float_ && isFinite(v.floating));
}
private double number(JSONValue v) {
    enforce(isNumber(v),"Expected finite schema number");
    if(v.type==JSONType.integer)return cast(double)v.integer;
    if(v.type==JSONType.uinteger)return cast(double)v.uinteger;
    return v.floating;
}
private bool matchesType(JSONValue v,string name) {
    switch(name) {
        case "null":return v.type==JSONType.null_;
        case "boolean":return v.type==JSONType.true_||v.type==JSONType.false_;
        case "string":return v.type==JSONType.string;
        case "object":return v.type==JSONType.object;
        case "array":return v.type==JSONType.array;
        case "number":return isNumber(v);
        case "integer":return isNumber(v)&&(v.type!=JSONType.float_||trunc(v.floating)==v.floating);
        default:throw new Exception("Unsupported schema type");
    }
}
private size_t countLimit(JSONValue v) {
    if(v.type==JSONType.integer)return v.integer.to!size_t;
    if(v.type==JSONType.uinteger)return v.uinteger.to!size_t;
    throw new Exception("Expected nonnegative integer constraint");
}
private string childPath(string path,string key) {
    return path~"/"~key.replace("~","~0").replace("/","~1");
}
private void issue(ref ValidationResult report,string path,string keyword,size_t maxIssues) {
    enforce(report.issues().length<maxIssues,"Validation issue budget exceeded");
    report.add(path,ErrorInfo(ErrorCode("json.schema."~keyword),
        "JSON value violates "~keyword,ErrorCategory.validation));
}
private enum supported = ["type","required","properties","additionalProperties","items",
    "minLength","maxLength","minItems","maxItems","minProperties","maxProperties",
    "minimum","maximum","enum","const","title","description","$comment"];
/// Reject unknown or malformed schema keywords before instance validation.
private void checkSchema(JSONValue schema,size_t depth) {
    if(schema.type==JSONType.true_||schema.type==JSONType.false_)return;
    enforce(depth>0&&schema.type==JSONType.object,"Invalid schema or schema depth exceeded");
    foreach(key,v;schema.object) {
        enforce(supported.canFind(key),"Unsupported schema keyword: "~key);
        switch(key) {
            case "type": matchesType(JSONValue.init,requireString(v)); break;
            case "required":
                enforce(v.type==JSONType.array,"required must be an array");
                bool[string] seen;
                foreach(item;v.array) {
                    auto name=requireString(item);
                    enforce((name in seen) is null,"Duplicate required property");
                    seen[name]=true;
                }
                break;
            case "properties":
                enforce(v.type==JSONType.object,"properties must be an object");
                foreach(sub;v.object)checkSchema(sub,depth-1);
                break;
            case "additionalProperties":case "items":checkSchema(v,depth-1);break;
            case "minLength":case "maxLength":case "minItems":case "maxItems":
            case "minProperties":case "maxProperties":countLimit(v);break;
            case "minimum":case "maximum":number(v);break;
            case "enum":enforce(v.type==JSONType.array&&v.array.length>0,"enum must be a nonempty array");break;
            case "title":case "description":case "$comment":requireString(v);break;
            default:break;
        }
    }
}
private void checkValue(JSONValue value,JSONValue schema,string path,size_t depth,ref ValidationResult report,size_t maxIssues) {
    if(schema.type==JSONType.true_)return;
    if(schema.type==JSONType.false_) { issue(report,path,"falseSchema",maxIssues);return; }
    enforce(depth>0,"Validation depth exceeded");
    JSONValue rule;
    if(tryMember(schema,"type",rule)&&!matchesType(value,rule.str))issue(report,path,"type",maxIssues);
    if(tryMember(schema,"const",rule)&&!jsonEqual(value,rule))issue(report,path,"const",maxIssues);
    if(tryMember(schema,"enum",rule)) {
        bool found;
        foreach(candidate;rule.array)if(jsonEqual(value,candidate)){found=true;break;}
        if(!found)issue(report,path,"enum",maxIssues);
    }
    if(value.type==JSONType.string) {
        validate(value.str);
        size_t length;
        foreach(dchar cp; value.str) ++length;
        if(tryMember(schema,"minLength",rule)&&length<countLimit(rule))issue(report,path,"minLength",maxIssues);
        if(tryMember(schema,"maxLength",rule)&&length>countLimit(rule))issue(report,path,"maxLength",maxIssues);
    }
    if(isNumber(value)) {
        // Deliberately reject unsafe integer magnitudes for floating comparisons.
        if(tryMember(schema,"minimum",rule)&&compareNumbers(value,rule)<0)issue(report,path,"minimum",maxIssues);
        if(tryMember(schema,"maximum",rule)&&compareNumbers(value,rule)>0)issue(report,path,"maximum",maxIssues);
    }
    if(value.type==JSONType.array) {
        auto length=value.array.length;
        if(tryMember(schema,"minItems",rule)&&length<countLimit(rule))issue(report,path,"minItems",maxIssues);
        if(tryMember(schema,"maxItems",rule)&&length>countLimit(rule))issue(report,path,"maxItems",maxIssues);
        if(tryMember(schema,"items",rule))
            foreach(i,item;value.array)checkValue(item,rule,childPath(path,i.to!string),depth-1,report,maxIssues);
    }
    if(value.type==JSONType.object) {
        auto length=value.object.length;
        if(tryMember(schema,"minProperties",rule)&&length<countLimit(rule))issue(report,path,"minProperties",maxIssues);
        if(tryMember(schema,"maxProperties",rule)&&length>countLimit(rule))issue(report,path,"maxProperties",maxIssues);
        if(tryMember(schema,"required",rule))
            foreach(name;rule.array)if((name.str in value.object) is null)issue(report,childPath(path,name.str),"required",maxIssues);
        JSONValue properties, additional;
        bool hasProperties=tryMember(schema,"properties",properties);
        bool hasAdditional=tryMember(schema,"additionalProperties",additional);
        foreach(key,item;value.object) {
            JSONValue child;
            if(hasProperties&&tryMember(properties,key,child))
                checkValue(item,child,childPath(path,key),depth-1,report,maxIssues);
            else if(hasAdditional)checkValue(item,additional,childPath(path,key),depth-1,report,maxIssues);
        }
    }
    enforce(report.issues().length<=maxIssues,"Validation issue budget exceeded");
}
private int compareNumbers(JSONValue a,JSONValue b) {
    // Limit this subset to exact binary64 integer range for numeric bounds.
    // Large numeric bounds/instances fail explicitly rather than compare silently rounded values.
    foreach(v;[a,b]) {
        if(v.type==JSONType.integer)
            enforce(v.integer>=-9007199254740991L&&v.integer<=9007199254740991L,"Integer exceeds schema comparison range");
        if(v.type==JSONType.uinteger)
            enforce(v.uinteger<=9007199254740991UL,"Integer exceeds schema comparison range");
    }
    auto x=number(a),y=number(b);
    return x<y?-1:x>y?1:0;
}
/// Supported JSON Schema subset. Invalid/unsupported schemas or resource limit
/// failures throw rather than reporting an instance as valid.
ValidationResult validateSchema(JSONValue instance,JSONValue schema,size_t maxDepth=64,size_t maxIssues=256) {
    enforce(maxIssues>0,"Positive issue limit required");
    checkSchema(schema,maxDepth);
    ValidationResult report;
    checkValue(instance,schema,"",maxDepth,report,maxIssues);
    return report;
}
unittest {
    import std.json : parseJSON;
    import std.exception : assertThrown;
    auto schema=parseJSON(`{"type":"object","required":["name","stock"],"additionalProperties":false,
        "properties":{"name":{"type":"string","minLength":2},"stock":{"type":"integer","minimum":0},
        "tags":{"type":"array","maxItems":2,"items":{"type":"string"}}}}`);
    auto good=parseJSON(`{"name":"Äö","stock":2,"tags":["a"]}`);
    assert(validateSchema(good,schema).isValid);
    auto bad=parseJSON(`{"name":"x","stock":-1,"tags":[1],"extra":true}`);
    auto report=validateSchema(bad,schema);
    assert(!report.isValid && report.issues().length==4);
    assert(!validateSchema(parseJSON("{}"),schema).isValid);
    assert(!validateSchema(JSONValue(1),JSONValue(false)).isValid);
    assert(validateSchema(JSONValue(1),parseJSON(`{"const":1.0}`)).isValid);
    assertThrown(validateSchema(good,parseJSON(`{"$ref":"x"}`)));
    assertThrown(validateSchema(good,parseJSON(`{"minLength":-1}`)));
    assertThrown(validateSchema(bad,schema,64,1));
}

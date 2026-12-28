// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.yaml.parser;
import uim.foundation.json : JSONValue, JSONType, parseDocument;
import std.exception : enforce;
import std.string : splitLines, strip, startsWith, indexOf;
import std.utf : validate;
import std.algorithm : canFind;

struct YamlLimits {
    size_t maxBytes=1_048_576;
    size_t maxDepth=64;
    size_t maxNodes=10000;
}
private struct Line { size_t indent; string text; }
private bool space(char c){return c==' '||c=='\t';}
private string stripComment(string text){
    bool quoted, escaped;
    foreach(i,c;text){
        if(quoted){
            if(escaped)escaped=false;
            else if(c=='\\')escaped=true;
            else if(c=='"')quoted=false;
        }else if(c=='"')quoted=true;
        else if(c=='#'&&(i==0||space(text[i-1])))return text[0..i].strip;
    }
    enforce(!quoted,"Unclosed quoted YAML string");
    return text.strip;
}
private bool bare(string s){
    if(s.length==0)return false;
    foreach(c;s)if(!(c>='a'&&c<='z'||c>='A'&&c<='Z'||c>='0'&&c<='9'||c=='_'||c=='-'||c=='.'||c=='/'||c==' '))return false;
    return true;
}
private bool numericLike(string s){
    if(s.length==0)return false;
    auto c=s[0];
    return c>='0'&&c<='9'||c=='-'||c=='+'||c=='.';
}
private JSONValue scalar(string s){
    enforce(s.length>0,"Missing YAML scalar");
    if(s[0]=='"'){
        auto v=parseDocument(s);
        enforce(v.type==JSONType.string,"Expected quoted string");
        return v;
    }
    if(s=="[]")return JSONValue(cast(JSONValue[])[]);
    if(s=="{}"){JSONValue[string] empty;return JSONValue(empty);}
    if(s=="null"||s=="true"||s=="false"||numericLike(s)){
        auto v=parseDocument(s);
        enforce(v.type!=JSONType.array&&v.type!=JSONType.object,"Expected scalar");
        return v;
    }
    enforce(bare(s),"Unsupported YAML scalar; use a JSON double-quoted string");
    // Disallow ambiguous YAML 1.1 and alternate null/boolean spellings.
    import std.string : toLower;
    auto lower=s.toLower;
    enforce(!["yes","no","on","off","y","n","null","true","false"].canFind(lower),
        "Ambiguous YAML scalar; quote it");
    return JSONValue(s);
}
private ptrdiff_t separator(string text){
    bool quoted,escaped;
    foreach(i,c;text){
        if(quoted){
            if(escaped)escaped=false;
            else if(c=='\\')escaped=true;
            else if(c=='"')quoted=false;
        }else if(c=='"')quoted=true;
        else if(c==':'&&(i+1==text.length||text[i+1]==' '))return cast(ptrdiff_t)i;
    }
    return -1;
}
private string keyName(string raw){
    auto s=raw.strip;
    if(s.length&&s[0]=='"')return scalar(s).str;
    enforce(bare(s)&&!numericLike(s),"Unsupported YAML key; quote it");
    // This profile defines all mapping keys as strings; scalar resolution
    // applies only to values. Ambiguous keys are quoted on serialization.
    return s;
}
private bool sequenceLine(string s){return s=="-"||s.startsWith("- ");}
private struct Reader {
    Line[] lines;
    size_t pos,nodes;
    YamlLimits limits;
    void count(){enforce(nodes<limits.maxNodes,"YAML node limit");++nodes;}
    JSONValue block(size_t indent,size_t depth){
        enforce(depth>0&&pos<lines.length&&lines[pos].indent==indent,"Invalid YAML indentation or depth");
        count();
        bool seq=sequenceLine(lines[pos].text);
        JSONValue[] array;
        JSONValue[string] object;
        while(pos<lines.length&&lines[pos].indent==indent){
            auto line=lines[pos++].text;
            enforce(sequenceLine(line)==seq,"Mixed YAML container types");
            string key, tail;
            if(seq)tail=line[1..$].strip;
            else{
                auto colon=separator(line);
                enforce(colon>=0,"Expected YAML mapping entry");
                key=keyName(line[0..colon]);
                enforce((key in object)is null,"Duplicate YAML key");
                tail=line[colon+1..$].strip;
            }
            JSONValue value;
            if(tail.length==0){
                enforce(pos<lines.length&&lines[pos].indent>indent,"Missing nested YAML value");
                value=block(lines[pos].indent,depth-1);
            }else{
                count();value=scalar(tail);
                if(value.type==JSONType.array||value.type==JSONType.object)
                    enforce(depth>1,"YAML depth limit");
                enforce(pos==lines.length||lines[pos].indent<=indent,"Unexpected nested YAML content");
            }
            if(seq)array~=value;else object[key]=value;
        }
        return seq?JSONValue(array):JSONValue(object);
    }
}
/// Single-document YAML configuration subset. No tags, anchors, aliases,
/// merge keys, multiline scalars, arbitrary flow collections or implicit dates.
JSONValue parseYaml(string source,YamlLimits limits=YamlLimits.init){
    enforce(source.length<=limits.maxBytes,"YAML byte limit");
    validate(source);
    foreach(dchar c;source)enforce(c==9||c==10||c==13||c>=32,"Invalid YAML character");
    Reader reader;reader.limits=limits;
    foreach(raw;source.splitLines){
        size_t indent;
        while(indent<raw.length&&raw[indent]==' ')++indent;
        enforce(indent==raw.length||raw[indent]!='\t',"Tab indentation unsupported");
        auto text=stripComment(raw[indent..$]);
        if(text.length){
            // Normalize compact sequence mappings into an explicit nested
            // mapping line. Preserve actual indentation after the dash.
            if(text.startsWith("- ")&&separator(text[2..$])>=0){
                size_t offset=1;
                while(offset<text.length&&text[offset]==' ')++offset;
                reader.lines~=Line(indent,"-");
                reader.lines~=Line(indent+offset,text[offset..$]);
            }else reader.lines~=Line(indent,text);
        }
    }
    enforce(reader.lines.length>0&&reader.lines[0].indent==0,"Expected root YAML value");
    if(reader.lines.length==1&&!sequenceLine(reader.lines[0].text)&&separator(reader.lines[0].text)<0){
        reader.count();
        auto value=scalar(reader.lines[0].text);
        if(value.type==JSONType.array||value.type==JSONType.object)enforce(limits.maxDepth>0,"YAML depth limit");
        return value;
    }
    auto result=reader.block(0,limits.maxDepth);
    enforce(reader.pos==reader.lines.length,"Invalid YAML indentation");
    return result;
}
unittest{
    import std.exception : assertThrown;
    auto doc=parseYaml("name: Neko\nreplicas: 2\nservices:\n  - api\n  - worker\noptions:\n  enabled: true\n  label: \"a # b\" # comment\n");
    assert(doc["name"].str=="Neko"&&doc["replicas"].integer==2);
    assert(doc["services"].array[1].str=="worker");
    assert(doc["options"]["enabled"].type==JSONType.true_);
    assert(doc["options"]["label"].str=="a # b");
    auto compact=parseYaml("services:\n  - name: api\n    port: 8080\n  - name: worker\n    port: 8081");
    assert(compact["services"].array[0]["name"].str=="api");
    assert(compact["services"].array[1]["port"].integer==8081);
    assertThrown(parseYaml("services:\n  - name: api\n   port: 8080"));
    assertThrown(parseYaml("x: 1\nx: 2"));
    assertThrown(parseYaml("x: &anchor 1"));
    assertThrown(parseYaml("x: *anchor"));
    assertThrown(parseYaml("x: !!str 1"));
    assertThrown(parseYaml("x: |\n  text"));
    assertThrown(parseYaml("x: yes"));
    assert(parseYaml("y: 2")["y"].integer==2);
    assert(parseYaml("on: true")["on"].type==JSONType.true_);
    assertThrown(parseYaml("x:\n\tbad: 1"));
    assertThrown(parseYaml("x: 1\n  y: 2"));
    assertThrown(parseYaml("x:\n  y: 1",YamlLimits(100,1,100)));
}

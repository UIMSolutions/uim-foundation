// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.xml.parser;
import uim.foundation.xml.model;
import std.exception : enforce;
import std.utf : validate;
import std.string : startsWith, indexOf, replace, toLower;
import std.array : appender;
import std.conv : to;

package void checkCharacters(string text) {
    validate(text);
    foreach(dchar c;text)
        enforce(c==9||c==10||c==13||(c>=0x20&&c<=0xD7FF)||
            (c>=0xE000&&c<=0xFFFD)||(c>=0x10000&&c<=0x10FFFF),"Invalid XML character");
}
private bool startName(char c) { return c=='_'||(c>='a'&&c<='z')||(c>='A'&&c<='Z'); }
private bool nameChar(char c) { return startName(c)||(c>='0'&&c<='9')||c=='-'||c=='.'; }
package void checkName(string name) {
    enforce(name.length>0,"Empty XML name");
    bool first=true, colon=false;
    foreach(c;name) {
        if(c==':'&&!first&&!colon){colon=true;first=true;continue;}
        enforce(first?startName(c):nameChar(c),"Invalid or unsupported XML QName");
        first=false;
    }
    enforce(!first,"Invalid XML QName");
}
private bool ws(char c){return c==' '||c=='\t'||c=='\r'||c=='\n';}
private struct Reader {
    string source;
    size_t pos, nodes, maxNodes, maxDepth;
    bool at(string s){return source[pos..$].startsWith(s);}
    bool take(string s){if(!at(s))return false;pos+=s.length;return true;}
    void expect(string s){enforce(take(s),"Malformed XML");}
    bool spaces(){auto old=pos;while(pos<source.length&&ws(source[pos]))++pos;return pos!=old;}
    string name(){
        auto begin=pos;
        while(pos<source.length&&(nameChar(source[pos])||source[pos]==':'))++pos;
        auto n=source[begin..pos];checkName(n);return n;
    }
    string decoded(string raw,bool attribute=false) {
        auto output=appender!string();
        for(size_t i=0;i<raw.length;++i) {
            char c=raw[i];
            if(c!='&'){
                enforce(!attribute||c!='<',"Invalid attribute text");
                if(c=='\r'){if(i+1<raw.length&&raw[i+1]=='\n')++i;c='\n';}
                if(attribute&&ws(c))c=' ';
                output.put(c);continue;
            }
            auto begin=++i;
            while(i<raw.length&&raw[i]!=';')++i;
            enforce(i<raw.length,"Unterminated entity");
            auto entity=raw[begin..i];
            switch(entity) {
                case "amp":output.put('&');break;
                case "lt":output.put('<');break;
                case "gt":output.put('>');break;
                case "quot":output.put('"');break;
                case "apos":output.put('\'');break;
                default:
                    enforce(entity.length>1&&entity[0]=='#',"Unsupported entity");
                    uint radix=10;size_t j=1;uint code;
                    if(entity[j]=='x'){radix=16;++j;}
                    enforce(j<entity.length,"Empty character reference");
                    for(;j<entity.length;++j){
                        auto d=entity[j];uint digit;
                        if(d>='0'&&d<='9')digit=d-'0';
                        else if(d>='a'&&d<='f')digit=d-'a'+10;
                        else if(d>='A'&&d<='F')digit=d-'A'+10;
                        else throw new Exception("Invalid character reference");
                        enforce(digit<radix&&code<=(0x10FFFF-digit)/radix,"Invalid character reference");
                        code=code*radix+digit;
                    }
                    enforce(code==9||code==10||code==13||(code>=0x20&&code<=0xD7FF)||
                        (code>=0xE000&&code<=0xFFFD)||(code>=0x10000&&code<=0x10FFFF),"Invalid character reference");
                    output.put(cast(dchar)code);break;
            }
        }
        auto result=output.data;checkCharacters(result);return result;
    }
    string delimited(string start,string end) {
        expect(start);
        auto offset=source[pos..$].indexOf(end);
        enforce(offset>=0,"Unterminated XML section");
        auto text=source[pos..pos+offset];
        pos+=offset+end.length;
        return text.replace("\r\n","\n").replace("\r","\n");
    }
    string comment() {
        auto text=delimited("<!--","-->");
        enforce(text.indexOf("--")<0 && (text.length==0||text[$-1]!='-'),"Invalid XML comment");
        return text;
    }
    string pseudoAttribute(string key) {
        expect(key);spaces();expect("=");spaces();
        enforce(pos<source.length&&(source[pos]=='"'||source[pos]=='\''),"Quoted declaration value required");
        auto quote=source[pos++];auto begin=pos;
        while(pos<source.length&&source[pos]!=quote)++pos;
        enforce(pos<source.length,"Unterminated declaration");
        auto result=source[begin..pos];++pos;return result;
    }
    void declaration() {
        expect("<?xml");enforce(spaces(),"XML declaration separator required");
        enforce(pseudoAttribute("version")=="1.0","Only XML 1.0 supported");
        auto separated=spaces();
        if(at("encoding")) {
            enforce(separated,"XML declaration separator required");
            enforce(pseudoAttribute("encoding").toLower()=="utf-8","Only UTF-8 supported");
            separated=spaces();
        }
        // standalone is deliberately unsupported: no DTD semantics.
        expect("?>");
    }
    XmlElement element(size_t depth) {
        enforce(depth>0&&nodes<maxNodes,"XML resource limit exceeded");++nodes;
        expect("<");auto node=new XmlElement(name());
        bool[string] seen;
        while(true){
            auto separated=spaces();
            if(take("/>"))return node;
            if(take(">"))break;
            enforce(separated,"Attribute separator required");
            auto key=name();enforce((key in seen)is null,"Duplicate attribute");seen[key]=true;
            spaces();expect("=");spaces();
            enforce(pos<source.length&&(source[pos]=='"'||source[pos]=='\''),"Quoted attribute required");
            auto quote=source[pos++];auto begin=pos;
            while(pos<source.length&&source[pos]!=quote)++pos;
            enforce(pos<source.length,"Unterminated attribute");
            node.attributes~=XmlAttribute(key,decoded(source[begin..pos],true));++pos;
        }
        while(pos<source.length){
            if(take("</")){auto close=name();spaces();expect(">");enforce(close==node.name,"Mismatched end tag");return node;}
            if(at("<!--")){node.addComment(comment());continue;}
            if(at("<![CDATA[")){node.addCData(delimited("<![CDATA[","]]>"));continue;}
            if(at("<")){node.addChild(element(depth-1));continue;}
            auto begin=pos;
            while(pos<source.length&&source[pos]!='<')++pos;
            auto raw=source[begin..pos];
            import std.algorithm : canFind;
            enforce(!raw.canFind("]]>"),"Invalid XML text");
            node.addText(decoded(raw));
        }
        throw new Exception("Unclosed element");
    }
}
/// Restricted UTF-8 XML profile: declaration, comments and CDATA supported; no DTD or PI.
/// No external resource access. Namespace validation is separate.
XmlDocument parseXml(string source,size_t maxBytes=1_048_576,size_t maxDepth=64,size_t maxNodes=10000){
    enforce(source.length<=maxBytes,"XML byte limit exceeded");
    checkCharacters(source);
    Reader reader;
    reader.source=source;reader.maxDepth=maxDepth;reader.maxNodes=maxNodes;
    reader.take("\xEF\xBB\xBF");
    XmlDocument doc;
    if(reader.at("<?xml")){reader.declaration();doc.declaration=true;}
    reader.spaces();
    while(reader.at("<!--")){doc.leadingComments~=reader.comment();reader.spaces();}
    auto root=reader.element(maxDepth);reader.spaces();
    while(reader.at("<!--")){doc.trailingComments~=reader.comment();reader.spaces();}
    enforce(reader.pos==source.length,"Trailing XML content");
    import uim.foundation.xml.namespaces : validateNamespaces;
    validateNamespaces(root,maxDepth);
    doc.root=root;return doc;
}
unittest {
    import std.exception : assertThrown;
    auto d=parseXml("<r a='&amp;'>a<x/>b&#x1F600;</r>");
    assert(d.root.content.length==3&&d.root.content[0].text=="a");
    assert(d.root.content[2].text=="b😀");
    assert(d.root.attributes[0].value=="&");
    assertThrown(parseXml("<!DOCTYPE r [<!ENTITY x SYSTEM 'file:///etc/passwd'>]><r>&x;</r>"));
    assertThrown(parseXml("<r>&unknown;</r>"));
    assertThrown(parseXml("<r><x/></r>",100,1));
    assertThrown(parseXml("<r a='1' a='2'/>"));
    assertThrown(parseXml("<r><x></r>"));
    assertThrown(parseXml("<r/ ><x/>"));
}

unittest {
    import std.exception : assertThrown;
    auto d=parseXml(`<?xml version="1.0" encoding="UTF-8"?><!--before--><r>a<![CDATA[<x>&]]><!--inside-->b</r><!--after-->`);
    assert(d.declaration && d.leadingComments==["before"] && d.trailingComments==["after"]);
    assert(d.root.content[1].kind==XmlContentKind.cdata && d.root.content[1].text=="<x>&");
    assert(d.root.content[2].kind==XmlContentKind.comment);
    assertThrown(parseXml(` <?xml version="1.0"?><r/>`));
    assertThrown(parseXml(`<?xml version="1.1"?><r/>`));
    assertThrown(parseXml(`<?xml version="1.0" encoding="UTF-16"?><r/>`));
    assertThrown(parseXml(`<r><!--bad--comment--></r>`));
    assertThrown(parseXml(`<r><![CDATA[unfinished</r>`));
}

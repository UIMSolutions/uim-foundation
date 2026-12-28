// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.xml.serializer;
import uim.foundation.xml.model;
import uim.foundation.xml.parser : checkCharacters,checkName;
import uim.foundation.xml.namespaces : validateNamespaces;
import std.array : appender;
import std.string : indexOf;
import std.exception : enforce;
string escapeXml(string value,bool attribute=false){
    checkCharacters(value);auto output=appender!string();
    foreach(c;value){
        switch(c){
            case '&':output.put("&amp;");break;
            case '<':output.put("&lt;");break;
            case '>':output.put("&gt;");break;
            case '"':output.put("&quot;");break;
            case '\r':output.put("&#13;");break;
            case '\n':if(attribute)output.put("&#10;");else output.put(c);break;
            case '\t':if(attribute)output.put("&#9;");else output.put(c);break;
            default:output.put(c);break;
        }
    }
    return output.data;
}
string serializeXml(XmlDocument doc,size_t maxDepth=64,size_t maxBytes=1_048_576){
    validateNamespaces(doc.root,maxDepth);
    auto output=appender!string();
    void put(string text){enforce(text.length<=maxBytes-output.data.length,"XML output limit exceeded");output.put(text);}
    void comment(string text){
        checkCharacters(text);
        enforce(text.indexOf("--")<0 && (text.length==0||text[$-1]!='-'),"Invalid XML comment");
        put("<!--");put(text);put("-->");
    }
    void visit(XmlElement element,size_t depth){
        enforce(depth>0&&element !is null,"XML output depth exceeded");checkName(element.name);
        put("<");put(element.name);
        foreach(a;element.attributes){put(" ");put(a.name);put("=\"");put(escapeXml(a.value,true));put("\"");}
        if(element.content.length==0){put("/>");return;}
        put(">");
        foreach(node;element.content){
            if(node.element !is null){enforce(node.text.length==0&&node.kind==XmlContentKind.text,"Ambiguous XML content");visit(node.element,depth-1);}
            else final switch(node.kind){
                case XmlContentKind.text:put(escapeXml(node.text));break;
                case XmlContentKind.comment:comment(node.text);break;
                case XmlContentKind.cdata:
                    checkCharacters(node.text);
                    enforce(node.text.indexOf("]]>")<0,"Invalid CDATA section");
                    put("<![CDATA[");put(node.text);put("]]>");break;
            }
        }
        put("</");put(element.name);put(">");
    }
    if(doc.declaration)put(`<?xml version="1.0" encoding="UTF-8"?>`);
    foreach(text;doc.leadingComments)comment(text);
    visit(doc.root,maxDepth);
    foreach(text;doc.trailingComments)comment(text);
    return output.data;
}
unittest{
    import uim.foundation.xml.parser : parseXml;
    import std.exception : assertThrown;
    auto doc=parseXml("<r a='&#10;'>a<x/>b&amp;</r>");
    auto restored=parseXml(serializeXml(doc));
    assert(restored.root.attributes[0].value=="\n");
    assert(restored.root.content[2].text=="b&");
    assertThrown(serializeXml(doc,64,3));
}

unittest {
    import uim.foundation.xml.parser : parseXml;
    auto d=parseXml(`<?xml version="1.0"?><!--a--><r><![CDATA[<x>&]]><!--b--></r><!--c-->`);
    auto restored=parseXml(serializeXml(d));
    assert(restored.declaration && restored.leadingComments==["a"] && restored.trailingComments==["c"]);
    assert(restored.root.content[0].kind==XmlContentKind.cdata);
    assert(restored.root.content[0].text=="<x>&");
}

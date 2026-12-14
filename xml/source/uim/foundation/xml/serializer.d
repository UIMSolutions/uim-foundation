// SPDX-License-Identifier: Apache-2.0
module uim.foundation.xml.serializer;
import uim.foundation.xml.model;
import uim.foundation.xml.parser : checkCharacters,checkName;
import uim.foundation.xml.namespaces : validateNamespaces;
import std.array : appender;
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
    void visit(XmlElement element,size_t depth){
        enforce(depth>0&&element !is null,"XML output depth exceeded");checkName(element.name);
        put("<");put(element.name);
        foreach(a;element.attributes){put(" ");put(a.name);put("=\"");put(escapeXml(a.value,true));put("\"");}
        if(element.content.length==0){put("/>");return;}
        put(">");
        foreach(node;element.content){
            if(node.element !is null){enforce(node.text.length==0,"Ambiguous XML content");visit(node.element,depth-1);}
            else put(escapeXml(node.text));
        }
        put("</");put(element.name);put(">");
    }
    visit(doc.root,maxDepth);return output.data;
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

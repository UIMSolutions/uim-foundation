// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.xml.navigation;
import uim.foundation.xml.model;
import uim.foundation.xml.namespaces : expandName, validateNamespaces;
import std.string : startsWith;
import std.exception : enforce;

/// Results borrow mutable elements; traversal is document order.
struct XmlMatch { XmlElement element; ExpandedName name; }
XmlMatch[] findElements(XmlDocument doc,ExpandedName wanted,size_t maxDepth=64,size_t maxMatches=10000){
    validateNamespaces(doc.root,maxDepth);
    XmlMatch[] result;
    void visit(XmlElement node,string[string] inherited,size_t depth){
        enforce(depth>0,"Navigation depth exceeded");
        auto bindings=inherited.dup;
        foreach(a;node.attributes){
            if(a.name=="xmlns")bindings[""]=a.value;
            else if(a.name.startsWith("xmlns:"))bindings[a.name[6..$]]=a.value;
        }
        auto name=expandName(node.name,bindings);
        if(name==wanted){
            enforce(result.length<maxMatches,"Match limit exceeded");
            result~=XmlMatch(node,name);
        }
        foreach(c;node.content)if(c.element !is null)visit(c.element,bindings,depth-1);
    }
    visit(doc.root,null,maxDepth);return result;
}
/// Concatenates immediate text and CDATA, excludes comments and child elements.
string directText(XmlElement node){
    enforce(node !is null,"Element required");
    string result;
    foreach(c;node.content)if(c.element is null&&c.kind!=XmlContentKind.comment)result~=c.text;
    return result;
}
unittest{
    import uim.foundation.xml.parser : parseXml;
    auto doc=parseXml("<r xmlns='urn:a'><x>a<![CDATA[b]]><!--c--></x><x xmlns='urn:b'/><p:x xmlns:p='urn:a'/></r>");
    auto matches=findElements(doc,ExpandedName("urn:a","x"));
    assert(matches.length==2 && directText(matches[0].element)=="ab");
    assert(findElements(doc,ExpandedName("urn:b","x")).length==1);
}

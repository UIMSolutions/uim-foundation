// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.xml.namespaces;
import uim.foundation.xml.model;
import std.exception : enforce;
import std.string : indexOf, startsWith;
import uim.foundation.xml.parser : checkName;
enum xmlNamespace="http://www.w3.org/XML/1998/namespace";
enum xmlnsNamespace="http://www.w3.org/2000/xmlns/";
ExpandedName expandName(string name,string[string] bindings,bool attribute=false){
    checkName(name);
    auto colon=name.indexOf(':');
    if(colon<0){
        auto uri="" in bindings;
        return ExpandedName(attribute||uri is null?"":*uri,name);
    }
    auto prefix=name[0..colon];
    enforce(prefix!="xmlns","Reserved prefix");
    if(prefix=="xml")return ExpandedName(xmlNamespace,name[colon+1..$]);
    auto uri=prefix in bindings;
    enforce(uri !is null&&uri.length>0,"Unbound namespace prefix");
    return ExpandedName(*uri,name[colon+1..$]);
}
private void visit(XmlElement element,string[string] inherited,size_t depth){
    enforce(element !is null&&depth>0,"XML namespace depth exceeded");
    auto bindings=inherited.dup;
    bool[string] lexical;
    foreach(a;element.attributes){
        checkName(a.name);
        enforce((a.name in lexical)is null,"Duplicate attribute");lexical[a.name]=true;
        if(a.name=="xmlns"||a.name.startsWith("xmlns:")){
            auto prefix=a.name=="xmlns"?"":a.name[6..$];
            enforce(prefix!="xmlns"&&a.value!=xmlnsNamespace,"Reserved namespace");
            enforce((prefix=="xml")== (a.value==xmlNamespace),"Reserved xml namespace");
            enforce(prefix.length==0||a.value.length>0,"Prefix undeclaration unsupported");
            bindings[prefix]=a.value;
        }
    }
    expandName(element.name,bindings);
    ExpandedName[] names;
    foreach(a;element.attributes){
        if(a.name=="xmlns"||a.name.startsWith("xmlns:"))continue;
        auto expanded=expandName(a.name,bindings,true);
        foreach(previous;names)enforce(previous!=expanded,"Duplicate expanded attribute");
        names~=expanded;
    }
    foreach(node;element.content)if(node.element !is null)visit(node.element,bindings,depth-1);
}
void validateNamespaces(XmlElement root,size_t maxDepth=64){visit(root,null,maxDepth);}
unittest{
    import uim.foundation.xml.parser : parseXml;
    import std.exception : assertThrown;
    auto doc=parseXml("<p:r xmlns:p='urn:a'><x xmlns='urn:b'/></p:r>");
    assert(doc.root.name=="p:r");
    assertThrown(parseXml("<p:r/>"));
    assertThrown(parseXml("<r xmlns:a='urn:x' xmlns:b='urn:x' a:k='1' b:k='2'/>"));
    assert(expandName("x",["":"urn:x"],true).uri=="");
}

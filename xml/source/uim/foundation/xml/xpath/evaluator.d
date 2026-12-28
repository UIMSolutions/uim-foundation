// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.xml.xpath.evaluator;
import uim.foundation.xml.xpath.ast;
import uim.foundation.xml.xpath.parser : parseXPath;
import uim.foundation.xml.model;
import uim.foundation.xml.namespaces : expandName, validateNamespaces;
import std.string : startsWith;
import std.exception : enforce;

/// Per-occurrence index preserves document order, even for shared element references.
private struct Entry {
    XmlElement node;
    ExpandedName name;
    string[string] bindings;
    size_t parent;
}
private enum noParent=size_t.max;
private ExpandedName queryName(string name,string[string] prefixes){
    // XPath unprefixed tests always refer to the empty namespace.
    return expandName(name,prefixes,true);
}
private bool attribute(Entry e,ExpandedName wanted,ref string value){
    foreach(a;e.node.attributes){
        if(a.name=="xmlns"||a.name.startsWith("xmlns:"))continue;
        if(expandName(a.name,e.bindings,true)==wanted){value=a.value;return true;}
    }
    return false;
}
private Entry[] indexDocument(XmlDocument doc,size_t maxDepth,size_t maxNodes){
    // Bound traversal before namespace validation on manually constructed trees.
    Entry[] entries;
    void visit(XmlElement node,string[string] inherited,size_t parent,size_t depth){
        enforce(node !is null&&depth>0&&entries.length<maxNodes,"XPath document limit");
        auto bindings=inherited.dup;
        foreach(a;node.attributes){
            if(a.name=="xmlns")bindings[""]=a.value;
            else if(a.name.startsWith("xmlns:"))bindings[a.name[6..$]]=a.value;
        }
        auto i=entries.length;
        entries~=Entry(node,expandName(node.name,bindings),bindings,parent);
        foreach(c;node.content)if(c.element !is null)visit(c.element,bindings,i,depth-1);
    }
    visit(doc.root,null,noParent,maxDepth);
    validateNamespaces(doc.root,maxDepth);
    return entries;
}
private size_t[] evaluate(Entry[] entries,Path path,string[string] prefixes){
    // Relative paths use the document element as context.
    // // abbreviates descendant-or-self::node()/child::, including
    // per-parent positional filtering, not a global descendant position.
    bool[size_t] current;
    current[path.absolute?noParent:0]=true;
    foreach(step;path.steps){
        ExpandedName wanted, attr;
        if(step.name!="*")wanted=queryName(step.name,prefixes);
        if(step.predicate==PredicateKind.exists||step.predicate==PredicateKind.equals)
            attr=queryName(step.attribute,prefixes);
        bool[size_t] next;
        size_t[size_t] positions;
        foreach(i,e;entries){
            bool eligible=(e.parent in current) !is null;
            if(step.axis==Axis.descendant&&!eligible){
                auto ancestor=e.parent;
                while(ancestor!=noParent){
                    if((ancestor in current)!is null){eligible=true;break;}
                    ancestor=entries[ancestor].parent;
                }
                if((noParent in current)!is null)eligible=true;
            }
            if(!eligible||(step.name!="*"&&e.name!=wanted))continue;
            if(step.predicate==PredicateKind.exists||step.predicate==PredicateKind.equals){
                string value;
                if(!attribute(e,attr,value)||(step.predicate==PredicateKind.equals&&value!=step.expected))continue;
            }
            if(step.predicate==PredicateKind.position){
                if(++positions[e.parent]!=step.position)continue;
            }
            next[i]=true;
        }
        current=next;
    }
    size_t[] result;
    foreach(i,e;entries)if((i in current)!is null)result~=i;
    return result;
}
/// Select element nodes, borrowed mutable references, in document order.
XmlElement[] selectNodes(XmlDocument doc,string expression,string[string] prefixes=null,size_t maxDepth=64,size_t maxNodes=10000){
    auto path=parseXPath(expression);
    enforce(path.projection==Projection.elements,"Expected element XPath");
    auto entries=indexDocument(doc,maxDepth,maxNodes);
    XmlElement[] result;
    foreach(i;evaluate(entries,path,prefixes))result~=entries[i].node;
    return result;
}
/// Select immediate text/CDATA nodes, not concatenated descendant string-values.
string[] selectText(XmlDocument doc,string expression,string[string] prefixes=null,size_t maxDepth=64,size_t maxNodes=10000){
    auto path=parseXPath(expression);
    enforce(path.projection==Projection.text,"Expected terminal text()");
    auto entries=indexDocument(doc,maxDepth,maxNodes);
    string[] result;
    foreach(i;evaluate(entries,path,prefixes))
        foreach(c;entries[i].node.content)
            if(c.element is null&&c.kind!=XmlContentKind.comment){
                enforce(result.length<maxNodes,"XPath result limit");
                result~=c.text;
            }
    return result;
}
string[] selectAttributes(XmlDocument doc,string expression,string[string] prefixes=null,size_t maxDepth=64,size_t maxNodes=10000){
    auto path=parseXPath(expression);
    enforce(path.projection==Projection.attribute,"Expected terminal attribute");
    auto wanted=queryName(path.attribute,prefixes);
    auto entries=indexDocument(doc,maxDepth,maxNodes);
    string[] result;
    foreach(i;evaluate(entries,path,prefixes)){
        string value;
        if(attribute(entries[i],wanted,value))result~=value;
    }
    return result;
}
unittest{
    import uim.foundation.xml.parser : parseXml;
    import std.exception : assertThrown;
    auto doc=parseXml(`<r><g><x id="a">A</x><x id="b">B</x></g><g><x id="c">C</x></g><p:x xmlns:p="urn:x" p:id="z">Z</p:x></r>`);
    assert(selectNodes(doc,"/r/g/x").length==3);
    assert(selectNodes(doc,"./g/*").length==3);
    assert(selectText(doc,"//x[@id='b']/text()")==["B"]);
    assert(selectAttributes(doc,"//x[1]/@id")==["a","c"]);
    assert(selectAttributes(doc,"//x[@id]/@id")==["a","b","c"]);
    assert(selectText(doc,"//q:x/text()",["q":"urn:x"])==["Z"]);
    assert(selectAttributes(doc,"//q:x/@q:id",["q":"urn:x"])==["z"]);
    assert(selectNodes(doc,"//x",["":"urn:x"]).length==3);
    assert(selectNodes(doc,"//r//x").length==3);
    assertThrown(selectNodes(doc,"//q:x"));
    assertThrown(selectNodes(doc,"//x",null,64,2));
    assertThrown(selectNodes(doc,"//x/@id"));
}

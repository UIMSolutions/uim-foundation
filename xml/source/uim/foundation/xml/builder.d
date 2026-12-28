// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.xml.builder;
import uim.foundation.xml.model;
import uim.foundation.xml.parser : checkName,checkCharacters;
import std.exception : enforce;
/// Fluent builder; build returns the same mutable element, not a clone.
final class XmlBuilder {
    private XmlElement node;
    this(string name){checkName(name);node=new XmlElement(name);}
    XmlBuilder attribute(string name,string value){
        checkName(name);checkCharacters(value);
        foreach(ref a;node.attributes)if(a.name==name){a.value=value;return this;}
        node.attributes~=XmlAttribute(name,value);return this;
    }
    XmlBuilder text(string value){checkCharacters(value);node.addText(value);return this;}
    XmlBuilder child(XmlElement child){node.addChild(child);return this;}
    XmlElement build(){return node;}
}
unittest{
    import uim.foundation.xml.serializer : serializeXml;
    auto root=new XmlBuilder("r");
    root.attribute("id","1").attribute("id","2").child(new XmlBuilder("x").text("A&B").build());
    assert(serializeXml(XmlDocument(root.build()))==`<r id="2"><x>A&amp;B</x></r>`);
}

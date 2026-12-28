// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.xml.model;
/// Ordered mixed content. Exactly one of text or element is used per node.
enum XmlContentKind { text, comment, cdata }
struct XmlContent {
    string text;
    XmlElement element;
    XmlContentKind kind;
}
struct XmlAttribute {
    string name;
    string value;
}
final class XmlElement {
    string name;
    XmlAttribute[] attributes;
    XmlContent[] content;
    this(string name) { this.name=name; }
    void addText(string text) { content~=XmlContent(text,null); }
    void addComment(string text) { content~=XmlContent(text,null,XmlContentKind.comment); }
    void addCData(string text) { content~=XmlContent(text,null,XmlContentKind.cdata); }
    void addChild(XmlElement child) {
        import std.exception : enforce;
        enforce(child !is null,"Child required");
        content~=XmlContent(null,child);
    }
    bool tryAttribute(string name,ref string value) const {
        foreach(a;attributes)if(a.name==name){value=a.value;return true;}
        return false;
    }
}
struct XmlDocument { XmlElement root; bool declaration; string[] leadingComments; string[] trailingComments; }
struct ExpandedName { string uri; string local; }

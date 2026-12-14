// SPDX-License-Identifier: Apache-2.0
module uim.foundation.xml.model;
/// Ordered mixed content. Exactly one of text or element is used per node.
struct XmlContent {
    string text;
    XmlElement element;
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
struct XmlDocument { XmlElement root; }
struct ExpandedName { string uri; string local; }

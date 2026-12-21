// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.foundation.plist.xml;

import uim.foundation.plist.value : PlistType, PlistValue;
import uim.foundation.xml : XmlDocument, XmlElement, XmlAttribute, XmlContentKind,
    parseXml, serializeXml, directText;
import std.exception : enforce;
import std.string : startsWith, endsWith, indexOf, strip;
import std.algorithm : sort;
import std.conv : to;
import std.base64 : Base64;
import std.datetime : SysTime;

/// Accept only the exact, known Apple public declaration in the preamble.
/// Strip it locally, BEFORE using the existing DTD-free Foundation XML reader.
/// No generic DTD/entity handling, resource access or search inside payloads.
private enum appleDoctype = `<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">`;
private bool xmlSpace(char c) { return c == ' ' || c == '\t' || c == '\r' || c == '\n'; }
private bool whitespace(string s) {
    foreach (c; s) if (!xmlSpace(c)) return false;
    return true;
}
private string stripAppleDoctype(string source) {
    size_t pos = source.startsWith("\xEF\xBB\xBF") ? 3 : 0;
    if (source[pos .. $].startsWith("<?xml")) {
        auto end = source[pos .. $].indexOf("?>");
        if (end < 0) return source;
        pos += cast(size_t) end + 2;
    }
    while (pos < source.length && xmlSpace(source[pos])) ++pos;
    if (!source[pos .. $].startsWith(appleDoctype)) return source;
    return source[0 .. pos] ~ source[pos + appleDoctype.length .. $];
}

private XmlElement[] children(XmlElement element) {
    XmlElement[] result;
    foreach (content; element.content) {
        if (content.element !is null) result ~= content.element;
        else if (content.kind != XmlContentKind.comment)
            enforce(whitespace(content.text), "Unexpected text in property list container");
    }
    return result;
}

private string scalar(XmlElement element) {
    enforce(element.attributes.length == 0, "Unexpected property list attributes");
    foreach (content; element.content)
        enforce(content.element is null, "Nested element in property list scalar");
    return directText(element);
}
private ubyte[] dataValue(string text) {
    char[] compact;
    foreach (c; text) if (!xmlSpace(c)) compact ~= c;
    if (compact.length == 0) return null;
    string encoded = compact.idup;
    auto decoded = Base64.decode(encoded);
    enforce(Base64.encode(decoded) == encoded, "Invalid or noncanonical base64");
    return decoded;
}

private PlistValue decode(XmlElement element, size_t depth) {
    enforce(depth > 0 && element.attributes.length == 0, "Invalid property list element or depth");
    switch (element.name) {
        case "string": return PlistValue(scalar(element));
        case "integer": return PlistValue(scalar(element).strip.to!long);
        case "real": return PlistValue(scalar(element).strip.to!double);
        case "true":
        case "false":
            enforce(whitespace(scalar(element)), "Unexpected boolean content");
            return PlistValue(element.name == "true");
        case "date":
            auto date = scalar(element).strip;
            enforce(date.endsWith("Z") && date.indexOf("T") >= 0, "Property list date requires UTC ISO time");
            return PlistValue(SysTime.fromISOExtString(date));
        case "data": return PlistValue(dataValue(scalar(element)));
        case "array":
            PlistValue[] items;
            foreach (child; children(element)) items ~= decode(child, depth - 1);
            return PlistValue(items);
        case "dict":
            auto nodes = children(element);
            enforce(nodes.length % 2 == 0, "Missing dictionary value");
            PlistValue[string] entries;
            for (size_t i; i < nodes.length; i += 2) {
                enforce(nodes[i].name == "key", "Expected property list key");
                auto key = scalar(nodes[i]);
                enforce((key in entries) is null, "Duplicate property list key");
                entries[key] = decode(nodes[i+1], depth - 1);
            }
            return PlistValue(entries);
        default: throw new Exception("Unsupported property list element");
    }
}

/// XML plist 1.0 only, using Foundation's bounded parser.
/// No binary plist, DTD processing, external resources or arbitrary XML.
PlistValue parsePlistXml(string source, size_t maxBytes = 1_048_576,
    size_t maxDepth = 64, size_t maxNodes = 10000) {
    enforce(source.length <= maxBytes && maxDepth >= 2, "Property list input limit");
    auto doc = parseXml(stripAppleDoctype(source), maxBytes, maxDepth, maxNodes);
    enforce(doc.root.name == "plist" && doc.root.attributes.length == 1 &&
        doc.root.attributes[0].name == "version" && doc.root.attributes[0].value == "1.0",
        "Expected plist version 1.0");
    auto nodes = children(doc.root);
    enforce(nodes.length == 1, "Expected one property list root value");
    return decode(nodes[0], maxDepth - 1);
}

private XmlElement tagged(string name, string text = "") {
    auto node = new XmlElement(name);
    if (text.length != 0) node.addText(text);
    return node;
}
private XmlElement encode(const PlistValue value, size_t depth) {
    enforce(depth > 0 && value.isAssigned, "Property list output depth or value");
    final switch (value.type) {
        case PlistType.unassigned: throw new Exception("Unassigned property list value");
        case PlistType.string_: return tagged("string", value.asString);
        case PlistType.integer: return tagged("integer", value.asInt.to!string);
        case PlistType.floating: return tagged("real", value.asFloat.to!string);
        case PlistType.boolean: return tagged(value.asBool ? "true" : "false");
        case PlistType.date: return tagged("date", value.asDate.toUTC().toISOExtString());
        case PlistType.data: return tagged("data", Base64.encode(value.asData));
        case PlistType.array:
            auto arrayElement = tagged("array");
            foreach (i; 0 .. value.arrayLength) arrayElement.addChild(encode(value.arrayItem(i), depth - 1));
            return arrayElement;
        case PlistType.dictionary:
            auto dictionaryElement = tagged("dict");
            auto keys = value.memberKeys;
            sort(keys);
            foreach (key; keys) {
                dictionaryElement.addChild(tagged("key", key));
                dictionaryElement.addChild(encode(value.memberValue(key), depth - 1));
            }
            return dictionaryElement;
    }
}

/// Deterministic dictionary ordering, no emitted DOCTYPE. Escaping/validation
/// and output bounds are owned by the existing Foundation XML serializer.
string serializePlistXml(PlistValue value, size_t maxDepth = 64, size_t maxBytes = 1_048_576) {
    enforce(maxDepth >= 2, "Property list output depth");
    auto root = new XmlElement("plist");
    root.attributes ~= XmlAttribute("version", "1.0");
    root.addChild(encode(value, maxDepth - 1));
    return serializeXml(XmlDocument(root, true), maxDepth, maxBytes);
}

unittest {
    auto when = SysTime.fromISOExtString("2026-12-20T14:30:00Z");
    ubyte[] binary = [0, 1, 255];
    auto root = PlistValue(["x<&": PlistValue("  x & < >\n"), "id": PlistValue("001"),
        "zero": PlistValue(0), "real": PlistValue(1.25), "date": PlistValue(when),
        "data": PlistValue(binary), "array": PlistValue([PlistValue(false), PlistValue("")])]);
    auto serialized = serializePlistXml(root);
    assert(serialized.indexOf("<!DOCTYPE") < 0);
    auto values = parsePlistXml(serialized).asDict;
    assert(values["x<&"].asString == "  x & < >\n");
    assert(values["id"].asString == "001" && values["zero"].asInt == 0);
    assert(values["real"].asFloat == 1.25 && values["date"].asDate == when);
    assert(values["data"].type == PlistType.data && values["data"].asData == binary);
    assert(!values["array"].asArray[0].asBool && values["array"].asArray[1].asString == "");
    assert(serializePlistXml(parsePlistXml(serialized)) == serialized);
    auto dated = parsePlistXml(`<?xml version="1.0" encoding="UTF-8"?>` ~ "\n" ~
        appleDoctype ~ `<plist version="1.0"><data>AAH/</data></plist>`);
    assert(dated.asData == binary);
    assert(parsePlistXml(`<plist version="1.0"><dict/></plist>`).asDict.length == 0);
    assert(parsePlistXml(`<plist version="1.0"><array/></plist>`).asArray.length == 0);
}
unittest {
    import std.exception : assertThrown;
    assertThrown(parsePlistXml(`<!DOCTYPE plist SYSTEM "file:///etc/passwd"><plist version="1.0"><string>x</string></plist>`));
    assertThrown(parsePlistXml(`<!DOCTYPE plist [<!ENTITY x "a">]><plist version="1.0"><string>&x;</string></plist>`));
    assertThrown(parsePlistXml(`<plist version="1.0"><dict><key>x</key><true/><key>x</key><false/></dict></plist>`));
    assertThrown(parsePlistXml(`<plist version="1.0"><dict><key>x</key></dict></plist>`));
    assertThrown(parsePlistXml(`<plist version="1.0"><string><false/></string></plist>`));
    assertThrown(parsePlistXml(`<plist version="1.0"><data>invalid!</data></plist>`));
    assertThrown(parsePlistXml(`<plist version="1.0"><date>2026-12-20T14:30:00</date></plist>`));
    assertThrown(parsePlistXml(`<plist version="1.0"><real>nan</real></plist>`));
    assertThrown(parsePlistXml(`<plist version="1.0"><true/><false/></plist>`));
    assertThrown(parsePlistXml(`<plist version="1.0"><array><string>x</string></array></plist>`, 1000, 2));
    assertThrown(parsePlistXml(`<plist version="1.0"><true/></plist>`, 20));
    assertThrown(serializePlistXml(PlistValue.init));
    assertThrown(serializePlistXml(PlistValue([PlistValue(1)]), 2));
    assertThrown(serializePlistXml(PlistValue("large payload"), 64, 20));
}

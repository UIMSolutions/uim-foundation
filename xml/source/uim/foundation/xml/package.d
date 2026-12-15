module uim.foundation.xml;
public import uim.foundation.xml.model : XmlDocument, XmlElement, XmlAttribute, XmlContent, XmlContentKind, ExpandedName;
public import uim.foundation.xml.parser : parseXml;
public import uim.foundation.xml.namespaces : expandName, validateNamespaces;
public import uim.foundation.xml.serializer : escapeXml, serializeXml;

public import uim.foundation.xml.navigation : XmlMatch, findElements, directText;
public import uim.foundation.xml.builder : XmlBuilder;

public import uim.foundation.xml.mapping : XmlObject, XmlAsAttribute, XmlIgnore, XmlRequired, toXML, fromXML;

public import uim.foundation.xml.xpath : parseXPath, selectNodes, selectText, selectAttributes;

# uim-foundation:xml

Experimental restricted XML profile, UTF-8 only, ASCII QName subset, ordered mixed content, namespace validation and serializer. XML 1.0 UTF-8 declaration subset, comments and CDATA supported. No DTD, custom entities or processing instructions. No external I/O or third-party dependencies. Not a general XML 1.0 parser. Default byte/depth/node limits 1 MiB/64/10000. Mutable model, no concurrent mutation. See [XML specification](../docs/architecture/xml-specification-0.1.md).

Build/test: `dub build :xml --compiler=ldc2`, `dub test :xml --compiler=ldc2`.

Advanced APIs: XmlBuilder, findElements by expanded name, directText. Declaration presence preserved, lexical declaration formatting normalized; standalone unsupported. See [advanced XML specification](../docs/architecture/xml-advanced-specification-0.1.md).

## DTO mapping

Explicit @XmlObject("Root") opt-in, @XmlAsAttribute, @XmlRequired, @XmlIgnore, shared @FieldName. Supports scalars, Foundation decimal/identifier/quantity, nested DTOs and wrapped arrays. Unqualified names only; unknown fields rejected. See [Mapping Specification](../docs/architecture/xml-mapping-specification-0.1.md).

## XPath subset

`selectNodes`, `selectText`, `selectAttributes` support bounded location paths with child/descendant steps, wildcard elements, one attribute or position predicate per step, namespace prefix bindings and terminal projections. See [XPath specification](../docs/architecture/xml-xpath-specification-0.1.md).

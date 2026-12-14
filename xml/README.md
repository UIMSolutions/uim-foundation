# uim-foundation:xml

Experimental restricted XML profile, UTF-8 only, ASCII QName subset, ordered mixed content, namespace validation and serializer. XML 1.0 UTF-8 declaration subset, comments and CDATA supported. No DTD, custom entities or processing instructions. No external I/O or dependencies. Not a general XML 1.0 parser. Default byte/depth/node limits 1 MiB/64/10000. Mutable model, no concurrent mutation. See [XML specification](../docs/architecture/xml-specification-0.1.md).

Build/test: `dub build :xml --compiler=ldc2`, `dub test :xml --compiler=ldc2`.

Advanced APIs: XmlBuilder, findElements by expanded name, directText. Declaration presence preserved, lexical declaration formatting normalized; standalone unsupported. See [advanced XML specification](../docs/architecture/xml-advanced-specification-0.1.md).

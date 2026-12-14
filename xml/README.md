# uim-foundation:xml

Experimental restricted XML profile, UTF-8 only, ASCII QName subset, ordered mixed content, namespace validation and serializer. No DTD, custom entities, comments, CDATA, processing instructions or XML declaration (all rejected). No external I/O or dependencies. Not a general XML 1.0 parser. Default byte/depth/node limits 1 MiB/64/10000. Mutable model, no concurrent mutation. See [XML specification](../docs/architecture/xml-specification-0.1.md).

Build/test: `dub build :xml --compiler=ldc2`, `dub test :xml --compiler=ldc2`.

# uim-foundation:yaml

Experimental restricted single-document YAML configuration profile, using Foundation JSONValue as its data model. Indented mappings and sequences, quoted strings, conservative bare strings, JSON numbers/booleans/null and empty collections. Deterministic block serializer. Not a general YAML parser; no anchors, aliases, tags, merges, document markers, multiline scalars, inline nonempty collections or compact sequence mappings. Quote ambiguous scalars. See [YAML specification](../docs/architecture/yaml-specification-0.1.md).

Build/test: `dub build :yaml --compiler=ldc2`, `dub test :yaml --compiler=ldc2`.

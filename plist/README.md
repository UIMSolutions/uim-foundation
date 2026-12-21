# uim-foundation:plist

Portable typed property lists using Foundation XML and JSON. No runtime framework,
network access, binary plist, or new XML/JSON parser.

```d
import uim.foundation.plist;
auto value = parsePlistXml(`<plist version="1.0"><dict><key>id</key><string>001</string></dict></plist>`);
assert(value.asDict["id"].asString == "001");
auto text = serializePlistXml(value);
assert(parsePlistXml(text).asDict["id"].asString == "001");
```

Eight explicit value types and an unassigned state. Strict accessors, copied
containers, signed 64-bit integers, finite doubles, UTC XML dates and base64
binary. XML root may be any one plist value, sorted dictionary keys, bounded
parsing and no DTD processing. The exact known Apple public declaration is
accepted in the preamble and discarded locally; other DTDs are rejected.
Plain JSON preserves its own types, rejects null/overflow, and requires explicit
opt-in to stringify dates/data. JSON cannot round-trip these extended types;
JSON parsing and object-key behavior follow Foundation/Phobos.

`dub test :plist --compiler=ldc2` and DMD are included in CI.

See [Base plist migration](../docs/architecture/uim-base-plist-migration.md).

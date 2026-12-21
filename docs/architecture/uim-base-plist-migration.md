# Property list consolidation

Source comparison: Base `8ac97beb1ffd88886f2afb9b337d7cfd2685ac96` (all six source modules
and three examples); Framework candidate `2b47acceefd347c2d185d36e2672214610d2afaa` (OOP plist
value, propertylist, XML, JSON and split exception modules). Framework
duplicated the Base model and parser; Base's `copy` repair was not ported to
Framework, and both XML readers treated data as string, omitted date parsing,
did not decode keys adequately, and accepted unchecked document boundaries.
Both JSON converters silently lost date/binary type and mapped null to empty text.

| Base responsibility | Canonical Foundation target |
| --- | --- |
| `PlistType`, `PlistValue` | `uim.foundation.plist.value` typed value and unassigned state, strict access, copied containers. |
| Mutable `PropertyList` dictionary | Typed dictionary value, D associative array when editing, explicit presence lookup. No second generic key/value store. Legacy class metadata (description/version) is not part of the interchange data. |
| XML reader/writer | `parsePlistXml`, `serializePlistXml` over existing Foundation XML parser/model/serializer; output is deterministic and bounded. |
| JSON converter | `parsePlistJson`, `serializePlistJson` over Foundation JSON. Explicit lossy extended projection only, no implicit string-to-date/data or null coercion. |
| Plist exception subclasses | Existing D exceptions and explicit validation; legacy Framework exception classes may translate at its compatibility boundary. |
| Examples and package facade | New Foundation README/test modules; active Framework legacy imports/examples must be adapted after verified Foundation pin. |

Only the exact standard Apple public declaration in the preamble (optional XML
declaration and whitespace) is removed locally, to use Foundation's DTD-free
parser. Other declaration variants, DTDs, external entities, binary plists,
non-UTF-8 XML and arbitrary XML are not supported. No remote resource access.
XML preserves the distinction between string, integer, real, boolean, date,
binary, array and dictionary. Reject malformed shape/duplicate dictionary keys,
unknown tags, nonfinite real, missing values, invalid base64, out-of-range
integer, non-UTC dates and exceeded input/depth/node limits. Untrusted XML input
is bounded before parsing. Serializer rejects unassigned values and enforces
the Foundation XML depth/output limits. JSON is a projection, not a fully
typed plist representation: follow standard JSON/Phobos object key semantics,
do not claim a lossless date/data or exact numeric formatting round trip.

The old permissive coercion getters, mutable class/metadata and exception
hierarchies are **not** source-compatible with the new Foundation API. Framework
should retain only explicit compatibility adapters, reusing this implementation;
no second reader/writer or unsafe cast. This is a staged ownership migration:
current Framework PR #37 is frozen at its already publicly green exact candidate
while private ERP validation is blocked. Do not change that gate or archive Base
until the Framework facade and consumer tests are verified. No legacy source
or releases deleted here.

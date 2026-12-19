# INI configuration profile 0.1

Source: [uim-base main f9b94257](https://github.com/UIMSolutions/uim-base/tree/f9b94257c6d14305c1091f103fb99d6613f17ff5/ini). This is a staged, technology-independent migration of the legacy document/section/property, parser and writer functionality; original Apache-2.0 copyright notices retained. No dependency on legacy UIMObject, Framework, vibe.d or file I/O.

## API and grammar
- `IniDocument`: global map and named section maps, raw UTF-8 string values; use `tryGet` to distinguish missing vs empty, including numeric-looking identifiers such as `0007`. Named empty sections remain present. Maps retain D associative-array semantics, not deep value copies.
- `parseIni(contents, limits)`, `serializeIni(doc, limits)`. Accept LF/CRLF with optional single initial UTF-8 BOM. Trim only ASCII spaces/tabs around each line, section name, property key and value. Accept full-line semicolon/hash comments, not inline comments; characters after the first '=' are literal (including more equals signs, semicolons and hashes). No quoting/escape interpretation, multiline values, file include, environment lookup, interpolation, secrets or implicit numeric conversion.
- Case-sensitive section/key names. Empty names, names with brackets/equals/control characters or initial comment markers, malformed lines, duplicate sections and duplicate keys within a scope fail with an `IniException`. Invalid UTF-8 and control characters fail. Parse diagnostics include physical line number but not property contents.
- Canonical serializer sorts global keys, section names and section keys, uses LF, omits comments/BOM; deliberately not a lossless editor. Rejects constructed names/values that would not roundtrip (including leading/trailing whitespace). No automatic coercion, no I/O. Empty values stay distinct from missing names.

## Bounds and compatibility
`IniLimits`: default 1 MiB input/output, 16 KiB content per physical line, 1024 sections, 16384 total properties; explicit option to disallow global properties. Input bytes include BOM/newlines; line bytes exclude CRLF and initial BOM. Serializer checks counts and output bytes, not a comprehensive heap allocation budget. All failures are exceptions, independent of debug assertions.

| Legacy source | Disposition |
|---|---|
| document.d, property.d, section.d | Foundation string-valued map model; no object hierarchy or silent typed conversion. |
| parser.d | Strict string parser; legacy skipped malformed lines and stripped inline semicolon values; duplicate handling now explicit reject. |
| writer.d | Stable canonical serializer; no implicit formatting/comment preservation. |
| exceptions.d / empty helpers and duplicate exceptions package | One Foundation exception; no duplicated package declaration. |
| parseINIFile / writeINIFile | Do not move into portable layer. Future Framework or caller adapter performs explicit file I/O. |
| Typed getInt/getBool/getDouble/asArray | Use checked Phobos conversion/splitting at caller boundary. Don't duplicate general-purpose converters. |

Base legacy standalone package unchanged until this Foundation candidate is merged and compatibility decisions (especially inline comments, duplicate values, comment retention and legacy typed defaults) are verified. No legacy sources deleted. No Framework pin change in this batch.

Tests cover roundtrip, ordering, UTF-8/BOM/CRLF, text identifiers with leading zeros, empty values/sections, invalid and duplicate records, line diagnostics, input and output limits, control characters, disabled global values and invalid constructed values. Existing DMD/LDC workflow builds and tests the registered INI subpackage.

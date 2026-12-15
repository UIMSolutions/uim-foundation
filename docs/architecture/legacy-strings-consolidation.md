# Legacy strings consolidation — Phase 2.4

Baseline: [Legacy strings](https://github.com/UIMSolutions/uim/blob/62ca6be30b0e44ec542df46ab64c1aba9af0189f/baselevel/core/uim/core/datatypes/string_.d), [Legacy conversion](https://github.com/UIMSolutions/uim/blob/62ca6be30b0e44ec542df46ab64c1aba9af0189f/baselevel/core/uim/core/convert/string_.d), [Framework strings](https://github.com/UIMSolutions/uim-framework/tree/17f367de7604be61e919a3eaa17935577b0acf6b/core/source/uim/core/datatypes/strings). Apache-2.0 attribution retained.

| Reviewed functions | Decision |
|---|---|
| camelize, pascalize | Consolidate in tryFormatName; old delimiter argument is ignored and existing camel case can be lost. |
| underscore, delimit | Consolidate snake/kebab styles; detect case boundaries and collapse separator runs. |
| humanize | Label style, retain id suffix rather than silently deleting it. |
| classify, tableize | Defer persistence naming conventions to Framework/Developer. |
| pluralize, singularize | English-specific morphology; defer to i18n or explicit schema naming. |
| bind | Defer to templating layer; sequential replacement depends on map iteration and can replace inserted placeholders. |
| fill, indent, quotes, capitalizeWords | Use Phobos formatting, repeat, join and case utilities as appropriate. |
| startsWith, endsWith, contains variants | Prefer Phobos and all/any; legacy endsWith can slice outside bounds when suffix is longer. |
| subString, indexOfAll | Do not migrate ambiguous byte offsets and unsigned sentinel logic; use Phobos with explicit UTF-8/code-point semantics. |
| stripText variants | Prefer standard strip APIs with explicit character policy. |
| JSON/UUID toString | Use appropriate serializers and native UUID formatting. |

## Naming contract

tryFormatName(input, NameStyle, out output) supports camel, pascal, snake, kebab and sentence-style label. ASCII letters and digits only, plus separators underscore, hyphen, space, tab, CR and LF. Leading digits, empty/all-separator input, other punctuation, non-ASCII bytes (including malformed UTF-8), and invalid styles fail with null output. Separator runs collapse; leading/trailing separators ignored. Lowercase/digit-to-uppercase transitions and acronym-to-word transitions split words. Digits otherwise stay attached. Acronyms normalize to ordinary words; IPv6 becomes i_pv6 under this lexical rule, not a dictionary-based acronym exception. Conversion is deterministic but lossy; callers must handle collisions, reserved words and target-language constraints. Labels are technical display fallbacks, not translations. No transliteration or Unicode normalization is attempted; use a separate explicit policy for multilingual names and Phobos for general Unicode operations. Not a sanitizer for SQL, HTML or shell contexts.

Tests cover every style, acronyms, mixed separators, digits, invalid input and public exports. Existing root and subpackage CI uses LDC and DMD. No legacy API removal; compatibility adapters require separate consumer validation. Selected function review only, not a complete audit of every string helper.

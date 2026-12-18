# Legacy UIM consolidation — 2026-12-18, candidate batch 1

Status: repository-wide inventory, selected implementation review and two proposed migration slices. This is **not** an exhaustive function-by-function semantic review.

## Reproducible main baselines

| Repository | Main SHA | Tree entries | D source files |
|---|---|---:|---:|
| uim | [62ca6be30b0e44ec542df46ab64c1aba9af0189f](https://github.com/UIMSolutions/uim/commit/62ca6be30b0e44ec542df46ab64c1aba9af0189f) | 2861 | 1655 |
| uim-foundation | [22226a906b53c4f3afdd034313f50d7f89f7036a](https://github.com/UIMSolutions/uim-foundation/commit/22226a906b53c4f3afdd034313f50d7f89f7036a) | 373 | 184 |
| uim-framework | [6430d3d7c7c69fe480d13498fb6b6bdce83ab6f0](https://github.com/UIMSolutions/uim-framework/commit/6430d3d7c7c69fe480d13498fb6b6bdce83ab6f0) | 3747 | 1395 |

All three recursive tree responses are complete (not truncated). Every legacy D blob was compared by Git SHA to both target trees: zero identical D blobs in either target. Changed module paths, formatting, refactoring and renamed declarations invalidate SHA-based equivalence; absence of an identical blob is **not** evidence that code needs moving. Counts include tests, backlog modules and aggregators. Existing migration reports and ownership rules are retained, not superseded (legacy PR #3 and Foundation docs/architecture/legacy-*-consolidation.md, identifier-consolidation-0.1.md and repository-ownership-2026-12-18.md).

## Current migration matrix, all legacy D packages

Disposition is provisional except the explicitly reviewed behavior table below. D counts were recomputed from the current main tree. The prior Phase 1 proposals are carried forward; do not infer package-wide semantic review. Foundation must remain technology independent. Framework uses Foundation; no reverse dependency.

| Legacy package | D files | Disposition | Owner | Wave | Gate / action |
|---|---:|---|---|---:|---|
| `baselevel/core` | 75 | MERGE | Foundation/core + Framework/core | 1 | Extract portable functions; compare existing APIs; remove vibe dependency |
| `baselevel/oop` | 136 | MERGE | Foundation/oop + Framework/oop | 2 | Compare patterns and UDAs; avoid universal base classes |
| `baselevel/phobos` | 1 | REPLACE | Phobos | 1 | Retain only demonstrated gaps |
| `baselevel/vibe` | 3 | REPLACE | vibe.d + Framework/web | 2 | Use upstream APIs |
| `lowlevel/caches` | 31 | REFACTOR | Foundation/cache | 2 | Bounded cache, expiration, concurrency tests |
| `lowlevel/commands` | 53 | MERGE | Developer/cli | 3 | Use existing registry; extract help/completion only |
| `lowlevel/consoles` | 75 | MERGE | Developer/cli | 3 | Separate terminal rendering from command execution |
| `lowlevel/containers` | 20 | MERGE | Foundation/collections | 1 | Compare Framework/core and Phobos |
| `lowlevel/errors` | 89 | MERGE | Foundation/errors + Framework/errors | 1 | Neutral errors; HTTP rendering stays Framework |
| `lowlevel/events` | 27 | REFACTOR | Foundation/events | 2 | Local events only; broker adapters separate |
| `lowlevel/i18n` | 66 | MERGE | Foundation/i18n + Framework/i18n | 2 | Pure locale types vs connectors |
| `lowlevel/languages` | 11 | REFACTOR | Developer/languages | 4 | Review language tooling; locale data belongs i18n |
| `lowlevel/logging` | 53 | REFACTOR | Foundation/logging | 2 | Remove console dependency; structured sinks |
| `lowlevel/scriptings` | 9 | REFACTOR | Developer/automation | 4 | Explicit execution permissions; no automatic shell execution |
| `lowlevel/securities` | 9 | REPLACE | Framework/security | 4 | Use maintained security primitives; no legacy crypto by default |
| `infralevel/databases` | 58 | MERGE | Framework/service | 3 | Compare database adapters and transaction boundaries |
| `infralevel/datasources` | 80 | MERGE | Framework/service | 3 | Review ports and adapters; avoid redundant CRUD |
| `infralevel/entitybases` | 12 | MERGE | Framework/emf + service | 3 | Entity metadata; no mandatory base class |
| `infralevel/filesystems` | 71 | REFACTOR | Foundation/io + Framework adapters | 2 | Portable paths; traversal and symlink tests |
| `infralevel/http` | 51 | REPLACE | vibe.d + Framework/web | 3 | Retain only missing tested helpers |
| `infralevel/jsonbases` | 44 | MERGE | Framework/jsons + service | 3 | Separate JSON formats from persistence |
| `infralevel/networks` | 10 | REPLACE | Phobos/vibe.d | 4 | Use upstream network implementations |
| `infralevel/orm` | 47 | MERGE | Framework/service | 3 | Repository ports and mapping; transactions |
| `infralevel/routings` | 41 | REPLACE | vibe.d + Framework/web | 3 | Compare route semantics |
| `infralevel/servers` | 1 | ARCHIVE | None | 5 | Single D file; no migration without demonstrated behavior |
| `infralevel/storage` | 1 | ARCHIVE | None | 5 | Single D file; evaluate against service storage needs |
| `infralevel/validations` | 22 | REFACTOR | Foundation/validation | 2 | Pure rules, typed errors, boundary tests |
| `infralevel/virtualization` | 1 | ARCHIVE | None | 5 | Single D file; Neko provider interfaces preferred |
| `platformlevel/ai` | 12 | ARCHIVE | None | 5 | Reassess only against concrete Neko AI requirements |
| `platformlevel/apps` | 31 | MERGE | Framework/service + Neko Platform | 4 | Separate general lifecycle contracts from platform orchestration |
| `platformlevel/controllers` | 37 | MERGE | Framework/service + web | 3 | Thin controllers and application ports |
| `platformlevel/css` | 26 | MERGE | Framework/web | 4 | Compare Tabler integration; avoid duplicate CSS engine |
| `platformlevel/forms` | 12 | MERGE | Framework/web | 4 | Validation, escaping, accessibility |
| `platformlevel/genetics` | 11 | ARCHIVE | None | 5 | No current product requirement |
| `platformlevel/gui` | 9 | REPLACE | vibe-webview | 4 | Review native desktop gaps only |
| `platformlevel/html` | 179 | MERGE | Framework/web | 4 | Selective builders; escaping and semantic HTML |
| `platformlevel/mails` | 10 | REFACTOR | Framework/service adapters | 4 | Use maintained mail transports |
| `platformlevel/middleware` | 1 | MERGE | Framework/errors + service | 3 | Compare middleware contracts |
| `platformlevel/models` | 37 | MERGE | Framework/emf + service | 3 | Separate domain models from UI models |
| `platformlevel/mvc` | 14 | REPLACE | Framework/service | 3 | Clean hexagonal architecture |
| `platformlevel/neural` | 12 | ARCHIVE | None | 5 | No verified current requirement |
| `platformlevel/os` | 1 | ARCHIVE | None | 5 | Single D file; use standard OS APIs |
| `platformlevel/portals` | 11 | ARCHIVE | None | 5 | Revisit only for specific Neko portal requirements |
| `platformlevel/runtime` | 1 | ARCHIVE | None | 5 | Single D file; no evidence of usable runtime |
| `platformlevel/servers` | 11 | MERGE | Framework/service + Neko Platform | 4 | Compare service lifecycle, avoid duplicated server implementations |
| `platformlevel/services` | 14 | MERGE | Framework/service | 3 | Compare current ports and adapters |
| `platformlevel/sites` | 9 | MERGE | Framework/web | 4 | Review routing and templates |
| `platformlevel/views` | 101 | MERGE | Framework/web | 4 | Extract useful renderers; Tabler and Diet compatibility |
| `platformlevel/web` | 11 | MERGE | Framework/web | 3 | Compare current public API |
| `highlevel/applications` | 1 | ARCHIVE | None | 5 | Single D file; Neko owns product logic |
| `highlevel/data` | 1 | ARCHIVE | None | 5 | Single D file; no demonstrated data capability |
| `baselevel/uim` | 1 | REPLACE | successor exports | 5 | Legacy aggregate entry point; no migration |
| `highlevel/uim` | 1 | REPLACE | successor exports | 5 | Legacy aggregate entry point; no migration |
| `infralevel/source` | 1 | REPLACE | successor exports | 5 | Legacy aggregate entry point; no migration |
| `lowlevel/uim` | 1 | REPLACE | successor exports | 5 | Legacy aggregate entry point; no migration |
| `platformlevel/uim` | 1 | REPLACE | successor exports | 5 | Legacy aggregate entry point; no migration |
| `source/uim` | 1 | REPLACE | successor exports | 5 | Legacy aggregate entry point; no migration |

## Confirmed decisions from implementation review

| Legacy source | Successor / target | Decision |
|---|---|---|
| baselevel/core/uim/core/extras/bitmap.d (DImage) | Foundation types/images/raster.d | Adapt row-major buffer, allocation, fromData, duplication, indexing and fill. No RGB duplication, GUI or codecs; current Foundation color structs stay canonical. Old code has unchecked multiplication, a no-op clear and public mutable backing array. New contract checks bounds, shape and overflow, copies supplied data, documents shallow struct assignment. |
| baselevel/core/uim/core/extras/csvhtml.d | Framework web/html/csv.d | Adapt CSV-to-table behavior. Replace demo, hard-coded sample, stdout and handwritten CSV splitting/escaping with std.csv.csvReader and existing HtmlTable. No new parser or HTML generator. |
| baselevel/core/uim/core/datatypes/datetime.d | Foundation types/datetime/systime.d; Framework core/datatypes/datetimes/{systime,timestamp}.d | Existing seconds, JS milliseconds, nanosecond and format helpers cover substantial behavior; avoid parallel copies. Legacy hnsecs vs Framework nanosecond distinction forbids silent alias. Review canonical timestamp ownership and overflow in subsequent batch. |
| baselevel/core/uim/core/web/html.d | Framework web/html/{element,attributes,tables}.d | Existing builders escape text; do not copy unsafe raw attribute concatenation. |
| infralevel/http/uim/http/enumerations/samesite.d | Framework web/http/cookies.d | Legacy converter returns NONE unconditionally; existing cookie implementation handles explicit policies and Secure for None. Do not copy. |
| lowlevel/i18n/uim/i18n/helpers/functions.d | Foundation i18n (catalog, service, plural, formatting) | Legacy functions are TODOs returning null; do not migrate them. |
| infralevel/validations/uim/validations/helpers/validation.d | Foundation types/validation/values.d and core/validation.d | Do not blindly copy byte-count and Json coercion. Review explicit Unicode/length rule if needed. |
| Legacy UUID, collections, numeric, string, enum and error helpers | Foundation core, collections, numerics, strings, types, errors | Existing Phase 2 migration reports describe selected reviewed contracts; avoid reintroducing duplicates or Phobos wrappers. |

Search for DImage and Raster in Foundation returned no matches; Framework DImage results were unrelated candidate paths (CSS properties and backlog test), not a raster module in its tree. No CSV reader/convertCSVtoHTML successor was found in the target source inventory/search. Search is supplementary, not exhaustive.

## Identifiers and current PR dependencies

Foundation core canonical TypedIdentifier supports explicit string, integral and UUID representations and typed generators. Preserve leading zeros in text, integer zero, signed/unsigned distinctions, and UUID nominal tags. No new ID type, implicit coercion, or UUID-only policy. Existing contracts and import compatibility remain in place. Foundation main includes #68 identifier import tests. Separate follow-up: TypedIdentifier.value(T) directly assigns stored values while fromValue rejects empty text and nil UUID; review setter contract and regression tests before changing behavior. Framework #28 handles typed-ID JSON persistence, so do not edit the same converter or storage module in this batch.

Open PRs inspected by changed path:
- uim #3: previous audit/matrix; leave untouched.
- Framework #28: Use canonical Foundation typed IDs in JSON persistence; 3 changed files; no overlap with candidate web files.
- Framework #26: fix(core): align and enforce vibe.d 0.10.7 baseline; 4 changed files; no overlap with candidate web files.
- Framework #23: Prepare Framework release v26.12.2 (Phase 2.8.2); 5 changed files; no overlap with candidate web files.
- Framework #22: refactor(core): consolidate sort enum and color helpers; 2 changed files; no overlap with candidate web files.
- Framework #20: refactor(geo): adopt canonical Foundation geographic types; 5 changed files; no overlap with candidate web files.
- Framework #19: refactor(colors): adopt canonical Foundation color types; 4 changed files; no overlap with candidate web files.
- Framework #18: refactor(strings): eliminate duplicate basic string helpers; 3 changed files; no overlap with candidate web files.
- Framework #17: refactor(core): reuse Foundation Null defaults; 1 changed files; no overlap with candidate web files.

No Foundation open PR at snapshot. No automatic merge; compare fresh head and CI before merge.

## Tests and rollback

Both candidate slices retain original 2018–2025 Ozan Nurettin Süel Apache-2.0 notices. Add unit tests to existing subpackages, without new dependency or build configuration. Run Foundation `dub test :types --compiler=ldc2` and root tests; Framework `dub test :web --compiler=ldc2` and root tests; DMD and existing architecture/CI checks where configured. Local DUB/LDC binaries unavailable in authoring environment; GitHub workflow outcome must be verified. No legacy deletion or main edits. Rollback by reverting the relevant candidate commit; the two slices are independent.

Remaining: file/function-level review of all unreviewed packages, dependencies, usages, license exceptions and security behavior; prioritize portable validation/events/logging, then Framework persistence, web and lifecycle. Reconcile open framework PRs and existing Foundation dependency pins, rerun representative Neko/private ERP integration before release. Archive candidates are not deletion requests.

# UIM Base retirement — staged consolidation

## Decision and baseline (2026-12-20)

The owner approved dissolving uim-base after the useful functionality has
been migrated or replaced. Keep source, history, tags and license notices
accessible until all retirement checks pass. Prefer archiving rather than
deleting Git history; no physical deletion is part of this PR.

Pinned complete recursive Git trees (none truncated):
- Base: [8ac97beb1ffd88886f2afb9b337d7cfd2685ac96](https://github.com/UIMSolutions/uim-base/tree/8ac97beb1ffd88886f2afb9b337d7cfd2685ac96)
- Foundation: [9b3265966f396e0ce97302f1e6fa52f6ae244469](https://github.com/UIMSolutions/uim-foundation/tree/9b3265966f396e0ce97302f1e6fa52f6ae244469)
- Framework: [bf08cd07ff91843d77ff3b713b49e93c6ed4215a](https://github.com/UIMSolutions/uim-framework/tree/bf08cd07ff91843d77ff3b713b49e93c6ed4215a)

Base contains 2236 tracked files, of which
769 are D files (including tests, examples and nonstandard paths).
Unlike [the previous source-only inventory](uim-base-migration-2026-12-19.md),
this table includes every tracked D file. Matching paths and SHA equality
are candidate signals, not semantic equivalence. Compare identical paths in
Framework first, then identical blobs at other paths in Foundation/Framework.
Different or absent blobs do not prove functionality is missing. In remaining
cases, behavioral comparison and compatibility review are necessary.

| Area | D files | Identical Framework path/blob | Same Framework path, changed blob | Identical target blob elsewhere | No match by these rules | Ownership and pending disposition |
|---|---:|---:|---:|---:|---:|---|
| bim | 20 | 0 | 0 | 0 | 20 | Domain-specific: select BIM/IFC owner; preserve until disposition. |
| commands | 23 | 0 | 0 | 0 | 23 | Foundation oop/command; Framework routing/DI only if missing; audit registries. |
| compilers | 7 | 0 | 0 | 0 | 7 | Previously reviewed source is scaffolding; developer tools if useful. |
| core | 185 | 8 | 173 | 0 | 4 | Foundation portable utilities; Framework vibe/runtime bridges. Four doubles paths are renamed float duplicates (previous audit). |
| css | 5 | 0 | 0 | 0 | 5 | Framework web/css already implements model/building; review parser gaps; no duplicate model. |
| entities | 13 | 0 | 0 | 0 | 13 | Foundation identifiers/types and Framework service/entity/repository boundaries; check numeric, text and UUID contracts. |
| errors | 69 | 0 | 62 | 0 | 7 | Foundation typed errors; Framework rendering/transport; audit missing exception aliases. |
| events | 15 | 0 | 0 | 0 | 15 | Foundation Observer owns synchronous dispatch; one-shot support in this PR. Framework named JSON events, UDA subscriptions and async runtime separately. |
| formatters | 13 | 0 | 0 | 0 | 13 | Framework oop/formatters; review unregistered source separately. |
| graphql | 8 | 0 | 0 | 0 | 8 | Framework or separate protocol library; validate schema/executor compatibility. |
| htmls | 73 | 0 | 0 | 0 | 73 | Framework web/html and UI5; compare renderers rather than copy hierarchy. |
| i18n | 4 | 0 | 1 | 0 | 3 | Foundation catalog/plural/locale; Framework gettext and loading. Legacy translator contract needs audit. |
| ini | 9 | 0 | 0 | 0 | 9 | Foundation ini model/codec; compare remaining file I/O and parser grammar. |
| jsons | 33 | 2 | 28 | 0 | 3 | Foundation JSON; Framework vibe/schema, JSON-RPC/JSON-LD; audit schema validator and moved modules. |
| numerical | 7 | 0 | 0 | 0 | 7 | Foundation checked numerical algorithms; review remaining estimators and public compatibility. |
| odata | 9 | 0 | 0 | 0 | 9 | Dedicated vibe-odata; only Framework integration adapters, no second protocol engine. |
| oop | 236 | 5 | 47 | 16 | 168 | Foundation composable patterns; Framework object/service adapters and moved/backlog patterns; audit differences. |
| plist | 9 | 0 | 0 | 0 | 9 | Framework oop/containers/plist already has model and JSON/XML adapters; audit differences and imports. |
| po | 3 | 0 | 0 | 0 | 3 | Framework i18n/formats/gettext.d already parses gettext; do not copy Base parser. |
| services | 17 | 0 | 0 | 0 | 17 | Framework service; compare lifecycle and repository contracts. |
| source | 2 | 0 | 1 | 0 | 1 | Legacy umbrella; no new consumers. Remove only after migration and verification. |
| yaml | 9 | 0 | 2 | 0 | 7 | Foundation YAML and Framework dyaml adapter; compare parse/serialize behavior. |
| Total | 769 | 15 | 314 | 16 | 424 | Inventory only; not a retirement approval. |

## Direct dependency screening

At the previous review (2026-12-19), root DUB manifests and available root DUB
selections were inspected for uim-foundation, uim-framework, uim-developer,
neko-platform, neko-erp, cloud-pfm, vibe-odata, vibe-desktop, uim-domains and uim.
No direct dependency named `uim-base` was found in those root manifests;
`uim-baselevel` in the legacy uim manifest is a distinct package.
That screening is not exhaustive evidence: verify current nested DUB projects,
build scripts, supported releases, external consumers and private repositories
before archiving. Search indexing and Git main alone do not prove non-use.

## Current migration: one-shot observer registrations

Base `events/dispatcher.d` provides priority callbacks, one-shot delivery,
propagation stop and vibe.d asynchronous fan-out. Base `events/listener.d`
marks a one-shot registration only after the callback returns; reentrant delivery
can invoke that callback again. Its async path also suppresses exceptions.
Do not transplant this dispatcher, Json payloads or vibe.d into Foundation.

Foundation's existing Observer is the canonical local synchronous primitive.
It already provides `publishUntil(event, stopRequested)`. This change adds
`subscribeOnce(handler, priority)`, retaining existing snapshot behavior,
stable equal-priority ordering, and the Foundation low-before-high convention.
One-shot registrations are consumed before invocation (including reentrancy
and failure). Unreached one-shot callbacks remain registered. This is an
intentional reliability difference from the Base dispatcher, not a byte-for-byte
compatibility claim. Exceptions propagate. No new dependency or protocol.

Framework must separately decide whether it needs a compatibility adapter for
the old named dispatcher; map legacy high-before-low priorities to the
Foundation convention using widening before negation, preserve event name and
JSON payload at the integration boundary, and define observable async execution
and failure handling. Do not claim compatibility for asynchronous or UDA
dispatch until tested. No new Framework pin in this PR.

## Retirement gates

- [x] Inventory complete recursive trees at the baseline.
- [x] Root manifests screened at the preceding review.
- [x] Base PR #4 merged; exact main D workflow passed.
- [ ] Resolve remaining unique and changed source modules, plus examples,
  configuration, tests and docs; identify disposition for each nonempty area.
- [ ] Replace or retire legacy import paths and nested dependencies; check
  supported DUB releases and external consumers, not just Git main.
- [ ] Coordinate open Framework changes #33 and #36 with current main; run
  exact public ecosystem and private ERP candidate validation before merge.
- [ ] Validate target main commits and consumers using DMD/LDC/DUB/CI.
- [ ] Publish a verified migration notice linking replacement APIs and versions.
- [ ] Archive uim-base only after the previous gates pass. Keep Git history and
  releases available. Deletion is not required for architectural consolidation.

No deletion, new dependency on Base, or merger of an unvalidated candidate.
Local DUB/LDC are unavailable in the preparation environment.

## Checkpoint (2026-12-26)

The original source tree remains `8ac97beb1ffd88886f2afb9b337d7cfd2685ac96`.
Foundation main `9fa01d6529d700e43cf711de8f0483cee3488e57` has green CI and
Documentation. Framework main `d89861329edd32429b147b5e5681d065f8ab0b73` has
failed architecture/build/ecosystem workflows; an independent repair is
underway ([PR #51](https://github.com/UIMSolutions/uim-framework/pull/51)).
Prior Framework event/command/repository PR #37 and CSS PR #38 were merged on
2026-12-21; GraphQL syntax PR #39 was closed without merge. Do not quietly
reactivate the closed GraphQL proposal, change the existing Framework repair,
or archive Base while gates remain open.

Fresh exact-tree DUB manifest/selection screening (root and nested) found no
exact `uim-base` reference in all 103 readable files across nine current scoped
repositories. The old `uim` repository could not be retrieved, and the old Cloud
PfM name redirects to its successor; the successor's manifests were also
checked. This is not a scan of all external consumers, build scripts, imports,
release tags or every repository owned by UIMSolutions.

Further source dispositions:

- Numerics: remaining adaptive Simpson and Romberg code is offered in this
  Foundation candidate with checked budget/exhaustion contracts; see
  [migration specification](uim-base-adaptive-integration-migration.md).
  Forward and second differences and Monte Carlo remain separately pending.
- Compilers: all seven tracked D files are empty package declarations or
  import-only reexports. Retire this scaffolding; no compiler functionality to
  copy into Developer Tools. Preserve history.
- Formatters: all 13 tracked modules have corresponding Framework OOP paths.
  The legacy default formatter is an identity function, interfaces and mixin
  roles already exist. The old factory/directory/list/set/registry are generic
  specializations; use the existing Foundation Registry and Framework
  formatter/factory where needed, rather than revive an implicit registry.
  No behavior-specific formatter implementation was found. Legacy class names
  and tests are not promised source-compatible; verify actual consumers.
- INI: existing strict Foundation model and codec have explicit grammar and
  migration decisions; do not reinstate silent conversion defaults, malformed
  line skipping or comment truncation. File I/O is caller/framework-owned.
- HTML: Base actually includes a separate `htmls` area (71 source D files plus
  an example and umbrella); its renderer and individual element behavior must
  still be audited against Framework web/html. The prior review of the two
  HTML-named error modules does not complete this separate area.
- OData: dedicated vibe-odata owns the protocol. Its Query, typed client,
  EDM-aware filter parser, entity key/store and generic HTTP client already
  cover many Base roles; remaining client option forwarding and compatibility
  need review in that repository, not a second engine in Framework.
- BIM: 20 Base source modules in a standalone package, unregistered by the
  root Base DUB manifest. It contains domain geometry/element/property models,
  entwined with old UIMObject/JSON and UUID generation. Domain ownership and
  model validation remain open; do not activate in the portable Foundation or
  claim IFC compatibility. Preserve source/history until disposition.

The migration is staged: the current branch contains changes only to
Foundation numerics and documentation. No existing tests removed, no Base
archive/deletion, no broad dependency/pin changes. The previous retirement
tracker #83 is closed; the unresolved retirement gates above still apply.

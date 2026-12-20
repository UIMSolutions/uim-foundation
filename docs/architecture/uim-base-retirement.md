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

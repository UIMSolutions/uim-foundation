# UIM Base inventory and staged migration — 2026-12-19

## Reproducible baseline
- [uim-base main `f9b94257c6d14305c1091f103fb99d6613f17ff5`](https://github.com/UIMSolutions/uim-base/tree/f9b94257c6d14305c1091f103fb99d6613f17ff5); complete Git tree (not truncated).
- [uim-foundation main `d31abb1aaf8f8dfc14eb0675c50cb444104cc613`](https://github.com/UIMSolutions/uim-foundation/tree/d31abb1aaf8f8dfc14eb0675c50cb444104cc613).
- [uim-framework main `d7c273ca8a88388d20f68ac801f1a4589ed067bb`](https://github.com/UIMSolutions/uim-framework/tree/d7c273ca8a88388d20f68ac801f1a4589ed067bb); open PRs #33 (timestamp/cache) and #34 (service identifiers). Keep their pins and validation independent. Base #1 is an unrelated draft.

Inventory: 2234 tracked files, 769 D files. This table counts the 687 D files under `source/uim/` or `<package>/source/uim/`; it excludes examples, tests outside source, and unusual/unpackaged paths (including formatters). 289 have the same relative path in one of the active targets (allowing the `uim.foundation` namespace insertion), 10 have an identical Git blob anywhere in the active target source roots. The latter is not evidence that the remaining files implement distinct functionality. This is a path/blob inventory, **not** a completed semantic review of every module; the destinations below are triage decisions.

| Base area | D source files | Path match | Identical blob | Proposed ownership / disposition |
|---|---:|---:|---:|---|
| bim | 20 | 0 | 0 | Domain-specific BIM/IFC; keep outside Foundation/Framework until a domain package is chosen. |
| commands | 23 | 0 | 0 | Foundation wraps portable commands (oop/command); Framework command routing/DI if genuinely missing. Review, do not copy registry wholesale. |
| compilers | 6 | 0 | 0 | Scaffolding; developer tooling rather than Foundation, investigate separately. |
| core | 185 | 181 | 8 | Foundation core/collections/strings/types/numerics already own portable primitives; Framework core owns vibe JSON and runtime bridges. Four absent doubles modules are proven renamed duplicates (below). Review changed matched modules by contract. |
| css | 4 | 0 | 0 | Framework web/css already implements CSS model/building; review parser gaps later, no parallel CSS type system. |
| entities | 10 | 0 | 0 | Foundation typed identifiers/validation and Framework service/entity/repository boundaries; coordinate #34, do not reintroduce generic legacy entity stack. |
| errors | 68 | 62 | 0 | Foundation errors; Framework errors transport/adapters. Reuse newer implementations; contract audit pending. |
| events | 11 | 0 | 0 | Foundation oop/observer and command contracts; Framework service-level dispatch and transport adapters if missing. Review event semantics, not wholesale copy. |
| graphql | 7 | 0 | 0 | Protocol-specific: Framework adapter or dedicated GraphQL package; defer review of schema/executor compatibility. |
| htmls | 71 | 0 | 0 | Framework web/html, UI5; compare rendering rather than port old hierarchy wholesale. |
| i18n | 3 | 2 | 0 | Foundation catalog, plural, locale; Framework gettext and transport loading. Compare translator API before compatibility adapter. |
| ini | 9 | 0 | 0 | Possible Foundation portable format model/parser; existing base parser depends on UIMObject and file I/O. Review grammar, isolate I/O, and check dedicated packages first. |
| jsons | 32 | 30 | 2 | Foundation portable JSON, Framework JSON-LD/RPC/schema and vibe adapters; review existing same-path successors. No parallel protocol engines. |
| numerical | 6 | 0 | 0 | Foundation numerics. Migrate selected integration/root algorithms in this PR; defer vector/matrix/statistics until API and mutation/singularity review. |
| odata | 6 | 0 | 0 | Prefer existing dedicated vibe-odata package; Framework integration only, not a second protocol stack. |
| oop | 193 | 11 | 0 | Foundation portable patterns; Framework legacy object/service abstractions and compatibility. Review moved patterns, not direct-path-only copying. |
| plist | 6 | 0 | 0 | Framework oop/containers/plist already has property-list model and JSON/XML adapters; audit differences later. |
| po | 2 | 0 | 0 | Framework i18n/formats/gettext.d implements PO decoding/catalog loading; no duplicate parser now. |
| services | 16 | 0 | 0 | Framework service and ecosystem migration; compare active interfaces and lifecycle, avoid duplicated services stack. |
| source | 2 | 1 | 0 | Umbrella legacy root; retain until consumers migrated. |
| yaml | 7 | 2 | 0 | Foundation yaml model/parser/serializer; Framework dyaml bridge. Review behavior, do not add dependency to Foundation. |

## Verified migration slice
Source `numerical/source/uim/numerical/integration.d` and `solvers.d` contain deterministic algorithms not present in the Foundation numerics exports. Original Apache-2.0 notices retained. No new dependency; existing numerics package and DMD/LDC workflows cover all new source.

| Existing API (uim-base) | Foundation replacement | Decision |
|---|---|---|
| `trapezoid(f,a,b,n)` | `tryTrapezoid(f,a,b,n,result)` | Migrate; validate positive count, finite inputs/samples/output, descending/equal interval, collapsed sampling. |
| `simpson(f,a,b,n)` | `trySimpson(f,a,b,n,result)` | Migrate; check nonzero even panel count at runtime, not only an assertion. |
| `derivativeCentral(f,x,h)` | `tryCentralDerivative(f,x,h,result)` | Migrate; reject collapsed coordinates and invalid step; use actual representable separation. |
| `bisection(f,a,b,tol,maxIter)` | `tryBisection(f,a,b,tol,maxIter,result)` | Migrate; endpoint roots valid, compare signs without multiplication, bounded iterations and explicit nonconvergence. |
| `adaptiveSimpson`, `romberg` | — | Defer; exhaustion silently returns an estimate, Romberg fixed table requires hard bounds. |
| `derivative`, `secondDerivative` | — | Defer; step semantics, rounding and uneven representable coordinates need independent tests. |
| `monteCarloIntegration` | — | Defer; needs an explicit injected RNG and evaluation budget, not hidden global randomness. |
| Other solver/vector/matrix/statistics functions | — | Defer; singular systems, zero pivots, convergence, input aliasing and Phobos overlap need review. |

All selected APIs return a boolean and reset output to NaN on numerical failure; callers must check the boolean. Callback exceptions propagate. These are bounded-work double-precision approximations, not exact/financial arithmetic or guaranteed convergence for arbitrary functions. Bisection assumes continuity; integration uses fixed panel counts rather than an error-bound guarantee. Wider intermediate precision varies by platform.

## Confirmed renamed duplicates (do not migrate)
The four absent relative paths in Base core's JSON doubles family — `count.d`, `filter.d`, `remove.d`, `typecheck.d` — were compared with Framework's corresponding `core/source/uim/core/datatypes/jsons/types/floats/` files. They are identical after removing comments, whitespace, module declaration and substituting Double/double with Float/float. Both classify the same vibe JSON `Json.Type.float_`; Framework keeps `getDouble` for access. Use existing float APIs for new code; no second implementation or Foundation transport dependency. If a downstream consumer needs old names, verify compatibility aliases separately.

Framework's active gettext implementation and CSS package were inspected for ownership; a full behavioral comparison of Base formats remains pending.

## Integration and source retirement gates
1. Validate this exact Foundation PR via existing architecture, DMD and LDC CI; do not merge on static review alone.
2. Keep `uim-base` source and standalone examples intact until the Foundation candidate is merged, compatibility mapping is validated, and a compatible Foundation dependency is available. If retaining legacy numerical signatures, use thin adapters that explicitly translate checked failures; do not silently change behavior or duplicate algorithms. Do not copy the whole old numerical package or depend on Framework from Foundation.
3. Evaluate Framework-only gaps after PRs #33/#34 stabilize; port protocol/UI/runtime adapters, not portable algorithm copies. Pin the verified Foundation revision only in the coordinated integration.
4. Resolve the remaining semantic audits, including nonstandard/unpackaged paths and examples, before removing source or retiring the repository.

No legacy repository or source deletion in this slice. Local DUB/DMD/LDC are unavailable in the preparation environment; the runtime and architecture CI results remain the acceptance gate.

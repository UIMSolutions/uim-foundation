# Release 0.2.0 checklist

Status as of 2026-12-21: **release candidate validated; stable publication pending**.

## Verified baseline

- Last non-prerelease: [v0.1.1](https://github.com/UIMSolutions/uim-foundation/releases/tag/v0.1.1), commit `18c416ec05e2a773bf5af3b1cc98e59dd1e175f2`.
- Published RC: [v0.2.0-rc.1](https://github.com/UIMSolutions/uim-foundation/releases/tag/v0.2.0-rc.1), commit `06926f450a178837e62331c3e37225e69af67bdd`. Never move the published tag.
- [Foundation DUB registry](https://code.dlang.org/packages/uim-foundation) lists the RC and 16 subpackages.
- The historic source constant `foundationVersion` is the architecture baseline 0.1.0, not a package-version contract.

## Evidence for the RC

- [x] [Foundation CI](https://github.com/UIMSolutions/uim-foundation/actions/runs/50831106328) (LDC/DMD/architecture) and [documentation](https://github.com/UIMSolutions/uim-foundation/actions/runs/50831106242) succeeded for the exact RC commit.
- [x] [Framework PR #47](https://github.com/UIMSolutions/uim-framework/pull/47), head `d9866248c85aca4fa322964d89e8e4916225d0d8`, passed 15/15 workflows; [registry workflow](https://github.com/UIMSolutions/uim-framework/actions/runs/50860423069) successfully resolved exact 0.2.0-rc.1 and ran a standalone Foundation fixture, Framework build/consumer, and pinned public Neko Platform open build/test.
- [x] The existing Framework public ecosystem workflow with all four platform configurations passed with the immutable Git pin, not the registry version.
- [x] Reviewed identifier representation policy and explicit source-compatibility limitations; see [changelog](../CHANGELOG.md) and [identifier consolidation](architecture/identifier-consolidation-0.1.md).

## Before publication

- [ ] Review and merge this release-documentation change; check exact merged Foundation main CI and documentation.
- [ ] Confirm candidate-to-release Git tree diff: documentation-only is expected. If source, manifests or build configuration change, repeat appropriate consumer validation using a new candidate; do not move the old RC tag.
- [ ] Review Framework PR #47 and verify exact merged main CI. The RC test is confined to disposable manifests; no production dependency pin changed.
- [ ] Review changelog compatibility caveats, downstream persisted/reflected type names and migration constraints; no binary ABI or universal storage compatibility promise.
- [ ] Obtain maintainer approval for stable v0.2.0; tag only a verified exact main commit. Do not reuse existing tags.

## After publication

- [ ] Verify the stable Git tag and DUB registry availability, resolving the exact stable version from a clean cache without Git/path fallback.
- [ ] Open a separate Framework PR switching to the verified stable Foundation dependency and adapt the registry workflow as necessary. Validate the actual dependency graph, Framework root and consumer, all applicable public CI and platform integration before merge.
- [ ] Verify the merged Framework main and plan its next version; do not reuse v26.12.2.

The owner excludes documenter, sueelx and neko-erp from this migration validation. The evidence covers the public pinned snapshots described above, not all external consumers or private ERP. Do not delete the archived UIM legacy repository. No new release, dependency change or security certification is implied by this checklist.

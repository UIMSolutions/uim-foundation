# Release 0.2.0 record

Status as of 2026-12-21: **stable published and registry integration validated**.

## Verified baseline

- Previous non-prerelease: [v0.1.1](https://github.com/UIMSolutions/uim-foundation/releases/tag/v0.1.1), commit `18c416ec05e2a773bf5af3b1cc98e59dd1e175f2`.
- Published RC: [v0.2.0-rc.1](https://github.com/UIMSolutions/uim-foundation/releases/tag/v0.2.0-rc.1), commit `06926f450a178837e62331c3e37225e69af67bdd`. Never move the published tag.
- [Stable v0.2.0](https://github.com/UIMSolutions/uim-foundation/releases/tag/v0.2.0), commit `82194d7d66cd80730dcd98143201b765f42ded7d`, published 2026-12-21 19:39 UTC. Never move the published tag.
- [Foundation DUB registry](https://code.dlang.org/packages/uim-foundation) lists the stable version and all 16 subpackages.
- The historic source constant `foundationVersion` is the architecture baseline 0.1.0, not a package-version contract.

## Evidence for the RC

- [x] [Foundation CI](https://github.com/UIMSolutions/uim-foundation/actions/runs/50831106328) (LDC/DMD/architecture) and [documentation](https://github.com/UIMSolutions/uim-foundation/actions/runs/50831106242) succeeded for the exact RC commit.
- [x] [Framework PR #47](https://github.com/UIMSolutions/uim-framework/pull/47), head `d9866248c85aca4fa322964d89e8e4916225d0d8`, passed 15/15 workflows; [registry workflow](https://github.com/UIMSolutions/uim-framework/actions/runs/50860423069) successfully resolved exact 0.2.0-rc.1 and ran a standalone Foundation fixture, Framework build/consumer, and pinned public Neko Platform open build/test.
- [x] The existing Framework public ecosystem workflow with all four platform configurations passed with the immutable Git pin, not the registry version.
- [x] Reviewed identifier representation policy and explicit source-compatibility limitations; see [changelog](../CHANGELOG.md) and [identifier consolidation](architecture/identifier-consolidation-0.1.md).

## Stable publication and verification

- [x] [Foundation main CI](https://github.com/UIMSolutions/uim-foundation/actions/runs/50878553362) (LDC/DMD/architecture) and [documentation deployment](https://github.com/UIMSolutions/uim-foundation/actions/runs/50878553515) succeeded for the exact stable tag commit.
- [x] [RC-to-stable comparison](https://github.com/UIMSolutions/uim-foundation/compare/v0.2.0-rc.1...v0.2.0) changes only five Markdown files; no source, manifests or build configuration changed.
- [x] [Stable Foundation registry workflow](https://github.com/UIMSolutions/uim-framework/actions/runs/50881490485) verified the Git tag, isolated cache, exact 0.2.0 registry resolution, standalone Foundation fixture, Framework build and public consumer, and public platform open configuration.
- [x] Framework [PR #48](https://github.com/UIMSolutions/uim-framework/pull/48) switched the committed dependency to exact Foundation 0.2.0. It was merged before Foundation publication; dependency resolution initially failed. After stable registry indexing, failed jobs were selectively rerun. The verified unchanged Framework main `59b365b12605bd8ceabf7a5263a6b0ac0d18f6bd` completed all 15 push workflows successfully, including [Ecosystem](https://github.com/UIMSolutions/uim-framework/actions/runs/50881490290). See the [incident resolution and release gate](https://github.com/UIMSolutions/uim-framework/pull/48#issuecomment-7926906331).
- [x] Framework [v26.12.3-rc.1](https://github.com/UIMSolutions/uim-framework/releases/tag/v26.12.3-rc.1) was published at that exact Framework commit and verified in DUB metadata.

## Remaining follow-up

- Validate the published Framework package in an independent DUB consumer and publish a stable Framework version only after success; this is a Framework release gate, not a pending Foundation publication gate.
- Maintain the compatibility policy: recompile consumers, review downstream persisted/reflected type names and migration constraints; no binary ABI or universal storage compatibility promise.
- Future release sequence: validate exact candidate, publish Foundation first, confirm registry indexing, validate the Framework dependency PR before merge. Do not move existing tags.

The owner excludes documenter, sueelx and neko-erp from this migration validation. The evidence covers the public pinned snapshots described above, not all external consumers or private ERP. Do not delete the archived UIM legacy repository. This record documents evidence, not universal compatibility or security certification. Documentation corrections on main do not alter the published release.

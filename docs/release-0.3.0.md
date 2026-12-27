# Proposed release 0.3.0

Status: **unpublished; release preparation, 2026-12-27**.

## Scope and version decision

The published baseline is [v0.2.0](https://github.com/UIMSolutions/uim-foundation/releases/tag/v0.2.0) at `82194d7d66cd80730dcd98143201b765f42ded7d`. The [exact delta to the validated main baseline](https://github.com/UIMSolutions/uim-foundation/compare/v0.2.0...c6b007a28132135d3bbbda3d3254a889f5bdcfce) adds public numerical APIs (additive minor version proposed), a CI coverage guard and documentation. No runtime dependency or identifier API change is present in that comparison.

- [PR #93](https://github.com/UIMSolutions/uim-foundation/pull/93): checked adaptive Simpson and Romberg algorithms in the existing numerics package and umbrella. See [specific failure and budget contracts](architecture/uim-base-adaptive-integration-migration.md). No hidden randomness, no partial result on failure, no legacy class hierarchy, no claim of certified numerical error bounds.
- [PR #92](https://github.com/UIMSolutions/uim-foundation/pull/92): literal-command CI guard for the root and 16 registered subpackages; five Python regression tests. It does not replace actual DUB build/test execution.
- Preserve Apache-2.0 attribution, source-only rebuild expectations, explicit numeric/text/UUID/composite assignment and codec boundaries. Do not reinterpret the historic `foundationVersion` architecture-baseline constant as the DUB package version.

## Evidence and gate checklist

- [x] Exact source baseline `c6b007a28132135d3bbbda3d3254a889f5bdcfce`: [Foundation CI](https://github.com/UIMSolutions/uim-foundation/actions/runs/52088234053) and [documentation](https://github.com/UIMSolutions/uim-foundation/actions/runs/52088234029) successful.
- [x] Review changes against the published 0.2.0 tree; no new runtime dependency, identifier migration or deletion of previous API definitions observed in this delta.
- [ ] Review and merge this release-documentation PR after exact candidate CI; record its actual main SHA and successful main workflows. If source changes meanwhile, repeat delta review and CI before designating a release candidate.
- [ ] Validate an isolated consumer using the exact candidate (DUB/LDC) and new numerical APIs, plus existing text/numeric/UUID/composite ID behavior.
- [ ] Maintainer approves version and publishes immutable lowercase candidate tag `v0.3.0-rc.1` on the exact validated commit. Verify DUB indexing, version-to-SHA mapping, 16 subpackages and isolated registry-only consumer resolution.
- [ ] Validate Framework's exact candidate with this Foundation release, including public ecosystem and private ERP contract using an explicit candidate pin in a test-only context. Do not change production dependencies before stable registry availability.
- [ ] Publish stable `v0.3.0` only after candidate evidence and exact revision comparison; verify registry SHA, isolated DUB resolution and consumer execution. Never move an existing tag.
- [ ] Framework candidate adopts exact stable Foundation `0.3.0` only after registry indexing succeeds; complete DMD/LDC, architecture, public ecosystem, private ERP and downstream validation. Then prepare the next Framework release independently. No automatic downstream pin changes or publication.

No certification, universal compatibility, legacy repository deletion or release publication is asserted by this record. Existing Foundation 0.2.0 and Framework 26.12.3 remain the published consumer baseline until a verified replacement is available.

## Repeatable standalone registry gate

The manual [Foundation published registry validation](../.github/workflows/foundation-release-registry.yml) accepts the exact published version and immutable SHA. It verifies tag and DUB metadata, all 16 registered subpackages, an isolated registry-only aggregate graph and executes a consumer importing the new numerics umbrella and existing identifier contracts. It changes no Framework or ERP pin. Run first for the indexed RC and then the stable release. This is separate from the Framework workflow tied to its approved production Foundation pin. It is not a successful registry validation until the actual run completes.

# Release 0.1.0 checklist

- [x] Consolidation batches 1–39 implemented.
- [x] Release candidate version constant 0.1.0.
- [x] Changelog and compatibility policy prepared.
- [x] Manifest graph validation and documentation pipeline configured.
- [ ] Release PR CI green on LDC/DMD, hygiene and documentation.
- [ ] Merge release preparation into develop.
- [ ] Review develop-to-main PR including any independent main changes.
- [ ] Main CI and Pages deployment successful (repository Pages source must be GitHub Actions).
- [ ] Create v0.1.0 tag on verified main commit, publish GitHub release.
- [ ] Verify DUB package resolution from published tag; register separately if desired.

Release notes: use CHANGELOG.md. Tag only after all main checks succeed. No release or registry publication is implied by this checklist.

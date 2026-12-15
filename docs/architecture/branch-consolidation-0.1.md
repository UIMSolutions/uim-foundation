# Branch consolidation

Integrate main (1abb555) and cumulative batch 31 (48a9a72), retaining both APIs. Root manifest and CI cover all 13 packages. Existing arrays/maps modules moved into package submodules with public reexports to avoid duplicate D module names. Core exports combined. Preserve main-only files and batch-only files. No API deduplication yet; overlapping concepts in core/errors, core/strings and numerics/types are future compatibility work. No force push.

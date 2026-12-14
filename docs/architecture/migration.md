# Migration from UIM Framework

No existing code has been moved by the bootstrap.

1. Inventory uim-framework:core modules, imports, tests and consumers. Classify portable, transport-specific and mixed.
2. Extract small pure modules first; replace vibe.d-specific types with explicit neutral contracts only where required.
3. Preserve original license notices and record source commit/path for migrated code.
4. Test behavior and edge cases with LDC and DMD. Compare old/new public API and compile representative consumers.
5. Introduce forwarding modules in Framework in a separate PR using a pinned Foundation release or reviewed development reference.
6. Only remove original implementations after compatibility checks pass. Avoid two independent implementations of the same API.
7. Migrate OOP, transport-neutral errors, data formats and other packages in dependency order.

No changes to Framework main are part of this bootstrap.

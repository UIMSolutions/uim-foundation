# Legacy migration — JSON document revision selection

Legacy baseline `62ca6be30b0e44ec542df46ab64c1aba9af0189f`, Foundation baseline `cdcfcb17f6e28b75f5e12ebcea9258368fcac152`, Framework baseline `d7c273ca8a88388d20f68ac801f1a4589ed067bb`.

| Legacy behavior | Decision |
|---|---|
| `infralevel/jsonbases/uim/jsonbases/helpers/versions.d`: JSON selector overload | Adapt as `matchesDocumentFields` using Foundation's existing `tryMember` and `jsonEqual`; reject empty selectors and distinguish missing from explicit null. No duplicate equality implementation. |
| String-map selector | Do not migrate implicit stringification of scalars/objects; use explicit JSON values. |
| `lastVersion` / `oneVersion` | Adapt as `tryLatestDocumentVersion` with a required exact wire ID. The legacy loops failed to assign the selected higher revision and did not scope the search to one document. |
| UUID and size_t version check | No UUID-only assumption and no zero sentinel. Use typed integral/text/UUID wire values, ulong revision, strict nonnegative whole numbers. UUID strings compare literally; caller supplies canonical UUID text if required. |
| `versionPath`, folder/version mixins | Do not copy. Legacy path logic hardcodes revision 1 in the present-fields branch and performs unchecked path concatenation. Storage, tenant isolation and file handling remain Framework concerns. |
| FIFO/LIFO and retry strategy stubs | No meaningful implementation to migrate; existing D containers or upstream facilities first. |

The JSON selector is exact for each top-level member, not deep subset matching; it inherits existing logical JSON numeric equality. Revision selection restricts ID and revision values to integers or nonempty ID strings, preserving text/numeric distinction and leading zeroes; ignores unrelated documents, rejects malformed revisions for the selected ID and duplicate greatest revision, preserves output on failure. No implicit UUID parsing or authorization. The result uses ordinary JSONValue reference semantics; clone explicitly if isolation is required. No dependency or DUB manifest changes.

Tests cover logical equality, null/missing fields, malformed and empty selectors, unsorted revisions, numeric/text/UUID ID separation, zero, signed/unsigned extremes, invalid revisions and ambiguous maximum. Existing Foundation DMD/LDC/architecture/docs CI required. Foundation #79 merged while this batch was prepared; only numerics and its documentation changed, no overlapping paths. Framework #33 stays on its tested immutable Foundation pin until private validation. No legacy deletion.

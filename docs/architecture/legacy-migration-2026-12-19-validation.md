# Legacy consolidation — batch 4: text length validation

Foundation baseline ee13b67c164dd9a2cf42f7b632cb096243fe2609, Framework baseline 6007f6828ad97e0de6431dfbc2ec8bef4718ee5d. Legacy source: [uim@62ca6be/infralevel/validations/uim/validations/helpers/validation.d](https://github.com/UIMSolutions/uim/blob/62ca6be30b0e44ec542df46ab64c1aba9af0189f/infralevel/validations/uim/validations/helpers/validation.d). Repository Apache-2.0 applies; existing Foundation notices retained.

| Behavior | Decision |
|---|---|
| Inclusive legacy lengthBetween | Adapt to Foundation core.validation.textLengthBetween with explicit Unicode scalar contract. |
| Legacy byte count | Do not silently use byte length for human text. Use string.length if a wire/storage byte limit is intended. |
| Legacy JSON scalar coercion | Not migrated. Transport-specific conversion stays outside Foundation validation. |
| EMF private textLength | Replace private validate/count loop with the shared unicodeScalarLength (Phobos validate and count); evaluate once when both length constraints exist. Preserve existing issue codes and invalid UTF exception behavior. |
| Legacy DValidationRule process | Placeholder, defer; no unimplemented framework or duplicate validation result. |

New functions have no external dependencies. Inclusive size_t bounds, enforce reversed range, count spaces/combining marks/NUL, no normalization, no grapheme segmentation. Invalid UTF-8 rejected even when a short-circuit length comparison could otherwise return false. Use the existing ValidationResult types for report aggregation. Export through core and root. Unit tests cover ASCII, multi-byte characters, supplementary code points, combining marks, boundaries, malformed UTF-8, invalid range, and public entry points; EMF validates the same contract. No changes to identifier or persistence semantics.

Framework main architecture failed because core manifest declares ~main and architecture contract still expects an immutable pin. PR #31 addresses pin and typed JSON; PR #30 restores string facades. Do not start a competing pin change. Prior Foundation timestamp PR #72 passed LDC, DMD, architecture and documentation on its exact head and was marked ready for review, not merged. This batch does not overlap its files. CI required before merge. No legacy deletion.

# uim-foundation:json

Experimental Phobos JSON adapter. Dependencies are internal Foundation types/errors/reflection only. Decimal values encode as strings, UUID identifiers as strings, quantities as value/unit objects. ErrorInfo has explicit encode-only mapping; producer must approve message disclosure. Opt-in reflection mapping supports public struct fields. Generic JSON numbers retain Phobos numeric limitations. Parser byte limit defaults to 1 MiB; container nesting defaults to 64; duplicate-key policy follows Phobos and is not fully hardened for hostile inputs. No canonical JSON guarantee. See [JSON specification](../docs/architecture/json-specification-0.1.md).

Build/test: `dub build :json --compiler=ldc2`, `dub test :json --compiler=ldc2`.

See [Mapping Specification 0.1](../docs/architecture/json-mapping-specification-0.1.md). Every mapped struct requires @JsonObject; @JsonIgnore excludes fields, @JsonRequired requires presence, @FieldName renames fields. Unknown keys rejected; missing optional fields retain defaults. Never annotate sensitive domain objects without reviewing fields. No invariant validation on construction; use DTOs and explicit domain conversion.

## Document operations

JSON Pointer string form, six JSON Patch operations and Merge Patch. Patches return isolated document copies. Root remove and moving root to a descendant are rejected. Numeric tests operate on Phobos-representable numbers. See [Document Operations Specification](../docs/architecture/json-document-operations-0.1.md). Operation/depth limits are not memory budgets; only use bounded trusted documents or enforce additional application limits.

## Schema validation

`validateSchema(instance, schema)` returns Foundation ValidationResult with JSON Pointer paths. Explicit supported subset; unknown keywords and invalid schemas throw. See [Schema subset 0.1](../docs/architecture/json-schema-specification-0.1.md). No full draft compliance or untrusted schema guarantee.

## Schema generation

`generateSchema!T()` derives a schema from opt-in JSON DTOs, with six constraint UDAs. Generated schemas use the existing validator subset. Decimal and identifier strings receive structural constraints only; decoding remains mandatory. See [Schema Generation 0.1](../docs/architecture/json-schema-generation-0.1.md).

# uim-foundation:json

Experimental Phobos JSON adapter. Dependencies are internal Foundation types/errors/reflection only. Decimal values encode as strings, UUID identifiers as strings, quantities as value/unit objects. ErrorInfo has explicit encode-only mapping; producer must approve message disclosure. Opt-in reflection mapping supports public struct fields. Generic JSON numbers retain Phobos numeric limitations. Parser byte limit defaults to 1 MiB; container nesting defaults to 64; duplicate-key policy follows Phobos and is not fully hardened for hostile inputs. No canonical JSON guarantee. See [JSON specification](../docs/architecture/json-specification-0.1.md).

Build/test: `dub build :json --compiler=ldc2`, `dub test :json --compiler=ldc2`.

See [Mapping Specification 0.1](../docs/architecture/json-mapping-specification-0.1.md). Every mapped struct requires @JsonObject; @JsonIgnore excludes fields, @JsonRequired requires presence, @FieldName renames fields. Unknown keys rejected; missing optional fields retain defaults. Never annotate sensitive domain objects without reviewing fields. No invariant validation on construction; use DTOs and explicit domain conversion.

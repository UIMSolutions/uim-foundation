# uim-foundation:json

Experimental Phobos JSON adapter. Dependencies are internal Foundation types/errors only. Decimal values encode as strings, UUID identifiers as strings, quantities as value/unit objects. ErrorInfo has explicit encode-only mapping; producer must approve message disclosure. No automatic reflection serialization yet. Generic JSON numbers retain Phobos numeric limitations. Parser byte limit defaults to 1 MiB; nesting/duplicate-key policy follows Phobos and is not hardened for hostile inputs. No canonical JSON guarantee. See [JSON specification](../docs/architecture/json-specification-0.1.md).

Build/test: `dub build :json --compiler=ldc2`, `dub test :json --compiler=ldc2`.

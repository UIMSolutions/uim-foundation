# uim-foundation:emf

Experimental transport-neutral Entity Management Framework: explicit opt-in struct models, field metadata, single/composite identity descriptions and instance-local registry. No universal base class, persistence, HTTP or UI dependency. See [EMF specification](../docs/architecture/emf-specification-0.1.md).

Build/test: `dub build :emf --compiler=ldc2`, `dub test :emf --compiler=ldc2`.

Entity validation: explicit validateEntity, validateUpdate and validateWith; transport-neutral Entity* constraints, Foundation ValidationResult, exact numeric comparisons. Raw integer keys include zero; typed identifiers retain explicit assignment state. See [validation specification](../docs/architecture/emf-validation-specification-0.1.md) and [Base entity migration mapping](../docs/architecture/uim-base-entity-validation-migration.md).

Relationships: typed identifier references, cardinality metadata, self-references and explicit registry validation. See [relationship specification](../docs/architecture/emf-relationships-specification-0.1.md).

Change tracking: isolated typed snapshots, field-level changes and explicit accept/delete lifecycle. See [change tracking specification](../docs/architecture/emf-change-tracking-specification-0.1.md).

Model catalog: runtime constraints, scale/unit metadata and deterministic JSON export. See [model catalog specification](../docs/architecture/emf-model-catalog-specification-0.1.md).

Model evolution: SHA-256 catalog fingerprint and structured descriptor differences. See [evolution specification](../docs/architecture/emf-model-evolution-specification-0.1.md).

Compatibility analysis: conservative descriptor policy with compatible, reviewRequired and breaking findings. See [compatibility specification](../docs/architecture/emf-model-compatibility-specification-0.1.md).

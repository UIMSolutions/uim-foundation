# uim-foundation:i18n

Experimental local translation catalogs, restricted locale tags, explicit fallback, named parameters, JSON/YAML catalog adapters. No OS locale, network or filesystem lookup. No third-party dependencies. See [I18N specification](../docs/architecture/i18n-specification-0.1.md).

Build/test: `dub build :i18n --compiler=ldc2`, `dub test :i18n --compiler=ldc2`.

Advanced: explicit catalog merging/comparison, integer cardinal plurals, deterministic limited locale formatting for integer, fixed decimal and date, 24-hour time. See [advanced specification](../docs/architecture/i18n-advanced-specification-0.1.md).

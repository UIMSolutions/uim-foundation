// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.emf.attributes;
/// Stable, application-defined qualified entity name, not a compiler type name.
struct Entity { string name; }
/// Presence/assignment intent; does not automatically validate a field.
struct Required {}
/// Translation key, not translated display text.
struct Label { string name; }
struct Description { string name; }
/// Metadata flag only; not an access-control mechanism.
struct ReadOnly {}
/// Exclude an implementation field from the exposed model metadata.
struct ModelIgnore {}
public import uim.foundation.reflection : Identity, FieldName;

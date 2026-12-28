// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.emf.relationships;
/// Cardinality from the owning entity's perspective. No implicit loading.
enum RelationshipKind { none, oneToOne, oneToMany, manyToOne, manyToMany, composition }
struct OneToOne { string target; }
struct OneToMany { string target; }
struct ManyToOne { string target; }
struct ManyToMany { string target; }
/// Composition of identity references; lifecycle semantics are not enforced.
struct Composition { string target; }
struct RelationshipMetadata {
    RelationshipKind kind;
    string target;
    string identifierTag;
    bool multiple;
    string identifierType;
}

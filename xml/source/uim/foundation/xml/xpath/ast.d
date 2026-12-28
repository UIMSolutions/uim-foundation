// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.xml.xpath.ast;
enum Axis { child, descendant }
enum PredicateKind { none, exists, equals, position }
struct Step {
    Axis axis;
    string name;
    PredicateKind predicate;
    string attribute;
    string expected;
    size_t position;
}
enum Projection { elements, text, attribute }
struct Path {
    bool absolute;
    Step[] steps;
    Projection projection;
    string attribute;
}

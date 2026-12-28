// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.emf.constraints;
struct EntityMinLength { size_t value; }
struct EntityMaxLength { size_t value; }
/// Exact signed integral bounds, including for fixed decimal and quantity values.
struct EntityMinimum { long value; }
struct EntityMaximum { long value; }
struct EntityNonNegative {}

/// Scalar descriptor: absent bounds are distinct from zero.
struct ConstraintMetadata {
    bool hasMinLength;
    size_t minLength;
    bool hasMaxLength;
    size_t maxLength;
    bool hasMinimum;
    long minimum;
    bool hasMaximum;
    long maximum;
    bool nonNegative;
}

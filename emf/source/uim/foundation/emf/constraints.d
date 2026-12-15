// SPDX-License-Identifier: Apache-2.0
module uim.foundation.emf.constraints;
struct EntityMinLength { size_t value; }
struct EntityMaxLength { size_t value; }
/// Exact signed integral bounds, including for fixed decimal and quantity values.
struct EntityMinimum { long value; }
struct EntityMaximum { long value; }
struct EntityNonNegative {}

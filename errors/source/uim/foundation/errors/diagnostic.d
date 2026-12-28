// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.errors.diagnostic;
import uim.foundation.errors.error : ErrorInfo;
/// Internal diagnostics, kept separate from externally mapped errors.
/// Consumers must apply disclosure policy before logging or serialization.
struct Diagnostic {
    ErrorInfo error;
    string component;
    string correlationId;
    string detail;
}

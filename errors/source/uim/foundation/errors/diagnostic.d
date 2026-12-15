// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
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

// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.errors;

public: 
    import uim.foundation.errors.error : ErrorCode, ErrorInfo, ErrorCategory, Severity;
    import uim.foundation.errors.result : Result, ResultState, UnitResult;
    import uim.foundation.errors.validation : ValidationIssue, ValidationResult;
    import uim.foundation.errors.exceptions : FoundationException;
    import uim.foundation.errors.diagnostic : Diagnostic;

    import uim.foundation.errors.compatibility : tryModernError, tryLegacyError, tryModernResult, tryLegacyResult, tryModernValidation, tryLegacyValidation;

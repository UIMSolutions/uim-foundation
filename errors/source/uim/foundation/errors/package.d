/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.errors;

public: 
    import uim.foundation.errors.error : ErrorCode, ErrorInfo, ErrorCategory, Severity;
    import uim.foundation.errors.result : Result, ResultState, UnitResult;
    import uim.foundation.errors.validation : ValidationIssue, ValidationResult;
    import uim.foundation.errors.exceptions : FoundationException;
    import uim.foundation.errors.diagnostic : Diagnostic;

    import uim.foundation.errors.compatibility : tryModernError, tryLegacyError, tryModernResult, tryLegacyResult, tryModernValidation, tryLegacyValidation;

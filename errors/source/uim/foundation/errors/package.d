module uim.foundation.errors;
public import uim.foundation.errors.error : ErrorCode, ErrorInfo, ErrorCategory, Severity;
public import uim.foundation.errors.result : Result, ResultState, UnitResult;
public import uim.foundation.errors.validation : ValidationIssue, ValidationResult;
public import uim.foundation.errors.exceptions : FoundationException;
public import uim.foundation.errors.diagnostic : Diagnostic;

public import uim.foundation.errors.compatibility : tryModernError, tryLegacyError, tryModernResult, tryLegacyResult, tryModernValidation, tryLegacyValidation;

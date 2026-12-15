// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.errors.compatibility;
import legacy = uim.foundation.core.errors;
import legacyResult = uim.foundation.core.result;
import uim.foundation.core.result : CoreResult = Result;
import legacyValidation = uim.foundation.core.validation;
import uim.foundation.errors.error : ErrorCode, ErrorInfo, ErrorCategory, Severity;
import uim.foundation.errors.result : Result, ResultState;
import uim.foundation.errors.validation : ValidationResult;

/// Strict conversion: reject unsupported categories and diagnostic context
/// rather than silently discarding data. Output remains unchanged on failure.
bool tryModernError(legacy.ErrorInfo source, ref ErrorInfo target){
    if(!source.isValid||source.context.operation.length||
        source.context.correlationId.length||source.issues.length)return false;
    ErrorCategory category;
    switch(source.category){
        case legacy.ErrorCategory.validation: category=ErrorCategory.validation;break;
        case legacy.ErrorCategory.notFound: category=ErrorCategory.notFound;break;
        case legacy.ErrorCategory.conflict: category=ErrorCategory.conflict;break;
        case legacy.ErrorCategory.unavailable: category=ErrorCategory.unavailable;break;
        case legacy.ErrorCategory.internal: category=ErrorCategory.internal;break;
        default:return false;
    }
    auto code=source.code.toString();
    if(code.length>128||!source.message.length)return false;
    target=ErrorInfo(ErrorCode(code),source.message,category,Severity.error);
    return true;
}
bool tryLegacyError(ErrorInfo source,ref legacy.ErrorInfo target){
    if(!source.isAssigned||source.severity!=Severity.error)return false;
    legacy.ErrorCategory category;
    switch(source.category){
        case ErrorCategory.validation:category=legacy.ErrorCategory.validation;break;
        case ErrorCategory.notFound:category=legacy.ErrorCategory.notFound;break;
        case ErrorCategory.conflict:category=legacy.ErrorCategory.conflict;break;
        case ErrorCategory.unavailable:category=legacy.ErrorCategory.unavailable;break;
        case ErrorCategory.internal:category=legacy.ErrorCategory.internal;break;
        default:return false;
    }
    legacy.ErrorCode code;
    legacy.ErrorInfo converted;
    if(!legacy.ErrorCode.tryCreate(source.code.value,code)||
        !legacy.ErrorInfo.tryCreate(code,category,source.message,converted))return false;
    target=converted;
    return true;
}
/// Explicit conversion of the three states. Unsupported failures reject.
bool tryModernResult(T)(CoreResult!(T,legacy.ErrorInfo) source,ref Result!T target){
    if(!source.isInitialized){target=Result!T.init;return true;}
    if(source.isOk){target=Result!T.success(source.value());return true;}
    ErrorInfo error;
    if(!tryModernError(source.error(),error))return false;
    target=Result!T.failure(error);return true;
}
bool tryLegacyResult(T)(Result!T source,ref CoreResult!(T,legacy.ErrorInfo) target){
    alias R=CoreResult!(T,legacy.ErrorInfo);
    if(source.state==ResultState.uninitialized){target=R.init;return true;}
    if(source.isSuccess){target=R.ok(source.value());return true;}
    legacy.ErrorInfo error;
    if(!tryLegacyError(source.error(),error))return false;
    target=R.err(error);return true;
}
/// Validation conversion assigns the validation category explicitly.
/// Preserve issue order, path text, code, message and blocking status.
bool tryModernValidation(legacyValidation.ValidationResult source,ref ValidationResult target){
    ValidationResult converted;
    foreach(issue;source.issues){
        if(!issue.code.length||issue.code.length>128)return false;
        foreach(c;issue.code)
            if(!((c>='a'&&c<='z')||(c>='A'&&c<='Z')||(c>='0'&&c<='9')||
                c=='.'||c=='_'||c=='-'))return false;
        Severity severity;
        switch(issue.severity){
            case legacyValidation.ValidationSeverity.error:severity=Severity.error;break;
            case legacyValidation.ValidationSeverity.warning:severity=Severity.warning;break;
            default:return false;
        }
        converted.add(issue.field,ErrorInfo(ErrorCode(issue.code),issue.message,ErrorCategory.validation,severity));
    }
    target=converted;return true;
}
bool tryLegacyValidation(ValidationResult source,ref legacyValidation.ValidationResult target){
    legacyValidation.ValidationResult converted;
    foreach(issue;source.issues){
        if(issue.error.category!=ErrorCategory.validation)return false;
        legacyValidation.ValidationSeverity severity;
        switch(issue.error.severity){
            case Severity.error:severity=legacyValidation.ValidationSeverity.error;break;
            case Severity.warning:severity=legacyValidation.ValidationSeverity.warning;break;
            default:return false;
        }
        converted.add(legacyValidation.ValidationIssue(issue.error.code.value,issue.path,issue.error.message,severity));
    }
    target=converted;return true;
}
unittest{
    legacy.ErrorCode code;
    assert(legacy.ErrorCode.tryCreate("item.missing",code));
    legacy.ErrorInfo old;
    assert(legacy.ErrorInfo.tryCreate(code,legacy.ErrorCategory.notFound,"Missing",old));
    ErrorInfo modern;
    assert(tryModernError(old,modern)&&modern.category==ErrorCategory.notFound);
    legacy.ErrorInfo back;
    assert(tryLegacyError(modern,back)&&back.code.toString=="item.missing");
    assert(legacy.ErrorInfo.tryCreate(code,legacy.ErrorCategory.timeout,"Timeout",old));
    assert(!tryModernError(old,modern)&&modern.category==ErrorCategory.notFound);
    assert(legacy.ErrorInfo.tryCreate(code,legacy.ErrorCategory.internal,"Context",old,legacy.ErrorContext("load","id")));
    assert(!tryModernError(old,modern));
    assert(!tryLegacyError(ErrorInfo(ErrorCode("UPPER"),"x",ErrorCategory.internal),back));
    alias Old=legacyResult.Result!(int,legacy.ErrorInfo);
    Result!int result;
    assert(tryModernResult(Old.ok(42),result)&&result.value==42);
    Old converted;
    assert(tryLegacyResult(result,converted)&&converted.value==42);
    assert(tryModernResult(Old.init,result)&&result.state==ResultState.uninitialized);
    assert(tryModernResult(Old.err(back),result)&&result.isFailure);
    assert(tryLegacyResult(result,converted)&&converted.isErr);
    legacyValidation.ValidationResult validation;
    validation.addWarning("length","name","Short");
    validation.addError("required","id","Missing");
    ValidationResult report;
    assert(tryModernValidation(validation,report)&&!report.isValid);
    legacyValidation.ValidationResult restored;
    assert(tryLegacyValidation(report,restored)&&restored.issues==validation.issues);
    report.add("x",ErrorInfo(ErrorCode("x"),"Critical",ErrorCategory.validation,Severity.critical));
    assert(!tryLegacyValidation(report,restored)&&restored.issues.length==2);
}

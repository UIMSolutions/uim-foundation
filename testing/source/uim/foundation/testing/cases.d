// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.testing.cases;
import uim.foundation.testing.assertions : check,TestFailure;
struct TestCase(T){string name;T input;}
struct CaseFailure{string name;string message;}
struct CaseReport{
    size_t executed;
    CaseFailure[] failures;
    bool passed()const{return failures.length==0;}
    void requirePassed(){check(passed,"One or more parameterized cases failed");}
}
/// Run named cases, collecting only TestFailure. Unexpected exceptions
/// and runtime Errors propagate; a failed test cannot be silently ignored
/// if the caller invokes requirePassed().
CaseReport runCases(T)(TestCase!T[] cases,void delegate(T) action){
    check(action !is null,"Case callback required");
    CaseReport report;
    bool[string] seen;
    foreach(item;cases){
        check(item.name.length>0&&(item.name in seen)is null,"Case names must be nonempty and unique");
        seen[item.name]=true;
    }
    foreach(item;cases){
        ++report.executed;
        try{action(item.input);}
        catch(TestFailure e){report.failures~=CaseFailure(item.name,e.msg);}
    }
    return report;
}
unittest{
    import std.exception : assertThrown;
    auto cases=[TestCase!int("even",2),TestCase!int("odd",3),TestCase!int("second even",4)];
    auto report=runCases!int(cases,(int n){check(n%2==0,"Not even");});
    assert(report.executed==3&&report.failures.length==1);
    assert(report.failures[0].name=="odd");
    assertThrown!TestFailure(report.requirePassed());
    auto ok=runCases!int(cases,(int n){check(n>0);});
    ok.requirePassed();
    assertThrown!TestFailure(runCases!int([cases[0],cases[0]],(int n){}));
}

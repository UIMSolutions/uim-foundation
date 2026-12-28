// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.testing.assertions;
import std.math : isFinite;
import uim.foundation.numerics : validTolerance, approximatelyEqual;
import uim.foundation.types : FixedDecimal, Tolerance;
import uim.foundation.emf : validateEntity, ChangeTracker;

/// Unlike language assert, this exception remains active in release builds.
class TestFailure : Exception {
    /// Constructs a test failure with source location metadata.
    this(string message,string file=__FILE__,size_t line=__LINE__){
        super(message,file,line);
    }
}

/// Throws TestFailure when condition is false.
void check(bool condition,string message="Condition failed",string file=__FILE__,size_t line=__LINE__){
    if(!condition)throw new TestFailure(message,file,line);
}

/// Throws TestFailure when actual and expected are not equal.
void checkEqual(T,U)(T actual,U expected,string message="Values differ",string file=__FILE__,size_t line=__LINE__){
    check(actual==expected,message,file,line);
}

/// Checks finite floating-point values using absolute and relative tolerances.
void checkNear(real actual,real expected,real absoluteTolerance,real relativeTolerance=0,
    string message="Floating-point values differ",string file=__FILE__,size_t line=__LINE__){
    check(validTolerance(absoluteTolerance,relativeTolerance),"Invalid tolerance",file,line);
    check(isFinite(actual)&&isFinite(expected),"Nonfinite comparison input",file,line);
    check(approximatelyEqual(actual,expected,absoluteTolerance,relativeTolerance),message,file,line);
}

/// Checks two fixed-decimal values within a nonnegative decimal tolerance.
void checkDecimal(uint Scale)(FixedDecimal!Scale actual,FixedDecimal!Scale expected,
    FixedDecimal!Scale tolerance=FixedDecimal!Scale.init,string message="Decimal values differ",
    string file=__FILE__,size_t line=__LINE__){
    check(tolerance.raw>=0,"Negative decimal tolerance",file,line);
    check(Tolerance!Scale(tolerance).contains(expected,actual),message,file,line);
}

/// Only expected exceptions are caught; unexpected exceptions and Errors propagate.
E checkThrows(E,F)(F action,string message="Expected exception was not thrown",
    string file=__FILE__,size_t line=__LINE__) if(is(E:Exception)){
    try{action();}catch(E e){return e;}
    throw new TestFailure(message,file,line);
}

/// Throws TestFailure when the entity does not pass validation.
void checkEntityValid(T)(T entity,string file=__FILE__,size_t line=__LINE__){
    check(validateEntity(entity).isValid,"Entity validation failed",file,line);
}

/// Throws TestFailure when a change tracker detects differences from before to after.
void checkEntityUnchanged(T)(T before,T after,string file=__FILE__,size_t line=__LINE__){
    auto tracker=ChangeTracker!T(before);
    check(!tracker.detectChanges(after).hasChanges,"Entity fields differ",file,line);
}
unittest{
    import std.exception : assertThrown;
    import uim.foundation.types : Decimal,Identifier;
    import uim.foundation.emf : Entity,Identity,EntityMinimum;
    checkEqual(2,2);
    assertThrown!TestFailure(checkEqual(2,3));
    checkNear(0.1L+0.2L,0.3L,0.00001L);
    assertThrown!TestFailure(checkNear(real.nan,0,1));
    assertThrown!TestFailure(checkNear(1,1,-1));
    assertThrown!TestFailure(checkNear(1,1+real.epsilon,0,0));
    checkNear(real.max,-real.max,0,2);
    checkDecimal(Decimal.parse("1.01"),Decimal.parse("1.00"),Decimal.parse("0.01"));
    assertThrown!TestFailure(checkDecimal(Decimal.fromRaw(long.min),Decimal.fromRaw(long.max)));
    auto e=checkThrows!Exception((){throw new Exception("expected");});
    assert(e.msg=="expected");
    assertThrown!TestFailure(checkThrows!Exception((){}));
    @Entity("Item") struct Item{ @Identity int id; string name; }
    checkEntityValid(Item(1,"a"));
    checkEntityValid(Item(0,"a"));
    @Entity("PositiveItem") struct PositiveItem{ @Identity @EntityMinimum(1) int id; }
    assertThrown!TestFailure(checkEntityValid(PositiveItem(0)));
    checkEntityValid(PositiveItem(1));
    @Entity("TypedItem") struct TypedItem{ @Identity Identifier!"Item" id; }
    assertThrown!TestFailure(checkEntityValid(TypedItem.init));
    checkEntityValid(TypedItem(Identifier!"Item".generate()));
    checkEntityUnchanged(Item(0,"a"),Item(0,"a"));
    assertThrown!TestFailure(checkEntityUnchanged(Item(0,"a"),Item(1,"a")));
    checkEntityUnchanged(Item(1,"a"),Item(1,"a"));
    assertThrown!TestFailure(checkEntityUnchanged(Item(1,"a"),Item(1,"b")));
}

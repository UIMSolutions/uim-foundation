// SPDX-License-Identifier: Apache-2.0
module uim.foundation.testing.assertions;
import std.math : isFinite, abs;
import std.bigint : BigInt;
import uim.foundation.types : FixedDecimal;
import uim.foundation.emf : validateEntity, ChangeTracker;

/// Unlike language assert, this exception remains active in release builds.
class TestFailure : Exception {
    this(string message,string file=__FILE__,size_t line=__LINE__){
        super(message,file,line);
    }
}
void check(bool condition,string message="Condition failed",string file=__FILE__,size_t line=__LINE__){
    if(!condition)throw new TestFailure(message,file,line);
}
void checkEqual(T,U)(T actual,U expected,string message="Values differ",string file=__FILE__,size_t line=__LINE__){
    check(actual==expected,message,file,line);
}
void checkNear(real actual,real expected,real absoluteTolerance,real relativeTolerance=0,
    string message="Floating-point values differ",string file=__FILE__,size_t line=__LINE__){
    check(isFinite(absoluteTolerance)&&absoluteTolerance>=0&&isFinite(relativeTolerance)&&relativeTolerance>=0,
        "Invalid tolerance",file,line);
    check(isFinite(actual)&&isFinite(expected),"Nonfinite comparison input",file,line);
    if(actual==expected)return;
    auto scale=abs(actual)>abs(expected)?abs(actual):abs(expected);
    auto difference=abs(actual-expected);
    // Compare normalized operands to avoid overflow in relative threshold.
    bool withinRelative=scale>0&&abs(actual/scale-expected/scale)<=relativeTolerance;
    check(difference<=absoluteTolerance||withinRelative,message,file,line);
}
void checkDecimal(uint Scale)(FixedDecimal!Scale actual,FixedDecimal!Scale expected,
    FixedDecimal!Scale tolerance=FixedDecimal!Scale.init,string message="Decimal values differ",
    string file=__FILE__,size_t line=__LINE__){
    check(tolerance.raw>=0,"Negative decimal tolerance",file,line);
    BigInt difference=BigInt(actual.raw)-BigInt(expected.raw);
    if(difference<0)difference=-difference;
    check(difference<=BigInt(tolerance.raw),message,file,line);
}
/// Only expected exceptions are caught; unexpected exceptions and Errors propagate.
E checkThrows(E,F)(F action,string message="Expected exception was not thrown",
    string file=__FILE__,size_t line=__LINE__) if(is(E:Exception)){
    try{action();}catch(E e){return e;}
    throw new TestFailure(message,file,line);
}
void checkEntityValid(T)(T entity,string file=__FILE__,size_t line=__LINE__){
    check(validateEntity(entity).isValid,"Entity validation failed",file,line);
}
void checkEntityUnchanged(T)(T before,T after,string file=__FILE__,size_t line=__LINE__){
    auto tracker=ChangeTracker!T(before);
    check(!tracker.detectChanges(after).hasChanges,"Entity fields differ",file,line);
}
unittest{
    import std.exception : assertThrown;
    import uim.foundation.types : Decimal;
    import uim.foundation.emf : Entity,Identity;
    checkEqual(2,2);
    assertThrown!TestFailure(checkEqual(2,3));
    checkNear(0.1L+0.2L,0.3L,0.00001L);
    assertThrown!TestFailure(checkNear(real.nan,0,1));
    assertThrown!TestFailure(checkNear(1,1,-1));
    checkDecimal(Decimal.parse("1.01"),Decimal.parse("1.00"),Decimal.parse("0.01"));
    assertThrown!TestFailure(checkDecimal(Decimal.fromRaw(long.min),Decimal.fromRaw(long.max)));
    auto e=checkThrows!Exception((){throw new Exception("expected");});
    assert(e.msg=="expected");
    assertThrown!TestFailure(checkThrows!Exception((){}));
    @Entity("Item") struct Item{ @Identity int id; string name; }
    checkEntityValid(Item(1,"a"));
    assertThrown!TestFailure(checkEntityValid(Item(0,"a")));
    checkEntityUnchanged(Item(1,"a"),Item(1,"a"));
    assertThrown!TestFailure(checkEntityUnchanged(Item(1,"a"),Item(1,"b")));
}

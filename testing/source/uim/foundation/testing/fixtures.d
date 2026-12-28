// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.testing.fixtures;
import uim.foundation.testing.assertions : check;

/// Setup must clean up its own partial failure. Teardown runs once after
/// successful setup, including when the body throws. Cleanup errors propagate.
void withFixture(T)(T delegate() setup,void delegate(ref T) body,void delegate(ref T) teardown){
    check(setup !is null&&body !is null&&teardown !is null,"Fixture callbacks required");
    auto fixture=setup();
    scope(exit)teardown(fixture);
    body(fixture);
}
/// Explicit factory: fresh instance per build according to caller's factory.
struct TestDataBuilder(T){
    private T delegate() factory;
    this(T delegate() factory){
        check(factory !is null,"Data factory required");this.factory=factory;
    }
    T build(void delegate(ref T) customize=null){
        check(factory !is null,"Data builder not initialized");
        auto result=factory();
        if(customize !is null)customize(result);
        return result;
    }
}
unittest{
    import std.exception : assertThrown;
    int cleaned;
    int delegate() setup=()=>7;
    void delegate(ref int) body=(ref int value){assert(value==7);value=8;};
    void delegate(ref int) teardown=(ref int value){assert(value==8);++cleaned;};
    withFixture!int(setup,body,teardown);
    assert(cleaned==1);
    body=(ref int value){value=8;throw new Exception("body failed");};
    assertThrown(withFixture!int(setup,body,teardown));
    assert(cleaned==2);
    auto builder=TestDataBuilder!int(setup);
    assert(builder.build()==7);
    assert(builder.build((ref int value){value=10;})==10);
    assert(builder.build()==7);
}

// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.compatibility_tests;

unittest {
    import uim.foundation.collections;
    import oldArrays = uim.foundation.collections.arrays.legacy;
    import oldMaps = uim.foundation.collections.maps.legacy;
    auto values=[3,1,3,2,1];
    assert(unique(values)==distinctStable(values));
    assert(oldArrays.distinctStable(values)==distinctStable(values));
    assert(oldArrays.indexPositions(values)==indexPositions(values));
    assert(duplicates(values)==duplicateCounts(values));
    assert(frequencies(values)==[3:size_t(2),1:size_t(2),2:size_t(1)]);
    assert(duplicates(values,3)==1);
    auto source=["a":0,"b":2,"c":3];
    string[] keys=["a","missing","a"];
    assert(filterKeys(source,keys)==selectKeys(source,keys));
    assert(removeKeys(source,keys)==omitKeys(source,keys));
    assert(oldMaps.selectKeys(source,keys)==selectKeys(source,keys));
    assert(oldMaps.omitKeys(source,keys)==omitKeys(source,keys));
    auto selected=filterKeys(source,keys);
    selected["a"]=42;
    auto remaining=removeKeys(source,keys);
    remaining["b"]=99;
    assert(source==["a":0,"b":2,"c":3]);
    int[string] absent;
    assert(filterKeys(absent,keys).length==0);
    assert(removeKeys(absent,keys).length==0);
    assert(duplicates!int(null)==duplicateCounts!int(null));
}

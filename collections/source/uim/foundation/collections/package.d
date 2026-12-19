/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections;

public import uim.foundation.collections.arrays.chunks : chunks;
public import uim.foundation.collections.arrays.compact : compact;
public import uim.foundation.collections.arrays.flatten : flatten;
public import uim.foundation.collections.arrays.deduplicate : deduplicate;
public import uim.foundation.collections.arrays.duplicates : duplicates;
public import uim.foundation.collections.arrays.unique : unique;
public import uim.foundation.collections.arrays.without : without, withoutMany;

public import uim.foundation.collections.maps.check : isNull, isEmpty, isSingle, isMulti;
public import uim.foundation.collections.maps.get : getValue, tryGetValue;
public import uim.foundation.collections.maps.has : hasKey, hasValue, hasKeyValue, hasAllKey, hasAnyKey, hasAllValue, hasAnyValue, hasItem;
public import uim.foundation.collections.maps.set : setValue;
public import uim.foundation.collections.maps.filter : filterMap, filterKeys, filterValues;
public import uim.foundation.collections.maps.remove : removeKeys, removeValue, removeMap;
public import uim.foundation.collections.maps.every : every, everyKey, everyValue;
public import uim.foundation.collections.maps.pairs : pairs, pairsMany, pairKeys, pairValues, MapEntry, entries;

public import uim.foundation.collections.arrays.distinct : distinctStable, indexPositions;
public import uim.foundation.collections.maps.keys : selectKeys, omitKeys;
public import uim.foundation.collections.counting : frequencies, duplicateCounts;
public import uim.foundation.collections.grouping : groupCollect;

public import uim.foundation.collections.cache : MemoryCache;

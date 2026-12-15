/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.collections.maps;

public import uim.foundation.collections.maps.check : isNull, isEmpty, isSingle, isMulti;
public import uim.foundation.collections.maps.get : getValue, tryGetValue;
public import uim.foundation.collections.maps.has : hasKey, hasValue, hasKeyValue, hasAllKey, hasAnyKey, hasAllValue, hasAnyValue, hasItem;
public import uim.foundation.collections.maps.set : setValue;
public import uim.foundation.collections.maps.filter : filterMap, filterKeys, filterValues;
public import uim.foundation.collections.maps.remove : removeKeys, removeValue, removeMap;
public import uim.foundation.collections.maps.every : every, everyKey, everyValue;
public import uim.foundation.collections.maps.pairs : pairs, pairsMany, pairKeys, pairValues, MapEntry, entries;

public import uim.foundation.collections.maps.keys;

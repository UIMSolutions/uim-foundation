// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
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

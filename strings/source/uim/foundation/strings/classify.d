// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.strings.classify;

import std.algorithm : map;
import std.array : array;
import uim.foundation.strings.singularize : singularize;
import uim.foundation.strings.camelize : camelize;

@safe:

// Returns uim model class name ("Person" for the database table "people".) for given database table.
string[] classify(string[] tableNames) {
  return tableNames.map!(name => name.classify).array;
}

string classify(string tableName) {
  return tableName.singularize.camelize;
}



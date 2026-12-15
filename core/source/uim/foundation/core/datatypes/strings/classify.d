/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.datatypes.strings.classify;

import std.algorithm : map;
import std.array : array;
import uim.foundation.core.datatypes.strings.singularize : singularize;
import uim.foundation.core.datatypes.strings.camelize : camelize;

@safe:

// Returns uim model class name ("Person" for the database table "people".) for given database table.
string[] classify(string[] tableNames) {
  return tableNames.map!(name => name.classify).array;
}

string classify(string tableName) {
  return tableName.singularize.camelize;
}



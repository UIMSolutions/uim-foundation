// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.strings.capitalize;

import std.algorithm : map;
import std.array : array;
import std.string;

@safe:

/** 
  * Capitalizes the first character of each text in the given array of texts.
  *
  * Params:
  *   texts = The texts to capitalize.
  *
  * Returns:
  *   An array of texts with the first character capitalized.
  */
string[] capitalize(string[] texts) {
  return texts
    .map!(text => std.string.capitalize(text))
    .array;
}
///
unittest {
  auto result = capitalize(["hello", "world", "uim"]);
  assert(result.length == 3);
  assert(result[0] == "Hello");
  assert(result[1] == "World");
  assert(result[2] == "Uim");
}


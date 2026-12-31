// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.strings.underscore;

import std.algorithm : map;
import std.array : array, replace;
import uim.foundation.strings.delimit : delimit;
import uim.foundation.strings.naming : NameStyle, tryFormatName;

@safe:

/**
  Converts dashes and spaces to underscores in the given text(s).
  
  Params:
      texts = The text(s) to convert.
  
  Returns:
      The converted text(s) with underscores.
  */
string[] underscore(string[] texts) {
  return texts.map!(text => text.underscore).array;
}
///
unittest {
  auto result = underscore(["hello-world", "foo bar"]);
  assert(result.length == 2);
  assert(result[0] == "hello_world");
  assert(result[1] == "foo_bar");
}

/**
  Converts dashes and spaces to underscores in the given text.
  
  Params:
      text = The text to convert.
  
  Returns:
      The converted text with underscores.
  */
string underscore(string text) {
  string formatted;
  if (tryFormatName(text, NameStyle.snake, formatted))
    return formatted;
  return delimit(replace(text, "-", "_"), "_");
}
///
unittest {
  assert(underscore("hello-world") == "hello_world");
  assert(underscore("foo bar") == "foo_bar");
  assert(underscore("purchaseOrder") == "purchase_order");
  assert(underscore("HTTPServer") == "http_server");
}


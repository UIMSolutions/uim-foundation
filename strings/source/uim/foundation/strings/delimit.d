// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.strings.delimit;

import std.algorithm : map;
import std.array : array, appender;

@safe:

/**
  Converts dashes and spaces to the specified delimiter in the given text(s).
  
  Params:
      texts = The text(s) to convert.
      delimiter = The delimiter to use (default is underscore).
  
  Returns:
      The converted text(s) with the specified delimiter.
  */
string[] delimit(string[] texts, string delimiter = "_") pure {
  return texts.map!(text => text.delimit(delimiter)).array;
}
///
unittest {
  auto result = delimit(["hello-world", "foo bar"], "_");
  assert(result.length == 2);
  assert(result[0] == "hello_world");
  assert(result[1] == "foo_bar");
}

/** 
  Converts dashes and spaces to the specified delimiter in the given text.
  
  Params:
      text = The text to convert.
      delimiter = The delimiter to use (default is underscore).
  
  Returns:
      The converted text with the specified delimiter.
  */
string delimit(string text, string delimiter = "_") pure {
  if (delimiter.length == 0)
    delimiter = "";

  auto result = appender!string();
  bool pending = false;
  bool started = false;
  foreach (c; text) {
    if (c == '_' || c == '-' || c == ' ' || c == '\t' ||
        c == '\r' || c == '\n') {
      if (started)
        pending = true;
    } else {
      if (pending) {
        result.put(delimiter);
        pending = false;
      }
      result.put(c);
      started = true;
    }
  }
  return result.data;
}
///
unittest {
  assert(delimit("hello-world", "_") == "hello_world");
  assert(delimit("foo bar", "-") == "foo-bar");
  assert(delimit("  foo__bar  ", "_") == "foo_bar");
  assert(delimit("hello\tworld", ".") == "hello.world");
}


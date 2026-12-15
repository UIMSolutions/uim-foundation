// SPDX-License-Identifier: Apache-2.0
// Derived from UIMSolutions/uim-framework; see migration manifest.
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.constants.sort;

@safe:

enum SORTORDERS {
  NONE,
  ASCENDING,
  DESCENDING
}

const SORTORDERS NOSORT = SORTORDERS.NONE;
const SORTORDERS ASCENDING = SORTORDERS.ASCENDING;
const SORTORDERS ASC = SORTORDERS.ASCENDING;
const SORTORDERS DESCENDING = SORTORDERS.DESCENDING;
const SORTORDERS DESC = SORTORDERS.DESCENDING;

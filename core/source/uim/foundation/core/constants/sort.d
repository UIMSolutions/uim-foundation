// SPDX-License-Identifier: Apache-2.0
// Derived from UIMSolutions/uim-framework; see migration manifest.
// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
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

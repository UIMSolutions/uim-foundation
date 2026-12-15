module uim.foundation.testing;
public import uim.foundation.testing.assertions : TestFailure, check, checkEqual, checkNear, checkDecimal, checkThrows, checkEntityValid, checkEntityUnchanged;
public import uim.foundation.testing.fixtures : withFixture, TestDataBuilder;
public import uim.foundation.testing.cases : TestCase, CaseFailure, CaseReport, runCases;

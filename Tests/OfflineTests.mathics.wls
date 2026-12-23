(* SPDX-License-Identifier: GPL-3.0-or-later *)
(* Organization: MathOpenTools *)
(* Copyright (C) 2026 Enrique Pérez Herrero *)

(* Mathics3-compatible mirror of Tests/OfflineTests.wlt.
   Mathics3 (the free, pip-installable, no-license-needed implementation
   of the Wolfram Language: https://mathics.org) does not implement
   VerificationTest / TestReport, so the real .wlt suite can't run here.
   This hand-ports the same offline assertions (ID validation, URL
   building -- nothing that touches the network) using plain If/Print.
   Keep this in sync by hand whenever Tests/OfflineTests.wlt changes.

   Exit[] does not propagate to the process exit code under `mathics
   --script` or `mathicsscript`, so pass/fail is signaled by printing
   a fixed marker line that the CI step greps for instead. *)

Get["Kernel/OEIS.wl"];

failCount = 0;
passCount = 0;

Check1[id_String, actual_, expected_] := Module[{},
  If[actual === expected,
    passCount = passCount + 1,
    failCount = failCount + 1;
    Print["FAIL ", id, ": expected ", expected, ", got ", actual]
  ]
];

Check1["OEISValidateIDQ-valid", OEISValidateIDQ["A000045"], True];
Check1["OEISValidateIDQ-bad-prefix", Quiet[OEISValidateIDQ["Z000045"]], False];
Check1["OEISValidateIDQ-bad-length", Quiet[OEISValidateIDQ["A45"]], False];
Check1["OEISValidateIDQ-list-all-valid", OEISValidateIDQ[{"A000045", "A000040"}], True];
Check1["OEISValidateIDQ-list-one-invalid", Quiet[OEISValidateIDQ[{"A000045", "Z000040"}]], False];
Check1["OEISURL-default", OEISURL["A000045"], "https://oeis.org/A000045"];
Check1["OEISURL-no-url", OEISURL["A000045", URL -> False], "A000045"];
Check1["OEISURL-bfile", OEISURL["A000045", bFile -> True], "https://oeis.org/b000045.txt"];
Check1["OEISURL-bfile-no-url", OEISURL["A000045", URL -> False, bFile -> True], "b000045.txt"];

Check1["OEISValidateIDQ-letter-in-digits", Quiet[OEISValidateIDQ["A00004a"]], False];
Check1["OEISValidateIDQ-too-long", Quiet[OEISValidateIDQ["A0000450"]], False];
Check1["OEISValidateIDQ-no-evaluation", Quiet[OEISValidateIDQ["A1+2+3"]], False];
Check1["OEISURL-non-boolean-option", Quiet[OEISURL["A000045", URL -> 5]], $Failed];
Check1["OEISParseTerms-big-and-negative", OEIS`Private`OEISParseTerms["-3,0,123456789012345678901234567890"], {-3, 0, 123456789012345678901234567890}];
Check1["OEISParseTerms-empty", OEIS`Private`OEISParseTerms[""], {}];
Check1["OEISParseTerms-no-evaluation", Quiet[OEIS`Private`OEISParseTerms["1,2,Print[7]"]], {}];
Check1["OEISParseOffset-start-digits", OEIS`Private`OEISParseOffset["0,4"], 0];
Check1["OEISParseOffset-malformed", OEIS`Private`OEISParseOffset["x,4"], 1];
Check1["OEISTotalNumberOfSequences-offline", MatchQ[OEISTotalNumberOfSequences[URL -> False], _Integer | Missing["NotAvailable"]], True];
Check1["OEISAuthorNames-one", OEIS`Private`OEISAuthorNames[{"_N. J. A. Sloane_, 1964"}], {"N. J. A. Sloane"}];
Check1["OEISAuthorNames-and", OEIS`Private`OEISAuthorNames[{"_N. J. A. Sloane_ and _Mira Bernstein_, Apr 28 1994"}], {"N. J. A. Sloane", "Mira Bernstein"}];
Check1["OEISAuthorNames-dates", OEIS`Private`OEISAuthorNames[{"_Clark Kimberling_, May 27 2004, Feb 21 2007"}], {"Clark Kimberling"}];
Check1["OEISAuthorNames-plain", OEIS`Private`OEISAuthorNames[{"Simon Plouffe and _N. J. A. Sloane_"}], {"Simon Plouffe", "N. J. A. Sloane"}];
Check1["OEISAuthorNames-list", OEIS`Private`OEISAuthorNames[{"_A. One_, Jan 01 2020", "_B. Andrews_"}], {"A. One", "B. Andrews"}];
Check1["OEISAuthorNames-none", OEIS`Private`OEISAuthorNames[{}], {}];

Print["Passed: ", passCount, "  Failed: ", failCount];

If[failCount > 0,
  Print["MATHICS_OFFLINE_TESTS: FAILED"],
  Print["MATHICS_OFFLINE_TESTS: PASSED"]
];

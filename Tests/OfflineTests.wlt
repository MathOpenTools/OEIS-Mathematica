(* SPDX-License-Identifier: GPL-3.0-or-later *)
(* Organization: MathOpenTools *)
(* Copyright (C) 2026 Enrique Pérez Herrero *)

(* Tests that need no network access: ID validation and URL building.
   Run with Tests/RunTests.wls, or individually via TestReport. *)

VerificationTest[
  OEISValidateIDQ["A000045"],
  True,
  TestID -> "OEISValidateIDQ-valid"
]

VerificationTest[
  Quiet[OEISValidateIDQ["Z000045"]],
  False,
  TestID -> "OEISValidateIDQ-bad-prefix"
]

VerificationTest[
  Quiet[OEISValidateIDQ["A45"]],
  False,
  TestID -> "OEISValidateIDQ-bad-length"
]

VerificationTest[
  OEISValidateIDQ[{"A000045", "A000040"}],
  True,
  TestID -> "OEISValidateIDQ-list-all-valid"
]

VerificationTest[
  Quiet[OEISValidateIDQ[{"A000045", "Z000040"}]],
  False,
  TestID -> "OEISValidateIDQ-list-one-invalid"
]

VerificationTest[
  OEISURL["A000045"],
  "https://oeis.org/A000045",
  TestID -> "OEISURL-default"
]

VerificationTest[
  OEISURL["A000045", URL -> False],
  "A000045",
  TestID -> "OEISURL-no-url"
]

VerificationTest[
  OEISURL["A000045", bFile -> True],
  "https://oeis.org/b000045.txt",
  TestID -> "OEISURL-bfile"
]

VerificationTest[
  OEISURL["A000045", URL -> False, bFile -> True],
  "b000045.txt",
  TestID -> "OEISURL-bfile-no-url"
]

VerificationTest[
  Quiet[OEISValidateIDQ["A00004a"]],
  False,
  TestID -> "OEISValidateIDQ-letter-in-digits"
]

VerificationTest[
  Quiet[OEISValidateIDQ["A0000450"]],
  False,
  TestID -> "OEISValidateIDQ-too-long"
]

VerificationTest[
  Quiet[OEISValidateIDQ["A1+2+3"]],
  False,
  TestID -> "OEISValidateIDQ-no-evaluation"
]

VerificationTest[
  Quiet[OEISURL["A000045", URL -> 5]],
  $Failed,
  TestID -> "OEISURL-non-boolean-option"
]

VerificationTest[
  OEIS`Private`OEISParseTerms["-3,0,123456789012345678901234567890"],
  {-3, 0, 123456789012345678901234567890},
  TestID -> "OEISParseTerms-big-and-negative"
]

VerificationTest[
  OEIS`Private`OEISParseTerms[""],
  {},
  TestID -> "OEISParseTerms-empty"
]

VerificationTest[
  Quiet[OEIS`Private`OEISParseTerms["1,2,Print[7]"]],
  {},
  TestID -> "OEISParseTerms-no-evaluation"
]

VerificationTest[
  OEIS`Private`OEISParseOffset["0,4"],
  0,
  TestID -> "OEISParseOffset-start-digits"
]

VerificationTest[
  OEIS`Private`OEISParseOffset["x,4"],
  1,
  TestID -> "OEISParseOffset-malformed"
]

VerificationTest[
  MatchQ[OEISTotalNumberOfSequences[URL -> False],
    _Integer | Missing["NotAvailable"]],
  True,
  TestID -> "OEISTotalNumberOfSequences-offline"
]

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {"_N. J. A. Sloane_, 1964"}],
  {"N. J. A. Sloane"},
  TestID -> "OEISAuthorNames-one"
]

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {"_N. J. A. Sloane_ and _Mira Bernstein_, Apr 28 1994"}],
  {"N. J. A. Sloane", "Mira Bernstein"},
  TestID -> "OEISAuthorNames-and"
]

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {"_Clark Kimberling_, May 27 2004, Feb 21 2007"}],
  {"Clark Kimberling"},
  TestID -> "OEISAuthorNames-dates"
]

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {"Simon Plouffe and _N. J. A. Sloane_"}],
  {"Simon Plouffe", "N. J. A. Sloane"},
  TestID -> "OEISAuthorNames-plain"
]

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {"_A. One_, Jan 01 2020", "_B. Andrews_"}],
  {"A. One", "B. Andrews"},
  TestID -> "OEISAuthorNames-list"
]

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {}],
  {},
  TestID -> "OEISAuthorNames-none"
]

(* The entry is preset, so nothing is downloaded *)
VerificationTest[
  Block[{OEIS`Private`OEISRequest},
    OEIS`Private`OEISRequest["A007318"] = <|
      "number" -> 7318, "name" -> "Pascal's triangle", "data" -> "1,1,1",
      "offset" -> "0,5", "created" -> "1994-04-28T03:00:00-04:00",
      "author" -> "_N. J. A. Sloane_ and _Mira Bernstein_, Apr 28 1994"
    |>;
    StringCases[OEISCitation["A007318"],
      ("AUTHOR=" | "MONTH=" | "YEAR=") ~~ Shortest[__] ~~ "}"]
  ],
  {"AUTHOR={N. J. A. Sloane and Mira Bernstein}", "MONTH={Apr}",
    "YEAR={1994}"},
  TestID -> "OEISCitation-two-authors"
]

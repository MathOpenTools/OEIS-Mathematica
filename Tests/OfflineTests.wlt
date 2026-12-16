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

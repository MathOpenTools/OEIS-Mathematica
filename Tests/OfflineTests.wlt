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

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {"_Enoch Haga_ and _G. L. Honaker, Jr._, Apr 09 2000"}],
  {"Enoch Haga", "G. L. Honaker, Jr."},
  TestID -> "OEISAuthorNames-suffix"
]

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {"_N. J. A. Sloane_, Apr 14 2010, based on a " <>
      "communication from _Don Knuth_"}],
  {"N. J. A. Sloane"},
  TestID -> "OEISAuthorNames-credit"
]

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {"_N. J. A. Sloane_ and _Mira Bernstein_, following a " <>
      "suggestion from _Marc LeBrun_"}],
  {"N. J. A. Sloane", "Mira Bernstein"},
  TestID -> "OEISAuthorNames-following"
]

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {"_Emeric Deutsch_, Feb 16 2011 (based on communication " <>
      "from _Vladeta Jovovic_)"}],
  {"Emeric Deutsch"},
  TestID -> "OEISAuthorNames-bracket"
]

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {"_Artur Jasinski_ with assistance from Bob Hanlon, Oct " <>
      "14 2008"}],
  {"Artur Jasinski"},
  TestID -> "OEISAuthorNames-with"
]

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {"_N. J. A. Sloane_. Entry revised by _Eric W. " <>
      "Weisstein_, Jun 12 2012"}],
  {"N. J. A. Sloane"},
  TestID -> "OEISAuthorNames-sentence"
]

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {"Originally submitted by _Clark Kimberling_, Aug 27 2008"}],
  {"Clark Kimberling"},
  TestID -> "OEISAuthorNames-prose-first"
]

VerificationTest[
  OEIS`Private`OEISAuthorNames[
    {"_Pierre CAMI_, Apr 28, 2012"}],
  {"Pierre CAMI"},
  TestID -> "OEISAuthorNames-comma-date"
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

(* The preset program sets $ran, so running it can be told apart from
   only reading it *)
VerificationTest[
  Block[{OEIS`Private`OEISRequest, $ran = False, A000027},
    OEIS`Private`OEISRequest["A000027"] = <|
      "mathematica" -> {"a[n_] := n; $ran = True"}
    |>;
    {StringQ[OEISCode["A000027"]], $ran, ValueQ[A000027[5]]}
  ],
  {True, False, False},
  TestID -> "OEISCode-does-not-run-by-default"
]

VerificationTest[
  Block[{OEIS`Private`OEISRequest, $ran = False, A000027},
    OEIS`Private`OEISRequest["A000027"] = <|
      "mathematica" -> {"a[n_] := n; $ran = True"}
    |>;
    OEISCode["A000027", Define -> True, Output -> False];
    {$ran, A000027[5]}
  ],
  {True, 5},
  TestID -> "OEISCode-runs-when-asked"
]

(* Downloads replaced by counters: how many times OEIS is asked *)
VerificationTest[
  Block[{
      OEIS`Private`OEISDownloadbFile, OEIS`Private`OEISRequest,
      OEIS`Private`OEISbFileMemory = <||>, $asked = 0
    },
    OEIS`Private`OEISRequest["A000027"] = <||>;
    OEIS`Private`OEISDownloadbFile["A000027"] := ($asked++; {{1, 1}});
    {OEISImport["A000027", "bFile"], OEISImport["A000027", "bFile"], $asked}
  ],
  {{{1, 1}}, {{1, 1}}, 1},
  TestID -> "OEISImport-bFile-asked-once"
]

VerificationTest[
  Block[{
      OEIS`Private`OEISDownloadbFile, OEIS`Private`OEISRequest,
      OEIS`Private`OEISbFileMemory = <||>, $asked = 0
    },
    OEIS`Private`OEISRequest["A000027"] = <||>;
    OEIS`Private`OEISDownloadbFile["A000027"] := ($asked++;
      If[$asked === 1, $Failed, {{1, 1}}]);
    {OEISImport["A000027", "bFile"], OEISImport["A000027", "bFile"]}
  ],
  {$Failed, {{1, 1}}},
  TestID -> "OEISImport-bFile-failure-not-kept"
]

VerificationTest[
  Block[{
      OEIS`Private`OEISDownloadbFile, OEIS`Private`OEISDownloadEntry,
      OEIS`Private`OEISEntryMemory = <|"A000027" -> <|"name" -> "old"|>|>,
      OEIS`Private`OEISbFileMemory = <|"A000027" -> {{1, 0}}|>
    },
    OEIS`Private`OEISDownloadEntry["A000027"] = <|"name" -> "new"|>;
    OEIS`Private`OEISDownloadbFile["A000027"] = {{1, 1}};
    {OEISUpdateStore[{"A000027"}], OEISImport["A000027", "Description"],
      OEISImport["A000027", "bFile"]}
  ],
  {{"A000027"}, "new", {{1, 1}}},
  TestID -> "OEISUpdateStore-replaces"
]

(* The entry arrives and the b-file does not: both stay as they were *)
VerificationTest[
  Block[{
      OEIS`Private`OEISDownloadbFile, OEIS`Private`OEISDownloadEntry,
      OEIS`Private`OEISEntryMemory = <|"A000027" -> <|"name" -> "old"|>|>,
      OEIS`Private`OEISbFileMemory = <|"A000027" -> {{1, 0}}|>
    },
    OEIS`Private`OEISDownloadEntry["A000027"] = <|"name" -> "new"|>;
    OEIS`Private`OEISDownloadbFile["A000027"] = $Failed;
    {OEISUpdateStore["A000027"], OEISImport["A000027", "Description"],
      OEISImport["A000027", "bFile"]}
  ],
  {$Failed, "old", {{1, 0}}},
  {OEIS::conopen},
  TestID -> "OEISUpdateStore-failure-keeps-the-copy"
]

(* The store, with a false OEIS: $oeis is what it publishes ($Failed: no
   answer) and $asked, how many times it is asked. *)
storeTest = Function[body,
  Block[{
      OEIS`Private`OEISFetchFile, OEIS`Private`OEISStoreDirectory = None,
      OEIS`Private`OEISStoreMaxAge = 30,
      OEIS`Private`OEISEntryMemory = <||>,
      OEIS`Private`OEISbFileMemory = <||>,
      $asked = 0, $oeis = "old", $bfile = "1 1\n", dir = CreateDirectory[]
    },
    OEIS`Private`OEISFetchFile[url_, file_] := ($asked++;
      With[{text = If[StringContainsQ[url, "json"], $oeis, $bfile]},
        If[text === $Failed, False,
          Export[file,
            If[StringContainsQ[url, "json"],
              "[{\"number\": 27, \"name\": \"" <> text <> "\"}]", text
            ], "Text"];
          True
        ]
      ]);
    With[{result = body[]},
      DeleteDirectory[dir, DeleteContents -> True]; result]
  ],
  HoldFirst
];
name := OEISImport["A000027", "Description"];
newSession := OEIS`Private`OEISForget[];
age[file_, days_] := SetFileDate[
  FileNameJoin[{dir, file}], DatePlus[Now, -days]];

VerificationTest[
  storeTest[Function[
    OEISUseStore[dir];
    {name, newSession; $oeis = "new"; name, $asked,
      FileNameTake /@ FileNames["*", dir]}
  ]],
  {"old", "old", 1, {"A000027.json"}},
  TestID -> "OEISUseStore-reads-the-copy"
]

VerificationTest[
  storeTest[Function[
    OEISUseStore[dir]; name; age["A000027.json", 31];
    newSession; $oeis = "new"; {name, $asked, OEISStoreInfo[][[1, "Expired"]]}
  ]],
  {"new", 2, False},
  TestID -> "OEISUseStore-expired-copy-is-replaced"
]

VerificationTest[
  storeTest[Function[
    OEISUseStore[dir]; name; age["A000027.json", 31];
    newSession; $oeis = $Failed; {name, Length[FileNames["*", dir]]}
  ]],
  {"old", 1},
  {OEIS::stale},
  TestID -> "OEISUseStore-old-copy-without-connection"
]

(* A page that is not JSON never replaces a good copy *)
VerificationTest[
  storeTest[Function[
    OEISUseStore[dir]; name; $oeis = "\"broken";
    {OEISUpdateStore["A000027"], newSession; name,
      Length[FileNames["*", dir]]}
  ]],
  {$Failed, "old", 1},
  {OEIS::conopen},
  TestID -> "OEISUpdateStore-broken-download-keeps-the-copy"
]

(* The b-file fails: the entry on disk stays as it was too *)
VerificationTest[
  storeTest[Function[
    OEISUseStore[dir]; name; OEISImport["A000027", "bFile"];
    $oeis = "new"; $bfile = $Failed;
    {OEISUpdateStore["A000027"], newSession; name,
      OEISImport["A000027", "bFile"], Length[FileNames["*", dir]]}
  ]],
  {$Failed, "old", {{1, 1}}, 2},
  {OEIS::conopen},
  TestID -> "OEISUpdateStore-store-keeps-both"
]

VerificationTest[
  storeTest[Function[
    OEISUseStore[dir, MaxAge -> 7]; name; age["A000027.json", 8];
    OEISStoreInfo[][[All, {"ID", "File", "Expired"}]]
  ]],
  {<|"ID" -> "A000027", "File" -> "A000027.json", "Expired" -> True|>},
  TestID -> "OEISStoreInfo-max-age"
]

(* Only the files of the store are deleted *)
VerificationTest[
  storeTest[Function[
    Export[FileNameJoin[{dir, "mine.txt"}], "x", "Text"];
    OEISUseStore[dir]; name; OEISImport["A000027", "bFile"];
    {OEISClearStore["A000045"], OEISClearStore["A000027"],
      FileNameTake /@ FileNames["*", dir], name; OEISClearStore[],
      FileNameTake /@ FileNames["*", dir]}
  ]],
  {0, 2, {"mine.txt"}, 1, {"mine.txt"}},
  TestID -> "OEISClearStore-only-its-files"
]

VerificationTest[
  storeTest[Function[
    OEISUseStore[dir]; {OEISUseStore[None], OEISStoreInfo[],
      OEISClearStore[], OEISUseStore[dir, MaxAge -> "x"]}
  ]],
  {None, $Failed, $Failed, $Failed},
  {OEIS::nostore, OEIS::nostore, OEIS::maxage},
  TestID -> "OEISUseStore-off-and-bad-options"
]

VerificationTest[
  OEIS`Private`OEISParsebFile[
    "# comment\n-1 0012\r\n\n0  -123456789012345678901234567890 # note\n"],
  {{-1, 12}, {0, -123456789012345678901234567890}},
  TestID -> "OEISParsebFile-comments-and-big-integers"
]

VerificationTest[
  OEIS`Private`OEISParsebFile /@
    {"", "<html>", "1 x", "1 2.5", "1 2\n3", "1 Print[7]", $Failed},
  ConstantArray[$Failed, 7],
  TestID -> "OEISParsebFile-malformed"
]

(* OEISVerify against a b-file already in memory, without the network:
   as "A000001", the Fibonacci numbers from n = 0 to 20 *)
SetAttributes[verifyTest, HoldAll];
verifyTest[code_] := Block[{
    A000001, OEIS`Private`OEISLoadedValues = <||>,
    OEIS`Private`OEISRequest,
    OEIS`Private`OEISbFileMemory = <|
      "A000001" -> Table[{n, Fibonacci[n]}, {n, 0, 20}]
    |>
  },
  OEIS`Private`OEISRequest["A000001"] = <|"name" -> "Test"|>;
  code
];

VerificationTest[
  verifyTest[OEISVerify["A000001", Fibonacci]],
  <|"ID" -> "A000001", "Verified" -> True, "Checked" -> 21,
    "Range" -> {0, 20}, "FailureCount" -> 0, "Failures" -> {},
    "Stopped" -> None|>,
  TestID -> "OEISVerify-correct"
]

VerificationTest[
  verifyTest[
    OEISVerify["A000001", If[# == 7, 14, Fibonacci[#]] &][[
      {"Verified", "FailureCount", "Failures"}]]
  ],
  <|"Verified" -> False, "FailureCount" -> 1,
    "Failures" -> {{7, 14, 13}}|>,
  TestID -> "OEISVerify-one-failure"
]

VerificationTest[
  verifyTest[
    {#["Shift"], Length[#["Failures"]], #["FailureCount"]} & /@ {
      OEISVerify["A000001", Fibonacci[# - 1] &],
      OEISVerify["A000001", Fibonacci[# + 2] &],
      OEISVerify["A000001", N[Fibonacci[#]] &]
    }
  ],
  {{1, 10, 20}, {-2, 10, 21},
    {Missing["KeyAbsent", "Shift"], 10, 21}},
  TestID -> "OEISVerify-shift-and-inexact"
]

VerificationTest[
  verifyTest[
    OEISVerify["A000001", If[# == 5, Pause[60]; 5, Fibonacci[#]] &,
      TimeLimit -> 0.5][[{"Verified", "Checked", "Range", "Stopped"}]]
  ],
  <|"Verified" -> False, "Checked" -> 5, "Range" -> {0, 4},
    "Stopped" -> 5|>,
  TestID -> "OEISVerify-time-limit"
]

VerificationTest[
  verifyTest[{
    OEISVerify["A000001", Fibonacci, MaxTerms -> 3]["Range"],
    OEISVerify["A000001", Fibonacci, MaxTerms -> All]["Checked"],
    OEISVerify["A000001", Fibonacci, MaxTerms -> 0],
    OEISVerify["A000001", Fibonacci, TimeLimit -> "x"]
  }],
  {{0, 2}, 21, $Failed, $Failed},
  {OEIS::maxterms, OEIS::timelimit},
  TestID -> "OEISVerify-options"
]

VerificationTest[
  verifyTest[{
    OEISVerify["A000001"],
    A000001 = {0, 1, 1}; OEISVerify["A000001"],
    A000001 =.; A000001[0] = 0; A000001[1] = 1;
    A000001[n_] := A000001[n] = A000001[n - 1] + A000001[n - 2];
    OEISVerify["A000001", MaxTerms -> 10]["Verified"],
    OEISVerify["A000001"]["Verified"],
    OEISVerify["A000001", A000001]["Verified"]
  }],
  {$Failed, $Failed, True, True, True},
  {OEIS::nodef, OEIS::nodef},
  TestID -> "OEISVerify-session-definition"
]

(* never OEIS against itself: neither with only the loaded values nor
   with a wrong definition hidden behind them *)
VerificationTest[
  verifyTest[
    OEIS`Private`OEISRequest["A000001"] = <|"name" -> "Test"|>;
    OEISFunction["A000001", AddHelp -> False, Output -> False];
    {
      OEISVerify["A000001"],
      A000001[n_] := 7; OEISVerify["A000001", A000001],
      Clear[A000001]; A000001[n_] := 7;
      OEISVerify["A000001"]["Verified"],
      Clear[A000001]; A000001 = Fibonacci;
      OEISVerify["A000001"]["Verified"]
    }
  ],
  {$Failed, $Failed, False, True},
  {OEIS::loaded, OEIS::loaded},
  TestID -> "OEISVerify-not-against-itself"
]

(* OEISCompare with the search of OEIS replaced by each test *)
SetAttributes[compareTest, HoldAll];
compareTest[code_] := Block[
  {OEIS`Private`OEISSearchQuery, Pause, $asked = {}}, code
];
fakeEntry[id_, first_, values_] := <|"ID" -> id, "Description" -> "Test",
  "Data" -> Transpose[
    {Range[first, first + Length[values] - 1], values}]|>;

VerificationTest[
  compareTest[
    OEIS`Private`OEISSearchQuery[_] := {
      fakeEntry["A000001", 0, {0, 1, 1, 2, 3, 5, 8, 13}],
      fakeEntry["A000002", 0, {1, 2, 3, 4, 5, 8}],
      fakeEntry["A000003", -2, {1, 0, 1, -1, 2, -3, 5, -8}]
    };
    OEISCompare[{1, -1, 2, -3, 5}]
  ],
  {
    <|"ID" -> "A000003", "Description" -> "Test", "Match" -> "Exact",
      "Index" -> 0, "Terms" -> 5|>,
    <|"ID" -> "A000001", "Description" -> "Test", "Match" -> "Signs",
      "Index" -> 1, "Terms" -> 5|>
  },
  TestID -> "OEISCompare-exact-first-and-signs"
]

(* 60 terms: only the first ones are searched, those the entry has are
   compared, and one of them that differs discards it *)
VerificationTest[
  compareTest[
    OEIS`Private`OEISSearchQuery[q_] := (AppendTo[$asked, q]; {
      fakeEntry["A000001", 0, Fibonacci[Range[0, 40]]],
      fakeEntry["A000002", 0, ReplacePart[
        Fibonacci[Range[0, 40]], 38 -> 7]]
    });
    {#["ID"], #["Index"], #["Terms"]} & /@
      OEISCompare[Fibonacci[Range[1, 60]]] ->
      (StringLength[First[$asked]] <= 100)
  ],
  {{"A000001", 1, 40}} -> True,
  TestID -> "OEISCompare-more-terms-than-the-entry"
]

VerificationTest[
  compareTest[
    OEIS`Private`OEISSearchQuery[q_] := (AppendTo[$asked, q];
      If[StringContainsQ[q, "start=20"], $Failed,
        Table[fakeEntry["A000001", 1, {1, 2, 3, 4}], {10}]]);
    {
      Length[OEISCompare[{1, 2, 3, 4}, MaxResults -> 15]], $asked,
      Length[OEISCompare[{1, 2, 3, 4}, MaxResults -> 40]]
    }
  ],
  {15, {"1,2,3,4", "1,2,3,4&start=10"}, 20},
  {OEIS::partial},
  TestID -> "OEISCompare-pages"
]

VerificationTest[
  compareTest[
    OEIS`Private`OEISSearchQuery[_] := {};
    {
      OEISCompare[{1, 2, 3}], OEISCompare[{1, 2, 3, 4}, MaxResults -> 101],
      OEIS`Private`OEISSearchQuery[_] := $Failed;
      OEISCompare[{1, 2, 3, 4}]
    }
  ],
  {{}, $Failed, $Failed},
  {OEIS::fewterms, OEIS::maxresults},
  TestID -> "OEISCompare-few-terms-and-failures"
]

VerificationTest[
  verifyTest[
    {#["Match"], #["Index"], #["Terms"]} & /@ {
      OEISCompare[{89, 144, 233, 377}, "A000001"],
      OEISCompare[{89, -144, 233, -377}, "A000001"],
      OEISCompare[{89, 144, 233, 378}, "A000001"]
    }
  ],
  {{"Exact", 11, 4}, {"Signs", 11, 4}, {None, None, 0}},
  TestID -> "OEISCompare-one-sequence-with-its-bfile"
]

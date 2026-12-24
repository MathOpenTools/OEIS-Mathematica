(* ::Package:: *)
(* SPDX-License-Identifier: GPL-3.0-or-later *)
(* Organization: MathOpenTools *)
(* Copyright (C) 2026 Enrique Pérez Herrero *)

(* ::Section:: *)
(*(*OEIS Package: Title and comments*)*)

(* :Title: Package OEIS *)
(* :Context: Utilities`OEIS` *)
(* :Author: Enrique Pérez Herrero *)
(* :Summary:
    Lightweight access to OEIS sequence data through the official JSON API.
*)
(* :Package Version: 3.3.0 *)
(* :Mathematica Version: 11.0.0.0 *)
(* :Links:
The OEIS Foundation Inc:            https://oeisf.org/
OEIS:                               https://oeis.org/
*)
(* :History:
    V. 3.0.0 11 Jul 2026, by Copilot. Rebuilt around the official OEIS JSON API.
    V. 3.0.1 11 Jul 2026. Fixed JSON result parsing (the live API returns a
      bare array, not a {"results": [...]} wrapper), fixed offset parsing
      ("start,digits" strings), fixed BibTeX date parsing (ISO-8601
      timestamps), and added a curl-based fallback for HTTP fetches when
      Mathematica's built-in client is unavailable.
    V. 3.1.0 21 Jul 2026. Converted to a proper Wolfram Language paclet
      (PacletInfo.wl, Kernel/init.m); source moved to Kernel/OEIS.wl.
      OEIS.m at the repository root is kept as a thin backward-compatible
      loader for `Get["OEIS.m"]` users. Fixed OEISbFile so a locally
      predefined ID[n_] is used to compute terms up to VMax, instead of
      truncating to whatever data OEIS already has published. See
      CHANGELOG.md for details.
    V. 3.2.0 24 Dec 2026. Added OEISCode, OEISUpdateStore and an optional
      store on disk (OEISUseStore, OEISStoreInfo, OEISClearStore). Data
      from OEIS is never evaluated. See CHANGELOG.md for details.
    V. 3.3.0 24 Dec 2026. Added OEISCompare (which sequences contain some
      terms) and OEISVerify (a function against the published terms).
*)
(* :Keywords:
    packages, sequence, OEIS
*)
(* :Licence:
    OEIS.m: Wolfram Language package for working with OEIS data.
    Copyright (C) 2026 Enrique Pérez Herrero
    Copyright (C) 2026 MathOpenTools
*)

BeginPackage["OEIS`"];

OEISServerURL::usage = "Base URL for OEIS.";
OEISTotalNumberOfSequences::usage =
  "OEISTotalNumberOfSequences[] returns the highest A-number in use, " <>
  "an estimate of the number of OEIS sequences.";
OEISValidateIDQ::usage =
  "OEISValidateIDQ[ID] checks that the sequence identifier has the " <>
  "expected OEIS format.";
OEISImport::usage =
  "OEISImport[ID,element] retrieves data from OEIS using the " <>
  "official JSON API.";
OEISURL::usage = "OEISURL[ID] gives the OEIS sequence URL for an ID.";
OEISFunction::usage =
  "OEISFunction[ID] creates a function named with the OEIS ID and " <>
  "preloads the available data.";
OEISExport::usage =
  "OEISExport[ID,filename] exports OEIS data to a supported file " <>
  "format.";
OEISbFile::usage =
  "OEISbFile[ID,VMax,filename] writes a b-file compatible with the " <>
  "OEIS package.";
OEISData::usage =
  "OEISData[ID] returns the full OEIS entry for ID as an " <>
  "Association, e.g. for Dataset[OEISData[ID]].";
OEISSearch::usage =
  "OEISSearch[text] searches OEIS by free text; " <>
  "OEISSearch[{n1,n2,...}] searches by a sequence of numbers. " <>
  "Returns a list of Entry Associations.";
OEISRelated::usage =
  "OEISRelated[ID] returns the IDs of sequences OEIS " <>
  "cross-references from ID's entry.";
OEISCitation::usage =
  "OEISCitation[ID,format] returns a citation string for ID in the " <>
  "given format (\"BibTeX\" or \"Wiki\").";
OEISUpdateStore::usage =
  "OEISUpdateStore[ID] downloads the entry of ID again, and its " <>
  "b-file if it was in use, instead of the copy kept for the " <>
  "session or in the store. If OEIS does not answer, the copy stays.";
OEISUseStore::usage =
  "OEISUseStore[] keeps on disk the entries and b-files downloaded " <>
  "from now on, and reads them from there, also in later sessions.\n" <>
  "OEISUseStore[directory] keeps them in directory.\n" <>
  "OEISUseStore[None] stops using the store. MaxAge -> n sets the " <>
  "days after which a copy is downloaded again (30).";
OEISStoreInfo::usage =
  "OEISStoreInfo[] lists the files of the store, with their date " <>
  "and size, e.g. for Dataset[OEISStoreInfo[]].";
OEISClearStore::usage =
  "OEISClearStore[] deletes the files of the store and returns how " <>
  "many; OEISClearStore[ID] or OEISClearStore[{ID1, ID2, ...}] only " <>
  "those of these sequences.";
OEISRandom::usage =
  "OEISRandom[] returns the Entry Association for a randomly " <>
  "chosen OEIS sequence.";
OEISGraph::usage =
  "OEISGraph[ID] returns a Graph of ID and the sequences it " <>
  "cross-references, from OEISRelated.";
OEISSequence::usage =
  "OEISSequence[ID] represents an OEIS sequence; " <>
  "OEISSequence[ID][\"Property\"] accesses \"Values\", \"Data\", " <>
  "\"Plot\", \"Description\", \"Author\", \"Date\", \"Offset\", " <>
  "\"Formula\", \"Keywords\", \"References\", \"Related\", " <>
  "\"Graph\", \"Citation\", \"URL\" or \"Entry\".";
OEISCode::usage =
  "OEISCode[ID] returns the Mathematica program OEIS lists for ID, " <>
  "as a string, without running it.\n" <>
  "OEISCode[ID, Define -> True] runs it and defines it in the " <>
  "current session under the name ID, so it can be reused directly. " <>
  "It is third-party, community-submitted code: read it first.";
OEISCompare::usage =
  "OEISCompare[{n1, n2, ...}] gives the OEIS sequences that contain " <>
  "these terms, one after the other: \"Match\" is \"Exact\" or, if " <>
  "only the signs differ, \"Signs\", and \"Index\" the n at which they " <>
  "start.\n" <>
  "OEISCompare[{n1, n2, ...}, ID] compares them only with ID, also " <>
  "with its b-file. MaxResults -> n sets how many results of the " <>
  "OEIS search are looked at (10, up to 100).";
OEISVerify::usage =
  "OEISVerify[ID, f] compares f[n] with the published terms of ID, " <>
  "from its b-file, and returns an Association with the result.\n" <>
  "OEISVerify[ID] checks the definition ID[n_] := ... of the " <>
  "session. MaxTerms -> n sets how many terms are compared (1000, or " <>
  "All) and TimeLimit -> t the seconds allowed to compute them (30).";

bFile::usage = "bFile";
URL::usage = "URL";
URLType::usage = "URLType";
AddHelp::usage = "AddHelp";
Output::usage = "Output";
Define::usage = "Define";
MaxAge::usage = "MaxAge";
MaxResults::usage = "MaxResults";
MaxTerms::usage = "MaxTerms";
TimeLimit::usage = "TimeLimit";

OEIS::conopen = "Cannot connect to OEIS Server: `1`";
OEIS::bFile = "Cannot read OEIS data from the official JSON API: `1`";
OEIS::ID = "`1` is not a valid OEIS ID";
OEIS::terms = "Ignoring malformed sequence terms returned by OEIS: `1`";
OEIS::random = "Could not find a valid random sequence after `1` attempts.";
OEIS::nomath = "No Mathematica program is listed for `1` on OEIS.";
OEIS::codeparse =
  "Could not parse or evaluate the Mathematica program OEIS lists " <>
  "for `1`.";

OEIS::stale =
  "OEIS did not answer: using the copy of `1` stored on `2`.";
OEIS::nostore =
  "There is no store in use: OEISUseStore[] starts one.";
OEIS::storedir = "The directory `1` cannot be used for the store.";
OEIS::maxage = "MaxAge -> `1` should be a number of days, or Infinity.";
OEIS::fewterms =
  "With only `1` terms, many sequences match by chance: at least 4 " <>
  "are needed for a useful answer.";
OEIS::maxresults =
  "MaxResults -> `1` should be an integer from 1 to 100.";
OEIS::partial =
  "OEIS did not answer after the first `1` results: the list may be " <>
  "incomplete.";
OEIS::nodef =
  "There is no function `1`[n] to verify: define it, or give one as " <>
  "the second argument.";
OEIS::loaded =
  "`1` has the values that OEISFunction loaded from OEIS, so it would " <>
  "be compared with itself: use ClearAll[`1`] and define it again, or " <>
  "give a function as the second argument.";
OEIS::maxterms = "MaxTerms -> `1` should be a positive integer, or All.";
OEIS::timelimit =
  "TimeLimit -> `1` should be a positive number of seconds, or Infinity.";

Unprotect["`*"]; 
Begin["`Private`"];

OEISServerURL = "https://oeis.org/";

(* Seconds allowed for one request to OEIS before giving up. *)
OEISTimeout = 30;

(* True only for the two booleans: Element[x, Booleans] is not a test,
   it evaluates to True or False (both Symbols) for any x. *)
OEISBooleanQ[x_] := x === True || x === False;

ClearAll[
  OEISJSONURL, OEISQueryURL, OEISReadJSON, OEISReadJSONQuery,
  OEISReadJSONViaCurl, OEISReadJSONViaCurlQuery, OEISGetResult,
  OEISGetResults, OEISFormatID, OEISEntryAssociation, OEISLookupValue,
  OEISParseTerms, OEISParseInteger, OEISReadbFile, OEISFetchViaCurl,
  OEISMakePairs, OEISParseOffset, OEISParseDateTokens,
  OEISRequest, OEISDownloadEntry, OEISDownloadbFile, OEISParsebFile,
  OEISDownload, OEISFetchFile, OEISFetchFileViaCurl, OEISReadFile,
  OEISStoreFile, OEISPendingFile, OEISKeepFile, OEISDropFile,
  OEISStoredQ, OEISStoreFiles, OEISFromStore, OEISForget,
  OEISLocalFunction, OEISFindShift, OEISSearchHead, OEISSearchPages,
  OEISMatchTerms, OEISMatchAt
];

(* Build the official OEIS search URL for an arbitrary query string, e.g.
   "id:A000045", a free-text search or a comma-joined list of terms --
   ID lookup is just the "id:ID" special case of a general OEIS search. *)
OEISQueryURL[query_String] :=
  OEISServerURL <> "search?q=" <> query <> "&fmt=json";
OEISJSONURL[ID_String] := OEISQueryURL["id:" <> ID];

(* Download and parse the JSON payload returned by OEIS for an arbitrary
   query. Falls back to an external curl call when Mathematica's built-in
   HTTP client cannot be used (e.g. a broken/mismatched CURLLink on some
   Linux installs), so the package keeps working either way. *)
OEISReadJSONQuery[query_String] := Module[{result},
  result = Quiet@Check[
    TimeConstrained[
      Import[OEISQueryURL[query], "JSON"], OEISTimeout, $Failed
    ],
    $Failed
  ];
  If[result === $Failed, result = OEISReadJSONViaCurlQuery[query]];
  result
];
OEISReadJSON[ID_String] := OEISReadJSONQuery["id:" <> ID];

(* Download a published b-file (lines "n a(n)", "#" comments) and parse
   it. Gives $Failed if it cannot be read. *)
OEISDownloadbFile[ID_String] := Module[{url, text},
  url = OEISURL[ID, bFile -> True];
  text = Quiet@Check[
    TimeConstrained[Import[url, "Text"], OEISTimeout, $Failed],
    $Failed
  ];
  If[!StringQ[text], text = OEISFetchViaCurl[url]];
  OEISParsebFile[text]
];

(* The {n, a(n)} pairs of a b-file. Every line must start with two
   integers, checked before reading them, and only the numbers are
   read: nothing is evaluated. ReadList is several times faster than
   going term by term, in files of 100,000 of them. *)
OEISParsebFile[text_] := Module[{lines, stream, pairs},
  If[!StringQ[text], Return[$Failed]];
  lines = Select[
    StringTrim[StringSplit[text, "\n"]],
    # =!= "" && !StringStartsQ[#, "#"] &
  ];
  If[lines === {} || !AllTrue[
      StringMatchQ[
        lines, RegularExpression["-?[0-9]+\\s+-?[0-9]+(\\s.*)?"]
      ], TrueQ
    ],
    Return[$Failed]
  ];
  (* without what follows the two numbers *)
  lines = StringReplace[
    lines, RegularExpression["^(\\S+\\s+\\S+).*$"] -> "$1"
  ];
  stream = StringToStream[StringRiffle[lines, "\n"]];
  pairs = ReadList[stream, {Number, Number}];
  Close[stream];
  pairs
];

(* The entries and the b-files already read, kept for the rest of the
   session; a failed download is not kept. *)
OEISEntryMemory = <||>;
OEISbFileMemory = <||>;

(* The values OEISFunction has given to each symbol, so that OEISVerify
   does not compare OEIS with itself. *)
OEISLoadedValues = <||>;

(* Without IDs, forgets everything *)
OEISForget[] := (OEISEntryMemory = <||>; OEISbFileMemory = <||>;);
OEISForget[IDs_List] := (
  OEISEntryMemory = KeyDrop[OEISEntryMemory, IDs];
  OEISbFileMemory = KeyDrop[OEISbFileMemory, IDs];
);

OEISReadbFile[ID_String] := Module[{pairs},
  If[KeyExistsQ[OEISbFileMemory, ID], Return[OEISbFileMemory[ID]]];
  pairs = If[OEISStoreDirectory === None,
    OEISDownloadbFile[ID], OEISFromStore[ID, "bFile"]
  ];
  If[pairs =!= $Failed, OEISbFileMemory[ID] = pairs];
  pairs
];

(* Fetch any OEIS URL as text with the system curl, for when
   Mathematica's own HTTP client fails (see OEISReadJSONViaCurlQuery). *)
OEISFetchViaCurl[url_String] := Module[{proc},
  proc = Quiet@Check[
    RunProcess[{
      "bash", "-c",
      "unset LD_LIBRARY_PATH; exec curl -sSfL --max-time \"$2\" \"$1\"",
      "curl-oeis", url, ToString[OEISTimeout]
    }],
    $Failed
  ];
  If[proc === $Failed || proc["ExitCode"] =!= 0, $Failed,
    proc["StandardOutput"]]
];

OEISReadJSONViaCurlQuery[query_String] := Module[{proc},
  (* Mathematica prepends its own bundled libraries to LD_LIBRARY_PATH,
     which can make an external curl load an incompatible libcurl.so;
     unset it in the subshell so the system's own curl runs cleanly. *)
  proc = Quiet@Check[
    RunProcess[{
      "bash", "-c",
      "unset LD_LIBRARY_PATH; exec curl -sS --max-time \"$2\" \"$1\"",
      "curl-oeis", OEISQueryURL[query], ToString[OEISTimeout]
    }],
    $Failed
  ];
  If[proc === $Failed || proc["ExitCode"] =!= 0, Return[$Failed]];
  Quiet@Check[ImportString[proc["StandardOutput"], "JSON"], $Failed]
];
OEISReadJSONViaCurl[ID_String] := OEISReadJSONViaCurlQuery["id:" <> ID];

(* Normalize the JSON structure OEIS returns into a plain list of result
   entries. The live API returns a bare JSON array of results;
   older/alternate endpoints wrap it as {"results": [...]}, so both
   shapes are handled. *)
OEISGetResults[json_] := Which[
  ListQ[json], json,
  AssociationQ[json], Lookup[json, "results", {}],
  True, {}
];

(* Extract just the first result entry, for the common single-ID case. *)
OEISGetResult[json_] := Module[{entries = OEISGetResults[json]},
  If[ListQ[entries] && Length[entries] > 0, First[entries], Missing["NotFound"]]
];

(* OEIS search results report the sequence number as a plain integer
   (e.g. 45), not the canonical "A000045" ID string -- and confusingly,
   the JSON "id" field is the *legacy* Handbook of Integer Sequences
   M/N-number (e.g. "M0692 N0256"), not an A-number at all. *)
OEISFormatID[number_Integer] := "A" <> StringPadLeft[ToString[number], 6, "0"];

(* Try several possible field names and return the first value that exists. *)
OEISLookupValue[entry_, names_List] := Module[{values},
  values = DeleteCases[
    Lookup[entry, #, Missing["NotFound"]] & /@ names,
    Missing["NotFound"], {1}
  ];
  If[Length[values] > 0, First[values], Missing["NotFound"]]
];

(* Convert the raw terms returned by OEIS into a list of integers. The
   OEIS "data" field is a comma-separated string of integers; each term
   is checked to be an optionally signed run of digits and converted
   with FromDigits, so no text from the server is ever evaluated and big
   integers keep their exact value. Malformed data gives {} and a
   message. *)
OEISParseTerms[raw_] := Module[{value = raw, tokens},
  If[MissingQ[value] || value === $Failed || value === "", Return[{}]];
  If[AssociationQ[value], value = Lookup[value, "data", ""]];
  If[ListQ[value] && VectorQ[value, IntegerQ], Return[value]];
  value = If[ListQ[value],
    StringRiffle[ToString /@ Flatten[value], ","],
    ToString[value]
  ];
  tokens = StringSplit[value, RegularExpression["[\\s,;]+"]];
  If[tokens === {}, Return[{}]];
  If[!AllTrue[tokens, StringMatchQ[#, RegularExpression["-?[0-9]+"]] &],
    Message[OEIS::terms, StringTake[value, UpTo[60]]];
    Return[{}]
  ];
  OEISParseInteger /@ tokens
];

(* An optionally signed string of digits to an exact integer. *)
OEISParseInteger[token_String] := If[StringTake[token, 1] === "-",
  -FromDigits[StringDrop[token, 1]],
  FromDigits[token]
];

(* Build the standard {n, value} pairs used by the package. *)
OEISMakePairs[terms_List, offset_Integer: 1] :=
  MapIndexed[{offset + #2[[1]] - 1, #1} &, terms];

(* OEIS reports the offset as "start,digits" (e.g. "0,4"); only the
   leading number is the actual starting index n for the data terms. *)
OEISParseOffset[raw_] := Module[{value = raw, first},
  If[MissingQ[value] || value === $Failed, Return[1]];
  If[IntegerQ[value], Return[value]];
  first = StringSplit[ToString[value], ","];
  first = If[first === {}, "1", StringTrim[first[[1]]]];
  If[StringMatchQ[first, RegularExpression["-?[0-9]+"]],
    OEISParseInteger[first],
    1
  ]
];

(* OEIS reports dates as ISO-8601 timestamps (e.g. "1991-04-30T03:00:00-04:00");
   this returns {monthShortName, day, year} for use in citation exports. *)
OEISParseDateTokens[raw_] := Module[{value = raw, dateObj},
  If[ListQ[value], value = If[Length[value] > 0, First[value], ""]];
  If[!StringQ[value] || StringLength[value] < 10, Return[{ToString[value]}]];
  dateObj = Quiet@Check[
    DateObject[DateList[StringTake[value, 10]], "Day"], $Failed
  ];
  If[dateObj === $Failed, Return[{value}]];
  {
    DateString[dateObj, "MonthNameShort"],
    DateString[dateObj, "Day"],
    DateString[dateObj, "Year"]
  }
];

(* Names in the OEIS "author" field, for the citations. The field is free
   text: names, registered ones between underscores, joined by commas or
   "and", then dates and often a credit ("_N. J. A. Sloane_, Apr 14 2010,
   based on a communication from _Don Knuth_"). The names are read up to
   the first text that is neither a name nor a date. If it starts with
   such a text, all the registered names are returned. *)
OEISAuthorNames[raw_List] := Module[{text, names},
  text = StringRiffle[raw, ", "];
  names = OEISLeadingNames[text];
  If[names === {},
    names = StringReplace[#, "_" -> ""] & /@
      StringCases[text, RegularExpression["_[^_]+_"]]
  ];
  DeleteDuplicates[names]
];

OEISLeadingNames[text_String] := Module[{names = {}, name},
  Catch[
    Do[
      If[StringMatchQ[token, "_" ~~ __ ~~ "_"],
        AppendTo[names, StringTrim[StringReplace[token, "_" -> ""]]],
        Do[
          name = StringTrim[
            StringReplace[part, RegularExpression["\\(.*"] -> ""]
          ];
          If[!StringMatchQ[name, RegularExpression["\\W*"]] &&
              !OEISDateTextQ[name],
            If[!OEISPlainNameQ[name], Throw[names]];
            AppendTo[names, name]
          ];
          If[!StringFreeQ[part, "("], Throw[names]],
          {part, StringSplit[" " <> token <> " ", " and " | " & "]}
        ]
      ],
      {token, StringCases[text, RegularExpression["_[^_]+_|[^_,]+"]]}
    ];
    names
  ]
];

(* Words in capitals, with particles ("de") *)
OEISPlainNameQ[text_String] := AllTrue[StringSplit[text],
  UpperCaseQ[StringTake[#, 1]] || MemberQ[
    {"de", "la", "van", "von", "der", "den", "da", "di", "du"}, #
  ] &
];

(* "1964", "Apr 28 1994", "Apr 1994" or, from "Apr 28, 1994", "Apr 28" *)
OEISDateTextQ[text_String] := StringMatchQ[text, RegularExpression[
  "([0-9]{4}|" <>
  "[A-Za-z]{3,9}\\.? ([0-9]{1,2} )?[0-9]{4}|" <>
  "[A-Za-z]{3,9}\\.? [0-9]{1,2}|" <>
  "[0-9]{1,2} [A-Za-z]{3,9}\\.? [0-9]{4})\\.?"
]];

(* Build the normalized "Entry" Association directly from an already-
   fetched raw JSON entry -- no network access here, so it is safe to
   call for every result of a multi-result OEISSearch as well as for
   the single-ID OEISImport[ID,"Entry"], without triggering any extra
   fetches. "Formula" is the one field not exposed as its own element,
   only here (and via OEISCitation, which reads it from this same
   Association). *)
OEISEntryAssociation[ID_String, entry_] := Module[
  {raw, terms, offset, description, author, date, formula},
  raw = OEISLookupValue[entry, {"data", "seq", "values", "terms"}];
  terms = OEISParseTerms[raw];
  offset = OEISParseOffset[
    OEISLookupValue[entry, {"offset", "start", "from"}]
  ];

  description = OEISLookupValue[entry, {"name", "title"}];
  If[MissingQ[description], description = ""];

  author = OEISLookupValue[entry, {"author", "createdby", "created_by"}];
  Which[MissingQ[author], author = {}, !ListQ[author], author = {author}];

  date = OEISLookupValue[entry, {"date", "created", "updated"}];
  date = If[MissingQ[date] || date === "", {""}, OEISParseDateTokens[date]];

  formula = OEISLookupValue[entry, {"formula"}];
  formula = Which[
    MissingQ[formula], {}, ListQ[formula], formula, True, {formula}
  ];

  <|
    "ID" -> ID,
    "Description" -> description,
    "Author" -> author,
    "Date" -> date,
    "Offset" -> offset,
    "Data" -> If[terms === {}, {}, OEISMakePairs[terms, offset]],
    "Formula" -> formula
  |>
];

(* Fetches and validates one complete OEIS entry, always from OEIS. *)
OEISDownloadEntry[ID_String] := Module[{json, result},
  json = OEISReadJSON[ID];
  If[json === $Failed, Return[$Failed]];
  result = OEISGetResult[json];
  If[MissingQ[result], $Failed, result]
];

(* Single point of contact with the network: the entry for a given ID,
   memoized for the rest of the
   session so that OEISImport/OEISFunction/OEISExport/OEISbFile -- which
   each ask for several elements of the same ID in turn -- only hit the
   network once per ID, not once per element. Only successful lookups
   are cached (via the assignment on the last line); a $Failed result
   is returned but deliberately left unmemoized, so a transient network
   or server problem doesn't permanently poison the cache for the rest
   of the session. *)
OEISRequest[ID_String] := Module[{entry},
  If[KeyExistsQ[OEISEntryMemory, ID], Return[OEISEntryMemory[ID]]];
  entry = If[OEISStoreDirectory === None,
    OEISDownloadEntry[ID], OEISFromStore[ID, "Entry"]
  ];
  If[entry =!= $Failed, OEISEntryMemory[ID] = entry];
  entry
];

(* ---- The store: copies on disk, only after OEISUseStore ----

   One file per download, exactly as OEIS sends it: A000045.json for the
   entry and b000045.txt for the b-file. They are read with the same
   checks as a download, never evaluated, and their age is the date of
   the file. *)

(* Days a copy lasts by default *)
OEISStoreDays = 30;

OEISStoreDirectory = None;
OEISStoreMaxAge = OEISStoreDays;

(* The only names the store writes, and so the only ones it deletes: the
   directory may have other files. The pending ones carry the process *)
OEISStoreName =
  RegularExpression["(A[0-9]{6}\\.json|b[0-9]{6}\\.txt)(\\.[0-9]+\\.new)?"];

OEISStoreFile[ID_String, kind_String] := FileNameJoin[{
  OEISStoreDirectory,
  If[kind === "Entry",
    ID <> ".json", OEISURL[ID, URL -> False, bFile -> True]
  ]
}];
OEISPendingFile[ID_String, kind_String] :=
  OEISStoreFile[ID, kind] <> "." <> ToString[$ProcessID] <> ".new";

(* Save a URL as it comes, with the system curl if Mathematica cannot
   (see OEISReadJSONQuery). True or False. *)
OEISFetchFile[url_String, file_String] := Module[{saved},
  saved = Quiet@Check[
    TimeConstrained[URLSave[url, file], OEISTimeout, $Failed], $Failed
  ];
  (saved =!= $Failed && FileExistsQ[file]) ||
    OEISFetchFileViaCurl[url, file]
];
OEISFetchFileViaCurl[url_String, file_String] := Module[{proc},
  proc = Quiet@Check[
    RunProcess[{
      "bash", "-c",
      "unset LD_LIBRARY_PATH; " <>
      "exec curl -sSfL --max-time \"$3\" -o \"$2\" \"$1\"",
      "curl-oeis", url, file, ToString[OEISTimeout]
    }],
    $Failed
  ];
  proc =!= $Failed && proc["ExitCode"] === 0
];

(* The entry or the pairs in a file, or $Failed *)
OEISReadFile[file_String, "Entry"] := Module[{json, result},
  json = Quiet@Check[Import[file, "JSON"], $Failed];
  If[json === $Failed, Return[$Failed]];
  result = OEISGetResult[json];
  If[MissingQ[result], $Failed, result]
];
OEISReadFile[file_String, "bFile"] :=
  OEISParsebFile[Quiet@Check[Import[file, "Text"], $Failed]];

(* Download without touching the copy in use. With a store, the file
   waits as pending until OEISKeepFile; one that cannot be read is
   deleted. *)
OEISDownload[ID_String, kind_String] := Module[{file, url, value},
  If[OEISStoreDirectory === None,
    Return[If[kind === "Entry",
      OEISDownloadEntry[ID], OEISDownloadbFile[ID]
    ]]
  ];
  file = OEISPendingFile[ID, kind];
  url = If[kind === "Entry", OEISJSONURL[ID], OEISURL[ID, bFile -> True]];
  value = If[OEISFetchFile[url, file], OEISReadFile[file, kind], $Failed];
  If[value === $Failed, OEISDropFile[file]];
  value
];
OEISDropFile[file_String] := If[FileExistsQ[file], DeleteFile[file]];
OEISKeepFile[ID_String, kind_String] := If[OEISStoreDirectory =!= None,
  OEISDropFile[OEISStoreFile[ID, kind]];
  RenameFile[OEISPendingFile[ID, kind], OEISStoreFile[ID, kind]]
];

OEISStoredQ[ID_String, kind_String] :=
  OEISStoreDirectory =!= None && FileExistsQ[OEISStoreFile[ID, kind]];

(* The copy, if it is recent; if not, a download; and if OEIS does not
   answer, the old copy, with a message. *)
OEISFromStore[ID_String, kind_String] := Module[{file, value, old},
  file = OEISStoreFile[ID, kind];
  old = If[OEISStoredQ[ID, kind], OEISReadFile[file, kind], $Failed];
  If[old =!= $Failed && !OEISExpiredQ[file], Return[old]];
  value = OEISDownload[ID, kind];
  Which[
    value =!= $Failed, OEISKeepFile[ID, kind]; value,
    old =!= $Failed,
      Message[
        OEIS::stale, ID,
        DateString[FileDate[file], {"Year", "-", "Month", "-", "Day"}]
      ];
      old,
    True, $Failed
  ]
];
OEISExpiredQ[file_String] :=
  AbsoluteTime[] - AbsoluteTime[FileDate[file]] > 86400 OEISStoreMaxAge;

Options[OEISUseStore] = {MaxAge -> OEISStoreDays};

(* The memory of the session is emptied so that what was already
   downloaded also gets to the store. *)
OEISUseStore[
  dir : (_String | None | Automatic) : Automatic, OptionsPattern[]
] := Module[{days = OptionValue[MaxAge], path},
  If[!(TrueQ[NonNegative[days]] || days === Infinity),
    Message[OEIS::maxage, days]; Return[$Failed]
  ];
  If[dir === None, OEISStoreDirectory = None; Return[None]];
  path = If[dir === Automatic,
    FileNameJoin[{$UserBaseDirectory, "ApplicationData", "OEIS"}],
    ExpandFileName[dir]
  ];
  If[!DirectoryQ[path],
    Quiet[CreateDirectory[path, CreateIntermediateDirectories -> True]]
  ];
  If[!DirectoryQ[path],
    Message[OEIS::storedir, path]; Return[$Failed]
  ];
  OEISForget[];
  OEISStoreMaxAge = days;
  OEISStoreDirectory = path
];

OEISStoreFiles[] := Select[
  FileNames["*", OEISStoreDirectory],
  StringMatchQ[FileNameTake[#], OEISStoreName] && !DirectoryQ[#] &
];

OEISStoreInfo[] := If[OEISStoreDirectory === None,
  Message[OEIS::nostore]; $Failed,
  <|
    "ID" -> "A" <> StringTake[FileNameTake[#], {2, 7}],
    "File" -> FileNameTake[#],
    "Date" -> DateString[
      FileDate[#], {"Year", "-", "Month", "-", "Day"}
    ],
    "Bytes" -> FileByteCount[#],
    "Expired" -> OEISExpiredQ[#]
  |> & /@ Select[OEISStoreFiles[], !StringEndsQ[#, ".new"] &]
];

OEISClearStore[] := Module[{files},
  If[OEISStoreDirectory === None,
    Message[OEIS::nostore]; Return[$Failed]
  ];
  files = OEISStoreFiles[];
  DeleteFile[files]; OEISForget[];
  Length[files]
];
OEISClearStore[ID_String?OEISValidateIDQ] := OEISClearStore[{ID}];
OEISClearStore[IDs_List?OEISValidateIDQ] := Module[{files},
  If[OEISStoreDirectory === None,
    Message[OEIS::nostore]; Return[$Failed]
  ];
  files = Select[OEISStoreFiles[],
    MemberQ[IDs, "A" <> StringTake[FileNameTake[#], {2, 7}]] &
  ];
  DeleteFile[files]; OEISForget[IDs];
  Length[files]
];

(* Replaces what is kept for ID with what OEIS publishes now. Both
   downloads come first: if one fails, nothing changes. *)
OEISUpdateStore[ID_?OEISValidateIDQ] := Module[{entry, pairs},
  entry = OEISDownload[ID, "Entry"];
  If[entry === $Failed,
    Message[OEIS::conopen, OEISJSONURL[ID]]; Return[$Failed]
  ];
  If[KeyExistsQ[OEISbFileMemory, ID] || OEISStoredQ[ID, "bFile"],
    pairs = OEISDownload[ID, "bFile"];
    If[pairs === $Failed,
      If[OEISStoreDirectory =!= None,
        OEISDropFile[OEISPendingFile[ID, "Entry"]]
      ];
      Message[OEIS::conopen, OEISURL[ID, bFile -> True]];
      Return[$Failed]
    ];
    OEISKeepFile[ID, "bFile"];
    OEISbFileMemory[ID] = pairs
  ];
  OEISKeepFile[ID, "Entry"];
  OEISEntryMemory[ID] = entry;
  ID
];

SetAttributes[OEISUpdateStore, {Listable}];

Options[OEISTotalNumberOfSequences] = {URL -> True};

(* OEIS numbers its sequences consecutively, so the highest A-number in
   use (that of the newest sequences, keyword "new" sorted by creation)
   estimates how many there are. Asked once per session and only on
   demand, not when the package loads. URL -> False never connects: it
   gives the value already found in this session, or Missing. *)
OEISTotalNumberOfSequences[OptionsPattern[OEISTotalNumberOfSequences]] :=
  Module[{urlQ, json, numbers},
    urlQ = OptionValue[URL];
    If[!OEISBooleanQ[urlQ],
      Message[General::opttf, "URL", urlQ]; Return[$Failed]
    ];
    If[IntegerQ[OEISSequenceCount], Return[OEISSequenceCount]];
    If[!urlQ, Return[Missing["NotAvailable"]]];
    json = OEISReadJSONQuery["keyword:new&sort=created"];
    numbers = Select[
      Lookup[OEISGetResults[json], "number", Nothing], IntegerQ
    ];
    If[json === $Failed || numbers === {},
      Message[OEIS::conopen, OEISServerURL]; Return[$Failed]
    ];
    OEISSequenceCount = Max[numbers]
  ];

(* Validate that the supplied identifier has the canonical OEIS shape,
   such as A000045. *)
OEISValidateIDQ[ID_String] := Module[{ok},
  ok = StringMatchQ[ID, RegularExpression["A[0-9]{6}"]];
  If[!ok, Message[OEIS::ID, ID]];
  ok
];

OEISValidateIDQ[ID_List] := And @@ (OEISValidateIDQ /@ ID);

OEISValidateIDQ[other_] := (Message[General::string, "ID", 1]; $Failed);

(* Main importer: retrieve the requested piece of information for one
   or more OEIS IDs. *)
OEISImport[ID_?OEISValidateIDQ, element_ : "Data"] := Module[
  {entry, result, offset, raw, terms},
  entry = OEISRequest[ID];
  Which[
    entry === $Failed,
      Message[OEIS::conopen, OEISJSONURL[ID]];
      Return[$Failed],

    element === "Data",
      raw = OEISLookupValue[entry, {"data", "seq", "values", "terms"}];
      terms = OEISParseTerms[raw];
      If[terms === {}, Return[{}]];
      offset = OEISParseOffset[
    OEISLookupValue[entry, {"offset", "start", "from"}]
  ];
      result = OEISMakePairs[terms, offset];
      result,

    element === "Description",
      result = OEISLookupValue[entry, {"name", "title"}];
      If[MissingQ[result], result = ""];
      result,

    element === "Author",
      result = OEISLookupValue[entry, {"author", "createdby", "created_by"}];
      If[MissingQ[result], result = {}];
      If[!ListQ[result], result = {result}];
      result,

    element === "Date",
      result = OEISLookupValue[entry, {"date", "created", "updated"}];
      If[MissingQ[result] || result === "", Return[{""}]];
      OEISParseDateTokens[result],

    element === "Image",
      Message[
        OEIS::bFile, "Image data is not exposed by the official JSON API."
      ];
      $Failed,

    element === "bFile",
      OEISReadbFile[ID],

    element === "Offset" || element === "MinData",
      offset = OEISParseOffset[
        OEISLookupValue[entry, {"offset", "start", "from"}]
      ];
      offset,

    element === "MaxData",
      result = OEISImport[ID, "Data"];
      If[result === $Failed || result === {}, $Failed, First[Last[result]]],

    element === "Entry",
      (* A single Association bundling every element, for callers who
         want the whole entry at once. Built by OEISEntryAssociation,
         the same helper OEISSearch uses for its (possibly many)
         results, so this can never drift out of sync with what each
         element returns on its own. *)
      OEISEntryAssociation[ID, entry],

    True,
      Message[General::optx, element, 2];
      $Failed
  ]
];

SetAttributes[OEISImport, {Listable}];

(* Convenience wrapper: the full Entry Association for one or more IDs,
   e.g. for Dataset[OEISData["A000045"]] or Dataset[OEISData[{"A000045",
   "A000040"}]] (Listable, like OEISImport). *)
OEISData[ID_?OEISValidateIDQ] := OEISImport[ID, "Entry"];
SetAttributes[OEISData, {Listable}];

(* Search OEIS by free text (OEISSearch["prime gaps"]) or by a sequence
   of numbers (OEISSearch[{1,1,2,3,5}]), returning up to OEIS's default
   page size (10) of results as a list of Entry Associations -- built
   directly from this one search response via OEISEntryAssociation, so
   none of the results trigger any further per-ID network fetches. *)
OEISSearch[query_String] := OEISSearchQuery[URLEncode[query]];
OEISSearch[query : {__?NumericQ}] :=
  OEISSearchQuery[StringRiffle[ToString /@ query, ","]];

OEISSearchQuery[q_String] := Module[{json, entries},
  json = OEISReadJSONQuery[q];
  If[json === $Failed,
    Message[OEIS::conopen, OEISQueryURL[q]]; Return[$Failed]
  ];
  entries = OEISGetResults[json];
  If[entries === {}, Return[{}]];
  OEISEntryAssociation[
    OEISFormatID[OEISLookupValue[#, {"number"}]], #
  ] & /@ entries
];

(* IDs of sequences OEIS cross-references from this one's "xref" field
   (its "Cf. A000032, ..." / "See also A001622" style comments), e.g.
   for building a graph of related sequences. Order follows appearance
   in the xref text; duplicates removed. *)
OEISRelated[ID_?OEISValidateIDQ] := Module[{entry, xref},
  entry = OEISRequest[ID];
  If[entry === $Failed,
    Message[OEIS::conopen, OEISJSONURL[ID]]; Return[$Failed]
  ];
  xref = OEISLookupValue[entry, {"xref"}];
  If[MissingQ[xref], Return[{}]];
  If[!ListQ[xref], xref = {xref}];
  DeleteDuplicates[DeleteCases[
    StringCases[StringRiffle[xref, " "], RegularExpression["A[0-9]{6}"]],
    ID
  ]]
];

(* A Graph of ID and the sequences it cross-references (from
   OEISRelated), star-shaped around ID. Uses only the single fetch
   OEISRelated already makes -- does not also fetch each related
   sequence's own cross-references, which would mean one additional
   network round-trip per related ID (up to ~90 for a well-referenced
   sequence like A000045) just to draw a graph. *)
OEISGraph[ID_?OEISValidateIDQ] := Module[{related},
  related = OEISRelated[ID];
  If[related === $Failed, Return[$Failed]];
  If[related === {},
    Graph[{ID}, {}, VertexLabels -> "Name"],
    Graph[
      Prepend[related, ID],
      UndirectedEdge[ID, #] & /@ related,
      VertexLabels -> "Name",
      VertexStyle -> {ID -> Orange},
      GraphLayout -> "SpringElectricalEmbedding"
    ]
  ]
];

(* No dedicated "random sequence" endpoint exists on OEIS, so this picks
   a random A-number and retries on a miss (a withdrawn/merged/not-yet-
   assigned number). 420000 is a deliberately generous, hand-padded
   upper bound (OEIS held ~397,692 sequences as of 2026-07-23) so this
   keeps working without adjustment as the database grows; it only
   costs a few extra retries once the real max is closer to it. *)
OEISRandom[] := Module[
  {maxAttempts = 25, maxID = 420000, id, entry, found = $Failed},
  Do[
    id = OEISFormatID[RandomInteger[{1, maxID}]];
    entry = OEISRequest[id];
    If[entry =!= $Failed, found = OEISEntryAssociation[id, entry]; Break[]],
    {maxAttempts}
  ];
  If[found === $Failed, Message[OEIS::random, maxAttempts]];
  found
];

Options[OEISURL] = {URL -> True, bFile -> False};

(* Build the sequence URL or the b-file URL, depending on the chosen
   option. *)
OEISURL[ID_?OEISValidateIDQ, OptionsPattern[OEISURL]] := Module[
  {urlQ, bfileQ, url = "", result = "", myid = ID},
  urlQ = OptionValue[URL];
  bfileQ = OptionValue[bFile];
  If[!OEISBooleanQ[bfileQ],
    Message[General::opttf, "bFile", bfileQ];
    Return[$Failed]
  ];
  If[!OEISBooleanQ[urlQ],
    Message[General::opttf, "URL", urlQ];
    Return[$Failed]
  ];
  If[bfileQ, myid = "b" <> StringDrop[ID, 1] <> ".txt", myid = ID];
  If[urlQ, url = OEISServerURL];
  result = url <> myid;
  Return[result]
];

Options[OEISFunction] = {AddHelp -> True, bFile -> True, Output -> True};

(* Create a function with the OEIS ID and preload the retrieved values. *)
OEISFunction[ID_?OEISValidateIDQ, OptionsPattern[OEISFunction]] := Module[
  {descriptionloaded, dataloaded, bfileloaded, bfileQ, addhelpQ, outputQ,
   idHeld},
  addhelpQ = OptionValue[AddHelp];
  bfileQ = OptionValue[bFile];
  outputQ = OptionValue[Output];
  If[!OEISBooleanQ[addhelpQ],
    Message[General::opttf, "AddHelp", addhelpQ]; Return[$Failed]
  ];
  If[!OEISBooleanQ[bfileQ],
    Message[General::opttf, "bFile", bfileQ]; Return[$Failed]
  ];
  If[!OEISBooleanQ[outputQ],
    Message[General::opttf, "Output", outputQ]; Return[$Failed]
  ];

  descriptionloaded = Quiet[OEISImport[ID, "Description"]];
  If[descriptionloaded === $Failed || descriptionloaded === "",
    Return[$Failed],
    (* The symbol named ID, held so that any value it already has is
       not evaluated; ID has passed OEISValidateIDQ, so it is always a
       plain symbol name. *)
    idHeld = ToExpression[ID, InputForm, Hold];
    If[addhelpQ,
      idHeld /. Hold[sym_] :> (sym::usage = descriptionloaded)
    ];
    If[bfileQ,
      bfileloaded = Quiet[OEISImport[ID, "bFile"]],
      bfileloaded = {}
    ];
    If[bfileloaded === $Failed || !bfileQ,
      dataloaded = OEISImport[ID, "Data"],
      dataloaded = bfileloaded
    ];
    idHeld /. Hold[sym_] :> Scan[(sym[#[[1]]] = #[[2]]) &, dataloaded];
    OEISLoadedValues[ID] = dataloaded;
    If[outputQ,
      Print[ID, "(n): ", descriptionloaded];
      Print["Link-1: ", Hyperlink[OEISURL[ID]]];
      If[bfileQ && bfileloaded =!= $Failed,
        Print["Link-2: ", Hyperlink[OEISURL[ID, bFile -> True]]]
      ];
      Print["Help Added: ", addhelpQ || descriptionloaded === $Failed];
      Print[
        "Loaded data from bFile: ", bfileQ && bfileloaded =!= $Failed
      ];
      Print[
        "Loaded data from Sequence: ",
        !bfileQ || bfileloaded === $Failed
      ];
      Print[
        "Data available: Table of n, ", ID, "(n) for n=",
        First[First[dataloaded]], "..", First[Last[dataloaded]]
      ]
    ]
  ]
];

Options[OEISCode] = {Define -> False, Output -> True};

(* Retrieves OEIS's own "Mathematica" program listing for ID -- a field
   separate from the multi-language "program" field -- and returns it
   as a string. With Define -> True it also defines it in the current
   session under the symbol ID, the same way copying that code from
   the sequence's OEIS page and pasting it into a notebook would, just
   automated. When OEIS lists several alternative
   programs for the same sequence, only the first one is used; it is
   extracted structurally (via HoldComplete/HoldForm, never evaluated
   during extraction) so later alternatives are never run just to get
   at the first one.

   OEIS's own convention names the sequence function "a" (as in
   a(n)); that standalone token is renamed to ID throughout before
   evaluation, so a genuine "a[n_] := ..." definition becomes
   "ID[n_] := ..." and stays callable under the right name. Not every
   listed program follows that convention -- many are bare expressions
   like Table[...] or Fibonacci[Range[...]] with no "a" at all -- in
   which case ID is instead bound directly (ID := ...) to whatever the
   program evaluates to.

   Unlike every other function here, Define -> True runs third-party,
   community-submitted code, not data from the official JSON API, so
   it has to be asked for; the code is printed before it runs (unless
   Output -> False). Treat code retrieved this way with the same
   judgment as any other code copied from the web. *)
OEISCode[ID_?OEISValidateIDQ, OptionsPattern[OEISCode]] := Module[
  {
    entry, mathLines, defineQ, outputQ, rawText, held, firstText,
    renamed, idSym, result
  },

  defineQ = OptionValue[Define];
  outputQ = OptionValue[Output];
  If[!OEISBooleanQ[defineQ],
    Message[General::opttf, "Define", defineQ]; Return[$Failed]
  ];
  If[!OEISBooleanQ[outputQ],
    Message[General::opttf, "Output", outputQ]; Return[$Failed]
  ];

  entry = OEISRequest[ID];
  If[entry === $Failed,
    Message[OEIS::conopen, OEISJSONURL[ID]]; Return[$Failed]
  ];

  mathLines = OEISLookupValue[entry, {"mathematica"}];
  If[MissingQ[mathLines] || mathLines === {},
    Message[OEIS::nomath, ID]; Return[$Failed]
  ];
  If[!ListQ[mathLines], mathLines = {mathLines}];
  rawText = StringRiffle[mathLines, "\n"];

  held = Quiet[
    Check[ToExpression[rawText, InputForm, HoldComplete], $Failed]
  ];
  If[held === $Failed || Length[held] === 0,
    Message[OEIS::codeparse, ID]; Return[$Failed]
  ];

  (* Extract just the first alternative's source text, structurally --
     HoldForm never lets it evaluate -- then strip the "HoldForm[" ...
     "]" wrapper that stringifying it added. *)
  firstText = ToString[Extract[held, {1}, HoldForm], InputForm];
  firstText = StringTrim[StringDrop[
    StringDrop[firstText, StringLength["HoldForm["]], -1
  ]];

  renamed = StringReplace[firstText, RegularExpression["\\ba\\b"] -> ID];

  If[!defineQ, Return[renamed]];

  If[outputQ, Print["OEIS Mathematica program for ", ID, ":\n", renamed]];

  idSym = Symbol[ID];
  result = If[StringStartsQ[renamed, ID <> "["],
    Quiet[Check[ToExpression[renamed], $Failed]],
    Quiet[Check[ToExpression[ID <> " := (" <> renamed <> ")"], $Failed]]
  ];
  If[result === $Failed,
    Message[OEIS::codeparse, ID]; Return[$Failed]
  ];

  idSym
];

(* A single citation string for one ID, in the same formats OEISExport
   writes to file ("BibTeX", "Wiki"/"MediaWiki") -- used by both, so
   the two can never drift apart. *)
OEISCitation[ID_?OEISValidateIDQ, format_String : "BibTeX"] := Module[
  {entry, description, author, date, month = {}, year = {}},
  entry = OEISImport[ID, "Entry"];
  If[entry === $Failed, Return[$Failed]];
  description = entry["Description"];
  (* BibTeX separates the names with "and"; braces keep it from reading
     "Honaker, Jr." as "Last, First" *)
  author = OEISAuthorNames[entry["Author"]] /.
    {} -> {"{OEIS Foundation Inc.}"};
  author = StringRiffle[
    If[StringFreeQ[#, ","], #, "{" <> # <> "}"] & /@ author, " and "
  ];
  date = entry["Date"];
  If[Length[date] != 1, month = date[[1]]; year = date[[3]]];
  Which[
    format === "BibTeX",
      "@MISC{oeis" <> ID <> "," <> "\n" <>
      "AUTHOR={" <> author <> "}," <> "\n" <>
      "TITLE={The {O}n-{L}ine {E}ncyclopedia of {I}nteger " <>
        "{S}equences}," <> "\n" <>
      "HOWPUBLISHED={\\href{" <> OEISServerURL <> ID <> "}{" <> ID <>
        "}}," <> "\n" <>
      "MONTH={" <> month <> "}," <> "\n" <>
      "YEAR={" <> year <> "}," <> "\n" <>
      "NOTE={" <> description <> "}" <> "\n" <> "}" <> "\n",

    format === "Wiki" || format === "MediaWiki",
      "* {{oeis|" <> ID <> "}}: " <> description,

    True,
      Message[General::optx, format, 2];
      $Failed
  ]
];

(* Export OEIS content in several useful formats such as help code,
   data files and citations. *)
OEISExport[ID_?OEISValidateIDQ, filename_] := Module[
  {
    myfileextension = ToLowerCase[FileExtension[filename]], myID,
    myhelpstring, myfilename, dataloaded, mybibtex, myhtmlcode,
    mywikicode
  },
  Which[
    MemberQ[{"gp", "m"}, myfileextension],
      If[ListQ[ID], myID = ID, myID = {ID}];
      myhelpstring = StringJoin[
        #, "::usage=\"", #, "[n]: ", OEISImport[#, "Description"], "\";"
      ] & /@ myID;
      Export[filename, myhelpstring, "Text"],

    MemberQ[{"txt", "xls", "csv", "tsv", "dat"}, myfileextension],
      If[ListQ[ID], myID = ID, myID = {ID}];
      If[Length[myID] > 1,
        myfilename = Function[# <> "_" <> filename],
        myfilename = Function[filename]
      ];
      dataloaded = Quiet[OEISImport[#, "bFile"]];
      If[dataloaded === $Failed, dataloaded = OEISImport[#, "Data"]];
      Export[myfilename[#], dataloaded] & /@ myID,

    MemberQ[
      {"jpg", "jpeg", "jp2", "j2k", "bmp", "pgn", "gif", "tiff", "tif"},
      myfileextension
    ],
      If[ListQ[ID],
        Export[
          # <> "_" <> filename, OEISImport[#, "Image"], "Image"
        ] & /@ ID,
        Export[filename, OEISImport[ID, "Image"], "Image"]
      ],

    MemberQ[{"bib"}, myfileextension],
      If[ListQ[ID], myID = ID, myID = {ID}];
      mybibtex = OEISCitation[#, "BibTeX"] & /@ myID;
      Export[filename, mybibtex, "Text"],

    MemberQ[{"htm", "html"}, myfileextension],
      If[ListQ[ID], myID = ID, myID = {ID}];
      myID = ({#, Part[myID, #]} & /@ Range[Length[myID]]);
      myhtmlcode = (Module[
        {separator, myauthor, mydescription, mycitation},
        myauthor = StringRiffle[
          OEISAuthorNames[OEISImport[#[[2]], "Entry"]["Author"]], ", "
        ];
        separator = If[myauthor === "", "", ", "];
        mydescription = OEISImport[#[[2]], "Description"];
        mycitation =
          "<a name=\"oeis" <> ToString[#[[2]]] <> "\">[" <>
          ToString[#[[1]]] <> "]-</a> " <> myauthor <> separator <>
          "The On-Line Encyclopedia of Integer Sequences. " <>
          "<a href=\"" <> OEISServerURL <> ToString[#[[2]]] <> "\">" <>
          ToString[#[[2]]] <> "</a>: " <> mydescription <> "<br/>";
        mycitation
      ]) & /@ myID;
      Export[filename, myhtmlcode, "Text"],

    MemberQ[{"wiki"}, myfileextension],
      If[ListQ[ID], myID = ID, myID = {ID}];
      mywikicode = OEISCitation[#, "Wiki"] & /@ myID;
      Export[filename, mywikicode, "Text"],

    True,
      Message[General::optx, filename, 2];
      Return[$Failed]
  ]
];

(* Write a b-file with the sequence values for indices MinData..VMax.
   If ID[n] is already defined in this session (e.g. the user wrote
   ID[n_] := ... before calling OEISbFile, as documented on the OEIS
   wiki), that local definition is used to compute every term up to
   VMax. Otherwise OEISFunction is used first to preload ID[n] with
   the data available from OEIS.

   filename may be omitted, or given as a bare name with no directory
   component (e.g. "b000045.txt") -- either way, the file is written
   next to the current notebook (NotebookDirectory[]) when evaluated
   from a front end, so it lands where a notebook user expects instead
   of wherever the kernel's working directory happens to be. A
   filename that already includes a directory (relative or absolute)
   is always honored as given, and outside a front end (e.g. under
   wolframscript) an omitted/bare filename falls back to the kernel's
   working directory, exactly as before. *)
OEISbFile[ID_?OEISValidateIDQ, VMax_Integer, filename___] := Module[
  {
    mybfile, mybfilename, mydata, mymindata, idsymbol, predefinedQ,
    givenName, nbDir
  },
  mymindata = OEISImport[ID, "MinData"];
  If[!IntegerQ[mymindata], mymindata = 1];
  givenName = If[
    {filename} === {} || {filename} === {"Null"} || {filename} === {""},
    OEISURL[ID, URL -> False, bFile -> True],
    First[{filename}]
  ];
  nbDir = Quiet[NotebookDirectory[]];
  mybfilename = If[StringQ[nbDir] && DirectoryName[givenName] === "",
    FileNameJoin[{nbDir, givenName}],
    givenName
  ];
  idsymbol = Symbol[ID];
  predefinedQ = DownValues[Evaluate[idsymbol]] =!= {} ||
    OwnValues[Evaluate[idsymbol]] =!= {};
  If[!predefinedQ, OEISFunction[ID, Output -> False]];
  mydata = Select[
    Table[{n, Quiet[idsymbol[n]]}, {n, mymindata, VMax}],
    NumericQ[#[[2]]] &
  ];
  If[mydata === {}, Return[$Failed]];
  mybfile = OpenWrite[
    mybfilename, BinaryFormat -> True, CharacterEncoding -> "Unicode"
  ];
  WriteString[
    mybfile, ToString[#[[1]]] <> " " <> ToString[#[[2]]] <> "\n"
  ] & /@ mydata;
  Close[mybfile]
];

Options[OEISCompare] = {MaxResults -> 10};

(* The search of OEIS ignores the signs and finds nothing when it is
   given more terms than the entry has. So it is asked for the first
   terms only, and every result is then compared here with all of them. *)
OEISCompare[terms : {__Integer}, OptionsPattern[]] := Module[
  {max = OptionValue[MaxResults], entries, matches},
  If[!(IntegerQ[max] && 1 <= max <= 100),
    Message[OEIS::maxresults, max]; Return[$Failed]
  ];
  If[Length[terms] < 4, Message[OEIS::fewterms, Length[terms]]];
  entries = OEISSearchPages[
    StringRiffle[ToString /@ OEISSearchHead[terms], ","], max
  ];
  If[entries === $Failed, Return[$Failed]];
  matches = DeleteCases[
    OEISMatchTerms[terms, #["Data"], #] & /@ entries,
    KeyValuePattern["Match" -> None]
  ];
  (* the exact ones first, each group in the order of OEIS *)
  Join[
    Select[matches, #["Match"] === "Exact" &],
    Select[matches, #["Match"] === "Signs" &]
  ]
];

OEISCompare[terms : {__Integer}, ID_String?OEISValidateIDQ] := Module[
  {entry, pairs, result},
  entry = OEISImport[ID, "Entry"];
  If[entry === $Failed, Return[$Failed]];
  If[Length[terms] < 4, Message[OEIS::fewterms, Length[terms]]];
  pairs = Quiet[OEISImport[ID, "bFile"]];
  If[!MatchQ[pairs, {__List}], pairs = entry["Data"]];
  OEISMatchTerms[terms, pairs, entry]
];

(* The first terms, up to about 100 characters: enough to identify a
   sequence, and fewer than the 260 or so that an entry has. *)
OEISSearchHead[terms_List] := Take[terms, Max[1, LengthWhile[
  Accumulate[StringLength[ToString[#]] + 1 & /@ terms], # <= 100 &
]]];

(* Up to max results of a search, 10 by 10, one request at a time and
   with a pause. $Failed if the first request fails. *)
OEISSearchPages[query_String, max_Integer] := Module[
  {entries = {}, page, start = 0},
  While[start < max,
    If[start > 0, Pause[1]];
    page = If[start === 0,
      OEISSearchQuery[query],
      Quiet[OEISSearchQuery[query <> "&start=" <> ToString[start]]]
    ];
    If[page === $Failed,
      If[start === 0, Return[$Failed, Module]];
      Message[OEIS::partial, start]; Break[]
    ];
    entries = Join[entries, page];
    If[Length[page] < 10, Break[]];
    start += 10
  ];
  Take[entries, UpTo[max]]
];

(* How the terms match the {n, a(n)} pairs of an entry *)
OEISMatchTerms[terms_List, pairs_, entry_] := Module[
  {values, match = None, at = None},
  If[MatchQ[pairs, {__List}],
    values = pairs[[All, 2]];
    at = OEISMatchAt[terms, values];
    If[at =!= None,
      match = "Exact",
      at = OEISMatchAt[Abs[terms], Abs[values]];
      If[at =!= None, match = "Signs"]
    ]
  ];
  <|
    "ID" -> entry["ID"],
    "Description" -> entry["Description"],
    "Match" -> match,
    "Index" -> If[at === None, None, pairs[[at, 1]]],
    "Terms" -> If[at === None, 0,
      Min[Length[terms], Length[pairs] - at + 1]
    ]
  |>
];

(* First position at which all the terms are, or None. If what OEIS has
   ends before the terms do, those it has must agree, and be at least
   the ones that were searched for. *)
OEISMatchAt[terms_List, values_List] := Module[{starts},
  starts = SequencePosition[values, OEISSearchHead[terms]][[All, 1]];
  SelectFirst[starts,
    Function[at, With[{n = Min[Length[terms], Length[values] - at + 1]},
      Take[terms, n] === values[[at ;; at + n - 1]]
    ]],
    None
  ]
];

Options[OEISVerify] = {MaxTerms -> 1000, TimeLimit -> 30};

(* Compare a function with the published terms: those of the b-file or,
   without one, those of the entry. A value that is not an integer is a
   failure. The time limit is for the whole computation, not for each
   term; what was compared before it ran out is still returned. *)
OEISVerify[
  ID_String?OEISValidateIDQ, f : Except[_Rule | _RuleDelayed] : Automatic,
  OptionsPattern[]
] := Module[
  {maxTerms, limit, function, pairs, value, values = <||>, checked = 0,
   failures, stopped, shift},
  maxTerms = OptionValue[MaxTerms] /. Infinity -> All;
  limit = OptionValue[TimeLimit];
  If[maxTerms =!= All && !(IntegerQ[maxTerms] && maxTerms > 0),
    Message[OEIS::maxterms, maxTerms]; Return[$Failed]
  ];
  If[limit =!= Infinity && !(TrueQ[limit > 0] && NumericQ[limit]),
    Message[OEIS::timelimit, limit]; Return[$Failed]
  ];
  function = f;
  If[f === Automatic || (Head[f] === Symbol && SymbolName[f] === ID),
    function = OEISLocalFunction[ID];
    If[function === $Failed, Return[$Failed]]
  ];
  pairs = Quiet[OEISImport[ID, "bFile"]];
  If[!MatchQ[pairs, {__List}], pairs = OEISImport[ID, "Data"]];
  If[!MatchQ[pairs, {__List}], Return[$Failed]];
  If[maxTerms =!= All, pairs = Take[pairs, UpTo[maxTerms]]];
  Quiet@TimeConstrained[
    Do[
      value = function[pair[[1]]];
      values[pair[[1]]] = value;
      checked++,
      {pair, pairs}
    ],
    limit
  ];
  stopped = If[checked < Length[pairs], pairs[[checked + 1, 1]], None];
  pairs = Take[pairs, checked];
  failures = Select[pairs, values[#[[1]]] =!= #[[2]] &];
  shift = If[failures === {}, None, OEISFindShift[pairs, values]];
  Join[
    <|
      "ID" -> ID,
      "Verified" -> (failures === {} && stopped === None),
      "Checked" -> checked,
      "Range" -> If[checked === 0, None, pairs[[{1, -1}, 1]]],
      "FailureCount" -> Length[failures],
      "Failures" -> (
        {#[[1]], values[#[[1]]], #[[2]]} & /@ Take[failures, UpTo[10]]
      ),
      "Stopped" -> stopped
    |>,
    If[shift === None, <||>, <|"Shift" -> shift|>]
  ]
];

(* The function named ID in the session, or $Failed with a message if
   there is none or if it has the values loaded by OEISFunction. *)
OEISLocalFunction[ID_String] := Module[{held, literals},
  held = ToExpression[ID, InputForm, Hold];
  If[
    (held /. Hold[sym_] :> DownValues[sym]) === {} &&
      ((held /. Hold[sym_] :> OwnValues[sym]) === {} ||
        ListQ[ReleaseHold[held]]),
    Message[OEIS::nodef, ID]; Return[$Failed]
  ];
  If[KeyExistsQ[OEISLoadedValues, ID],
    literals = Cases[
      held /. Hold[sym_] :> DownValues[sym],
      (Verbatim[HoldPattern][_[n_Integer]] :> v_) :> {n, v}
    ];
    If[SubsetQ[literals, OEISLoadedValues[ID]],
      Message[OEIS::loaded, ID]; Return[$Failed]
    ];
    (* cleared since then: whatever it has now is not from OEIS *)
    OEISLoadedValues = KeyDrop[OEISLoadedValues, ID]
  ];
  ReleaseHold[held]
];

(* The k, up to 2 either way, with f[n + k] equal to every a(n) that can
   be compared, at least 5; None if there is not one. *)
OEISFindShift[pairs_List, values_Association] := Module[{comparable},
  SelectFirst[{1, -1, 2, -2},
    Function[k,
      comparable = Select[pairs, KeyExistsQ[values, #[[1]] + k] &];
      Length[comparable] >= 5 &&
        AllTrue[comparable, values[#[[1]] + k] === #[[2]] &]
    ],
    None
  ]
];

(* A lazy object wrapping one OEIS ID: OEISSequence[ID] does no network
   access by itself (matches OEISSequence["invalid"] being constructible
   without erroring, just like ID strings are accepted unvalidated
   elsewhere until actually used) -- each OEISSequence[ID]["Property"]
   call below validates ID the same way every other public function
   here does (ID_?OEISValidateIDQ, which itself messages OEIS::ID and
   fails the pattern match on an invalid ID), and reads from the same
   OEISRequest-memoized fetch, so mixing OEISSequence[ID][...] calls
   with plain OEISImport[ID, ...] calls for the same ID still only
   costs one network round-trip. *)
OEISSequence[ID_?OEISValidateIDQ]["ID"] := ID;
OEISSequence[ID_?OEISValidateIDQ]["Entry"] := OEISImport[ID, "Entry"];
OEISSequence[ID_?OEISValidateIDQ]["Description"] :=
  OEISImport[ID, "Description"];
OEISSequence[ID_?OEISValidateIDQ]["Author"] := OEISImport[ID, "Author"];
OEISSequence[ID_?OEISValidateIDQ]["Date"] := OEISImport[ID, "Date"];
OEISSequence[ID_?OEISValidateIDQ]["Offset"] := OEISImport[ID, "Offset"];
OEISSequence[ID_?OEISValidateIDQ]["Data"] := OEISImport[ID, "Data"];
OEISSequence[ID_?OEISValidateIDQ]["Formula"] :=
  OEISImport[ID, "Entry"]["Formula"];
OEISSequence[ID_?OEISValidateIDQ]["Related"] := OEISRelated[ID];
OEISSequence[ID_?OEISValidateIDQ]["Graph"] := OEISGraph[ID];
OEISSequence[ID_?OEISValidateIDQ]["Citation"] := OEISCitation[ID, "BibTeX"];
OEISSequence[ID_?OEISValidateIDQ]["URL"] := OEISURL[ID];

(* Just the a(n) values, dropping the n index OEISImport[ID,"Data"] pairs
   with -- a natural complement to "Data" for callers who only want the
   numbers themselves. *)
OEISSequence[ID_?OEISValidateIDQ]["Values"] := Module[
  {data = OEISImport[ID, "Data"]},
  If[data === $Failed || data === {}, data, data[[All, 2]]]
];

OEISSequence[ID_?OEISValidateIDQ]["Keywords"] := Module[
  {entry = OEISRequest[ID], keyword},
  If[entry === $Failed, Return[$Failed]];
  keyword = OEISLookupValue[entry, {"keyword"}];
  If[MissingQ[keyword], {}, StringSplit[keyword, ","]]
];

OEISSequence[ID_?OEISValidateIDQ]["References"] := Module[
  {entry = OEISRequest[ID], reference},
  If[entry === $Failed, Return[$Failed]];
  reference = OEISLookupValue[entry, {"reference"}];
  Which[
    MissingQ[reference], {}, ListQ[reference], reference, True, {reference}
  ]
];

OEISSequence[ID_?OEISValidateIDQ]["Plot"] := Module[
  {data = OEISImport[ID, "Data"]},
  If[data === $Failed || data === {}, $Failed,
    ListPlot[
      data, PlotLabel -> ID, Frame -> True,
      FrameLabel -> {"n", "a(n)"}, Joined -> True
    ]
  ]
];

End[];
Protect["`*"];
EndPackage[];

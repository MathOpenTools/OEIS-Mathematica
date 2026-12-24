#!/usr/bin/env wolframscript
(* SPDX-License-Identifier: GPL-3.0-or-later *)
(* Organization: MathOpenTools *)
(* Copyright (C) 2026 Enrique Pérez Herrero *)

(* Generates the reference-page notebooks under Documentation/English.
   Examples are executed live against the real OEIS JSON API, so the
   captured Input/Output cells are genuine, not illustrative -- run
   this whenever example output needs to be refreshed:

     wolframscript -file DevTools/BuildDocumentation.wls

   Requires network access. *)

root = DirectoryName[DirectoryName[AbsoluteFileName[First[$ScriptCommandLine]]]];
Get[FileNameJoin[{root, "Kernel", "OEIS.wl"}]];

symbolsDir = FileNameJoin[{root, "Documentation", "English", "ReferencePages", "Symbols"}];
guidesDir = FileNameJoin[{root, "Documentation", "English", "Guides"}];

(* ---------- helpers ---------- *)

FormatOutput[expr_] := Module[{e = expr},
  Which[
    ListQ[e] && Length[e] > 12, ToString[Take[e, 12], InputForm] <> " (* ... " <> ToString[Length[e]] <> " terms total *)",
    True, ToString[e, InputForm]
  ]
];

(* Evaluates a Wolfram input string with the OEIS` context on the path
   and returns {inputString, outputString}, so the doc page shows real,
   verified output instead of hand-typed text. *)
RunExample[inputString_String] := Module[{result},
  result = Quiet@Check[ToExpression[inputString], $Failed];
  {inputString, FormatOutput[result]}
];

(* NOTE: building this by mapping a function that returns Sequence[a,b]
   looks natural but silently corrupts the cell list -- Function lacks
   SequenceHold, so Sequence[...] returned from the mapped function
   gets spliced into Function's own argument list instead of the
   surrounding List, turning a later Cell[...] & into a malformed
   2-argument Function. Returning a {a,b} pair and Flatten-ing avoids
   Sequence altogether. *)
ExampleCells[pairs_List] := Flatten[{
  Cell[CellGroupData[
    Flatten[{
      Cell["Basic Examples", "ExampleSection"],
      Map[{Cell[#[[1]], "Input"], Cell[#[[2]], "Output"]} &, pairs]
    }],
    Open
  ]]
}];

OptionsTable[opts : {{_String, _String} ...}] := If[opts === {},
  {},
  {
    Cell["Options", "Subsubsection"],
    Cell[StringRiffle[(#[[1]] <> " -> " <> #[[2]]) & /@ opts, "\n"], "Text"]
  }
];

MakeReferencePage[name_String, usage_String, opts : {{_String, _String} ...}, exampleInputs_List, seeAlso_List] := Module[{examplePairs, nb, file},
  examplePairs = RunExample /@ exampleInputs;
  nb = Notebook[
    Flatten[{
      Cell[name, "ObjectName"],
      Cell[usage, "Usage"],
      OptionsTable[opts],
      ExampleCells[examplePairs],
      If[seeAlso === {}, {}, {
        Cell["See Also", "SeeAlsoSection"],
        Cell[StringRiffle[seeAlso, "  \[FilledSmallSquare]  "], "SeeAlso"]
      }]
    }],
    StyleDefinitions -> "Reference.nb",
    WindowTitle -> name,
    TaggingRules -> <|"Paclet" -> "OEIS"|>
  ];
  file = FileNameJoin[{symbolsDir, name <> ".nb"}];
  Export[file, nb, "NB"];
  Print["Wrote ", file, "  (", Length[examplePairs], " examples)"];
];

(* ---------- reference pages ---------- *)

MakeReferencePage[
  "OEISServerURL",
  "OEISServerURL is the base URL used to build every OEIS request (\"https://oeis.org/\").",
  {},
  {"OEISServerURL"},
  {"OEISURL", "OEISImport"}
];

MakeReferencePage[
  "OEISValidateIDQ",
  "OEISValidateIDQ[id] checks that id has the canonical OEIS shape \"A\" followed by 6 digits, such as \"A000045\". OEISValidateIDQ[{id1,id2,...}] checks every id in the list.",
  {},
  {
    "OEISValidateIDQ[\"A000045\"]",
    "OEISValidateIDQ[{\"A000045\", \"A000040\"}]",
    "Quiet[OEISValidateIDQ[\"not-an-id\"]]"
  },
  {"OEISImport", "OEISURL", "OEISFunction"}
];

MakeReferencePage[
  "OEISURL",
  "OEISURL[id] gives the OEIS sequence URL for id. OEISURL[id, bFile->True] gives the URL of that sequence's b-file instead.",
  {{"URL", "True"}, {"bFile", "False"}},
  {
    "OEISURL[\"A000045\"]",
    "OEISURL[\"A000045\", bFile -> True]",
    "OEISURL[\"A000045\", URL -> False]"
  },
  {"OEISValidateIDQ", "OEISImport", "OEISbFile"}
];

MakeReferencePage[
  "OEISImport",
  "OEISImport[id,element] retrieves the requested piece of data for an OEIS sequence from the official JSON API. element can be \"Data\", \"Description\", \"Author\", \"Date\", \"Offset\"/\"MinData\", \"MaxData\" or \"bFile\".",
  {},
  {
    "OEISImport[\"A000045\", \"Description\"]",
    "OEISImport[\"A000045\", \"Data\"]",
    "OEISImport[\"A000045\", \"MinData\"]",
    "OEISImport[\"A000045\", \"Author\"]"
  },
  {"OEISFunction", "OEISExport", "OEISbFile", "OEISValidateIDQ"}
];

MakeReferencePage[
  "OEISFunction",
  "OEISFunction[id] defines id[n] in the current session, preloaded with the data available from OEIS, and adds a usage message built from the sequence description.",
  {{"AddHelp", "True"}, {"bFile", "True"}, {"Output", "True"}},
  {
    "OEISFunction[\"A000045\", Output -> False]; A000045[10]"
  },
  {"OEISImport", "OEISbFile"}
];

MakeReferencePage[
  "OEISCode",
  "OEISCode[id] returns the Mathematica program OEIS lists for id, as a string, without running it. OEISCode[id, Define -> True] runs it and defines it in the current session under the name id, so it can be reused directly. It is third-party, community-submitted code from OEIS, not data from the official JSON API: read it first. It is printed before it runs (unless Output -> False).",
  {{"Define", "False"}, {"Output", "True"}},
  {
    "OEISCode[\"A000108\"]",
    "OEISCode[\"A000108\", Define -> True, Output -> False]"
  },
  {"OEISFunction", "OEISImport"}
];

MakeReferencePage[
  "OEISCompare",
  "OEISCompare[{n1, n2, ...}] gives the OEIS sequences that contain these terms, one after the other. \"Match\" is \"Exact\" or, if only the signs differ, \"Signs\"; \"Index\" is the n at which they start, and \"Terms\" how many were compared, fewer than given if the entry ends before. OEISCompare[{n1, n2, ...}, id] compares them only with id, also with its b-file. MaxResults is how many results of the OEIS search are looked at, up to 100.",
  {{"MaxResults", "10"}},
  {
    "OEISCompare[{1, -1, 2, -3, 5, -8, 13}][[1 ;; 2]]",
    "OEISCompare[Prime[Range[5000, 5010]], \"A000040\"]",
    "OEISCompare[{31, 41, 59, 26}, \"A000045\"][\"Match\"]"
  },
  {"OEISSearch", "OEISVerify", "OEISRelated"}
];

MakeReferencePage[
  "OEISVerify",
  "OEISVerify[id, f] compares f[n] with the published terms of id, from its b-file, and returns an Association with the result. \"Failures\" has the first 10 terms that differ, as {n, f[n], a(n)}; \"Shift\" -> k says that f[n + k] would be right; \"Stopped\" is the n at which the time ran out. OEISVerify[id] checks the definition id[n_] := ... of the session. \"Verified\" -> True means that the terms compared agree, not that the formula is proved.",
  {{"MaxTerms", "1000"}, {"TimeLimit", "30"}},
  {
    "OEISVerify[\"A000045\", Fibonacci]",
    "OEISVerify[\"A000040\", Prime[# + 1] &, MaxTerms -> 20]",
    "A000290[n_] := n^2; OEISVerify[\"A000290\", MaxTerms -> All][\"Verified\"]"
  },
  {"OEISCompare", "OEISFunction", "OEISCode", "OEISbFile"}
];

MakeReferencePage[
  "OEISExport",
  "OEISExport[id,filename] exports OEIS content for id to filename, in a format chosen from the file extension: \".m\"/\".gp\" (usage message code), \".txt\"/\".csv\"/\".tsv\"/\".dat\" (data), image formats, \".bib\" (BibTeX citation), \".html\" and \".wiki\" (MediaWiki citation).",
  {},
  {},
  {"OEISImport", "OEISbFile"}
];

MakeReferencePage[
  "OEISbFile",
  "OEISbFile[id,VMax,filename] writes a b-file with the values of id(n) for n from the sequence offset up to VMax. If id[n_]:=... is already defined in the session, that definition is used to compute every term up to VMax; otherwise the data already published on OEIS is used instead.",
  {},
  {
    "A358061[n_] := Mod[EulerPhi[n], DivisorSigma[0, n]]; OEISbFile[\"A358061\", 20, FileNameJoin[{$TemporaryDirectory, \"b358061_doc_example.txt\"}]]; ReadList[FileNameJoin[{$TemporaryDirectory, \"b358061_doc_example.txt\"}], String]"
  },
  {"OEISFunction", "OEISImport", "OEISURL"}
];

MakeReferencePage[
  "OEISData",
  "OEISData[id] returns the full OEIS entry for id as an Association with keys \"ID\", \"Description\", \"Author\", \"Date\", \"Offset\", \"Data\" and \"Formula\" -- e.g. for Dataset[OEISData[id]].",
  {},
  {"Keys[OEISData[\"A000045\"]]"},
  {"OEISImport", "OEISSequence"}
];

MakeReferencePage[
  "OEISSearch",
  "OEISSearch[text] searches OEIS by free text. OEISSearch[{n1,n2,...}] searches by a sequence of numbers. Both return up to 10 results (OEIS's default page size) as a list of Entry Associations.",
  {},
  {
    "OEISSearch[\"prime gaps\"][[1]][\"ID\"]",
    "First[OEISSearch[{1, 1, 2, 3, 5, 8, 13}]][\"ID\"]"
  },
  {"OEISImport", "OEISRelated"}
];

MakeReferencePage[
  "OEISRelated",
  "OEISRelated[id] returns the IDs of sequences OEIS cross-references from id's entry (its \"Cf. A000032, ...\" comments).",
  {},
  {"OEISRelated[\"A000045\"][[1 ;; 5]]"},
  {"OEISGraph", "OEISImport"}
];

MakeReferencePage[
  "OEISCitation",
  "OEISCitation[id,format] returns a citation string for id in the given format, \"BibTeX\" or \"Wiki\", without writing to a file. OEISExport's \".bib\"/\".wiki\" output is built from this.",
  {},
  {"OEISCitation[\"A000045\", \"Wiki\"]"},
  {"OEISExport", "OEISImport"}
];

MakeReferencePage[
  "OEISGraph",
  "OEISGraph[id] returns a Graph of id and the sequences OEISRelated finds for it, star-shaped around id.",
  {},
  {"g = OEISGraph[\"A000045\"]; {VertexCount[g], EdgeCount[g]}"},
  {"OEISRelated"}
];

MakeReferencePage[
  "OEISRandom",
  "OEISRandom[] returns the Entry Association for a randomly chosen OEIS sequence.",
  {},
  {"Keys[OEISRandom[]]"},
  {"OEISImport", "OEISData"}
];

MakeReferencePage[
  "OEISSequence",
  "OEISSequence[id] represents an OEIS sequence. OEISSequence[id][\"property\"] accesses \"Values\" (just the a(n) values), \"Data\", \"Plot\", \"Description\", \"Author\", \"Date\", \"Offset\", \"Formula\", \"Keywords\", \"References\", \"Related\", \"Graph\", \"Citation\", \"URL\" or \"Entry\". Nothing is fetched until a property is accessed.",
  {},
  {
    "seq = OEISSequence[\"A000045\"]; seq[\"Values\"][[1 ;; 10]]",
    "seq[\"Keywords\"]"
  },
  {"OEISImport", "OEISData"}
];

MakeReferencePage[
  "OEISTotalNumberOfSequences",
  "OEISTotalNumberOfSequences[] returns an estimate of the number of sequences OEIS currently contains, by checking that OEIS can be reached.",
  {{"URL", "True"}},
  {"OEISTotalNumberOfSequences[]"},
  {"OEISValidateIDQ"}
];

MakeReferencePage[
  "OEISUpdateStore",
  "OEISUpdateStore[id] downloads the entry of id again, and its b-file if it was in use, instead of the copy kept for the session or in the store. If OEIS does not answer, the copy stays.",
  {},
  {"OEISUpdateStore[\"A000045\"]"},
  {"OEISImport", "OEISData"}
];

MakeReferencePage[
  "OEISUseStore",
  "OEISUseStore[] keeps on disk the entries and b-files downloaded from now on, and reads them from there, also in later sessions. OEISUseStore[directory] keeps them in directory. OEISUseStore[None] stops using the store. A copy older than MaxAge days is downloaded again; if OEIS does not answer, the old copy is used, with a message.",
  {{"MaxAge", "30"}},
  {
    "OEISUseStore[FileNameJoin[{$TemporaryDirectory, \"OEIS\"}]]",
    "OEISImport[\"A000045\", \"Description\"]",
    "OEISUseStore[None]"
  },
  {"OEISUpdateStore", "OEISStoreInfo", "OEISClearStore"}
];

MakeReferencePage[
  "OEISStoreInfo",
  "OEISStoreInfo[] lists the files of the store as Associations, with their ID, date and size and whether they are older than MaxAge, e.g. for Dataset[OEISStoreInfo[]].",
  {},
  {
    "OEISUseStore[FileNameJoin[{$TemporaryDirectory, \"OEIS\"}]]",
    "OEISImport[\"A000045\", \"Description\"]",
    "OEISStoreInfo[]",
    "OEISUseStore[None]"
  },
  {"OEISUseStore", "OEISClearStore"}
];

MakeReferencePage[
  "OEISClearStore",
  "OEISClearStore[] deletes the files of the store and returns how many. OEISClearStore[id] or OEISClearStore[{id1, id2, ...}] deletes only those of these sequences. Other files of the directory are not touched.",
  {},
  {
    "OEISUseStore[FileNameJoin[{$TemporaryDirectory, \"OEIS\"}]]",
    "OEISImport[\"A000045\", \"Description\"]",
    "OEISClearStore[]",
    "OEISUseStore[None]"
  },
  {"OEISUseStore", "OEISStoreInfo"}
];

Print["Reference pages done."];

(* ---------- guide page ---------- *)

GuideEntry[name_String, blurb_String] := {
  Cell[name, "GuideFunction"],
  Cell[blurb, "GuideText"]
};

guideNb = Notebook[
  Flatten[{
    Cell["OEIS Package", "GuideTitle"],
    Cell["Retrieve, export and generate b-files for On-Line Encyclopedia of Integer Sequences (OEIS) data through the official JSON API.", "GuideAbstract"],

    Cell["Look up and validate sequences", "GuideFunctionsSubsection"],
    GuideEntry["OEISValidateIDQ", "check that an identifier has the canonical OEIS shape"],
    GuideEntry["OEISURL", "build a sequence or b-file URL"],
    GuideEntry["OEISServerURL", "the base URL used for every OEIS request"],
    GuideEntry["OEISTotalNumberOfSequences", "an estimate of how many sequences OEIS contains"],

    Cell["Retrieve sequence data", "GuideFunctionsSubsection"],
    GuideEntry["OEISImport", "retrieve data, description, author, date or offset for a sequence"],
    GuideEntry["OEISFunction", "materialize id[n] in your session, preloaded from OEIS"],
    GuideEntry["OEISCode", "retrieve OEIS's own Mathematica program for id and, with Define -> True, define it under that name"],
    GuideEntry["OEISUpdateStore", "download a sequence again instead of using the copy of the session"],
    GuideEntry["OEISVerify", "compare a function, or the definition of the session, with the published terms"],

    Cell["Keep a copy on disk", "GuideFunctionsSubsection"],
    GuideEntry["OEISUseStore", "keep the entries and b-files on disk, for later sessions"],
    GuideEntry["OEISStoreInfo", "what the store has"],
    GuideEntry["OEISClearStore", "delete what the store has"],

    Cell["Export and generate files", "GuideFunctionsSubsection"],
    GuideEntry["OEISExport", "export sequence data or citations to .m, .txt, .bib, .html, .wiki, images"],
    GuideEntry["OEISbFile", "write a b-file, using a locally defined id[n] when available"],

    Cell["Search and discover", "GuideFunctionsSubsection"],
    GuideEntry["OEISSearch", "search OEIS by free text or by a sequence of numbers"],
    GuideEntry["OEISCompare", "which sequences contain some terms, from which n and with which signs"],
    GuideEntry["OEISRelated", "the sequences OEIS cross-references from an entry"],
    GuideEntry["OEISGraph", "a Graph of a sequence and the sequences it cross-references"],
    GuideEntry["OEISRandom", "the Entry Association for a randomly chosen sequence"],

    Cell["Structured data and citations", "GuideFunctionsSubsection"],
    GuideEntry["OEISData", "the full entry for a sequence as an Association, e.g. for Dataset"],
    GuideEntry["OEISCitation", "a BibTeX or MediaWiki citation string, without writing to a file"],
    GuideEntry["OEISSequence", "a lazy object wrapping one ID, with Plot/Values/Formula/... properties"],

    Cell["Tutorials", "RelatedTutorialsSection"],
    Cell["OEIS Package: A Tutorial", "RelatedTutorials"]
  }],
  StyleDefinitions -> "Guide.nb",
  WindowTitle -> "OEIS Package"
];
Export[FileNameJoin[{guidesDir, "OEIS.nb"}], guideNb, "NB"];
Print["Wrote ", FileNameJoin[{guidesDir, "OEIS.nb"}]];

(* ---------- tutorial notebook ---------- *)

tutorialsDir = FileNameJoin[{root, "Documentation", "English", "Tutorials"}];

(* Bare Input/Output pairs, interleaved with narrative text -- unlike
   ExampleCells, no CellGroupData wrapper, so a tutorial reads top to
   bottom like a walkthrough. *)
StepCells[pairs_List] := Flatten[Map[{Cell[#[[1]], "Input"], Cell[#[[2]], "Output"]} &, pairs]];

tutorialInputs = {
  "Needs[\"OEIS`\"]",
  "OEISValidateIDQ[\"A000045\"]",
  "OEISURL[\"A000045\"]",
  "OEISURL[\"A000045\", bFile -> True]",
  "OEISImport[\"A000045\", \"Description\"]",
  "OEISImport[\"A000045\", \"Data\"][[1 ;; 10]]",
  "{OEISImport[\"A000045\", \"MinData\"], OEISImport[\"A000045\", \"MaxData\"]}",
  "OEISFunction[\"A000045\", Output -> False]; A000045[20]",
  "A358061[n_] := Mod[EulerPhi[n], DivisorSigma[0, n]]; OEISbFile[\"A358061\", 2000, FileNameJoin[{$TemporaryDirectory, \"b358061_tutorial.txt\"}]]; Length[ReadList[FileNameJoin[{$TemporaryDirectory, \"b358061_tutorial.txt\"}], String]]",
  "ClearAll[A358061]; OEISbFile[\"A000045\", 15, FileNameJoin[{$TemporaryDirectory, \"b000045_tutorial.txt\"}]]; ReadList[FileNameJoin[{$TemporaryDirectory, \"b000045_tutorial.txt\"}], String]",
  "OEISSearch[\"prime gaps\"][[1]][\"ID\"]",
  "First[OEISSearch[{1, 1, 2, 3, 5, 8, 13}]][\"ID\"]",
  "OEISRelated[\"A000045\"][[1 ;; 5]]",
  "OEISCitation[\"A000045\", \"Wiki\"]",
  "Keys[OEISData[\"A000045\"]]",
  "seq = OEISSequence[\"A000045\"]; seq[\"Values\"][[1 ;; 10]]",
  "seq[\"Keywords\"]",
  "OEISCode[\"A000108\"]",
  "OEISUseStore[FileNameJoin[{$TemporaryDirectory, \"oeis-tutorial\"}]]; OEISImport[\"A000045\", \"Description\"]; #[\"ID\"] & /@ OEISStoreInfo[]",
  "OEISClearStore[]",
  "OEISUseStore[None]",
  "OEISCompare[{1, -1, 2, -3, 5, -8, 13}][[1 ;; 2, {\"ID\", \"Match\", \"Index\"}]]",
  "OEISVerify[\"A000045\", Fibonacci]"
};
tutorialPairs = RunExample /@ tutorialInputs;

tutorialNb = Notebook[
  Flatten[{
    Cell["OEIS Package: A Tutorial", "Title"],
    Cell["Every example on this page was executed live against the real OEIS JSON API -- the output shown is real, not illustrative. A runnable script with most of these examples is test/OEISTutorial.wl.", "Text"],

    Cell["Load the package", "Section"],
    Cell["Loading the package puts every OEISXXX function on $ContextPath.", "Text"],
    StepCells[{tutorialPairs[[1]]}],

    Cell["Validate an identifier and build its URLs", "Section"],
    StepCells[tutorialPairs[[2 ;; 4]]],

    Cell["Retrieve sequence data", "Section"],
    Cell["OEISImport talks to the live OEIS JSON API for \"Description\", \"Data\", \"Author\", \"Date\", \"MinData\"/\"Offset\" and \"MaxData\".", "Text"],
    StepCells[tutorialPairs[[5 ;; 7]]],

    Cell["Materialize a sequence as a function", "Section"],
    Cell["OEISFunction defines id[n] in this session, preloaded with the data OEIS already has.", "Text"],
    StepCells[{tutorialPairs[[8]]}],

    Cell["Generate a b-file from your own formula", "Section"],
    Cell["If id[n_] := ... is already defined -- as documented on the OEIS wiki page for this package -- OEISbFile uses that definition to compute every term up to VMax, even far beyond what OEIS has published. A358061 only has about 90 published terms; this still produces all 2000 requested, computed locally with EulerPhi and DivisorSigma.", "Text"],
    StepCells[{tutorialPairs[[9]]}],

    Cell["Generate a b-file straight from OEIS data", "Section"],
    Cell["Without a local definition, OEISbFile falls back to whatever OEIS already has published for that ID.", "Text"],
    StepCells[{tutorialPairs[[10]]}],

    Cell["Search OEIS", "Section"],
    Cell["OEISSearch[text] searches by free text; OEISSearch[{n1,n2,...}] searches by a sequence of numbers. Both hit the same JSON endpoint OEISImport uses for ID lookup, just with a different query, and return a list of Entry Associations.", "Text"],
    StepCells[tutorialPairs[[11 ;; 12]]],

    Cell["Identify a sequence from its terms", "Section"],
    Cell["OEISCompare checks every result of the search term by term: \"Match\" is \"Exact\" or, if only the signs differ, \"Signs\", and \"Index\" is the n at which the terms start.", "Text"],
    StepCells[{tutorialPairs[[22]]}],

    Cell["Check your own definition", "Section"],
    Cell["OEISVerify[id, f] compares f[n] with the published terms. OEISVerify[id] checks the definition id[n_] := ... of the session.", "Text"],
    StepCells[{tutorialPairs[[23]]}],

    Cell["Related sequences and citations", "Section"],
    Cell["OEISRelated parses the IDs OEIS cross-references from an entry's \"xref\" field. OEISCitation returns a citation string directly, without writing to a file -- OEISExport's \".bib\"/\".wiki\" output is built from it.", "Text"],
    StepCells[tutorialPairs[[13 ;; 14]]],

    Cell["Structured data", "Section"],
    Cell["OEISData[id] is a thin wrapper around OEISImport[id, \"Entry\"], for e.g. Dataset[OEISData[id]].", "Text"],
    StepCells[{tutorialPairs[[15]]}],

    Cell["The OEISSequence object", "Section"],
    Cell["OEISSequence[id] is a lazy object wrapping one ID: nothing is fetched until a property is accessed. seq[\"Values\"] gives just the a(n) values (unlike \"Data\", which pairs them with n); seq[\"Keywords\"] gives OEIS's own classification keywords. Other properties: \"Plot\", \"Formula\", \"References\", \"Related\", \"Graph\", \"Citation\", \"URL\", \"Entry\".", "Text"],
    StepCells[tutorialPairs[[16 ;; 17]]],

    Cell["Reuse the Mathematica code of OEIS", "Section"],
    Cell["OEISCode[id] returns the Mathematica program OEIS lists for id, as a string, without running it. It is third-party, community-submitted code: read it before running it. Define -> True runs it and defines it under the name id.", "Text"],
    StepCells[{tutorialPairs[[18]]}],

    Cell["Keep a copy on disk", "Section"],
    Cell["OEISUseStore[] keeps the entries and b-files on disk, in the user directory of Mathematica, so that later sessions do not download them again. This example uses a temporary directory. A copy lasts 30 days (MaxAge); OEISUpdateStore[id] downloads a sequence again at once.", "Text"],
    StepCells[tutorialPairs[[19 ;; 21]]],

    Cell["See Also", "Section"],
    Cell["The OEIS Package guide page lists every function with a one-line description.", "Text"]
  }],
  StyleDefinitions -> "Tutorial.nb",
  WindowTitle -> "OEIS Package: A Tutorial"
];
Export[FileNameJoin[{tutorialsDir, "OEIS.nb"}], tutorialNb, "NB"];
Print["Wrote ", FileNameJoin[{tutorialsDir, "OEIS.nb"}]];

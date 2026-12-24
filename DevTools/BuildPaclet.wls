#!/usr/bin/env wolframscript
(* SPDX-License-Identifier: GPL-3.0-or-later *)
(* Organization: MathOpenTools *)
(* Copyright (C) 2026 Enrique Pérez Herrero *)

(* Builds the installable .paclet archive from this repository.

   Usage:
     wolframscript -file DevTools/BuildPaclet.wls [outputDirectory]

   outputDirectory defaults to <repo root>/build. Works on
   Wolfram Language 11.2 or later. *)

Needs["PacletManager`"];

root = DirectoryName[DirectoryName[AbsoluteFileName[First[$ScriptCommandLine]]]];
outDir = If[Length[$ScriptCommandLine] >= 2, $ScriptCommandLine[[2]], FileNameJoin[{root, "build"}]];

(* Stage only the files that belong in the shipped paclet: source,
   docs and license -- not Tests/, DevTools/, .github/, docs/ (the
   GitHub Pages tutorial site) or repository-level metadata files. *)
stageDir = FileNameJoin[{$TemporaryDirectory, "OEIS-paclet-stage-" <> ToString[$ProcessID]}];
If[DirectoryQ[stageDir], DeleteDirectory[stageDir, DeleteContents -> True]];
CreateDirectory[stageDir];

CopyFileOrDir[relPath_String] := Module[{src = FileNameJoin[{root, relPath}], dst = FileNameJoin[{stageDir, relPath}]},
  If[!FileExistsQ[src] && !DirectoryQ[src], Print["  (skipping missing ", relPath, ")"]; Return[]];
  If[DirectoryQ[src],
    CopyDirectory[src, dst],
    If[!DirectoryQ[DirectoryName[dst]], CreateDirectory[DirectoryName[dst], CreateIntermediateDirectories -> True]];
    CopyFile[src, dst]
  ]
];

Print["Staging paclet contents in ", stageDir];
CopyFileOrDir["PacletInfo.wl"];
CopyFileOrDir["Kernel"];
CopyFileOrDir["Documentation"];
CopyFileOrDir["Assets"];
CopyFileOrDir["LICENSE"];
CopyFileOrDir["OEIS.m"];

(* The archive carries PacletInfo.m, in the Paclet[...] form that every
   version reads, instead of PacletInfo.wl: 11.2 fails on the latter. It
   is written from PacletInfo.wl, the only one edited by hand. *)
info = First[Cases[
  ToExpression[
    Import[FileNameJoin[{stageDir, "PacletInfo.wl"}], "Text"],
    InputForm, HoldComplete
  ],
  HoldPattern[PacletObject[data_]] :> data,
  Infinity
]];
version = info["Version"];
legacyExtensions = Map[
  If[Head[#] === Rule, ToExpression[First[#]] -> Last[#], #] &,
  info["Extensions"], {2}
];
legacyFields = Join[
  {Name -> info["Name"], Version -> version, MathematicaVersion -> "11.2+"},
  KeyValueMap[ToExpression[#1] -> #2 &,
    KeyTake[info, {"Description", "Creator", "Publisher", "License", "URL",
      "Keywords", "Icon"}]],
  {Extensions -> legacyExtensions}
];
DeleteFile[FileNameJoin[{stageDir, "PacletInfo.wl"}]];
Export[FileNameJoin[{stageDir, "PacletInfo.m"}],
  "(* Written by DevTools/BuildPaclet.wls from PacletInfo.wl *)\n" <>
    ToString[Paclet @@ legacyFields, InputForm,
      CharacterEncoding -> "ASCII"] <> "\n",
  "Text"
];

If[!DirectoryQ[outDir], CreateDirectory[outDir, CreateIntermediateDirectories -> True]];

Print["Building archive..."];
archive = Quiet@Check[
  If[$VersionNumber >= 12.1,
    Symbol["System`CreatePacletArchive"][stageDir, outDir],
    PacletManager`PackPaclet[stageDir, outDir]
  ],
  $Failed
];
built = StringQ[archive] && FileExistsQ[archive];

Quiet@DeleteDirectory[stageDir, DeleteContents -> True];

If[!built,
  Print["Paclet build FAILED (got: ", archive, "); $Version: ", $Version];
  Exit[1]
];

(* Every file must be inside one <name>-<version> folder: without it, the
   paclet manager unpacks the files loose and never finds the paclet. *)
folder = info["Name"] <> "-" <> version;
files = StringReplace[Import[archive, {"ZIP", "FileNames"}], "\\" -> "/"];
expected = folder <> "/" <> # & /@
  {"PacletInfo.m", "Kernel/init.m", "Kernel/OEIS.wl"};
If[!AllTrue[files, StringStartsQ[#, folder <> "/"] &] ||
    !SubsetQ[files, expected],
  Print["Paclet build FAILED: unexpected layout in ", archive];
  Exit[1]
];

Print["Built paclet: ", archive];
Exit[0]

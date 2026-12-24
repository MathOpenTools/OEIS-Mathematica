---
title: Function Index
---

# Function Index

Every public symbol `OEIS.m` exports, alphabetically. Each one links to its
generated reference notebook under
[`Documentation/English/ReferencePages/Symbols`](https://github.com/MathOpenTools/OEIS-Mathematica/tree/main/Documentation/English/ReferencePages/Symbols),
which has runnable, real examples. For a guided walkthrough, see the
[Tutorial](index.md) instead.

| Function | Signature | Summary |
|---|---|---|
| [`OEISbFile`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISbFile.nb) | `OEISbFile[id, VMax, filename]` | Writes a b-file for `id(n)`, `n` from the sequence offset up to `VMax`. Uses a locally predefined `id[n_] := ...` when present; otherwise falls back to data already published on OEIS. `filename` is optional; an omitted or bare filename is written next to the current notebook. |
| [`OEISCitation`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISCitation.nb) | `OEISCitation[id, format]` | A citation string for `id` in `"BibTeX"` or `"Wiki"` format, without writing to a file. `OEISExport`'s `.bib`/`.wiki` output is built from this. |
| [`OEISClearStore`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISClearStore.nb) | `OEISClearStore[]` / `OEISClearStore[id]` | Deletes the files of the store, or only those of `id` (or of a list of IDs), and returns how many. Other files of the directory are not touched. |
| [`OEISCode`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISCode.nb) | `OEISCode[id]` | Returns the Mathematica program OEIS lists for `id`, as a string, without running it. `Define -> True` runs that third-party, community-submitted code (printing it first; `Output -> False` skips that) and defines it under the name `id`, so it can be reused directly. Options: `Define`, `Output`. |
| [`OEISCompare`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISCompare.nb) | `OEISCompare[{n1,n2,...}]` / `OEISCompare[{n1,n2,...}, id]` | The sequences that contain these terms, one after the other, as Associations: `"ID"`, `"Description"`, `"Match"` (`"Exact"`, or `"Signs"` if only the signs differ), `"Index"` (the `n` at which they start) and `"Terms"` (how many were compared). With `id`, compares them only with that sequence, also with its b-file. Option: `MaxResults`, how many results of the search are looked at (10, up to 100). |
| [`OEISData`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISData.nb) | `OEISData[id]` | The full entry for `id` as an Association (`"ID"`, `"Description"`, `"Author"`, `"Date"`, `"Offset"`, `"Data"`, `"Formula"`) -- e.g. for `Dataset[OEISData[id]]`. Thin wrapper around `OEISImport[id, "Entry"]`. |
| [`OEISExport`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISExport.nb) | `OEISExport[id, filename]` | Exports sequence data or citation info, format chosen from `filename`'s extension: `.m`/`.gp`, `.txt`/`.csv`/`.tsv`/`.dat`, image formats, `.bib`, `.html`, `.wiki`. |
| [`OEISFunction`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISFunction.nb) | `OEISFunction[id, opts]` | Materializes `id[n]` in the current session, preloaded from OEIS, and adds a usage message from the sequence description. Options: `AddHelp`, `bFile`, `Output`. |
| [`OEISGraph`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISGraph.nb) | `OEISGraph[id]` | A `Graph` of `id` and the sequences `OEISRelated` finds for it, star-shaped around `id`. |
| [`OEISImport`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISImport.nb) | `OEISImport[id, element]` | Retrieves `"Data"`, `"Description"`, `"Author"`, `"Date"`, `"Offset"`/`"MinData"`, `"MaxData"`, `"bFile"` or `"Entry"` (every element bundled into one Association) for a sequence from the official JSON API. |
| [`OEISRandom`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISRandom.nb) | `OEISRandom[]` | The Entry Association for a randomly chosen OEIS sequence. |
| [`OEISRelated`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISRelated.nb) | `OEISRelated[id]` | The IDs OEIS cross-references from `id`'s entry (its "Cf. A000032, ..." comments). |
| [`OEISSearch`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISSearch.nb) | `OEISSearch[text]` / `OEISSearch[{n1,n2,...}]` | Search OEIS by free text or by a sequence of numbers; up to 10 results as a list of Entry Associations. |
| [`OEISSequence`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISSequence.nb) | `OEISSequence[id][property]` | A lazy object wrapping one ID. Properties: `"Values"`, `"Data"`, `"Plot"`, `"Description"`, `"Author"`, `"Date"`, `"Offset"`, `"Formula"`, `"Keywords"`, `"References"`, `"Related"`, `"Graph"`, `"Citation"`, `"URL"`, `"Entry"`. Nothing is fetched until a property is accessed. |
| [`OEISServerURL`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISServerURL.nb) | `OEISServerURL` | The base URL used to build every OEIS request (`"https://oeis.org/"`). |
| [`OEISStoreInfo`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISStoreInfo.nb) | `OEISStoreInfo[]` | Lists the files of the store as Associations (`"ID"`, `"File"`, `"Date"`, `"Bytes"`, `"Expired"`), e.g. for `Dataset[OEISStoreInfo[]]`. |
| [`OEISTotalNumberOfSequences`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISTotalNumberOfSequences.nb) | `OEISTotalNumberOfSequences[]` | An estimate of how many sequences OEIS contains: the highest A-number in use, asked once per session. Option: `URL` (`False` never connects). |
| [`OEISUpdateStore`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISUpdateStore.nb) | `OEISUpdateStore[id]` | Downloads the entry of `id` again, and its b-file if it was in use, instead of the copy kept for the session or in the store. If OEIS does not answer, the copy stays. |
| [`OEISURL`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISURL.nb) | `OEISURL[id, opts]` | Builds a sequence URL, or its b-file URL with `bFile -> True`. Options: `URL`, `bFile`. |
| [`OEISUseStore`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISUseStore.nb) | `OEISUseStore[dir]` | Keeps on disk the entries and b-files downloaded from now on, and reads them from there, also in later sessions. Without `dir`, in the user directory of Mathematica; `OEISUseStore[None]` stops using it. Option: `MaxAge`, the days after which a copy is downloaded again (30). |
| [`OEISValidateIDQ`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISValidateIDQ.nb) | `OEISValidateIDQ[id]` | Checks that `id` (or every id in a list) has the canonical OEIS shape, `"A"` followed by 6 digits. |
| [`OEISVerify`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/Documentation/English/ReferencePages/Symbols/OEISVerify.nb) | `OEISVerify[id, f]` / `OEISVerify[id]` | Compares `f[n]` with the published terms of `id`, from its b-file, and returns an Association: `"Verified"`, `"Checked"`, `"Range"`, `"FailureCount"`, `"Failures"` (the first 10, as `{n, f[n], a(n)}`), `"Stopped"` and, if `n` is off by one or two, `"Shift"`. Without `f`, checks the definition `id[n_] := ...` of the session. Options: `MaxTerms` (1000, or `All`), `TimeLimit` (30 seconds). |

## Option symbols

`AddHelp`, `bFile`, `Define`, `MaxAge`, `MaxResults`, `MaxTerms`, `Output`, `TimeLimit`, `URL` are the option names used above;
`URLType` is declared but not currently used by any function.

## By task

- **Look up / validate:** `OEISValidateIDQ`, `OEISURL`, `OEISServerURL`, `OEISTotalNumberOfSequences`
- **Retrieve data:** `OEISImport`, `OEISFunction`, `OEISData`, `OEISCode`, `OEISUpdateStore`
- **Keep a copy on disk:** `OEISUseStore`, `OEISStoreInfo`, `OEISClearStore`
- **Search and discover:** `OEISSearch`, `OEISCompare`, `OEISRelated`, `OEISGraph`, `OEISRandom`
- **Check a definition:** `OEISVerify`
- **Structured objects:** `OEISSequence`
- **Write files:** `OEISExport`, `OEISbFile`
- **Citations:** `OEISCitation`, `OEISExport`

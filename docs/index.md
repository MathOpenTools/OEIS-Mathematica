---
title: OEIS.m Tutorial
---

# OEIS.m Tutorial

A step-by-step walkthrough of [`OEIS.m`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/OEIS.m), the Wolfram Language package for working with [OEIS](https://oeis.org/) data. Every example on this page was run against the live OEIS JSON API with `wolframscript` — the printed output is real, not illustrative.

A runnable script with most of these examples lives at [`test/OEISTutorial.wl`](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/test/OEISTutorial.wl) and doubles as an integration test: run it yourself with

```
wolframscript -file test/OEISTutorial.wl
```

The original package page, with its own usage examples, is on the OEIS wiki: [User:Enrique Pérez Herrero/OEIS Package](https://oeis.org/wiki/User:Enrique_P%C3%A9rez_Herrero/OEIS_Package).

## 1. Load the package

```wl
Needs["OEIS`"]
```

This works once the paclet is [installed](https://github.com/MathOpenTools/OEIS-Mathematica#install). From a clone, `Get` the file directly:

```wl
Get["/path/to/OEIS-Mathematica/OEIS.m"]
```

## 2. Validate an OEIS identifier

`OEISValidateIDQ` checks that a string has the canonical `A` + 6-digit shape used by OEIS.

```wl
OEISValidateIDQ["A000045"]
(* True *)
```

## 3. Build the sequence URL

```wl
OEISURL["A000045"]
(* "https://oeis.org/A000045" *)
```

Pass `bFile -> True` to get the b-file URL instead:

```wl
OEISURL["A000045", bFile -> True]
(* "https://oeis.org/b000045.txt" *)
```

## 4. Retrieve a sequence's description

```wl
OEISImport["A000045", "Description"]
(* "Fibonacci numbers: F(n) = F(n-1) + F(n-2) with F(0) = 0 and F(1) = 1." *)
```

## 5. Retrieve the terms of a sequence

`OEISImport[ID, "Data"]` returns `{n, a(n)}` pairs, correctly offset to the sequence's actual starting index (A000045 starts at n = 0, not n = 1):

{% raw %}
```wl
OEISImport["A000045", "Data"][[1 ;; 5]]
(* {{0, 0}, {1, 1}, {2, 1}, {3, 2}, {4, 3}} *)
```
{% endraw %}

## 6. Inspect the available range

```wl
{OEISImport["A000045", "MinData"], OEISImport["A000045", "MaxData"]}
(* {0, 40} *)
```

## 7. Materialize a function from an OEIS sequence

`OEISFunction` defines `A000045[n]` in your session, preloaded with real data, and prints a short report:

```wl
OEISFunction["A000045"]
```

```
A000045(n): Fibonacci numbers: F(n) = F(n-1) + F(n-2) with F(0) = 0 and F(1) = 1.
Link-1: https://oeis.org/A000045
Link-2: https://oeis.org/b000045.txt
Help Added: True
Loaded data from bFile: True
Loaded data from Sequence: False
Data available: Table of n, A000045(n) for n=0..2000
```

```wl
A000045[10]
(* 55 *)
```

## 8. Reuse OEIS's own Mathematica code

`OEISCode[id]` returns the Mathematica program OEIS lists for `id` -- separate from the multi-language "program" field on the sequence's OEIS page -- as a string, without running it:

```wl
OEISCode["A000108"]
```

```
Table[(2*n)!/(n!*(n + 1)!), {n, 0, 20}]
```

It is third-party, community-submitted code, not data from the official JSON API, so read it before running it. `Define -> True` runs it and defines it in the current session under the name `id`, the same as copying that code and pasting it into a notebook yourself, just automated. The code is printed before it runs; `Output -> False` skips that:

```wl
OEISCode["A000108", Define -> True, Output -> False];
A000108
(* {1, 1, 2, 5, 14, 42, ...} the Catalan numbers *)
```

When OEIS lists several alternative programs for the same sequence, only the first is used, extracted structurally so the others are never evaluated. OEIS's own convention names the sequence function `a` (as in `a(n)`); that token is renamed to `id` throughout, so a genuine `a[n_] := ...` definition on OEIS becomes a real, callable `id[n]` here.

## 9. Keep a copy on disk

Entries and b-files are kept in memory for the session. To keep them on disk too, so that later sessions do not download them again:

```wl
OEISUseStore[]
OEISImport["A000045"]     (* downloaded and stored *)
Dataset[OEISStoreInfo[]]  (* what is stored *)
```

The store is off until you ask for it, and has to be asked for in each session (or in your `init.m`). It keeps the files as OEIS publishes them, by default in `ApplicationData/OEIS` inside `$UserBaseDirectory`; `OEISUseStore["directory"]` uses another place. A copy older than 30 days is downloaded again (`MaxAge -> 7` changes the days); if OEIS does not answer, the old copy is used, with a message. `OEISUpdateStore["A000045"]` downloads a sequence again at once, and `OEISClearStore[]` deletes what is stored. Searches are not stored.

## 10. Check your own definition

`OEISVerify[id, f]` compares `f[n]` with the terms OEIS publishes in the b-file:

```wl
OEISVerify["A000045", Fibonacci]
(* <|"ID" -> "A000045", "Verified" -> True, "Checked" -> 1000, "Range" -> {0, 999},
     "FailureCount" -> 0, "Failures" -> {}, "Stopped" -> None|> *)
```

When it fails, `"Failures"` has the first ten as `{n, f[n], a(n)}`, and `"Shift" -> k` says that `f[n + k]` would be right, the usual slip with the offset:

```wl
OEISVerify["A000040", Prime[# + 1] &]["Shift"]
(* -1 *)
```

Without a function, `OEISVerify["A000045"]` checks your own `A000045[n_] := ...`. It refuses the values that `OEISFunction` loaded, which would be OEIS compared with itself. Only integers count as right, so apply `Round` or `Simplify` to formulas that give anything else.

It compares 1000 terms (`MaxTerms -> All` for every one) and stops after 30 seconds (`TimeLimit`); `"Stopped"` is then the `n` it did not finish. `"Verified" -> True` means that the terms compared agree, not that the formula is proved.

## 11. Export data and citations

`OEISExport` picks the output format from the file extension.

**Wolfram help stub (`.m`):**

```wl
OEISExport["A000045", "A000045.m"]
```
```
A000045::usage="A000045[n]: Fibonacci numbers: F(n) = F(n-1) + F(n-2) with F(0) = 0 and F(1) = 1.";
```

**BibTeX citation (`.bib`):**

```wl
OEISExport["A000045", "A000045.bib"]
```
```bibtex
@MISC{oeisA000045,
AUTHOR={N. J. A. Sloane},
TITLE={The {O}n-{L}ine {E}ncyclopedia of {I}nteger {S}equences},
HOWPUBLISHED={\href{https://oeis.org/A000045}{A000045}},
MONTH={Apr},
YEAR={1991},
NOTE={Fibonacci numbers: F(n) = F(n-1) + F(n-2) with F(0) = 0 and F(1) = 1.}
}
```

**HTML citation (`.html`) and MediaWiki citation (`.wiki`)** work the same way, and every `OEISExport`/`OEISImport` function accepts a list of IDs to batch-process several sequences at once.

## 12. Search OEIS

`OEISSearch[text]` searches by free text; `OEISSearch[{n1,n2,...}]` searches by a sequence of numbers. Both hit the same JSON endpoint `OEISImport` uses for ID lookup, just with a different query, and return up to 10 results (OEIS's default page size) as a list of Entry Associations:

```wl
OEISSearch["prime gaps"][[1]]["ID"]
(* "A001223" *)

First[OEISSearch[{1, 1, 2, 3, 5, 8, 13}]]["ID"]
(* "A000045" *)
```

## 13. Identify a sequence from its terms

`OEISSearch` says which entries OEIS finds, but not why, and the search of OEIS ignores the signs. `OEISCompare` checks every result term by term:

```wl
OEISCompare[{1, -1, 2, -3, 5, -8, 13}][[1 ;; 2, {"ID", "Match", "Index"}]]
(* {<|"ID" -> "A039834", "Match" -> "Exact", "Index" -> 1|>,
    <|"ID" -> "A000045", "Match" -> "Signs", "Index" -> 1|>} *)
```

`"Match"` is `"Exact"`, or `"Signs"` if only the signs differ; the results that do not have the terms one after the other are left out. `"Index"` is the `n` at which they start, and `"Terms"` how many were compared: fewer than you gave if the entry ends before.

With an ID, it compares only with that sequence, and looks in its b-file too:

```wl
OEISCompare[Prime[Range[5000, 5010]], "A000040"]["Index"]
(* 5000 *)
```

It looks at the first 10 results of the search; `MaxResults -> 50` looks at more, with one request, and a pause, for every 10.

## 14. Related sequences and citations without a file

`OEISRelated` parses the IDs OEIS cross-references from an entry's `"xref"` field (its "Cf. A000032, ..." comments):

```wl
OEISRelated["A000045"][[1 ;; 5]]
(* {"A001622", "A039834", "A001519", "A001906", "A001690"} *)
```

`OEISCitation[id, format]` returns a citation string directly, without writing to a file -- `OEISExport`'s `.bib`/`.wiki` output is built from it:

{% raw %}
```wl
OEISCitation["A000045", "Wiki"]
(* "* {{oeis|A000045}}: Fibonacci numbers: F(n) = F(n-1) + F(n-2) with F(0) = 0 and F(1) = 1." *)
```
{% endraw %}

## 15. Structured data

`OEISData[id]` is a thin wrapper around `OEISImport[id, "Entry"]` -- the whole entry as one Association, e.g. for `Dataset[OEISData[id]]`:

```wl
Keys[OEISData["A000045"]]
(* {"ID", "Description", "Author", "Date", "Offset", "Data", "Formula"} *)
```

## 16. The OEISSequence object

`OEISSequence[id]` is a lazy object wrapping one ID: nothing is fetched until a property is actually accessed.

```wl
seq = OEISSequence["A000045"];
seq["Values"][[1 ;; 10]]
(* {0, 1, 1, 2, 3, 5, 8, 13, 21, 34} *)
```

`"Values"` gives just the a(n) values, unlike `"Data"`, which pairs them with n. `"Keywords"` gives OEIS's own classification keywords:

```wl
seq["Keywords"]
(* {"nonn", "core", "nice", "easy", "hear", "changed"} *)
```

Other properties: `"Data"`, `"Plot"`, `"Description"`, `"Author"`, `"Date"`, `"Offset"`, `"Formula"`, `"References"` (literature references -- distinct from `"Related"`), `"Related"`, `"Graph"`, `"Citation"`, `"URL"`, `"Entry"`.

## 17. Graph of related sequences

`OEISGraph[id]` returns a `Graph` of `id` and the sequences `OEISRelated` finds for it, star-shaped around `id` -- built from the one fetch `OEISRelated` already makes, no extra network calls per related sequence:

```wl
g = OEISGraph["A000045"];
{VertexCount[g], EdgeCount[g]}
(* {90, 89} *)
```

## 18. A random sequence

OEIS has no dedicated random-sequence endpoint, so `OEISRandom[]` picks a random A-number and retries on a miss (a withdrawn/merged/not-yet-assigned number), returning the Entry Association for whatever it lands on:

```wl
Keys[OEISRandom[]]
(* {"ID", "Description", "Author", "Date", "Offset", "Data", "Formula"} *)
```

## Environment note: broken CURLLink on Linux

If `Import`/`URLFetch` fail with `curlLink_initialize was not loaded` or `OEIS::conopen` even though the network is reachable, your Wolfram Engine's bundled `libcurllink.so` is likely incompatible with the system's OpenSSL (common on older Mathematica installs paired with a modern Linux distro). `OEIS.m` already works around this: `OEISReadJSON` automatically falls back to invoking the system's `curl` (with `LD_LIBRARY_PATH` cleared, since Mathematica otherwise makes `curl` load its own bundled, older `libcurl`) whenever the built-in HTTP client fails.

## Environment note: using OEIS.m with Mathics instead of a licensed Wolfram Engine

[Mathics3](https://mathics.org) (`pip install Mathics3`) can `Get["OEIS.m"]` and run the parts of this package that don't touch the network -- `OEISValidateIDQ`, `OEISURL`, `OEISServerURL` -- with no Wolfram Engine license at all. Verified directly against Mathics3 10.0.1: it cannot run anything else here. `Import["https://...", "RawJSON"]` returns `$Failed` (Mathics3's `Import` doesn't fetch live URLs), and `RunProcess` -- the `curl` fallback described above -- isn't implemented, so there's no working path to live OEIS data under Mathics3. Every data-retrieving function (`OEISImport`, `OEISFunction`, `OEISSearch`, `OEISCode`, etc.) fails cleanly with `$Failed` rather than crashing, but never returns real sequence data. For that, use a licensed `wolframscript`/Mathematica/Wolfram Engine.

## Reference

| Function | Purpose |
|---|---|
| `OEISValidateIDQ` | Validate an OEIS identifier's shape |
| `OEISImport` | Retrieve data, description, author, date, offset, etc. |
| `OEISURL` | Build a sequence or b-file URL |
| `OEISFunction` | Materialize `ID[n]` in your session |
| `OEISCode` | Retrieve OEIS's own Mathematica program and, with `Define -> True`, define it under `ID` |
| `OEISVerify` | Compare a function with the published terms |
| `OEISExport` | Export to `.m`, `.txt`/`.csv`/`.tsv`, `.bib`, `.html`, `.wiki`, images |
| `OEISbFile` | Write a b-file for a given ID up to a maximum index |
| `OEISSearch` | Search by free text or by a sequence of numbers |
| `OEISCompare` | Which sequences contain these terms, and from which `n` |
| `OEISRelated` | IDs OEIS cross-references from an entry |
| `OEISGraph` | A `Graph` of a sequence and its cross-references |
| `OEISRandom` | The Entry Association for a randomly chosen sequence |
| `OEISData` | The full entry as an Association, e.g. for `Dataset` |
| `OEISUpdateStore` | Download a sequence again instead of using the copy |
| `OEISUseStore` | Keep a copy of the downloads on disk |
| `OEISStoreInfo` | What the store has |
| `OEISClearStore` | Delete what the store has |
| `OEISCitation` | A `"BibTeX"`/`"Wiki"` citation string, without writing to a file |
| `OEISSequence` | A lazy object wrapping one ID, with `Plot`/`Values`/`Formula`/... properties |

See the [Function Index](functions.md) for full signatures and options, the [README](https://github.com/MathOpenTools/OEIS-Mathematica#readme) for installation and project status, and [CONTRIBUTING.md](https://github.com/MathOpenTools/OEIS-Mathematica/blob/main/CONTRIBUTING.md) to send improvements.

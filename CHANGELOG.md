# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions match
`PacletInfo.wl` / the `:Package Version:` header in `Kernel/OEIS.wl`.

## [Unreleased]

## [3.3.0] - 2026-12-24

### Added
- `OEISCompare[{n1, n2, ...}]`: the sequences that contain these terms, one
  after the other, with the `n` at which they start and whether they are
  equal or differ in the signs, which the search of OEIS ignores. It also
  finds a sequence when it is given more terms than its entry has.
  `OEISCompare[{n1, n2, ...}, id]` compares them only with `id`, also with its
  b-file. Option: `MaxResults` (10, up to 100).
- `OEISVerify[id, f]`: compares `f[n]` with the published terms, those of the
  b-file, and returns the terms that differ and, if `n` is off by one or two,
  the shift. `OEISVerify[id]` checks the definition `id[n_] := ...` of the
  session, and refuses the values that `OEISFunction` loaded from OEIS.
  Options: `MaxTerms` (1000) and `TimeLimit` (30 seconds).

### Fixed
- The DOI in `CITATION.cff`, the README and the Handbook is the one for every
  version; it was that of 3.1.0.

## [3.2.0] - 2026-12-24

### Added
- `Makefile` with the common tasks (`make help`): `lint`, `test` (offline),
  `test-all`, `build`, `version`…
- `Handbook/`: the Quarto sources of the OEIS.m Handbook (book and PDF;
  `quarto render` in `Handbook/`), now versioned with the package; the cover
  art is `Assets/OEIS-Handbook-cover-art.png`.
- README/`docs/index.md`: documented using `OEIS.m` under
  [Mathics3](https://mathics.org) (`pip install Mathics3`, no Wolfram
  Engine license needed) -- verified directly against Mathics3 10.0.1
  which functions actually work (`OEISValidateIDQ`, `OEISURL`,
  `OEISServerURL`, nothing that touches the network) versus which fail
  cleanly (everything else: Mathics3's `Import` doesn't fetch live
  URLs and `RunProcess`, the `curl` fallback, isn't implemented).
- `OEISUseStore[]`: keeps the entries and b-files on disk, so that later
  sessions do not download them again. Off by default; a copy lasts 30
  days (`MaxAge`), and an older one is still used, with a message, if OEIS
  does not answer. `OEISStoreInfo[]` lists it and `OEISClearStore[]`
  deletes it.
- `OEISUpdateStore[id]`: downloads a sequence again, without reloading the
  package. If OEIS does not answer, the copy of the session stays.
- `OEISCode[id]`: retrieves the Mathematica program OEIS lists for `id`
  (its own dedicated `"mathematica"` field, separate from the
  multi-language `"program"` field) and returns it as a string, without
  running it. `Define -> True` runs it and defines it in the current
  session under the name `id`, the same as copying that code from the
  sequence's OEIS page and pasting it into a notebook, just automated.
  When OEIS lists several alternative programs for the same sequence,
  only the first is used, extracted structurally (via
  `HoldComplete`/`HoldForm`, never evaluated during extraction) so the
  other alternatives are never run just to get at the first one.
  OEIS's own convention names the sequence function `a` (as in
  `a(n)`); that token is renamed to `id` throughout before evaluation,
  so a genuine `a[n_] := ...` definition stays callable under the
  right name -- bare-expression programs (`Table[...]`,
  `Fibonacci[Range[...]]`, etc., with no `a` at all) instead bind `id`
  directly to whatever the program evaluates to. It is third-party,
  community-submitted code, not data from the official JSON API, so
  running it has to be asked for; it is printed before it runs
  (`Output -> False` to suppress).

### Fixed
- The `.paclet` file has the layout that the paclet manager expects. The
  one of 3.1.0 had its files at the top level, without the `OEIS-3.1.0/`
  folder, so it was unpacked loose in the paclet repository and
  ``Needs["OEIS`"]`` did not find it.
- `DevTools/BuildPaclet.wls` works on Wolfram Language 11.2, checks the
  layout of the archive, and writes in it a `PacletInfo.m`, which 11.2
  can also install.
- Reading a b-file is about four times faster (100,000 terms, from 5 to 1.2
  seconds).
- b-files are downloaded once per session, like the entries, not every
  time they are asked for.
- `OEISCitation` and the `.bib` and `.html` files of `OEISExport`: the
  authors are plain names, without the underscores, dates and credits
  ("based on a communication from") of the OEIS field, and BibTeX gets
  them joined with `and`. Several authors ran together, and a sequence without any gives `OEIS Foundation Inc.`
- `OEISValidateIDQ`: checks the ID with a regular expression (`A` and six
  digits) instead of evaluating its digits with `ToExpression`.
- Sequence terms and offsets are parsed as signed digit strings with
  `FromDigits`: nothing returned by OEIS is evaluated, big integers stay
  exact, and malformed data gives `{}` with the `OEIS::terms` message.
- `OEISTotalNumberOfSequences`: returns the highest A-number in use
  (about 403,000 in December 2026) instead of a fixed 20000, asks OEIS
  only when called (loading the package no longer connects), and
  `URL -> False` never connects.
- `OEISImport[id, "bFile"]` and `OEISFunction` with `bFile -> True`
  download the published b-file (e.g. 10,000 primes for A000040)
  instead of repeating the JSON data.
- Boolean options (`URL`, `bFile`, `AddHelp`, `Output`, `Define`) reject
  values other than `True` and `False`: the `Element[x, Booleans]` test
  accepted anything.
- `OEISFunction` defines the values and the usage message on the
  symbol directly, without building code as text.
- Requests to OEIS time out after 30 seconds, and the curl fallback
  follows redirects.
- `OEISbFile`: an omitted or bare (no directory component) `filename`
  now resolves against `NotebookDirectory[]` when evaluated from a
  front end, so the b-file is written next to the notebook instead of
  wherever the kernel's working directory happened to be. A filename
  that already includes a directory is always honored as given, and
  outside a front end (e.g. `wolframscript`) the previous
  working-directory-relative behavior is unchanged.

### Changed
- Documentation reviewed against the live OEIS: the tutorials show the
  current output, and the tutorial notebook and script cover `OEISCode` and
  the store on disk.
- REUSE 3.3: SPDX headers (GPL-3.0-or-later; MathOpenTools as
  organization, Enrique Pérez Herrero as copyright holder) in every file
  that takes comments, `REUSE.toml` for notebooks and documents and the
  licence text in `LICENSES/`; CI runs `reuse lint`.
- The GitHub organization is now MathOpenTools: links, install
  commands and the documentation site (`mathopentools.github.io`) use the new
  name. Old GitHub links redirect; old documentation links do not.
- `Kernel/OEIS.wl` reformatted so no line exceeds 80 characters
  (PEP8-style discipline), wrapping long `Module[...]` variable
  lists, `::usage` messages and the BibTeX/HTML citation string
  concatenations across multiple lines. Purely cosmetic: verified
  byte-identical output before/after (usage strings, BibTeX/HTML
  citations) and all 37 tests still pass.

## [3.1.0] - 2026-07-21

### Added
- `OEISImport[ID, "Entry"]`: a single Association bundling every element
  (`ID`, `Description`, `Author`, `Date`, `Offset`, `Data`, plus a new
  `Formula` field not otherwise exposed), built from the already-cached
  `OEISRequest` fetch so it can never drift out of sync with what each
  element returns standalone.
- `OEISData[ID]`: a thin wrapper around `OEISImport[ID, "Entry"]`, for
  e.g. `Dataset[OEISData[ID]]`.
- `OEISSearch[text]` / `OEISSearch[{n1, n2, ...}]`: search OEIS by free
  text or by a sequence of numbers (both hit the same JSON endpoint ID
  lookup already used, just with a different query), returning up to
  10 results (OEIS's default page size) as a list of Entry
  Associations.
- `OEISRelated[ID]`: the IDs OEIS cross-references from the entry's
  `"xref"` field (its "Cf. A000032, ..." comments), for e.g. building a
  graph of related sequences.
- `OEISCitation[ID, format]`: a citation string for one ID in
  `"BibTeX"` or `"Wiki"` format, without writing to a file. Factored
  out of `OEISExport`'s `.bib`/`.wiki` branches, which now call it
  internally instead of duplicating the citation-formatting logic
  (verified to produce byte-identical file output).
- `OEISGraph[ID]`: a `Graph` of ID and the sequences OEISRelated finds
  for it, star-shaped around ID. Uses only the one fetch OEISRelated
  already makes, not one extra fetch per related sequence.
- `OEISRandom[]`: the Entry Association for a randomly chosen sequence.
  OEIS has no dedicated random-sequence endpoint, so this picks a
  random A-number in a generously padded range and retries on a miss
  (a withdrawn/merged/not-yet-assigned number).
- `OEISSequence[ID]`: a lazy object wrapping one ID --
  `OEISSequence[ID]["Property"]` accesses `"Values"` (just the a(n)
  values, unlike `"Data"`'s `{n,a(n)}` pairs), `"Data"`, `"Plot"`,
  `"Description"`, `"Author"`, `"Date"`, `"Offset"`, `"Formula"`,
  `"Keywords"` (OEIS's classification keywords, e.g. "nonn,core,easy"),
  `"References"` (literature references -- distinct from
  `"Related"`/`OEISRelated`'s cross-references to other sequences),
  `"Related"`, `"Graph"`, `"Citation"`, `"URL"` and `"Entry"`. Nothing
  is fetched until a property is actually accessed.
- Converted the repository into an installable Wolfram Language paclet:
  `PacletInfo.wl`, `Kernel/init.m`, source moved to `Kernel/OEIS.wl`.
  `OEIS.m` at the repository root is kept as a thin backward-compatible
  loader, so `Get["OEIS.m"]` keeps working unchanged.
- `Tests/OfflineTests.wlt` and `Tests/NetworkTests.wlt`: a `VerificationTest`
  suite, runnable via `Tests/RunTests.wls` (`--offline` to skip the tests
  that need the live OEIS API).
- Generated reference documentation notebooks for every public symbol under
  `Documentation/English/ReferencePages/Symbols`, a guide page
  (`Documentation/English/Guides/OEIS.nb`) and a tutorial notebook
  (`Documentation/English/Tutorials/OEIS.nb`), all built by
  `DevTools/BuildDocumentation.wls` with real, live-executed example output.
- `docs/functions.md`: a standalone alphabetical function index.
- `Benchmarks/Benchmark.wls` and `Benchmarks/Benchmark.nb`: timing of the
  package's core operations, generated by
  `DevTools/BuildBenchmarkNotebook.wls`.
- `DevTools/BuildPaclet.wls`: builds the installable `.paclet` archive
  locally (`wolframscript -file DevTools/BuildPaclet.wls`; requires
  Wolfram Language 12.1+, since `CreatePacletArchive` needs to read the
  association-format `PacletInfo.wl`).
- `Assets/Icon.png` / `Assets/Icon128.png`: package icon, referenced from
  `PacletInfo.wl`.
- `.zenodo.json` and an updated `CITATION.cff`, so a GitHub release can be
  archived on Zenodo with a DOI (see README for the one-time setup step).
- `.github/workflows/mathics-offline.yml`: runs the offline subset of the
  test suite on every push/PR using Mathics3, a free, pip-installable
  Wolfram Language implementation -- needs no Wolfram Engine license or
  entitlement secret. Earlier license-dependent workflows (a full test
  matrix and an automated paclet-release job) were tried and removed;
  building and attaching the `.paclet` to a GitHub Release is a manual
  step for now (`wolframscript -file DevTools/BuildPaclet.wls` on a
  machine with Wolfram Language 12.1+).

### Changed
- `OEISGetEntry` renamed to `OEISRequest` and made session-memoized
  (`OEISRequest[id_] := OEISRequest[id] = ...`): `OEISImport`,
  `OEISFunction`, `OEISExport` and `OEISbFile` each ask for several
  elements of the same ID in turn, and previously triggered one live
  network round-trip per element; now the whole session does exactly
  one fetch per distinct ID. Failed fetches are deliberately left
  unmemoized, so a transient network or server problem doesn't
  permanently poison the cache.
- `OEISReadJSON`/`OEISJSONURL` generalized to `OEISReadJSONQuery`/
  `OEISQueryURL`, which accept an arbitrary OEIS search query string;
  ID lookup (`q=id:ID`) is now just the original, still-supported
  special case, and `OEISSearch` reuses the same fetch-with-curl-
  fallback machinery.
- `OEISGetResult` (first result only) is now built on a new
  `OEISGetResults` (the full result list), which `OEISSearch` also
  uses.

### Fixed
- `OEISbFile` (originally shipped in 3.0.1): now uses a session-local
  `id[n_] := ...` definition, if present, to compute every term up to
  `VMax` -- previously it silently ignored that definition and truncated
  output to whatever OEIS already had published, regardless of `VMax`.

## [3.0.1] - 2026-07-11

### Fixed
- JSON result parsing: the live API returns a bare array, not a
  `{"results": [...]}` wrapper.
- Offset parsing for `"start,digits"`-style strings (e.g. `"0,4"`).
- BibTeX date parsing for ISO-8601 timestamps.
- Added a `curl`-based fallback for HTTP fetches when Mathematica's
  built-in client is unavailable (see `OEISReadJSONViaCurl`).

## [3.0.0] - 2026-07-11

### Changed
- Rebuilt around the official OEIS JSON API, replacing the earlier
  HTML-scraping implementation. Public function names kept for
  compatibility: `OEISTotalNumberOfSequences`, `OEISValidateIDQ`,
  `OEISImport`, `OEISURL`, `OEISFunction`, `OEISExport`, `OEISbFile`.

## [2.0] - 2010-11-28

### Changed
- Code rebuilt after upstream OEIS link changes broke the previous version.

## [1.0] - 2010-08-26

### Added
- Initial release: `OEISbFile` and HTML export.

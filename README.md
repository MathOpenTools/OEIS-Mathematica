# OEIS-Mathematica

<img src="Assets/OEIS-Handbook-cover-art.png" alt="Phyllotaxis plot of OEIS sequence A001615 (Dedekind psi function), plotted live with OEIS.m" width="80" height="80" align="right">

[![Version](https://img.shields.io/github/v/release/MathOpenTools/OEIS-Mathematica?label=version)](https://github.com/MathOpenTools/OEIS-Mathematica/releases/latest)
[![Mathics offline tests](https://github.com/MathOpenTools/OEIS-Mathematica/actions/workflows/mathics-offline.yml/badge.svg)](https://github.com/MathOpenTools/OEIS-Mathematica/actions/workflows/mathics-offline.yml)
[![Wolfram Language](https://img.shields.io/badge/Wolfram%20Language-11%2B-ff6b6b)](PacletInfo.wl)
[![License: GPL v3](https://img.shields.io/badge/license-GPLv3-blue)](LICENSE)
[![Documentation](https://img.shields.io/badge/docs-Jekyll-blue)](https://mathopentools.github.io/OEIS-Mathematica/)

Multipurpose package for using OEIS data from Wolfram Language.

This repository contains OEIS.m version 3.2.0, a streamlined package that uses
the official OEIS JSON API instead of scraping HTML pages. It is designed to
work on Wolfram Language 11, 13 and 14, and keeps the public functions of the
earlier package while being shorter, faster and more robust to future site
changes. Since 3.1.0 it ships as an installable Wolfram Language **paclet**.

The package exposes utilities to retrieve sequence descriptions, values, authors,
dates and export data in several formats such as BibTeX, HTML or plain text.

## Features

- Access to OEIS sequence metadata through the official JSON API
- Compatible with Wolfram Language 11, 13 and 14 (the paclet installs
  from its URL on 12.1+, and from the downloaded file on 11.2)
- Lightweight and easier to maintain than the previous HTML-based implementation
- Validation, import, search, cross-references, citations and export
- Keeps what it downloads for the session and, if asked, on disk
  (`OEISUseStore`)
- Retrieves the Mathematica program that OEIS lists (`OEISCode`), without
  running it unless asked
- Identifies a sequence from its terms, with its shift and signs
  (`OEISCompare`)
- Compares your own definition with the published terms (`OEISVerify`)
- `OEISbFile` uses a locally defined `id[n_] := ...` to compute b-file terms
  beyond what OEIS has published, as documented on the [OEIS wiki page](https://oeis.org/wiki/User:Enrique_P%C3%A9rez_Herrero/OEIS_Package)
  for this package

## Install

**As a paclet** (recommended, WL 12.1+):

```wl
PacletInstall["https://github.com/MathOpenTools/OEIS-Mathematica/releases/latest/download/OEIS-3.2.0.paclet"]
Needs["OEIS`"]
```

On Wolfram Language 11.2, download the file from the
[latest release](https://github.com/MathOpenTools/OEIS-Mathematica/releases/latest)
and install it from disk:

```wl
Needs["PacletManager`"]
PacletInstall["/path/to/OEIS-3.2.0.paclet"]
Needs["OEIS`"]
```

Or, working from a local clone without installing anything (WL 12.1+):

```wl
PacletDirectoryLoad["/path/to/OEIS-Mathematica"]
Needs["OEIS`"]
```

**Legacy `Get`**, for older Wolfram Language versions or a single-file drop-in
(this keeps working exactly as before 3.1.0):

```wl
Get["/path/to/OEIS-Mathematica/OEIS.m"]
```

## Using OEIS.m with Mathics (no Wolfram license needed)

[Mathics3](https://mathics.org) is a free, open-source, pip-installable
implementation of the Wolfram Language. It can load and run `OEIS.m`, but
with real limitations verified directly against Mathics3 10.0.1 -- worth
knowing before relying on it:

```
pip install Mathics3
mathics -f OEIS.m   # or Get["/path/to/OEIS-Mathematica/OEIS.m"] interactively
```

**Works:** everything that doesn't touch the network --
`OEISValidateIDQ`, `OEISURL`, `OEISServerURL`.

**Does not work:** everything that needs live OEIS data -- `OEISImport`,
`OEISFunction`, `OEISExport`, `OEISbFile`, `OEISData`, `OEISSearch`,
`OEISRelated`, `OEISGraph`, `OEISRandom`, `OEISCode`, `OEISUpdateStore`,
`OEISSequence`, `OEISVerify`, `OEISCompare`, and `OEISCitation`/`Dataset`-style use built on top of any of these.
Mathics3's `Import` doesn't fetch live URLs
(`Import["https://...", "RawJSON"]` returns `$Failed`), and `RunProcess` -- the `curl` fallback
`OEIS.m` uses when Mathematica's own HTTP client is broken -- isn't
implemented at all, so there's no working path to the network. Each
call fails cleanly with `$Failed`/`OEIS::conopen` rather than crashing,
but no real sequence data ever comes back. `VerificationTest`/
`TestReport` aren't implemented either, so `Tests/*.wlt` can't run here
(see [Testing](#testing) for the hand-ported offline-only mirror CI uses).

In short: Mathics3 is useful for exploring the package's pure
offline logic, or for a license-free CI check, but
not as a substitute for a real Wolfram Engine if you actually want OEIS
data. For that, use a licensed `wolframscript`/Mathematica/Wolfram
Engine -- any of the [Install](#install) methods above.

## Tutorial

A full walkthrough with real, verified output is available at
[mathopentools.github.io/OEIS-Mathematica](https://mathopentools.github.io/OEIS-Mathematica/)
and as a [Function Index](https://mathopentools.github.io/OEIS-Mathematica/functions.html).
A runnable script with most of its examples is [test/OEISTutorial.wl](test/OEISTutorial.wl):

```
wolframscript -file test/OEISTutorial.wl
```

There is also a real Wolfram Notebook version, with the same live-executed
output, plus a guide page and one reference page per function:

- [`Documentation/English/Tutorials/OEIS.nb`](Documentation/English/Tutorials/OEIS.nb)
- [`Documentation/English/Guides/OEIS.nb`](Documentation/English/Guides/OEIS.nb)
- [`Documentation/English/ReferencePages/Symbols/`](Documentation/English/ReferencePages/Symbols/)

Regenerate them (they execute live against the OEIS API, so the captured
output stays accurate) with:

```
wolframscript -file DevTools/BuildDocumentation.wls
```

The original package page, with its own usage examples, is on the OEIS wiki:
[User:Enrique Pérez Herrero/OEIS Package](https://oeis.org/wiki/User:Enrique_P%C3%A9rez_Herrero/OEIS_Package).

## Quick start

Load the package in a Wolfram notebook with:

```wl
<<OEIS`
```

Example:

```wl
OEISImport["A000045", "Description"]
```

## Main functions

- OEISServerURL
- OEISTotalNumberOfSequences
- OEISValidateIDQ
- OEISImport
- OEISURL
- OEISFunction
- OEISCode
- OEISUpdateStore
- OEISUseStore
- OEISStoreInfo
- OEISClearStore
- OEISExport
- OEISbFile
- OEISData
- OEISSearch
- OEISCompare
- OEISRelated
- OEISCitation
- OEISGraph
- OEISRandom
- OEISSequence
- OEISVerify

See the [Function Index](https://mathopentools.github.io/OEIS-Mathematica/functions.html)
for full signatures, options and links to each reference page.

## Testing

```
wolframscript -file Tests/RunTests.wls            # everything, incl. live OEIS API calls
wolframscript -file Tests/RunTests.wls --offline   # only those that do not need the live OEIS
```

CI (`.github/workflows/mathics-offline.yml`) runs an offline subset
(IDs, URLs, parsing and author names) on every push and pull request using [Mathics3](https://mathics.org), a
free, open-source Wolfram Language implementation, so it needs no Wolfram
Engine license. It runs `Tests/OfflineTests.mathics.wls`, a hand-ported version of
part of `Tests/OfflineTests.wlt` (Mathics3 doesn't implement `VerificationTest`/
`TestReport` or the live JSON API path, so the real `.wlt` suite and anything
network-dependent still needs a licensed `wolframscript` to run, e.g. locally
or in your own CI with `WOLFRAMSCRIPT_ENTITLEMENTID` configured).

## Benchmarks

```
wolframscript -file Benchmarks/Benchmark.wls
```

See [`Benchmarks/Benchmark.nb`](Benchmarks/Benchmark.nb) for a notebook with
captured timings and a chart (regenerate with
`wolframscript -file DevTools/BuildBenchmarkNotebook.wls`).

## Building the paclet

```
wolframscript -file DevTools/BuildPaclet.wls
```

Produces `build/OEIS-3.2.0.paclet`, checks the layout of the archive, and works
on Wolfram Language 11.2 or later. Attach the
built archive to a GitHub Release manually with `gh release upload` (or the
GitHub web UI) after cutting the release.

## Project status

- Paclet source: `PacletInfo.wl`, `Kernel/`
- Backward-compatible loader: `OEIS.m`
- Documentation: `README.md`, [GitHub Pages tutorial](https://mathopentools.github.io/OEIS-Mathematica/), `Documentation/`, `Handbook/`
- Tests: `Tests/`
- Changelog: [CHANGELOG.md](CHANGELOG.md)
- License: [LICENSE](LICENSE)

## Citation

If you use this package in a project or publication, please cite it using the
metadata in [CITATION.cff](CITATION.cff), which includes the archived
[Zenodo](https://zenodo.org/) DOI: [10.5281/zenodo.21516519](https://doi.org/10.5281/zenodo.21516519).

## Contributing

Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.

## Code of Conduct

Please review [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) before participating in the project.

## License

This project is distributed under the GNU General Public License v3.0.

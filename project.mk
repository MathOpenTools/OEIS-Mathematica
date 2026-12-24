# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 Enrique Pérez Herrero
# Project-specific make settings and targets (the repo owns this file).
# The Makefile (managed by the template) includes it first, so any
# *_CMD set here replaces the default for KIND=docs.

# Needs wolframscript; CI runs the offline tests with Mathics3 instead.
# REUSE 3.3: every file with its licence and copyright
LINT_CMD    := uvx reuse lint -q
TEST_CMD    := wolframscript -file Tests/RunTests.wls --offline
DOCS_CMD    := wolframscript -file DevTools/BuildDocumentation.wls
BUILD_CMD   := wolframscript -file DevTools/BuildPaclet.wls
CLEAN_CMD   := rm -rf build
SHOW_VERSION_CMD := sed -n 's/.*"Version" *-> *"\(.*\)".*/\1/p' \
                    PacletInfo.wl
VERSION_CMD := sed -i 's/"Version" -> ".*"/"Version" -> "$(VERSION)"/' \
               PacletInfo.wl && \
               sed -i 's/\(:Package Version:\) [0-9.]*/\1 $(VERSION)/' \
               Kernel/OEIS.wl && \
               sed -i 's/^version: .*/version: "$(VERSION)"/' CITATION.cff && \
               sed -i 's/OEIS-[0-9.]*\.paclet/OEIS-$(VERSION).paclet/' \
               README.md Handbook/02-installation.qmd \
               Handbook/10-building-paclet.qmd

.PHONY: test-all
test-all: ## Run every test, also the ones that query the OEIS
	wolframscript -file Tests/RunTests.wls

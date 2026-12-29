# Changelog

All notable changes to this project are documented here. The format is
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-28

### Added

- The Late Operator, a complete game: `story/case.txt`, `LATEOP` (the
  terminal) and `CASERULE` (the rules).
- The page (`site/`): the game as WebAssembly, a 3270 in the browser, and a
  machine room drawn by COBOL shaders. `.github/workflows/pages.yml`
  publishes it.
- `make play`, the game in a terminal.
- Tests: unit, random nights, whole games played on two compilers' builds,
  and checks that the case can be solved.
- Three agent evals. Created from cobolverse/cob_template.

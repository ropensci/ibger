## Submission: ibger 0.2.2

This is a patch release with a single user-facing fix (see NEWS.md): the
error raised when the API answers with an HTTP error now shows the status
line and the hint as separate bullets instead of one reflowed paragraph.
No change to the exported functions or to their results.

## R CMD check results

0 errors | 0 warnings | 0 notes

## URL checks

`https://sidra.ibge.gov.br/` and `https://www.ibge.gov.br` (official IBGE
sites, also present in 0.2.0 and 0.2.1) may answer HTTP 403 to automated
clients; they open normally in a web browser. The same can happen with
`https://ropensci.r-universe.dev/ibger` in README.md (bot protection).

## Test environments

* local: macOS (aarch64-apple-darwin), R 4.6.0
* GitHub Actions: ubuntu-latest (devel, release, oldrel-1), macos-latest
  (release), windows-latest (release)

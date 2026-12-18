# TODO

## Bugs

- [x] **Group order changes between runs when extensions differ only in case**
  (`dirtidy.swift`, `printFilesByExtension`). `jpg` and `JPG` are separate
  groups, but the case-insensitive sort treats them as equal, so their order
  follows dictionary iteration order, which is randomized per process. Either
  break ties with a plain comparison:
  `let r = lhs.key.localizedCaseInsensitiveCompare(rhs.key); return r == .orderedSame ? lhs.key < rhs.key : r == .orderedAscending`,
  or lowercase extensions when grouping so they merge into one group.

## Inconsistencies

- [x] **Groups and files are sorted by different rules.** Groups ignore case;
  files within a group sort by raw characters, so `Zeta.txt` comes before
  `alpha.txt`. Use one comparison for both, ideally `localizedStandardCompare`
  (also sorts `file2` before `file10`).
- [x] **Support `--`** to end option parsing, so a directory starting with `-`
  can be passed without `./`.
- [x] **Print usage to stderr on errors.** For an unknown option the usage text
  currently goes to stdout; keep stdout only for `--help`.
- [x] **Fix `.gitignore`.** It lists `dirtidy-arm64`/`dirtidy-x86_64`, but the
  Makefile creates `dirtidy_x86_64`, `dirtidy_arm64` and `dirtidy_unstripped`.
  Trim the generic Swift template down to `dirtidy`, `dirtidy_*` and `build/`.
- [x] **Clean up intermediates.** Have `make clean` also remove the
  `dirtidy_*` intermediates left behind by a failed build.
- [x] **Say something for empty results.** An empty directory (or one with only
  subdirectories) prints nothing; consider printing "(no files)".
- [x] **Document edge cases in the README.** Hidden files like `.gitignore` and
  names ending in `.` (e.g. `foo.`) are listed under "No Extension".

## Testing and CI

- [x] **Make the code testable.** The project is now a Swift package: the
  logic lives in the `DirtidyCore` library, with Swift Testing tests in
  `Tests/DirtidyCoreTests`. The Makefile and CMake build were removed.
- [x] **Add CI.** GitHub Actions runs the tests and a smoke test on macOS and
  Linux, and builds and checks the universal binary on macOS.

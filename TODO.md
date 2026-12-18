# TODO

## Bugs

- [x] **Group order changes between runs when extensions differ only in case**
  (`dirtidy.swift`, `printFilesByExtension`). `jpg` and `JPG` are separate
  groups, but the case-insensitive sort treats them as equal, so their order
  follows dictionary iteration order, which is randomized per process. Either
  break ties with a plain comparison:
  `let r = lhs.key.localizedCaseInsensitiveCompare(rhs.key); return r == .orderedSame ? lhs.key < rhs.key : r == .orderedAscending`,
  or lowercase extensions when grouping so they merge into one group.
- [x] **Escape terminal control characters in output.** Filenames, extension
  headings, and error messages can contain control characters such as newlines
  and ANSI escape sequences. Escape them before displaying them.
- [x] **Handle extensions containing whitespace.** `URL.pathExtension` can
  classify names such as `a.txt ` and `x. txt` under "No Extension". Handle
  valid filename suffixes containing spaces, with regression tests.
- [x] **Handle Unicode case-equivalent extensions.** Lowercasing extensions
  leaves Greek `σ` and `ς` in different groups. Use Unicode case folding for
  case-insensitive grouping and test non-ASCII extensions.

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
- [x] **Make help and argument validation consistent.** `--help --bogus`
  exits successfully because help returns immediately. Validate all arguments
  before returning help, or document help's precedence.
- [ ] **Document filesystem-hidden files.** On macOS, files marked hidden
  through filesystem attributes are also excluded unless `-a` is supplied.
  Update the README and usage text to describe this behavior.

## Testing and CI

- [x] **Make the code testable.** The project is now a Swift package: the
  logic lives in the `DirtidyCore` library, with Swift Testing tests in
  `Tests/DirtidyCoreTests`. The Makefile and CMake build were removed.
- [x] **Add CI.** GitHub Actions runs the tests and a smoke test on macOS and
  Linux, and builds and checks the universal binary on macOS.
- [ ] **Check linting and formatting in CI.** Run SwiftLint and SwiftFormat
  in check-only mode using the existing configuration files.

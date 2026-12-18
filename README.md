# dirtidy

Show files by extension in Swift.

`dirtidy` lists the files in a directory grouped by extension. Extensions are
matched using Unicode case folding, so `photo.JPG` and `photo.jpg` share a `jpg`
group, and `Σ`, `σ`, and `ς` share a `σ` group. Files without an extension
come first, then extensions alphabetically.
Within a group, files are sorted the way Finder sorts them: ignoring case, with
numbers in numeric order (`file2` before `file10`). Subdirectories and symlinks
to directories are skipped.

## Usage

```
Usage: dirtidy [-a|--all] [-h|--help] [--] [path]
  -a, --all   Include dotfiles and files marked hidden on macOS
  -h, --help  Show this help message
  --          Treat the next argument as a path, even if it starts with '-'
  path        Directory to inspect (default: current directory)
```

Example:

```
$ dirtidy
No Extension:
- LICENSE

md:
- README.md
- TODO.md

swift:
- Package.swift
```

Extensions are taken from the final dot in the filename, ignoring leading dots
and preserving whitespace in the suffix.
Names ending in a dot, such as `notes.`, are listed under `No Extension`, and
so are hidden files such as `.gitignore` when you pass `-a`. Hidden files include
names starting with a dot and, on macOS, files marked hidden through filesystem
attributes. A directory with no files to list prints `No files.`, or
`No files (use -a to include hidden files).` when the only files are hidden.

Control characters in names and errors are displayed as escape sequences, such
as `\n` for newlines, `\t` for tabs and `\u{1B}` for an escape character.
Literal backslashes are displayed as `\\`.

Errors go to stderr. A missing path, a path that isn't a directory, or an
unreadable directory exits with status 1; an unknown option or extra argument
exits with status 2. An unknown option also prints the usage message to stderr.
All arguments are validated even when `-h` or `--help` is supplied.

## Building

Requires Swift 6.0 or newer. dirtidy runs on macOS 12 or newer and on Linux.

```
swift build -c release   # build .build/release/dirtidy
swift test               # run the tests
swift run dirtidy -a     # build and run in one step
```

To install it, copy `.build/release/dirtidy` somewhere on your `PATH`.

On macOS you can build a universal binary for Apple silicon and Intel with
`swift build -c release --arch arm64 --arch x86_64`. This needs Xcode; it
fails with only the Command Line Tools installed. CI builds and checks the
universal binary on every push.

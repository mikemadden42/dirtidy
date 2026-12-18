# dirtidy

Show files by extension in Swift.

`dirtidy` lists the files in a directory grouped by extension. Extensions are
matched case-insensitively, so `photo.JPG` and `photo.jpg` share a `jpg`
group. Files without an extension come first, then extensions alphabetically.
Within a group, files are sorted the way Finder sorts them: ignoring case, with
numbers in numeric order (`file2` before `file10`). Subdirectories and symlinks
to directories are skipped.

## Usage

```
Usage: dirtidy [-a|--all] [-h|--help] [--] [path]
  -a, --all   Include hidden files (those starting with '.')
  -h, --help  Show this help message
  --          Treat the next argument as a path, even if it starts with '-'
  path        Directory to inspect (default: current directory)
```

Example:

```
$ dirtidy
No Extension:
- LICENSE
- Makefile

md:
- README.md
- TODO.md

swift:
- dirtidy.swift

txt:
- CMakeLists.txt
```

Names ending in a dot, such as `notes.`, are listed under `No Extension`, and
so are hidden files such as `.gitignore` when you pass `-a`. A directory with no files to list prints `No files.`, or
`No files (use -a to include hidden files).` when the only files are hidden.

Errors go to stderr. A missing path, a path that isn't a directory, or an
unreadable directory exits with status 1; an unknown option or extra argument
exits with status 2. An unknown option also prints the usage message to stderr.

## Building

Requires a Swift toolchain (`swiftc`) on your `PATH`.

```
make        # build ./dirtidy
make clean  # remove the binary and any leftover build files
```

On macOS, `make` builds a stripped, ad-hoc signed universal binary (x86_64 for
macOS 10.15+, arm64 for macOS 11+). On Linux, it builds a stripped native
binary.

You can also build with CMake 3.15 or newer and Ninja:

```
cmake -S . -B build -GNinja
cmake --build build  # build build/dirtidy
```

The build type defaults to `Release`, which strips the binary (and ad-hoc
signs it on macOS). Pass `-DCMAKE_BUILD_TYPE=Debug` for an unstripped debug
build. CMake can't build universal Swift binaries, so on macOS it builds for
the host architecture only, with the same minimum macOS versions as `make`.

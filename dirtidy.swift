import Foundation

enum FileError: Error, CustomStringConvertible {
    case pathNotFound(String)
    case notADirectory(String)
    case readFailed(String)

    var description: String {
        switch self {
        case let .pathNotFound(path):
            "Error: path does not exist: \(path)"
        case let .notADirectory(path):
            "Error: not a directory: \(path)"
        case let .readFailed(reason):
            "Error reading directory: \(reason)"
        }
    }
}

func getFileURLs(atPath directoryPath: String, includeHiddenFiles: Bool = false) throws -> [URL] {
    var isDirectory: ObjCBool = false
    guard FileManager.default.fileExists(atPath: directoryPath, isDirectory: &isDirectory) else {
        throw FileError.pathNotFound(directoryPath)
    }
    guard isDirectory.boolValue else {
        throw FileError.notADirectory(directoryPath)
    }

    let directoryURL = URL(fileURLWithPath: directoryPath, isDirectory: true)
    let options: FileManager.DirectoryEnumerationOptions = includeHiddenFiles ? [] : .skipsHiddenFiles
    let fileURLs: [URL]
    do {
        fileURLs = try FileManager.default.contentsOfDirectory(at: directoryURL, includingPropertiesForKeys: nil, options: options)
    } catch {
        throw FileError.readFailed(error.localizedDescription)
    }

    // Resolve symlinks so links to directories are skipped like directories
    return fileURLs.filter { fileURL in
        let resourceValues = try? fileURL.resolvingSymlinksInPath().resourceValues(forKeys: [.isDirectoryKey])
        return resourceValues?.isDirectory != true
    }
}

func groupFilesByExtension(_ fileURLs: [URL]) -> [String: [URL]] {
    var fileGroups: [String: [URL]] = [:]

    // Group case-insensitively so "photo.JPG" and "photo.jpg" land together
    for fileURL in fileURLs {
        let fileExtension = fileURL.pathExtension.lowercased()
        fileGroups[fileExtension, default: []].append(fileURL)
    }

    return fileGroups
}

// Finder-style order (case-insensitive, "file2" before "file10"), falling back
// to a plain comparison so names that compare equal still sort deterministically
func precedes(_ lhs: String, _ rhs: String) -> Bool {
    switch lhs.localizedStandardCompare(rhs) {
    case .orderedAscending: true
    case .orderedDescending: false
    case .orderedSame: lhs < rhs
    }
}

func sortFilesInGroups(_ fileGroups: [String: [URL]]) -> [String: [URL]] {
    fileGroups.mapValues { $0.sorted { precedes($0.lastPathComponent, $1.lastPathComponent) } }
}

func printFilesByExtension(_ fileGroups: [String: [URL]]) {
    // Files without an extension are listed first, then extensions alphabetically
    let sortedGroups = fileGroups.sorted { lhs, rhs in
        if lhs.key.isEmpty != rhs.key.isEmpty {
            return lhs.key.isEmpty
        }
        return precedes(lhs.key, rhs.key)
    }

    for (fileExtension, files) in sortedGroups {
        print("\(fileExtension.isEmpty ? "No Extension" : fileExtension):")
        for fileURL in files {
            print("- \(fileURL.lastPathComponent)")
        }
        print()
    }
}

func printError(_ message: String) {
    FileHandle.standardError.write(Data("\(message)\n".utf8))
}

// Usage goes to stdout for --help and to stderr alongside an error
func printUsage(toStandardError: Bool = false) {
    let programName = URL(fileURLWithPath: CommandLine.arguments[0]).lastPathComponent
    let usage = """
    Usage: \(programName) [-a|--all] [-h|--help] [--] [path]
      -a, --all   Include hidden files (those starting with '.')
      -h, --help  Show this help message
      --          Treat the next argument as a path, even if it starts with '-'
      path        Directory to inspect (default: current directory)
    """
    if toStandardError {
        printError(usage)
    } else {
        print(usage)
    }
}

// Parse the command-line arguments, defaulting to the current directory
var directoryPath: String?
var includeHiddenFiles = false

var parsingOptions = true

for argument in CommandLine.arguments.dropFirst() {
    if parsingOptions {
        switch argument {
        case "--":
            parsingOptions = false
            continue
        case "-a", "--all":
            includeHiddenFiles = true
            continue
        case "-h", "--help":
            printUsage()
            exit(0)
        case _ where argument.hasPrefix("-"):
            printError("Unknown option: \(argument)")
            printUsage(toStandardError: true)
            exit(2)
        default:
            break
        }
    }

    guard directoryPath == nil else {
        printError("Unexpected argument: \(argument)")
        exit(2)
    }
    directoryPath = argument
}

// Tell the user when there is nothing to list, and hint at -a when the only
// files present are hidden ones
func printNoFilesMessage(atPath directoryPath: String, includeHiddenFiles: Bool) {
    let hiddenFiles = includeHiddenFiles ? [] : (try? getFileURLs(atPath: directoryPath, includeHiddenFiles: true)) ?? []
    print(hiddenFiles.isEmpty ? "No files." : "No files (use -a to include hidden files).")
}

do {
    let path = directoryPath ?? "."
    let fileURLs = try getFileURLs(atPath: path, includeHiddenFiles: includeHiddenFiles)
    if fileURLs.isEmpty {
        printNoFilesMessage(atPath: path, includeHiddenFiles: includeHiddenFiles)
    } else {
        let fileGroups = groupFilesByExtension(fileURLs)
        let sortedFileGroups = sortFilesInGroups(fileGroups)
        printFilesByExtension(sortedFileGroups)
    }
} catch {
    printError("\(error)")
    exit(1)
}

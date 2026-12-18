import Foundation

public enum FileError: Error, Equatable, CustomStringConvertible {
    case pathNotFound(String)
    case notADirectory(String)
    case readFailed(String)

    public var description: String {
        switch self {
        case let .pathNotFound(path):
            "Error: path does not exist: \(escapeTerminalText(path))"
        case let .notADirectory(path):
            "Error: not a directory: \(escapeTerminalText(path))"
        case let .readFailed(reason):
            "Error reading directory: \(escapeTerminalText(reason))"
        }
    }
}

public func getFileURLs(atPath directoryPath: String, includeHiddenFiles: Bool = false) throws -> [URL] {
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
        fileURLs = try FileManager.default.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: nil,
            options: options
        )
    } catch {
        throw FileError.readFailed(error.localizedDescription)
    }

    // Resolve symlinks so links to directories are skipped like directories
    return fileURLs.filter { fileURL in
        let resourceValues = try? fileURL.resolvingSymlinksInPath().resourceValues(forKeys: [.isDirectoryKey])
        return resourceValues?.isDirectory != true
    }
}

public func groupFilesByExtension(_ fileURLs: [URL]) -> [String: [URL]] {
    var fileGroups: [String: [URL]] = [:]
    let foldingLocale = Locale(identifier: "en_US_POSIX")

    // Use locale-independent Unicode case folding for group names.
    for fileURL in fileURLs {
        // Ignore leading dots and preserve every character after the final dot,
        // including whitespace that URL.pathExtension can discard.
        let name = fileURL.lastPathComponent.unicodeScalars.drop(while: { $0 == "." })
        let fileExtension = if let separator = name.lastIndex(of: ".") {
            String(name[name.index(after: separator)...]).folding(options: .caseInsensitive, locale: foldingLocale)
        } else {
            ""
        }
        fileGroups[fileExtension, default: []].append(fileURL)
    }

    return fileGroups
}

/// Finder-style order (case-insensitive, "file2" before "file10"), falling back
/// to a plain comparison so names that compare equal still sort deterministically
public func precedes(_ lhs: String, _ rhs: String) -> Bool {
    switch lhs.localizedStandardCompare(rhs) {
    case .orderedAscending: true
    case .orderedDescending: false
    case .orderedSame: lhs < rhs
    }
}

public func sortFilesInGroups(_ fileGroups: [String: [URL]]) -> [String: [URL]] {
    fileGroups.mapValues { $0.sorted { precedes($0.lastPathComponent, $1.lastPathComponent) } }
}

public func formatFilesByExtension(_ fileGroups: [String: [URL]]) -> String {
    // Files without an extension are listed first, then extensions alphabetically
    let sortedGroups = fileGroups.sorted { lhs, rhs in
        if lhs.key.isEmpty != rhs.key.isEmpty {
            return lhs.key.isEmpty
        }
        return precedes(lhs.key, rhs.key)
    }

    var output = ""
    for (fileExtension, files) in sortedGroups {
        output += "\(fileExtension.isEmpty ? "No Extension" : escapeTerminalText(fileExtension)):\n"
        for fileURL in files {
            output += "- \(escapeTerminalText(fileURL.lastPathComponent))\n"
        }
        output += "\n"
    }
    return output
}

/// The full text dirtidy prints for a directory: the grouped files, or a
/// message saying there is nothing to list.
public func listing(atPath directoryPath: String, includeHiddenFiles: Bool = false) throws -> String {
    let fileURLs = try getFileURLs(atPath: directoryPath, includeHiddenFiles: includeHiddenFiles)
    guard fileURLs.isEmpty else {
        return formatFilesByExtension(sortFilesInGroups(groupFilesByExtension(fileURLs)))
    }

    // Hint at -a when the only files present are hidden ones
    guard !includeHiddenFiles,
          let hiddenFiles = try? getFileURLs(atPath: directoryPath, includeHiddenFiles: true),
          !hiddenFiles.isEmpty
    else {
        return "No files.\n"
    }
    return "No files (use -a to include hidden files).\n"
}

public enum Command: Equatable {
    case help
    case list(path: String, includeHiddenFiles: Bool)
}

public enum ArgumentError: Error, Equatable, CustomStringConvertible {
    case unknownOption(String)
    case unexpectedArgument(String)

    public var description: String {
        switch self {
        case let .unknownOption(option):
            "Unknown option: \(escapeTerminalText(option))"
        case let .unexpectedArgument(argument):
            "Unexpected argument: \(escapeTerminalText(argument))"
        }
    }
}

/// Parses the arguments after the program name, defaulting to the current
/// directory. Everything after "--" is treated as a path.
public func parseArguments(_ arguments: [String]) throws(ArgumentError) -> Command {
    var directoryPath: String?
    var includeHiddenFiles = false
    var parsingOptions = true
    var showHelp = false

    for argument in arguments {
        if parsingOptions {
            switch argument {
            case "--":
                parsingOptions = false
                continue
            case "-a", "--all":
                includeHiddenFiles = true
                continue
            case "-h", "--help":
                showHelp = true
                continue
            case _ where argument.hasPrefix("-"):
                throw ArgumentError.unknownOption(argument)
            default:
                break
            }
        }

        guard directoryPath == nil else {
            throw ArgumentError.unexpectedArgument(argument)
        }
        directoryPath = argument
    }

    if showHelp {
        return .help
    }

    return .list(path: directoryPath ?? ".", includeHiddenFiles: includeHiddenFiles)
}

public func usage(programName: String) -> String {
    """
    Usage: \(escapeTerminalText(programName)) [-a|--all] [-h|--help] [--] [path]
      -a, --all   Include dotfiles and files marked hidden on macOS
      -h, --help  Show this help message
      --          Treat the next argument as a path, even if it starts with '-'
      path        Directory to inspect (default: current directory)
    """
}

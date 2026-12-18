import DirtidyCore
import Foundation

func printError(_ message: String) {
    FileHandle.standardError.write(Data("\(message)\n".utf8))
}

let programName = URL(fileURLWithPath: CommandLine.arguments[0]).lastPathComponent

let command: Command
do {
    command = try parseArguments(Array(CommandLine.arguments.dropFirst()))
} catch {
    printError(error.description)
    // Usage goes to stderr alongside an unknown-option error
    if case .unknownOption = error {
        printError(usage(programName: programName))
    }
    exit(2)
}

switch command {
case .help:
    print(usage(programName: programName))
case let .list(path, includeHiddenFiles):
    do {
        print(try listing(atPath: path, includeHiddenFiles: includeHiddenFiles), terminator: "")
    } catch {
        printError("\(error)")
        exit(1)
    }
}

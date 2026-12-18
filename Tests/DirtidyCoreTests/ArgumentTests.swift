import DirtidyCore
import Testing

struct ArgumentTests {
    @Test func defaultsToCurrentDirectory() throws {
        #expect(try parseArguments([]) == .list(path: ".", includeHiddenFiles: false))
    }

    @Test func acceptsAPath() throws {
        #expect(try parseArguments(["some/dir"]) == .list(path: "some/dir", includeHiddenFiles: false))
    }

    @Test(arguments: ["-a", "--all"])
    func includesHiddenFiles(flag: String) throws {
        #expect(try parseArguments([flag]) == .list(path: ".", includeHiddenFiles: true))
        #expect(try parseArguments(["dir", flag]) == .list(path: "dir", includeHiddenFiles: true))
    }

    @Test(arguments: ["-h", "--help"])
    func showsHelp(flag: String) throws {
        #expect(try parseArguments([flag]) == .help)
        #expect(try parseArguments(["-a", flag, "dir"]) == .help)
        #expect(try parseArguments(["dir", flag, "--all"]) == .help)
        #expect(try parseArguments([flag, "--", "-weird"]) == .help)
        #expect(try parseArguments(["--", flag]) == .list(path: flag, includeHiddenFiles: false))
    }

    @Test(arguments: ["-h", "--help"])
    func helpRejectsUnknownOptions(flag: String) {
        #expect(throws: ArgumentError.unknownOption("--bogus")) {
            try parseArguments([flag, "--bogus"])
        }
        #expect(throws: ArgumentError.unknownOption("--bogus")) {
            try parseArguments(["--bogus", flag])
        }
    }

    @Test(arguments: ["-h", "--help"])
    func helpRejectsExtraPaths(flag: String) {
        #expect(throws: ArgumentError.unexpectedArgument("two")) {
            try parseArguments(["one", flag, "two"])
        }
        #expect(throws: ArgumentError.unexpectedArgument("two")) {
            try parseArguments(["one", "two", flag])
        }
        #expect(throws: ArgumentError.unexpectedArgument("two")) {
            try parseArguments([flag, "--", "one", "two"])
        }
    }

    @Test func doubleDashEndsOptions() throws {
        #expect(try parseArguments(["--", "-weird"]) == .list(path: "-weird", includeHiddenFiles: false))
        #expect(try parseArguments(["-a", "--", "-weird"]) == .list(path: "-weird", includeHiddenFiles: true))
        #expect(try parseArguments(["--", "-a"]) == .list(path: "-a", includeHiddenFiles: false))
        #expect(try parseArguments(["--", "--"]) == .list(path: "--", includeHiddenFiles: false))
    }

    @Test func rejectsUnknownOptions() {
        #expect(throws: ArgumentError.unknownOption("--bogus")) {
            try parseArguments(["--bogus"])
        }
        #expect(throws: ArgumentError.unknownOption("-weird")) {
            try parseArguments(["-weird"])
        }
    }

    @Test func rejectsASecondPath() {
        #expect(throws: ArgumentError.unexpectedArgument("two")) {
            try parseArguments(["one", "two"])
        }
        #expect(throws: ArgumentError.unexpectedArgument("two")) {
            try parseArguments(["--", "one", "two"])
        }
    }

    @Test func usageNamesTheProgram() {
        #expect(usage(programName: "dirtidy").hasPrefix("Usage: dirtidy [-a|--all] [-h|--help] [--] [path]"))
    }

    @Test func argumentErrorsEscapeTerminalControlCharacters() {
        #expect(ArgumentError.unknownOption("--bad\n\u{1B}[2J").description == #"Unknown option: --bad\n\u{1B}[2J"#)
        #expect(ArgumentError.unexpectedArgument("extra\t").description == #"Unexpected argument: extra\t"#)
    }

    @Test func usageEscapesTerminalControlCharactersInProgramName() {
        #expect(usage(programName: "dirtidy\n\u{1B}[2J").hasPrefix(#"Usage: dirtidy\n\u{1B}[2J "#))
    }
}

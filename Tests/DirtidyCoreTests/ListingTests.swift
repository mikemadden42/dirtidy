import DirtidyCore
import Foundation
import Testing

/// A temporary directory with the given files, removed when the test ends.
/// Names are chosen so they never differ only by case, because the default
/// macOS file system is case-insensitive.
final class Fixture {
    let url: URL
    var path: String { url.path }

    init(files: [String] = [], directories: [String] = []) throws {
        url = FileManager.default.temporaryDirectory
            .appendingPathComponent("dirtidy-tests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        for directory in directories {
            try FileManager.default.createDirectory(
                at: url.appendingPathComponent(directory),
                withIntermediateDirectories: true
            )
        }
        for file in files {
            try Data().write(to: url.appendingPathComponent(file))
        }
    }

    func symlink(_ name: String, to destination: String) throws {
        try FileManager.default.createSymbolicLink(
            atPath: url.appendingPathComponent(name).path,
            withDestinationPath: destination
        )
    }

    deinit {
        try? FileManager.default.removeItem(at: url)
    }
}

struct ListingTests {
    @Test func groupsByExtensionWithNoExtensionFirst() throws {
        let fixture = try Fixture(files: ["README.md", "LICENSE", "main.swift", "Makefile", "notes.md"])
        #expect(try listing(atPath: fixture.path) == """
        No Extension:
        - LICENSE
        - Makefile

        md:
        - notes.md
        - README.md

        swift:
        - main.swift


        """)
    }

    @Test func extensionsDifferingOnlyInCaseShareAGroup() throws {
        let fixture = try Fixture(files: ["photo.JPG", "other.jpg", "notes.TXT"])
        #expect(try listing(atPath: fixture.path) == """
        jpg:
        - other.jpg
        - photo.JPG

        txt:
        - notes.TXT


        """)
    }

    @Test func outputIsTheSameOnEveryRun() throws {
        let fixture = try Fixture(files: ["a.JPG", "b.jpg", "c.TXT", "d.txt", "e.Md", "f.mD", "g"])
        let first = try listing(atPath: fixture.path)
        for _ in 0 ..< 20 {
            #expect(try listing(atPath: fixture.path) == first)
        }
    }

    @Test func filesSortIgnoringCaseWithNumbersInOrder() throws {
        let fixture = try Fixture(files: ["Zeta.txt", "file10.txt", "alpha.txt", "file2.txt"])
        #expect(try listing(atPath: fixture.path) == """
        txt:
        - alpha.txt
        - file2.txt
        - file10.txt
        - Zeta.txt


        """)
    }

    @Test func hiddenFilesAreSkippedUnlessIncluded() throws {
        let fixture = try Fixture(files: [".gitignore", ".env.local", "visible.txt"])
        #expect(try listing(atPath: fixture.path) == "txt:\n- visible.txt\n\n")
        #expect(try listing(atPath: fixture.path, includeHiddenFiles: true) == """
        No Extension:
        - .gitignore

        local:
        - .env.local

        txt:
        - visible.txt


        """)
    }

    @Test func nameEndingInADotHasNoExtension() throws {
        let fixture = try Fixture(files: ["notes."])
        #expect(try listing(atPath: fixture.path) == "No Extension:\n- notes.\n\n")
    }

    @Test func directoriesAndLinksToThemAreSkipped() throws {
        let fixture = try Fixture(files: ["file.txt"], directories: ["subdir"])
        try fixture.symlink("link-to-dir", to: "subdir")
        try fixture.symlink("link-to-file", to: "file.txt")
        try fixture.symlink("broken-link", to: "missing")
        #expect(try listing(atPath: fixture.path) == """
        No Extension:
        - broken-link
        - link-to-file

        txt:
        - file.txt


        """)
    }

    @Test func emptyDirectorySaysNoFiles() throws {
        let fixture = try Fixture()
        #expect(try listing(atPath: fixture.path) == "No files.\n")
        #expect(try listing(atPath: fixture.path, includeHiddenFiles: true) == "No files.\n")
    }

    @Test func directoryWithOnlySubdirectoriesSaysNoFiles() throws {
        let fixture = try Fixture(directories: ["one", ".hidden-dir"])
        #expect(try listing(atPath: fixture.path) == "No files.\n")
    }

    @Test func directoryWithOnlyHiddenFilesHintsAtAll() throws {
        let fixture = try Fixture(files: [".env"])
        #expect(try listing(atPath: fixture.path) == "No files (use -a to include hidden files).\n")
        #expect(try listing(atPath: fixture.path, includeHiddenFiles: true) == "No Extension:\n- .env\n\n")
    }

    @Test func missingPathThrows() throws {
        let fixture = try Fixture()
        let missing = fixture.url.appendingPathComponent("missing").path
        #expect(throws: FileError.pathNotFound(missing)) {
            try listing(atPath: missing)
        }
    }

    @Test func fileInsteadOfDirectoryThrows() throws {
        let fixture = try Fixture(files: ["file.txt"])
        let file = fixture.url.appendingPathComponent("file.txt").path
        #expect(throws: FileError.notADirectory(file)) {
            try listing(atPath: file)
        }
    }
}

import Foundation
import Testing
@testable import StacklingKit

@Suite struct LargeFileNoticeTests {
    @MainActor @Test func launchAsksToShowALargeFile() throws {
        Outside.makeInert()
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let nested = root.appendingPathComponent("Screen Recordings", isDirectory: true)
        try FileManager.default.createDirectory(at: nested, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let huge = nested.appendingPathComponent("wezterm-session.mov")
        FileManager.default.createFile(atPath: huge.path, contents: nil)
        let handle = try FileHandle(forWritingTo: huge)
        try handle.truncate(atOffset: UInt64(LargeFileNotice.byteLimit + 1))
        try handle.close()
        LargeFileNotice.present(LargeFileNotice.find(in: root), in: root)
        #expect(Outside.blocked.contains("large-file-notice"))
    }

    @Test func aFileOverOneGigabyteInAFolderIsListedAndASmallFileIsNot() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let nested = root.appendingPathComponent("Screen Recordings", isDirectory: true)
        try FileManager.default.createDirectory(at: nested, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let huge = nested.appendingPathComponent("wezterm-session.mov")
        FileManager.default.createFile(atPath: huge.path, contents: nil)
        let handle = try FileHandle(forWritingTo: huge)
        try handle.truncate(atOffset: UInt64(LargeFileNotice.byteLimit + 1))
        try handle.close()

        let small = root.appendingPathComponent("Screenshot small.png")
        FileManager.default.createFile(atPath: small.path, contents: Data("png".utf8))
        let exact = nested.appendingPathComponent("exactly-one-gigabyte.mov")
        FileManager.default.createFile(atPath: exact.path, contents: nil)
        let exactHandle = try FileHandle(forWritingTo: exact)
        try exactHandle.truncate(atOffset: UInt64(LargeFileNotice.byteLimit))
        try exactHandle.close()

        let found = LargeFileNotice.find(in: root)
        #expect(found.map(\.url.lastPathComponent) == ["wezterm-session.mov"])
        #expect(found.first?.bytes == LargeFileNotice.byteLimit + 1)
        #expect(LargeFileNotice.place(of: huge, in: root) == "Screen Recordings")
        #expect(LargeFileNotice.place(of: small, in: root) == "the top of the library")
        let line = LargeFileNotice.lines(for: found, in: root).first
        #expect(line?.contains("wezterm-session.mov") == true)
        #expect(line?.contains("Screen Recordings") == true)
        #expect(line?.contains("GB") == true)
    }

    @Test func aFileOverOneGigabyteStartsUntickedAndShowsItsSize() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let huge = root.appendingPathComponent("Screen Recording huge.mov")
        FileManager.default.createFile(atPath: huge.path, contents: nil)
        let handle = try FileHandle(forWritingTo: huge)
        try handle.truncate(atOffset: UInt64(LargeFileNotice.byteLimit + 1))
        try handle.close()
        let small = root.appendingPathComponent("Screenshot small.png")
        FileManager.default.createFile(atPath: small.path, contents: Data("png".utf8))

        let suggestions = [
            ClaudeCode.Suggestion(file: huge.lastPathComponent, name: "long-session", folder: "Recordings", reason: "A long recording"),
            ClaudeCode.Suggestion(file: small.lastPathComponent, name: "checkout", folder: "Bugs", reason: "A cart error"),
        ]
        let entries = GroomPlan.entries(for: [huge, small], suggestions: suggestions, in: root)
        let big = try #require(entries.first { $0.file == huge })
        let little = try #require(entries.first { $0.file == small })
        #expect(big.include == false, "a file over 1 GB starts unticked")
        #expect(big.size?.contains("GB") == true)
        #expect(little.include == true)
        #expect(little.size != nil)
    }
}

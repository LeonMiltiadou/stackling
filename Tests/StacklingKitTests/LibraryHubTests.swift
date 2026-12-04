import AppKit
import Foundation
import Testing
@testable import StacklingKit

@MainActor
@Suite struct LibraryHubTests {
    private let now = Date()
    private func item(_ name: String, _ kind: LibraryIndex.Item.Kind = .still, folder: String? = nil, daysAgo: Double = 0) -> LibraryIndex.Item {
        LibraryIndex.Item(url: URL(fileURLWithPath: "/L/\(folder.map { $0 + "/" } ?? "")\(name)"), kind: kind,
                          created: now.addingTimeInterval(-daysAgo * 86_400), folder: folder)
    }

    /// Approved cut: the tray lists every shot under the root, newest first, including shots already in folders.
    @Test func recentTrayIncludesFolderShotsNewestFirst() {
        let older = item("inbox.png", daysAgo: 2)
        let newer = item("filed.png", folder: "Bugs", daysAgo: 0)
        LibraryIndex.shared.show([older, newer])
        #expect(LibraryIndex.shared.items.map(\.url.lastPathComponent) == ["filed.png", "inbox.png"])
        #expect(LibraryIndex.shared.items.contains { $0.folder == "Bugs" })
    }

    @Test func kindsComeFromTheFileType() {
        #expect(LibraryIndex.kind(of: URL(fileURLWithPath: "/x.gif")) == .gif)
        #expect(LibraryIndex.kind(of: URL(fileURLWithPath: "/x.MOV")) == .video)
        #expect(LibraryIndex.kind(of: URL(fileURLWithPath: "/x.heic")) == .still)
        #expect(LibraryIndex.kind(of: URL(fileURLWithPath: "/x.txt")) == nil)
    }

    /// Approved cut: a new shot stays loose in the inbox even when a topic folder already exists.
    @Test func aNewShotStaysInTheInbox() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let bugs = root.appendingPathComponent("Bugs", isDirectory: true)
        try FileManager.default.createDirectory(at: bugs, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let shot = root.appendingPathComponent("Screenshot.png")
        try Data([0x89, 0x50, 0x4e, 0x47]).write(to: shot)
        let log = root.appendingPathComponent("activity.jsonl")
        ActivityLog.testURL = log
        defer { ActivityLog.testURL = nil }
        let store = ShotStore()
        if AppSettings.copyOnCapture {
            _ = store.add(shot)
        } else {
            store.addCapture(shot)
        }
        #expect(FileManager.default.fileExists(atPath: shot.path))
        #expect(try FileManager.default.contentsOfDirectory(atPath: bugs.path).isEmpty)
        #expect(store.shots.first?.url == shot)
    }

    @Test func folderPathsAreRelativeToTheLibrary() {
        let root = URL(fileURLWithPath: "/L")
        #expect(LibraryIndex.folderPath(of: URL(fileURLWithPath: "/L/a.png"), in: root) == nil)
        #expect(LibraryIndex.folderPath(of: URL(fileURLWithPath: "/L/Bugs/a.png"), in: root) == "Bugs")
    }
}

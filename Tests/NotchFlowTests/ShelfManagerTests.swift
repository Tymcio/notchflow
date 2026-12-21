import AppKit
import XCTest
@testable import NotchFlow

@MainActor
final class ShelfManagerTests: XCTestCase {
    private var tempDirectory: URL!

    override func setUp() async throws {
        tempDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("NotchFlowShelfTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDirectory, withIntermediateDirectories: true)
    }

    override func tearDown() async throws {
        if let tempDirectory {
            try? FileManager.default.removeItem(at: tempDirectory)
        }
    }

    func testPinURLResolvesToOriginalFile() {
        let source = tempDirectory.appendingPathComponent("document.txt")
        try? "hello".write(to: source, atomically: true, encoding: .utf8)

        let manager = ShelfManager(directory: tempDirectory)
        let item = manager.pinURL(source, isPremium: true)
        XCTAssertNotNil(item)

        let resolved = manager.resolvePinnedURL(for: item!)
        XCTAssertEqual(
            resolved?.standardizedFileURL.path,
            source.standardizedFileURL.path
        )
        XCTAssertTrue(FileManager.default.fileExists(atPath: source.path))
    }

    func testPinDroppedItemKeepsFileOnDisk() throws {
        let sourceDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("NotchFlowShelfSource-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: sourceDirectory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: sourceDirectory) }

        let source = sourceDirectory.appendingPathComponent("drop-me.txt")
        try "drop".write(to: source, atomically: true, encoding: .utf8)

        let manager = ShelfManager(directory: tempDirectory)
        try manager.ingestDroppedFileForTesting(source, isPremium: true)

        let dropped = try XCTUnwrap(manager.droppedItems.first)
        XCTAssertTrue(FileManager.default.fileExists(atPath: dropped.url.path))

        manager.pinDroppedItem(dropped, isPremium: true)

        let pinned = try XCTUnwrap(manager.pinnedItems.first)
        XCTAssertTrue(manager.droppedItems.isEmpty)

        let pinnedPath = pinned.originalPath ?? pinned.resolvedURL.path
        XCTAssertTrue(FileManager.default.fileExists(atPath: pinnedPath))
    }

    // A second drop with the same file name used to delete the first drop's file in the shelf
    // folder. When the original was already gone, that was the last copy.
    func testDroppingASecondFileWithTheSameNameKeepsTheFirst() throws {
        let first = try makeSourceFile(named: "report.txt", contents: "first", in: "A")
        let second = try makeSourceFile(named: "report.txt", contents: "second", in: "B")

        let manager = ShelfManager(directory: tempDirectory)
        try manager.ingestDroppedFileForTesting(first, isPremium: true)
        try FileManager.default.removeItem(at: first)
        try manager.ingestDroppedFileForTesting(second, isPremium: true)

        XCTAssertEqual(manager.droppedItems.count, 2)
        let contents = try manager.droppedItems.map { try String(contentsOf: $0.url, encoding: .utf8) }
        XCTAssertEqual(Set(contents), ["first", "second"])
        XCTAssertEqual(Set(manager.droppedItems.map(\.displayName)), ["report.txt"])
        XCTAssertEqual(Set(manager.droppedItems.map { $0.url.lastPathComponent }), ["report.txt"])
    }

    func testRemovingOneOfTwoSameNamedDropsKeepsTheOther() throws {
        let first = try makeSourceFile(named: "report.txt", contents: "first", in: "A")
        let second = try makeSourceFile(named: "report.txt", contents: "second", in: "B")

        let manager = ShelfManager(directory: tempDirectory)
        try manager.ingestDroppedFileForTesting(first, isPremium: true)
        try manager.ingestDroppedFileForTesting(second, isPremium: true)
        try FileManager.default.removeItem(at: first)
        try FileManager.default.removeItem(at: second)

        let newest = try XCTUnwrap(manager.droppedItems.first)
        let older = try XCTUnwrap(manager.droppedItems.last)
        manager.remove(newest)

        XCTAssertEqual(try String(contentsOf: older.url, encoding: .utf8), "first")
        XCTAssertFalse(FileManager.default.fileExists(atPath: newest.url.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: newest.url.deletingLastPathComponent().path))

        let reloaded = ShelfManager(directory: tempDirectory)
        XCTAssertEqual(reloaded.droppedItems.map(\.url.path), [older.url.path])
    }

    func testDroppingAShelfFileOntoTheShelfAgainKeepsIt() throws {
        let source = try makeSourceFile(named: "only-copy.txt", contents: "keep me", in: "A")

        let manager = ShelfManager(directory: tempDirectory)
        try manager.ingestDroppedFileForTesting(source, isPremium: true)
        try FileManager.default.removeItem(at: source)
        let shelfCopy = try XCTUnwrap(manager.droppedItems.first).url

        try manager.ingestDroppedFileForTesting(shelfCopy, isPremium: true)

        XCTAssertEqual(manager.droppedItems.count, 2)
        for item in manager.droppedItems {
            XCTAssertEqual(try String(contentsOf: item.url, encoding: .utf8), "keep me")
        }
    }

    private func makeSourceFile(named name: String, contents: String, in folder: String) throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("NotchFlowShelfSource-\(UUID().uuidString)", isDirectory: true)
            .appendingPathComponent(folder, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory.deletingLastPathComponent()) }
        let url = directory.appendingPathComponent(name)
        try contents.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    func testPersistedPinnedItemsReload() {
        let source = tempDirectory.appendingPathComponent("persist.txt")
        try? "persist".write(to: source, atomically: true, encoding: .utf8)

        let manager = ShelfManager(directory: tempDirectory)
        XCTAssertNotNil(manager.pinURL(source, isPremium: true))

        let reloaded = ShelfManager(directory: tempDirectory)
        XCTAssertEqual(reloaded.pinnedItems.count, 1)
        XCTAssertEqual(reloaded.pinnedItems.first?.displayName, "persist.txt")
    }

    func testRemovePinnedItemDeletesBookmark() {
        let source = tempDirectory.appendingPathComponent("remove-me.txt")
        try? "remove".write(to: source, atomically: true, encoding: .utf8)

        let manager = ShelfManager(directory: tempDirectory)
        let item = manager.pinURL(source, isPremium: true)
        XCTAssertNotNil(item)

        let bookmarkPath = item!.url.path
        manager.remove(item!)

        XCTAssertTrue(manager.pinnedItems.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: bookmarkPath))
        XCTAssertTrue(FileManager.default.fileExists(atPath: source.path))
    }
}

@MainActor
final class NotchFlowLimitsTests: XCTestCase {
    func testFreePremiumLimitsMatchDocumentation() {
        XCTAssertEqual(NotchFlowConstants.freeNotesLimit, 5)
        XCTAssertEqual(NotchFlowConstants.freeClipboardLimit, 5)
        XCTAssertEqual(NotchFlowConstants.premiumClipboardLimit, 50)
        XCTAssertEqual(NotchFlowConstants.freePinnedShelfLimit, 3)
        XCTAssertEqual(NotchFlowConstants.premiumPinnedShelfLimit, 20)
        XCTAssertEqual(NotchFlowConstants.freeDroppedShelfLimit, 1)
        XCTAssertEqual(NotchFlowConstants.premiumDroppedShelfLimit, 12)
    }

    func testClipboardVisibleEntriesRespectPremiumLimit() {
        let manager = ClipboardManager()
        let entries = (0..<60).map { index in
            ClipboardEntry(kind: .text, value: "entry-\(index)", createdAt: .now)
        }
        manager.setEntriesForTesting(entries)

        let freeVisible = manager.visibleEntries(isPremium: false)
        XCTAssertEqual(freeVisible.count, NotchFlowConstants.freeClipboardLimit)

        let premiumVisible = manager.visibleEntries(isPremium: true)
        XCTAssertEqual(premiumVisible.count, NotchFlowConstants.premiumClipboardLimit)
    }
}

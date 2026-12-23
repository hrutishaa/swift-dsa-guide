import XCTest
@testable import DSA

final class TrieTests: XCTestCase {
    func testEmptyTrie() {
        let trie = Trie()
        XCTAssertTrue(trie.isEmpty)
        XCTAssertEqual(trie.count, 0)
        XCTAssertFalse(trie.contains("swift"))
        XCTAssertFalse(trie.hasPrefix("s"))
        XCTAssertFalse(trie.hasPrefix(""))
        XCTAssertEqual(trie.words(withPrefix: ""), [])
    }

    func testInsertContainsAndCount() {
        var trie = Trie()
        trie.insert("cat")
        trie.insert("car")
        trie.insert("dog")
        XCTAssertEqual(trie.count, 3)
        XCTAssertTrue(trie.contains("cat"))
        XCTAssertTrue(trie.contains("car"))
        XCTAssertTrue(trie.contains("dog"))
        XCTAssertFalse(trie.contains("ca"))
        XCTAssertFalse(trie.contains("cats"))
        XCTAssertFalse(trie.contains(""))
    }

    func testDuplicateInsertDoesNotIncreaseCount() {
        var trie = Trie(["swift", "swift"])
        XCTAssertEqual(trie.count, 1)
        trie.insert("swift")
        XCTAssertEqual(trie.count, 1)
        XCTAssertTrue(trie.contains("swift"))
    }

    func testPrefixSearch() {
        let trie = Trie(["cat", "car", "card", "dog", "dove"])
        XCTAssertTrue(trie.hasPrefix("ca"))
        XCTAssertTrue(trie.hasPrefix("car"))
        XCTAssertTrue(trie.hasPrefix("d"))
        XCTAssertTrue(trie.hasPrefix(""))
        XCTAssertFalse(trie.hasPrefix("z"))
        XCTAssertFalse(trie.hasPrefix("cattle"))
        XCTAssertTrue(trie.hasPrefix("cat"))
        XCTAssertFalse(trie.contains("ca"))
    }

    func testWordsWithPrefixAreSorted() {
        let trie = Trie(["card", "car", "cat", "dog", "care", "apple"])
        XCTAssertEqual(trie.words(withPrefix: "car"), ["car", "card", "care"])
        XCTAssertEqual(trie.words(withPrefix: "ca"), ["car", "card", "care", "cat"])
        XCTAssertEqual(trie.words(withPrefix: "d"), ["dog"])
        XCTAssertEqual(trie.words(withPrefix: "z"), [])
        XCTAssertEqual(
            trie.words(withPrefix: ""),
            ["apple", "car", "card", "care", "cat", "dog"]
        )
    }

    func testRemoveWordAndPruneUnusedNodes() {
        var trie = Trie(["car", "card", "cat"])
        XCTAssertTrue(trie.remove("card"))
        XCTAssertFalse(trie.contains("card"))
        XCTAssertTrue(trie.contains("car"))
        XCTAssertTrue(trie.contains("cat"))
        XCTAssertEqual(trie.words(withPrefix: "car"), ["car"])
        XCTAssertEqual(trie.count, 2)

        XCTAssertTrue(trie.remove("car"))
        XCTAssertFalse(trie.hasPrefix("car"))
        XCTAssertTrue(trie.hasPrefix("ca"))
        XCTAssertEqual(trie.words(withPrefix: "ca"), ["cat"])

        XCTAssertTrue(trie.remove("cat"))
        XCTAssertTrue(trie.isEmpty)
        XCTAssertFalse(trie.hasPrefix("c"))
        XCTAssertEqual(trie.words(withPrefix: ""), [])
    }

    func testRemoveMissingWordIsNoOp() {
        var trie = Trie(["swift"])
        XCTAssertFalse(trie.remove("swiftui"))
        XCTAssertFalse(trie.remove("swif"))
        XCTAssertEqual(trie.count, 1)
        XCTAssertTrue(trie.contains("swift"))
    }

    func testRemovingPrefixWordKeepsLongerWord() {
        var trie = Trie(["app", "apple"])
        XCTAssertTrue(trie.remove("app"))
        XCTAssertFalse(trie.contains("app"))
        XCTAssertTrue(trie.contains("apple"))
        XCTAssertTrue(trie.hasPrefix("app"))
        XCTAssertEqual(trie.words(withPrefix: "app"), ["apple"])
    }

    func testValueSemanticsCopyIsolation() {
        let original = Trie(["cat", "car", "dog"])
        var copy = original
        copy.insert("dove")
        copy.remove("cat")
        XCTAssertEqual(original.count, 3)
        XCTAssertTrue(original.contains("cat"))
        XCTAssertFalse(original.contains("dove"))
        XCTAssertEqual(original.words(withPrefix: ""), ["car", "cat", "dog"])
        XCTAssertEqual(copy.count, 3)
        XCTAssertFalse(copy.contains("cat"))
        XCTAssertTrue(copy.contains("dove"))
        XCTAssertEqual(copy.words(withPrefix: "do"), ["dog", "dove"])
    }

    func testEmptyStringWord() {
        var trie = Trie()
        trie.insert("")
        XCTAssertEqual(trie.count, 1)
        XCTAssertTrue(trie.contains(""))
        XCTAssertTrue(trie.hasPrefix(""))
        XCTAssertEqual(trie.words(withPrefix: ""), [""])
        XCTAssertTrue(trie.remove(""))
        XCTAssertTrue(trie.isEmpty)
        XCTAssertFalse(trie.contains(""))
    }
}

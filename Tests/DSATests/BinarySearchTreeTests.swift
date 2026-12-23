import XCTest
@testable import DSA

final class BinarySearchTreeTests: XCTestCase {
    func testEmptyTree() {
        let tree = BinarySearchTree<Int>()
        XCTAssertTrue(tree.isEmpty)
        XCTAssertEqual(tree.count, 0)
        XCTAssertEqual(tree.height, -1)
        XCTAssertNil(tree.min)
        XCTAssertNil(tree.max)
        XCTAssertFalse(tree.contains(1))
        XCTAssertEqual(tree.inOrder(), [])
        XCTAssertEqual(tree.preOrder(), [])
        XCTAssertEqual(tree.postOrder(), [])
        XCTAssertEqual(tree.levelOrder(), [])
        XCTAssertTrue(tree.isValidBST)
    }

    func testSingleNode() {
        var tree = BinarySearchTree<Int>()
        tree.insert(42)
        XCTAssertFalse(tree.isEmpty)
        XCTAssertEqual(tree.count, 1)
        XCTAssertEqual(tree.height, 0)
        XCTAssertEqual(tree.min, 42)
        XCTAssertEqual(tree.max, 42)
        XCTAssertTrue(tree.contains(42))
        XCTAssertEqual(tree.inOrder(), [42])
        XCTAssertTrue(tree.isValidBST)
    }

    func testBalancedInsertSearchMinMaxAndHeight() {
        let tree = BinarySearchTree([8, 3, 10, 1, 6, 14, 4, 7, 13])
        XCTAssertEqual(tree.count, 9)
        XCTAssertEqual(tree.height, 3)
        XCTAssertEqual(tree.min, 1)
        XCTAssertEqual(tree.max, 14)
        XCTAssertTrue(tree.contains(6))
        XCTAssertTrue(tree.contains(13))
        XCTAssertFalse(tree.contains(2))
        XCTAssertFalse(tree.contains(99))
        XCTAssertTrue(tree.isValidBST)
    }

    func testSkewedTreeDegradesToLinearHeight() {
        let ascending = BinarySearchTree(1...5)
        XCTAssertEqual(ascending.height, 4)
        XCTAssertEqual(ascending.inOrder(), [1, 2, 3, 4, 5])
        XCTAssertEqual(ascending.preOrder(), [1, 2, 3, 4, 5])
        XCTAssertEqual(ascending.postOrder(), [5, 4, 3, 2, 1])
        XCTAssertTrue(ascending.isValidBST)

        let descending = BinarySearchTree([5, 4, 3, 2, 1])
        XCTAssertEqual(descending.height, 4)
        XCTAssertEqual(descending.inOrder(), [1, 2, 3, 4, 5])
        XCTAssertEqual(descending.preOrder(), [5, 4, 3, 2, 1])
        XCTAssertTrue(descending.isValidBST)
    }

    func testDuplicateInsertsAreIgnored() {
        var tree = BinarySearchTree<Int>()
        tree.insert(5)
        tree.insert(5)
        tree.insert(3)
        tree.insert(3)
        XCTAssertEqual(tree.count, 2)
        XCTAssertEqual(tree.inOrder(), [3, 5])
        XCTAssertTrue(tree.isValidBST)
    }

    func testRemoveLeaf() {
        var tree = BinarySearchTree([8, 3, 10, 1, 6])
        XCTAssertTrue(tree.remove(1))
        XCTAssertFalse(tree.contains(1))
        XCTAssertEqual(tree.count, 4)
        XCTAssertEqual(tree.inOrder(), [3, 6, 8, 10])
        XCTAssertTrue(tree.isValidBST)
    }

    func testRemoveNodeWithSingleChild() {
        var tree = BinarySearchTree([8, 3, 10, 6])
        XCTAssertTrue(tree.remove(3))
        XCTAssertEqual(tree.inOrder(), [6, 8, 10])
        XCTAssertEqual(tree.preOrder(), [8, 6, 10])
        XCTAssertTrue(tree.contains(6))
        XCTAssertTrue(tree.isValidBST)
    }

    func testRemoveNodeWithTwoChildren() {
        var tree = BinarySearchTree([8, 3, 10, 1, 6, 14, 4, 7, 13])
        XCTAssertTrue(tree.remove(3))
        XCTAssertFalse(tree.contains(3))
        XCTAssertEqual(tree.inOrder(), [1, 4, 6, 7, 8, 10, 13, 14])
        XCTAssertTrue(tree.contains(4))
        XCTAssertTrue(tree.contains(1))
        XCTAssertTrue(tree.isValidBST)
    }

    func testRemoveRootWithTwoChildren() {
        var tree = BinarySearchTree([8, 3, 10, 1, 6, 14])
        XCTAssertTrue(tree.remove(8))
        XCTAssertFalse(tree.contains(8))
        XCTAssertEqual(tree.min, 1)
        XCTAssertEqual(tree.max, 14)
        XCTAssertEqual(tree.inOrder(), [1, 3, 6, 10, 14])
        XCTAssertEqual(tree.count, 5)
        XCTAssertTrue(tree.isValidBST)
    }

    func testRemoveRootUntilEmpty() {
        var tree = BinarySearchTree([2, 1, 3])
        XCTAssertTrue(tree.remove(2))
        XCTAssertTrue(tree.remove(1))
        XCTAssertTrue(tree.remove(3))
        XCTAssertTrue(tree.isEmpty)
        XCTAssertEqual(tree.height, -1)
        XCTAssertFalse(tree.remove(3))
        XCTAssertTrue(tree.isValidBST)
    }

    func testRemoveMissingValueIsNoOp() {
        var tree = BinarySearchTree([4, 2, 6])
        XCTAssertFalse(tree.remove(99))
        XCTAssertEqual(tree.count, 3)
        XCTAssertEqual(tree.inOrder(), [2, 4, 6])
    }

    func testTraversalsOnBalancedTree() {
        let tree = BinarySearchTree([4, 2, 6, 1, 3, 5, 7])
        XCTAssertEqual(tree.inOrder(), [1, 2, 3, 4, 5, 6, 7])
        XCTAssertEqual(tree.preOrder(), [4, 2, 1, 3, 6, 5, 7])
        XCTAssertEqual(tree.postOrder(), [1, 3, 2, 5, 7, 6, 4])
        XCTAssertEqual(tree.levelOrder(), [4, 2, 6, 1, 3, 5, 7])
    }

    func testValueSemanticsCopyIsolation() {
        let original = BinarySearchTree([5, 2, 8, 1])
        var copy = original
        copy.insert(9)
        copy.remove(2)
        XCTAssertEqual(original.inOrder(), [1, 2, 5, 8])
        XCTAssertEqual(original.count, 4)
        XCTAssertTrue(original.contains(2))
        XCTAssertEqual(copy.inOrder(), [1, 5, 8, 9])
        XCTAssertFalse(copy.contains(2))
        XCTAssertTrue(original.isValidBST)
        XCTAssertTrue(copy.isValidBST)
    }

    func testDeepSkewedTreeWalksWithoutRecursion() {
        let tree = BinarySearchTree(1...2_000)
        XCTAssertEqual(tree.count, 2_000)
        XCTAssertEqual(tree.height, 1_999)
        XCTAssertEqual(tree.inOrder().count, 2_000)
        XCTAssertEqual(tree.preOrder().first, 1)
        XCTAssertEqual(tree.postOrder().last, 1)
        XCTAssertTrue(tree.isValidBST)
        var copy = tree
        copy.insert(2_001)
        XCTAssertEqual(tree.count, 2_000)
        XCTAssertTrue(copy.remove(1))
        XCTAssertEqual(copy.min, 2)
        XCTAssertTrue(copy.isValidBST)
        XCTAssertTrue(tree.contains(1))
    }

    func testWorksWithStrings() {
        var tree = BinarySearchTree(["swift", "apple", "tree"])
        XCTAssertEqual(tree.inOrder(), ["apple", "swift", "tree"])
        XCTAssertEqual(tree.min, "apple")
        XCTAssertEqual(tree.max, "tree")
        tree.remove("swift")
        XCTAssertEqual(tree.inOrder(), ["apple", "tree"])
        XCTAssertTrue(tree.isValidBST)
    }
}

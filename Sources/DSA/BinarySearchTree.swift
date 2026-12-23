/// A binary search tree with copy-on-write value semantics (Chapter 9).
///
/// Every left descendant is strictly smaller than its ancestor, and every
/// right descendant is strictly larger. Duplicate inserts are ignored, so
/// the tree behaves like a sorted set. Search, insert, and delete are
/// O(h) where `h` is the height; a balanced tree keeps `h` near log n,
/// while a skewed tree degrades to O(n).
public struct BinarySearchTree<Element: Comparable> {
    final class Node {
        var value: Element
        var left: Node?
        var right: Node?

        init(_ value: Element, left: Node? = nil, right: Node? = nil) {
            self.value = value
            self.left = left
            self.right = right
        }
    }

    private var root: Node?
    public private(set) var count = 0

    public init() {}

    public init<S: Sequence>(_ values: S) where S.Element == Element {
        for value in values { insert(value) }
    }

    public var isEmpty: Bool { root == nil }

    /// Edges on the longest path from the root to a leaf.
    /// An empty tree has height -1; a single node has height 0.
    public var height: Int { height(of: root) }

    /// The smallest value, or nil when the tree is empty. O(h).
    public var min: Element? {
        var node = root
        while let left = node?.left { node = left }
        return node?.value
    }

    /// The largest value, or nil when the tree is empty. O(h).
    public var max: Element? {
        var node = root
        while let right = node?.right { node = right }
        return node?.value
    }

    /// True when every node satisfies the BST ordering invariant.
    public var isValidBST: Bool {
        isValid(root, greaterThan: nil, lessThan: nil)
    }

    /// O(h). Duplicate values are ignored.
    public mutating func insert(_ element: Element) {
        copyNodesIfShared()
        guard let root = root else {
            self.root = Node(element)
            count = 1
            return
        }
        var current = root
        while true {
            if element == current.value { return }
            if element < current.value {
                if let left = current.left {
                    current = left
                } else {
                    current.left = Node(element)
                    count += 1
                    return
                }
            } else if let right = current.right {
                current = right
            } else {
                current.right = Node(element)
                count += 1
                return
            }
        }
    }

    /// O(h).
    public func contains(_ element: Element) -> Bool {
        var current = root
        while let node = current {
            if element == node.value { return true }
            current = element < node.value ? node.left : node.right
        }
        return false
    }

    /// Removes `element` if present. Handles leaves, one-child nodes,
    /// two-child nodes (replaced by the in-order successor), and the root.
    /// O(h).
    @discardableResult
    public mutating func remove(_ element: Element) -> Bool {
        copyNodesIfShared()
        let (newRoot, removed) = remove(element, from: root)
        root = newRoot
        if removed { count -= 1 }
        return removed
    }

    /// Left, node, right. Yields values in sorted order. O(n).
    public func inOrder() -> [Element] {
        var result: [Element] = []
        result.reserveCapacity(count)
        inOrder(root, into: &result)
        return result
    }

    /// Node, left, right. O(n).
    public func preOrder() -> [Element] {
        var result: [Element] = []
        result.reserveCapacity(count)
        preOrder(root, into: &result)
        return result
    }

    /// Left, right, node. O(n).
    public func postOrder() -> [Element] {
        var result: [Element] = []
        result.reserveCapacity(count)
        postOrder(root, into: &result)
        return result
    }

    /// Breadth-first, level by level from the root. O(n).
    public func levelOrder() -> [Element] {
        guard let root = root else { return [] }
        var result: [Element] = []
        result.reserveCapacity(count)
        var queue = Queue<Node>()
        queue.enqueue(root)
        while let node = queue.dequeue() {
            result.append(node.value)
            if let left = node.left { queue.enqueue(left) }
            if let right = node.right { queue.enqueue(right) }
        }
        return result
    }

    // MARK: - Private helpers

    private func height(of node: Node?) -> Int {
        guard let node = node else { return -1 }
        return 1 + Swift.max(height(of: node.left), height(of: node.right))
    }

    private func isValid(_ node: Node?, greaterThan lower: Element?, lessThan upper: Element?) -> Bool {
        guard let node = node else { return true }
        if let lower = lower, node.value <= lower { return false }
        if let upper = upper, node.value >= upper { return false }
        return isValid(node.left, greaterThan: lower, lessThan: node.value)
            && isValid(node.right, greaterThan: node.value, lessThan: upper)
    }

    private func remove(_ element: Element, from node: Node?) -> (Node?, Bool) {
        guard let node = node else { return (nil, false) }
        if element < node.value {
            let (left, removed) = remove(element, from: node.left)
            node.left = left
            return (node, removed)
        }
        if element > node.value {
            let (right, removed) = remove(element, from: node.right)
            node.right = right
            return (node, removed)
        }

        // Found the node. Zero or one child: splice the child into place.
        if node.left == nil { return (node.right, true) }
        if node.right == nil { return (node.left, true) }

        // Two children: copy the in-order successor's value here, then
        // delete that successor from the right subtree.
        let successor = minimumNode(of: node.right!)
        node.value = successor.value
        let (right, _) = remove(successor.value, from: node.right)
        node.right = right
        return (node, true)
    }

    private func minimumNode(of node: Node) -> Node {
        var current = node
        while let left = current.left { current = left }
        return current
    }

    private func inOrder(_ node: Node?, into result: inout [Element]) {
        guard let node = node else { return }
        inOrder(node.left, into: &result)
        result.append(node.value)
        inOrder(node.right, into: &result)
    }

    private func preOrder(_ node: Node?, into result: inout [Element]) {
        guard let node = node else { return }
        result.append(node.value)
        preOrder(node.left, into: &result)
        preOrder(node.right, into: &result)
    }

    private func postOrder(_ node: Node?, into result: inout [Element]) {
        guard let node = node else { return }
        postOrder(node.left, into: &result)
        postOrder(node.right, into: &result)
        result.append(node.value)
    }

    /// Copy-on-write: nodes are classes, so copy the tree before mutating
    /// a value that shares its nodes with another variable.
    private mutating func copyNodesIfShared() {
        // Check uniqueness before binding a local reference, which would
        // otherwise bump the reference count and force a copy every time.
        guard !isKnownUniquelyReferenced(&root), let existing = root else { return }
        root = copyTree(existing)
    }

    private func copyTree(_ node: Node) -> Node {
        Node(node.value, left: node.left.map(copyTree), right: node.right.map(copyTree))
    }
}

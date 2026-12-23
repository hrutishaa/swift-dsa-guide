/// A binary search tree with copy-on-write value semantics (Chapter 9).
///
/// Every left descendant is strictly smaller than its ancestor, and every
/// right descendant is strictly larger. Duplicate inserts are ignored, so
/// the tree behaves like a sorted set. Search, insert, and delete are
/// O(h) where `h` is the height; a balanced tree keeps `h` near log n,
/// while a skewed tree degrades to O(n). Tree walks use explicit stacks
/// so a long skewed chain cannot overflow the call stack.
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
    public var height: Int {
        guard let root = root else { return -1 }
        var best = 0
        var stack: [(Node, Int)] = [(root, 0)]
        while let (node, depth) = stack.popLast() {
            best = Swift.max(best, depth)
            if let left = node.left { stack.append((left, depth + 1)) }
            if let right = node.right { stack.append((right, depth + 1)) }
        }
        return best
    }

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
        var stack: [(Node, Element?, Element?)] = []
        if let root = root { stack.append((root, nil, nil)) }
        while let (node, lower, upper) = stack.popLast() {
            if let lower = lower, node.value <= lower { return false }
            if let upper = upper, node.value >= upper { return false }
            if let left = node.left { stack.append((left, lower, node.value)) }
            if let right = node.right { stack.append((right, node.value, upper)) }
        }
        return true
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
        var parent: Node?
        var current = root
        while let node = current, node.value != element {
            parent = node
            current = element < node.value ? node.left : node.right
        }
        guard var node = current else { return false }

        // Two children: copy the in-order successor here, then delete that
        // successor, which has at most a right child.
        if node.left != nil, node.right != nil {
            var successorParent = node
            var successor = node.right!
            while let left = successor.left {
                successorParent = successor
                successor = left
            }
            node.value = successor.value
            parent = successorParent
            node = successor
        }

        let child = node.left ?? node.right
        if parent == nil {
            root = child
        } else if parent!.left === node {
            parent!.left = child
        } else {
            parent!.right = child
        }
        count -= 1
        return true
    }

    /// Left, node, right. Yields values in sorted order. O(n).
    public func inOrder() -> [Element] {
        var result: [Element] = []
        result.reserveCapacity(count)
        var stack: [Node] = []
        var current = root
        while current != nil || !stack.isEmpty {
            while let node = current {
                stack.append(node)
                current = node.left
            }
            let node = stack.removeLast()
            result.append(node.value)
            current = node.right
        }
        return result
    }

    /// Node, left, right. O(n).
    public func preOrder() -> [Element] {
        guard let root = root else { return [] }
        var result: [Element] = []
        result.reserveCapacity(count)
        var stack = [root]
        while let node = stack.popLast() {
            result.append(node.value)
            if let right = node.right { stack.append(right) }
            if let left = node.left { stack.append(left) }
        }
        return result
    }

    /// Left, right, node. O(n).
    public func postOrder() -> [Element] {
        guard let root = root else { return [] }
        var result: [Element] = []
        result.reserveCapacity(count)
        var stack: [(Node, Bool)] = [(root, false)]
        while let (node, visited) = stack.popLast() {
            if visited {
                result.append(node.value)
            } else {
                stack.append((node, true))
                if let right = node.right { stack.append((right, false)) }
                if let left = node.left { stack.append((left, false)) }
            }
        }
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

    /// Copy-on-write: nodes are classes, so copy the tree before mutating
    /// a value that shares its nodes with another variable.
    private mutating func copyNodesIfShared() {
        // Check uniqueness before binding a local reference, which would
        // otherwise bump the reference count and force a copy every time.
        guard !isKnownUniquelyReferenced(&root), let existing = root else { return }
        root = copyTree(existing)
    }

    private func copyTree(_ node: Node) -> Node {
        let newRoot = Node(node.value)
        var stack: [(Node, Node)] = [(node, newRoot)]
        while let (source, copy) = stack.popLast() {
            if let left = source.left {
                let child = Node(left.value)
                copy.left = child
                stack.append((left, child))
            }
            if let right = source.right {
                let child = Node(right.value)
                copy.right = child
                stack.append((right, child))
            }
        }
        return newRoot
    }
}

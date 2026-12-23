/// A prefix tree for strings (Chapter 9).
///
/// Each edge is labeled with one character, so looking up a word or a
/// prefix costs O(k) in the length of the query, independent of how many
/// words are stored. Nodes are value types, so copying a `Trie` isolates
/// later mutations.
public struct Trie {
    private struct Node {
        var children: [Character: Node] = [:]
        var isWord = false
    }

    private var root = Node()
    public private(set) var count = 0

    public init() {}

    public init<S: Sequence>(_ words: S) where S.Element == String {
        for word in words { insert(word) }
    }

    public var isEmpty: Bool { count == 0 }

    /// Inserts `word`. Duplicate inserts leave `count` unchanged. O(k).
    public mutating func insert(_ word: String) {
        var node = root
        if insert(Array(word), into: &node, at: 0) {
            count += 1
        }
        root = node
    }

    /// True when `word` was inserted and has not been removed. O(k).
    public func contains(_ word: String) -> Bool {
        node(for: word)?.isWord ?? false
    }

    /// True when at least one stored word starts with `prefix`.
    /// The empty prefix matches a non-empty trie. O(k).
    public func hasPrefix(_ prefix: String) -> Bool {
        guard node(for: prefix) != nil else { return false }
        return prefix.isEmpty ? count > 0 : true
    }

    /// Every stored word that starts with `prefix`, in sorted order. O(n).
    public func words(withPrefix prefix: String) -> [String] {
        guard let start = node(for: prefix) else { return [] }
        var result: [String] = []
        collect(from: start, prefix: prefix, into: &result)
        return result.sorted()
    }

    /// Removes `word` and prunes any nodes that no longer lead to a word.
    /// Returns false when the word was not stored. O(k).
    @discardableResult
    public mutating func remove(_ word: String) -> Bool {
        var node = root
        let removed = remove(Array(word), from: &node, at: 0)
        root = node
        if removed { count -= 1 }
        return removed
    }

    // MARK: - Private helpers

    /// Returns true when `word` was newly added.
    private func insert(_ characters: [Character], into node: inout Node, at index: Int) -> Bool {
        if index == characters.count {
            guard !node.isWord else { return false }
            node.isWord = true
            return true
        }
        let character = characters[index]
        var child = node.children[character] ?? Node()
        let inserted = insert(characters, into: &child, at: index + 1)
        node.children[character] = child
        return inserted
    }

    private func node(for text: String) -> Node? {
        var current = root
        for character in text {
            guard let next = current.children[character] else { return nil }
            current = next
        }
        return current
    }

    private func collect(from node: Node, prefix: String, into result: inout [String]) {
        if node.isWord { result.append(prefix) }
        for (character, child) in node.children {
            collect(from: child, prefix: prefix + String(character), into: &result)
        }
    }

    /// Returns true when `word` was present. After unmarking it, a node
    /// with no children and no word flag is dropped by the caller.
    private func remove(_ characters: [Character], from node: inout Node, at index: Int) -> Bool {
        if index == characters.count {
            guard node.isWord else { return false }
            node.isWord = false
            return true
        }
        let character = characters[index]
        guard var child = node.children[character] else { return false }
        let removed = remove(characters, from: &child, at: index + 1)
        if child.children.isEmpty && !child.isWord {
            node.children[character] = nil
        } else {
            node.children[character] = child
        }
        return removed
    }
}

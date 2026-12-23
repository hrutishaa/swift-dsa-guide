# Data Structures & Algorithms in Swift

[![CI](https://github.com/hrutishaa/swift-dsa-guide/actions/workflows/swift.yml/badge.svg)](https://github.com/hrutishaa/swift-dsa-guide/actions/workflows/swift.yml)
![Swift 5.7+](https://img.shields.io/badge/Swift-5.7%2B-orange)
![Platforms](https://img.shields.io/badge/platforms-macOS%20%7C%20Linux-lightgrey)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A from-scratch study guide with a 12-week plan, plus a tested Swift package that implements the core data structures and algorithms from the guide.

**Live demo:** [https://hrutishaa.github.io/swift-dsa-guide/](https://hrutishaa.github.io/swift-dsa-guide/) — interactive BST, Trie, and graph visualizers, a 12-week tracker, and a Big-O cheat sheet.

- **Guide:** [`DSA-in-Swift-Guide.pdf`](DSA-in-Swift-Guide.pdf), 13 chapters with plain-English explanations, diagrams, and practice problems.
- **Code:** [`Sources/DSA`](Sources/DSA), generic implementations with no dependencies.
- **Tests:** [`Tests/DSATests`](Tests/DSATests), 40 XCTest cases covering every structure and algorithm, run in CI on Linux (Swift 5.9, 5.10, 6.0) and macOS for every push and pull request.
- **Demo:** [`docs/`](docs), a self-contained static site deployed to GitHub Pages.

## What's implemented

| Chapter | Type / function | Highlights |
| --- | --- | --- |
| 5. Linked Lists | `LinkedList` | O(1) push, append, and pop; in-place reversal; copy-on-write value semantics; `Sequence` conformance |
| 6. Stacks & Queues | `Stack`, `Queue` | Array-backed stack, two-array queue with O(1) amortized dequeue, balanced-brackets checker |
| 8. Sorting & Searching | `Algorithms` | Binary search, stable merge sort, in-place quicksort, k-smallest with a heap |
| 9. Trees | `BinarySearchTree` | Generic comparable keys, O(h) insert/search/delete, four traversals, height, min/max, BST invariant check, copy-on-write |
| 9. Trees | `Trie` | O(k) insert/search, prefix queries, sorted autocomplete, node pruning on delete, value-type nodes |
| 10. Heaps & Priority Queues | `Heap` | Min- or max-heap from any ordering, O(n) heapify, O(log n) insert and pop |
| 11. Graphs | `Graph` | Directed or undirected adjacency list, BFS, DFS, fewest-edges path, Dijkstra |

## Quick start

```bash
git clone https://github.com/hrutishaa/swift-dsa-guide.git
cd swift-dsa-guide
swift test
```

Use it from your own package:

```swift
.package(url: "https://github.com/hrutishaa/swift-dsa-guide.git", branch: "main")
```

```swift
import DSA

var graph = Graph<String>(directed: true)
graph.addEdge(from: "S", to: "A", weight: 10)
graph.addEdge(from: "S", to: "B", weight: 1)
graph.addEdge(from: "B", to: "A", weight: 2)
graph.dijkstra(from: "S")["A"]   // 3.0

var tasks = Heap<Int>.minHeap()
[5, 1, 4].forEach { tasks.insert($0) }
tasks.pop()                      // 1

Stack<Character>.isBalanced("{[()]}")   // true

var tree = BinarySearchTree([8, 3, 10, 1, 6])
tree.insert(14)
tree.contains(6)                 // true
tree.inOrder()                   // [1, 3, 6, 8, 10, 14]
tree.remove(3)
tree.min                         // 1

var trie = Trie(["car", "card", "cat", "dog"])
trie.hasPrefix("ca")             // true
trie.words(withPrefix: "car")    // ["car", "card"]
trie.remove("card")
```

## 12-week plan

Work through one chapter a week: read it in the guide, type the implementation yourself, solve the practice problems, then compare against the code and tests here. The full schedule is in Chapter 13 of the PDF. Track progress in the [live demo](https://hrutishaa.github.io/swift-dsa-guide/).

## License

MIT. See [`LICENSE`](LICENSE).

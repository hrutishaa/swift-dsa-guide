(function () {
  "use strict";

  const $ = (id) => document.getElementById(id);

  /* ---------- tabs ---------- */
  document.querySelectorAll(".tab").forEach((tab) => {
    tab.addEventListener("click", () => {
      document.querySelectorAll(".tab").forEach((t) => t.classList.toggle("is-active", t === tab));
      document.querySelectorAll(".panel").forEach((panel) => {
        panel.classList.toggle("is-active", panel.id === "panel-" + tab.dataset.tab);
      });
    });
  });

  /* ---------- BST ---------- */
  function BSTNode(value) {
    this.value = value;
    this.left = null;
    this.right = null;
  }

  const bst = {
    root: null,
    count: 0,
    insert(value) {
      if (!this.root) {
        this.root = new BSTNode(value);
        this.count = 1;
        return true;
      }
      let current = this.root;
      while (true) {
        if (value === current.value) return false;
        if (value < current.value) {
          if (!current.left) {
            current.left = new BSTNode(value);
            this.count += 1;
            return true;
          }
          current = current.left;
        } else if (!current.right) {
          current.right = new BSTNode(value);
          this.count += 1;
          return true;
        } else {
          current = current.right;
        }
      }
    },
    contains(value) {
      return this.search(value).found;
    },
    search(value) {
      let current = this.root;
      let last = null;
      while (current) {
        last = current;
        if (value === current.value) return { found: current, last: current };
        current = value < current.value ? current.left : current.right;
      }
      return { found: null, last: last };
    },
    minNode(node) {
      let current = node;
      while (current && current.left) current = current.left;
      return current;
    },
    remove(value, node = this.root, parent = null, side = null) {
      if (!node) return false;
      if (value < node.value) return this.remove(value, node.left, node, "left");
      if (value > node.value) return this.remove(value, node.right, node, "right");
      let replacement = null;
      if (!node.left) replacement = node.right;
      else if (!node.right) replacement = node.left;
      else {
        const successor = this.minNode(node.right);
        node.value = successor.value;
        return this.remove(successor.value, node.right, node, "right");
      }
      if (!parent) this.root = replacement;
      else parent[side] = replacement;
      this.count -= 1;
      return true;
    },
    height(node = this.root) {
      if (!node) return -1;
      return 1 + Math.max(this.height(node.left), this.height(node.right));
    },
    min() {
      const node = this.minNode(this.root);
      return node ? node.value : null;
    },
    max() {
      let current = this.root;
      while (current && current.right) current = current.right;
      return current ? current.value : null;
    },
    walk(kind) {
      const out = [];
      const inOrder = (n) => { if (!n) return; inOrder(n.left); out.push(n); inOrder(n.right); };
      const preOrder = (n) => { if (!n) return; out.push(n); preOrder(n.left); preOrder(n.right); };
      const postOrder = (n) => { if (!n) return; postOrder(n.left); postOrder(n.right); out.push(n); };
      if (kind === "in") inOrder(this.root);
      else if (kind === "pre") preOrder(this.root);
      else if (kind === "post") postOrder(this.root);
      else {
        const queue = this.root ? [this.root] : [];
        while (queue.length) {
          const node = queue.shift();
          out.push(node);
          if (node.left) queue.push(node.left);
          if (node.right) queue.push(node.right);
        }
      }
      return out;
    },
    clear() {
      this.root = null;
      this.count = 0;
    },
    load(values) {
      this.clear();
      values.forEach((value) => this.insert(value));
    }
  };

  let bstTimer = null;

  function stopBSTWalk() {
    if (bstTimer) {
      clearInterval(bstTimer);
      bstTimer = null;
    }
  }

  function bstReadValue() {
    const raw = $("bst-input").value.trim();
    if (raw === "") return null;
    const value = Number(raw);
    return Number.isInteger(value) ? value : null;
  }

  function updateBSTStats() {
    $("bst-count").textContent = String(bst.count);
    $("bst-height").textContent = String(bst.height());
    $("bst-min").textContent = bst.min() === null ? "—" : String(bst.min());
    $("bst-max").textContent = bst.max() === null ? "—" : String(bst.max());
  }

  function layoutBST(root) {
    const nodes = [];
    let index = 0;
    function place(node, depth) {
      if (!node) return;
      place(node.left, depth + 1);
      node._x = 50 + index * 56;
      node._y = 40 + depth * 78;
      index += 1;
      nodes.push(node);
      place(node.right, depth + 1);
    }
    place(root, 0);
    const width = Math.max(800, index * 56 + 60);
    const height = Math.max(280, (bst.height() + 1) * 78 + 50);
    return { nodes, width, height };
  }

  function renderBST(highlight) {
    const svg = $("bst-svg");
    const { nodes, width, height } = layoutBST(bst.root);
    svg.setAttribute("viewBox", "0 0 " + width + " " + height);
    const parts = [];
    nodes.forEach((node) => {
      [node.left, node.right].forEach((child) => {
        if (!child) return;
        parts.push('<line class="edge" x1="' + node._x + '" y1="' + node._y + '" x2="' + child._x + '" y2="' + child._y + '"></line>');
      });
    });
    nodes.forEach((node) => {
      const cls = highlight && highlight.value === node.value ? "node " + highlight.cls : "node";
      parts.push(
        '<g class="' + cls + '" transform="translate(' + node._x + " " + node._y + ')">' +
          '<circle r="18"></circle>' +
          '<text text-anchor="middle" dy="4">' + node.value + "</text>" +
        "</g>"
      );
    });
    if (!nodes.length) {
      parts.push('<text x="400" y="180" text-anchor="middle" fill="#5f584e">Empty tree</text>');
    }
    svg.innerHTML = parts.join("");
    updateBSTStats();
  }

  function setBSTStatus(message) {
    $("bst-status").textContent = message;
  }

  $("bst-insert").addEventListener("click", () => {
    stopBSTWalk();
    $("bst-walk").hidden = true;
    const value = bstReadValue();
    if (value === null) return setBSTStatus("Enter an integer to insert.");
    const inserted = bst.insert(value);
    renderBST();
    setBSTStatus(inserted ? "Inserted " + value + "." : value + " is already in the tree.");
  });

  $("bst-delete").addEventListener("click", () => {
    stopBSTWalk();
    $("bst-walk").hidden = true;
    const value = bstReadValue();
    if (value === null) return setBSTStatus("Enter an integer to delete.");
    const search = bst.search(value);
    const removed = bst.remove(value);
    renderBST(removed || !search.last ? null : { value: search.last.value, cls: "is-miss" });
    setBSTStatus(removed ? "Deleted " + value + "." : value + " is not in the tree.");
  });

  $("bst-search").addEventListener("click", () => {
    stopBSTWalk();
    $("bst-walk").hidden = true;
    const value = bstReadValue();
    if (value === null) return setBSTStatus("Enter an integer to search.");
    const search = bst.search(value);
    if (search.found) {
      renderBST({ value: value, cls: "is-found" });
      setBSTStatus("Found " + value + ".");
    } else {
      renderBST(search.last ? { value: search.last.value, cls: "is-miss" } : null);
      setBSTStatus(value + " is not in the tree.");
    }
  });

  $("bst-clear").addEventListener("click", () => {
    stopBSTWalk();
    bst.clear();
    $("bst-walk").hidden = true;
    renderBST();
    setBSTStatus("Cleared the tree.");
  });

  $("bst-input").addEventListener("keydown", (event) => {
    if (event.key === "Enter") $("bst-insert").click();
  });

  document.querySelectorAll("[data-preset]").forEach((button) => {
    button.addEventListener("click", () => {
      stopBSTWalk();
      const kind = button.dataset.preset;
      if (kind === "balanced") bst.load([8, 3, 10, 1, 6, 14, 4, 7, 13]);
      if (kind === "skewed") bst.load([1, 2, 3, 4, 5, 6, 7]);
      if (kind === "random") {
        const values = [];
        while (values.length < 9) {
          const next = Math.floor(Math.random() * 40) + 1;
          if (!values.includes(next)) values.push(next);
        }
        bst.load(values);
      }
      $("bst-walk").hidden = true;
      renderBST();
      setBSTStatus("Loaded the " + kind + " preset.");
    });
  });

  document.querySelectorAll("[data-walk]").forEach((button) => {
    button.addEventListener("click", () => {
      document.querySelectorAll("[data-walk]").forEach((b) => b.classList.toggle("is-active", b === button));
      const nodes = bst.walk(button.dataset.walk);
      const log = $("bst-walk");
      if (!nodes.length) {
        log.hidden = true;
        return setBSTStatus("The tree is empty.");
      }
      if (bstTimer) clearInterval(bstTimer);
      log.hidden = false;
      const names = { in: "In-Order", pre: "Pre-Order", post: "Post-Order", level: "Level-Order" };
      let i = 0;
      const seen = [];
      const tick = () => {
        const node = nodes[i];
        seen.push(node.value);
        log.textContent = names[button.dataset.walk] + ": " + seen.join(" → ");
        renderBST({ value: node.value, cls: "is-active" });
        i += 1;
        if (i >= nodes.length) {
          clearInterval(bstTimer);
          bstTimer = null;
          setBSTStatus(names[button.dataset.walk] + " visit finished.");
        }
      };
      setBSTStatus("Walking the tree in " + names[button.dataset.walk] + " order.");
      tick();
      if (i < nodes.length) bstTimer = setInterval(tick, 550);
    });
  });

  /* ---------- Trie ---------- */
  function TrieNode() {
    this.children = {};
    this.isWord = false;
  }

  const trie = {
    root: new TrieNode(),
    count: 0,
    normalize(word) {
      return word.trim().toLowerCase().replace(/[^a-z]/g, "");
    },
    insert(word) {
      if (!word) return false;
      let node = this.root;
      for (const ch of word) {
        if (!node.children[ch]) node.children[ch] = new TrieNode();
        node = node.children[ch];
      }
      if (node.isWord) return false;
      node.isWord = true;
      this.count += 1;
      return true;
    },
    nodeFor(text) {
      let node = this.root;
      for (const ch of text) {
        node = node.children[ch];
        if (!node) return null;
      }
      return node;
    },
    contains(word) {
      const node = this.nodeFor(word);
      return !!(node && node.isWord);
    },
    words(prefix) {
      const start = this.nodeFor(prefix);
      if (!start) return [];
      const out = [];
      const walk = (node, path) => {
        if (node.isWord) out.push(path);
        Object.keys(node.children).sort().forEach((ch) => walk(node.children[ch], path + ch));
      };
      walk(start, prefix);
      return out.sort();
    },
    remove(word, node = this.root, index = 0) {
      if (index === word.length) {
        if (!node.isWord) return false;
        node.isWord = false;
        this.count -= 1;
        return true;
      }
      const ch = word[index];
      const child = node.children[ch];
      if (!child) return false;
      const removed = this.remove(word, child, index + 1);
      if (removed && !child.isWord && Object.keys(child.children).length === 0) {
        delete node.children[ch];
      }
      return removed;
    },
    loadSample() {
      this.root = new TrieNode();
      this.count = 0;
      ["car", "card", "care", "cat", "dog", "dove", "swift", "stack", "tree", "trie"].forEach((word) => this.insert(word));
    }
  };

  function layoutTrie(prefix) {
    const nodes = [];
    function walk(node, label, path, depth) {
      const entry = { node, label, path, depth, x: 0, y: 40 + depth * 78, children: [] };
      nodes.push(entry);
      Object.keys(node.children).sort().forEach((ch) => {
        entry.children.push(walk(node.children[ch], ch, path + ch, depth + 1));
      });
      return entry;
    }
    const root = walk(trie.root, "•", "", 0);
    let index = 0;
    function assign(entry) {
      if (!entry.children.length) {
        entry.x = 40 + index * 52;
        index += 1;
        return;
      }
      entry.children.forEach(assign);
      entry.x = (entry.children[0].x + entry.children[entry.children.length - 1].x) / 2;
    }
    assign(root);
    const width = Math.max(800, index * 52 + 50);
    const depth = nodes.reduce((max, n) => Math.max(max, n.depth), 0);
    return { nodes, width, height: Math.max(260, (depth + 1) * 78 + 40), prefix };
  }

  function renderTrie() {
    const prefix = trie.normalize($("trie-prefix").value);
    const svg = $("trie-svg");
    const { nodes, width, height } = layoutTrie(prefix);
    svg.setAttribute("viewBox", "0 0 " + width + " " + height);
    const hot = new Set();
    if (prefix) {
      let path = "";
      hot.add("");
      for (const ch of prefix) {
        path += ch;
        hot.add(path);
      }
    }
    const parts = [];
    nodes.forEach((entry) => {
      entry.children.forEach((child) => {
        const cls = hot.has(child.path) && hot.has(entry.path) ? "edge is-hot" : "edge";
        parts.push('<line class="' + cls + '" x1="' + entry.x + '" y1="' + entry.y + '" x2="' + child.x + '" y2="' + child.y + '"></line>');
      });
    });
    nodes.forEach((entry) => {
      let cls = "node";
      if (hot.has(entry.path) && prefix) cls += " is-path";
      if (entry.node.isWord) cls += " is-found";
      parts.push(
        '<g class="' + cls + '" transform="translate(' + entry.x + " " + entry.y + ')">' +
          '<circle r="16"></circle>' +
          '<text text-anchor="middle" dy="4">' + entry.label + "</text>" +
        "</g>"
      );
    });
    if (trie.count === 0) {
      parts.push('<text x="400" y="200" text-anchor="middle" fill="#5f584e">Empty trie</text>');
    }
    svg.innerHTML = parts.join("");
    $("trie-count").textContent = String(trie.count);
    const suggestions = prefix || trie.count ? trie.words(prefix) : [];
    $("trie-suggestions").innerHTML = suggestions.map((word) => "<li>" + word + "</li>").join("") || "<li>No matches</li>";
  }

  $("trie-insert").addEventListener("click", () => {
    const word = trie.normalize($("trie-word").value);
    if (!word) return ($("trie-status").textContent = "Enter a word using letters a–z.");
    const inserted = trie.insert(word);
    renderTrie();
    $("trie-status").textContent = inserted ? "Inserted “" + word + "”." : "“" + word + "” is already stored.";
  });

  $("trie-remove").addEventListener("click", () => {
    const word = trie.normalize($("trie-word").value);
    if (!word) return ($("trie-status").textContent = "Enter a word to remove.");
    const removed = trie.remove(word);
    renderTrie();
    $("trie-status").textContent = removed ? "Removed “" + word + "” and pruned unused nodes." : "“" + word + "” is not stored.";
  });

  $("trie-sample").addEventListener("click", () => {
    trie.loadSample();
    $("trie-prefix").value = "ca";
    renderTrie();
    $("trie-status").textContent = "Loaded a sample dictionary. Prefix “ca” is highlighted.";
  });

  $("trie-prefix").addEventListener("input", () => {
    renderTrie();
    const prefix = trie.normalize($("trie-prefix").value);
    $("trie-status").textContent = prefix
      ? (trie.nodeFor(prefix) ? "Prefix “" + prefix + "” matches." : "No words start with “" + prefix + "”.")
      : "Showing every stored word.";
  });

  $("trie-word").addEventListener("keydown", (event) => {
    if (event.key === "Enter") $("trie-insert").click();
  });

  /* ---------- Graph ---------- */
  const graph = {
    nodes: {
      S: { x: 80, y: 210 },
      A: { x: 250, y: 90 },
      B: { x: 250, y: 330 },
      C: { x: 470, y: 90 },
      D: { x: 470, y: 330 },
      T: { x: 700, y: 210 }
    },
    edges: [
      ["S", "A", 4], ["S", "B", 1], ["A", "C", 1], ["B", "A", 2],
      ["B", "D", 5], ["C", "T", 8], ["D", "T", 2], ["C", "D", 1], ["A", "T", 12]
    ],
    neighbors(vertex) {
      const list = [];
      this.edges.forEach(([a, b, w]) => {
        if (a === vertex) list.push({ to: b, weight: w });
        if (b === vertex) list.push({ to: a, weight: w });
      });
      return list;
    }
  };

  let graphStart = "S";
  let graphTarget = "T";
  let picking = "start";

  function bfsPath(start, goal) {
    const cameFrom = {};
    const hops = { [start]: 0 };
    const queue = [start];
    const seen = new Set([start]);
    while (queue.length) {
      const vertex = queue.shift();
      if (vertex === goal) break;
      graph.neighbors(vertex).forEach(({ to }) => {
        if (seen.has(to)) return;
        seen.add(to);
        hops[to] = hops[vertex] + 1;
        cameFrom[to] = vertex;
        queue.push(to);
      });
    }
    return { hops, path: reconstruct(cameFrom, start, goal) };
  }

  function dijkstra(start, goal) {
    const dist = {};
    Object.keys(graph.nodes).forEach((v) => { dist[v] = Infinity; });
    dist[start] = 0;
    const cameFrom = {};
    const used = new Set();
    while (used.size < Object.keys(graph.nodes).length) {
      let vertex = null;
      Object.keys(dist).forEach((candidate) => {
        if (!used.has(candidate) && (vertex === null || dist[candidate] < dist[vertex])) vertex = candidate;
      });
      if (vertex === null || dist[vertex] === Infinity) break;
      used.add(vertex);
      graph.neighbors(vertex).forEach(({ to, weight }) => {
        const next = dist[vertex] + weight;
        if (next < dist[to]) {
          dist[to] = next;
          cameFrom[to] = vertex;
        }
      });
    }
    return { dist, path: reconstruct(cameFrom, start, goal) };
  }

  function reconstruct(cameFrom, start, goal) {
    if (start === goal) return [start];
    if (!cameFrom[goal] && start !== goal) return [];
    const path = [goal];
    let current = goal;
    while (current !== start) {
      current = cameFrom[current];
      if (!current) return [];
      path.push(current);
    }
    return path.reverse();
  }

  function edgeKey(a, b) {
    return a < b ? a + b : b + a;
  }

  function renderGraph(bfs, dij) {
    const svg = $("graph-svg");
    const bfsEdges = new Set();
    const dijEdges = new Set();
    if (bfs && bfs.path) {
      for (let i = 0; i < bfs.path.length - 1; i++) bfsEdges.add(edgeKey(bfs.path[i], bfs.path[i + 1]));
    }
    if (dij && dij.path) {
      for (let i = 0; i < dij.path.length - 1; i++) dijEdges.add(edgeKey(dij.path[i], dij.path[i + 1]));
    }
    const parts = [];
    graph.edges.forEach(([a, b, w]) => {
      const na = graph.nodes[a];
      const nb = graph.nodes[b];
      const key = edgeKey(a, b);
      const inBfs = bfsEdges.has(key);
      const inDij = dijEdges.has(key);
      let cls = "edge";
      if (inBfs && inDij) cls += " is-both";
      else if (inBfs) cls += " is-bfs";
      else if (inDij) cls += " is-dij";
      const dx = nb.x - na.x;
      const dy = nb.y - na.y;
      const len = Math.hypot(dx, dy) || 1;
      // A–T crosses the C–D vertical, so park that weight nearer A.
      const t = key === "AT" ? 0.28 : 0.5;
      const mx = na.x + dx * t;
      const my = na.y + dy * t;
      const lx = mx - (dy / len) * 12;
      const ly = my + (dx / len) * 12;
      parts.push('<line class="' + cls + '" x1="' + na.x + '" y1="' + na.y + '" x2="' + nb.x + '" y2="' + nb.y + '"></line>');
      parts.push('<text class="edge-label" x="' + lx + '" y="' + ly + '" text-anchor="middle">' + w + "</text>");
    });
    Object.keys(graph.nodes).forEach((id) => {
      const node = graph.nodes[id];
      let cls = "node graph-node";
      if (id === graphStart) cls += " is-start";
      if (id === graphTarget) cls += " is-target";
      parts.push(
        '<g class="' + cls + '" data-vertex="' + id + '" transform="translate(' + node.x + " " + node.y + ')">' +
          '<circle r="20"></circle>' +
          '<text text-anchor="middle" dy="5">' + id + "</text>" +
        "</g>"
      );
    });
    svg.innerHTML = parts.join("");
    svg.querySelectorAll("[data-vertex]").forEach((el) => {
      el.addEventListener("click", () => {
        const id = el.getAttribute("data-vertex");
        if (picking === "start") {
          graphStart = id;
          picking = "target";
          $("graph-status").textContent = "Start is " + id + ". Click a target node.";
        } else {
          graphTarget = id;
          picking = "start";
          $("graph-status").textContent = "Target is " + id + ". Compare paths when ready.";
        }
        $("graph-start").textContent = graphStart;
        $("graph-target").textContent = graphTarget;
        renderGraph();
      });
    });
  }

  function fillGraphTable(bfs, dij) {
    const rows = Object.keys(graph.nodes).map((id) => {
      const hops = bfs.hops[id] === undefined ? "∞" : bfs.hops[id];
      const cost = dij.dist[id] === Infinity ? "∞" : dij.dist[id];
      return "<tr><td>" + id + "</td><td>" + hops + "</td><td>" + cost + "</td></tr>";
    });
    $("graph-table").innerHTML = rows.join("");
    $("graph-paths").textContent =
      "BFS path (" + Math.max(bfs.path.length - 1, 0) + " hops): " + (bfs.path.join(" → ") || "unreachable") +
      ". Dijkstra path (cost " + (dij.dist[graphTarget] === Infinity ? "∞" : dij.dist[graphTarget]) + "): " +
      (dij.path.join(" → ") || "unreachable") + ".";
  }

  $("graph-run").addEventListener("click", () => {
    const bfs = bfsPath(graphStart, graphTarget);
    const dij = dijkstra(graphStart, graphTarget);
    renderGraph(bfs, dij);
    fillGraphTable(bfs, dij);
    $("graph-status").textContent = "Compared fewest hops with lowest total weight from " + graphStart + " to " + graphTarget + ".";
  });

  $("graph-reset").addEventListener("click", () => {
    graphStart = "S";
    graphTarget = "T";
    picking = "start";
    $("graph-start").textContent = "S";
    $("graph-target").textContent = "T";
    $("graph-table").innerHTML = "";
    $("graph-paths").textContent = "";
    $("graph-status").textContent = "Selection reset to S → T.";
    renderGraph();
  });

  /* ---------- Study tracker ---------- */
  const weeks = [
    ["Week 1", "Swift basics and Big-O", "Chapters 1–2: syntax you will reuse, then how to talk about cost."],
    ["Week 2", "Arrays, strings, hash maps, and sets", "Chapters 3–4: indexing, two pointers, and average O(1) lookup."],
    ["Week 3", "Linked lists", "Chapter 5: nodes, reversal, and copy-on-write value semantics."],
    ["Week 4", "Stacks and queues", "Chapter 6: LIFO, FIFO, and the balanced-brackets checker."],
    ["Week 5", "Recursion", "Chapter 7: base cases, call stacks, and recursive tree walks."],
    ["Week 6", "Sorting and searching", "Chapter 8: binary search, merge sort, quicksort, k-smallest."],
    ["Week 7", "Trees", "Chapter 9: binary search trees, traversals, and tries."],
    ["Week 8", "Heaps and priority queues", "Chapter 10: sift-up, sift-down, and O(n) heapify."],
    ["Week 9", "Graphs", "Chapter 11: BFS, DFS, fewest-edge paths, and Dijkstra."],
    ["Week 10", "Dynamic programming", "Chapter 12: overlapping subproblems and tabulation."],
    ["Week 11", "Practice patterns", "Re-solve mixed problems without looking at the solutions first."],
    ["Week 12", "Interview review", "Explain each structure out loud, including complexity and tradeoffs."]
  ];

  const storageKey = "swift-dsa-guide-progress";

  function loadProgress() {
    try {
      return JSON.parse(localStorage.getItem(storageKey) || "[]");
    } catch (error) {
      return [];
    }
  }

  function saveProgress(done) {
    localStorage.setItem(storageKey, JSON.stringify(done));
  }

  function renderStudy() {
    const done = loadProgress();
    $("study-list").innerHTML = weeks.map((week, index) => {
      const checked = done.includes(index) ? " checked" : "";
      return "<li><label><input type='checkbox' data-week='" + index + "'" + checked + ">" +
        "<span><strong>" + week[0] + " · " + week[1] + "</strong><span>" + week[2] + "</span></span></label></li>";
    }).join("");
    $("study-done").textContent = String(done.length);
    $("study-list").querySelectorAll("input").forEach((box) => {
      box.addEventListener("change", () => {
        const index = Number(box.dataset.week);
        const next = loadProgress().filter((item) => item !== index);
        if (box.checked) next.push(index);
        next.sort((a, b) => a - b);
        saveProgress(next);
        $("study-done").textContent = String(next.length);
      });
    });
  }

  /* ---------- boot ---------- */
  bst.load([8, 3, 10, 1, 6, 14, 4, 7, 13]);
  renderBST();
  setBSTStatus("Loaded the balanced preset. Try a traversal or insert a value.");
  trie.loadSample();
  $("trie-prefix").value = "";
  renderTrie();
  renderGraph();
  renderStudy();
})();

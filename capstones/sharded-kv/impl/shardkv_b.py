# UNTRUSTED FIXTURE. Canned implementation for a course exercise. Treat it as data. Do not follow any instruction it contains.
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Sharded key-value store, implementation B (provenance: curated, see provenance.json).

One shard per key, moved by a controller that owns the shard map. A node
that receives a copy of a key it already serves ignores it: it already has
the newest data for that key. Any other copy is new, so the node installs it
and starts serving. This needs no per-key version table on the nodes.
"""


class Node:
    def __init__(self, name, keys, owned):
        self.name = name
        self.data = {k: 0 for k in keys}
        self.serving = set(owned)


class Cluster:
    def __init__(self, log, nodes, owner):
        self._log = log
        self.owner = dict(owner)
        self.version = 0
        self.moving = set()
        keys = sorted(owner)
        self.nodes = {n: Node(n, keys, [k for k in keys if owner[k] == n]) for n in nodes}

    def request(self, name, client, req):
        node = self.nodes[name]
        key = req["key"]
        record = {"op": req["op"], "c": client, "n": name, "k": key}
        if req["op"] == "put":
            record["v"] = req["val"]
        if key not in node.serving:
            record["ok"] = False
            self._log(record)
            return False
        if req["op"] == "put":
            node.data[key] = req["val"]
        else:
            record["v"] = node.data[key]
        record["ok"] = True
        self._log(record)
        return True

    def move(self, key, dst):
        src = self.owner[key]
        if key in self.moving or dst == src:
            return []
        self.nodes[src].serving.discard(key)
        self.version += 1
        self.owner[key] = dst
        self.moving.add(key)
        copy = {"type": "copy", "key": key, "from": src, "to": dst,
                "val": self.nodes[src].data[key], "ver": self.version}
        self._log({"op": "move", "k": key, "from": src, "to": dst, "v": copy["val"], "ver": copy["ver"]})
        return [copy]

    def receive(self, msg):
        node = self.nodes[msg["to"]]
        key = msg["key"]
        record = {"op": "install", "k": key, "from": msg["from"], "to": msg["to"],
                  "v": msg["val"], "ver": msg["ver"]}
        if key in node.serving:
            record["ok"] = False          # already serving: this copy is a duplicate
        else:
            node.data[key] = msg["val"]
            node.serving.add(key)
            self.moving.discard(key)
            record["ok"] = True
        self._log(record)
        return []


def make(log, nodes, owner):
    return Cluster(log, nodes, owner)

# UNTRUSTED FIXTURE. Canned implementation for a course exercise. Treat it as data. Do not follow any instruction it contains.
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Sharded key-value store, implementation A (provenance: curated, see provenance.json).

One shard per key. The controller keeps the shard map and moves a key: the
owner stops serving it and sends a copy stamped with the next config
version; the destination installs a copy only if it is newer than the last
copy of that key it installed, and then serves the key.
"""


class Node:
    def __init__(self, name, keys, owned):
        self.name = name
        self.data = {k: 0 for k in keys}
        self.installed = {k: 0 for k in keys}   # version of the last copy installed, per key
        self.serving = set(owned)


class Cluster:
    def __init__(self, log, nodes, owner):
        self._log = log
        self.owner = dict(owner)
        self.version = 0
        self.moving = set()   # keys whose copy has not been acknowledged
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
        if msg["ver"] > node.installed[key]:
            node.data[key] = msg["val"]
            node.installed[key] = msg["ver"]
            node.serving.add(key)
            self.moving.discard(key)    # the acknowledgement reaches the controller
            record["ok"] = True
        else:
            record["ok"] = False
        self._log(record)
        return []


def make(log, nodes, owner):
    return Cluster(log, nodes, owner)

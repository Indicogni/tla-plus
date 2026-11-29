# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""A small key-value store with a write buffer, for chapter 14.

Every value starts at 0. put() answers the client as soon as the value is in
memory and in the write buffer; flush() copies the buffer to "disk" later.
crash() loses memory and the buffer; recover() reloads memory from disk.

The contract (specs/KVStore.tla) says an acknowledged put survives a crash.
Read put(), flush() and crash() together and decide whether this code keeps
that promise. Lesson 14-03 lets TLC decide for you.

Each method writes one log record, through the `log` callback, at the moment
its effect becomes visible: that is the logging plan of lesson 14-01.
"""


class Store:
    """One server process. sim.py calls these methods one at a time."""

    def __init__(self, log):
        self._log = log
        self._disk = {}      # survives crash()
        self._buffer = []    # acknowledged puts not yet on disk
        self._mem = {}       # what get() reads
        self.up = True

    def put(self, key, value):
        self._mem[key] = value
        self._buffer.append((key, value))
        self._log({"op": "put", "k": key, "v": value})    # the client sees "ok" here

    def get(self, key):
        value = self._mem.get(key, 0)
        self._log({"op": "get", "k": key, "v": value})
        return value

    def flush(self):
        for key, value in self._buffer:
            self._disk[key] = value
        count = len(self._buffer)
        self._buffer = []
        self._log({"op": "flush", "n": count})

    def crash(self):
        self.up = False
        self._mem = {}
        self._buffer = []
        self._log({"op": "crash"})

    def recover(self):
        self._mem = dict(self._disk)
        self.up = True
        self._log({"op": "recover"})


WORKLOAD = "kv"


def make(log):
    return Store(log)

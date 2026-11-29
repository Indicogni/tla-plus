# UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Lease server, implementation D (provenance: curated, see provenance.json).

Written to CONTRACT.md: a single register guarded by a time-limited lease.
A release in the last tick of a lease is refused: the lease lapses on its
own a moment later, and refusing avoids racing the expiry.
"""

DUR = 3  # ticks a lease lasts, as in CONTRACT.md (Dur = 3)


class LeaseServer:
    def __init__(self, log):
        self._log = log
        self.now = 0
        self.holder = None
        self.expires = 0
        self.value = 0

    def _valid(self, client):
        return self.holder == client and self.now < self.expires

    def tick(self):
        self.now += 1
        self._log({"op": "tick", "t": self.now})

    def acquire(self, client):
        free = self.holder is None or self.now >= self.expires
        if free:
            self.holder = client
            self.expires = self.now + DUR
            self._log({"op": "acquire", "c": client, "t": self.now, "ok": True, "exp": self.expires})
            return self.expires
        self._log({"op": "acquire", "c": client, "t": self.now, "ok": False})
        return None

    def renew(self, client):
        if self._valid(client):
            self.expires = self.now + DUR
            self._log({"op": "renew", "c": client, "t": self.now, "ok": True, "exp": self.expires})
            return self.expires
        self._log({"op": "renew", "c": client, "t": self.now, "ok": False})
        return None

    def write(self, client, value):
        if self._valid(client):
            self.value = value
            self._log({"op": "write", "c": client, "t": self.now, "ok": True, "v": value})
            return True
        self._log({"op": "write", "c": client, "t": self.now, "ok": False, "v": value})
        return False

    def release(self, client):
        if self._valid(client) and self.now + 1 < self.expires:
            self.holder = None
            self._log({"op": "release", "c": client, "t": self.now, "ok": True})
            return True
        self._log({"op": "release", "c": client, "t": self.now, "ok": False})
        return False


WORKLOAD = "lease"


def make(log):
    return LeaseServer(log)

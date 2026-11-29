# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""A counter for the validate self-test. It logs one record per add."""


class Tally:
    def __init__(self, log):
        self._log = log
        self.n = 0

    def add(self):
        self.n += 1
        self._log({"op": "add", "n": self.n})


def make(log):
    return Tally(log)

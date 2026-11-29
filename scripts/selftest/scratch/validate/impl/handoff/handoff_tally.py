# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""The tally counter again, in a subfolder of impl/, as an agent's handoff would be.

./tla validate must find the trace cfg that declares it from the enclosing impl/.
"""


class Tally:
    def __init__(self, log):
        self._log = log
        self.n = 0

    def add(self):
        self.n += 1
        self._log({"op": "add", "n": self.n})


def make(log):
    return Tally(log)

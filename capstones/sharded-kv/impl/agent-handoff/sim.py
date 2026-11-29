# COURSE CHECK in an untrusted folder: course code, not AI output. Read it before you run it, as you would anything here.
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Runs the agent's implementation under the capstone's scheduler, ../sim.py:

    ./tla validate capstones/sharded-kv/impl/agent-handoff/shardkv_agent.py --seed 9

Given that path, ./tla lints this folder before it runs anything, and the
agent's code runs only when you ask for it. The lint catches mistakes; it is
not a sandbox. Read delegated or AI-written code before you run it, and run
it inside the dev container.
"""

import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))   # ../sim.py, the scheduler
sys.path.insert(1, HERE)                    # shardkv_agent.py

import sim as scheduler  # noqa: E402  (../sim.py: this file is __main__, not sim)
import shardkv_agent  # noqa: E402

if __name__ == "__main__":
    sys.exit(scheduler.main(sys.argv[1:], {"shardkv_agent": shardkv_agent}))

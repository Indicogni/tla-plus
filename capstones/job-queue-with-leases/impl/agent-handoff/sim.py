# COURSE CHECK in an untrusted folder: course code, not AI output. Read it before you run it, as you would anything here.
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Runs the agent's implementation under the capstone's harness, ../sim.py:

    ./tla validate capstones/job-queue-with-leases/impl/agent-handoff/jobqueue_agent.py --seed 13

Given that path, ./tla lints this folder before it runs anything, and the
agent's code runs only when you ask for it. The lint catches mistakes; it is
not a sandbox. Read delegated or AI-written code before you run it, and run
it inside the dev container. The logs in fixtures/ are this program's output
for the seeds in their names.
"""

import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))   # ../sim.py, the harness
sys.path.insert(1, HERE)                    # jobqueue_agent.py

import sim as harness  # noqa: E402  (../sim.py: this file is __main__, not sim)
import jobqueue_agent  # noqa: E402

if __name__ == "__main__":
    sys.exit(harness.main(sys.argv[1:], {"jobqueue_agent": jobqueue_agent}, "impl/agent-handoff/sim.py"))

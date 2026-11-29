---
id: 16-03-ex1
tier: warm-up
minutes: 5
lesson: 16-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-03-ex1 · Write the key down first

**Tier:** warm-up. **Time:** about 5 minutes.

A support agent issues one refund through a payments service that ignores a key it has seen. The agent keeps the key in memory and in a durable log, but chooses a fresh key for every send.

1. Run `./tla check 16-03-ex1` and read the trace. Which two keys did the service see?
2. Fill gap g1 in `RefundAgent.tla`: the key for the next send. Reuse a key that survives a crash if there is one; otherwise mint a fresh one.
3. Run the check again. It must pass, with a refund after a retry and a refund after a crash both reached.
4. The check also runs `RefundAgent.grader.cfg`, the course's check: the same agent on a later day, when the service has already processed keys `1..KeyBase` for earlier refunds. A key that is not new to the service gets this refund ignored. Leave that file as it is.

Try the memory version first if you like: TLC will show you why it is not enough.

Hints: `HINTS.md`, under "16-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/16-specifying-agentic-systems/exercises/03-ex1-write-the-key-down-first/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Both cfgs must meet the goal "goal met: pass".

Done when: `./tla check 16-03-ex1` prints "goal met: pass".

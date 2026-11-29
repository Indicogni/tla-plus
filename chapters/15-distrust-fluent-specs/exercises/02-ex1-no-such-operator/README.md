---
id: 15-02-ex1
tier: warm-up
minutes: 5
lesson: 15-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-02-ex1 · The wrong kind of value

**Tier:** warm-up. **Time:** about 5 minutes.

An assistant's clinic waiting room. Every name in `Lobby.tla` exists, so SANY is happy. One of them is applied to the wrong kind of value, and TLC finds out only when it evaluates the guard.

1. Run `./tla check 15-02-ex1` and read the error. What kind of value did TLC expect, and what did it get?
2. Look at how `inside` is declared in `TypeOK` and used in `NoStanding`. Fill gap g1 in `Lobby.tla` with the operator that measures what `inside` really is.
3. Run the check again. It must pass with every action firing and the witness `FullWithQueue` reached.

This is the runtime cousin of `hallucinated-operator`: an operator that exists, borrowed from the wrong data structure. SANY checks names and arity, not types, because TLA+ has none (05-05). TLC checks a value when it meets one.

Hints: `HINTS.md`, under "15-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/15-distrust-fluent-specs/exercises/02-ex1-no-such-operator/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 15-02-ex1` prints "goal met: pass".

<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: the practice system

Three hints. Open one at a time, and try again after each. None gives a whole formula.

### practice hint 1

Every environment move is its own action. Do not make any of them fair yet: fairness comes with liveness, and only where a real mechanism provides it. Loss is a step that removes something from a set of things in flight; a retry is a step that puts it back. Read each gap's first line as the action's guard and its effect, and write the guard first.

### practice hint 2

Sentence 2 is about two variables at once: the provider's view, `acked`, and the shop's ledger, `credits`. Ask whether one state is enough to judge it. Sentence 3 is about the future, so it needs `~>`, and it goes in the `.live.cfg`.

### practice hint 3

Weak fairness asks for an action that stays enabled until it fires. Ask of each action you are tempted to make fair: can the environment disable it, again and again, forever? Apply that question to `Retry` and to `Handle` separately, and write down which environment action does the disabling.

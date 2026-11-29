<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: the practice system

Three hints. Open one at a time, and try again after each. Hint 3 is nearly the answer, but never a whole formula.

### practice hint 1

Every environment move is its own action, and none of them is fair. Loss is a step that removes something from a set of things in flight; a retry is a step that puts it back. Read each gap's first line as the action's guard and its effect, and write the guard first.

### practice hint 2

Sentence 2 is about two variables at once: the provider's view, `acked`, and the shop's ledger, `credits`. Ask whether one state is enough to judge it. Sentence 3 is about the future, so it needs `~>`, and it goes in the `.live.cfg`.

### practice hint 3

Weak fairness asks for an action that stays enabled until it fires. Ask of each action you are tempted to make fair: can the environment disable it, again and again, forever? The provider's retry stays enabled until the timer fires. The shop's handler does not: the network can take its event away each time it is offered, so it needs the stronger kind. Nothing is fair to the customer or to loss.

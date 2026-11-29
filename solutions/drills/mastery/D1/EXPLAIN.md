<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# D1 · The fairness, argued

Self-graded: compare the argument you wrote above `Spec` with the two below. The reference `Spec` is `Init /\ [][Next]_vars /\ WF_vars(Next)`.

## A good justification

`WF_vars(Next)` stands for the keeper and the skippers together: nobody idles while some step of the lock is possible. It counts only steps that change something, so `Rest`, which changes nothing, never satisfies it.

It is enough for two reasons. First, until every boat is up, the standing orders always leave some real step possible: a waiting boat can enter an open lower gate, a full or finished chamber can be shut, filled, opened above, emptied and drained, and a low, empty, shut chamber can be opened for the next boat. Second, no endless run of real steps avoids moving a boat. Once the lower gate is open, the keeper may close it only when nobody is waiting or the chamber is full, and neither becomes true until a boat enters. Filling needs a boat in the chamber, and closing the upper gate needs the chamber empty, so every turn of the gates and the water moves at least one boat. Each boat moves at most twice, so the morning ends with every boat up.

## A weak justification

"`WF_vars(Next)` is enough because the standing orders leave the keeper one useful move at a time."

Why it is weak: even where it holds of the keeper's own moves, it says nothing about the boats' moves, which `Next` includes too (with the lower gate open and room in the chamber, any waiting boat may enter), and it skips the step that does the work: showing that no cycle of real steps leaves every boat where it is.

<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# D1 twin · The fairness, argued

Self-graded: compare the argument you wrote above `Spec` with the two below. The reference `Spec` is `Init /\ [][Next]_vars /\ WF_vars(Next)`.

## A good justification

`WF_vars(Next)` stands for the operator and the crew together: nobody idles while some step of the airlock is possible. It counts only steps that change something, so `Rest`, which changes nothing, never satisfies it.

It is enough for two reasons. First, until everyone is outside, the standing orders always leave some real step possible: a waiting crew member can enter through an open inner hatch, a full or finished airlock can be shut, pumped down, opened to space, emptied and refilled, and an empty, shut airlock full of air can be opened for the next person. Second, no endless run of real steps avoids moving someone. Once the inner hatch is open, the operator may close it only when nobody is waiting or the airlock is full, and neither becomes true until someone enters. Pumping down needs someone in the airlock, and closing the outer hatch needs it empty, so every turn of the hatches and the air moves at least one person. Each person moves at most twice, so the shift ends with everyone outside.

## A weak justification

"`WF_vars(Next)` is enough because the standing orders leave the operator one useful move at a time."

Why it is weak: even where it holds of the operator's own moves, it says nothing about the crew's moves, which `Next` includes too (with the inner hatch open and room in the airlock, anyone waiting may enter), and it skips the step that does the work: showing that no cycle of real steps leaves everyone where they are.

<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# D2 twin · The fairness, argued

Self-graded: compare the argument you wrote above `Spec` with the two below. The reference `Spec` has weak fairness on `PassOn(b)`, `Receive(b)`, `Solder(b)` and `Finish(b)` for every bench, and none on `Need` or `Manage`.

## A good justification

`Need` and `Manage` are choices. Nobody owes the café a broken joint, and a session in which nobody needs the iron is a real session; `MCSolderingIron.cfg` checks that the spec still allows it. The other four are routine, and each stands for something real: a volunteer with nothing to solder does not sit on the iron (`PassOn`), an iron on its way does arrive (`Receive`), a waiting volunteer with the iron picks it up (`Solder`), and the café's ten-minute rule ends every joint (`Finish`).

Weak fairness is enough because each routine step, once possible, stays possible until it happens or is overtaken by another routine step. `Solder(b)` is the one that matters: while a waiting volunteer has the iron, `Manage(b)` and `PassOn(b)` are disabled, so `Solder(b)` stays enabled and weak fairness forces it. `Receive(b)` and `Finish(b)` stay enabled because no other action touches them. `PassOn(b)` can be disabled by the holder finding a joint to solder, but that enables `Solder(b)`, which then stays enabled. So the iron leaves every bench after finitely many routine steps, reaches a waiting bench, and that volunteer either has found another way or solders. That is the promise, and also the iron going round.

`WF_vars(Next)` does not do it: a volunteer far from the iron can need it and manage without it for ever, and those steps keep `Next` busy while the iron sits still.

## A weak justification

"Weak fairness on everything except `Need` and `Manage`, because with it the liveness checks pass."

Why it is weak: a passing check shows that the fairness is enough in a model with four benches, not what each condition stands for or why the weak form suffices; the same sentence would defend strong fairness on every action, or weak fairness on `Manage`. (`MCSolderingIron.cfg` accepts weak fairness on `Manage`, because no behavior of this spec keeps `Manage` enabled for ever. It still claims that a waiting volunteer must give up, which nobody owes you.)

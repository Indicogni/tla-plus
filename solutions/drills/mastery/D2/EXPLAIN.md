<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# D2 · The fairness, argued

Self-graded: compare the argument you wrote above `Spec` with the two below. The reference `Spec` has weak fairness on `WheelOn(p)`, `Collect(p)`, `Water(p)` and `Done(p)` for every plot, and none on `Want` or `GiveUp`.

## A good justification

`Want` and `GiveUp` are choices. Nobody owes the allotment a wish to water, and a morning on which nobody wants the hose is a real morning; `MCHosepipe.cfg` checks that the spec still allows it. The other four are routine, and each stands for something real: a gardener with nothing to water does not stand holding the hose (`WheelOn`), a hose on its way does arrive (`Collect`), a waiting gardener with the hose turns the tap on (`Water`), and nobody waters for ever (`Done`).

Weak fairness is enough because each routine step, once possible, stays possible until it happens, or until a step at the same plot makes `Water(p)` possible instead. `Water(p)` is the one that matters: while a waiting gardener has the hose, `GiveUp(p)` and `WheelOn(p)` are disabled, so `Water(p)` stays enabled and weak fairness forces it. `Collect(p)` and `Done(p)` stay enabled because no other action touches them. `WheelOn(p)` can be disabled by the holder deciding to water, but that enables `Water(p)`, which then stays enabled. So the hose leaves every plot after finitely many routine steps, reaches a waiting plot, and that gardener either has given up or waters. That is the promise, and also the hose going round.

`WF_vars(Next)` does not do it: a gardener far from the hose can want and give up for ever, and those steps keep `Next` busy while the hose stands still; the hose stops going round, and a second gardener who waits meanwhile may wait for ever.

## A weak justification

"Weak fairness on everything except `Want` and `GiveUp`, because with it the liveness checks pass."

Why it is weak: a passing check shows that the fairness is enough in a model with four plots, not what each condition stands for or why the weak form suffices; the same sentence would defend strong fairness on every action, or weak fairness on `GiveUp`. (`MCHosepipe.cfg` accepts weak fairness on `GiveUp`: with the routine fairness in place, no behavior keeps `GiveUp` enabled for ever, so the condition rules nothing out. It is still an assumption nobody owes you, and if the hose ever stalled, it would make a waiting gardener give up, so `Liveness` would pass and hide the stall.)

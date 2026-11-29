<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP3 trace 1 · Answer

**1. Where it breaks.** In the loop, states 4, 5 and 6, repeated for ever. The nightly build is queued from state 2 on, and in every state of the loop it is still queued, never deploying. That is the whole counterexample: "queued, and never deploying afterwards". No finite part of the trace could show it, because after any finite stretch the nightly build might take the slot in the next step. That is why TLC prints a lasso, a stem (states 1 to 3) and a loop, and not a trace that ends.

**2. The loop's actions.** `Take("hotfix")` from 6 to 4 (and from 3 to 4 on the way in), `Finish("hotfix")` from 4 to 5, `Queue("hotfix")` from 5 to 6. Only the hotfix agent moves. It queues, takes the slot, deploys, gives the slot back, and queues again, every time before the nightly build takes its turn. (`./tla` prints the loop-back step as `Take("hotfix")`; the other rows show the action name without its argument.)

**3. Why weak fairness allows it.** `Take("nightly")` needs the nightly build queued and the slot free. In the loop that is true in states 5 and 6, and false in state 4, where the hotfix holds the slot. So the action is enabled again and again, but never continuously. `WF_vars(Take("nightly"))` says: if `Take("nightly")` is enabled continuously from some point on, it happens. Its premise is false in this behavior, so it demands nothing. The other fairness conditions are met too: `Take("hotfix")` and `Finish("hotfix")` keep happening, and `Finish("nightly")` is never enabled.

**4. The one-word change.** `SF` instead of `WF` on `Take`: `\A a \in Agents : SF_vars(Take(a)) /\ WF_vars(Finish(a))`. Strong fairness says: if the action is enabled infinitely often, it happens infinitely often. `Take("nightly")` is enabled in two of every three states of the loop, so strong fairness forbids the loop. `MCDeploySlot.sf.live.cfg` in this folder checks `NightlyDeploys` against that spec and finds no violation, with the nightly build reaching the slot. `MCDeploySlot.nightly.live.cfg` shows that strong fairness on `Take("nightly")` alone is enough for this property, which is about the nightly build only.

Not the fix: weak fairness on `Queue`. The hotfix queueing faster is the problem, not the cure; and nothing in the system promises that work keeps arriving. Also not the fix: rewriting `NightlyDeploys` until it holds.

**5. Why safety and deadlock say nothing here.** `OneAtATime` is about single states, and every state of this trace is a fine state: one deploy at a time. A deadlock is a state with no possible step; here some step is always possible. Starvation is neither. It is a behavior that keeps moving and never does the one thing it owes. Only a liveness property, checked in its own cfg, can see it.

If you said "state 4 is the bad state": you read the property as an invariant. State 4 also occurs in behaviors where the nightly build deploys straight after the hotfix finishes, and those behaviors satisfy `NightlyDeploys`.

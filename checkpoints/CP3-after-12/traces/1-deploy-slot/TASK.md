<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP3 trace · The deploy slot

**Time:** about 15 minutes. Answer on paper first; run TLC only to check.

`DeploySlot.tla` models two build agents, `"nightly"` and `"hotfix"`, that share one deploy slot. An agent queues for the slot when work arrives, takes the slot when it is free, deploys, and gives the slot back. The spec is fair to every `Take` and every `Finish`:

```tla
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A a \in Agents : WF_vars(Take(a)) /\ WF_vars(Finish(a))
```

`DeploySlot.cfg` checks the safety invariant `OneAtATime` and finds no violation. `DeploySlot.live.cfg` checks

```tla
NightlyDeploys == (pc["nightly"] = "queued") ~> (pc["nightly"] = "deploying")
```

and TLC reports it violated, with this trace. The action names are left out on purpose. After state 6, the next step leads back to state 4, and the behavior goes round that loop for ever. <!-- lint-allow: number reason=state numbers of the trace below, which matches generated/out for DeploySlot.live -->

| State | `pc["nightly"]` | `pc["hotfix"]` | `slot` |
|---|---|---|---|
| 1 | `"idle"` | `"idle"` | `"none"` |
| 2 | `"queued"` | `"idle"` | `"none"` |
| 3 | `"queued"` | `"queued"` | `"none"` |
| 4 | `"queued"` | `"deploying"` | `"hotfix"` |
| 5 | `"queued"` | `"idle"` | `"none"` |
| 6 | `"queued"` | `"queued"` | `"none"` |
| back to 4 | | | |

Read `DeploySlot.tla`, then answer:

1. Where is the property broken? A liveness property has no single bad step: say which part of the trace shows the break, and why no finite part of it could.
2. Which actions fire in the loop, and whose are they?
3. In which states of the loop is `Take("nightly")` enabled? Why does `WF_vars(Take("nightly"))` not rule this behavior out?
4. Change one word in `Spec` so that `NightlyDeploys` holds, without adding fairness to any action that has none.
5. The safety cfg passes, and TLC reports no deadlock. Why does neither of those facts settle the question this trace answers?

Then check your answers against the trace `./tla` prints, which names each action:

```sh
./tla check checkpoints/CP3-after-12/traces/1-deploy-slot
```

The second block, `DeploySlot.live.cfg`, has the trace. The answer is in `solutions/checkpoints/CP3-after-12/traces/1-deploy-slot/ANSWER.md`.

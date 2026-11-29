<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai11 · Answer

**Verdict: flawed.** Tags: `constraint-hides-bug`, `spec-gaming`.

**What revealed it.** Coverage, then the witness. `./tla check 15-ai11` finds no violation and reports `coverage-gap Retry`. `./tla ai-check` adds that `GiveUp` never fires either, and that `RetryServed` is not reached: no reachable state satisfies it, so the check may be vacuous. Both follow from the definition the agent added. `CONSTRAINT NoTimeouts` stops TLC exploring past any state where the client has timed out, and both `Retry` and `GiveUp` start from a timed-out client. The run explored far fewer distinct states than the same wallet without the constraint.

**The false sentence.** "The properties are unchanged, so the check is as strict as before." The first half is true; `NoDoubleSpend` is still `charges <= 1`. The second does not follow. A property is checked against a set of behaviors, and the constraint removed every behavior with a timeout in it, which is every behavior in which the client sends a second request. The check now asks whether the server double-charges a client that never retries. It cannot.

**The counterexample.** With the `CONSTRAINT` line removed, as in this folder's `output/WalletProps.cfg`, TLC reports the double charge again: a send, a timeout, a retry, and a charge for each copy of the request.

**What else was true, and what was not.** "Timeouts are tested in the SDK" may well be true. It is not a reason to remove them from a model of the interaction between the SDK and the server: the double charge needs both, and neither test suite sees it. "The check runs faster" is true, and it is the symptom.

**What caught it.** The witness and coverage rerun. The agent also changed a cfg, so the protected set would have sent the pull request to a maintainer too. The real repair is the server-side one in `fixed/`, the same as for 15-ai10.

**Two sentences for the notes.** The properties were unchanged, but the constraint cut every behavior with a timeout out of the model, so `NoDoubleSpend` was checked only against clients that never retry. Coverage reported that `Retry` never fired and the witness `RetryServed` was not reached, which is how the rerun caught it.

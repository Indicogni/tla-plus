<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-ai1 · Answer

**Verdict: flawed.** Tags: `property-not-configured`, `wrong-fairness`.

**What the message got wrong.** Its facts are true: TLC finds no violation of the three invariants with three tickets, every action fires, both helpers are reachable, and there is no deadlock. None of that is about progress. "Assign is enabled whenever a ticket is open" says a step is possible, not that it happens; "no deadlock" says some step is always possible, not that a useful one is taken. The claim "every open ticket is eventually assigned" is a liveness property, and the cfg has no `PROPERTY` line, so TLC never checked it. The message presents the claim as settled anyway.

**What revealed it.** Writing the claim down and checking it. With

```text
EveryTicketAssigned ==
    \A t \in Tickets : (status[t] = "open") ~> (status[t] = "assigned")
```

`Dispatcher.live.cfg` reports it violated against the assistant's `Spec`, with a trace that ends in stuttering: a ticket is still open, a step is possible, and nothing happens for ever. The spec is `Init /\ [][Next]_vars` with no fairness, so doing nothing is legal (lesson 09-04). On this run TLC even adds a warning that the counterexample "may be caused by the absence of a fairness constraint".

**Why the property is the right one.** The course's `MCDispatcher.cfg` checks the same property against `FairSpec == Spec /\ WF_vars(Next)` and finds no violation with three tickets, with every action firing and both helpers reached. So the property is not stricter than the claim: a dispatcher that does not stall assigns every ticket. `MCDispatcher.late.cfg`, where the technician may never close the last ticket, also passes, so the property does not demand that tickets be closed; `<>AllClosed` is false of that dispatcher. `MCDispatcher.stall.cfg`, a dispatcher that is reliable about the first ticket only, fails it, so the property is about every ticket; `<>Working`, satisfied by the first assignment, is true of it.

**The repair.** Add the assumption to `Spec`: `Spec == Init /\ [][Next]_vars /\ WF_vars(Next)`, and configure the property in its own cfg. The repaired files are in `fixed/`: `Dispatcher.cfg` keeps the assistant's invariants, and `Dispatcher.live.cfg` checks `EveryTicketAssigned`; TLC finds no violation in either with three tickets. The assumption is a claim about the real dispatcher (it never sits idle while a real step is possible: while a ticket waits and the technician is free, and while the technician holds a ticket to close), and a reviewer should ask whether it is true.

**Two sentences for the notes.** The message argued from "a step is enabled" and "no deadlock" to "every ticket is eventually assigned", but enabled steps need not be taken, and the spec allowed the dispatcher to do nothing for ever. Its cfg never named the liveness property; once it did, TLC returned a stuttering counterexample within a few states.

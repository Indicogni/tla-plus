<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP4 spec · Marking your fairness argument

The grader checks that your fairness is enough. It does not check that it is the least, or that you know what each condition stands for. That part you mark yourself, against this page, after the spec is graded. Each condition in the reference `Spec` is listed with the machine behind it and the real event that would break it. The twin's names are in brackets.

## The conditions

**`WF_vars(Resend(c))` (`Repeat(s)`): the client's retry timer.** While the client waits and no copy of its save is in flight, `Resend(c)` is a real step, and it stays one until it happens or the client hears an earlier ok: weak fairness says the timer fires. (While a copy is already in flight, sending it again leaves `net` as it was, so `<<Resend(c)>>_vars` is not enabled, and weak fairness asks nothing.) Without it, a behavior that loses the only copy and never sends again is allowed, and the editor waits for ever. *Breaks when:* the client gives up, for example a retry budget that runs out, or a tab the editor closes.

**`SF_vars(Receive(c))` (`Accept(s)`): the server's receive loop, together with a network that is never cut off for good.** `Receive(c)` is enabled only while a copy of the save is in flight and the server is up. Every loss disables it again, and so does the crash. In the behavior that matters it is enabled infinitely often but never continuously, and weak fairness asks nothing of an action like that: that is Mutant 4 (`mutants/M4`). Strong fairness says that a save offered again and again is taken sooner or later. That is two assumptions in one conjunct: the server keeps reading, and the network does not lose every copy for ever. *Breaks when:* a partition never heals. Then no save is confirmed from that point on, and a spec that still claimed `Liveness` would be lying.

**`WF_vars(Flush(c))` (`Commit(s)`): the server's write loop.** Once a save sits in memory and the crash budget is spent, nothing can take it out of memory except `Flush(c)`, so `Flush(c)` stays enabled until it happens. Weak fairness is enough. Before the budget is spent a crash can disable it, but only `MaxCrashes` times. *Breaks when:* the disk stays full, or the write loop hangs.

**`SF_vars(Hear(c))` (`Beep(s)`): the client's listener, over the same network.** The argument is the one for `Receive`: every lost ok disables `Hear(c)`, the server sends another after the next resend, and only strong fairness turns "offered again and again" into "heard". That is Mutant 5 (`mutants/M5`). *Breaks when:* the path back to the client is cut for good.

**`WF_vars(Restart)`: the supervisor.** After a crash, `Restart` stays enabled until it happens. Without it, a crashed server may stay down for ever: Mutant 6 (`mutants/M6`). *Breaks when:* the supervisor itself is gone, or it gives up after some number of restarts.

## The actions with no fairness

- **`Save(c)` (`Report(s)`):** nothing forces an editor to press save. The promise is about editors who do. Fairness here would claim that everyone saves sooner or later, which is a claim about people.
- **`Lose(m)` (`Drop(p)`):** fairness on loss would force messages to be lost. The network assumption you need is not that losses happen; it is that they do not win for ever, and it lives in the strong fairness on the two receiving steps.
- **`Crash` (`Crash`):** weak fairness on `Crash` would rule out every behavior in which the server never crashes. With a budget of one, it would force exactly one crash. A crash is something you survive, not something you assume.

The crash budget is an assumption too. A server that may crash for ever can crash straight after every restart while the network loses each copy sent while it was down. Then it is never up with a save to take, and no fairness on these steps helps: `crashes/UnboundedCrashes.cfg` drops the budget, puts strong fairness on all five machines, and TLC reports `Liveness` violated. So the model says the crashes stop. Say so when you report the result.

## A good answer and a weak answer

**A good answer:** "Weak fairness on `Resend` is the retry timer, which keeps firing while the client waits; it fails if the client gives up. Strong fairness on `Receive` and `Hear` is the server's receive loop and the client's listener, over a network that loses messages but is never cut off for good: each step is enabled whenever a copy is in flight, and every loss disables it, so weak fairness would ask nothing. A partition that never heals breaks it, and then no promise holds. Weak fairness on `Flush` is the write loop; once the crash budget is spent, a buffered save stays flushable until it is written. Weak fairness on `Restart` is the supervisor. `Save`, `Lose` and `Crash` get nothing: editors need not save, and fairness on loss or crash would force failures instead of surviving them. TLC checked this with two clients and one crash."

**A weak answer:** "WF on the timers, SF where WF failed, nothing on the bad stuff." It names no mechanism, gives no reason why weak fairness fails on the receiving steps, and says nothing about what in the real world would break each assumption.

**Also weak:** "Strong fairness on everything, because it passes." Extra fairness passes the grader, which checks only that you have enough. Strong fairness on `Lose` claims that losses keep happening, and strong fairness on `Save` claims that every editor saves. Chapter 10 showed what too much fairness hides: lesson 10-04.

Mark yourself right if you named a mechanism for each of the five conditions, said why the two receiving steps need strong fairness, and said why `Save`, `Lose` and `Crash` get none.

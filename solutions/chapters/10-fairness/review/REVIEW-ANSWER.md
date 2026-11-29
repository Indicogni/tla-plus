<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-review · Answer

**The flaw.** The quantifier is inside the fairness. `WF_vars(\E r \in Regions : Forward(r))` is one condition about one action, "forward from some queue". It is met whenever the relay keeps forwarding from *any* queue. So the relay may forward from one region's queue for ever while the other region's batch waits, as long as the busy region keeps getting new mail. That is the incident the teammate wanted to rule out.

**How TLC shows it.** `MailRelay.cfg` reports `Delivered` violated with a lasso, not a stutter. In the loop, one region's batch is pending in every state, while the other region's queue is filled by `Enqueue` and emptied by `Forward`, again and again. The relay never stops, so the teammate's fairness is satisfied in every turn of the loop. The waiting region's `Forward` is enabled the whole time and never taken, because the fairness never asked for that region's step in particular. This is lesson 10-02's last fold: where the quantifier sits is the difference between "the system makes progress" and "every part of it does".

**Why the teammate's first fix looked right.** The first counterexample was a stutter: the relay stopped. Weak fairness on "forward from some queue" rules out stopping, so the obvious lasso went away. The teammate did not rerun the cfg, so the second lasso, which needs favouritism instead of stopping, was never seen.

**The fix.** Move the quantifier outside: `\A r \in Regions : WF_vars(Forward(r))`, one weak fairness condition per region. A region whose queue stays non-empty has its `Forward` continuously enabled (nothing but its own `Forward` empties it), so weak fairness forces that step, whatever the other queue does. Weak fairness is enough; strong fairness would claim more than the relay worker needs to provide. There is still no fairness on `Enqueue`. The solution's `MailRelay.tla` makes this change and its comment says what each condition promises; TLC finds no violation of `Delivered`, with every action firing and `BothWaiting` reached.

**The assumption behind the fix.** Per-region fairness is a claim about the relay worker: it does not keep serving one queue while another stays non-empty. A worker that always drains the busiest queue first does not keep that promise. A round-robin over regions does.

**A review comment.**

> The fairness line puts the `\E` inside `WF`, so it only promises that the relay forwards from some queue, and TLC finds a lasso where one region's batch waits for ever while the other region keeps being served. I found it by rerunning `MailRelay.cfg` after the fairness change: the counterexample is a loop of real steps, not the stall from the first run. Please move the quantifier outside, `\A r \in Regions : WF_vars(Forward(r))`, which matches the comment, and make sure the worker's queue selection (round-robin, say) actually keeps that per-region promise.

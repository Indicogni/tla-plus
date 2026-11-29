<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo: password reset links

*To the teammate who asked why I spent a week on a form with one field.*

## What I checked

The reset flow has four rules the product owner signed: a link changes the password at most once, a new link kills the old one, only a working link changes the password, and no link works forever. I wrote a small model of the flow: two links, two browser tabs, and email that may be late, reordered or lost. TLC explored every state that model can reach and every step between them. It checked the invariants in each state, the "only a working link" rule on each step, and "no link works forever" on every infinite behavior allowed by weak fairness on expiry.

## What the check found

Not a bug in today's code. It found the bug our first design had, and the one the data-layer port nearly brought back. If the handler loads the row, checks it in application code and then saves, two tabs can both read "live" before either writes, and one link changes the password twice. `./tla check capstones/essentials/example/MCTwoStepReset.cfg` reports `invariant AtMostOnce violated`.

What prevents it in our code is a single conditional `UPDATE`, and the contract now says so. The other three rules each catch a bug I wrote on purpose: a dropped "kill older links" query, a check for "not used" instead of "live", and a lifetime that starts when the email arrives.

## What the result means

TLC found no violation of `TypeOK`, `AtMostOnce`, `OneLiveLink` or `OnlyLiveLinksWork` in the model with `MaxLinks = 2` and `Tabs = {a, b}`, in which every action fired and both witnesses were reached: the newest link working after the old one died, and two tabs racing on one link with one changed and one refused (`ResetLinksProps.cfg`). With weak fairness on expiry it found no violation of `LinksDie` (`ResetLinksProps.live.cfg`). Without that fairness `LinksDie` fails (`.nofair.live.cfg`), so something real must age links. `MCClockOnArrival.cfg` shows that starting the clock on delivery is not enough, which is why the contract requires the expiry time to be stored when the link is created.

That is a statement about a model. It says nothing about token guessing, who reads the email, the database's isolation level, or three tabs. `DECISIONS.md` lists all of it.

## The AI step

An agent ported the handler. It rewrote `Accept` in the spec as a load and a save, which is the first bug again with a better comment. Its own run passed, because it had also added a constraint allowing one tab at a time to its cfg and removed the witness that needs two. It said so, politely; I would not count on that next time. Our unchanged cfg on its spec reports `invariant AtMostOnce violated`.

What caught it: two protected files changed (the spec and a cfg), and a witness went missing. A probe in `solutions/capstones/essentials/impl/agent-handoff/` confirms that under the constraint no race between two tabs is explored past its first state. What our checks cannot catch: whether the real code has the race. That is the two-tab test in `CONTRACT.md`. What I tightened: a `CONSTRAINT` or a shorter witness line is now a change to the contract.

## What I would do next

Run the two-tab test against staging at production isolation, a few thousand times. If this flow changes again, log the handler's decisions and check the logs against the spec, which checks every logged run against every rule. It still sees only the runs that happened.

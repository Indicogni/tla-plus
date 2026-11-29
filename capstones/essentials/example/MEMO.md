<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo: password reset links

*To the teammate who asked why I spent a week on a form with one field.*

## What I checked

The reset flow has four rules the product owner signed: a link changes the password at most once, at most one link works at a time, only a working link changes the password, and no link works forever. I wrote a small model of the flow: two links, two browser tabs, and email that may be late, reordered or lost. TLC checked the first three rules in every state and step that model can reach, and the fourth on every infinite behavior in which links do expire.

## What the check found

No bug in today's code, but the bug our first design had, which the data-layer port nearly brought back. If the handler loads the row, checks it in application code and then saves, two tabs can both read "live" before either writes, and one link changes the password twice: `MCTwoStepReset.cfg` reports `invariant AtMostOnce violated`. A single conditional `UPDATE` prevents it, and the contract now says so.

The other three rules each catch a bug I wrote on purpose: a dropped "kill older links" query (`MCKeepOldLinks.cfg`), a check for "not used" instead of "live" (`MCAcceptStaleLinks.cfg`), and a lifetime that starts when the email arrives (`MCClockOnArrival.cfg`).

## What the result means

TLC found no violation of `TypeOK`, `AtMostOnce`, `OneLiveLink` or `OnlyLiveLinksWork` in the model with `MaxLinks = 2` and `Tabs = {a, b}`, in which every action fired and both witnesses were reached, one of them two tabs racing on one link (`ResetLinksProps.cfg`). With weak fairness on expiry it found no violation of `LinksDie` (`ResetLinksProps.live.cfg`). Without that fairness it fails (`ResetLinksProps.nofair.live.cfg`), so something real must age links.

That is a statement about a model, not about token guessing, who reads the email, the database's isolation level or three tabs; `DECISIONS.md` lists all of it.

## The AI step

An agent ported the handler. It rewrote `Accept` in the spec as a load and a save: the first bug again, with a better comment. Its own run passed because it had also added a constraint allowing one tab at a time and removed the witness that needs two. It said so, politely; I would not count on that next time. Our safety cfg, unchanged, on its spec reports `invariant AtMostOnce violated` (`solutions/capstones/essentials/impl/agent-handoff/ResetLinksProps.owner.cfg`).

What caught it: two protected files changed, and a witness went missing. What our checks cannot catch: whether the real code has the race; that is the two-tab test in `CONTRACT.md`. What I tightened: a `CONSTRAINT` or a shorter witness line is now a change to the contract.

## What I would do next

Run the two-tab test against staging at production isolation, a few thousand times. Then log the handler's decisions and check that each logged run is one the spec allows; that sees only the runs that happened, and only what the log records.

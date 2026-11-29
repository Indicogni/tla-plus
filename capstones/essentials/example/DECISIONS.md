<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions: password reset links

Every choice that limits what the checks in this folder mean.

## Abstractions

| What I left out or simplified | Why it is safe to leave out | What bug it could hide |
|---|---|---|
| The token's bytes: a link is a number `1..MaxLinks` | the sentences are about which link, not how it is spelled | a guessable or reused token |
| The password: only a count, `changes[n]` | the sentences care how often and when it changes, not to what | a reset that stores the wrong password |
| Time: no clock, only an `Expire(n)` step that can happen at any moment while a link is live | any real lifetime is some point in that window, so every real expiry is a behavior of the model | a link that expires a second too late or too early |
| "Replaced" and "expired" are both `"dead"` | the handler treats them the same: not live means refuse | a requirement that tells the user *why* (that would need two values) |
| Reading the email and pressing the button: one step, `Submit` | nothing the server sees happens between them | none I can find; written down so a reviewer can disagree |
| One account | links of different accounts share no row | a query that kills other accounts' links (a missing `WHERE`) |
| The mail system: `Deliver(n)` can happen for any created link, in any order, or never | that is the whole of what email promises about timing | who opens the email. Mail read by someone other than the owner (a forwarded email, a shared inbox, an attacker who holds the mailbox), or a link scanner or preview that opens the link and consumes the token if the request changes state. Who clicks is out of scope (`CONTRACT.md`) |
| The handler: `Accept` and `Refuse` each one atomic step | this is a requirement on the code, written into `CONTRACT.md` | exactly the race in `TwoStepReset`, if the code does not provide it |

## Added for checking

| What I added | Why | What it changes |
|---|---|---|
| `raced`, a history variable: the links two tabs have waited on at the same moment | a witness has to need the race, and a state cannot remember that the race happened (`PROPERTIES.md`, "Why a history variable") | nothing any action does: no guard reads it. It adds states, because two states that differ only in `raced` are counted apart |

## Bounds

| Constant | Value in the cfg | Why it is big enough |
|---|---|---|
| `MaxLinks` | 2 | the smallest number at which sentence 2 means anything. With one link, `OneLiveLink` holds in every state and no link is ever replaced, so `MCKeepOldLinks` and the replaced-link traces of `MCAcceptStaleLinks` could not fail. `NewestLinkWorks` also needs link 1 dead before link 2 works |
| `Tabs` | `{a, b}` | the smallest set that can race. `RaceHandled` is reached only when two tabs have waited on the same link at the same moment, and both have had their answer |

Not checked: three links, three tabs. I expect nothing new from either, but I have not run them, and I have no argument that a third tab cannot matter: three handlers can interleave in ways two cannot. That expectation is the small-scope claim, and it is only a claim.

## The environment

| Misbehaviour | How the model allows it |
|---|---|
| mail lost | `Deliver(n)` never happens; nothing is fair to it |
| mail late or reordered | `Deliver(n)` for any created link, in any order, at any time, including after a newer link exists |
| mail duplicated | harmless by shape: `inbox` is a set |
| user clicks an old link | `Submit(t, n)` for any delivered link, live or not |
| user opens two tabs | `Tabs` has two values; each tab can submit while the other waits |
| a link expires mid-request | `Expire(n)` can happen between `Submit` and the handler's answer |

## Fairness

| Assumption | The real mechanism behind it | What breaks if that mechanism fails | The cfg that fails without it |
|---|---|---|---|
| `WF_vars(Expire(n))` for each link | the expiry time is stored at creation and compared with the server's clock on every request, so a live link's age keeps growing whether or not anyone looks | if the lifetime starts on some event that may never happen (delivery, first click), a link can stay live forever: `ClockOnArrival` | `ResetLinksProps.nofair.live.cfg` |

Nothing is fair to the user, to the mail system or to the tabs. A user may never click, and that is allowed.

`Expire` is an environment action with fairness on it, and the named mechanism is the server's clock. Because `Expire(n)` is enabled exactly while link `n` is live, `LinksDie` follows from this assumption; what checking it still buys is in `PROPERTIES.md`, "`LinksDie` follows from its own assumption".

## Deadlock

Deadlock checking is on in every cfg. The model never stops by design: until every link exists and its email has arrived, `Request` or `Deliver` is enabled; after that a tab can always submit a delivered link, get an answer, close and do it again. So a deadlock report would be a real stuck state.

## Constraints

No cfg in this folder has a `CONSTRAINT`. A constraint removes states, and with them any bug that needs those states; TLC still checks invariants in a state that breaks the constraint, but explores nothing beyond it. If one is ever added, rerun every witness under it, and write here what it removes.

## What is not verified

- Anything in "Out of scope" in `CONTRACT.md`: tokens, attackers, who opens the email, rate limits, sessions, email content, other accounts. A mail scanner that follows every link would use up the token before the user clicks if opening the link changed anything; `CONTRACT.md` says only the `POST` may, and nothing here checks that the code agrees.
- That the real handler's `UPDATE` is atomic at the database's isolation level. The spec assumes it; the two-tab test samples it.
- That production's expiry uses the creation time. The contract requires it; nothing here checks the code.
- More than two links or two tabs (see Bounds).
- Refinement, symmetry and validation of real code against the spec: outside the essentials track.

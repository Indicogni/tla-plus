<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: password reset links

What the reset handler must do, and how anyone, human or agent, can tell whether it does. This is the version after the AI step; the line it added is marked.

## What the system does

A user asks for a reset link for one account. The server creates a link, marks every older link for that account dead, and emails the new one. Mail may arrive late, out of order or never. The user opens a delivered link in one or more browser tabs and submits a new password. The server changes the password only if that link is live at the moment it answers, and the same answer marks it used. A link that is not used dies when its lifetime runs out. The owner's sentences are in `PROPERTIES.md`.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| `ResetLinks.tla` | the spec: every behavior the reset flow may have | the owner |
| `ResetLinksProps.tla` | the properties and witnesses | the owner |
| `*.cfg`, `MC*.tla`, the mutant modules | the checks: what is checked, with which constants, which witnesses, which mutants | the owner |
| `CONTRACT.md`, `DECISIONS.md` | this file and the limits | the owner |
| the handler, the data layer, the mail job | an implementation | the implementer |

A change to any row but the last needs the owner's review on its own, even inside an implementer's pull request. That includes a `CONSTRAINT` line, a shorter `@witness` line, or a new definition in `ResetLinks.tla` that a cfg uses. *(Added after the AI step: the agent rewrote `Accept` in `ResetLinks.tla`, added a `CONSTRAINT` and dropped a witness, and "the cfgs are the owner's" did not say clearly enough that the last two count.)*

## Interface

| Request or event | Allowed when (in `ResetLinks.tla`) | Effect | Spec action |
|---|---|---|---|
| `POST /reset-request` | the account has fewer than `MaxLinks` links in the model; no limit in production | new live link; every older live link dead, in the same transaction | `Request` |
| mail delivered | the link exists | the email is in the inbox | `Deliver(n)` (not ours: the mail system) |
| link lifetime passes | the link is live | the link is dead | `Expire(n)` |
| `POST /reset` with a token | a tab has the email open | the request reaches the handler | `Submit(t, n)` |
| the handler answers yes | the link is live **when the handler decides** | link used and password changed, in one step | `Accept(t)` |
| the handler answers no | the link is used, replaced or expired | nothing changes | `Refuse(t)` |
| the user closes the tab | after an answer | none on the server | `Close(t)` |

Where a comment in the spec and a formula disagree, the formula is the contract. The spec's `raced` is a history variable kept for a witness; no implementation needs it.

## Properties the implementation must keep

- `AtMostOnce`: a link changes the password at most once.
- `OneLiveLink`: at most one link per account is live.
- `OnlyLiveLinksWork`: a step that changes the password uses a link that is live at that moment.
- `LinksDie`: every live link is eventually used or dead, given the clock below.

## What the implementation may assume, and what it must provide

| The spec assumes | So the implementation must |
|---|---|
| `Accept` is one atomic step | decide and write in one statement: an `UPDATE` that sets the link used only where it is still live and unexpired, and change the password in the same transaction only if exactly one row changed. A load, a check in application code, then a save is two steps, and `MCTwoStepReset.cfg` shows what two steps allow |
| `Request` kills older links in the same step | insert the new link and mark older live links dead in one transaction |
| weak fairness on `Expire`: a live link's age keeps growing | store the expiry time when the link is created, and compare it with the server's clock on every request. Never start the clock on delivery: `MCClockOnArrival.cfg` shows the link whose email never arrives |

## Acceptance

A build is accepted when all of these pass:

1. `./tla check capstones/essentials/example/ResetLinksProps.cfg` and `ResetLinksProps.live.cfg`, unchanged: no violation, every action fired, every witness reached.
2. Three tests, each derived from a counterexample, run against the real handler and a real database at its production isolation level:
   - **two tabs** (`MCTwoStepReset`): submit the same token from two concurrent requests, released together. Exactly one succeeds; the password changes once. Repeat it many times.
   - **replaced link** (`MCKeepOldLinks`, `MCAcceptStaleLinks`): request twice, submit the first token. Refused.
   - **lost mail** (`MCClockOnArrival`): create a link and deliver no email. Once the lifetime has passed, submit its token directly. Refused.
3. Any change to a protected file is reviewed on its own, and the reviewer reruns the first acceptance check and compares the witness and coverage lines with the previous run.

Acceptance covers the model's two links and two tabs, and the runs the tests made. It does not cover every interleaving of the real code: the tests sample them. Checking the code's own logs against the spec (chapter 14's trace validation) would cover more, and is not done here.

## Out of scope

Token generation and guessing, an attacker who has the email, who opens the email (a forwarded email, a shared inbox, a mail scanner that follows links), rate limits on requests, what happens to existing sessions after a reset, the email's content, other accounts. A change to any of these is a change to the contract. One rule follows from the scanner case even so: opening the link (`GET`) must change nothing on the server; only `POST /reset` may.

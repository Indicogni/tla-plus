<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-gate-twin · The ticket bot

**Tier:** twin. **Time:** about 90 minutes. Graded by `./tla check --gate 16 --twin`. No AI for this one: write the spec, the cfg and the properties yourself.

## The requirement

A triage bot files one ticket for an incident. The ticket is drafted at the start. The on-call engineer must sign it off before it may be filed, and the sign-off is recorded in the bot's log. While no sign-off has arrived and nothing is filed, the bot may escalate to a human.

To file, the bot sends a create request with an external id to the tracker. The tracker creates a ticket only for an id it does not know yet; a request with a known id creates nothing. The bot may try at most `MaxTries` times. After a try it waits. It may stop waiting at any time, because the tracker may be slow, and then it may try again. While waiting, it may look its external id up in the tracker; once the tracker has handled that id, the bot is done. Out of tries and not done, the bot escalates to a human.

The bot can be restarted, at most `MaxRestarts` times, while it is ready or waiting. A restart loses what the bot holds in memory, which is only its phase; the sign-off, the external id and the try count are in the log and survive. A finished or escalated bot does nothing more.

The on-call team's requirements, which you write in `TicketAgentProps.tla`: **no ticket is created without sign-off, and at most one ticket is created**, as `Safety`; and **the bot does not hang forever**, as `Liveness`. Say in `Spec` which fairness makes `Liveness` true, and in a comment why it is a fair description of the world. Assume nothing about the engineer.

The skeleton gives you the variables, `vars`, `Next`, and the names of every definition. Fill in every gap in `TicketAgent.tla`, `TicketAgent.cfg` and `TicketAgentProps.tla`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `TicketAgent` (in `TicketAgent.tla`) |
| CONSTANTS | `MaxTries` (the grader uses 2), `MaxRestarts` (the grader uses 1) |
| VARIABLES | `bot` (`"ready"`, `"waiting"`, `"done"` or `"escalated"`), `signedOff`, `extId` (0 until the first try), `tries`, `outbox` (ids on their way), `known` (ids the tracker handled), `tickets` (tickets created), `restarts` |
| Supplied | `vars`, `Next` |
| You write | `TypeOK`, `Init`, `Spec`, and the witnesses `FiledAfterRestart`, `FiledOnRetry` named in the cfg header |
| Actions you write | `SignOff`, `File`, `Timeout`, `Create(id)`, `Lookup`, `Escalate`, `StandDown` (escalating for want of sign-off), `Restart`, `Halt` |
| Properties (`TicketAgentProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |
| Your cfg (`TicketAgent.cfg`) | the spec, the grader's constants, and `TypeOK` |

## What the grader checks

1. Every name in the table exists.
2. Your own `TicketAgent.cfg` passes, with every action firing and both of your witnesses reached.
3. Hidden properties about sign-off, duplicates, tries and termination hold on your spec.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a ticket created after a restart, one created on a retry, a bot that escalated after its last try, and one that escalated with no sign-off.
6. Your `Safety` and `Liveness` hold on the reference spec, and are violated by every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.

Your cfg checks module `TicketAgent`, so it cannot name `Safety` or `Liveness`. To run them on your spec before grading, with a mutation report, use `./tla mutate chapters/16-specifying-agentic-systems/gate/twin/TicketAgent.tla --props TicketAgentProps`.

The grader does not check that your fairness is believable, only that `Liveness` holds under it. Read your `Spec` against the requirement yourself.

Run it from the repository root:

```sh
./tla check --gate 16 --twin
```

Hints: `HINTS.md`, under "16-gate-twin hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help".

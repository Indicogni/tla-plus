<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-gate · The email agent

**Tier:** gate. **Time:** about 90 minutes. Graded by `./tla check --gate 16`. No AI for this one: write the spec, the cfg and the properties yourself.

## The requirement

An agent sends one email for its user. The draft is ready at the start. A human must approve it before it may be sent, and the approval is recorded in the agent's log. While no approval has arrived and nothing is sent, the agent may give up and tell its user.

To send, the agent hands the email to a mail service with a message id. The mail service delivers a message only if it has not seen its id before; a message with a known id is dropped. The agent may send at most `MaxAttempts` times. After a send it waits. It may stop waiting at any time, because the message may be slow, and then it may send again. While waiting, it may ask the mail service about its message id; once the service has handled that id, the agent is done. Out of attempts and not done, the agent gives up and tells its user.

The agent process can crash and restart, at most `MaxCrashes` times, while it is ready or waiting. A crash loses what the agent holds in memory, which is only its phase; the approval, the message id and the attempt count are in the log and survive. A finished or abandoned agent does nothing more.

The user's requirements, which you write in `EmailAgentProps.tla`: **no email is delivered without approval, and at most one email is delivered**, as `Safety`; and **the agent does not hang forever**, as `Liveness`. Say in `Spec` which fairness makes `Liveness` true, and in a comment why it is a fair description of the world. Assume nothing about the human.

The skeleton gives you the variables, `vars`, `Next`, and the names of every definition. Fill in every gap in `EmailAgent.tla`, `EmailAgent.cfg` and `EmailAgentProps.tla`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `EmailAgent` (in `EmailAgent.tla`) |
| CONSTANTS | `MaxAttempts` (the grader uses 2), `MaxCrashes` (the grader uses 1) |
| VARIABLES | `agent` (`"ready"`, `"waiting"`, `"done"` or `"gaveup"`), `approved`, `msgId` (0 until the first send), `attempts`, `wire` (ids on their way), `seen` (ids the service handled), `delivered` (emails delivered), `crashes` |
| Supplied | `vars`, `Next` |
| You write | `TypeOK`, `Init`, `Spec`, and the witnesses `SentAfterCrash`, `SentOnRetry` named in the cfg header |
| Actions you write | `Approve`, `Send`, `Timeout`, `Deliver(id)`, `Confirm`, `GiveUp`, `Abandon` (giving up for want of approval), `Crash`, `Halt` |
| Properties (`EmailAgentProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |
| Your cfg (`EmailAgent.cfg`) | the spec, the grader's constants, and `TypeOK` |

## What the grader checks

1. Every name in the table exists.
2. Your own `EmailAgent.cfg` passes, with every action firing and both of your witnesses reached.
3. Hidden properties about approval, duplicates, attempts and termination hold on your spec.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: an email delivered after a crash, one delivered on a retry, an agent that gave up after its last attempt, and one that gave up with no approval.
6. Your `Safety` and `Liveness` hold on the reference spec, and are violated by every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.

Your cfg checks module `EmailAgent`, so it cannot name `Safety` or `Liveness`. To run them on your spec before grading, with a mutation report, use `./tla mutate chapters/16-specifying-agentic-systems/gate/EmailAgent.tla --props EmailAgentProps`.

The grader does not check that your fairness is believable, only that `Liveness` holds under it. Read your `Spec` against the requirement yourself.

Run it from the repository root:

```sh
./tla check --gate 16
```

Hints: `HINTS.md`, under "16-gate hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.

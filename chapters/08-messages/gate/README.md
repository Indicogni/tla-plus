<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-gate · Notifications, at least once

**Tier:** gate. **Time:** about 75 minutes. Graded by `./tla check --gate 08`. No AI for this one: write the spec and the property yourself.

## The requirement

A server delivers push notifications to one phone. The network between them, in both directions, may lose, duplicate and reorder messages.

The server starts with every notification in `Notes` waiting to go out. It sends a waiting notification to the phone, and keeps sending it, as often as it likes, until an acknowledgement for that notification comes back. Then it stops sending that one.

When a copy of a notification reaches the phone for the first time, the phone displays it, records that it has, and sends an acknowledgement. When a copy of a notification it has already displayed reaches the phone, the phone displays nothing and sends the acknowledgement again, in case the first was lost.

The product owner's requirement, which you write as `Safety`: **a user never sees the same notification twice, and the server never gives up on a notification the user has not seen.** Turning that sentence into a formula over the five variables is your job.

The skeleton gives you the constant, the variables, `vars`, `Finished`, `Next`, `Spec` and the witness `AllShown`. You write `TypeOK`, `Init` and the four action bodies in `Notifier.tla`, and `Safety` in `NotifierProps.tla`. Do not rename anything. Model the network as the chapter did: sets, with nothing ever taken out.

## Required interface

| Item | Value |
|---|---|
| Module | `Notifier` (in `Notifier.tla`) |
| CONSTANTS | `Notes`, the notifications (the grader uses the model values `{n1, n2}`) |
| VARIABLES | `unacked`, `net`, `acks`, `seen`, `shown` (meanings in the skeleton's comments) |
| Supplied | `vars`, `Finished`, `Next`, `Spec`, `AllShown` |
| You write | `TypeOK`, `Init` |
| Actions you write | `Send(n)`, `Deliver(n)`, `Redeliver(n)`, `HandleAck(n)`, each for a notification `n` |
| Property (`NotifierProps.tla`) | `Safety`, a state predicate |

## One thing to expect

Expect this; do not fix it. In this model `Redeliver` never changes the state: the first acknowledgement is still in its set, because nothing is ever taken out of a set network (08-02). Write it anyway, as the requirement describes it. It matters once loss is explicit and fairness insists that messages arrive, which is chapter 10's business. `Finished`, supplied, is the step that repeats the last state once there is nothing left to send, so the end of a run is not a deadlock.

## What the grader checks

1. Every name in the table exists.
2. Your own `Notifier.cfg` passes, with every action firing and `AllShown` reached.
3. Hidden invariants about display, acknowledgement and resending hold on your spec, among them the reference's own type invariant, a check that every run starts as the requirement says, a check that the phone displays only notifications that were sent, and a check that your `TypeOK` rejects a value of the wrong kind in each variable (a count below zero included).
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: everything displayed and acknowledged, a notification displayed but not yet acknowledged, and two notifications in flight before either is displayed.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named, with the lesson to revisit.

The grader does not check liveness: nothing here says a notification is eventually displayed. That needs fairness, and chapter 10.

Run it from the repository root:

```sh
./tla check --gate 08
```

Hints: `HINTS.md`, under "08-gate hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.

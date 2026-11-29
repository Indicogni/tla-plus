---
id: 13-01
title: 2PC and the coordinator crash
minutes: 44
track: core
lab: none
recall: [12-02-b, 10-05-a, 08-02-a]
skills: [hostile-env, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 12-02 (why each participant multiplies the state count), one from 10-05 (where fairness comes from) and one from 08-02 (loss and duplication for free). All three come back in this lesson.

## COMMIT

A trip booking needs an airline seat and a hotel room, or neither. Two-phase commit is the textbook answer. Each participant votes. A participant that can do its share votes yes; one that cannot aborts on the spot. The coordinator counts the votes, writes its decision to disk, and announces it. Every message goes into a set (chapter 08), so it can arrive late, twice, or not yet.

`specs/TwoPhaseCommit.tla` adds one thing the textbook diagram leaves out: the coordinator can crash, and in this module it never comes back. The claim to check is `Consistent`: no participant commits while another aborts.

```tla
Consistent ==
    \A p, q \in Participants : ~(part[p] = "committed" /\ part[q] = "aborted")
```

```commit
id: a
kind: choice
prompt: TLC checks TwoPhaseCommit.cfg with two participants, invariants TypeOK and Consistent, and deadlock checking on. The coordinator may crash at any moment. What does it report?
choice: x | No error. The crash only delays things, and every booking still ends. | misc=assumes-impossible
choice: y | Consistent is violated: the crash leaves one participant committed and the other aborted. | misc=blocking-is-inconsistency
choice: z | A deadlock: somebody is waiting, and nothing can ever answer them. | correct
feedback: x | Ending needs the decision to reach every participant who voted yes. If the coordinator crashes before deciding, nobody else can decide for it. TLC reports the state where that leaves someone.
feedback: y | A crash is quieter than that. It stops the coordinator before or after it decides; it never sends half a decision. What it leaves behind is a participant waiting, not two participants disagreeing.
```

```commit
id: b
kind: choice
prompt: TwoPhaseCommit.safety.cfg runs the same model with deadlock checking off. Does Consistent hold in every reachable state, the blocked ones included?
choice: x | Yes. Blocked participants are stuck, but none of them disagrees. | correct
choice: y | No. A blocked participant eventually times out and aborts, while the other one commits. | misc=unlisted-step-allowed
choice: z | TLC cannot say: with deadlock checking off it does not visit the blocked states. | misc=deadlock-off-skips-states
feedback: y | Read the actions again: no action lets a participant that voted yes abort on its own. If you added one, TLC would find the disagreement at once.
feedback: z | CHECK_DEADLOCK FALSE changes what TLC reports, not where it looks. Every reachable state is still visited and every invariant still checked in it, the blocked ones included.
```

## LAB

Run the chapter's first model:

```sh
./tla check chapters/13-distributed-systems/specs/TwoPhaseCommit.cfg
```

:::expected 13-distributed-systems/specs/TwoPhaseCommit

:::reveal a
TLC reports a deadlock: a trace of {{fact 13-distributed-systems/specs/TwoPhaseCommit trace_states}} states that ends where no step is possible. In the last state the coordinator is down, no decision is on its disk, and at least one participant has voted yes and is waiting. `Finished`, a step that changes nothing once everyone has decided, makes a completed booking a designed end, so a deadlock here means somebody is still waiting.
:::

Then the same model with deadlock checking off:

```sh
./tla check chapters/13-distributed-systems/specs/TwoPhaseCommit.safety.cfg
```

:::expected 13-distributed-systems/specs/TwoPhaseCommit.safety

:::reveal b
No violation of `Consistent` in {{fact 13-distributed-systems/specs/TwoPhaseCommit.safety distinct}} distinct states, and the witness `StuckPrepared` is reached: TLC did visit the blocked states, and in none of them do two participants disagree. Two-phase commit is safe when its coordinator crashes. It is not live.
:::

## REASON

If you picked "Consistent is violated", you expected a crash to do damage. It does something quieter, and for the person holding the hotel room, worse: nothing, for ever.

Read the deadlock as a story. Both participants are working. One votes yes, and maybe the other does too. The coordinator crashes before it has written a decision. Now look at a participant that voted yes. It may not commit: it has no idea whether the other participant voted yes. It may not abort either.

:::fold Write something before opening: the flight voted yes and the coordinator is down. Why can't the flight give up after a while and abort?
Because it cannot tell a dead coordinator from a slow one. A slow coordinator may already have counted every yes, written "committed", and sent the commit message, which the hotel has read. If the flight aborts now, the hotel holds a room for a trip with no seat. The yes vote was a promise to do whatever the coordinator decides, and a promise you can withdraw when it gets inconvenient is not a promise.
:::

:::fold Write something before opening: the spec has an action `Finished` that changes nothing at all. Why does it need one?
Without it, a booking where everyone has decided would end, sooner or later, in a state with no successor, and TLC would report it as a deadlock, as it reports the blocked state. You could not tell the happy ending from the stuck one. TLC's deadlock check asks one question of each state: does `Next` allow a step out of it? `Finished` gives a decided state such a step, so the check no longer fires there. The behavior still ends by stuttering, as every finished behavior does (chapter 09). Now every deadlock TLC reports is a state where somebody is still waiting.
:::

So the participant waits. This is the sense in which two-phase commit *blocks*: a participant that voted yes can neither finish nor give up until the coordinator answers. Nothing in the protocol is broken. The blocked state is the price of the promise.

Now separate two claims that people say in one breath. `Consistent` is a *safety* property: a finite trace can break it, by reaching a bad state. The safety cfg finds no such state, crash or no crash. "Every participant eventually decides" is a *liveness* property: no finite trace can break it, because the decision might always come later. `TwoPhaseCommit.live.cfg` checks it, as `EveryoneDecides`, under fairness for every step except the crash.

```sh
./tla check chapters/13-distributed-systems/specs/TwoPhaseCommit.live.cfg
```

{{output 13-distributed-systems/specs/TwoPhaseCommit.live}}

The counterexample is a lasso that ends in stuttering: a few steps, then nothing changes, for ever.

:::fold Write something before opening: the spec has weak fairness on LearnCommit and LearnAbort. Why doesn't fairness force the waiting participant to learn something?
Weak fairness says: if an action stays enabled, it eventually happens. In the blocked state, `LearnCommit` and `LearnAbort` are not enabled at all, because no decision was ever sent. Fairness cannot make a step happen that the spec does not allow. The only action that could unblock the participant is a coordinator step, and the coordinator is down for good.
:::

:::tlc src=chapters/13-distributed-systems/specs/TwoPhaseCommit.live.cfg
A liveness counterexample is a behavior, not a bad state. TLC prints its prefix and then shows how it repeats: here, a final state that stutters for ever. Its length is how TLC chose to show the lasso, not a shortest anything. The cfg turns deadlock checking off on purpose, with the reason in a comment: the blocked state is what this run must judge, and `TwoPhaseCommit.cfg` reports it as a deadlock.
:::

Is the crash really the cause? Run the control experiment, `TwoPhaseCommit.nocrash.cfg`: the same protocol and the same fairness, with no `Crash` in its next-state relation. TLC finds no violation of `Consistent` or `EveryoneDecides` there, in {{fact 13-distributed-systems/specs/TwoPhaseCommit.nocrash distinct}} distinct states.

So here is the honest sentence about two-phase commit, the one you can defend in a design review. With these two participants and these steps, TLC found no state where participants disagree, even when the coordinator crashes. If the coordinator can crash and stay down, some behaviors leave a participant waiting for ever. The Core exercise shows that everyone decides when a coordinator that crashes at most once is always restarted. "This 2PC model with two participants is safe" is a claim you checked. "2PC finishes" is a claim about the operations team that restarts the coordinator. It goes in the design doc as an assumption, with a name.

:::math src=chapters/13-distributed-systems/specs/TwoPhaseCommit.tla
`FairSpec` is `Spec /\ Fairness`. TLC checks `FairSpec => EveryoneDecides`: it judges `EveryoneDecides` only on behaviors that satisfy both `Spec` and `Fairness`. The Core exercise's spec has a `Recover` action and `WF_vars(Recover)` in its fairness. Writing that conjunct does not make a coordinator recover; it restricts the check to behaviors in which a coordinator that stays down is eventually restarted. Every fairness conjunct is an assumption about the world, and a liveness result is only as good as the weakest of them.
:::

That is the chapter's habit in one move: check the safety you can check, and name the assumption the liveness rests on. Protocols that avoid this blocking exist. Three-phase commit adds a round and assumes bounded delays; commit built on consensus replaces the single coordinator with a group that agrees, which is the next lesson.

:::did-not-show
The model has two participants and one coordinator that crashes at most once and never recovers. Participants never crash, and votes are never lost from the message set: a message can be late, but under fairness it is eventually read if its receiver stays running and able to use it. A yes vote still in the set when the coordinator aborts is never counted, and nobody needs it to be. Time is absent: "after a while" is not expressible, so timeouts appear only as the coordinator's `Abort`. TLC checked this model, not a database. The booking data, real disks and real networks are abstracted away. The evidence table on the reference page lists what each kind of check covers.
:::

## IN YOUR EDITOR

The models are in `chapters/13-distributed-systems/specs/`. Check this lesson's exercises with:

```sh
./tla check 13-01
```

`./tla check 13-01` also runs every model this page quotes. Read the exercise blocks first; the others are the runs above.

When a deadlock trace is long, read it from the end. The last state names who is waiting; walk up until you find the step that made the wait permanent. In this model it is the `Crash` that happens while the coordinator is still collecting, or a yes vote cast after it.

## PRACTICE

**Warm-up.** A copy without crashes, and without any way for the coordinator to give up. One refusal blocks everybody. Write `Abort`.

**Core.** Bring the coordinator back. Write `Recover`, decide what survives a crash, and choose the model on which the cfg's fixed safety and liveness checks run.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 13-01, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "13-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 13-01-a
q: Why may a two-phase commit participant that voted yes not abort when the coordinator goes quiet?
a: The coordinator may already have decided to commit and told another participant. Its yes vote was a promise to follow the decision, so it must wait.
```

```card
id: 13-01-b
q: Under weak fairness on every step but the crash, TLC still finds a lasso where a participant never decides. Why can't fairness fix it?
a: Weak fairness only forces steps that stay enabled, and in the blocked state no step that would help is enabled at all, so strong fairness would not help either. Liveness needs an assumption about recovery, stated as fairness on a Recover step.
```

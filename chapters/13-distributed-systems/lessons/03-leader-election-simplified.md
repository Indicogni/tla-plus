---
id: 13-03
title: Leader election, simplified
minutes: 42
track: core
lab: none
recall: [13-02-a, 13-01-a, 09-01-a]
skills: [intent, hostile-env]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 13-02 (why overlap alone is not enough), one from 13-01 (why a yes vote blocks) and one from 09-01 (the prefix judge).

## COMMIT

The last lesson left one problem open: two leaders starting newer and newer ballots can block each other for ever. So real systems first elect one leader, and let it run the show until it fails.

`specs/LeaderElection.tla` is the election in its simplest honest form. Time is cut into numbered *terms*. A server that has heard nothing for too long starts the next term as a *candidate* and votes for itself. Every server votes at most once per term, and a newer term wipes its old vote. A candidate with votes from a majority becomes the leader of its term. A vote is delivered in the step that casts it; a lost vote is a vote never cast, which the model already allows.

The claim every design doc makes is "there is only ever one leader":

```tla
AtMostOneLeader ==
    \A s, t \in Servers : role[s] = "leader" /\ role[t] = "leader" => s = t
```

```commit
id: a
kind: choice
prompt: LeaderElection.global.cfg checks AtMostOneLeader with three servers and at most two terms. What does TLC report?
choice: x | No violation. One vote per server per term and majorities that overlap leave room for only one leader. | misc=one-leader-at-a-time
choice: y | A violation: two servers are leaders at the same time. | correct
choice: z | A violation, but only because two terms is too small a model to be realistic. | misc=small-model-spurious
feedback: x | That argument works inside one term. Nothing in it stops a leader of term 1 from still being a leader when term 2 elects someone else.
feedback: z | Raising MaxTerm cannot remove a behavior here; it only lifts the cap on Timeout. If two leaders exist with two terms, they exist with ten.
```

```commit
id: b
kind: choice
prompt: The protocol's own claim is AtMostOneLeaderPerTerm: never two leaders of the same term. Same model. Does TLC find a violation?
choice: x | No violation, and the last term does get a leader. | correct
choice: y | Yes. A server that votes in term 1 and again in term 2 can help two leaders of the same term. | misc=vote-carries-across-terms
choice: z | No violation, but only because no server ever times out twice. | misc=imagined-restriction
feedback: y | It helps two leaders, but of different terms: its term 1 vote counts only for term 1. Within one term each server votes once, and two majorities would need a server that voted twice.
feedback: z | Servers time out more than once in this model; MaxTerm only caps how far terms go. With MaxTerm = 2, a server can time out from term 0 to term 1, and again to term 2.
```

## LAB

```sh
./tla check chapters/13-distributed-systems/specs/LeaderElection.global.cfg
```

:::expected 13-distributed-systems/specs/LeaderElection.global

:::reveal a
`AtMostOneLeader` is violated, with a trace of {{fact 13-distributed-systems/specs/LeaderElection.global trace_states}} states. In the last state two servers are leaders, and they lead different terms: the leader of the older term has not heard that a newer term has begun.
:::

```sh
./tla check chapters/13-distributed-systems/specs/LeaderElection.cfg
```

:::expected 13-distributed-systems/specs/LeaderElection

:::reveal b
No violation of `AtMostOneLeaderPerTerm` in {{fact 13-distributed-systems/specs/LeaderElection distinct}} distinct states, every action fires, and `LeaderInLastTerm` is reached. Two leaders can exist at once, but never two of the same term.
:::

## REASON

If you picked "no violation", you made the argument the protocol makes, and applied it to a claim the protocol does not make. Inside one term the argument is airtight. Across terms it says nothing.

Read the end of the trace. One server won the older term and is still a leader. Another server, which had voted for it but never learned that it won, timed out, started a newer term, and won it with a different majority. Both are leaders. Neither is wrong about its own term.

:::fold Write something before opening: what would it take for the leader of the older term to find out it has been replaced?
A message from someone in the newer term. In this model, the only such contact is being asked for a vote: `GrantVote` moves the voter to the candidate's term and makes it a follower. In a real system it is a heartbeat or a reply carrying a higher term number. Until that message arrives, the old leader has no way to know. A network partition can delay it as long as it likes.
:::

So without any bound on delay or clock drift, no protocol that can replace a leader it cannot reach can promise "at most one leader". What such a protocol can promise is per term, and it is the property Raft-style protocols rely on:

```tla
AtMostOneLeaderPerTerm ==
    \A s, t \in Servers :
        (role[s] = "leader" /\ role[t] = "leader" /\ term[s] = term[t]) => s = t
```

:::math src=chapters/13-distributed-systems/specs/LeaderElection.tla
Why it holds: a leader of term t has votes from a majority of servers, all cast in term t. Two leaders of term t would need two majorities, which share a server, and that server would have voted twice in term t. `GrantVote` lets a server vote in its current term only while `votedFor` is `None`, and only moving to a newer term replaces it. The proof is the same overlap argument as 13-02, applied inside one term.
:::

Then how does a system with two leaders at once stay correct? By making the old leader harmless. Everything a leader does is stamped with its term, and a server that has seen a newer term refuses anything stamped with an older one. The old leader can still try; it cannot get a majority to agree. Lesson 13-05 builds on this: a follower that has seen a newer term refuses an older leader's entries, and a leader commits only entries of its own term. And if you truly need "only one acting leader at a time", for example to drive a disk that cannot take two writers, you need a bound on time, which is the next lesson.

:::fold Write something before opening: in the trace, a candidate still counts a vote from a server that has since moved to a newer term. Is that a bug?
No. That vote was cast in the candidate's term, and it counts for that term only. Whether the voter has moved on does not change what happened in the old term. A server's vote count is a fact about its own term, which is why the per-term property needs nothing more.
:::

:::fold Write something before opening: a newer term wipes a server's vote. Why is that safe, when the Core exercise says forgetting a vote on restart is not?
A vote counts for one term only. When a server moves to a newer term, nobody in that term has received its vote yet, so it has one fresh vote to give, as every server does. Forgetting on restart is different: the term has not changed, the old vote may already be counted, and a second vote in the same term is the double vote that `AtMostOneLeaderPerTerm` cannot survive.
:::

:::fold Write something before opening: no liveness was checked. Can this election go on for ever without a leader?
In the protocol, yes, even if this bounded model runs out of terms first. Three servers can time out into the same term, each vote for itself, and nobody gets a majority; then all three time out again into the next term. Weak fairness does not help, and neither does strong fairness on `BecomeLeader`: in that loop it is never enabled. Strong fairness on granting votes would break the loop, but only by assuming that the split vote resolves. Raft's answer is timing, not logic: each server waits a random time before it starts an election, so one usually starts first and wins. That is a claim about probability, which TLC does not check.
:::

This is the skill the chapter's goals call *stating intent*. The first claim was what people say. The second is what the system can do. A model that checks the first one fails, and the failure tells you which sentence in the design doc to rewrite.

:::tlc src=chapters/13-distributed-systems/specs/LeaderElection.cfg
`MaxTerm` cuts the model off: once every server that is not a leader has reached the last term, nobody can start another, and TLC would report a state with nothing left to do as a deadlock. The cfg turns deadlock checking off and says why, and the witness `LeaderInLastTerm` shows that the last term can still elect a leader. Without the witness, the switch could hide an election that never finishes.
:::

:::did-not-show
The model has three servers and at most two terms. Votes are delivered in the step that casts them, and there are no heartbeats, timers or logs. Leaders never step down unless asked for a vote. No liveness was checked: two candidates can split the vote in every term. Restarts and what a server keeps on disk are the Core exercise. The evidence table on the reference page lists what each kind of check covers.
:::

## IN YOUR EDITOR

Check this lesson's exercises, and the two models above, with:

```sh
./tla check 13-03
```

When you write a property about leaders, first ask "at what time, and according to whom?" A property that silently assumes everyone sees the same moment is a property about a system without a network.

When an election trace fails, write each server's term and role in a row per state, and mark every vote with the term it was cast in. Two leaders of different terms are the protocol working. Two leaders of the same term mean some server voted twice in that term; find that vote.

The AI item `13-ai1` is an agent's refactor of `GrantVote`, and a message that says nothing changed. Run it with `./tla check 13-ai1` after this lesson.

## PRACTICE

**Warm-up.** Candidates collect votes and nobody takes office. Write `BecomeLeader`, then try the threshold a tired engineer writes.

**Core.** Servers crash and restart. Decide what a server must keep on disk, write `Restart`, and write the model the cfg's checks run on.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 13-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "13-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 13-03-a
q: Why does a leader election over a real network allow two leaders at the same time?
a: A leader of an old term keeps acting until a message from the newer term reaches it, and the network can delay that message. Without a bound on delay or clock drift, a protocol that can replace a leader it cannot reach can promise only "at most one leader per term".
```

```card
id: 13-03-b
q: A leader of an old term still thinks it leads. How does a Raft-style system stay correct anyway?
a: Everything is stamped with a term, and servers that have seen a newer term refuse anything older, so the old leader cannot get a majority to agree to anything.
```

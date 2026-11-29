---
id: 13-05
title: Raft-lite log replication
minutes: 45
track: core
lab: none
recall: [13-03-b, 13-02-a, 12-04-b]
skills: [intent, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 13-03 (how terms make an old leader harmless), one from 13-02 (why overlap alone is not enough) and one from 12-04 (what the small-scope hypothesis claims, and what it does not). All three meet in this lesson's model.

## COMMIT

A client writes a key, and the store answers OK. A minute later the leader changes, and the write is gone from every replica. The replicas still agree with each other, entry for entry. The store said OK, and the write vanished. This lesson is about the one election rule that prevents it.

A replicated store needs more than one value. It agrees on a sequence of them, a *replicated log*, where each entry is a command, and every server applies the same commands in the same order. Raft is one well-known way to keep such a log. `specs/RaftLite.tla` is a cut-down version that TLC can search.

A leader appends entries stamped with its term and copies them to followers, one entry at a time. A follower that disagrees with the leader drops the conflicting entries and takes the leader's. Once a majority holds an entry of the leader's own term, the leader marks it, and every entry before it, *committed*: the system has told a client that this command will happen. An entry is only its term number; the commands themselves are abstracted away. An election is one step; 13-03 looked at elections on their own, and here only the vote rule matters. That rule is Raft's: a voter backs a candidate only if the candidate's log is at least as up to date as its own.

```tla
UpToDate(a, b) ==
    \/ LastTerm(a) > LastTerm(b)
    \/ LastTerm(a) = LastTerm(b) /\ Len(a) >= Len(b)
```

Two properties. `LogMatching`: if two logs hold the same term at the same index, they agree on everything up to it. `StateMachineSafety`: never two different entries committed at the same index.

```commit
id: a
kind: choice
prompt: StaleVoteRaft is RaftLite with UpToDate removed from Elect. Three servers, MaxTerm = 2, MaxLog = 2. What does TLC report?
choice: x | No violation. A commit needs a majority, an election needs a majority, and two majorities share a server. | misc=overlap-is-enough
choice: y | StateMachineSafety is violated: a new leader without a committed entry replaces it with its own. | correct
choice: z | LogMatching is violated: a leader with the wrong history leaves logs that disagree about earlier entries. | misc=matching-is-commit-safety
feedback: x | The shared server is there. It holds the committed entry and votes in the next election. Without the up-to-date check, it votes for a candidate that lacks the entry anyway, and what it knows changes nothing.
feedback: z | Replicate makes a follower drop whatever conflicts with the leader, so the logs keep matching each other even while a committed entry disappears from them. The logs are consistent; they are consistently wrong.
```

```commit
id: b
kind: choice
prompt: EagerCommitRaft drops a different condition: a leader may commit an entry from an older term by counting the servers that hold it. Same bounds as RaftLite.cfg. What does TLC report?
choice: x | StateMachineSafety is violated: an old entry committed by counting copies is later replaced. | misc=bug-shows-at-any-bound
choice: y | No violation, every action fires, and CommittedAcrossTerms is reached. | correct
choice: z | LogMatching is violated: committing an older entry changes the leader's log. | misc=unlisted-step-allowed
feedback: x | That bug is real, and it needs more terms than this model allows. With two terms, the behavior that breaks it does not exist in the model, so TLC cannot find it.
feedback: z | Commit changes only committed; its last line leaves the logs unchanged. A step can do only what its action says.
```

## LAB

```sh
./tla check chapters/13-distributed-systems/specs/StaleVoteRaft.cfg
```

:::expected 13-distributed-systems/specs/StaleVoteRaft

:::reveal a
`StateMachineSafety` is violated, with a trace of {{fact 13-distributed-systems/specs/StaleVoteRaft trace_states}} states. An entry of the first term is committed. A server whose log does not hold it wins the second term, appends its own entry at the same index, replicates it over the committed one, and commits it.
:::

```sh
./tla check chapters/13-distributed-systems/specs/EagerCommitRaft.cfg
```

:::expected 13-distributed-systems/specs/EagerCommitRaft

:::reveal b
No violation in {{fact 13-distributed-systems/specs/EagerCommitRaft distinct}} distinct states, with full coverage and the witness reached. RaftLite itself reports {{fact 13-distributed-systems/specs/RaftLite distinct}} distinct states with the same bounds. Hold on to that comparison.
:::

## REASON

If you picked "no violation" for `StaleVoteRaft`, you made 13-02's argument, and the overlap is really there. The majority that committed the entry and the majority that elected the new leader share a server, and that server holds the entry. It voted anyway.

:::fold Write something before opening: the voter that holds the committed entry cannot know it is committed. What can it check instead, and is that enough on its own?
It can compare its own log with the candidate's: last term first, then length. That compares only the ends of two logs, and on its own it is not enough. A candidate with log `[1, 3]` is more up to date than a voter with `[1, 2, 2]`, and lacks two of the voter's entries. What the check does buy is narrower: the winner holds every entry that was committed under Raft's rule that a leader commits only entries of its own term. The induction over terms needs three things together: the up-to-date check, quorum overlap, and that commit rule. `LogMatching` helps, because a shared entry vouches for everything before it, but 13-05-ex3 shows what breaks without the third.
:::

:::math src=chapters/13-distributed-systems/specs/RaftLite.tla
The argument in one paragraph. An entry committed in term t sits on a majority, and under the commit rule it is, or sits beneath, an entry of term t itself. A candidate in a later term needs a majority too, and the two share a voter v that holds the entry. v votes only if the candidate's log is at least as up to date as v's. Raft's paper turns that into a proof by induction over terms, and the proof uses all three pieces: quorum overlap, the up-to-date check, and the rule that a leader commits only entries of its own term. Its conclusion is that every leader after t holds the entry. The Warm-up asks you to write that claim, `LeaderCompleteness`, and TLC checks it in this model.
:::

Now the second wrong answer. `StaleVoteRaft.matching.cfg` checks the broken cluster for `LogMatching` alone:

```sh
./tla check chapters/13-distributed-systems/specs/StaleVoteRaft.matching.cfg
```

{{output 13-distributed-systems/specs/StaleVoteRaft.matching}}

No violation, and the witness `TwoCommitsClash`, the very state `StaleVoteRaft.cfg` reports, is reached. Logs match in every reachable state, including the one where a committed entry is gone.

:::fold Write something before opening: how can every log match every other log while a promise to a client has been broken?
Because `LogMatching` is about the logs as they are now, and a promise is about the past. The new leader overwrote the old entry everywhere it went, cleanly. Nothing in the logs remembers the old entry any more. Only `committed` does: it records every entry a leader ever told a client about, and no action removes anything from it. That is a *history variable*, and without it you could not even state `StateMachineSafety`. To check a promise about the past, keep the past in the state.
:::

Then the second commit. `EagerCommitRaft` passes, and with the same number of distinct states as `RaftLite`. Is that a coincidence?

:::math src=chapters/13-distributed-systems/specs/EagerCommitRaft.tla
`EagerCommitRaft`'s `Commit` has one guard fewer than `RaftLite`'s, so every step RaftLite can take, it can take too, and every state RaftLite reaches, it reaches. One set contains the other and they have the same size, so they are the same set. In this model the condition never decides which states exist. RaftLite's extra guard only removes some transitions between states that exist anyway, which is why TLC's "generated" count, the transitions it explored, differs while "distinct" does not.
:::

So the check of the condition could not have failed. That is not evidence that the condition is unnecessary; it is evidence that two terms are too few to need it. The condition protects against a leader that commits an older entry that a later leader can still overwrite, and setting that up takes more terms than two. The stretch, 13-05-ex3, asks you to find how many. Meanwhile, here is the claim you are entitled to make about `RaftLite`, and no more:

:::tlc src=chapters/13-distributed-systems/specs/RaftLite.cfg
TLC found no violation of `LogMatching` or `StateMachineSafety` in `RaftLite` with three servers, `MaxTerm = 2` and `MaxLog = 2`, in which every action fired and `CommittedAcrossTerms` was reached. Deadlock checking is off, with a reason in the cfg: the bounds end every behavior, and the witness shows the second term still commits.
:::

**Further reading.** Experience reports and primary sources, each with one line on why it is here:

- Diego Ongaro and John Ousterhout, [*In Search of an Understandable Consensus Algorithm*](https://raft.github.io/raft.pdf), USENIX ATC 2014. Raft itself, with the safety argument RaftLite cuts down. Ongaro's own TLA+ spec is at [github.com/ongardie/raft.tla](https://github.com/ongardie/raft.tla).
- Chris Newcombe and others, [*Use of Formal Methods at Amazon Web Services*](https://lamport.azurewebsites.net/tla/formal-methods-amazon.pdf), 2014. Engineers on several storage and coordination services report what TLA+ found and what it cost.
- A. Jesse Jiryu Davis, Max Hirschhorn and Judah Schvimer, [*eXtreme Modelling in Practice*](https://www.vldb.org/pvldb/vol13/p1346-davis.pdf), PVLDB 2020. A replication protocol's spec checked against its implementation, and where that was hard.
- Finn Hackett, Joshua Rowe and Markus Alexander Kuppe, [*Understanding Inconsistency in Azure Cosmos DB with TLA+*](https://arxiv.org/abs/2210.13661), ICSE-SEIP 2023. A spec written to explain a production system's consistency levels to the people who use it.

:::did-not-show
Three servers, two terms, logs of at most two entries. There are no messages: an election and each replicated entry happen in one step, so loss, delay and reordering (chapter 08) are absent. Crash-stop is covered, since a server can stop taking steps. Crash-restart with lost state is not, because logs and terms are assumed durable. No liveness: nothing says an entry is ever committed. Membership changes, snapshots and client commands are left out. RaftLite is a teaching model, not a reference for an implementation; use the Raft paper and its TLA+ spec, linked above, for that. The evidence table on the reference page lists what each kind of check covers.
:::

## IN YOUR EDITOR

Check this lesson's exercises, and the models above, with:

```sh
./tla check 13-05
```

Before you trust a pass on a protocol with terms, ask what the smallest bad behavior needs: how many leaders, how many entries, and in what order. If the model's bounds cannot hold that many, the pass says nothing about that bug.

Then ask it of your own protocol. What is its smallest bad behavior, and do your bounds hold it?

## PRACTICE

**Warm-up.** State the claim Raft's safety argument rests on, `LeaderCompleteness`, and watch it fail on broken clusters.

**Core.** `Commit` is a placeholder. Write it, and the model the cfg's checks run on, and survive graders with more terms and more servers than yours.

**Stretch.** `EagerCommitRaft` passes with the chapter's bounds. Find the smallest bounds under which it does not, and say what each term in the trace contributes.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 13-05, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "13-05 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 13-05-a
q: In StaleVoteRaft every log matches every other log, yet a committed entry is lost. How can both be true?
a: LogMatching is about the logs as they are now; the new leader overwrote the old entry everywhere, consistently. Only the history variable committed remembers the promise, which is why StateMachineSafety is stated over it.
```

```card
id: 13-05-b
q: TLC finds no violation in EagerCommitRaft with MaxTerm = 2, with full coverage and the witness reached. An AI summary says "EagerCommitRaft passes with full coverage, so the own-term condition is unnecessary." Accurate?
a: No. The TLC result is accurate and the conclusion does not follow. With two terms EagerCommitRaft reaches the same states as RaftLite, so the condition never matters in that model; the bug it prevents needs more terms, as 13-05-ex3 shows.
```

<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 13 · Distributed systems, honestly

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 13-01 · 2PC and the coordinator crash

**The idea.** In two-phase commit each participant votes, and a yes vote is a promise: "I can do my share, and I will do whatever the coordinator decides." The coordinator collects the votes, writes a decision to disk, and announces it. If the coordinator crashes after a participant has voted yes and before that participant learns the decision, the participant can neither commit (another participant may have voted no) nor abort (the coordinator may already have committed and told someone). It waits. That is what *blocking* means.

Two claims hide inside "2PC works". `Consistent`, no participant commits while another aborts, is a *safety* property: a finite trace could break it. TLC finds no such trace, crash or no crash. "Every participant eventually decides" is a *liveness* property: no finite trace breaks it, because the decision might come later. It fails as soon as the coordinator can crash for good. Under fairness, it holds when the coordinator recovers, and fairness on a `Recover` step is the assumption, stated as a formula, that somebody restarts it.

Fairness cannot unblock a participant on its own. Weak fairness forces an action only if it stays enabled; in the blocked state, nothing that would help is enabled.

**A worked example (not from the exercises).** A payment and a shipment are committed together. The payment service votes yes, the coordinator writes "commit" and crashes before sending anything. The payment service must hold the funds until the coordinator returns. Releasing them on a timer would be the review's bug: the shipment may already have gone out.

**Real mistakes.**

- *Reading a deadlock as an inconsistency.* `TwoPhaseCommit.cfg` reports `deadlock reached`, not a violated invariant. Nobody disagrees; somebody waits.
- *Turning deadlock checking off and calling it done.* The safety cfg passes, and the liveness cfg still reports `temporal property EveryoneDecides violated` with a trace that ends `then stuttering forever`.
- *Letting a yes voter give up.* The review's `GiveUp` does exactly that, and with two warehouses TLC reports `invariant Consistent violated`.

**Read more.** Jim Gray's [*Notes on Data Base Operating Systems*](https://doi.org/10.1007/3-540-08755-9_9) (1978) introduced two-phase commit. The definitions of weak and strong fairness used here are in [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html), chapter 8, "Liveness and Fairness".

## 13-02 · Agree on one value

**The idea.** Single-decree agreement: several acceptors must choose at most one value, even when some stop responding. Work happens in numbered ballots. A value is chosen once a quorum, any majority, votes for it in one ballot. Two majorities of the same set always share a member. That overlap is necessary and not enough: in `NaiveDecree` the shared acceptor votes for one value in one ballot and for another value in the next, and TLC reports `invariant Agreement violated`.

What makes overlap work is two rules. The *promise*: an acceptor that joins ballot b never votes in an older ballot again. The *report*: before proposing, the new ballot's leader learns its quorum's older votes and must propose the value of the newest one. Then a chosen value is carried from each ballot to the next. Crash-stop needs no action of its own: every prefix in which an acceptor stops taking steps is a behavior of the spec, so its states are among those TLC checks.

Safety does not depend on timing, but it is not unconditional either. It holds under these assumptions: crash-stop acceptors, or acceptors that keep their promises and votes on disk across a restart, and no malicious nodes. This model checks only crash-stop; an acceptor that keeps its promise in memory and forgets it on reboot can break agreement, and 13-03-ex2 meets the same issue in elections. Liveness does not hold either: two leaders that keep starting newer ballots can block each other for ever. Fischer, Lynch and Paterson showed that no deterministic protocol can ensure agreement terminates in a fully asynchronous system with even one crash.

**A worked example.** Five replicas store a configuration. A quorum is any three. Replicas 1, 2 and 3 accept version A in ballot 4. A leader for ballot 5 gathers replicas 3, 4 and 5. Replica 3 reports its ballot 4 vote for A, so the leader must propose A again. Without the report, it could propose B and get it chosen.

**Real mistakes.**

- *Shrinking the quorum to "at least half".* With four acceptors two halves can be disjoint; the four-acceptor cfg in 13-02-ex2 reports `invariant Agreement violated`.
- *Dropping the promise check.* An acceptor votes in an old ballot after joining a new one, and the newest-vote rule loses its footing.
- *Trusting a pass where nothing was chosen.* The 13-02-ex1 starter passes with `coverage-gap Accept`: nobody ever votes.

**Read more.** Leslie Lamport, [*Paxos Made Simple*](https://lamport.azurewebsites.net/pubs/pubs.html#paxos-simple) (2001). Michael Fischer, Nancy Lynch and Michael Paterson, [*Impossibility of Distributed Consensus with One Faulty Process*](https://doi.org/10.1145/3149.214121), Journal of the ACM, 1985.

## 13-03 · Leader election, simplified

**The idea.** Time is cut into numbered terms. A server that hears nothing starts the next term, votes for itself, and asks for votes. Each server votes at most once per term, and a candidate with a majority leads its term. "At most one leader" is what design docs say, and it fails: a leader of an old term keeps leading until a message from a newer term reaches it, and the network can delay that message. TLC reports `invariant AtMostOneLeader violated`. What holds is `AtMostOneLeaderPerTerm`, by the same overlap argument as 13-02, applied inside one term.

Systems with two leaders at once stay correct by making the old one harmless: everything is stamped with its term, and a server that has seen a newer term refuses anything older. What a server keeps on disk matters. A server that forgets whom it voted for can vote twice in one term after a restart.

**A worked example.** A scheduler cluster has three nodes. Node A leads term 3, then is cut off by a partition. B and C time out, and B wins term 4. A still believes it leads and tries to assign a job. C has seen term 4, so it rejects A's term-3 request. A cannot get a majority for anything, so its belief costs nothing.

**Real mistakes.**

- *Stating the property everyone says.* Without a bound on delay or clock drift, `AtMostOneLeader` fails in every protocol; rewrite the sentence, not the protocol. TLC reports `invariant AtMostOneLeader violated`. Leases (13-04) buy it back only by assuming such a bound.
- *Merging the two vote conditions.* The agent in 13-ai1 drops the same-term `votedFor` check, and TLC reports `invariant AtMostOneLeaderPerTerm violated`.
- *Keeping the vote in memory only.* A restart that forgets `votedFor` lets one server back two candidates in one term.

**Read more.** Diego Ongaro and John Ousterhout, [*In Search of an Understandable Consensus Algorithm*](https://raft.github.io/raft.pdf) (2014), section 5.2, on leader election.

## 13-04 · Leases without wall clocks

**The idea.** A lease is the right to act alone for a fixed time. The server will not grant again until its count runs out, and the client stops when *its own* count runs out. The promise is made in the server's time and kept in the client's time, so exclusivity depends on how far the clocks can disagree. If a client's clock can lose up to `MaxDrift` ticks per lease and it starts `Margin` ticks short, then when the server's count hits zero the client has `d - Margin` left after losing `d` ticks. The rule is `Margin >= MaxDrift`. A paused process is drift too: it sees no ticks at all. If a pause has no bound, no margin is enough, and the protected resource itself must refuse stale holders, using a fencing token (16-05).

TLA+ has no clock. Time is variables you choose. A `now` that grows for ever makes the reachable states infinite. A countdown that stops at zero keeps only the time a decision depends on, relative to the event, and bounded. That is the general recipe: timeouts become "ticks left".

**A worked example.** A cache entry is valid for `Ttl` ticks. Model it as `left \in 0..Ttl`, set to `Ttl` on refresh and decreased by `Tick`, not as an expiry timestamp. A second countdown for a reader whose clock may lag tells you how stale a read can get.

**Real mistakes.**

- *Trusting the server's rule.* With `Margin = 0` and `MaxDrift = 1`, `LeaseLock.cfg` reports `invariant NoOverlap violated`, though the server never grants early.
- *Writing time that never passes.* The 13-04-ex1 starter passes with `coverage-gap Tick`: nobody's lease ever runs out.
- *A pass that never meets drift.* Without the witness `ActingAfterDrift`, a model where drift happens only between leases would pass and teach nothing.

**Read more.** Leslie Lamport, *Real Time is Really Simple* (2005), listed on [Lamport's publications page](https://lamport.azurewebsites.net/pubs/pubs.html). Cary Gray and David Cheriton, [*Leases: An Efficient Fault-Tolerant Mechanism for Distributed File Cache Consistency*](https://doi.org/10.1145/74850.74870), SOSP 1989.

## 13-05 · Raft-lite log replication

**The idea.** A replicated log agrees on a sequence of commands. A leader appends entries stamped with its term, followers copy the leader's log, and an entry of the leader's own term is committed once a majority holds it, together with every entry before it. `LogMatching` says logs that share an entry agree on everything before it. `StateMachineSafety` says no two different entries are ever committed at the same index. Two rules keep commits safe, and Raft's proof needs both, together with quorum overlap. The election rule is the up-to-date check: a voter backs a candidate only if the candidate's last entry is at least as new as its own. The commit rule is that a leader commits only entries of its own term. Comparing last entries is not enough on its own: a candidate with a newer last term can lack older entries. It is enough for entries committed under the commit rule, by an induction over terms. Without the up-to-date check, a leader that lacks a committed entry can win and overwrite it, and the logs still match each other. Only the history variable `committed` remembers the promise.

Small bounds limit what a pass can show. Dropping the own-term condition from `Commit` changes nothing with two terms: the reachable states are the same set as RaftLite's. The bug it prevents needs more terms.

**A worked example.** A key-value store commits "set x = 1" at index 5 in term 7. A server that missed it starts term 8. Every voter that holds index 5 sees that the candidate's last entry is from an older term, or from the same term with a shorter log, and refuses. The candidate cannot win until its log catches up.

**Real mistakes.**

- *Relying on overlap without the up-to-date check.* `StaleVoteRaft.cfg` reports `invariant StateMachineSafety violated`.
- *Checking only `LogMatching`.* `StaleVoteRaft.matching.cfg` passes on that broken cluster, and reaches the clash.
- *Reading a small pass as general.* `EagerCommitRaft.cfg` passes with `MaxTerm = 2`, with full coverage and the witness reached.
- *A pass that says nothing about bugs needing more terms.* The bug the commit rule prevents needs one leader to create an entry, a second to create a rival at the same index, the first to return and commit its old entry by counting copies, and the rival's owner to win again. That is four terms. In the 13-05-ex3 solution, with `MaxTerm = 4` and `MaxLog = 1`, TLC reports `invariant StateMachineSafety violated`. Before trusting a pass, count the leaders the smallest bad behavior needs.

**Read more.** Ongaro and Ousterhout, [*In Search of an Understandable Consensus Algorithm*](https://raft.github.io/raft.pdf), sections 5.3 and 5.4, and Ongaro's [TLA+ spec of Raft](https://github.com/ongardie/raft.tla).

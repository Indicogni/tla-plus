<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 13 · Distributed systems, honestly

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 13-01-ex1 hint 1

Read the deadlock trace from the end. Which participant refused, which one voted yes, and what is the coordinator still doing? Nobody can tell the yes voter anything.

### 13-01-ex1 hint 2

`Abort` is the coordinator's step, like `Commit`. It needs a guard that says the coordinator has not decided yet, a new value for its decision, and a message to everyone. Look at `Commit` for the shape of each part.

### 13-01-ex1 hint 3

Guard on the coordinator's decision still being `"collecting"`, set the decision to `"aborted"`, and add one abort record to `net`, with the same field name that `Commit`'s record uses. The participants and the counted votes stay as they are.

### 13-01-ex2 hint 1

Read `Crash` first. Which variables does it change, and which does it leave alone? A restart undoes only part of a crash.

### 13-01-ex2 hint 2

The comments on the variables say that the decision `coord` is on disk and the counted votes `yes` are in memory only, so `Crash` already emptied them. `crashed` records that the model's one crash has happened; a restart does not undo history.

### 13-01-ex2 hint 3

`Recover` is enabled while the coordinator is down and sets `up` back to `TRUE`. The decision on disk and the messages stay as they are; decide for yourself what `crashed` should say after a restart. In the cfg, a liveness check needs the spec that includes the fairness, and the same two participants as the grader.


### 13-02-ex1 hint 1

An acceptor can only vote for something that exists. Which variable says what ballot `b` proposes, and what value means "nothing yet"?

### 13-02-ex1 hint 2

Two guards matter: `b` has a proposal, and `a` has not promised a ballot newer than `b`. Then the vote is recorded, and `a`'s promise moves to `b`.


### 13-02-ex1 hint 3

Compare `promised[a]` with `b` using `<=`. Add a record with the fields `acc`, `bal` and `val`, and set `promised[a]` to `b` with `EXCEPT`. `proposal` does not change. A guard against voting twice in one ballot is allowed and changes nothing, since `votes` is a set.


### 13-02-ex2 hint 1

Write down two groups of acceptors, each "at least half" of four. Can they have nobody in common? If they can, what does 13-02's argument need that they do not give?

### 13-02-ex2 hint 2

`Agreement` needs every two quorums to share an acceptor. Two subsets of four acceptors always share one only when their sizes add up to more than four.

### 13-02-ex2 hint 3

The teammate's comparison admits a size that two disjoint groups of four acceptors can both have; change only the operator. The cfg's gap is the deadlock decision: the model stops when both ballots are used up. Say in a comment why that end is designed, and what the switch would also hide.


### 13-03-ex1 hint 1

Who may take office? Read `Majority` and decide what it takes as its argument, and what role the server must have first.

### 13-03-ex1 hint 2

Two guards: the server is a candidate, and the votes it has collected form a majority. Taking office changes only one variable.

### 13-03-ex1 hint 3

Guard on `role[s]` being `"candidate"` and on `Majority` of the right set of servers: which variable holds the servers that voted for `s`? Set `role[s]` to `"leader"` with `EXCEPT`, and leave the other variables unchanged.


### 13-03-ex2 hint 1

The comments on the variables say which ones are on disk and which are in memory. A restart is a crash followed by a start: what survives the crash?

### 13-03-ex2 hint 2

`term` and `votedFor` are on disk; `role` and `votes` are in memory. A restarted server keeps the first two, and the other two go back to what a fresh server has.

### 13-03-ex2 hint 3

Set `role[s]` to `"follower"` with `EXCEPT`, decide what `votes[s]` holds for a server that has started afresh, and leave the on-disk variables unchanged. In the cfg, ask whether TLC can ever find a state with no step out of it once any server can restart at any time, and what that leaves the deadlock check to do.


### 13-04-ex1 hint 1

Read the comment on `Tick`: one tick of real time, seen by every clock. Which counters are clocks, and what does `Dec` do at zero?

### 13-04-ex1 hint 2

Every countdown goes down by one and stops at zero. The holder and the drift budget do not change. The tick is possible while at least one countdown is above zero.

### 13-04-ex1 hint 3

The guard is a disjunction over the server's count and the clients' counts. The new values use `Dec`: once for the server, and inside a function over `Clients` for the clients. Two variables stay unchanged.

### 13-04-ex2 hint 1

`Renew` looks a lot like `Acquire`. What is different about when the server may agree, and about what it does to `holder`?

### 13-04-ex2 hint 2

The server agrees only if its own records say that `c` holds the lease and its own count is above zero. Then both countdowns start again, as in a grant, and the drift budget restarts.

### 13-04-ex2 hint 3

Guard on `holder = c` and on `serverLeft` being above zero. Set `serverLeft` to `Duration` and `c`'s count to `Duration - Margin`, restart the drift budget, and leave `holder` unchanged. In the cfg, `Margin` is the one the lesson derived for `MaxDrift = 1`.


### 13-05-ex1 hint 1

Lesson 13-03 showed that an old leader can still believe it leads. Which leader must hold every committed entry, and which one cannot be expected to?

### 13-05-ex1 hint 2

"A leader of the newest term" is a leader whose term is at least every server's term. "Holds every committed entry" means: for each pair in `committed`, its log is long enough, and has that term at that index.

### 13-05-ex1 hint 3

Quantify over servers `l`. The left side of an implication says `l` is a leader and no server's term is greater than `l`'s. The right side quantifies over `e \in committed` and uses `e[1]` with `Len(log[l])` and `log[l][e[1]]` with `e[2]`.

### 13-05-ex2 hint 1

`Commit` changes one variable. Which one, and by how much: one entry, or more?

### 13-05-ex2 hint 2

Entry `i` must exist in `l`'s log and be from `l`'s own term, and some quorum must hold `l`'s entry at index `i`. Then every entry of `l`'s up to `i` is committed, not only entry `i`. A guard that `l` still leads is customary, and optional here.


### 13-05-ex2 hint 3

The quorum condition is `\E Q \in Quorums` followed by `\A f \in Q` over two facts about `f`: its log's length, and its entry at `i`. The update adds the pairs `<< k, log[l][k] >>` for `k` in `1..i`. The cfg's gap is the model: the spec, the constants, and the deadlock setting with its reason.


### 13-05-ex3 hint 1

What could go wrong when a leader commits an older term's entry by counting copies? A later leader whose log has a different entry at that index must still be able to win an election.

### 13-05-ex3 hint 2

Tell the story with leaders. One leader creates an entry and fails to spread it. A leader of a later term creates a different entry at the same index. The first one wins again, spreads its old entry to a majority and commits it. Then the owner of the competing entry wins once more. Count the terms.

### 13-05-ex3 hint 3

The whole story fits at a single index, so keep `MaxLog` small. Raise `MaxTerm` one step at a time, and note the first value at which TLC reports `StateMachineSafety`. Then read the trace term by term.

### 13-mx hint 1

Read the lasso. Who holds the lock in the loop? In which states of the loop could `c2` acquire it, and does it stay possible?

### 13-mx hint 2

Weak fairness forces an action only if it stays enabled. `Acquire(c2)` is enabled only at the moments when the lease is free, and somebody else takes it at once. Which kind of fairness is about an action that is enabled again and again?

### 13-mx hint 3

Strong fairness, for each client, on one of the three actions; and a weaker assumption that makes a held lease always run out. Decide which action gets which. Nothing about `Release`: that would force clients to give up early, and the grader's clients never do.


### 13-review hint 1

Run both cfgs. What is the one difference between them? With a single warehouse, which pairs of warehouses does `Consistent` compare?

### 13-review hint 2

`Consistent` is about two warehouses disagreeing. Which action can leave a warehouse released after it has promised, by voting yes, to wait for the coordinator's decision?

### 13-review hint 3

`GiveUp` applies to a warehouse whose stock is `"held"`, which means it has voted yes. Remove the action and its disjunct in `Next`, and give the teammate's cfg two warehouses. The coordinator's `Abort` is the timeout that stays.

### 13-ai1 hint 1

Before running anything, write the old guard and the agent's guard side by side. Is there a state in which the old one is false and the new one is true?

### 13-ai1 hint 2

Look at a voter whose term already equals the candidate's. What did the old guard check in that case, and what does the new one check?

### 13-ai1 hint 3

Put the second branch back: in the same term, a server votes only if its `votedFor` is still `None`. The newer-term branch stays as the agent wrote it. Then fix the comment, which is now false.

### 13-ai2 hint 1

Sort the message's sentences into two piles: "TLC said" and "I predict". Match each sentence in the first pile to a line of `./tla` output.

### 13-ai2 hint 2

For each surviving mutant, ask whether the guard it changed follows from another guard. If it does, given some invariant of the model, the survivor is expected. Write that invariant down and check it.

### 13-ai2 hint 3

The third guard of `Renew` implies the other two, given an invariant a little stronger than `OwnerAgrees`: a client that may act is the owner, and its count never exceeds the service's. You can check that invariant, and larger `MaxLag`, with a wrapper module that `EXTENDS RenewableLease` and its own cfg: add files next to the spec, and change none.

### 13-gate hint 1

Start with the owner's two sentences. In this spec, what does "a leader" mean in terms of the variables? The requirement says it exactly: a node acts as leader while something about it holds.

### 13-gate hint 2

`Liveness` needs fairness, and the README lists what operations can deliver: time passes, a crashed node restarts, and a free lease is taken. Write one conjunct for each, and ask for each whether its step stays enabled until it happens. Nothing else gets fairness.

### 13-gate hint 3

`Safety` and `Liveness` are both about `belief`: one about two nodes, the other about some node, again and again. The fairness conjuncts are about `Tick`, `Restart` and `Acquire`, and none of them is about `Renew`, `Release` or `Crash`.

### 13-gate-twin hint 1

Start with the owner's two sentences. In this spec, what does "serving the shard" mean in terms of the variables? The requirement says it exactly.

### 13-gate-twin hint 2

`Liveness` needs fairness, and the README lists what operations can deliver: time passes, a failed server recovers, and a free shard is claimed. Write one conjunct for each, and ask whether its step stays enabled until it happens.

### 13-gate-twin hint 3

`Safety` and `Liveness` are both about `serving`: one about two servers, the other about some server, again and again. The fairness conjuncts are about `Tick`, `Recover` and `Claim`, and none of them is about `Extend`, `HandBack` or `Fail`.

### 13-01 check your explanation

**A good answer:** "`Recover` brings the coordinator back with the decision it wrote to disk and without the votes it held in memory, so a coordinator that had already decided has nothing to redo, because its announcement is still in the network, and one that had not decided counts the votes again from the messages. It assumes the decision really is durable before it is announced, and that somebody restarts the coordinator, which is what `WF_vars(Recover)` states. TLC found no violation of `Consistent` or `EveryoneDecides` with two participants and at most one crash; it did not check repeated crashes, participant crashes, or a disk that loses the decision."

**A weak answer:** "I made the coordinator come back up, and now everyone decides." It says nothing about what survives the crash, which is the whole exercise, and does not name the fairness assumption the liveness result rests on.

### 13-02 check your explanation

**A good answer:** "Quorums are now strict majorities of four, so any two of them share an acceptor and the newest-vote rule carries a chosen value from one ballot to the next. With four acceptors a quorum needs three, so only one may go silent, the same as with three acceptors; the teammate's 'survives losing half' was the bug. TLC found no violation of `Agreement` with four acceptors, two values and two ballots, with `ChosenTwice` reached; it checked no liveness and no message loss."

**A weak answer:** "Changing `>=` to `>` fixed it." It names the edit but not why overlap matters, and misses that four acceptors tolerate no more failures than three.

### 13-03 check your explanation

**A good answer:** "A restarted server keeps `term` and `votedFor`, which are on disk, and forgets its role and the votes it collected, so it cannot vote twice in a term. It assumes the vote reaches disk before the server answers the candidate; a server that acknowledges first and writes later breaks it. TLC found no violation of `AtMostOneLeaderPerTerm` with three servers and two terms, with every action firing and the witness reached; it did not check heartbeats, message delay, or liveness."

**A weak answer:** "Restart resets the server and it still works." It does not say what is kept, why it must be kept, or what the result covers.

### 13-04 check your explanation

**A good answer:** "`Renew` is a grant to the current holder, allowed only while the server's own count says the lease is still running, and it restarts both countdowns, the client's `Margin` ticks short, and the drift budget. It relies on drift of at most `MaxDrift` ticks per lease, and on `Margin >= MaxDrift`; a client pause longer than the margin breaks it. TLC found no violation of `NoOverlap` with two clients, `Duration = 3`, `MaxDrift = 1` and `Margin = 1`, with every action firing and `ActingAfterDrift` reached; message delay and fast clocks were not modelled."

**A weak answer:** "`Renew` gives the client more time, and TLC passed." It does not say when the server may agree, what the margin is for, or which timing assumption the pass depends on.

### 13-05 check your explanation

**A good answer:** "`Commit` marks entries up to `i` committed once a quorum holds the leader's entry `i`, and only if that entry is from the leader's own term, so an older entry is committed only underneath a newer one. It relies on the up-to-date check in elections; without it a leader lacking a committed entry can win and overwrite it. TLC found no violation of `LogMatching` or `StateMachineSafety` with three servers, `MaxTerm = 2` and `MaxLog = 2`, and the grader with four terms also passed; no messages, crashes or liveness were checked."

**A weak answer:** "A majority has the entry, so it is committed." It drops the own-term condition, which only a model with more terms can show is needed, and says nothing about what was checked.

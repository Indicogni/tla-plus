\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------ MODULE MCOrchestratorTrace ------------------------
(* The TraceSpec for the planner implementations in ../impl/: the behaviors
   of your Orchestrator pinned to one run's log. It is part of your contract.
   You own it; an implementer never edits it.

   Each log record is exactly one step of Orchestrator, so for a rejected
   log the depth TLC reaches is the number of the first record no behavior
   can match (TLC counts the initial state as depth 1; an accepted log
   reaches one more than its number of records). A
   matcher uses your spec's own action for that step and adds only what the
   record pins down: which task, which worker, which key, what the budget
   counter says, and whether the service really ran the deploy. It never
   restates a guard, so a guard you got wrong in Orchestrator.tla is wrong
   here too.

   The log format is in BRIEF.md under "The log". Every trace cfg also
   checks your Safety and your refinement mapping at every step of the
   replay. *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANTS Tasks, Workers, Budget, MaxCrashes    \* as in Orchestrator

VARIABLES status, owner, approved, key, spent, wire, seen, effects, crashes, l

vars == << status, owner, approved, key, spent, wire, seen, effects, crashes, l >>

\* OrchestratorProps EXTENDS Orchestrator, so this one instance holds your
\* actions, your Safety and your refinement mapping.
OP == INSTANCE OrchestratorProps

\* The next record. A matcher reads it only after Is has checked l < Len(Trace).
Entry == Trace[l + 1]

Is(op) ==
    /\ l < Len(Trace)
    /\ Entry.op = op

Step == l' = l + 1

TypeOK ==
    /\ OP!TypeOK
    /\ l \in 0..Len(Trace)

Init ==
    /\ OP!Init
    /\ l = 0

\* {"op":"dispatch","task":"t1","worker":"w1"}
MatchDispatch ==
    /\ Is("dispatch")
    /\ Entry.task \in Tasks
    /\ Entry.worker \in Workers
    /\ OP!Dispatch(Entry.task, Entry.worker)
    /\ Step

\* {"op":"approve","task":"t1"}
MatchApprove ==
    /\ Is("approve")
    /\ Entry.task \in Tasks
    /\ OP!Approve(Entry.task)
    /\ Step

\* >>> GAP g1 (capstone): {"op":"call","task":"t1","key":1,"spent":1}: the key the request carries, and the budget counter after the call.
MatchCall ==
    /\ Is("call")
    /\ Entry.task \in Tasks
    /\ OP!Call(Entry.task)
    /\ key'[Entry.task] = Entry.key
    /\ spent' = Entry.spent
    /\ Step
\* <<< GAP g1

\* >>> GAP g2 (capstone): {"op":"execute","task":"t1","key":1,"ran":true}: "ran" says whether the service deployed or recognised a repeat.
MatchExecute ==
    /\ Is("execute")
    /\ Entry.task \in Tasks
    /\ OP!Execute(Entry.task, Entry.key)
    /\ (effects'[Entry.task] # effects[Entry.task]) = Entry.ran
    /\ Step
\* <<< GAP g2

\* {"op":"lose","task":"t1","key":1}: the request was dropped, or its
\* deadline passed before the service saw it; the simulator knows which
\* requests it lost, so it logs them.
MatchLose ==
    /\ Is("lose")
    /\ Entry.task \in Tasks
    /\ OP!Lose(Entry.task, Entry.key)
    /\ Step

\* {"op":"confirm","task":"t1"}
MatchConfirm ==
    /\ Is("confirm")
    /\ Entry.task \in Tasks
    /\ OP!Confirm(Entry.task)
    /\ Step

\* {"op":"cancel","task":"t1"}
MatchCancel ==
    /\ Is("cancel")
    /\ Entry.task \in Tasks
    /\ OP!Cancel(Entry.task)
    /\ Step

\* {"op":"crash","worker":"w1"}
MatchCrash ==
    /\ Is("crash")
    /\ Entry.worker \in Workers
    /\ OP!Crash(Entry.worker)
    /\ Step

Next ==
    \/ MatchDispatch
    \/ MatchApprove
    \/ MatchCall
    \/ MatchExecute
    \/ MatchLose
    \/ MatchConfirm
    \/ MatchCancel
    \/ MatchCrash

Spec == Init /\ [][Next]_vars

\* Your properties, checked in every state and step of the replay.
ContractSafety == OP!Safety
ContractRef == OP!Refinement

\* Acceptance: fails exactly when every record has been matched.
TraceUnfinished == l < Len(Trace)
=============================================================================

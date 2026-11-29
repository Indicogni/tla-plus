\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCMutants ------------------------------
(* Evidence for the mutant table in the model PROPERTIES.md. Each operator
   here is the one definition a hand mutant in mutants/ changes, renamed with
   the mutant's number. Each MCMutants.*.cfg swaps one of them in with TLC's
   `<-` (or, for M7 and M10, names SpecM7 or SpecM10) and checks the
   properties its header says, so every cell of the table is a committed
   run. The capstone grader, when it ships, will run the full files in
   mutants/; keep each definition here identical to its mutant's. M11 is the
   exception: it has no file in mutants/, because no owner's requirement
   can catch it (MCMutants.M11-rest.cfg), so a grader may not demand that a
   learner's Safety does. *)
EXTENDS OrchestratorProps

\* The step part of Refinement, named here so that a failure names it: TLC
\* reports a broken [][...]_v at the line that writes it.
RefStep == [][Ref!Next]_Ref!refVars

\* M1: a fresh key on every call (mutants/M1/Orchestrator.tla, Call).
CallM1(t) ==
    /\ status[t] = "working"
    /\ t \in approved
    /\ spent < Budget
    /\ \A k \in Keys : << t, k >> \notin wire
    /\ key' = [key EXCEPT ![t] = spent + 1]
    /\ wire' = wire \cup {<< t, key'[t] >>}
    /\ spent' = spent + 1
    /\ UNCHANGED << status, owner, approved, seen, effects, crashes >>

\* M2: the key is forgotten in a crash (mutants/M2/Orchestrator.tla, Crash).
CrashM2(w) ==
    /\ crashes < MaxCrashes
    /\ \E t \in Tasks : owner[t] = w
    /\ status' = [t \in Tasks |-> IF owner[t] = w THEN "queued" ELSE status[t]]
    /\ owner' = [t \in Tasks |-> IF owner[t] = w THEN NoWorker ELSE owner[t]]
    /\ crashes' = crashes + 1
    /\ key' = [t \in Tasks |-> IF owner[t] = w THEN 0 ELSE key[t]]
    /\ UNCHANGED << approved, spent, wire, seen, effects >>

\* M3: a call without approval (mutants/M3/Orchestrator.tla, Call).
CallM3(t) ==
    /\ status[t] = "working"
    /\ spent < Budget
    /\ \A k \in Keys : << t, k >> \notin wire
    /\ key' = [key EXCEPT ![t] = IF @ = 0 THEN spent + 1 ELSE @]
    /\ wire' = wire \cup {<< t, key'[t] >>}
    /\ spent' = spent + 1
    /\ UNCHANGED << status, owner, approved, seen, effects, crashes >>

\* M4: <= in the budget guard (mutants/M4/Orchestrator.tla, Call).
CallM4(t) ==
    /\ status[t] = "working"
    /\ t \in approved
    /\ spent <= Budget
    /\ \A k \in Keys : << t, k >> \notin wire
    /\ key' = [key EXCEPT ![t] = IF @ = 0 THEN spent + 1 ELSE @]
    /\ wire' = wire \cup {<< t, key'[t] >>}
    /\ spent' = spent + 1
    /\ UNCHANGED << status, owner, approved, seen, effects, crashes >>

\* M5: a cancel with a request in flight (mutants/M5/Orchestrator.tla, Cancel).
CancelM5(t) ==
    /\ status[t] \in {"queued", "working"}
    /\ (t \notin approved \/ spent >= Budget)
    /\ key[t] \notin seen
    /\ status' = [status EXCEPT ![t] = "cancelled"]
    /\ owner' = [owner EXCEPT ![t] = NoWorker]
    /\ UNCHANGED << approved, key, spent, wire, seen, effects, crashes >>

\* M6: done as soon as the call goes out (mutants/M6/Orchestrator.tla, Confirm).
ConfirmM6(t) ==
    /\ status[t] = "working"
    /\ key[t] # 0
    /\ status' = [status EXCEPT ![t] = "done"]
    /\ owner' = [owner EXCEPT ![t] = NoWorker]
    /\ UNCHANGED << approved, key, spent, wire, seen, effects, crashes >>

\* M7: no planner timer on Cancel (mutants/M7/Orchestrator.tla, Fairness).
FairnessM7 ==
    /\ \A t \in Tasks :
          /\ WF_vars(\E w \in Workers : Dispatch(t, w))
          /\ WF_vars(Call(t))
          /\ WF_vars(Confirm(t))
    /\ \A t \in Tasks, k \in Keys : WF_vars(Execute(t, k))

SpecM7 == Init /\ [][Next]_vars /\ FairnessM7

\* M8: a cancel after the key ran (mutants/M8/Orchestrator.tla, Cancel).
CancelM8(t) ==
    /\ status[t] \in {"queued", "working"}
    /\ (t \notin approved \/ spent >= Budget)
    /\ \A k \in Keys : << t, k >> \notin wire
    /\ status' = [status EXCEPT ![t] = "cancelled"]
    /\ owner' = [owner EXCEPT ![t] = NoWorker]
    /\ UNCHANGED << approved, key, spent, wire, seen, effects, crashes >>

\* M9: done once the request is resolved (mutants/M9/Orchestrator.tla, Confirm).
ConfirmM9(t) ==
    /\ status[t] = "working"
    /\ key[t] # 0
    /\ \A k \in Keys : << t, k >> \notin wire
    /\ status' = [status EXCEPT ![t] = "done"]
    /\ owner' = [owner EXCEPT ![t] = NoWorker]
    /\ UNCHANGED << approved, key, spent, wire, seen, effects, crashes >>

\* M10: no retry loop on Call (mutants/M10/Orchestrator.tla, Fairness).
FairnessM10 ==
    /\ \A t \in Tasks :
          /\ WF_vars(\E w \in Workers : Dispatch(t, w))
          /\ WF_vars(Confirm(t))
          /\ WF_vars(Cancel(t))
    /\ \A t \in Tasks, k \in Keys : WF_vars(Execute(t, k))

SpecM10 == Init /\ [][Next]_vars /\ FairnessM10

\* M11: a cancel for no reason, of an approved task with budget left (no
\* file in mutants/; see the header).
CancelM11(t) ==
    /\ status[t] \in {"queued", "working"}
    /\ key[t] \notin seen
    /\ \A k \in Keys : << t, k >> \notin wire
    /\ status' = [status EXCEPT ![t] = "cancelled"]
    /\ owner' = [owner EXCEPT ![t] = NoWorker]
    /\ UNCHANGED << approved, key, spent, wire, seen, effects, crashes >>
=============================================================================

\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ClassifyRetry -----------------------------
(* Evidence for classify item 3 of CP3: which formula goes on which
   constraint line. A client retries a request until a reply comes, then may
   start a new request. The retry counter has no upper bound, so the model
   is infinite without a constraint. Abstracted away: the server, the
   network, and time. *)
EXTENDS Naturals

VARIABLES
    phase,   \* "waiting" or "done"
    retries  \* retries of the current request

vars == << phase, retries >>

TypeOK ==
    /\ phase \in {"waiting", "done"}
    /\ retries \in Nat

Init ==
    /\ phase = "waiting"
    /\ retries = 0

Retry ==
    /\ phase = "waiting"
    /\ retries' = retries + 1
    /\ UNCHANGED phase

Reply ==
    /\ phase = "waiting"
    /\ phase' = "done"
    /\ UNCHANGED retries

Restart ==
    /\ phase = "done"
    /\ phase' = "waiting"
    /\ retries' = 0

Next == Retry \/ Reply \/ Restart

Spec == Init /\ [][Next]_vars

\* Item 3 (a): a state predicate, for a CONSTRAINT line.
FewRetries == retries <= 2

\* Item 3 (b): mentions primed variables, so an action, for ACTION_CONSTRAINT.
DoneStaysDone == phase = "done" => phase' = "done"

\* Witness: a request that needed both retries the constraint allows, then
\* got its reply.
RepliedAfterTwo == phase = "done" /\ retries = 2
=============================================================================

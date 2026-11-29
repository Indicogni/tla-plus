\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE CoatCheck ------------------------------
(* A theatre cloakroom. A guest hands in a coat, the attendant hangs it on a
   free hook and writes the hook's number on the guest's stub; later the guest
   hands the stub back and gets the coat. It abstracts away lost stubs, queues
   and the interval. *)
EXTENDS Naturals

CONSTANTS
    Coats,  \* the coats; the cfg uses {c1, c2}, model values
    NHooks  \* hooks on the rail; the cfg uses 2, one per coat, so the rail can fill up

Hooks == 1..NHooks

VARIABLES
    hook,   \* hook[h]: the coat on hook h, or "none"
    stub    \* stub[c]: the hook number on coat c's stub, or 0 while c is with its owner

vars == << hook, stub >>

TypeOK ==
    /\ hook \in [Hooks -> Coats \cup {"none"}]
    /\ stub \in [Coats -> Hooks \cup {0}]

Init ==
    /\ hook = [h \in Hooks |-> "none"]
    /\ stub = [c \in Coats |-> 0]

\* >>> GAP g1 (core): coat c, still with its owner, goes on free hook h, and its stub records h.
CheckIn(c, h) ==
    /\ stub[c] = 0
    /\ hook[h] = "none"
    /\ hook' = [hook EXCEPT ![h] = c]
    /\ stub' = [stub EXCEPT ![c] = h]
\* <<< GAP g1

\* A worked example of the idiom: two functions, one entry changed in each.
CheckOut(c) ==
    /\ stub[c] # 0
    /\ hook' = [hook EXCEPT ![stub[c]] = "none"]
    /\ stub' = [stub EXCEPT ![c] = 0]

Next ==
    \/ \E c \in Coats, h \in Hooks : CheckIn(c, h)
    \/ \E c \in Coats : CheckOut(c)

Spec == Init /\ [][Next]_vars

\* The rail and the stubs tell the same story, read from either side.
StubsMatch ==
    /\ \A c \in Coats : stub[c] # 0 => hook[stub[c]] = c
    /\ \A h \in Hooks : hook[h] # "none" => stub[hook[h]] = h

\* Witness: every coat is on the rail at once.
RailFull == \A c \in Coats : stub[c] # 0
=============================================================================

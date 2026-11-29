\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE CachedRegister ----------------------------
(* One memory word behind a one-line write-back cache. A store takes two
   steps: it lands in the cache line, marked dirty, and is written back to
   memory later. A clean line may be evicted and filled again from memory.
   It abstracts away addresses, other lines, other processors and timing. *)

CONSTANTS
    Vals,   \* the values a processor may store; the grader uses two model
            \* values, so a stale copy can differ from the real one
    None    \* a model value: "no value" and "no request"

VARIABLES
    req,    \* the value the processor has asked to store, or None
    line,   \* the value in the cache line (meaningless while not valid)
    valid,  \* TRUE when the line holds a copy the processor may use
    dirty,  \* TRUE when the line holds a store memory has not seen yet
    mem     \* the value in memory

vars == << req, line, valid, dirty, mem >>

\* >>> GAP g1 (gate): the type of each variable.
TypeOK == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): no request, an empty invalid clean line, memory holds None.
Init == FALSE                                \* GAP
\* <<< GAP g2

\* >>> GAP g3 (gate): with no request outstanding, the processor asks to store v.
Ask(v) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g3

\* >>> GAP g4 (gate): step 1 of a store. The requested value lands in the line, which becomes valid and dirty; the request is done.
WriteLine ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (gate): step 2 of a store. A dirty line is copied to memory and becomes clean.
WriteBack ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (gate): a clean valid line may be dropped; its contents are discarded.
Evict ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g6

\* >>> GAP g7 (gate): an invalid line is loaded from memory and becomes valid.
Fill ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g7

Next ==
    \/ \E v \in Vals : Ask(v)
    \/ WriteLine
    \/ WriteBack
    \/ Evict
    \/ Fill

Spec == Init /\ [][Next]_vars

\* The witness your cfg must reach: a store made it all the way to memory.
WrittenBack == mem # None
=============================================================================

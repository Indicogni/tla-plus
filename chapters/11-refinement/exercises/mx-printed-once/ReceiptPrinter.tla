\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ReceiptPrinter ----------------------------
(* A till sends print jobs to a receipt printer over a network that may
   deliver a message more than once: a sent job stays in the network, so the
   printer can receive it again. The printer prints every job it receives.
   It abstracts away paper, timing, loss and the till's retries. *)
EXTENDS Naturals

CONSTANTS
    Orders  \* the orders; the cfg uses two model values, so one order's
            \* duplicate can interleave with another order's first copy

VARIABLES
    net,    \* the jobs ever sent; nothing is removed, so any can arrive again
    copies  \* how many receipts have been printed for each order

vars == << net, copies >>

\* The model stops counting at two copies: a second copy is already the bug.
MaxCopies == 2

TypeOK ==
    /\ net \subseteq Orders
    /\ copies \in [Orders -> 0..MaxCopies]

Init ==
    /\ net = {}
    /\ copies = [o \in Orders |-> 0]

Send(o) ==
    /\ o \notin net
    /\ net' = net \cup {o}
    /\ UNCHANGED copies

\* The printer prints whatever job arrives, including one it has printed before.
Print(o) ==
    /\ o \in net
    /\ copies[o] < MaxCopies
    /\ copies' = [copies EXCEPT ![o] = copies[o] + 1]
    /\ UNCHANGED net

\* Every order is sent and printed at least once, and there is nothing left
\* to do: the designed end, stated as an action instead of a deadlock.
Idle ==
    /\ net = Orders
    /\ \A o \in Orders : copies[o] >= 1
    /\ UNCHANGED vars

Next ==
    \/ \E o \in Orders : Send(o)
    \/ \E o \in Orders : Print(o)
    \/ Idle

Spec == Init /\ [][Next]_vars

\* Witness: every order has a receipt.
AllPrinted == \A o \in Orders : copies[o] >= 1

\* >>> GAP g1 (mixed): no customer gets two receipts for the same order.
PrintedOnce == TRUE                          \* GAP
\* <<< GAP g1
=============================================================================

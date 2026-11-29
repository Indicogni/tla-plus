\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for checkpoint CP2 (pick and pack). The engine copies this
   file to GateHidden.tla and checks it against the learner's spec. The
   shift legitimately ends when every order has shipped, so the cfg turns
   TLC's deadlock check off; StuckOnlyWhenDone puts back the part of it that
   matters: the system may stop only once every order has shipped. *)
EXTENDS PickPack

\* @lesson 05-02
ItemsAccounted ==
    stock + Cardinality({o \in Orders : picker[o] # NoOne}) = Cardinality(Orders)

\* @lesson 06-02
NothingDropped ==
    \A o \in Orders : picker[o] # NoOne =>
        \/ holding[picker[o]] = o
        \/ [type |-> "packed", order |-> o, by |-> picker[o]] \in net

\* @lesson 08-01
ShippedWasPacked ==
    \A o \in Orders : status[o] = "shipped" =>
        \E p \in Pickers : [type |-> "packed", order |-> o, by |-> p] \in net

\* A step that changes nothing is no way out of a dead end, so only steps
\* that change some variable count.
\* @lesson 06-05
StuckOnlyWhenDone ==
    ~(ENABLED <<Next>>_vars) => \A o \in Orders : status[o] = "shipped"

\* A message, once sent, stays on the network.
\* @lesson 08-01
NetNeverShrinks == [][net \subseteq net']_net

\* Once an order has a picker, a repeated request never gives it another one.
\* @lesson 08-05
PickedOnce ==
    [][\A o \in Orders : picker[o] # NoOne => picker'[o] = picker[o]]_picker

\* Once the shop has marked an order shipped, it stays shipped.
\* @lesson 02-04
ShippedStays ==
    [][\A o \in Orders : status[o] = "shipped" => status'[o] = "shipped"]_status

\* @lesson 03-03
AllShipped == \A o \in Orders : status[o] = "shipped"

\* @lesson 06-02
BothBusy == \A p \in Pickers : holding[p] # NoOne

\* One picker has picked every order, so a pair of hands was emptied and
\* used again.
\* @lesson 02-02
SamePickerTwice == \E p \in Pickers : \A o \in Orders : picker[o] = p

\* @lesson 08-02
RepeatAfterShipped ==
    \E o \in Orders :
        /\ status[o] = "shipped"
        /\ [type |-> "pick", order |-> o] \in net
        /\ \E p \in Pickers : holding[p] = NoOne
        /\ \E q \in Orders : q # o /\ [type |-> "pick", order |-> q] \in net /\ picker[q] = NoOne
=============================================================================

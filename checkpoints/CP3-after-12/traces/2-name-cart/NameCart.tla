\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE NameCart -------------------------------
(* The registrar's checkout, for one name. A customer puts the free name in
   their cart, which holds it for them; they pay, and the name is theirs. A
   cleanup job expires abandoned carts so that held names become free again.
   Abstracted away: prices, payment failures, the clock behind "abandoned",
   and every other name. *)

CONSTANTS
    Customers,  \* who may buy the name
    Nobody      \* a model value: nobody holds the name

VARIABLES
    status,     \* "free", "held" or "paid"
    holder      \* the customer whose cart holds or bought the name, or Nobody

vars == << status, holder >>

TypeOK ==
    /\ status \in {"free", "held", "paid"}
    /\ holder \in Customers \cup {Nobody}

Init ==
    /\ status = "free"
    /\ holder = Nobody

AddToCart(c) ==
    /\ status = "free"
    /\ status' = "held"
    /\ holder' = c

Pay ==
    /\ status = "held"
    /\ status' = "paid"
    /\ UNCHANGED holder

\* The cleanup job: any name that is not free goes back to free.
Expire ==
    /\ status # "free"
    /\ status' = "free"
    /\ holder' = Nobody

Next ==
    \/ \E c \in Customers : AddToCart(c)
    \/ Pay
    \/ Expire

Spec == Init /\ [][Next]_vars

\* The refinement mapping: a name is owned once it is paid for. Shadow is
\* the registrar's owner, read off the checkout's variables.
Shadow == IF status = "paid" THEN holder ELSE Nobody

Registry == INSTANCE NameRegistry WITH owner <- Shadow

\* Does the checkout implement the registrar's intent? Registry!Spec is the
\* conjunction of these two; the cfg checks them separately, so that TLC can
\* say which half fails.
RegistryInit == Registry!Init
RegistryStep == [][Registry!Next]_Shadow
=============================================================================

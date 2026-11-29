\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE NameRegistry -----------------------------
(* The intent of a domain-name registrar, for one name: it is free until
   somebody registers it, and then it belongs to them. Renewals and expiry
   of registrations are out of scope for this model. *)

CONSTANTS
    Customers,  \* who may register the name
    Nobody      \* a model value: the owner of a free name

VARIABLE owner \* the customer who owns the name, or Nobody

Init == owner = Nobody

Register(c) ==
    /\ owner = Nobody
    /\ owner' = c

Next == \E c \in Customers : Register(c)

Spec == Init /\ [][Next]_owner
=============================================================================

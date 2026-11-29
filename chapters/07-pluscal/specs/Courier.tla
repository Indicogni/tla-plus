\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Courier -------------------------------
(* Couriers take parcels from a depot and try to deliver them. A courier
   takes any waiting parcel; at the door, either someone signs for it or
   nobody is home and it goes back to the depot's returns shelf. It
   abstracts away addresses, routes, time, and second attempts. *)
EXTENDS Naturals

CONSTANTS
    Couriers,  \* the couriers; the cfg uses {c1, c2}, so two can take
               \* parcels at once
    Parcels,   \* the parcels at the depot; the cfg uses {p1, p2}, one per
               \* courier, so every courier has work
    NoParcel   \* a model value: the courier's hands are empty

(* --algorithm Courier
variables waiting = Parcels, delivered = {}, returned = {};

process courier \in Couriers
variables parcel = NoParcel;
begin
  Take:    with p \in waiting do
             parcel := p;
             waiting := waiting \ {p};
           end with;
  Deliver: either
             delivered := delivered \cup {parcel};
           or
             returned := returned \cup {parcel};
           end either;
           parcel := NoParcel;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, waiting, delivered, returned, parcel

vars == << pc, waiting, delivered, returned, parcel >>

ProcSet == (Couriers)

Init == (* Global variables *)
        /\ waiting = Parcels
        /\ delivered = {}
        /\ returned = {}
        (* Process courier *)
        /\ parcel = [self \in Couriers |-> NoParcel]
        /\ pc = [self \in ProcSet |-> "Take"]

Take(self) == /\ pc[self] = "Take"
              /\ \E p \in waiting:
                   /\ parcel' = [parcel EXCEPT ![self] = p]
                   /\ waiting' = waiting \ {p}
              /\ pc' = [pc EXCEPT ![self] = "Deliver"]
              /\ UNCHANGED << delivered, returned >>

Deliver(self) == /\ pc[self] = "Deliver"
                 /\ \/ /\ delivered' = (delivered \cup {parcel[self]})
                       /\ UNCHANGED returned
                    \/ /\ returned' = (returned \cup {parcel[self]})
                       /\ UNCHANGED delivered
                 /\ parcel' = [parcel EXCEPT ![self] = NoParcel]
                 /\ pc' = [pc EXCEPT ![self] = "Done"]
                 /\ UNCHANGED waiting

courier(self) == Take(self) \/ Deliver(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Couriers: courier(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ waiting \subseteq Parcels
    /\ delivered \subseteq Parcels
    /\ returned \subseteq Parcels
    /\ parcel \in [Couriers -> Parcels \cup {NoParcel}]
    /\ pc \in [Couriers -> {"Take", "Deliver", "Done"}]

\* No parcel is in two places: two couriers' hands, or delivered and returned.
OnePlace ==
    /\ delivered \cap returned = {}
    /\ \A c, d \in Couriers :
           (c # d /\ parcel[c] # NoParcel) => parcel[c] # parcel[d]

\* Witnesses: a parcel was signed for, and a parcel came back.
SomeDelivered == delivered # {}
SomeReturned == returned # {}

\* Broken on purpose (03-03): claim no parcel ever comes back.
NeverReturned == returned = {}
=============================================================================

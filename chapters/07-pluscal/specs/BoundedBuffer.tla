\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE BoundedBuffer ----------------------------
(* A producer hands numbered items to a consumer through a buffer that holds
   at most Capacity items. The producer waits while the buffer is full; the
   consumer waits while it is empty. The consumer records what it took, in
   order, in out. It abstracts away what an item is and how long anything
   takes. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Capacity,  \* slots in the buffer; the cfg uses 2, so the buffer can be
               \* full, empty, or neither
    Items      \* items the producer makes; the cfg uses 3, one more than
               \* Capacity, so some runs fill it with an item still to come

(* --algorithm BoundedBuffer
variables buf = <<>>, out = <<>>;

process producer = "producer"
variables next = 1;
begin
  Put:  while next <= Items do
          await Len(buf) < Capacity;
          buf := Append(buf, next);
          next := next + 1;
        end while;
end process;

process consumer = "consumer"
begin
  Take: while Len(out) < Items do
          await Len(buf) > 0;
          out := Append(out, Head(buf));
          buf := Tail(buf);
        end while;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, buf, out, next

vars == << pc, buf, out, next >>

ProcSet == {"producer"} \cup {"consumer"}

Init == (* Global variables *)
        /\ buf = <<>>
        /\ out = <<>>
        (* Process producer *)
        /\ next = 1
        /\ pc = [self \in ProcSet |-> CASE self = "producer" -> "Put"
                                        [] self = "consumer" -> "Take"]

Put == /\ pc["producer"] = "Put"
       /\ IF next <= Items
             THEN /\ Len(buf) < Capacity
                  /\ buf' = Append(buf, next)
                  /\ next' = next + 1
                  /\ pc' = [pc EXCEPT !["producer"] = "Put"]
             ELSE /\ pc' = [pc EXCEPT !["producer"] = "Done"]
                  /\ UNCHANGED << buf, next >>
       /\ out' = out

producer == Put

Take == /\ pc["consumer"] = "Take"
        /\ IF Len(out) < Items
              THEN /\ Len(buf) > 0
                   /\ out' = Append(out, Head(buf))
                   /\ buf' = Tail(buf)
                   /\ pc' = [pc EXCEPT !["consumer"] = "Take"]
              ELSE /\ pc' = [pc EXCEPT !["consumer"] = "Done"]
                   /\ UNCHANGED << buf, out >>
        /\ next' = next

consumer == Take

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == producer \/ consumer
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ buf \in Seq(1..Items)
    /\ out \in Seq(1..Items)
    /\ next \in 1..(Items + 1)
    /\ pc \in [{"producer", "consumer"} -> {"Put", "Take", "Done"}]

\* The buffer never holds more than Capacity items.
Bounded == Len(buf) <= Capacity

\* The consumer took items 1, 2, 3, ... in order: none skipped, none twice.
InOrder == \A i \in 1..Len(out) : out[i] = i

\* Witnesses: the buffer was full once, and every item arrived.
BufferFull == Len(buf) = Capacity
AllDelivered == Len(out) = Items
=============================================================================

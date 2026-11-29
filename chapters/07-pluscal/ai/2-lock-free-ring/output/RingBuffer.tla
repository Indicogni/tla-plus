\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE RingBuffer ------------------------------
(* The single-producer, single-consumer ring buffer from your description.
   No lock: the producer is the only writer of tail, the consumer is the
   only writer of head, and each slot is written only while the consumer
   cannot read it.

   One label per access to shared memory (head, tail or a slot):
   - PWait reads head (step P1), PWrite writes a slot (P2), PPublish
     writes tail (P3).
   - CWait reads tail (C1), CRead reads a slot (C2), CRelease writes
     head (C3).
   next and got are local to their process, so their updates join the step
   they belong to. A process reading the counter it alone writes always sees
   its own last write, so that read is local too.

   Items are numbered 1, 2, 3, ...; a slot holds 0 until its first write. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Items,  \* items the producer sends; three, one more than Slots, so the
            \* producer must reuse a slot
    Slots   \* slots in the ring; two

(* --algorithm RingBuffer
variables
    buf = [s \in 0..(Slots - 1) |-> 0],
    head = 0,
    tail = 0;

process Producer = "producer"
variables next = 1;
begin
  PWait:
    while next <= Items do
      await tail - head < Slots;
  PWrite:
      buf[tail % Slots] := next;
  PPublish:
      tail := tail + 1;
      next := next + 1;
    end while;
end process;

process Consumer = "consumer"
variables got = << >>;
begin
  CWait:
    while Len(got) < Items do
      await tail - head > 0;
  CRead:
      got := Append(got, buf[head % Slots]);
  CRelease:
      head := head + 1;
    end while;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, buf, head, tail, next, got

vars == << pc, buf, head, tail, next, got >>

ProcSet == {"producer"} \cup {"consumer"}

Init == (* Global variables *)
        /\ buf = [s \in 0..(Slots - 1) |-> 0]
        /\ head = 0
        /\ tail = 0
        (* Process Producer *)
        /\ next = 1
        (* Process Consumer *)
        /\ got = << >>
        /\ pc = [self \in ProcSet |-> CASE self = "producer" -> "PWait"
                                        [] self = "consumer" -> "CWait"]

PWait == /\ pc["producer"] = "PWait"
         /\ IF next <= Items
               THEN /\ tail - head < Slots
                    /\ pc' = [pc EXCEPT !["producer"] = "PWrite"]
               ELSE /\ pc' = [pc EXCEPT !["producer"] = "Done"]
         /\ UNCHANGED << buf, head, tail, next, got >>

PWrite == /\ pc["producer"] = "PWrite"
          /\ buf' = [buf EXCEPT ![tail % Slots] = next]
          /\ pc' = [pc EXCEPT !["producer"] = "PPublish"]
          /\ UNCHANGED << head, tail, next, got >>

PPublish == /\ pc["producer"] = "PPublish"
            /\ tail' = tail + 1
            /\ next' = next + 1
            /\ pc' = [pc EXCEPT !["producer"] = "PWait"]
            /\ UNCHANGED << buf, head, got >>

Producer == PWait \/ PWrite \/ PPublish

CWait == /\ pc["consumer"] = "CWait"
         /\ IF Len(got) < Items
               THEN /\ tail - head > 0
                    /\ pc' = [pc EXCEPT !["consumer"] = "CRead"]
               ELSE /\ pc' = [pc EXCEPT !["consumer"] = "Done"]
         /\ UNCHANGED << buf, head, tail, next, got >>

CRead == /\ pc["consumer"] = "CRead"
         /\ got' = Append(got, buf[head % Slots])
         /\ pc' = [pc EXCEPT !["consumer"] = "CRelease"]
         /\ UNCHANGED << buf, head, tail, next >>

CRelease == /\ pc["consumer"] = "CRelease"
            /\ head' = head + 1
            /\ pc' = [pc EXCEPT !["consumer"] = "CWait"]
            /\ UNCHANGED << buf, tail, next, got >>

Consumer == CWait \/ CRead \/ CRelease

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == Producer \/ Consumer
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ buf \in [0..(Slots - 1) -> 0..Items]
    /\ head \in 0..Items
    /\ tail \in 0..Items
    /\ next \in 1..(Items + 1)
    /\ got \in Seq(0..Items)
    /\ pc \in [{"producer", "consumer"} ->
               {"PWait", "PWrite", "PPublish", "CWait", "CRead", "CRelease", "Done"}]

\* The consumer received 1, 2, 3, ... in order: nothing skipped, repeated,
\* reordered, or read from a slot before its item was written.
InOrder == \A i \in 1..Len(got) : got[i] = i

\* The checks stay true until they are acted on. While the producer is
\* between its wait and its publish, the slot it writes is still free; while
\* the consumer is between its wait and its release, the slot it reads still
\* holds an item.
RoomHeld == pc["producer"] \in {"PWrite", "PPublish"} => tail - head < Slots
ItemHeld == pc["consumer"] \in {"CRead", "CRelease"} => tail - head > 0

\* Witnesses: the ring was full, a slot was reused, and every item arrived.
Full == tail - head = Slots
Wrapped == tail > Slots
AllReceived == Len(got) = Items
=============================================================================

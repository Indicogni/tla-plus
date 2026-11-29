\* UNTRUSTED FOLDER. This file is course-written, not AI output: the course's check placed beside a canned AI fixture. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE RingBufferFinest ---------------------------
(* The agent's algorithm with every statement in its own label: the local
   updates that shared a label with a shared access are split off. PPublish
   becomes PPublish (tail) and PNext (next); CRead becomes CRead (the slot,
   into the local item) and CAppend (got). If bundling local work into a
   step had hidden an interleaving, this model would show it. *)
EXTENDS Naturals, Sequences

CONSTANTS Items, Slots

(* --algorithm RingBufferFinest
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
  PNext:
      next := next + 1;
    end while;
end process;

process Consumer = "consumer"
variables got = << >>, item = 0;
begin
  CWait:
    while Len(got) < Items do
      await tail - head > 0;
  CRead:
      item := buf[head % Slots];
  CAppend:
      got := Append(got, item);
  CRelease:
      head := head + 1;
    end while;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, buf, head, tail, next, got, item

vars == << pc, buf, head, tail, next, got, item >>

ProcSet == {"producer"} \cup {"consumer"}

Init == (* Global variables *)
        /\ buf = [s \in 0..(Slots - 1) |-> 0]
        /\ head = 0
        /\ tail = 0
        (* Process Producer *)
        /\ next = 1
        (* Process Consumer *)
        /\ got = << >>
        /\ item = 0
        /\ pc = [self \in ProcSet |-> CASE self = "producer" -> "PWait"
                                        [] self = "consumer" -> "CWait"]

PWait == /\ pc["producer"] = "PWait"
         /\ IF next <= Items
               THEN /\ tail - head < Slots
                    /\ pc' = [pc EXCEPT !["producer"] = "PWrite"]
               ELSE /\ pc' = [pc EXCEPT !["producer"] = "Done"]
         /\ UNCHANGED << buf, head, tail, next, got, item >>

PWrite == /\ pc["producer"] = "PWrite"
          /\ buf' = [buf EXCEPT ![tail % Slots] = next]
          /\ pc' = [pc EXCEPT !["producer"] = "PPublish"]
          /\ UNCHANGED << head, tail, next, got, item >>

PPublish == /\ pc["producer"] = "PPublish"
            /\ tail' = tail + 1
            /\ pc' = [pc EXCEPT !["producer"] = "PNext"]
            /\ UNCHANGED << buf, head, next, got, item >>

PNext == /\ pc["producer"] = "PNext"
         /\ next' = next + 1
         /\ pc' = [pc EXCEPT !["producer"] = "PWait"]
         /\ UNCHANGED << buf, head, tail, got, item >>

Producer == PWait \/ PWrite \/ PPublish \/ PNext

CWait == /\ pc["consumer"] = "CWait"
         /\ IF Len(got) < Items
               THEN /\ tail - head > 0
                    /\ pc' = [pc EXCEPT !["consumer"] = "CRead"]
               ELSE /\ pc' = [pc EXCEPT !["consumer"] = "Done"]
         /\ UNCHANGED << buf, head, tail, next, got, item >>

CRead == /\ pc["consumer"] = "CRead"
         /\ item' = buf[head % Slots]
         /\ pc' = [pc EXCEPT !["consumer"] = "CAppend"]
         /\ UNCHANGED << buf, head, tail, next, got >>

CAppend == /\ pc["consumer"] = "CAppend"
           /\ got' = Append(got, item)
           /\ pc' = [pc EXCEPT !["consumer"] = "CRelease"]
           /\ UNCHANGED << buf, head, tail, next, item >>

CRelease == /\ pc["consumer"] = "CRelease"
            /\ head' = head + 1
            /\ pc' = [pc EXCEPT !["consumer"] = "CWait"]
            /\ UNCHANGED << buf, tail, next, got, item >>

Consumer == CWait \/ CRead \/ CAppend \/ CRelease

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
    /\ item \in 0..Items

InOrder == \A i \in 1..Len(got) : got[i] = i

\* The agent's two stability invariants, over the finer labels.
RoomHeld == pc["producer"] \in {"PWrite", "PPublish"} => tail - head < Slots
ItemHeld == pc["consumer"] \in {"CRead", "CAppend", "CRelease"} => tail - head > 0

Full == tail - head = Slots
Wrapped == tail > Slots
AllReceived == Len(got) = Items
=============================================================================

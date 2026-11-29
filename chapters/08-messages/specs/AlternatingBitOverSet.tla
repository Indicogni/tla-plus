\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE AlternatingBitOverSet -------------------------
(* AlternatingBit with one change: both networks are sets, as in 08-01 and
   08-02. A set loses, duplicates and reorders without being told to, so the
   explicit lose and duplicate actions are gone. The sender, the receiver and
   their bits are exactly as before. It abstracts away timers, checksums, and
   what the data means. *)
EXTENDS Naturals, Sequences

CONSTANT N  \* messages to transfer, 1..N; the cfg uses 2, so the bit flips
            \* once and comes back to 0 at the receiver

VARIABLES
    next,       \* sender: the message it is sending; N + 1 when all are acked
    sbit,       \* sender: the bit on that message
    rbit,       \* receiver: the bit it expects next
    delivered,  \* receiver: data handed to the application, in order
    dataNet,    \* CHANGED: a set of << data, bit >> in flight, never removed
    ackNet      \* CHANGED: a set of bits in flight, never removed

vars == << next, sbit, rbit, delivered, dataNet, ackNet >>

Bits == {0, 1}

TypeOK ==
    /\ next \in 1..(N + 1)
    /\ sbit \in Bits
    /\ rbit \in Bits
    /\ delivered \in Seq(1..N)
    /\ dataNet \subseteq (1..N) \X Bits
    /\ ackNet \subseteq Bits

Init ==
    /\ next = 1
    /\ sbit = 0
    /\ rbit = 0
    /\ delivered = << >>
    /\ dataNet = {}
    /\ ackNet = {}

\* The sender (re)sends the current message.
Send ==
    /\ next <= N
    /\ dataNet' = dataNet \cup {<< next, sbit >>}
    /\ UNCHANGED << next, sbit, rbit, delivered, ackNet >>

\* The receiver takes any message in the network. A new bit means new data:
\* deliver it and expect the other bit. An old bit is a duplicate: drop it.
\* Either way, acknowledge the bit it carried.
Receive(m) ==
    /\ m \in dataNet
    /\ IF m[2] = rbit
          THEN /\ delivered' = Append(delivered, m[1])
               /\ rbit' = 1 - rbit
          ELSE UNCHANGED << delivered, rbit >>
    /\ ackNet' = ackNet \cup {m[2]}
    /\ UNCHANGED << next, sbit, dataNet >>

\* The sender takes any acknowledgement in the network. Its own bit means the
\* current message got through: move on and flip the bit.
GetAck(b) ==
    /\ b \in ackNet
    /\ IF b = sbit /\ next <= N
          THEN /\ next' = next + 1
               /\ sbit' = 1 - sbit
          ELSE UNCHANGED << next, sbit >>
    /\ UNCHANGED << rbit, delivered, dataNet, ackNet >>

Next ==
    \/ Send
    \/ \E m \in (1..N) \X Bits : Receive(m)
    \/ \E b \in Bits : GetAck(b)

Spec == Init /\ [][Next]_vars

\* The requirement: the application gets 1, 2, 3, ... with nothing skipped,
\* repeated or out of order.
InOrder == \A i \in 1..Len(delivered) : delivered[i] = i

\* The sender moves past a message only after the receiver delivered it.
NoSkip == next - 1 <= Len(delivered)

\* Witnesses: everything delivered, and everything acknowledged.
AllDelivered == Len(delivered) = N
AllAcked == next = N + 1
=============================================================================

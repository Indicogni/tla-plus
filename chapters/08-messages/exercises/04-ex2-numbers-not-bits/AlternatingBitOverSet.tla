\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE AlternatingBitOverSet -------------------------
(* AlternatingBitOverSet, to repair: both networks are sets, which lose,
   duplicate and reorder. The repair tags messages and acknowledgements with
   the message number instead of trusting the bit. The bits stay in the
   messages; once the repair is in, nothing reads them. It abstracts away
   timers, checksums, and what the data means. *)
EXTENDS Naturals, Sequences

CONSTANT N  \* messages to transfer, 1..N; the cfg uses 3, so the bit
            \* comes back to 0 and message 3 carries the same bit as message 1

VARIABLES
    next,       \* sender: the message it is sending; N + 1 when all are acked
    sbit,       \* sender: the bit on that message
    rbit,       \* receiver: the bit it expects next
    delivered,  \* receiver: data handed to the application, in order
    dataNet,    \* a set of << data, bit >> in flight, never removed
    ackNet      \* a set of acknowledgements in flight, never removed: bits
                \* in the starter, message numbers once you repair it

vars == << next, sbit, rbit, delivered, dataNet, ackNet >>

Bits == {0, 1}

TypeOK ==
    /\ next \in 1..(N + 1)
    /\ sbit \in Bits
    /\ rbit \in Bits
    /\ delivered \in Seq(1..N)
    /\ dataNet \subseteq (1..N) \X Bits
    /\ ackNet \subseteq 0..N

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

\* The receiver takes any message in the network. If it is new data, deliver
\* it. Otherwise it is a duplicate: drop it. Either way, acknowledge it.
Receive(m) ==
    /\ m \in dataNet
\* >>> GAP g1 (core): InOrder must hold over set networks. Change only how Receive decides what is new data, and what it acknowledges.
    /\ IF m[2] = rbit                        \* GAP
          THEN /\ delivered' = Append(delivered, m[1])
               /\ rbit' = 1 - rbit
          ELSE UNCHANGED << delivered, rbit >>
    /\ ackNet' = ackNet \cup {m[2]}          \* GAP
\* <<< GAP g1
    /\ UNCHANGED << next, sbit, dataNet >>

\* The sender takes any acknowledgement in the network. If it acknowledges the
\* current message, move on and flip the bit.
GetAck(b) ==
    /\ b \in ackNet
\* >>> GAP g2 (core): NoSkip must hold too. Change only how the sender decides that its current message got through.
    /\ IF b = sbit /\ next <= N              \* GAP
\* <<< GAP g2
          THEN /\ next' = next + 1
               /\ sbit' = 1 - sbit
          ELSE UNCHANGED << next, sbit >>
    /\ UNCHANGED << rbit, delivered, dataNet, ackNet >>

Next ==
    \/ Send
    \/ \E m \in (1..N) \X Bits : Receive(m)
    \/ \E b \in 0..N : GetAck(b)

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

\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE AlternatingBit ----------------------------
(* Stop-and-wait with a one-bit tag, over two queues that keep order but may
   lose and duplicate what they carry. The sender tags message k with a bit
   and resends it until an acknowledgement with that bit comes back; then it
   flips the bit and moves on. The receiver delivers a message only if its bit
   is the one it expects. Message k carries the number k as its data. It
   abstracts away timers, checksums, and what the data means. *)
EXTENDS Naturals, Sequences

CONSTANTS
    N,      \* messages to transfer, 1..N; the cfg uses 3, so the bit comes
            \* back to 0 and message 3 carries the same bit as message 1
    Cap     \* most items a queue holds; the cfg uses 2, enough for a resend
            \* or a duplicate to sit behind the original

VARIABLES
    next,       \* sender: the message it is sending; N + 1 when all are acked
    sbit,       \* sender: the bit on that message
    rbit,       \* receiver: the bit it expects next
    delivered,  \* receiver: data handed to the application, in order
    dataChan,   \* queue of << data, bit >> from sender to receiver
    ackChan     \* queue of bits from receiver to sender

vars == << next, sbit, rbit, delivered, dataChan, ackChan >>

Bits == {0, 1}

TypeOK ==
    /\ next \in 1..(N + 1)
    /\ sbit \in Bits
    /\ rbit \in Bits
    /\ delivered \in Seq(1..N)
    /\ dataChan \in Seq((1..N) \X Bits)
    /\ ackChan \in Seq(Bits)

Init ==
    /\ next = 1
    /\ sbit = 0
    /\ rbit = 0
    /\ delivered = << >>
    /\ dataChan = << >>
    /\ ackChan = << >>

\* The queue without its i-th item, and with its i-th item doubled.
Drop(q, i) == SubSeq(q, 1, i - 1) \o SubSeq(q, i + 1, Len(q))
Double(q, i) == SubSeq(q, 1, i) \o SubSeq(q, i, Len(q))

\* The sender (re)sends the current message. Nothing stops it resending.
Send ==
    /\ next <= N
    /\ Len(dataChan) < Cap
    /\ dataChan' = Append(dataChan, << next, sbit >>)
    /\ UNCHANGED << next, sbit, rbit, delivered, ackChan >>

\* The receiver takes the front message. A new bit means new data: deliver it
\* and expect the other bit. An old bit is a duplicate: drop it. Either way,
\* acknowledge the bit it carried.
Receive ==
    /\ dataChan # << >>
    /\ Len(ackChan) < Cap
    /\ LET m == Head(dataChan) IN
        /\ IF m[2] = rbit
              THEN /\ delivered' = Append(delivered, m[1])
                   /\ rbit' = 1 - rbit
              ELSE UNCHANGED << delivered, rbit >>
        /\ ackChan' = Append(ackChan, m[2])
    /\ dataChan' = Tail(dataChan)
    /\ UNCHANGED << next, sbit >>

\* The sender takes the front acknowledgement. Its own bit means the current
\* message got through: move on and flip the bit. The other bit is stale.
GetAck ==
    /\ ackChan # << >>
    /\ IF Head(ackChan) = sbit
          THEN /\ next' = next + 1
\* >>> GAP g1 (warm-up): the current message got through: the next one goes out with the other bit.
               /\ sbit' = sbit               \* GAP
\* <<< GAP g1
          ELSE UNCHANGED << next, sbit >>
    /\ ackChan' = Tail(ackChan)
    /\ UNCHANGED << rbit, delivered, dataChan >>

\* The queues misbehave: lose an item, or duplicate one in place.
LoseData(i) ==
    /\ i \in 1..Len(dataChan)
    /\ dataChan' = Drop(dataChan, i)
    /\ UNCHANGED << next, sbit, rbit, delivered, ackChan >>

DuplicateData(i) ==
    /\ i \in 1..Len(dataChan)
    /\ Len(dataChan) < Cap
    /\ dataChan' = Double(dataChan, i)
    /\ UNCHANGED << next, sbit, rbit, delivered, ackChan >>

LoseAck(i) ==
    /\ i \in 1..Len(ackChan)
    /\ ackChan' = Drop(ackChan, i)
    /\ UNCHANGED << next, sbit, rbit, delivered, dataChan >>

DuplicateAck(i) ==
    /\ i \in 1..Len(ackChan)
    /\ Len(ackChan) < Cap
    /\ ackChan' = Double(ackChan, i)
    /\ UNCHANGED << next, sbit, rbit, delivered, dataChan >>

\* Everything is acknowledged and both queues are empty: the last state repeats.
Finished ==
    /\ next = N + 1
    /\ dataChan = << >>
    /\ ackChan = << >>
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Receive
    \/ GetAck
    \/ \E i \in 1..Cap : LoseData(i)
    \/ \E i \in 1..Cap : DuplicateData(i)
    \/ \E i \in 1..Cap : LoseAck(i)
    \/ \E i \in 1..Cap : DuplicateAck(i)
    \/ Finished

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

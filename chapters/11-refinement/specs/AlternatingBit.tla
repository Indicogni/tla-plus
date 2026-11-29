\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE AlternatingBit ----------------------------
(* The alternating bit protocol over two lossy FIFO channels. The sender tags
   each message with one bit and resends it until an ack with that bit comes
   back; the receiver delivers a message only if its bit is the one it
   expects. It abstracts away timers (a resend may happen at any time),
   checksums and message contents beyond the three messages of Input. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Input,  \* the messages to send, in order; the cfgs use three, so the bit wraps
    Cap     \* how many messages each channel holds; the cfgs use 2, so a resend
            \* can sit behind an older copy of the same message

VARIABLES
    sent,   \* how many messages of Input the sender has taken
    busy,   \* TRUE while the sender waits for the ack of message sent
    sbit,   \* the bit the sender attaches
    rbit,   \* the bit the receiver expects next
    out,    \* messages delivered, in order
    dataCh, \* <<bit, message>> pairs in flight to the receiver, oldest first
    ackCh   \* bits in flight back to the sender, oldest first

\* The cfgs set Input <- ThreeMessages: a cfg cannot write a sequence.
ThreeMessages == << "a", "b", "c" >>

vars == << sent, busy, sbit, rbit, out, dataCh, ackCh >>

Msgs == {Input[i] : i \in 1..Len(Input)}

TypeOK ==
    /\ sent \in 0..Len(Input)
    /\ busy \in BOOLEAN
    /\ sbit \in {0, 1}
    /\ rbit \in {0, 1}
    /\ out \in Seq(Msgs)
    /\ dataCh \in Seq({0, 1} \X Msgs)
    /\ ackCh \in Seq({0, 1})

Init ==
    /\ sent = 0
    /\ busy = FALSE
    /\ sbit = 0
    /\ rbit = 0
    /\ out = << >>
    /\ dataCh = << >>
    /\ ackCh = << >>

\* The sender takes the next message once the previous one is acked.
Accept ==
    /\ ~busy
    /\ sent < Len(Input)
    /\ sent' = sent + 1
    /\ busy' = TRUE
    /\ UNCHANGED << sbit, rbit, out, dataCh, ackCh >>

\* The sender (re)sends its current message, if the channel has room.
SendData ==
    /\ busy
    /\ Len(dataCh) < Cap
    /\ dataCh' = Append(dataCh, << sbit, Input[sent] >>)
    /\ UNCHANGED << sent, busy, sbit, rbit, out, ackCh >>

\* The receiver takes the oldest message, delivers it if the bit is the one
\* it expects, and acks the bit it saw (the ack is lost if the channel is full).
RcvData ==
    /\ dataCh # << >>
    /\ dataCh' = Tail(dataCh)
    /\ IF Head(dataCh)[1] = rbit
          THEN /\ out' = Append(out, Head(dataCh)[2])
               /\ rbit' = 1 - rbit
          ELSE UNCHANGED << out, rbit >>
    /\ ackCh' = IF Len(ackCh) < Cap THEN Append(ackCh, Head(dataCh)[1]) ELSE ackCh
    /\ UNCHANGED << sent, busy, sbit >>

\* The sender takes the oldest ack; the right bit ends the wait and flips sbit.
RcvAck ==
    /\ ackCh # << >>
    /\ ackCh' = Tail(ackCh)
    /\ IF busy /\ Head(ackCh) = sbit
          THEN /\ busy' = FALSE
               /\ sbit' = 1 - sbit
          ELSE UNCHANGED << busy, sbit >>
    /\ UNCHANGED << sent, rbit, out, dataCh >>

\* The network drops the oldest message in either channel.
LoseData ==
    /\ dataCh # << >>
    /\ dataCh' = Tail(dataCh)
    /\ UNCHANGED << sent, busy, sbit, rbit, out, ackCh >>

LoseAck ==
    /\ ackCh # << >>
    /\ ackCh' = Tail(ackCh)
    /\ UNCHANGED << sent, busy, sbit, rbit, out, dataCh >>

\* Every message is acked and the channels are empty: the designed end.
Finished ==
    /\ sent = Len(Input)
    /\ ~busy
    /\ dataCh = << >>
    /\ ackCh = << >>
    /\ UNCHANGED vars

Next ==
    \/ Accept
    \/ SendData
    \/ RcvData
    \/ RcvAck
    \/ LoseData
    \/ LoseAck
    \/ Finished

Spec == Init /\ [][Next]_vars

\* A first attempt at fairness, by someone who reached for weak fairness on
\* both sides: the sender keeps resending while it waits, and the receiver
\* keeps taking messages. Lesson 11-05 checks ReliableChannel's Liveness on
\* FairSpec, and the Warm-up 11-05-ex1 asks whether this is enough. Nothing
\* here makes the sender take the next message or read an ack, because
\* ReliableChannel's Liveness does not ask for that.
Fairness ==
    /\ WF_vars(SendData)
    /\ WF_vars(RcvData)

FairSpec == Spec /\ Fairness

\* Witness: everything was delivered.
AllDelivered == out = Input
=============================================================================

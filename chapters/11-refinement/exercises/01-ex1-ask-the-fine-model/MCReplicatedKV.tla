\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCReplicatedKV ----------------------------
(* The course's checks of your AckMeansCopied, on two variants of the same
   protocol. Leave this file as it is.

   QuietCrashSpec: the backup crashes only while no ack is in flight. There
   the answer to the lesson's question is "never", so a claim that states
   the question must pass, and a claim that is stricter than the question
   fails.

   EarlyAckSpec: no crash, but the backup acks a sync as soon as it receives
   it and installs the copy one step later. There the client is told "done"
   while the backup is still behind, so a claim that states the question
   must fail. Both copies start written, so the backup that is behind is
   never empty, and it differs from the primary in one key only: a claim
   that asks only for a non-empty backup, or for some key to agree, holds
   there, and so is caught. *)
EXTENDS ReplicatedKV

\* The crash, allowed only when no ack is on its way to the client.
QuietCrash ==
    /\ \A m \in net : m.type # "ack"
    /\ BackupCrash

QuietCrashNext ==
    \/ \E k \in Keys, v \in Vals : ClientPut(k, v)
    \/ PrimaryApply
    \/ BackupApply
    \/ ClientAck
    \/ QuietCrash

QuietCrashSpec == Init /\ [][QuietCrashNext]_vars

\* The backup takes a sync and acks it at once; the copy waits in an
\* "install" message, and the backup takes no new sync until it is
\* installed. These messages are outside Messages, so the early-ack cfg does
\* not check TypeOK.
EarlyAck ==
    \E m \in net :
        /\ m.type = "sync"
        /\ \A x \in net : x.type # "install"
        /\ net' = (net \ {m}) \cup {[type |-> "ack"], [type |-> "install", map |-> m.map]}
        /\ UNCHANGED << primary, backup, busy >>

Install ==
    \E m \in net :
        /\ m.type = "install"
        /\ backup' = m.map
        /\ net' = net \ {m}
        /\ UNCHANGED << primary, busy >>

EarlyAckNext ==
    \/ \E k \in Keys, v \in Vals : ClientPut(k, v)
    \/ PrimaryApply
    \/ EarlyAck
    \/ Install
    \/ ClientAck

\* Both copies start as if an earlier write of the same value to every key
\* had completed, so the backup holds something in every state.
Seeded == [k \in Keys |-> CHOOSE v \in Vals : TRUE]

EarlyAckInit ==
    /\ primary = Seeded
    /\ backup = Seeded
    /\ net = {}
    /\ busy = FALSE

EarlyAckSpec == EarlyAckInit /\ [][EarlyAckNext]_vars
=============================================================================

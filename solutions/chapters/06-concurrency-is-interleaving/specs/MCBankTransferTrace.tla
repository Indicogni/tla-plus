\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCBankTransferTrace -------------------------
(* A check on the course's prose, not a lesson model. Lesson 06-03 says of
   specs/BankTransfer.tla that in every shortest run that breaks Conserved,
   a debit and a credit of the same account overlap: one transfer reads the
   balance, the other writes it, and the first writes back its old copy.
   TLC breaks ties between equally short traces in its own way, so this
   module checks the description against every shortest violating run. It
   adds one history variable that records whether any write has used a copy
   that no longer matched the balance it was read from. *)
EXTENDS BankTransfer, TLC

VARIABLE staleWrite  \* TRUE once some write has used an out-of-date copy

\* The step about to be taken is transfer t's write to account x, made from
\* a copy that no longer matches x: the other transfer wrote x after t read
\* it. Each account is debited by one transfer and credited by the other,
\* so that other write is always the opposite kind.
StaleStep ==
    \E t \in Transfers :
        \/ pc[t] = "writeFrom" /\ pc'[t] = "readTo" /\ tmp[t] # acct[From[t]]
        \/ pc[t] = "writeTo" /\ pc'[t] = "done" /\ tmp[t] # acct[To[t]]

HInit == Init /\ staleWrite = FALSE

HNext == Next /\ staleWrite' = (staleWrite \/ StaleStep)

HSpec == HInit /\ [][HNext]_<< vars, staleWrite >>

\* A state that breaks Conserved at most seven levels from the start (an
\* initial state is at level 1), so the run to it has at most six steps: as
\* short as a violating run gets in this model. The witness checks that such
\* a state exists.
ShortestBreak == ~Conserved /\ TLCGet("level") <= 7

\* What the prose says: in any such run, some write used a stale copy.
BreakNeedsStaleWrite == ShortestBreak => staleWrite
=============================================================================

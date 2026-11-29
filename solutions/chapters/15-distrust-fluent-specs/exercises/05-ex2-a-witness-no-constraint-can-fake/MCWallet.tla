\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE MCWallet --------------------------------
(* Your witness RealWork, checked the way ./tla checks every witness: NoRealWork
   is an invariant, and a violation of it is the evidence that RealWork is
   reachable. MCWallet.gamed.cfg runs the same check with the agent's
   CONSTRAINT NoTimeouts from 15-05, which keeps every property green. *)
EXTENDS Wallet

\* >>> GAP g1 (core): a state the honest model reaches only by doing the retry's real work, and the constrained model never reaches.
RealWork == attempts = MaxAttempts /\ client = "done"
\* <<< GAP g1

NoRealWork == ~RealWork

\* The agent's constraint from 15-ai11, word for word.
NoTimeouts == client # "timedout"

\* A subtler cut, for MCWallet.gamed2.cfg: the client may retry, but TLC
\* explores no state after a retry in which a reply is on its way, so no
\* retry is ever answered. A witness that needs only a retry is reached here.
NoAnsweredRetry == attempts < MaxAttempts \/ reps = 0
=============================================================================

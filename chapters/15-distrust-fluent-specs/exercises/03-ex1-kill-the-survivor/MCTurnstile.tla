\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCTurnstile ------------------------------
(* Two mutants for judging Accounted. The first survives TypeOK: Push takes
   the credit but forgets to count the person, and every counter stays in
   range. The second counts each person at the coin slot instead of at the
   arm: by the end the count is right, but in between it runs ahead. Your
   Accounted must be violated on both. Leave this file and its cfgs as they
   are. *)
EXTENDS Turnstile

PushUncounted ==
    /\ credit > 0
    /\ credit' = credit - 1
    /\ UNCHANGED << paid, entries >>

MutantNext ==
    \/ Coin
    \/ PushUncounted
    \/ Done

MutantSpec == Init /\ [][MutantNext]_vars

CoinCounted ==
    /\ paid < MaxCoins
    /\ credit' = credit + 1
    /\ paid' = paid + 1
    /\ entries' = entries + 1

PushNotCounted ==
    /\ credit > 0
    /\ credit' = credit - 1
    /\ UNCHANGED << paid, entries >>

EarlyNext ==
    \/ CoinCounted
    \/ PushNotCounted
    \/ Done

EarlySpec == Init /\ [][EarlyNext]_vars
=============================================================================

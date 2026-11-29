\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE PaidWebhookProps ----------------------------
(* What the shop's owner requires of the webhook handler, stated over the
   spec's variables and independent of how the actions are written. *)
EXTENDS PaidWebhook

\* >>> GAP g1 (capstone): "We never credit an order twice."
CreditOnce == \A o \in Orders : credits[o] <= 1
\* <<< GAP g1

\* >>> GAP g2 (capstone): "When the provider hears 'got it', the money is in the ledger."
AckedMeansCredited == \A o \in acked : credits[o] >= 1
\* <<< GAP g2

\* >>> GAP g3 (capstone): "Every paid order is credited in the end."
EveryPaidCredited == \A o \in Orders : (o \in paid) ~> (credits[o] >= 1)
\* <<< GAP g3

\* Witnesses, supplied. A state cannot remember its past, so each one names a
\* state that only the real work can produce.
\* DuplicateAbsorbed: the provider already has an acknowledgement for o and
\* another one is in flight. Only a second Handle(o) can send it, and since
\* Handle takes the event off the network, only a retry can bring o back
\* after the first: a duplicate arrived and was handled.
DuplicateAbsorbed ==
    \E o \in Orders : o \in acked /\ o \in acks /\ credits[o] = 1
\* BothSettled: both orders acknowledged, and each credited once, no more and
\* no less. The credits matter: a handler that acknowledges without crediting
\* must not reach it.
BothSettled == acked = Orders /\ \A o \in Orders : credits[o] = 1
=============================================================================

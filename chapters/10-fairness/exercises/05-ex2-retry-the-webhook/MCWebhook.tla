\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE MCWebhook -------------------------------
(* The course's checks of your webhook. CeilingSpec is the most fairness you
   may assume: strong fairness on delivering and on retrying, and nothing at
   all about losing requests or about orders happening. SendDiscipline says
   when a request may be in flight: only after the order event, and never
   once the partner has confirmed. MCWebhook.cfg checks both. Leave this file
   as it is. *)
EXTENDS Webhook

SendDiscipline ==
    /\ inflight => fired
    /\ confirmed => ~inflight

CeilingSpec ==
    /\ Spec
    /\ SF_vars(Deliver)
    /\ SF_vars(Retry)
=============================================================================

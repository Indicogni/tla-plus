\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE MCWebhook -------------------------------
(* The course's checks of your webhook. CeilingSpec is the most fairness you
   may assume: strong fairness on delivering and on retrying, and nothing at
   all about losing requests or about orders happening. SendDiscipline says
   when a request may be in flight: only after the order event, and never
   once the partner has confirmed. OnlyDeliveryConfirms and RetrySends say
   that only a delivered request confirms the order, and that a retry sends
   a request. MCWebhook.cfg checks all of them. Leave this file as it is. *)
EXTENDS Webhook

SendDiscipline ==
    /\ inflight => fired
    /\ confirmed => ~inflight

OnlyDeliveryConfirms ==
    [][(~confirmed /\ confirmed') => (inflight /\ ~inflight')]_vars

RetrySends ==
    [][Retry => (inflight' /\ UNCHANGED << fired, confirmed >>)]_vars

CeilingSpec ==
    /\ Spec
    /\ SF_vars(Deliver)
    /\ SF_vars(Retry)
=============================================================================

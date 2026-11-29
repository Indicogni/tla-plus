\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCLeaseKVLateRenew -------------------------
(* The contract check on a changed spec (lesson 14-05). A contributor edited
   Spec.tla so that the holder may renew after its lease ran out, and left
   Props.tla alone. LeaseKVProps EXTENDS LeaseKV; INSTANCE evaluates the
   owner's definitions over this module's variables, which move the way
   LeaseKVLateRenew says. *)
EXTENDS LeaseKVLateRenew

Owner == INSTANCE LeaseKVProps

OwnerLeaseNeverTooLong == Owner!LeaseNeverTooLong
OwnerNoWriteWithoutLease == Owner!NoWriteWithoutLease
OwnerNoRenewAfterExpiry == Owner!NoRenewAfterExpiry

\* A draft of the same rule, stated over the action instead of the variables:
\* "a renewal happens only on a valid lease". Owner!Renew is LeaseKV's Renew,
\* which already contains the guard, so this is true of every step by
\* definition, whatever the contributor's Renew does.
DraftRenewOnlyWhenValid ==
    [][\A c \in Clients : Owner!Renew(c) => Owner!Valid(c)]_vars
=============================================================================

\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCLockServer -----------------------------
(* The course's check that your intent is loose enough: the lock server,
   seen through the mapping holder <- owner, must be a behavior of your
   AtomicLock. Leave this file as it is. *)
EXTENDS LockServer

Lock == INSTANCE AtomicLock WITH holder <- owner

LockInit == Lock!Init
LockStep == [][Lock!Next]_Lock!vars

\* Witness on the shadow: the abstract lock is taken.
ShadowHeld == Lock!Held
=============================================================================

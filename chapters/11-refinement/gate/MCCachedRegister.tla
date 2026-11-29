\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCCachedRegister ---------------------------
(* Gate step 7 as a check you can run yourself: your Ref!Spec on your spec,
   split into its two halves so that a failure names the half that failed,
   with a witness on the register's value. When it fails, ./tla prints the
   trace, and ./tla trace --full shows every variable. Leave this file as it
   is. *)
EXTENDS CachedRegisterProps

RefInit == Ref!Init
RefStep == [][Ref!Next]_Ref!vars

\* Witness on the shadow: the register, read off through your mapping,
\* holds a stored value.
RefStored == Ref!Stored
=============================================================================

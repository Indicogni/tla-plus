\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCFileSave ------------------------------
(* Twin step 7 as a check you can run yourself: your Ref!Spec on your spec,
   split into its two halves so that a failure names the half that failed,
   with a witness on the file's contents. When it fails, ./tla prints the
   trace, and ./tla trace --full shows every variable. Leave this file as it
   is. *)
EXTENDS FileSaveProps

RefInit == Ref!Init
RefStep == [][Ref!Next]_Ref!vars

\* Witness on the shadow: the atomic file, read off through your mapping,
\* holds saved contents.
RefHasContents == Ref!HasContents
=============================================================================

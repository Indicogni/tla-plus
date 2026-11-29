\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCConfigPushGrader --------------------------
(* The course's check of your Push, with three versions. A push sends one
   version, the one it numbers: no step may put any other version into the
   network. Leave this file as it is. *)
EXTENDS ConfigPush

\* Every version that enters the network in a step is the one just pushed.
OnlyTheNewVersionEnters == [][msgs' \ msgs \subseteq {sent'}]_vars
=============================================================================

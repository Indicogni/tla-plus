\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------- MODULE MCConfigPushQueueGrader -----------------------
(* The course's check of your Apply, with three versions. A queue hands over
   its front and nothing else: every step that takes a version out of the
   channel takes the first one, and the replica applies that version as it
   is. A replica that skips older versions while the channel still reorders
   fails here, because the fix belongs in the queue. Leave this file as it
   is. *)
EXTENDS ConfigPushQueue

\* A step that shortens the channel removes its head, and the replica then
\* holds the version that was at the head.
TakesFront ==
    [][Len(chan') < Len(chan) => chan' = Tail(chan) /\ current' = Head(chan)]_vars
=============================================================================

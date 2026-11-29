\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCHistoryFlagClient -------------------------
(* The course's checks around your HistoryFlagClient. Leave this file as it
   is.

   MCHistoryFlagClient.keep.cfg checks that your history only remembers: the
   client starts as FlagClient starts, and every publish FlagClient allows
   is still allowed and does the same to the client.

   MCHistoryFlagClient.fallback.cfg runs a new app release (README step 5). *)
EXTENDS HistoryFlagClient

StartsAsFlagClient == Init

PublishKept ==
    /\ \A v \in Values : ENABLED Publish(v) => ENABLED HPublish(v)

PublishSame ==
    [][\A v \in Values : HPublish(v) => Publish(v)]_<< vars, everPublished >>

\* The new release: while its cache holds nothing, the app runs with a
\* built-in default instead of waiting for the server.
Default == CHOOSE v \in Values : TRUE

HFallback ==
    /\ cache = Unset
    /\ active = Unset
    /\ active' = Default
    /\ UNCHANGED << server, cache, everPublished >>

FallbackSpec == HInit /\ [][HNext \/ HFallback]_<< vars, everPublished >>
=============================================================================

\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCAcceptStaleLinks --------------------
(* Runs the owner's property OnlyLiveLinksWork on mutant AcceptStaleLinks.
   The step it judges is ResetLinksProps' LiveLinkStep, unchanged: INSTANCE
   substitutes the mutant's constants and variables, which have the same
   names. The box is written here so that TLC reports the property under
   its own name rather than as Owner!OnlyLiveLinksWork. *)
EXTENDS AcceptStaleLinks

Owner == INSTANCE ResetLinksProps

OnlyLiveLinksWork == [][Owner!LiveLinkStep]_vars

\* For MCAcceptStaleLinks.others.cfg and .others.live.cfg: the same mutant
\* against every other property, with the owner's witnesses.
AtMostOnce == Owner!AtMostOnce
OneLiveLink == Owner!OneLiveLink
LinksDie == Owner!LinksDie
NewestLinkWorks == Owner!NewestLinkWorks
RaceHandled == Owner!RaceHandled
=============================================================================

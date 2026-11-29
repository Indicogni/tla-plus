\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCKitchenMeasures --------------------------
(* The course's own check of your FillBig guard. Swap the two jugs, names and
   sizes, in the given FillSmall and you get the fill the comment describes:
   Mirror!FillSmall below is exactly that, read with the jugs swapped. Two
   checks compare FillBig with it in every reachable state. A guard that is
   never true, or true in too few states, fails here even when FillBig fires
   somewhere. Leave this file as it is. *)
EXTENDS KitchenMeasures

Mirror == INSTANCE KitchenMeasures
            WITH small <- big, big <- small, Small <- Big, Big <- Small

\* Every step FillBig takes is a step the mirrored fill takes.
FillMatchesMirror == [][FillBig => Mirror!FillSmall]_vars

\* Whenever the mirrored fill can happen, FillBig can take the same step.
FillWheneverMirror ==
    ENABLED Mirror!FillSmall => ENABLED (FillBig /\ Mirror!FillSmall)
=============================================================================

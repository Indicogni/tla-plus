\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCKitchenMeasures --------------------------
(* The course's own check of your PourBigIntoSmall. Swap the two jugs, names
   and sizes, in the given PourSmallIntoBig and you get the pour the exercise
   asks for: Mirror!PourSmallIntoBig below is exactly that, read with the
   jugs swapped. Two checks compare your action with it in every reachable
   state. A pour that moves nothing, moves the wrong amount, or pours only
   when everything fits fails one of them. Leave this file as it is. *)
EXTENDS KitchenMeasures

Mirror == INSTANCE KitchenMeasures
            WITH small <- big, big <- small, Small <- Big, Big <- Small

\* Every step your pour takes is a step the mirrored pour takes.
PourMatchesMirror == [][PourBigIntoSmall => Mirror!PourSmallIntoBig]_vars

\* Whenever the mirrored pour can happen, your pour can take the same step.
PourWheneverMirror ==
    ENABLED Mirror!PourSmallIntoBig
        => ENABLED (PourBigIntoSmall /\ Mirror!PourSmallIntoBig)
=============================================================================

\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the CP3 twin (the uplink). The engine copies this file
   to GateHidden.tla and checks it against the learner's spec. It extends
   UplinkProps, not Uplink, so that two checks can read the learner's
   mapping: without them an all-stutter mapping passes step 7 vacuously,
   and a broken mapping fails step 7 with no lesson named. *)
EXTENDS UplinkProps

\* @lesson 05-05
HiddenTypes ==
    /\ station \in {"idle", "sending", "confirmed"}
    /\ craft \in {"waiting", "done"}
    /\ link \subseteq Packets

\* The craft acts only on a command somebody issued.
\* @lesson 08-01
NoActionWithoutCommand == craft = "done" => station # "idle"

\* The link carries a reply only if the craft sent one.
\* @lesson 08-02
NoReplyWithoutAction == "reply" \in link => craft = "done"

\* @lesson 08-05
NoConfirmWithoutAction == station = "confirmed" => craft = "done"

\* A confirmed command stays confirmed.
\* @lesson 04-03
ConfirmIsFinal == [][station = "confirmed" => station' = "confirmed"]_station

\* The step that starts sending puts a command packet on the link.
\* @lesson 08-01
IssueSendsCmd ==
    [][(station = "idle" /\ station' = "sending") => "cmd" \in link']_vars

\* Through the mapping, the manual sees the command happen: issuing it is its
\* Send, the craft carrying it out its CarryOut, the reply arriving its
\* Report. An all-stutter mapping fails here.
\* @lesson 11-03
MappingSeesTheCommand ==
    [][ /\ (station = "idle" /\ station' = "sending") => Ref!Send
        /\ (craft = "waiting" /\ craft' = "done") => Ref!CarryOut
        /\ (station = "sending" /\ station' = "confirmed") => Ref!Report ]_vars

\* Through the mapping, every uplink step is a manual step or a stutter: the
\* box half of Ref!Spec, under a name TLC can report.
\* @lesson 11-04
MappingStepsAreManualSteps == [][Ref!StepOrStutter]_vars

\* Every command that is issued is carried out and confirmed. One
\* PROPERTY, not two, so that TLC names it when it fails.
\* @lesson 10-03
EveryCommandConfirmed ==
    /\ (station = "sending") ~> (craft = "done")
    /\ (station = "sending") ~> (station = "confirmed")

\* The command packet was lost before it reached the craft.
\* @lesson 08-02
CmdLostSeen == station = "sending" /\ craft = "waiting" /\ link = {}

\* The craft replied and the reply was lost: the station must try again.
\* @lesson 08-02
ReplyLostSeen == station = "sending" /\ craft = "done" /\ link = {}

\* The station repeated the command after the craft had replied, and that
\* copy is still in flight after the confirmation.
\* @lesson 08-03
StrayCmdAfterConfirm == station = "confirmed" /\ "cmd" \in link

\* A stray command packet reached the craft after confirmation, and the
\* craft replied to it: the craft cannot see the station.
\* @lesson 08-05
StrayReplyAfterConfirm == station = "confirmed" /\ "reply" \in link

\* @lesson 10-05
BothInFlight == "cmd" \in link /\ "reply" \in link
=============================================================================

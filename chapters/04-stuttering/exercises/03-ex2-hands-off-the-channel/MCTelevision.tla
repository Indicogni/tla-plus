\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCTelevision -----------------------------
(* The course's checks of your ChannelRule. Three televisions each have one
   firmware bug: one jumps back to channel 1 when it is switched on, one when
   the volume goes up, and one tunes two channels up when the programme guide
   opens. Nobody pressed a channel button in any case, so a ChannelRule that
   states the product manager's rule must catch all three. A fourth has a
   sleep timer that switches it off and turns the volume down; it leaves the
   channel alone, so the rule must let it pass. Leave this file as it is. *)
EXTENDS Television

\* Power on, and forget the channel.
ForgetfulPowerOn ==
    /\ ~power
    /\ power' = TRUE
    /\ channel' = 1
    /\ UNCHANGED volume

\* Volume up, and forget the channel.
ForgetfulVolumeUp ==
    /\ power
    /\ volume < Loudest
    /\ volume' = volume + 1
    /\ channel' = 1
    /\ UNCHANGED power

PowerBugNext ==
    \/ ForgetfulPowerOn
    \/ PowerOff
    \/ ChannelUp
    \/ ChannelDown
    \/ VolumeUp
    \/ VolumeDown

VolumeBugNext ==
    \/ PowerOn
    \/ PowerOff
    \/ ChannelUp
    \/ ChannelDown
    \/ ForgetfulVolumeUp
    \/ VolumeDown

\* Open the programme guide, and tune two channels up.
ForgetfulGuide ==
    /\ power
    /\ channel' = ((channel + 1) % Channels) + 1
    /\ UNCHANGED << power, volume >>

GuideBugNext ==
    \/ Next
    \/ ForgetfulGuide

PowerBugSpec == Init /\ [][PowerBugNext]_vars
VolumeBugSpec == Init /\ [][VolumeBugNext]_vars
GuideBugSpec == Init /\ [][GuideBugNext]_vars

\* The sleep timer: the set switches off and the volume goes to 0. The
\* channel stays where it was.
SleepTimer ==
    /\ power
    /\ power' = FALSE
    /\ volume' = 0
    /\ UNCHANGED channel

SleepNext ==
    \/ Next
    \/ SleepTimer

SleepSpec == Init /\ [][SleepNext]_vars
=============================================================================

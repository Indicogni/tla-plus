\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Television -------------------------------
(* A television and its remote: a power button, two channel buttons and two
   volume buttons. It abstracts away inputs, menus and the picture. *)
EXTENDS Naturals

CONSTANTS
    Channels,   \* channels 1 to Channels; the cfg uses 3, so up and down
                \* both wrap around and there is a channel in between
    Loudest     \* volume 0 to Loudest; the cfg uses 2

VARIABLES
    power,      \* TRUE while the set is on
    channel,    \* the channel it is tuned to
    volume      \* the volume

vars == << power, channel, volume >>

TypeOK ==
    /\ power \in BOOLEAN
    /\ channel \in 1..Channels
    /\ volume \in 0..Loudest

Init ==
    /\ power = FALSE
    /\ channel = 1
    /\ volume = 1

\* The set remembers its channel and volume while it is off.
PowerOn ==
    /\ ~power
    /\ power' = TRUE
    /\ UNCHANGED << channel, volume >>

PowerOff ==
    /\ power
    /\ power' = FALSE
    /\ UNCHANGED << channel, volume >>

ChannelUp ==
    /\ power
    /\ channel' = IF channel = Channels THEN 1 ELSE channel + 1
    /\ UNCHANGED << power, volume >>

ChannelDown ==
    /\ power
    /\ channel' = IF channel = 1 THEN Channels ELSE channel - 1
    /\ UNCHANGED << power, volume >>

VolumeUp ==
    /\ power
    /\ volume < Loudest
    /\ volume' = volume + 1
    /\ UNCHANGED << power, channel >>

VolumeDown ==
    /\ power
    /\ volume > 0
    /\ volume' = volume - 1
    /\ UNCHANGED << power, channel >>

Next ==
    \/ PowerOn
    \/ PowerOff
    \/ ChannelUp
    \/ ChannelDown
    \/ VolumeUp
    \/ VolumeDown

Spec == Init /\ [][Next]_vars

\* Witness: off, loud, and on the last channel. Getting there takes every
\* kind of button.
ParkedLoud == ~power /\ channel = Channels /\ volume = Loudest

\* The product manager's rule: the channel changes only when someone presses
\* a channel button.
\* >>> GAP g1 (core): write the rule as an action property.
ChannelRule == [][ChannelUp \/ ChannelDown]_channel
\* <<< GAP g1
=============================================================================

\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCTelevisionWrong --------------------------
(* Four plausible wrong ChannelRules, kept so that the claims about them in
   EXPLAIN.md and HINTS.md are checked: one watches too much, one names the
   wrong condition and misses the volume bug, one never names a channel
   button and misses the guide bug, and one restates the spec and fails on
   the sleep timer. *)
EXTENDS MCTelevision

\* The right action with every variable in the subscript: a power or volume
\* press is then a change the rule watches, and it is not a channel press.
WideRule == [][ChannelUp \/ ChannelDown]_vars

\* "The channel changes only while the set is on." True of the real
\* television, and of the one whose volume button forgets the channel.
PowerOnlyRule == [][power]_channel

\* "Power and volume stay put whenever the channel changes." With three
\* channels every such change is up or down by one, so it looks right on
\* the real television and on the first two course televisions; the guide
\* button's jump of two, on four channels, gets past it.
QuietRule == [][UNCHANGED << power, volume >>]_channel

\* "Every step is a step of the real television." It fails on every firmware
\* bug, and on the sleep timer too, which never touches the channel.
SpecRule == [][Next]_vars
=============================================================================

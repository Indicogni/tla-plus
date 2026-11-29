\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE MCPingBag -------------------------------
(* Course-written evidence for EXPLAIN.md and CONCEPTS.md: a receive step that
   empties the bag in one go. NoVanishing fails once two pings are in flight
   and one receive removes both. *)
EXTENDS PingBag

EmptyingReceive ==
    /\ CopiesIn("ping", msgs) > 0
    /\ msgs' = EmptyBag
    /\ received' = received + 1
    /\ UNCHANGED sent

EmptyingNext ==
    \/ Send
    \/ EmptyingReceive
    \/ Finished

EmptyingSpec == Init /\ [][EmptyingNext]_vars
=============================================================================

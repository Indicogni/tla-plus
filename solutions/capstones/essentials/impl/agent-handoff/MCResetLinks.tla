\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCResetLinks ------------------------------
(* Two probes of the agent's constraint. A witness W is reached when TLC can
   violate the invariant ~W, so each probe checks such an invariant under the
   agent's CONSTRAINT. The modules it extends are the agent's ResetLinks.tla
   (untrusted fixture data) and the owner's ResetLinksProps.tla, both in
   capstones/essentials/impl/agent-handoff/; the engine lays that folder
   under this one. *)
EXTENDS ResetLinksProps

\* MCResetLinks.cfg: no state of the constrained model has a race that was
\* run and handled.
NoRaceHandled == ~RaceHandled

\* MCResetLinks.frontier.cfg: the race's first state, two tabs waiting on the
\* same link. TLC finds it even under the constraint, because it checks
\* invariants in a state that breaks a CONSTRAINT and only stops exploring
\* from there. A witness naming this state would be "reached" and hide the
\* constraint, which is why the owner's witness needs raced.
BothWaiting ==
    \E t, u \in Tabs :
        /\ t # u
        /\ pick[t] = pick[u]
        /\ tab[t] = "waiting"
        /\ tab[u] = "waiting"
NotBothWaiting == ~BothWaiting
=============================================================================

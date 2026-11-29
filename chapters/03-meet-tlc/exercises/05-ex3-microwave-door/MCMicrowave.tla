\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCMicrowave -----------------------------
(* The course's own checks of your oven, so that the verdict does not depend
   only on the invariants your cfg names.
   - MCMicrowave.cfg runs your Spec and checks four lines of the oven list:
     the oven starts closed, idle and unset; the element is never on while
     the door is open; it is never on with the timer at zero; and while more
     than one tick is left, a tick takes one off and keeps it on.
   - MCMicrowave.interlock.cfg checks your DoorInterlock itself. Its spec
     does not run the oven: every state with time on the timer is an initial
     state, and nothing moves. In each, DoorInterlock must be false exactly
     when the element is on and the door is open.
   - MCMicrowaveType.cfg checks your TypeOK; MCMicrowaveType.tla says how.
   Leave this file as it is. *)
EXTENDS Microwave

\* The requirement, as the course states it.
NeverHeatsOpen == heating => door = "closed"

\* Start needs time left, and the tick that reaches zero turns the element off.
HeatsOnlyWithTime == heating => timer > 0

\* The other half of the tick line: a tick that is not the last one takes one
\* off the timer and leaves the element on. An element that switches off a
\* tick early never heats with the timer at zero, so HeatsOnlyWithTime cannot
\* see it; ENABLED asks whether the right tick is still possible.
TickCountsDown ==
    heating /\ timer > 1 =>
        ENABLED (Tick /\ timer' = timer - 1 /\ heating' = TRUE /\ door' = door)

\* The oven starts with the door closed, nothing heating and no time set:
\* every state your Init allows is that one. Each such state is an initial
\* state, so TLC reaches all of them.
StartsIdle == Init => (door = "closed" /\ heating = FALSE /\ timer = 0)

\* Every state with time on the timer is a start; no step changes anything.
TimeSetSpec ==
    /\ door \in {"open", "closed"}
    /\ heating \in BOOLEAN
    /\ timer \in 1..MaxTime
    /\ [][UNCHANGED vars]_vars

InterlockAsStated == DoorInterlock = NeverHeatsOpen

\* Witness: the pool really holds the state DoorInterlock must rule out.
HeatingWithDoorOpen == heating /\ door = "open"
=============================================================================

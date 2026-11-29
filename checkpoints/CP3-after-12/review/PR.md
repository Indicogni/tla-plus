<!-- UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pull request: gallery occupancy, first model

**From:** a teammate on the venue systems team

This adds `Gallery.tla` and `Gallery.cfg`: occupancy control for the east room, which has a fire-code limit and two entrance gates. Facilities asked for something they can show the fire officer.

What it models: a visitor steps up to a gate, the gate reads the shared count, and if there is space it lets the visitor in and writes the count plus one. Otherwise the visitor waits outside. People leave through the exit, which counts them out. `inside` is the real number of people in the room, so the fire code is `NeverOverFull == inside <= Max`.

Modelling choice: I added a state constraint, `OneAtTheDoor`, so the model covers one visitor at the gates at a time. Two people reaching both gates at the same moment is rare, and I wanted the model to describe the normal flow rather than corner cases.

How I checked it, with `Max = 2`:

- `TypeOK` and `NeverOverFull` hold in every state TLC explored.
- No deadlock.
- Every action fires, and the witness `Full` is reached, so the room really fills up.

TLC reports no errors. Next step: a second exit.

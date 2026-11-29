<!-- UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pull request: ice maker spec, first version

**From:** a teammate on the appliances firmware team

This adds `IceMaker.tla` and `IceMaker.cfg`, a first model of the freezer-door ice maker, so we have something to check the firmware's state machine against.

What it models: the tray fills, the water freezes, the tray tips its ice into the bin if there is room, and people take ice out of the bin. One harvest adds one unit of ice to the bin. `BinSize = 2` keeps the model small.

How I checked it:

- `TypeOK` holds in every reachable state.
- Coverage is complete: every action in `Next` fires.
- The witness `BinFull` is reached, so the bin really does fill.

One note. TLC first reported a deadlock in the state where the bin is full and a tray of ice is waiting. That is the machine doing what it should: it waits until there is room. I turned deadlock checking off in the cfg, with a comment saying why. After that, everything passes.

Happy to add the water-valve timing in a follow-up.

<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP2 transfer · Answers

Compare these with your first answers to the original prompts, by hand; the course does not record probe answers. A probe you got right in the chapter and wrong here is the one to revisit.

**Probe 1** re-poses 05-02 a and b (counting a function set, then the states TLC reaches). **Answer: x) 81.**

A function in `[Rooms -> Modes]` picks one mode for every room at once. Each of the four rooms has three choices, made independently, so there are 3 × 3 × 3 × 3 of them. Every one is reachable, because any room can change on its own, and each is one state. `RoomModes.cfg` in this folder runs exactly this model; the summary line of `./tla check solutions/checkpoints/CP2-after-08/transfer/RoomModes.cfg` gives the count.

- w) The right shape with the numbers swapped. You choose once per room, four times, and each time from three modes: three to the fourth, not four to the third.
- y) Rooms times modes counts the arrows you could draw from a room to a mode. A function draws one arrow from every room at the same time.
- z) That counts every set of room-and-mode pairs, including sets that give a room two modes or none. A function gives each room exactly one.

**Probe 2** re-poses 07-02 a (two servers sharing a hit counter). **Answer: w).**

Each label is one step, so a gate's entry is two steps with a state in between, and the other gate can take a step in that state. If one gate finishes `Enter` before the other runs `Check`, the second reads 9 and writes 8: both cars are counted. If both run `Check` before either runs `Enter`, both read 10 and both write 9: one car is never subtracted. Nothing else can happen, because each gate writes what it read less one. `CarParkGates.cfg` in this folder checks the model with two gates and `Free = 10`: TLC finds no violation of "once both gates are done, `free` is 8 or 9", every action fires, and both endings are reached as witnesses.

- x) That is one of the orders, not the only one. A race corrupts only the runs in which the steps interleave badly; when one gate finishes before the other starts, nothing is lost. *(race-always-fires)*
- y) That would be true if the read and the write were one step, under one label. They are two labels, and a label boundary is exactly where the other gate can cut in. *(assumes-atomic-steps)*
- z) The model has no instants, only an order of steps. One gate's `Check` landing between the other's `Check` and `Enter` is enough, and a scheduler can arrange that whatever the timing. *(race-needs-simultaneity)*

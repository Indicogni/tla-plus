<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Engine self-test fixture

A tiny course root that `./tla selftest` runs every engine command against. It is not course material.

- `chapters/90-selftest/specs/`: `Counter` with a passing cfg (`Counter.cfg`), a failing invariant (`Counter.broken.cfg`) and a liveness failure (`Counter.live.cfg`); `Tick`, a PlusCal spec.
- `chapters/90-selftest/exercises/01-ex1-bounded-counter/`: a starter with a GAP region; its solution is under `solutions/`.
- `chapters/90-selftest/gate/` and `gate/twin/`: gate skeletons; references, hidden checks and hand mutants under `solutions/`.
- `scratch/`: a learner-style file outside the course folders, whose cfg is wrong on purpose. `scratch/Narrow.tla` has two boxes for `@subscript: all`: `Narrow.cfg` checks the one that leaves `y` out of its subscript and must fail, `Narrow.wide.cfg` the one with every variable and must pass, and `Narrow.initnext.cfg` names `INIT` and `NEXT` instead of a `SPECIFICATION`, so no box is checked, and must fail.
- `scratch/validate/`: trace validation for `./tla validate` and `@log` cfgs: `Tally` and its TraceSpec, an implementation with a seeded `sim.py`, and three logs (accepted, rejected at entry 3, rejected at entry 1). `scratch/validate-lint/` holds code the AUTHORING §7.12 lint must refuse to run.
- `generated/`, `PREDICT.md`, `NOTES.md`, `drills/CARDS.md`, `labs/data/`: written by the engine itself (`facts`, `gen`, `notes`, `labs`).

Run any command against it with `./tla --root scripts/selftest <command>`, for example `./tla --root scripts/selftest check 90-01-ex1`.

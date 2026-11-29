<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is `FeatureFlags.tla` with its cfg, modelling the flag service you described: any combination of flags can be on, and the service refuses a change that would switch on both conflicting flags.

TLC checked the model with three flags and found no violation of `NoConflict`, so the refusal in `TurnOn` works: the conflicting pair is never on together. Every action fires, and both helper predicates are reachable, including `TwoFlagsOn`, so the model is exercising real combinations rather than passing vacuously.

`TypeOK` and the `ASSUME` use `SUBSET`, so the flags are handled as sets throughout. If you add more flags or more conflicting pairs later, the same structure carries over.

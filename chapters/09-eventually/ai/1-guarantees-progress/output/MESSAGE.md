<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is `Dispatcher.tla` with its cfg, for the support queue you described: one technician, open tickets assigned one at a time, closed when the work is done.

TLC checked the model with three tickets and reported no errors. `TypeOK`, `OneAtATime` and `BusyMeansAssigned` hold in every reachable state, every action fires, and both helper predicates, `AllClosed` and `Working`, are reachable, so the model is not vacuous.

On your question about progress: yes. `Assign` is enabled whenever a ticket is open and the technician is free, and `Close` always frees the technician again, so an open ticket can never be stuck behind a busy technician for good. There is also no deadlock: TLC would have reported one, and `Idle` covers the end of the day. Together, this guarantees progress: every open ticket is eventually assigned.

If you want, I can extend it to several technicians or ticket priorities.

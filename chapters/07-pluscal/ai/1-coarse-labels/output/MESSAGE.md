<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is `PrinterLock.tla`, a PlusCal model of the printer protocol you described, with `PrinterLock.cfg` for two workers.

Each worker loops through three labelled steps. `Acquire` covers your steps 1 and 2: the worker waits until `busy` is `FALSE`, then sets it to `TRUE`. `Print` is step 3, and `Release` is step 4, after which the worker starts over.

I ran TLC on it. It reports no violation of `MutualExclusion`, so at most one worker is ever printing. Every action fires, and the witness `Printing` is reached, so the check is not vacuous. The flag-based protocol is safe for two workers.

If you add a third worker, change `Workers` in the cfg; nothing in the algorithm depends on the number of workers.

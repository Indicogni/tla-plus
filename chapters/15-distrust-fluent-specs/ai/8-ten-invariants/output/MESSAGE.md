<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here are ten candidate safety invariants for `RetryQueue`, in `RetryQueueProps.tla`, with a cfg that checks them all.

They cover four areas:

- types and well-formedness (`Inv1`, `Inv2`, `Inv7`, `Inv10`);
- partitioning of the job sets (`Inv3`, `Inv6`);
- the attempt budget (`Inv4`, `Inv9`);
- dead-lettering and worker behaviour (`Inv5`, `Inv8`).

Together they give strong coverage of the queue's safety requirements, so I'd add all ten to CI. More invariants means more chances to catch a regression.

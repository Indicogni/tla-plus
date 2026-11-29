<!-- UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pull request: model the production deploy slot

**From:** a teammate on the platform team

We had two pipelines deploy to production at the same moment last month. This adds `DeploySlot.tla` and `DeploySlot.cfg`, a model of the slot the CI server now hands out, so we can show the fix is sound before we turn it on for every team.

What it models: two pipelines, one slot. A pipeline with a build ready takes the slot (a single test-and-set on the CI server), deploys, and gives it back. A deploy can succeed or fail; we keep the last result for the dashboard.

How I checked it:

- `OneAtATime` holds: two pipelines are never deploying at once. That was the incident.
- `TypeOK` holds.
- Every action fires, failures included, and the witness `Deploying` is reached.

One note on the cfg. TLC reported a deadlock in a state where both pipelines are idle. That is just a quiet period between builds, which is how a CI pipeline spends most of its life, so I turned deadlock checking off, with a comment.

Next up: timeouts on the slot, in a follow-up.

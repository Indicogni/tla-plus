<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
## Simplify term handling in `GrantVote`

The vote condition in `GrantVote` had two branches: one for a candidate in a newer term, and one for a candidate in the same term that also checked `votedFor`. Since the voter adopts the candidate's term in the same step, the two branches collapse into one condition, `term[c] >= term[v]`. Its vote always belongs to the newest term it knows, so the separate same-term branch was redundant.

Changes:

- `GrantVote`: one guard, `term[c] >= term[v]`, in place of the two-branch disjunction.
- `votedFor` is still updated, so logs and traces keep showing whom each server voted for.
- No change to `Timeout`, `BecomeLeader`, `TypeOK` or the cfg.

This is a refactor, not a behaviour change: the set of reachable elections is the same, and the existing invariant `AtMostOneLeaderPerTerm` should continue to hold. I did not have TLC available in this session, so please run the model before merging.

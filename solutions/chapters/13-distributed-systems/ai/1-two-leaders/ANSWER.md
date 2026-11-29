<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-ai1 · Answer

**Verdict: flawed.** Tag: `missing-enabling-condition`.

**What the message got wrong.** "The two branches collapse into one" is false. The old guard was: a newer term, *or* the same term and no vote yet. The new guard, `term[c] >= term[v]`, keeps the first branch and drops the second branch's condition, so a server that has already voted in a term can vote again in that term. Adopting the candidate's term in the same step does not help: the term was already the same. `votedFor` is still written, and nothing reads it any more. A variable that is written but never read is a smell worth asking about in any review.

**What revealed it.** `./tla check 13-ai1` reports that `AtMostOneLeaderPerTerm` is violated. In the trace, two servers time out into the same term, and one server votes for both of them. Each candidate then has a majority, and both become leader of that term. Every counterexample has that shape: two majorities of three servers share a server, so a second leader in one term needs some server's vote to count for both.

**The fix.** Restore the same-term condition: vote in the same term only if `votedFor[v] = None`. The solution's `output/LeaderElection.tla` is the chapter's spec with that guard back. The cfg then passes with full coverage and `LeaderInLastTerm` reached, the result `specs/LeaderElection.cfg` gives.

**What would have caught it before review.** The agent said it had not run TLC, which is honest, then predicted the result, which is not evidence. The cheapest gate is the one the chapter uses: the pull request runs the existing cfg, and the reviewer reads `./tla`'s verdict, not the description of it.

**Two sentences for the notes.** The message called the change a behaviour-preserving refactor, but dropping the `votedFor` check let one server vote twice in a term, and TLC found two leaders of one term. Running the existing cfg before review, instead of predicting its result, would have caught it.

<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-01-ex1 · Model explanation

The model in the starter always answered at once, so `RunSearch` never fired and a run that exhausts the budget was unreachable: a model that always answers at once is an assumption, not an oracle. My `CallModel` lets the model return any reply in `Replies`, and TLC explores both, so the search runs and both witnesses are reached. The pass depends on the budget: `WithinBudget` holds because `CallModel` needs `calls < Budget`, not because the model cooperates. TLC checked one model with two replies and `Budget = 3`; it did not check liveness, malformed replies, or anything about what the search returns.

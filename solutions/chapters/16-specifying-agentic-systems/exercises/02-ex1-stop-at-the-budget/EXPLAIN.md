<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-02-ex1 · Model explanation

Without `OutOfBudget`, the loop reached a state with every model call spent and the phase back at `"model"`: `CallModel` needs budget, and nothing else was enabled, so TLC reported a deadlock. My `OutOfBudget` fires only in that situation, sets the phase to `"done"` and changes nothing else, so `Halt` takes over. It assumes the harness, not the model, owns the counter; a counter the model could reset would break it. TLC checked `Budget = 2` with two tools; it did not check that stopping at the budget leaves the user with a useful answer.

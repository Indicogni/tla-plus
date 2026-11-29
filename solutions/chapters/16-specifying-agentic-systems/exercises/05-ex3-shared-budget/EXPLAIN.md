<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-05-ex3 · Model explanation

`Reserve` checks spent plus reserved against the budget and takes one unit in the same step, so no two workers can both claim the last unit; `Spend` turns a reservation into a call and `Cancel` returns it. `NeverOverspent` states both halves: spent never exceeds the budget, and spent plus reserved never does either, which is the promise the second half keeps. The check-then-spend design, kept in the solutions as `CheckThenSpend`, overspends with two workers. The design assumes reservations cannot leak: a worker that crashes while holding one would keep it forever, and the model has no lease on reservations. TLC checked two workers with `Budget = 3`.

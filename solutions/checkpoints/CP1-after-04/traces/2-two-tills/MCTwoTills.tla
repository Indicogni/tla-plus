\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCTwoTills -----------------------------
(* A check on the answer to trace task 2, not a lesson model. The answer
   says that a look-up alone never breaks either rule: StockAddsUp goes
   from true to false only on a Sell whose till wrote back a count that
   was out of date. This module checks that over every behavior, not only
   the trace TLC printed, and that the sold-out shop is the only dead end,
   which is what the cfg's CHECK_DEADLOCK FALSE relies on. *)
EXTENDS TwoTills

\* Every step that breaks StockAddsUp is a Sell from a stale look-up.
BreakIsStaleSale ==
    [][(StockAddsUp /\ ~StockAddsUp') =>
          \/ Sell1 /\ seen1 # stock
          \/ Sell2 /\ seen2 # stock]_vars

\* The only dead end is the sold-out shop: an empty shelf and both tills
\* idle. A till that is selling can always finish, so CHECK_DEADLOCK FALSE
\* hides nothing else in this model.
StuckOnlyWhenSoldOut ==
    ~ENABLED Next => (stock = 0 /\ pc1 = "idle" /\ pc2 = "idle")

\* Witness: the count can be wrong while sales are still within the stock,
\* so the two rules do not always break on the same step.
CountWrongNotOversold == ~StockAddsUp /\ NeverOversold
=============================================================================

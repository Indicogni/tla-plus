\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE TwoTills -------------------------------
(* Two tills in a corner shop sell from one shelf of the same item. Each
   sale takes two steps, as in the shop's software: the till looks up the
   stock count, then writes back what it looked up minus one and records
   the sale. Abstracted away: prices, customers, and which item it is. *)
EXTENDS Naturals

CONSTANT Stock  \* items on the shelf at opening; the cfg uses 2, the
                \* fewest that let both tills sell and then one sell again

VARIABLES
    stock,  \* the stock count the software holds
    sold,   \* sales recorded so far, by both tills
    pc1,    \* till 1: "idle" or "selling"
    pc2,    \* till 2: "idle" or "selling"
    seen1,  \* the stock count till 1 looked up (0 until it looks)
    seen2   \* the stock count till 2 looked up (0 until it looks)

vars == << stock, sold, pc1, pc2, seen1, seen2 >>

TypeOK ==
    /\ stock \in 0..Stock
    /\ sold \in Nat
    /\ pc1 \in {"idle", "selling"}
    /\ pc2 \in {"idle", "selling"}
    /\ seen1 \in 0..Stock
    /\ seen2 \in 0..Stock

Init ==
    /\ stock = Stock
    /\ sold = 0
    /\ pc1 = "idle"
    /\ pc2 = "idle"
    /\ seen1 = 0
    /\ seen2 = 0

\* A till starts a sale only if the shelf is not empty, and keeps the count.
Look1 ==
    /\ pc1 = "idle"
    /\ stock > 0
    /\ seen1' = stock
    /\ pc1' = "selling"
    /\ UNCHANGED << stock, sold, pc2, seen2 >>

Look2 ==
    /\ pc2 = "idle"
    /\ stock > 0
    /\ seen2' = stock
    /\ pc2' = "selling"
    /\ UNCHANGED << stock, sold, pc1, seen1 >>

\* The till writes back the count it looked up, minus one, and records the sale.
Sell1 ==
    /\ pc1 = "selling"
    /\ stock' = seen1 - 1
    /\ sold' = sold + 1
    /\ pc1' = "idle"
    /\ UNCHANGED << pc2, seen1, seen2 >>

Sell2 ==
    /\ pc2 = "selling"
    /\ stock' = seen2 - 1
    /\ sold' = sold + 1
    /\ pc2' = "idle"
    /\ UNCHANGED << pc1, seen1, seen2 >>

Next ==
    \/ Look1
    \/ Look2
    \/ Sell1
    \/ Sell2

Spec == Init /\ [][Next]_vars

\* The owner's first rule: never sell more items than the shelf held.
NeverOversold == sold <= Stock

\* The owner's second rule: every item is either still counted on the
\* shelf or recorded as sold. The cfg does not check it.
StockAddsUp == stock + sold = Stock
=============================================================================

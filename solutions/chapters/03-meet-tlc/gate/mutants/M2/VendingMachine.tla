\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE VendingMachine ----------------------------
(* The coin side of a snack machine. Customers insert coins toward one fixed
   price, may take their coins back, and get one item once they have paid in
   full. It abstracts away coin values, change, choosing an item, and jams. *)
EXTENDS Naturals

CONSTANTS
    Price,  \* coins per item; the grader uses 2, so a refund can return a
            \* partial payment and a one-coin shortcut is visible
    Stock   \* items loaded at the start; the grader uses 2, so the machine
            \* can sell out and the second sale can differ from the first

VARIABLES
    credit, \* coins inserted toward the current sale
    box,    \* coins kept in the coin box
    sales,  \* items dispensed so far
    stock   \* items left in the machine

vars == << credit, box, sales, stock >>

TypeOK ==
    /\ credit \in 0..Price
    /\ box \in 0..(Price * Stock)
    /\ sales \in 0..Stock
    /\ stock \in 0..Stock

Init ==
    /\ credit = 0
    /\ box = 0
    /\ sales = 0
    /\ stock = Stock

\* >>> GAP g1 (gate): a customer inserts one coin, while the credit is below Price. Coins are accepted even when the machine is sold out.
InsertCoin ==
    /\ credit < Price
    /\ credit' = credit + 1
    /\ UNCHANGED << box, sales, stock >>
\* <<< GAP g1

\* >>> GAP g2 (gate): the customer takes back every coin of credit. Nothing else changes.
Refund ==
    /\ credit > 0
    /\ credit' = 0
    /\ stock > 0
    /\ stock' = stock - 1
    /\ sales' = sales + 1
    /\ UNCHANGED box
\* <<< GAP g2

\* >>> GAP g3 (gate): with Price coins of credit and an item in stock, one item drops and the credit moves into the box.
Dispense ==
    /\ credit = Price
    /\ stock > 0
    /\ stock' = stock - 1
    /\ sales' = sales + 1
    /\ box' = box + credit
    /\ credit' = 0
\* <<< GAP g3

Next ==
    \/ InsertCoin
    \/ Refund
    \/ Dispense

Spec == Init /\ [][Next]_vars

\* The witness your cfg must reach: at least one sale happened.
CompletedSale == sales > 0
=============================================================================

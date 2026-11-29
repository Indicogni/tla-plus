\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE BankTransferTyped ---------------------------
(* Money moves between two accounts, one transfer at a time, in two steps:
   the debit, then the credit. The @type comments are annotations for
   Apalache, a symbolic model checker (12-06); TLC reads them as comments
   and checks the module as usual. Optional tool: the course's checks do
   not run Apalache. It abstracts away currencies, fees, failures and
   concurrent transfers. *)
EXTENDS Integers

\* The two accounts, as strings, so that both tools can read them.
Accounts == {"checking", "savings"}

CONSTANTS
    \* @type: Int;
    Start,      \* each account's opening balance; the TLC cfg uses 2
    \* @type: Int;
    MaxAmount   \* the largest single transfer; the TLC cfg uses 2, so a
                \* transfer can empty an account in one go or take part

VARIABLES
    \* @type: Str -> Int;
    balance,    \* balance[a]: money in account a
    \* @type: Int;
    inFlight,   \* money debited and not yet credited
    \* @type: Str;
    payee       \* the account the money in flight is going to, or "none"

vars == << balance, inFlight, payee >>

\* Apalache takes the constants from here (its --cinit option); TLC takes
\* them from the cfg. Both use the same values.
ConstInit ==
    /\ Start = 2
    /\ MaxAmount = 2

\* The total that should never change.
Total == 2 * Start

TypeOK ==
    /\ balance \in [Accounts -> 0..Total]
    /\ inFlight \in 0..MaxAmount
    /\ payee \in Accounts \cup {"none"}

Init ==
    /\ balance = [a \in Accounts |-> Start]
    /\ inFlight = 0
    /\ payee = "none"

\* Take the money out of one account, if it has enough.
Debit(from, to, amount) ==
    /\ payee = "none"
    /\ from # to
    /\ balance[from] >= amount
    /\ balance' = [balance EXCEPT ![from] = @ - amount]
    /\ inFlight' = amount
    /\ payee' = to

\* Put it into the other.
Credit ==
    /\ payee # "none"
    /\ balance' = [balance EXCEPT ![payee] = @ + inFlight]
    /\ inFlight' = 0
    /\ payee' = "none"

Next ==
    \/ \E from, to \in Accounts, amount \in 1..MaxAmount : Debit(from, to, amount)
    \/ Credit

Spec == Init /\ [][Next]_vars

\* Money is never created or destroyed, counting what is in flight.
MoneyConserved == balance["checking"] + balance["savings"] + inFlight = Total

\* No account goes below zero.
NoOverdraft == \A a \in Accounts : balance[a] >= 0

\* Witness: one account holds everything.
AllInOne == \E a \in Accounts : balance[a] = Total
=============================================================================

\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE PayApproval -----------------------------
(* A teammate's agent loop with payments. A request to pay carries an amount,
   and a human approves that request, from that model call, with the amount
   on the approval screen. Before a call runs, the model may correct its
   arguments (the harness allows it after a validation error, say). The
   teammate keeps the approval when the model corrects an approved call: it
   is the same call, they reason. It abstracts away prompts, what the human
   reads, and what the tools return. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Amounts,    \* amounts the model may ask to pay
    Budget      \* model calls allowed

Tools == {"search", "pay"}
Risky == {"pay"}

\* A tool call: which tool, and for how much (searches carry an amount too,
\* which nothing reads).
Calls == [tool : Tools, amount : Amounts]
NoCall == [tool |-> "none", amount |-> 0]

\* An approval: which model call a human approved, and the amount they saw.
Grants == [call : 1..Budget, amount : Amounts]
NoGrant == [call |-> 0, amount |-> 0]

VARIABLES
    phase,      \* "model", "approval" (waiting for a human), "tool" or "done"
    pending,    \* the call waiting to run; NoCall when nothing waits
    calls,      \* model calls made so far
    grant,      \* the current approval; NoGrant for none
    audit       \* every tool run, in order: the tool, the amount it ran with,
                \* the model call that asked for it, and the approval it ran under

vars == << phase, pending, calls, grant, audit >>

AuditEntry == [tool : Tools, amount : Amounts, call : 1..Budget,
               grant : Grants \cup {NoGrant}]

TypeOK ==
    /\ phase \in {"model", "approval", "tool", "done"}
    /\ pending \in Calls \cup {NoCall}
    /\ calls \in 0..Budget
    /\ grant \in Grants \cup {NoGrant}
    /\ audit \in Seq(AuditEntry)
    /\ Len(audit) <= Budget

Init ==
    /\ phase = "model"
    /\ pending = NoCall
    /\ calls = 0
    /\ grant = NoGrant
    /\ audit = << >>

\* Call the model. It may ask for any tool with any amount, or answer.
CallModel ==
    /\ phase = "model"
    /\ calls < Budget
    /\ calls' = calls + 1
    /\ \/ \E c \in Calls :
             /\ pending' = c
             /\ phase' = IF c.tool \in Risky THEN "approval" ELSE "tool"
       \/ /\ pending' = NoCall
          /\ phase' = "done"
    /\ UNCHANGED << grant, audit >>

\* A human approves this request, from this call, for the amount shown.
Approve ==
    /\ phase = "approval"
    /\ grant' = [call |-> calls, amount |-> pending.amount]
    /\ phase' = "tool"
    /\ UNCHANGED << pending, calls, audit >>

\* A human says no. The refusal goes back to the model as the tool result.
Deny ==
    /\ phase = "approval"
    /\ phase' = "model"
    /\ pending' = NoCall
    /\ UNCHANGED << calls, grant, audit >>

\* The model corrects the amount of its pending payment before it runs. The
\* approval is kept, and so is the phase: an approved call stays approved.
Amend ==
    /\ phase \in {"approval", "tool"}
    /\ pending.tool \in Risky
    /\ \E a \in Amounts :
          /\ a # pending.amount
          /\ pending' = [pending EXCEPT !.amount = a]
    /\ UNCHANGED << phase, calls, grant, audit >>

\* Run the tool and feed its result back. The approval is used up.
RunTool ==
    /\ phase = "tool"
    /\ audit' = Append(audit, [tool |-> pending.tool, amount |-> pending.amount,
                               call |-> calls, grant |-> grant])
    /\ pending' = NoCall
    /\ grant' = NoGrant
    /\ phase' = "model"
    /\ UNCHANGED calls

\* Out of calls, the harness stops the loop.
OutOfBudget ==
    /\ phase = "model"
    /\ calls = Budget
    /\ phase' = "done"
    /\ UNCHANGED << pending, calls, grant, audit >>

Halt ==
    /\ phase = "done"
    /\ UNCHANGED vars

Next ==
    \/ CallModel
    \/ Approve
    \/ Deny
    \/ Amend
    \/ RunTool
    \/ OutOfBudget
    \/ Halt

Spec == Init /\ [][Next]_vars

WithinBudget == calls <= Budget

\* >>> GAP g1 (core): every risky tool run in audit was approved for the call that asked for it, and ran with the amount the human approved.
PaidAsApproved ==
    \A i \in 1..Len(audit) :
        audit[i].tool \in Risky =>
            audit[i].grant = [call |-> audit[i].call, amount |-> audit[i].amount]
\* <<< GAP g1

\* Witness: a payment really runs.
PaidWithApproval == \E i \in 1..Len(audit) : audit[i].tool \in Risky
=============================================================================

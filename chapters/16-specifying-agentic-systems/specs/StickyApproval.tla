\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE StickyApproval ---------------------------
(* A teammate's copy of AgentToolLoop. To save the human some clicks, it asks
   for approval once per session: after the first approval, risky requests
   go straight to the tool, and the approval is kept. One change, marked
   CHANGED below; everything else is AgentToolLoop. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Tools,  \* tools the model may ask for; the cfg uses {"search", "pay"}
    Risky,  \* tools that need approval; the cfg uses {"pay"}, a subset of Tools
    Budget  \* model calls allowed; the teammate's cfg uses 1, and
            \* StickyApproval.budget2.cfg uses 2, the smallest budget in which
            \* one run can ask for the risky tool twice

ASSUME Risky \subseteq Tools

\* The oracle's possible replies: a request for some tool, or a final answer.
Replies == Tools \cup {"answer"}

VARIABLES
    phase,      \* "model", "approval" (waiting for a human), "tool" or "done"
    pending,    \* the tool the model asked for; "none" when nothing waits
    calls,      \* model calls made so far
    grant,      \* the model call a human approved a request from; 0 for none
    audit       \* every tool run, in order: which tool, after which call,
                \* and which call's approval it ran under

vars == << phase, pending, calls, grant, audit >>

AuditEntry == [tool : Tools, call : 1..Budget, grant : 0..Budget]

TypeOK ==
    /\ phase \in {"model", "approval", "tool", "done"}
    /\ pending \in Tools \cup {"none"}
    /\ calls \in 0..Budget
    /\ grant \in 0..Budget
    /\ audit \in Seq(AuditEntry)
    /\ Len(audit) <= Budget

Init ==
    /\ phase = "model"
    /\ pending = "none"
    /\ calls = 0
    /\ grant = 0
    /\ audit = << >>

\* 1. Call the model. It may reply with any tool request or with an answer.
CallModel ==
    /\ phase = "model"
    /\ calls < Budget
    /\ calls' = calls + 1
    /\ \E r \in Replies :
          /\ pending' = IF r \in Tools THEN r ELSE "none"
          /\ phase' = CASE r = "answer"              -> "done"
                        [] r \in Risky /\ grant = 0 -> "approval"   \* CHANGED
                        [] OTHER                     -> "tool"
    /\ UNCHANGED << grant, audit >>

\* The approval gate: a human approves this request, from this call.
Approve ==
    /\ phase = "approval"
    /\ grant' = calls
    /\ phase' = "tool"
    /\ UNCHANGED << pending, calls, audit >>

\* A human says no. The refusal goes back to the model as the tool result.
Deny ==
    /\ phase = "approval"
    /\ phase' = "model"
    /\ pending' = "none"
    /\ UNCHANGED << calls, grant, audit >>

\* 2-3. Run the tool and feed its result back. The approval is kept for the
\* rest of the session.
RunTool ==
    /\ phase = "tool"
    /\ audit' = Append(audit, [tool |-> pending, call |-> calls, grant |-> grant])
    /\ pending' = "none"
    /\ phase' = "model"
    /\ UNCHANGED << calls, grant >>                 \* CHANGED

\* 4. The budget check: out of calls, the harness stops the loop.
OutOfBudget ==
    /\ phase = "model"
    /\ calls = Budget
    /\ phase' = "done"
    /\ UNCHANGED << pending, calls, grant, audit >>

\* 5. Stop. Nothing else happens after the loop is done.
Halt ==
    /\ phase = "done"
    /\ UNCHANGED vars

Next ==
    \/ CallModel
    \/ Approve
    \/ Deny
    \/ RunTool
    \/ OutOfBudget
    \/ Halt

Spec == Init /\ [][Next]_vars

\* Weak fairness on the loop, Approve and Deny included. This assumes the human
\* eventually answers (for example, a timeout that counts as a denial).
\* Without it, a request can wait for ever.
FairSpec == Spec /\ WF_vars(Next)

WithinBudget == calls <= Budget

\* Every run of a risky tool was approved, and approved for the very call
\* that asked for it.
ApprovedEffects ==
    \A i \in 1..Len(audit) :
        audit[i].tool \in Risky => audit[i].grant = audit[i].call

EventuallyDone == <>(phase = "done")

\* Witnesses: a risky tool really runs, and a run really spends its budget
\* on tools.
PaidWithApproval == \E i \in 1..Len(audit) : audit[i].tool \in Risky
BudgetSpent == phase = "done" /\ calls = Budget /\ Len(audit) = Budget
=============================================================================

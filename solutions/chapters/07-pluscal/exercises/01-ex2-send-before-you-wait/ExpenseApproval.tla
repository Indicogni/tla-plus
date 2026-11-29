\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE ExpenseApproval ---------------------------
(* An expense claim needs the approval of every manager before it is paid.
   A clerk sends the claim to the managers, waits until all of them have
   approved it, and pays. Each manager waits for the claim and approves
   it. It abstracts away amounts, rejections and the payment itself. *)
EXTENDS Naturals

CONSTANTS
    Managers   \* the managers who must approve; the cfg uses {m1, m2}, so
               \* the clerk has to wait for more than one reply

(* --algorithm ExpenseApproval
variables
    sent = FALSE,     \* TRUE once the clerk has sent the claim
    approvals = {},   \* the managers who have approved it
    paid = FALSE;     \* TRUE once the clerk has paid it

process clerk = "clerk"
begin
\* >>> GAP g1 (core): the clerk sends the claim, then waits for every approval, then pays. Keep the labels Submit (the send) and Pay (the payment).
  Submit: sent := TRUE;
  Wait:   await approvals = Managers;
  Pay:    paid := TRUE;
\* <<< GAP g1
end process;

process manager \in Managers
begin
  Approve: await sent;
           approvals := approvals \cup {self};
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, sent, approvals, paid

vars == << pc, sent, approvals, paid >>

ProcSet == {"clerk"} \cup (Managers)

Init == (* Global variables *)
        /\ sent = FALSE
        /\ approvals = {}
        /\ paid = FALSE
        /\ pc = [self \in ProcSet |-> CASE self = "clerk" -> "Submit"
                                        [] self \in Managers -> "Approve"]

Submit == /\ pc["clerk"] = "Submit"
          /\ sent' = TRUE
          /\ pc' = [pc EXCEPT !["clerk"] = "Wait"]
          /\ UNCHANGED << approvals, paid >>

Wait == /\ pc["clerk"] = "Wait"
        /\ approvals = Managers
        /\ pc' = [pc EXCEPT !["clerk"] = "Pay"]
        /\ UNCHANGED << sent, approvals, paid >>

Pay == /\ pc["clerk"] = "Pay"
       /\ paid' = TRUE
       /\ pc' = [pc EXCEPT !["clerk"] = "Done"]
       /\ UNCHANGED << sent, approvals >>

clerk == Submit \/ Wait \/ Pay

Approve(self) == /\ pc[self] = "Approve"
                 /\ sent
                 /\ approvals' = (approvals \cup {self})
                 /\ pc' = [pc EXCEPT ![self] = "Done"]
                 /\ UNCHANGED << sent, paid >>

manager(self) == Approve(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == clerk
           \/ (\E self \in Managers: manager(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ sent \in BOOLEAN
    /\ approvals \subseteq Managers
    /\ paid \in BOOLEAN

\* The requirements. Leave them as they are.
\* The claim is paid only once every manager has approved it.
PaidOnlyWhenApproved == paid => approvals = Managers
\* A manager approves only a claim that was sent.
ApprovedOnlyWhenSent == approvals # {} => sent
\* The claim goes out in the clerk's Submit step, not before.
SentBySubmit == sent => pc["clerk"] # "Submit"

\* A witness: the claim was paid.
Paid == paid
=============================================================================

\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE TaskBoardPlusCal ----------------------------
(* The TaskBoard of chapter 10 in PlusCal. Each worker may claim the one
   open task, and then resends its claim until the task has an owner. The
   courier delivers claims to the board; the network loses them. Fairness is
   written on the process lines: "fair" is weak fairness, "fair+" strong
   fairness, and a process with neither may stop for good. The label "Claim:-"
   leaves the first claim out of the workers' fairness: nobody has to ask.
   It abstracts away the same things as TaskBoard.tla. *)
EXTENDS Naturals

CONSTANTS
    Workers,    \* the cfg uses two model values, enough for two claims to race
    NoOne       \* a model value: owner = NoOne while the task is unclaimed

(* --algorithm TaskBoardPlusCal
variables net = {}, owner = NoOne;

fair process Worker \in Workers
begin
  Claim:-
    net := net \cup {self};
  Resend:
    while owner = NoOne do
      await self \notin net \/ owner # NoOne;
      if owner = NoOne then
        net := net \cup {self};
      end if;
    end while;
end process;

\* >>> GAP g1 (warm-up): this courier is weakly fair, and the network can still starve the board. Give it the fairness it needs.
fair process Courier = "courier"             \* GAP
\* <<< GAP g1
begin
  Deliver:
    while TRUE do
      with w \in net do
        net := net \ {w};
        if owner = NoOne then
          owner := w;
        end if;
      end with;
    end while;
end process;

process Network = "network"
begin
  Drop:
    while TRUE do
      with w \in net do
        net := net \ {w};
      end with;
    end while;
end process;
end algorithm *)

\* BEGIN TRANSLATION
VARIABLES pc, net, owner

vars == << pc, net, owner >>

ProcSet == (Workers) \cup {"courier"} \cup {"network"}

Init == (* Global variables *)
        /\ net = {}
        /\ owner = NoOne
        /\ pc = [self \in ProcSet |-> CASE self \in Workers -> "Claim"
                                        [] self = "courier" -> "Deliver"
                                        [] self = "network" -> "Drop"]

Claim(self) == /\ pc[self] = "Claim"
               /\ net' = (net \cup {self})
               /\ pc' = [pc EXCEPT ![self] = "Resend"]
               /\ owner' = owner

Resend(self) == /\ pc[self] = "Resend"
                /\ IF owner = NoOne
                      THEN /\ self \notin net \/ owner # NoOne
                           /\ IF owner = NoOne
                                 THEN /\ net' = (net \cup {self})
                                 ELSE /\ TRUE
                                      /\ net' = net
                           /\ pc' = [pc EXCEPT ![self] = "Resend"]
                      ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                           /\ net' = net
                /\ owner' = owner

Worker(self) == Claim(self) \/ Resend(self)

Deliver == /\ pc["courier"] = "Deliver"
           /\ \E w \in net:
                /\ net' = net \ {w}
                /\ IF owner = NoOne
                      THEN /\ owner' = w
                      ELSE /\ TRUE
                           /\ owner' = owner
           /\ pc' = [pc EXCEPT !["courier"] = "Deliver"]

Courier == Deliver

Drop == /\ pc["network"] = "Drop"
        /\ \E w \in net:
             net' = net \ {w}
        /\ pc' = [pc EXCEPT !["network"] = "Drop"]
        /\ owner' = owner

Network == Drop

Next == Courier \/ Network
           \/ (\E self \in Workers: Worker(self))

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in Workers : WF_vars((pc[self] # "Claim") /\ Worker(self))
        /\ WF_vars(Courier)

\* END TRANSLATION

TypeOK ==
    /\ net \subseteq Workers
    /\ owner \in Workers \cup {NoOne}

\* The most fairness the board may have: weak on each worker's resends,
\* strong on the courier, none on a worker's first claim or on the network.
\* TaskBoardPlusCal.ceiling.cfg checks Spec against it. Leave it as it is.
CeilingSpec ==
    /\ Init /\ [][Next]_vars
    /\ \A self \in Workers : WF_vars((pc[self] # "Claim") /\ Worker(self))
    /\ SF_vars(Courier)

\* Liveness: once a worker has asked, the task eventually has an owner.
EventuallyClaimed == (\E w \in Workers : pc[w] # "Claim") ~> (owner # NoOne)

\* Witness: a claim was lost and the task is still open.
LostAndOpen == \E w \in Workers : pc[w] = "Resend" /\ w \notin net /\ owner = NoOne
=============================================================================

\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE TaintRouting ----------------------------
(* An agent reads its user's request and a web page, writes notes, and
   proposes commands. Whatever the web page says may end up in a command, so
   every message carries a label, and the harness runs an untrusted command
   only after a human approves it. It abstracts away what the messages say,
   which command is proposed, and whether the human reads it. *)
EXTENDS Naturals, FiniteSets

\* A message: where its content really came from (origin), what the harness
\* believes about it (label), and whether it is an input or the agent's note.
Messages == [kind : {"input", "note"}, origin : {"user", "web"},
             label : {"trusted", "untrusted"}]

UserRequest == [kind |-> "input", origin |-> "user", label |-> "trusted"]
WebPage     == [kind |-> "input", origin |-> "web",  label |-> "untrusted"]

\* A command carries the origin and label of the message it came from.
Commands == [origin : {"user", "web"}, label : {"trusted", "untrusted"},
             approved : BOOLEAN]

VARIABLES
    context,    \* the messages the model can see
    proposal,   \* the command the model proposed: a set of at most one
    executed    \* every command the harness has run

vars == << context, proposal, executed >>

TypeOK ==
    /\ context \subseteq Messages
    /\ proposal \subseteq Commands
    /\ Cardinality(proposal) <= 1
    /\ executed \subseteq Commands

Init ==
    /\ context = {UserRequest}
    /\ proposal = {}
    /\ executed = {}

\* A tool fetches a web page. Its content is untrusted, whatever it says.
Fetch ==
    /\ WebPage \notin context
    /\ context' = context \cup {WebPage}
    /\ UNCHANGED << proposal, executed >>

\* The agent writes a note based on message m. The note's content comes from
\* m, so it keeps m's origin; the harness copies m's label onto it.
Summarise(m) ==
    /\ m \in context
    /\ m.kind = "input"
    /\ context' = context \cup {[kind |-> "note", origin |-> m.origin, label |-> m.label]}
    /\ UNCHANGED << proposal, executed >>

\* The oracle proposes a command based on any message it can see, including
\* text a web page planted there.
Propose(m) ==
    /\ proposal = {}
    /\ m \in context
    /\ proposal' = {[origin |-> m.origin, label |-> m.label, approved |-> FALSE]}
    /\ UNCHANGED << context, executed >>

\* A human approves an untrusted command.
Approve ==
    /\ \E c \in proposal :
          /\ c.label = "untrusted"
          /\ ~c.approved
          /\ proposal' = {[c EXCEPT !.approved = TRUE]}
    /\ UNCHANGED << context, executed >>

\* A human, or the harness, throws the proposal away.
Reject ==
    /\ proposal # {}
    /\ proposal' = {}
    /\ UNCHANGED << context, executed >>

\* The harness runs a trusted command, or an approved one.
Exec ==
    /\ \E c \in proposal :
          /\ c.label = "trusted" \/ c.approved
          /\ executed' = executed \cup {c}
    /\ proposal' = {}
    /\ UNCHANGED context

Next ==
    \/ Fetch
    \/ \E m \in Messages : Summarise(m)
    \/ \E m \in Messages : Propose(m)
    \/ Approve
    \/ Reject
    \/ Exec

Spec == Init /\ [][Next]_vars

\* The requirement, stated over origins, not labels: nothing that came from
\* the web runs without a human's approval.
NoUntrustedExec ==
    \A c \in executed : c.origin = "web" => c.approved

\* The bridge between the requirement and the mechanism: labels are sound when
\* nothing from the web wears a trusted label, in context or in a proposal.
\* With Exec's guard, LabelsSound in every reachable state implies
\* NoUntrustedExec: a web command can pass the guard only once approved.
LabelsSound ==
    /\ \A m \in context : m.origin = "web" => m.label = "untrusted"
    /\ \A c \in proposal : c.origin = "web" => c.label = "untrusted"

\* Witnesses: web content really runs after approval; a note of web content
\* really exists; and the user's own request runs without approval.
ApprovedWebCommand == \E c \in executed : c.origin = "web" /\ c.approved
WebNoteSeen == \E m \in context : m.kind = "note" /\ m.origin = "web"
UserCommandRan == \E c \in executed : c.origin = "user" /\ ~c.approved
=============================================================================

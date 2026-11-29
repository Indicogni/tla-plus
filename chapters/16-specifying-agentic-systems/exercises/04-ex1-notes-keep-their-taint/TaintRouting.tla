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
\* m, so it keeps m's origin.
\* >>> GAP g1 (warm-up): the label the harness gives the note. It must not let web content lose its taint.
NoteLabel(m) == "trusted"                    \* GAP
\* <<< GAP g1

Summarise(m) ==
    /\ m \in context
    /\ m.kind = "input"
    /\ context' = context \cup {[kind |-> "note", origin |-> m.origin, label |-> NoteLabel(m)]}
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

\* Witnesses: web content really runs after approval; a note of web content
\* really exists; the user's own request runs without approval; and a note
\* of the user's request is trusted.
ApprovedWebCommand == \E c \in executed : c.origin = "web" /\ c.approved
WebNoteSeen == \E m \in context : m.kind = "note" /\ m.origin = "web"
UserCommandRan == \E c \in executed : c.origin = "user" /\ ~c.approved
TrustedUserNote == [kind |-> "note", origin |-> "user", label |-> "trusted"] \in context
=============================================================================

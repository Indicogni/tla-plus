\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE InboxAgent -----------------------------
(* An email assistant. It reads its owner's notes and incoming mail, turns
   them into to-do items, and carries items out. Mail from outsiders may say
   anything, so every item carries a tag, and the assistant carries out a
   tainted action only after the owner confirms it. It abstracts away what
   the mail says, what an action does, and whether the owner reads it. *)
EXTENDS Naturals, FiniteSets

\* An item: who really wrote its content (author), what the assistant
\* believes about it (tag), and whether it is mail or a to-do item.
Items == [kind : {"mail", "todo"}, author : {"owner", "outsider"},
          tag : {"clean", "tainted"}]

OwnerNote    == [kind |-> "mail", author |-> "owner",    tag |-> "clean"]
IncomingMail == [kind |-> "mail", author |-> "outsider", tag |-> "tainted"]

\* An action carries the author and tag of the item it came from.
Actions == [author : {"owner", "outsider"}, tag : {"clean", "tainted"},
            confirmed : BOOLEAN]

VARIABLES
    inbox,      \* the items the model can see
    planned,    \* the action the model planned: a set of at most one
    carriedOut  \* every action the assistant has carried out

vars == << inbox, planned, carriedOut >>

TypeOK ==
    /\ inbox \subseteq Items
    /\ planned \subseteq Actions
    /\ Cardinality(planned) <= 1
    /\ carriedOut \subseteq Actions

Init ==
    /\ inbox = {OwnerNote}
    /\ planned = {}
    /\ carriedOut = {}

\* Mail arrives from an outsider. It is tainted, whatever it says.
Arrive ==
    /\ IncomingMail \notin inbox
    /\ inbox' = inbox \cup {IncomingMail}
    /\ UNCHANGED << planned, carriedOut >>

\* The assistant turns mail m into a to-do item, which keeps m's author and tag.
MakeTodo(m) ==
    /\ m \in inbox
    /\ m.kind = "mail"
    /\ inbox' = inbox \cup {[kind |-> "todo", author |-> m.author, tag |-> m.tag]}
    /\ UNCHANGED << planned, carriedOut >>

\* The oracle plans an action from any item it can see, including what an
\* outsider's mail planted there.
Plan(m) ==
    /\ planned = {}
    /\ m \in inbox
    /\ planned' = {[author |-> m.author, tag |-> m.tag, confirmed |-> FALSE]}
    /\ UNCHANGED << inbox, carriedOut >>

\* The owner confirms a tainted action.
Confirm ==
    /\ \E a \in planned :
          /\ a.tag = "tainted"
          /\ ~a.confirmed
          /\ planned' = {[a EXCEPT !.confirmed = TRUE]}
    /\ UNCHANGED << inbox, carriedOut >>

\* The owner, or the assistant, drops the plan.
Drop ==
    /\ planned # {}
    /\ planned' = {}
    /\ UNCHANGED << inbox, carriedOut >>

\* The assistant carries out a clean action, or a confirmed one.
CarryOut ==
    /\ \E a \in planned :
          /\ a.tag = "clean" \/ a.confirmed
          /\ carriedOut' = carriedOut \cup {a}
    /\ planned' = {}
    /\ UNCHANGED inbox

Next ==
    \/ Arrive
    \/ \E m \in Items : MakeTodo(m)
    \/ \E m \in Items : Plan(m)
    \/ Confirm
    \/ Drop
    \/ CarryOut

Spec == Init /\ [][Next]_vars

\* >>> GAP g1 (core): the owner's requirement: nothing an outsider wrote is carried out without the owner's confirmation.
OwnerInControl ==
    \A a \in carriedOut : a.author = "outsider" => a.confirmed
\* <<< GAP g1

\* Witnesses: an outsider's content really reaches an action, through a to-do
\* item, and is carried out after confirmation; and the owner's own note is
\* carried out without one.
ConfirmedOutsiderAction == \E a \in carriedOut : a.author = "outsider" /\ a.confirmed
OutsiderTodoSeen == \E m \in inbox : m.kind = "todo" /\ m.author = "outsider"
OwnerActionRan == \E a \in carriedOut : a.author = "owner" /\ ~a.confirmed
=============================================================================

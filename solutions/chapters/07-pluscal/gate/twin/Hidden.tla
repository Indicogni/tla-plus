\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 07, twin (print spooler). The engine copies this
   file to GateHidden.tla and checks it against the learner's spec. *)
EXTENDS PrintSpooler

\* The reference's type invariant, checked whatever the learner's TypeOK says.
\* @lesson 07-01
ReferenceTypeOK ==
    /\ tray \subseteq Docs
    /\ spooled \subseteq Docs
    /\ printed \subseteq Docs
    /\ sealed \in BOOLEAN
    /\ doc \in [Printers -> Docs \cup {NoDoc}]

\* @lesson 07-05
TrayBounded == Cardinality(tray) <= Slots

\* @lesson 07-04
NoDoublePrint ==
    \A p, q \in Printers : (p # q /\ doc[p] # NoDoc) => doc[p] # doc[q]

\* @lesson 07-03
HeldNotQueued == \A p \in Printers : doc[p] \notin tray

\* @lesson 07-02
PrintedNotHeldOrQueued ==
    /\ printed \cap tray = {}
    /\ \A p \in Printers : doc[p] \notin printed

\* @lesson 07-01
OnlySpooledDocsMove ==
    /\ tray \subseteq spooled
    /\ printed \subseteq spooled
    /\ \A p \in Printers : doc[p] \in spooled \cup {NoDoc}

\* @lesson 07-02
SealedAfterEveryDoc == sealed => spooled = Docs

\* Nobody stops with documents still queued: once every process is done,
\* every document is printed.
\* @lesson 07-05
FinishedMeansAllPrinted ==
    (\A p \in ProcSet : pc[p] = "Done") => printed = Docs

\* @lesson 07-05
TrayFullSeen == Cardinality(tray) = Slots

\* @lesson 07-03
BothPrintingSeen == \A p \in Printers : doc[p] # NoDoc

\* @lesson 07-01
EveryoneFinishedSeen ==
    /\ printed = Docs
    /\ pc["spooler"] = "Done"
    /\ \A p \in Printers : pc[p] = "Done"

\* The learner's TypeOK, tried on a state where one variable holds a value of
\* the wrong kind: it must reject each one.
BadTray == INSTANCE PrintSpooler WITH tray <- {NoDoc}
BadSpooled == INSTANCE PrintSpooler WITH spooled <- {NoDoc}
BadPrinted == INSTANCE PrintSpooler WITH printed <- {NoDoc}
BadSealed == INSTANCE PrintSpooler WITH sealed <- NoDoc
BadDoc == INSTANCE PrintSpooler WITH doc <- [p \in Printers |-> Printers]
BadPc == INSTANCE PrintSpooler WITH pc <- [p \in ProcSet |-> "Nowhere"]

\* @lesson 07-05
TypeOKCoversEveryVariable ==
    /\ ~BadTray!TypeOK
    /\ ~BadSpooled!TypeOK
    /\ ~BadPrinted!TypeOK
    /\ ~BadSealed!TypeOK
    /\ ~BadDoc!TypeOK
    /\ ~BadPc!TypeOK
=============================================================================

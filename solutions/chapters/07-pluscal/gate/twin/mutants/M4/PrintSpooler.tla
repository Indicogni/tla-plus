\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE PrintSpooler -----------------------------
(* A print spooler with a bounded tray. The spooler queues documents while
   the tray has a free slot, then seals the tray. Two printers grab
   documents from the tray, print them, and eject them, and stop once the
   tray is sealed and empty. It abstracts away pages, paper and jams. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Docs,      \* the documents to print; the grader uses {d1, d2, d3}, one
               \* more than Slots, so some runs fill the tray with one to go
    Printers,  \* the printers; the grader uses {p1, p2}, so two printers can
               \* reach for the same document
    Slots,     \* how many documents the tray holds at once; the grader uses 2
    NoDoc      \* a model value: the printer holds no document

(* --algorithm PrintSpooler
variables
    tray = {},        \* documents queued and not yet grabbed
    spooled = {},     \* every document the spooler has queued
    printed = {},     \* every document a printer has ejected
    sealed = FALSE;   \* TRUE once the spooler has queued every document

process spooler = "spooler"
begin
  Spool:  while spooled # Docs do
            await Cardinality(tray) < Slots;
            with d \in Docs \ spooled do
              tray := tray \cup {d};
              spooled := spooled \cup {d};
            end with;
          end while;
  Seal:   sealed := TRUE;
end process;

process printer \in Printers
variables doc = NoDoc;
begin
  Grab:   while ~(sealed /\ tray = {}) do
            await tray # {} \/ sealed;
            if tray # {} then
              with d \in tray do
                doc := d;
              end with;
  Pull:       tray := tray \ {doc};
  Eject:      printed := printed \cup {doc};
              doc := NoDoc;
            end if;
          end while;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, tray, spooled, printed, sealed, doc

vars == << pc, tray, spooled, printed, sealed, doc >>

ProcSet == {"spooler"} \cup (Printers)

Init == (* Global variables *)
        /\ tray = {}
        /\ spooled = {}
        /\ printed = {}
        /\ sealed = FALSE
        (* Process printer *)
        /\ doc = [self \in Printers |-> NoDoc]
        /\ pc = [self \in ProcSet |-> CASE self = "spooler" -> "Spool"
                                        [] self \in Printers -> "Grab"]

Spool == /\ pc["spooler"] = "Spool"
         /\ IF spooled # Docs
               THEN /\ Cardinality(tray) < Slots
                    /\ \E d \in Docs \ spooled:
                         /\ tray' = (tray \cup {d})
                         /\ spooled' = (spooled \cup {d})
                    /\ pc' = [pc EXCEPT !["spooler"] = "Spool"]
               ELSE /\ pc' = [pc EXCEPT !["spooler"] = "Seal"]
                    /\ UNCHANGED << tray, spooled >>
         /\ UNCHANGED << printed, sealed, doc >>

Seal == /\ pc["spooler"] = "Seal"
        /\ sealed' = TRUE
        /\ pc' = [pc EXCEPT !["spooler"] = "Done"]
        /\ UNCHANGED << tray, spooled, printed, doc >>

spooler == Spool \/ Seal

Grab(self) == /\ pc[self] = "Grab"
              /\ IF ~(sealed /\ tray = {})
                    THEN /\ tray # {} \/ sealed
                         /\ IF tray # {}
                               THEN /\ \E d \in tray:
                                         doc' = [doc EXCEPT ![self] = d]
                                    /\ pc' = [pc EXCEPT ![self] = "Pull"]
                               ELSE /\ pc' = [pc EXCEPT ![self] = "Grab"]
                                    /\ doc' = doc
                    ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                         /\ doc' = doc
              /\ UNCHANGED << tray, spooled, printed, sealed >>

Pull(self) == /\ pc[self] = "Pull"
              /\ tray' = tray \ {doc[self]}
              /\ pc' = [pc EXCEPT ![self] = "Eject"]
              /\ UNCHANGED << spooled, printed, sealed, doc >>

Eject(self) == /\ pc[self] = "Eject"
               /\ printed' = (printed \cup {doc[self]})
               /\ doc' = [doc EXCEPT ![self] = NoDoc]
               /\ pc' = [pc EXCEPT ![self] = "Grab"]
               /\ UNCHANGED << tray, spooled, sealed >>

printer(self) == Grab(self) \/ Pull(self) \/ Eject(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == spooler
           \/ (\E self \in Printers: printer(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ tray \subseteq Docs
    /\ spooled \subseteq Docs
    /\ printed \subseteq Docs
    /\ sealed \in BOOLEAN
    /\ doc \in [Printers -> Docs \cup {NoDoc}]
    /\ pc \in [ProcSet -> {"Spool", "Seal", "Grab", "Pull", "Eject", "Done"}]

\* The witness your cfg must reach: every document was ejected.
AllPrinted == printed = Docs
=============================================================================

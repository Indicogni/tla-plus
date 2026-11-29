\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ReadersWriters ----------------------------
(* A shared document. Readers may read it together; a writer needs it to
   itself. Each reader and each writer goes in once, does its work, and
   comes out. It abstracts away what is read or written and how long it
   takes, and it does not try to be fair to writers. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Readers,  \* the readers; your cfg chooses them
    Writers   \* the writers; your cfg chooses them

(* --algorithm ReadersWriters
variables
    reading = {},   \* the readers inside the document now
    writing = {};   \* the writers inside the document now

define
\* >>> GAP g1 (stretch): Exclusive: while any writer is inside, nobody else is: no reader, and no second writer.
    Exclusive ==
        writing # {} => (reading = {} /\ Cardinality(writing) = 1)
\* <<< GAP g1
end define;

\* >>> GAP g2 (stretch): one reader process and one writer process. Each goes in once, works, and comes out. Labels must be unique across the whole algorithm.
process reader \in Readers
begin
  ReaderGoesIn:  await writing = {};
                 reading := reading \cup {self};
  ReaderComesOut: reading := reading \ {self};
end process;

process writer \in Writers
begin
  WriterGoesIn:  await reading = {} /\ writing = {};
                 writing := writing \cup {self};
  WriterComesOut: writing := writing \ {self};
end process;
\* <<< GAP g2
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, reading, writing

(* define statement *)
Exclusive ==
    writing # {} => (reading = {} /\ Cardinality(writing) = 1)


vars == << pc, reading, writing >>

ProcSet == (Readers) \cup (Writers)

Init == (* Global variables *)
        /\ reading = {}
        /\ writing = {}
        /\ pc = [self \in ProcSet |-> CASE self \in Readers -> "ReaderGoesIn"
                                        [] self \in Writers -> "WriterGoesIn"]

ReaderGoesIn(self) == /\ pc[self] = "ReaderGoesIn"
                      /\ writing = {}
                      /\ reading' = (reading \cup {self})
                      /\ pc' = [pc EXCEPT ![self] = "ReaderComesOut"]
                      /\ UNCHANGED writing

ReaderComesOut(self) == /\ pc[self] = "ReaderComesOut"
                        /\ reading' = reading \ {self}
                        /\ pc' = [pc EXCEPT ![self] = "Done"]
                        /\ UNCHANGED writing

reader(self) == ReaderGoesIn(self) \/ ReaderComesOut(self)

WriterGoesIn(self) == /\ pc[self] = "WriterGoesIn"
                      /\ reading = {} /\ writing = {}
                      /\ writing' = (writing \cup {self})
                      /\ pc' = [pc EXCEPT ![self] = "WriterComesOut"]
                      /\ UNCHANGED reading

WriterComesOut(self) == /\ pc[self] = "WriterComesOut"
                        /\ writing' = writing \ {self}
                        /\ pc' = [pc EXCEPT ![self] = "Done"]
                        /\ UNCHANGED reading

writer(self) == WriterGoesIn(self) \/ WriterComesOut(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Readers: reader(self))
           \/ (\E self \in Writers: writer(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ reading \subseteq Readers
    /\ writing \subseteq Writers

\* Witnesses your cfg must reach: two readers inside together, and a writer
\* inside.
TwoReading == Cardinality(reading) >= 2
SomeoneWriting == writing # {}
=============================================================================

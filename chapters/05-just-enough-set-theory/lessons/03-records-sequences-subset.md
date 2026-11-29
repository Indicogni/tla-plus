---
id: 05-03
title: Records, sequences, SUBSET
minutes: 45
track: core
lab: none
recall: [05-02-a, 05-01-b, 03-02-a]
skills: [abstraction, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 05-02 on counting the functions in `[S -> T]`, one from 05-01 on the guard that asked the wrong question, and one from 03-02 on why an invariant's trace stops at the bad state. Today's trace is short, and every value in it is a set, a record or a sequence.

## COMMIT

A shared document. `specs/Permissions.tla` gives each user a set of rights, drawn from `Rights == {"read", "write"}`. The owner starts with both; guests start with none. Anyone can pass on rights they hold:

```tla
\* User u passes the rights R on to user v.
Share(u, v, R) ==
    /\ u # v
    /\ R # {}
    /\ R \subseteq access[u]
    /\ access' = [access EXCEPT ![v] = @ \cup R]
    /\ log' = Record([from |-> u, to |-> v, rights |-> R])
```

`\subseteq` is read "is a subset of". In `Next`, `R` ranges over `SUBSET Rights`, read "the set of all subsets of Rights". Inside `EXCEPT`, `@` stands for the old value, `access[v]`. The product's one rule is `WriteNeedsRead`: nobody can write a document they cannot read.

```commit
id: a
kind: choice
prompt: TLC checks WriteNeedsRead on Permissions, with an owner and two guests. What will it report?
choice: x | No violation: the owner holds both rights, so anything the owner shares includes read. | misc=subset-misread
choice: y | A violation: some guest can write but not read. | correct
choice: z | An error: SUBSET Rights is a set of sets, which TLC cannot range over. | misc=confuses-error-violation
feedback: x | List the subsets of the owner's rights. One of them contains write and not read, and nothing in Share rules it out.
feedback: z | SUBSET of a small finite set is a small finite set, and TLC enumerates it like any other. Its elements happen to be sets; that is fine.
```

Every share also goes into an audit log. Each entry is a *record*, a value with named fields, and `TypeOK` says the log is a sequence of them:

```tla
\* The set of every possible log record. Each one has three fields.
Entry == [from: Users, to: Users, rights: SUBSET Rights]
```

```commit
id: b
kind: choice
prompt: A teammate writes Entry with |-> where the colons are: [from |-> Users, to |-> Users, rights |-> SUBSET Rights]. What does TLC report?
choice: x | Nothing changes: the two forms mean the same thing. | misc=record-vs-record-set
choice: y | An error, as soon as the first record joins the log. | correct
choice: z | A violation of TypeOK, with a trace. | misc=confuses-error-violation
feedback: x | With |-> you get one record whose fields hold sets. With : you get the set of every record whose fields come from those sets. TypeOK needs the second.
feedback: z | A violation needs TLC to decide that a log entry is not in the set. With |->, there is no set of records to look in, only one record, and TLC cannot treat a record as a set to test membership in.
```

## LAB

```sh
./tla check chapters/05-just-enough-set-theory/specs/Permissions.cfg
```

:::expected 05-just-enough-set-theory/specs/Permissions

:::reveal a
`WriteNeedsRead` is violated after a trace of {{fact 05-just-enough-set-theory/specs/Permissions trace_states}} states: the owner shares write, alone, with a guest. The log's one record says so.
:::

:::reveal b
An error. The Warm-up starts from exactly that line, and its first run stops with this verdict: {{fact 05-just-enough-set-theory/exercises/03-ex1-a-set-of-records/Permissions verdict}}. TLC's message is "Attempted to check if element: ... is in the record: ...": it was asked whether a record is an element of another record.
:::

## REASON

If you picked "no violation", you pictured the subsets of `{"read", "write"}` as "read" and "read and write". Write them all out: `{}`, `{"read"}`, `{"write"}`, and `{"read", "write"}`. `SUBSET S` contains every subset, including the empty one and each element on its own. `Share` rules out `{}` and nothing else, so `{"write"}` is a legal share:

{{trace 05-just-enough-set-theory/specs/Permissions}}

`SUBSET` is what makes the model honest. A real sharing dialog has a checkbox per right, and a user can tick any combination. `\E R \in SUBSET Rights` is that dialog: TLC tries every combination of ticks. The bug is not in `SUBSET`; it is that the requirement was never applied to the combinations.

`SUBSET` grows the way `[S -> T]` does in 05-02, and for the same reason. Picking a subset of `Rights` is deciding, for each right, in or out: one independent yes-or-no per element. So `SUBSET S` has 2 to the power |S| elements. Two rights give the four you wrote out; ten rights would give over a thousand ways to tick the boxes, on every single share. Keep the sets under `SUBSET` small, and say in a comment why that size is enough.

Notice the two ways to say "R is some of the rights". `R \in SUBSET Rights` reads "R is an element of the set of subsets"; `R \subseteq Rights` reads "R is a subset of Rights". They mean the same thing. `R \in Rights` means something else entirely: R is *one* right, a string, not a set of them. That one-symbol slip is easy to type, and a reviewer reading fast will not see it. Read every `\in` aloud and ask whether the thing on its left is one element or a whole set.

:::fold Write something before opening: the trace shows the owner sharing write with a guest. Could a guest have caused the first violation instead?
No. Guests start with no rights, and `Share` requires `R \subseteq access[u]`, so the first share of all must come from the owner. TLC searches breadth-first, and with one worker, as `./tla` runs it, the first violation it reports has a shortest trace. Every shortest violation is one share: the owner giving write alone to some guest. Which guest TLC names is its own tie-break.
:::

Now read the log value. `[from |-> owner, to |-> g1, rights |-> {"write"}]` is a record. `|->` is read "maps to", and `r.rights` is read "r dot rights". A record and its set have two different spellings for a reason:

:::math src=chapters/05-just-enough-set-theory/specs/Permissions.tla
A record is a function whose domain is a set of field names: `[from |-> u, to |-> v, rights |-> R]` maps `"from"` to `u`, and so on, and `r.from` means `r["from"]`. `[from: Users, to: Users, rights: SUBSET Rights]` is the set of all records with those three fields and values from those sets, the record version of `[S -> T]`.
:::

And the log itself is a sequence, written `<< >>` when empty. The standard module `Sequences` gives `Append(s, e)`, `Len(s)` and `Tail(s)` (all but the first element); `s[i]` is the element at position `i`, counting from 1. A sequence is a function too: its domain is `1..Len(s)`. That is why `log[i].rights` works, one application after another. CONCEPTS lists the rest of the module.

:::math src=https://lamport.azurewebsites.net/tla/book.html
In TLA+, a sequence of length n is a function with domain `1..n`, and a tuple `<<a, b>>` is the sequence of length 2. `Seq(S)` is the set of all finite sequences with elements in `S`. It is infinite for every nonempty `S`. *Specifying Systems* covers tuples as functions in section 5.4 and defines `Seq` in chapter 18, on the standard modules; the book is free to download from that page.
:::

`Seq(S)` being infinite matters to TLC. `TypeOK` may say `log \in Seq(Entry)`, because TLC can test whether one given sequence is a member. But TLC cannot list the members, so `Init` cannot start from `log \in Seq(Entry)`, and a log that only ever grows gives an infinite model. That is why `Record` keeps only the newest `MaxLog` entries:

```tla
\* Append e to the log, dropping the oldest record when the log is full.
Record(e) ==
    IF Len(log) < MaxLog THEN Append(log, e) ELSE Append(Tail(log), e)
```

:::fold Write something before opening: is bounding the log a bug in the model?
It is an abstraction, and you must be able to say what it costs. The model keeps the two newest shares, so it can check claims about the recent log, but not a claim such as "every share ever made is still in the log". A real audit log that kept only two entries would be a bug; a model that keeps two to stay finite is a choice, and `MaxLog`'s comment has to say why two is enough for the claims being checked.
:::

Back to the bug. The fix is a filter: of all the subsets the dialog offers, allow only those that keep the rule. Set comprehension from 05-01 writes filters, for example the subsets of `Rights` that contain read:

```text
{R \in SUBSET Rights : "read" \in R}
```

The Core asks you for the right filter, which also has to look at what the guest already holds.

:::did-not-show
TLC checked one owner and two guests, two rights, and a log of the newest two shares. It did not model groups, links, expiry, or revoking a single right. The violation needs only one share. The log is what makes the model big: each combination of rights can sit beside many different logs, and every one of those pairings is a separate state. A pass of the repaired spec would say nothing about three rights or a longer log.
:::

## IN YOUR EDITOR

The spec is `chapters/05-just-enough-set-theory/specs/Permissions.tla`. Check this lesson's exercises with:

```sh
./tla check 05-03
```

The violating run, with the record in the log:

{{output 05-just-enough-set-theory/specs/Permissions}}

Before you pick a shape for new data, ask three questions. Does order matter? Then it is a sequence, like the log or a queue. Does every key need exactly one value? Then it is a function, like the seating chart. Is it a collection where only membership matters? Then it is a set, like a user's rights. A record is the right shape for one thing with a few named parts, such as one log entry. The 05-01 double booking came from a shape that allowed a state the box office cannot be in.

TLC may print a record's fields in a different order from the one you wrote. When a log entry looks wrong, read it field by field, and remember that `rights` holds a set: `{"write"}` and `"write"` are different values.

The `\in` versus `\subseteq` slip from REASON also turns up in AI output, written fluently and passing every check: `ai/1-in-vs-subseteq` (05-ai1) is the same mistake in an assistant's feature-flag model, with a confident message beside it. Try it after the Core.

## PRACTICE

**Warm-up.** Write `Entry` as the set of every possible log record, so that `TypeOK` can say what the log holds.

**Core.** Change `Share` so that it refuses any combination that would leave the receiver able to write but not read. Four witnesses must still be reached: a guest who writes, a guest who only reads, write alone shared with someone who already reads, and both rights shared at once with a guest who has none.

**Stretch.** A boarding queue as a sequence, from a skeleton, including the cfg.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 05-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "05-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 05-03-a
q: List the elements of SUBSET {"read", "write"}.
a: {}, {"read"}, {"write"} and {"read", "write"}. SUBSET includes the empty set and each element on its own.
```

```card
id: 05-03-b
q: What is the difference between [a |-> S] and [a : S]?
a: [a |-> S] is one record whose field a holds S. [a : S] is the set of every record whose field a holds an element of S.
```

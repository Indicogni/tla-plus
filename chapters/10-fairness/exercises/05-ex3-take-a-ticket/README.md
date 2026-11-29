---
id: 10-05-ex3
tier: stretch
minutes: 40
lesson: 10-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-05-ex3 · Take a ticket

**Tier:** stretch. **Time:** about 40 minutes. Off the core clock: this is on the mastery path.

Lesson 10-05 said that strong fairness on `Acquire` is a promise no ordinary lock makes, and that the fix is a design: make waiting processes queue. A ticket lock is that design in two counters, like the numbered tickets at a deli counter.

`TicketLock.tla` names the variables and the actions and supplies one witness. Every body is a placeholder, and so is the cfg. You write the rest.

The lock:

- An idle process takes a ticket: it gets the dispenser's number, and the dispenser moves on to the next one.
- A waiting process enters the critical section when the lock is serving its number.
- The process in the critical section leaves, and the lock moves on to serve the next number.
- Numbers wrap round: after `Size - 1` comes 0.
- Safety, `Mutex`: never two processes in the critical section.
- Liveness, `NoStarvation`: every waiting process eventually enters.
- `LiveSpec` uses weak fairness only, and none on taking a ticket: nobody has to want the lock.

Steps:

1. Run `./tla check 10-05-ex3`. All five cfgs stop with the same TLC error. What does TLC say about an `Init` that is `FALSE`?
2. Fill gaps g1 to g7 in `TicketLock.tla`.
3. Fill gap g1 in `TicketLock.cfg`, with `Size = 3`: the behavior spec with its fairness, and the checks worth running.
4. Run the check until all five cfgs meet their goals. Your `TicketLock.cfg`, `MCTicketLock.cfg` and `MCTicketLock.ceiling.cfg` must pass, with every action firing and `OneWaits` reached. `MCTicketLock.cfg` checks the types and the requirements in the course's own words, so your lock cannot pass by being checked against weaker properties. `MCTicketLock.ceiling.cfg` checks that your `LiveSpec` assumes no more than weak fairness on `Enter` and `Leave`. The other two test your own properties on broken locks: `MCTicketLock.loose.cfg` lets a process enter without its number being served, so your `Mutex` must be violated there, and `MCTicketLock.noleave.cfg` drops the fairness on leaving, so your `NoStarvation` must be violated there. No cfg grades your `TypeOK`, or which checks your own cfg names: compare those with the solution's. Leave `MCTicketLock.tla` and its four cfgs as they are.
5. Before you finish, explain why weak fairness is enough here when lesson 10-03 needed strong fairness for `FairLock`. Look at when your `Enter(p)` is enabled, and ask whether anything can disable it before it happens.
6. Change `Size` to 2 in your cfg for a moment, predict whether anything breaks, and run it. Then try 1. Explain both results from how many tickets can be out at once, and change `Size` back to 3.

Hints: `HINTS.md`, under "10-05-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/10-fairness/exercises/05-ex3-take-a-ticket/`; open it after you have a passing answer of your own.

The goals differ: "goal met: violation Mutex" for `MCTicketLock.loose.cfg`, "goal met: property NoStarvation" for `MCTicketLock.noleave.cfg`, and "goal met: pass" for the other three.

Done when: `./tla check 10-05-ex3` prints "5 of 5 checks met their expected outcome".

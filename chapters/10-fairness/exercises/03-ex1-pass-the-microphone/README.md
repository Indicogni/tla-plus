---
id: 10-03-ex1
tier: warm-up
minutes: 5
lesson: 10-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-03-ex1 · Pass the microphone

**Tier:** warm-up. **Time:** about 5 minutes.

A panel discussion with one microphone. A speaker raises a hand, takes the microphone when it is free, speaks, and hands it back. The moderator's promise: everyone who raises a hand gets to speak.

1. Run `./tla check 10-03-ex1`. `Microphone.cfg` reports `EveryoneSpeaks` violated. Read the loop: in which of its states could the waiting speaker take the microphone, and in which could it not?
2. Gap g1 has two conjuncts of fairness. One of them is too weak for what the loop shows. Change it, and only it.
3. Run the check again. Both cfgs must pass, with every action firing and the witness `OneWaits` reached.

`MCMicrophone.cfg` is the course's check that your fairness does not assume too much: no fairness on raising a hand, because nobody has to want to speak. Leave `MCMicrophone.tla` and its cfg as they are.

Then say, in one sentence, what the moderator would have to do for the fairness you wrote to be true of a real panel.

Hints: `HINTS.md`, under "10-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/10-fairness/exercises/03-ex1-pass-the-microphone/`; open it after you have a passing answer of your own.

Both cfgs must print "goal met: pass".

Done when: `./tla check 10-03-ex1` prints "goal met: pass".

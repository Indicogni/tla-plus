<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=the chapter number in the title, not a count -->
# Hints: 01 · States, steps, behaviors

This chapter has no exercise folders: its practice is the builder tasks inside each lesson, and their answers sit in folds right after them. The two longer builds in 01-04 get three hints each here; the lesson repeats the builder hints as folds, for readers on the web, and sends you here for the stretch hints. Open one at a time, and try again after each. Hint 3 is nearly the answer.

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 01-04 builder hint 1

Build one action at a time, and look at the graph after each. With Stop added, the light should go round in a circle and no new state should appear: Stop leads to red, which was already there. If a state appears that the table never mentions, the last action you added is the culprit.

### 01-04 builder hint 2

Every action needs a value or "unchanged" for both variables: Stop, Go and Slow leave `walk` unchanged, and Walk and EndWalk leave `light` unchanged. In the builder, a variable an action does not mention can become any value in its list, and the builder warns you, because TLC would stop with an error on such a model.

### 01-04 builder hint 3

Walk has the same condition as Go: the light is red and walk is off. It sets `walk` to `TRUE`. EndWalk's condition mentions only `walk`, and it sets `walk` back to `FALSE`. If your count is too high, check that Go still requires walk to be off.

### 01-04 stretch hint 1

List the variables first: three wheels with the values 0 to 2, and a shackle with the values `"closed"` and `"open"`. Then the start: every wheel at 0, the shackle closed.

### 01-04 stretch hint 2

There are three turn actions, one per wheel, and each turns its own wheel and leaves the other three variables unchanged. To make a wheel wrap from 2 back to 0, use the remainder operator, `%`.

### 01-04 stretch hint 3

A turn has no condition: it moves its own wheel one digit forward, from 2 back to 0. Open's condition is the shackle closed and the wheels at the code; Close's is the shackle open. Each of those two changes only the shackle.

### 01-01 check your explanation

**A good answer:** "Once the code can change, it is part of the state, so the Core lock has a state for every setting of the wheels, every code and both shackle positions. Every combination can happen: open the lock, set the wheels to any code and press the button, turn the wheels to anything, and close it. That relies on the wheels turning while the shackle is open and on SetCode copying any setting of the wheels; a lock whose wheels jam while open would reach far fewer. TLC counted states of a model with forward-clicking wheels. The count does not show that SetCode's condition is right: a button that worked only while the shackle is closed would reach the same states. It checked nothing about a real lock, and nothing about whether the code button is a good idea."

**A weak answer:** "Three wheels, three code digits and a shackle, so multiply." It multiplies without asking whether every combination can be reached, which is the question 01-02 is about.

### 01-02 check your explanation

**A good answer:** "My graph has every state reachable from `0-0` closed, found row by row by trying every action in every state until a row added nothing new. The open states with the wheels away from `1-0` are missing, because the shackle opens only at `1-0` and the wheels then jam. If the wheels could turn while the shackle is open, those states would appear, as the Core showed. TLC and the builder counted the states of this one model; neither says anything about a real lock or about which order a person tries combinations in."

**A weak answer:** "There are eight possible states but only some are used." It does not say which states are missing or why, and "used" hides the real idea, which is reachable by allowed steps from the start.

### 01-03 check your explanation

**A good answer:** "The print job has only a few states, but a behavior is an infinite sequence of them, and a step may change nothing. Stuttering alone gives infinitely many behaviors: the job can wait in the queue for one step, or two, or a thousand, before printing. The jam loop adds histories that jam any number of times, or forever. A finished job's behavior repeats done forever with stuttering steps. The jam loop depends on Clear sending the job back to the queue; if a jam ended the job, no history could jam more than once, though stuttering would still give infinitely many behaviors. Nothing here says a jammed job is ever cleared: the table only allows it."

**A weak answer:** "Behaviors are infinite because the job can jam forever." That is one infinite behavior. It misses the point that every behavior is infinite, including the ones that finish.

### 01-04 check your explanation

**A good answer:** "My traffic light allows a behavior when it starts at `red/off` and every step is one of the five actions or changes nothing. Cars and pedestrians never overlap because both conditions do their part. Walk's 'light is red' stops walk coming on during green or yellow; Go's 'walk is off' stops green coming on during a walk. The careless light in the Core showed that Go's condition is needed; removing Walk's would break it too, though I did not build that one. The builder and the runs I saw checked only which states are reachable and `TypeOK`; the careless light passed those runs too. Nothing I ran checked 'nobody walks on green' as a property, and nothing says the light ever changes at all."

**A weak answer:** "Go needs walk off, so the cars never get green while people walk." It names one condition and forgets that the other one is needed too, and it does not say what was and was not checked.

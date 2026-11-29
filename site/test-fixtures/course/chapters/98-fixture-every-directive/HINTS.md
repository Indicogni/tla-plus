<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints for the fixture chapter

### 98-01-ex1 hint 1

Ring is the step where the timer stops. Ask what must be true of `left` at that moment.

### 98-01-ex1 hint 2

Look at how `Tick` is guarded. Ring is its mirror image.

### 98-01-ex1 hint 3

The placeholder `TRUE` should become a comparison between `left` and the smallest value it can take.

### 98-01 check your explanation

**A good answer:** "The invariant fails because nothing stops the timer from starting at its largest setting. TLC found the shortest way there. The check covered every reachable state of the model with `Max = 3` and nothing about real clocks."

**A weak answer:** "TLC says it is broken." It repeats the verdict without naming the step that breaks the invariant or what the model leaves out.

### 98-02 check your explanation

**A good answer** names the assumption and the bound. **A weak answer** names neither.

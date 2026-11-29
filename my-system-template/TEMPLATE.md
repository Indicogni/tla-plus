<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# My system

This folder is your own-system thread. `./tla my-system init` copies it to `my-system/`, which is gitignored. Keep `my-system/` in a **private** repository created with "Use this template", never in a public fork.

Before you write anything here, strip names that identify your employer, customers or colleagues. A spec of the shape of your system teaches you as much as a spec with its real names.

## The system, in a paragraph

Which system is it, what does it promise its users, and which part of it worries you?

## State

What does a snapshot of the system hold? List the variables you would need and what values each can take.

## Steps

What can happen in one step? List the actions, and for each one, when it may happen.

## Files you will add as you go

- `<System>.tla` and `<System>.cfg`: the spec and its first checks (milestone 2).
- `<System>Props.tla`: the properties, kept apart so you can see what you claim (milestones 2 and 7).
- `CONTRACT.md`: what an implementation must do and how it will be checked (milestone 7).

Run any of it with `./tla check my-system/<System>.cfg`. The first line of every cfg is `\* @expect: <outcome>`; a pass also needs `\* @witness:` and `\* @coverage:` lines.

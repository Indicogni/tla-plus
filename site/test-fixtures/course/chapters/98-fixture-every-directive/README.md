---
chapter: 98
title: "Fixture: every directive"
part: I
skills: [intent, counterexamples]
gate: false
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# 98 · Fixture: every directive

This chapter is a throwaway test fixture for the site builder. It is not part of the course. Its one spec, `specs/TeaTimer.tla`, models a kitchen timer with two buttons, and every number shown about it comes from a real TLC run on the pinned jar.

## Before you start

Nothing. The fixture exists so that `node site/build.mjs --root site/test-fixtures/course` exercises every directive, substitution and data block the lesson format allows.

## Lessons

| Lesson | Title |
|---|---|
| 98-01 | Every directive |
| 98-02 | The second lesson |

## Run it

```sh
./tla check 98-01
```

---
id: 16-04-ex2
tier: core
minutes: 8
lesson: 16-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-04-ex2 · Origins, not labels

**Tier:** core. **Time:** about 8 minutes.

Another agent, other names. `InboxAgent.tla` is an email assistant: it reads its owner's notes and incoming mail, turns them into to-do items, and carries items out. Mail from outsiders may try to steer it, so items carry a tag, and a tainted action waits for the owner's confirmation. The owner's requirement, in their words: **nothing an outsider wrote is carried out without my confirmation.** The spec has no requirement yet, and its cfg checks nothing useful.

1. Run `./tla check 16-04-ex2`. Everything passes, and TLC warns that your invariant is a constant.
2. Read the module and decide which field plays the part `origin` played in the lesson, and which plays the part of the label.
3. Fill gap g1 in `InboxAgent.tla`: `OwnerInControl`, the owner's requirement.
4. Fill gap g1 in `InboxAgent.cfg`: the spec, `TypeOK` and your `OwnerInControl`.
5. The check also runs two course cfgs, each an assistant with one bug that lets an outsider's content run unconfirmed: `MCInboxAgent.cfg`, where to-do items are tagged clean whatever mail they came from, and `MCInboxAgent.unguarded.cfg`, where tags are honest but the assistant carries out actions without waiting. Your invariant must find a violation in both. Leave the `MCInboxAgent` files as they are.

Hints: `HINTS.md`, under "16-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/16-specifying-agentic-systems/exercises/04-ex2-origins-not-labels/`; open it after you have a passing answer of your own.

All three cfgs must meet their goals: "goal met: pass" for `InboxAgent.cfg`, and "goal met: violation OwnerInControl" for both `MCInboxAgent` cfgs.

Done when: `./tla check 16-04-ex2` prints "goal met: pass".

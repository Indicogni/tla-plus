<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contributing

Thank you for helping. Corrections to prose, specs and the engine are welcome as pull requests, or by email to feedback@indicogni.com. Security problems go through [SECURITY.md](SECURITY.md), not public issues.

[`AUTHORING.md`](AUTHORING.md) is the binding specification for everything in this repository. If a rule there looks wrong, do not work around it: add an entry under "Open questions" in [`DECISIONS.md`](DECISIONS.md) with the evidence (a TLC output, for example) and carry on with the rest.

## Ground rules

- **Machine-checked or absent.** Every `.tla` must parse, every cfg must meet its `@expect`, every solution must meet its starter's `@goal` with witnesses and coverage. Run `./tla check --all`.
- **No hand-typed numbers.** State counts, depths, trace lengths and verdicts in prose come from `generated/facts.json` through `{{fact <key> <field>}}`, `{{output <key>}}` or `:::expected <key>`. Run `./tla facts` after changing any spec or cfg, and commit `generated/`.
- **Original writing only.** Never paste someone else's text or examples into an AI tool and ask for a rewrite.
- **No personal data.** No personal names, handles, home paths or personal emails anywhere, including commit messages. The author is Indicogni LLC; the contact is feedback@indicogni.com.
- **Licences by path** are in [NOTICE.md](NOTICE.md). Every new source file starts with its SPDX header.
- **Protected paths.** Changes to `**/*Props.tla`, `**/*.cfg`, `**/MC*.tla`, `solutions/**`, `scripts/**`, `.github/**`, the root shims (`tla`, `tla.cmd`, `tla.ps1`), `AGENTS.md`, `site/**`, `labs/**`, `generated/tlc-codes.json`, `tools.lock` and `.devcontainer/**` need a maintainer's review (CODEOWNERS). CI re-runs witnesses and coverage on them.

## The engine, for builders

The engine is `scripts/Tla.java`, one Java 21 file with no dependencies beyond the JDK. The shims `tla`, `tla.ps1` and `tla.cmd` run it. After changing the engine, run `./tla selftest`: it runs every command against the fixture course in `scripts/selftest/` and checks the outcomes.

The commands builders use most:

```sh
./tla check chapters/03-meet-tlc/specs/KitchenMeasures.cfg   # one cfg, compared with its @expect
./tla check 03-02-ex1                                         # an exercise as a learner sees it
./tla check solutions/chapters/03-meet-tlc/exercises/02-ex1-never-five/KitchenMeasures.cfg
                                                              # a solution, laid over its starter
./tla check --gate 03                                         # grade the gate folder as a learner would
./tla check --all                                             # everything CI checks
./tla mutate chapters/03-meet-tlc/specs/KitchenMeasures.tla   # systematic mutants and a kill report
./tla facts            # regenerate generated/facts.json, out/, traces/  (--check: report stale)
./tla gen              # PREDICT.md, PREDICT-ANSWERS.md, drills/CARDS.md, short URLs, tlc-codes.json
./tla notes 03         # write chapters/03-*/NOTES.md from the lesson list
./tla labs             # Tier A lab data through site/lib/labgen.mjs  (--check: report stale)
./tla selftest         # the engine's own tests
```

Every command accepts `--root <dir>` to work on another course root; `./tla --root scripts/selftest check 90-01-ex1` runs the fixture course. Output honours `NO_COLOR` and is plain when not on a terminal. Exit codes: 0 passed or expected outcome met, 1 spec failure, 2 setup or authoring problem.

How `check` reads a cfg (AUTHORING §7.7, §7.8):

- Line 1 is `\* @expect: <outcome>`: the outcome of the files as committed.
- If any GAP region still holds a `\* GAP` placeholder, the run is compared with `@expect` and reported as "starter state".
- If GAP regions exist and all are filled, the run is compared with `@goal`; then every `@witness` is checked through a generated `MCWitness_<W>` module, and `@coverage` through TLC's coverage report.
- With no GAP regions and a `@goal` (reviews, AI items), a run matching `@goal` is "goal met" and a run matching `@expect` is "starter state: the flaw is still there".
- `check --all` and `facts` always compare committed files with `@expect`, lay every solution over its starter, check the overlay rule, check that each starter's `@goal` equals its solution's `@expect`, and grade every gate reference.

A pass outcome needs `@witness` (or `@witness: none reason=...`) and `@coverage` in course files; `check` treats a missing one as an authoring failure.

## Repository settings checklist (for the owner, at publish)

- [ ] Private vulnerability reporting on.
- [ ] Secret scanning with push protection on.
- [ ] Branch protection on `main`, requiring the `integrity`, `specs`, `labs` and `site` checks.
- [ ] Branch protection on `main`: "Require review from Code Owners" on. Without it, `.github/CODEOWNERS` does not bind.
- [ ] Dependabot version updates for GitHub Actions.
- [ ] The `@Indicogni/maintainers` team exists and owns the protected paths in `.github/CODEOWNERS`.
- [ ] Tag protection and immutable releases on.
- [ ] Release `tools-2026.11.19` published with `tla2tools.jar` (SHA-256 in `tools.lock`) and the licence and notice files extracted from it (see TOOLS-PROVENANCE.md).
- [ ] Environment `name-denylist` created, with deployment branches limited to `main`, holding the secret `NAME_DENYLIST` for the weekly scan. No repository secret of that name (any branch could read it). The list is never committed.

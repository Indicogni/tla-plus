<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Every Possible Future: Hands-On Mastery of TLA+

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/Indicogni/tla-plus)

A free course on describing a system as the set of every behavior it could have, writing down which of those behaviors you allow, and making a model checker search for the one you did not think of.

The course lives in this repository: [github.com/Indicogni/tla-plus](https://github.com/Indicogni/tla-plus). TLC runs on your machine (or in Codespaces), the labs run in your browser at [indicogni.com/learn/tla-plus/](https://indicogni.com/learn/tla-plus/), and every solution is included.

## Who it is for

Software engineers who can program in a mainstream language. No background in formal methods, logic or proofs is assumed. You need a terminal, Git, and either a machine that runs Java 21 or a GitHub account for Codespaces.

## Start

```sh
git clone https://github.com/Indicogni/tla-plus.git
cd tla-plus
scripts/get-tools.sh          # downloads the pinned tla2tools.jar and checks its SHA-256
./tla doctor                  # ends with "Ready."
./tla next                    # the first lesson's path and link
```

On Windows, use `scripts\get-tools.ps1` and `.\tla.cmd` (or `.\tla.ps1`). [START.md](START.md) covers Codespaces, the dev container, a manual install, and the telemetry opt-out.

## How it works

Each lesson opens with a prediction, settles it with a lab or a TLC run, and only then explains. Every exercise is one command:

```sh
./tla check 03-02-ex1         # one exercise: starter state, or goal met
./tla check 03-02             # every exercise of a lesson
./tla trace                   # the last counterexample, changed variables only
./tla check --gate 06         # grade a chapter gate
```

`./tla` is the course engine (`scripts/Tla.java`). It runs SANY and TLC from a jar pinned by checksum, compares the result with what each cfg declares, and prints the trace, the hints link and the raw log. Run `./tla help` for every command.

The course has 17 chapters in six parts, four checkpoints, and capstones. Chapter folders sit under `chapters/`, worked solutions under `solutions/`, and the generated numbers every lesson quotes under `generated/`.

## Your own system

From chapter 01 on, milestones ask you to model a system from your own work. Keep that work in a **private** repository created with "Use this template", never in a public fork. `./tla my-system init` copies `my-system-template/` into the gitignored `my-system/`.

## Licences

Specs, cfgs, scripts and generated data are MIT ([LICENSE](LICENSE)); you may reuse every spec, including the solutions, commercially. Prose is CC BY-NC-SA 4.0 ([LICENSE-TEXT](LICENSE-TEXT)). Details and third-party notices: [NOTICE.md](NOTICE.md).

## Disclaimer

Indicogni LLC provides this course as is, for education, without warranty of any kind. Model checking a specification does not establish that any implementation is correct or secure. Readers should not rely on course specs for production or safety-critical systems without independent verification.

AI tools were used to help build this course, including drafting text, writing specs and creating exercises. Indicogni LLC reviews and tests the material, but mistakes can slip through.

## Contact

Corrections, questions and security reports: feedback@indicogni.com (see [SECURITY.md](SECURITY.md) for security issues). Contributions: [CONTRIBUTING.md](CONTRIBUTING.md).

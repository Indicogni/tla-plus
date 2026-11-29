<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Notice

*Every Possible Future: Hands-On Mastery of TLA+* is published by Indicogni LLC. Copyright (c) 2026 Indicogni LLC.

## Licences by path

The course uses two licences. Every file whose format allows a comment names its licence in an SPDX header; files with front matter carry the SPDX comment right after it. Data files, whose formats have no comments, are licensed by the table alone.

| Paths | Licence |
|---|---|
| `*.tla`, `*.cfg`, `*.py`, `scripts/**`, `site/**/*.{mjs,js,css}`, `site/templates/**`, the shims (`tla`, `tla.ps1`, `tla.cmd`), `tools.lock`, `wrangler.jsonc`, `.devcontainer/**`, `.vscode/**`, `.github/**`, `.gitignore`, `labs/**/*.json`, `generated/**`, and data and fixture files anywhere (`*.json`, `*.ndjson`, `*.txt`, `*.dot`) | MIT ([`LICENSE`](LICENSE)) |
| `*.md` (prose), lesson files, figures (`*.svg`) | CC BY-NC-SA 4.0 ([`LICENSE-TEXT`](LICENSE-TEXT)) |

**Specs are yours to use.** Every TLA+ spec and cfg in this repository, including the solutions under `solutions/`, is MIT-licensed. You may reuse them commercially, under the terms of `LICENSE`. The prose that explains them is CC BY-NC-SA 4.0.

## Third-party software

The course repository does not copy third-party code into its tree. These tools are downloaded by `scripts/get-tools.sh` or `scripts/get-tools.ps1`, checked against `tools.lock`, and kept in the gitignored `.tools/` folder.

- **The TLA+ tools** (`tla2tools.jar`: SANY, TLC, the PlusCal translator). MIT licence, Copyright (c) 2019 Microsoft Research. The jar bundles components under their own licences: Apache Commons Math (Apache-2.0, with its NOTICE: "This product includes software developed at The Apache Software Foundation"), JLine (BSD-3-Clause) and material under EPL-2.0. The full texts ship inside the jar (`License.txt`, `CommonsMath-LICENSE.txt`, `CommonsMath-NOTICE.txt`, `jline-LICENSE.txt`, `META-INF/LICENSE.md`) and next to the mirrored jar on the course repository's release page. The TLA+ standard modules are referenced from the jar, never copied into this repository.
- **Eclipse Temurin JDK 21.** GPLv2 with the Classpath Exception. Downloaded on request by each learner, not redistributed.
- **gitleaks** (pinned in `tools.lock`), **actionlint** and **zizmor** (pinned in `scripts/ci/ci-tools.lock`). CI only, MIT.
- **axe-core** (CI only, installed by the site workflow for the accessibility check, never shipped). MPL-2.0.
- **The dev container base image** (`mcr.microsoft.com/devcontainers/javascript-node`, pinned by digest in `.devcontainer/devcontainer.json`) and the **TLA+ VS Code extension** (`tlaplus.vscode-ide`, MIT) it installs. Pulled by each learner who uses the container, not redistributed.
- **Apalache** (Apache-2.0) and **TLAPS** (BSD-2-Clause) are mentioned in chapter 12. Their inputs appear as course source; the tools are not run in this build and not distributed.

Provenance of each pinned download: [`TOOLS-PROVENANCE.md`](TOOLS-PROVENANCE.md).

## Independence and trademarks

The course is not affiliated with, endorsed by or sponsored by the TLA+ Foundation, Microsoft, the creator of TLA+, Informal Systems, or any AI vendor. Names are used only to identify tools and sources. The course uses no third-party logos.

## Original writing

All prose, examples and exercise framings are original. Classic problems (water jugs, two-phase commit, Peterson's algorithm, the alternating bit protocol and others) are written from scratch with the course's own names, structure and constants, and cite their original sources as further reading.

## Disclaimer

Indicogni LLC provides this course as is, for education, without warranty of any kind. Model checking a specification does not establish that any implementation is correct or secure. Readers should not rely on course specs for production or safety-critical systems without independent verification.

AI tools were used to help build this course, including drafting text, writing specs and creating exercises. Indicogni LLC reviews and tests the material, but mistakes can slip through. Corrections are welcome at feedback@indicogni.com.

<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Tools provenance

Every tool the course downloads is pinned in `tools.lock` by URL and SHA-256. The checksum is the control: `scripts/get-tools.sh` and `scripts/get-tools.ps1` discard any download whose SHA-256 differs, and `./tla doctor` checks the jar's SHA-256 before anything runs. Version strings are recorded for people, never trusted by the tools.

## tla2tools.jar (SANY, TLC, the PlusCal translator)

| Field | Value |
|---|---|
| Printed version | `TLC2 Version 2026.11.19.180144 (rev: bc1b506)` |
| Revision | `bc1b506bdcad80bb518bf3776a9161c34ff0fc4c` |
| Upstream tag | `2026.11.15.002146;rolling;v1.8.0` |
| SHA-256 | `fdffef247f563ef6edbfd44958d2a82db79e7564e07cb673262d896353fa6713` |
| Size | 4,510,915 bytes |
| Upstream asset | `tla2tools.jar` on the `v1.8.0` release of github.com/tlaplus/tlaplus, asset updated 2026-11-19T18:05:24Z |
| Licence | MIT (`License.txt` in the jar), with bundled components under Apache-2.0 (Apache Commons Math, with its NOTICE), BSD-3-Clause (JLine) and EPL-2.0 (`META-INF/LICENSE.md`) |

How it was checked, when pinned:

- The printed version is the first line TLC prints with `-tool` (message code 2262).
- The SHA-256 was computed locally and matches the digest GitHub reports for the upstream asset.
- The upstream `v1.8.0` asset is **rolling**: it is replaced in place when upstream publishes a new build. A fresh download from upstream therefore passes the checksum only until upstream moves on.

**The mirror.** Because upstream rolls, the exact jar is published as a release asset of the course repository (release `tools-2026.11.19`), next to its `License.txt`, `META-INF/LICENSE.md`, `CommonsMath-LICENSE.txt`, `CommonsMath-NOTICE.txt` and `jline-LICENSE.txt`, extracted unchanged from the jar. `get-tools` tries the mirror first and upstream second; both must match the pinned SHA-256. Tag protection and immutable releases are on for the course repository. The owner creates this release at publish time (see the checklist in `CONTRIBUTING.md`); until then only the upstream source can succeed.

**Facts verified on this jar** (AUTHORING §11.11), each with the command or class that showed it:

- `\*` comments are accepted in a `.cfg`: every cfg in `scripts/selftest/` starts with `\*` header lines and runs.
- An unspecified primed variable is a TLC error ("Successor state is not completely specified"), not a silent fan-out: seen in the systematic-mutant runs of `./tla mutate`.
- `[]Next` with an action `Next` is a SANY error ("[] followed by action not of form [A]_v").
- `-dumpTrace json`, `-dump dot,actionlabels`, `-coverage`, `-metadir`, `-noGenerateSpecTE`, `-seed`, `-fp`, `-workers` and `-simulate` exist and are used by the engine (`./tla selftest` exercises each).
- SANY prints semantic errors but exits with status 0, so the engine decides parse success from SANY's output, never its exit status.
- TLC message codes come from `tlc2.output.EC` and `tlc2.output.MP`, read by reflection into `generated/tlc-codes.json` (`./tla gen`).
- Telemetry: `util.ExecutionStatisticsCollector` reads `~/.tlaplus/esc.txt`; when its first line is `NO_STATISTICS` it returns before any network access. Without the file it performs a network lookup for an opt-in record. See START.md.

Still to verify by the chapter 14 builder: `TLCGet("stats")` fields in a `-postCondition` run from a separate module (AUTHORING §7.12).

## Eclipse Temurin JDK 21 (optional)

Version `21.0.13.1+2`. `scripts/get-tools.sh --jdk` (Linux, macOS) and `scripts/get-tools.ps1 -Jdk` (Windows x64) download it into `.tools/jdk/`. The JDK is downloaded by each learner, never redistributed by the course. Licence: GPLv2 with the Classpath Exception.

The checksums in `tools.lock` were taken from the `.sha256.txt` files published next to each asset on the adoptium/temurin21-binaries release `jdk-21.0.13.1+2`, at pin time, and are never fetched again at install time. The Linux x64 archive was also downloaded and hashed locally; it matched.

## gitleaks (CI only)

Version `8.30.1`, a pinned binary rather than the GitHub Action (AUTHORING §10). `scripts/get-tools.sh --gitleaks` installs it into `.tools/bin/`. Checksums come from `gitleaks_8.30.1_checksums.txt` on the upstream release; the Linux x64 archive was downloaded and matched. Licence: MIT.

## Upgrading a tool

1. Open a pull request that changes only `tools.lock` and this file: the new URL, version, revision and SHA-256, with how each was checked.
2. For the jar, publish the new mirror release with its licence and notice files first.
3. Run `./tla gen` (it rewrites `generated/tlc-codes.json` from the new jar), `./tla facts`, `./tla labs`, `./tla check --all` and `./tla selftest`, and commit the regenerated `generated/` and `labs/data/`.
4. Review every changed fact: a changed state count is a change in what the course teaches.

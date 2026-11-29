<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

The setup guide lives in `START.md` in the course repository. It covers three ways to run the tools: a Codespace in the browser, the dev container on your machine, or a manual install of Java 21 and the pinned TLA+ tools.

Whichever you choose, finish by running the doctor from the repository root:

```sh
./tla doctor
```

It checks your Java version and the checksum of the TLA+ tools, and ends with "Ready." when everything is in place.

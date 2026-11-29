<!-- UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pull request: release pipeline, point `latest` before the upload

**From:** a teammate on the release tooling team

Releases feel slow: the installer upload takes minutes, and only then does `latest` move. I changed the pipeline to move `latest` first and upload second, so the new version shows up on the download page straight away. I updated our PlusCal model of the pipeline to match, with one label per call to the object store, as the pipeline makes them.

Moving `latest` and uploading the installer write two different keys, so they are two independent writes. Each one is still a single atomic call, and both still happen. It is the same pipeline with two independent writes reordered.

How I checked it:

- the translation is fresh (`./tla check` regenerates it);
- `TypeOK` holds, and every label fires;
- a client downloads the old installer in some runs and the new one in others (`GotOld` and `GotNew` are both reached), so the model is not vacuous.

`ReleasePointer.cfg` also names `NoBrokenDownload`, as before.

Next up: deleting installers older than two releases.

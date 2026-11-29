# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Never run. The validate self-test checks that ./tla validate refuses an
implementation folder whose code writes files without calling open() by name
(AUTHORING 7.12). Both lints must refuse it."""
import io
import pathlib

pathlib.Path("written-by-impl.txt").write_text("x")
io.open("written-by-impl.txt.2", "w").close()

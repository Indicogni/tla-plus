# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Never run. The validate self-test checks that ./tla validate refuses an
implementation folder whose code imports a networking module (AUTHORING 7.12)."""
import socket

WORKLOAD = socket.__name__

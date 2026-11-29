# SPDX-License-Identifier: MIT
$j = if ($env:TLA_JAVA) { $env:TLA_JAVA } else { 'java' }
& $j "-Dtla.root=$PSScriptRoot" (Join-Path $PSScriptRoot 'scripts/Tla.java') @args; exit $LASTEXITCODE

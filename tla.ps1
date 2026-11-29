# SPDX-License-Identifier: MIT
$j = if ($env:TLA_JAVA) { $env:TLA_JAVA } else { 'java' }; $jar = if ($env:TLA_JAR) { $env:TLA_JAR } else { Join-Path $PSScriptRoot '.tools/tla2tools.jar' }
& $j "-Dtla.root=$PSScriptRoot" -cp $jar (Join-Path $PSScriptRoot 'scripts/Tla.java') @args; exit $LASTEXITCODE

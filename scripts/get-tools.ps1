# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
#
# Fetch the pinned tools into .tools\ and check every SHA-256 against tools.lock.
# Nothing is executed from a download before its checksum matches.
#
#   scripts\get-tools.ps1                     tla2tools.jar into .tools\
#   scripts\get-tools.ps1 -Jdk                also Temurin JDK 21 into .tools\jdk\
#   scripts\get-tools.ps1 -TelemetryOptOut    also write NO_STATISTICS to ~\.tlaplus\esc.txt
param([switch]$Jdk, [switch]$TelemetryOptOut)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$root = Split-Path -Parent $PSScriptRoot
$tools = Join-Path $root '.tools'
$lockFile = Join-Path $root 'tools.lock'

function Get-Lock([string]$key) {
    foreach ($line in Get-Content $lockFile) {
        if ($line -match "^\s*$([regex]::Escape($key))\s*=\s*(.+?)\s*$") { return $Matches[1] }
    }
    throw "tools.lock has no $key"
}

function Get-Sha256([string]$path) { (Get-FileHash -Algorithm SHA256 -Path $path).Hash.ToLowerInvariant() }

# Try each URL; keep the first download whose checksum matches.
function Get-Verified([string]$want, [string]$dest, [string[]]$urls) {
    $tmp = "$dest.part"
    foreach ($url in $urls) {
        if (Test-Path $tmp) { Remove-Item $tmp -Force }
        Write-Host "get-tools: downloading $url"
        try { Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $tmp } catch { Write-Warning "download failed, trying the next source"; continue }
        $got = Get-Sha256 $tmp
        if ($got -eq $want) { Move-Item -Force $tmp $dest; Write-Host "get-tools:   SHA-256 ok ($want)"; return $true }
        Write-Warning "SHA-256 mismatch: got $got, tools.lock pins $want; discarded"
    }
    if (Test-Path $tmp) { Remove-Item $tmp -Force }
    return $false
}

New-Item -ItemType Directory -Force -Path $tools | Out-Null

# --- tla2tools.jar ---
$jar = Join-Path $tools 'tla2tools.jar'
$jarSha = Get-Lock 'tla2tools.sha256'
if ((Test-Path $jar) -and ((Get-Sha256 $jar) -eq $jarSha)) {
    Write-Host 'get-tools: tla2tools.jar already present and verified'
} else {
    if (Test-Path $jar) { Remove-Item $jar -Force }
    if (-not (Get-Verified $jarSha $jar @((Get-Lock 'tla2tools.url'), (Get-Lock 'tla2tools.upstream')))) {
        throw 'no source served a tla2tools.jar matching tools.lock. The upstream asset is rolling; the course mirror is the stable source. See TOOLS-PROVENANCE.md.'
    }
}

# --- Temurin JDK 21 (Windows x64) ---
if ($Jdk) {
    $sum = Get-Lock 'jdk.windows-x64.sha256'
    $jdkDir = Join-Path $tools 'jdk'
    $marker = Join-Path $jdkDir '.sha256'
    if ((Test-Path $marker) -and ((Get-Content $marker) -eq $sum)) {
        Write-Host "get-tools: JDK $(Get-Lock 'jdk.version') already present"
    } else {
        $zip = Join-Path $tools 'jdk.zip'
        if (-not (Get-Verified $sum $zip @((Get-Lock 'jdk.windows-x64.url')))) { throw 'the JDK download did not match tools.lock' }
        $unpack = Join-Path $tools 'jdk.unpack'
        foreach ($d in @($jdkDir, $unpack)) { if (Test-Path $d) { Remove-Item -Recurse -Force $d } }
        Expand-Archive -Path $zip -DestinationPath $unpack
        $top = Get-ChildItem -Directory $unpack | Select-Object -First 1
        Move-Item $top.FullName $jdkDir
        Remove-Item -Recurse -Force $unpack, $zip
        Set-Content -NoNewline -Path $marker -Value $sum
        Write-Host "get-tools: JDK $(Get-Lock 'jdk.version') unpacked into .tools\jdk\"
    }
    Write-Host "get-tools: use it with: `$env:TLA_JAVA = '$jdkDir\bin\java.exe'"
}

# --- TLC telemetry opt-out (START.md explains it) ---
if ($TelemetryOptOut) {
    $dir = Join-Path $HOME '.tlaplus'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Set-Content -Path (Join-Path $dir 'esc.txt') -Value 'NO_STATISTICS'
    Write-Host 'get-tools: wrote NO_STATISTICS to ~\.tlaplus\esc.txt'
}

Write-Host 'get-tools: done. Next: .\tla.ps1 doctor'

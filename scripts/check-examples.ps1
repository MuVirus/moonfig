#!/usr/bin/env pwsh
# Windows counterpart of scripts/check-examples.sh: run every example and compare
# its stdout with the output block in its README.
#
# The README block starts at `<!-- example-output -->` and is the first fenced
# block after it. Keep this in parity with check-examples.sh; change both together.
[CmdletBinding()]
param()

$root = Split-Path -Parent $PSScriptRoot
$moon = (Get-Command moon -ErrorAction Stop).Source
$enc = New-Object System.Text.UTF8Encoding($false)
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("moonfig-examples-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp -Force | Out-Null
$status = 0

try {
  foreach ($dir in Get-ChildItem -LiteralPath (Join-Path $root 'examples') -Directory) {
    $name = $dir.Name
    if (-not (Test-Path -LiteralPath (Join-Path $dir.FullName 'main.mbt'))) { continue }

    $readme = Join-Path $dir.FullName 'README.md'
    if (-not (Test-Path -LiteralPath $readme)) {
      [Console]::Error.WriteLine("missing $readme")
      $status = 1
      continue
    }

    $lines = [System.IO.File]::ReadAllLines($readme, $enc)
    $expectedLines = New-Object System.Collections.Generic.List[string]
    $found = $false
    $opened = $false
    foreach ($line in $lines) {
      if (-not $found) {
        if ($line -match '<!-- example-output -->') { $found = $true }
        continue
      }
      if (-not $opened) {
        if ($line.StartsWith('```')) { $opened = $true }
        continue
      }
      if ($line.StartsWith('```')) { break }
      $expectedLines.Add($line)
    }
    if ($expectedLines.Count -eq 0) {
      [Console]::Error.WriteLine("$readme`: missing output block after <!-- example-output -->")
      $status = 1
      continue
    }
    $expected = (($expectedLines -join "`n")).TrimEnd("`n")

    $outFile = Join-Path $tmp "$name.out"
    $errFile = Join-Path $tmp "$name.err"
    if ($name -eq 'multi_source') {
      $argList = @('run', 'examples/multi_source', '--', '--log-level=debug')
    } else {
      $argList = @('run', "examples/$name")
    }
    $proc = Start-Process -FilePath $moon -ArgumentList $argList -WorkingDirectory $root `
      -NoNewWindow -Wait -PassThru -RedirectStandardOutput $outFile -RedirectStandardError $errFile
    if (Test-Path -LiteralPath $errFile) {
      $errText = [System.IO.File]::ReadAllText($errFile, $enc)
      if ($errText) { [Console]::Error.Write($errText) }
    }
    if ($proc.ExitCode -ne 0) {
      [Console]::Error.WriteLine("examples/$name`: run failed")
      $status = 1
      continue
    }

    $actual = ([System.IO.File]::ReadAllText($outFile, $enc)).Replace("`r`n", "`n").Replace("`r", "`n").TrimEnd("`n")
    if ($actual -ne $expected) {
      Write-Host "--- README ($name)"
      Write-Host $expected
      Write-Host "+++ actual ($name)"
      Write-Host $actual
      $status = 1
    }
  }
} finally {
  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

if ($status -eq 0) { Write-Host 'example output: ok' }
exit $status

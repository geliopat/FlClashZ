param([string]$Bundle = '', [switch]$RequireExistingConsent, [switch]$KeepRunning)
$ErrorActionPreference = 'Stop'
if (!$Bundle) {
  $Bundle = @('build/windows/x64/runner/Release', 'build/windows/runner/Release') |
    Where-Object { Test-Path (Join-Path $_ 'FlClashZ.exe') } | Select-Object -First 1
}
if (!$Bundle) { throw 'Windows Release bundle not found' }
$Bundle = (Resolve-Path $Bundle).Path
foreach ($name in @('FlClashZ.exe', 'FlClashCore.exe', 'FlClashZHelperService.exe', 'flutter_windows.dll', 'manifest.json', 'data/app.so', 'data/icudtl.dat', 'zapret/winws2.exe', 'zapret/lua/blobs.lua', 'zapret/lua/zapret-lib.lua', 'zapret/lua/zapret-antidpi.lua', 'zapret/integrity.json')) {
  if (!(Test-Path (Join-Path $Bundle $name))) { throw "Missing bundle component: $name" }
}
foreach ($retired in @('zapret/winws.exe', 'zapret/winws2-split.exe')) {
  if (Test-Path (Join-Path $Bundle $retired)) { throw "Retired DPI engine is still packaged: $retired" }
}
$flowsealProfiles = @(Get-ChildItem -LiteralPath (Join-Path $Bundle 'zapret/strategies/flowseal2') -File -Filter 'general*.bat')
# 24, not 26: Flowseal 2.0.0 dropped `general (YouTube WS).bat` and
# `general (YouTube WS2).bat`, and the staging script counts the same 24.
if ($flowsealProfiles.Count -ne 24) { throw "Expected 24 Flowseal 2 profiles, found $($flowsealProfiles.Count)" }
# A test compiled directly with Cargo is not evidence about the shipped Helper.
# Verify the executable from this exact bundle using a genuine signed release.
if ($env:FLCLASHZ_PACKAGED_CORE_MANIFEST) {
  $manifest = (Resolve-Path -LiteralPath $env:FLCLASHZ_PACKAGED_CORE_MANIFEST).Path
  $helper = Join-Path $Bundle 'FlClashZHelperService.exe'
  $tampered = Join-Path $env:RUNNER_TEMP ("flclashz-tampered-" + [guid]::NewGuid() + ".json")
  try {
    $data = Get-Content -LiteralPath $manifest -Raw | ConvertFrom-Json
    $data.sha256 = ('0' * 64)
    [IO.File]::WriteAllText($tampered, ($data | ConvertTo-Json -Compress))
    # Keep native diagnostics out of the success stream used by -KeepRunning.
    & $helper --verify-core-release-manifest $tampered | Out-Host
    if ($LASTEXITCODE -eq 0) { throw 'Packaged Helper accepted a modified core manifest' }
  } finally {
    Remove-Item -LiteralPath $tampered -Force -ErrorAction SilentlyContinue
  }
  # Leave the successful official verification as the last native exit code.
  & $helper --verify-core-release-manifest $manifest | Out-Host
  if ($LASTEXITCODE -ne 0) { throw 'Packaged Helper cannot authenticate the official core manifest' }
  Write-Host 'Packaged Helper verified the official core manifest and rejected tampering.'
}
# The Windows path provider derives the app data subdirectory from these
# version resource values. Reject an accidental upstream identity.
$versionInfo = (Get-Item -LiteralPath (Join-Path $Bundle 'FlClashZ.exe')).VersionInfo
if ($versionInfo.LegalCopyright -notmatch 'sweetyyoba\.com') { throw 'Unexpected copyright resource' }
if ($versionInfo.CompanyName -ne 'sweetyyoba.com' -or $versionInfo.ProductName -ne 'clashz') {
  throw "Unexpected application data identity: $($versionInfo.CompanyName)/$($versionInfo.ProductName)"
}
$marker = Join-Path $env:RUNNER_TEMP ("flclashz-smoke-" + [guid]::NewGuid() + ".txt")
$previous = $env:FLCLASHZ_SMOKE_MARKER
$previousConsent = $env:FLCLASH_ACCEPT_DISCLAIMER
if ($RequireExistingConsent) {
  $consent = Join-Path $env:APPDATA 'sweetyyoba.com\clashz\disclaimer.accepted'
  if (!(Test-Path -LiteralPath $consent) -or (Get-Content -LiteralPath $consent -Raw).Trim() -ne '1') { throw 'Expected consent from previous portable launch' }
  Remove-Item Env:FLCLASH_ACCEPT_DISCLAIMER -ErrorAction SilentlyContinue
} else {
  $env:FLCLASH_ACCEPT_DISCLAIMER = '1'
}
$env:FLCLASHZ_SMOKE_MARKER = $marker
$process = $null
try {
  $process = Start-Process -FilePath (Join-Path $Bundle 'FlClashZ.exe') -ArgumentList '--ci-smoke-test' -WorkingDirectory $Bundle -PassThru
  $deadline = [DateTime]::UtcNow.AddSeconds(90)
  while ([DateTime]::UtcNow -lt $deadline) {
    $process.Refresh()
    if ($process.HasExited) { throw "Application exited before startup acknowledgement: $($process.ExitCode)" }
    if (Test-Path -LiteralPath $marker) {
      # The acknowledgement is written after a rendered frame. A partial
      # write is not a valid acknowledgement; allow the next polling cycle.
      $actual = $null
      try { $actual = Get-Content -LiteralPath $marker -Raw | ConvertFrom-Json } catch {}
      if (!$actual -or $actual.status -ne 'first-frame-ok') {
        Start-Sleep -Milliseconds 500
        continue
      }
      $appHome = Join-Path $env:APPDATA 'sweetyyoba.com\clashz'
      $cache = Join-Path $env:LOCALAPPDATA 'sweetyyoba.com\clashz'
      $expected = @{
        home = $appHome
        cache = $cache
        preferences = (Join-Path $appHome 'shared_preferences.json')
        database = (Join-Path $appHome 'database.sqlite')
        config = (Join-Path $appHome 'config.yaml')
        profiles = (Join-Path $appHome 'profiles')
        providers = (Join-Path $appHome 'providers')
        scripts = (Join-Path $appHome 'scripts')
        lock = (Join-Path $appHome 'FlClash.lock')
        coreCli = (Join-Path $appHome 'core-cli.json')
      }
      foreach ($key in $expected.Keys) {
        if ($actual.$key -ne $expected[$key]) {
          throw "Incorrect resolved data path ($key): $($actual.$key); expected $($expected[$key])"
        }
      }
      if (!(Test-Path -LiteralPath $appHome -PathType Container) -or
          !(Test-Path -LiteralPath $cache -PathType Container)) {
        throw 'Resolved application data directories do not exist'
      }
      $consent = Join-Path $appHome 'disclaimer.accepted'
      if (!(Test-Path -LiteralPath $consent) -or (Get-Content -LiteralPath $consent -Raw).Trim() -ne '1') {
        Start-Sleep -Milliseconds 500
        continue
      }
      Write-Host 'Roaming and Local AppData paths and persisted consent passed'
      Start-Sleep -Seconds 3
      $process.Refresh()
      if ($process.HasExited) { throw 'Application exited after its first frame' }
      Write-Host 'Windows startup and first Flutter frame passed'
      if ($KeepRunning) {
        $runningProcess = $process
        $process = $null
        return $runningProcess
      }
      return
    }
    Start-Sleep -Milliseconds 500
  }
  throw 'Timed out waiting for the first Flutter frame'
} finally {
  if ($process) {
    $process.Refresh()
    if (!$process.HasExited) { Stop-Process -Id $process.Id -Force -ErrorAction SilentlyContinue }
    $process.Dispose()
  }
  # A standalone portable launch registers the Helper service as a
  # bootstrap side effect (ensureHelperReady in lib/bootstrap.dart), and
  # Windows keeps the service running after the app process is killed.
  # The installer test that follows demands a clean machine, so undo the
  # side effect here. With -KeepRunning the app belongs to the caller and
  # its service lifecycle is the caller's, so leave it alone.
  if (!$KeepRunning) {
    $helper = Get-CimInstance -ClassName Win32_Service -Filter "Name='FlClashZHelperService'" -ErrorAction SilentlyContinue
    if ($null -ne $helper) {
      Write-Host 'Removing the Helper service the portable launch registered'
      & sc.exe stop FlClashZHelperService | Out-Null
      # sc.exe stop is asynchronous; retry the delete until the SCM has
      # fully stopped the service or the deadline passes.
      $deadline = [DateTime]::UtcNow.AddSeconds(15)
      do {
        & sc.exe delete FlClashZHelperService | Out-Null
        if ($null -eq (Get-CimInstance -ClassName Win32_Service -Filter "Name='FlClashZHelperService'" -ErrorAction SilentlyContinue)) { break }
        Start-Sleep -Milliseconds 500
      } while ([DateTime]::UtcNow -lt $deadline)
      if ($null -ne (Get-CimInstance -ClassName Win32_Service -Filter "Name='FlClashZHelperService'" -ErrorAction SilentlyContinue)) {
        throw 'FlClashZ Helper service survived the portable smoke cleanup'
      }
    }
  }
  if (Test-Path $marker) { Remove-Item -LiteralPath $marker -Force }
  $env:FLCLASHZ_SMOKE_MARKER = $previous
  $env:FLCLASH_ACCEPT_DISCLAIMER = $previousConsent
}

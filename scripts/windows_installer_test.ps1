param([string]$Installer = 'dist/FlClashZ-windows-amd64-setup.exe')
$ErrorActionPreference = 'Stop'
$Installer = (Resolve-Path -LiteralPath $Installer).Path
$root = Join-Path $env:RUNNER_TEMP ("flclashz-install-" + [guid]::NewGuid())
$target = Join-Path $root 'FlClashZ'
$foreign = Join-Path $root 'FlClashX'
$oldKey = 'HKCU:\Software\Classes\flclashx'
$runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$oldUninstall = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\D915C0D1-2F5B-4676-97D5-6D55F3EF45A4_is1'
$ownKey = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\A1E719DB-1597-4C0E-AC89-05BBED14D43D_is1'
$service = 'FlClashXHelperService'
$ownService = 'FlClashZHelperService'
$created = @()
$uninstaller = $null
$liveApp = $null
$ownCore = $null
$foreignCore = $null
$driverLock = $null
$deferredFixture = $false
function Assert([bool]$condition, [string]$message) {
  if (!$condition) { throw $message }
}
function GetOwnHelperService {
  Get-CimInstance -ClassName Win32_Service -Filter "Name='$ownService'" -ErrorAction SilentlyContinue
}
function WaitForOwnHelperService([string]$stage) {
  $deadline = [DateTime]::UtcNow.AddSeconds(35)
  do {
    $record = GetOwnHelperService
    if ($null -ne $record -and $record.State -eq 'Running') {
      $expectedPath = Join-Path $target 'FlClashZHelperService.exe'
      Assert ($record.StartMode -eq 'Auto') "Helper service is not configured for automatic startup after ${stage}: $($record.StartMode)"
      Assert ($record.PathName.IndexOf($expectedPath, [StringComparison]::OrdinalIgnoreCase) -ge 0) "Helper service points outside the installed bundle after ${stage}: $($record.PathName)"
      return
    }
    Start-Sleep -Milliseconds 500
  } while ([DateTime]::UtcNow -lt $deadline)
  $state = if ($null -eq $record) { 'missing' } else { $record.State }
  throw "Helper service did not reach Running during $stage (state: $state)"
}
function WaitForOwnHelperServiceRemoval {
  $deadline = [DateTime]::UtcNow.AddSeconds(15)
  do {
    if ($null -eq (GetOwnHelperService)) { return }
    Start-Sleep -Milliseconds 500
  } while ([DateTime]::UtcNow -lt $deadline)
  throw 'FlClashZ Helper service survived uninstall'
}
function CheckForeign {
  Assert ((Get-Content -LiteralPath (Join-Path $foreign 'FlClashX.exe') -Raw) -eq 'foreign') 'Foreign executable changed'
  Assert ((Get-Item -LiteralPath "$oldKey\shell\open\command").GetValue('') -eq ('"' + (Join-Path $foreign 'FlClashX.exe') + '" "%1"')) 'Foreign protocol changed'
  Assert ((Get-ItemPropertyValue -LiteralPath $runKey -Name FlClashX) -eq (Join-Path $foreign 'FlClashX.exe')) 'Foreign autostart changed'
  Assert ((Get-ItemPropertyValue -LiteralPath $oldUninstall -Name DisplayName) -eq 'FlClashX') 'Foreign uninstall entry changed'
  Assert ($null -ne (Get-Service -Name $service -ErrorAction SilentlyContinue)) 'Foreign service deleted'
}
try {
  Assert (!(Test-Path $oldKey)) 'X protocol already exists'
  Assert (!(Test-Path $oldUninstall)) 'X uninstall entry already exists'
  Assert ($null -eq (Get-Service -Name $service -ErrorAction SilentlyContinue)) 'X service already exists'
  Assert ($null -eq (GetOwnHelperService)) 'FlClashZ Helper service already exists'
  New-Item -ItemType Directory -Path $foreign -Force | Out-Null
  [IO.File]::WriteAllText((Join-Path $foreign 'FlClashX.exe'), 'foreign')
  New-Item -Path "$oldKey\shell\open\command" -Force | Out-Null
  $created += 'protocol'
  Set-Item -LiteralPath "$oldKey\shell\open\command" -Value ('"' + (Join-Path $foreign 'FlClashX.exe') + '" "%1"')
  New-Item -Path $runKey -Force | Out-Null
  Assert ($null -eq (Get-ItemProperty -LiteralPath $runKey -Name FlClashX -ErrorAction SilentlyContinue)) 'X autostart already exists'
  New-ItemProperty -LiteralPath $runKey -Name FlClashX -Value (Join-Path $foreign 'FlClashX.exe') | Out-Null
  $created += 'run'
  New-Item -Path $oldUninstall -Force | Out-Null
  $created += 'uninstall'
  New-ItemProperty -LiteralPath $oldUninstall -Name DisplayName -Value 'FlClashX' | Out-Null
  New-ItemProperty -LiteralPath $oldUninstall -Name InstallLocation -Value $foreign | Out-Null
  New-Service -Name $service -BinaryPathName ('"' + (Join-Path $foreign 'FlClashX.exe') + '"') -StartupType Manual | Out-Null
  $created += 'service'

  $log = Join-Path $root 'install.log'
  $process = Start-Process -FilePath $Installer -ArgumentList @('/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART',"/DIR=""$target""","/LOG=""$log""") -Wait -PassThru
  if ($process.ExitCode -ne 0) { Get-Content $log -ErrorAction SilentlyContinue; throw "Installer exit code: $($process.ExitCode)" }
  $uninstaller = Join-Path $target 'unins000.exe'
  Assert (Test-Path -LiteralPath $uninstaller) 'Uninstaller missing'
  Assert (Test-Path $ownKey) 'FlClashZ uninstall entry missing'
  foreach ($scheme in @('flclashz','clashz')) {
    $command = (Get-Item -LiteralPath "HKLM:\Software\Classes\$scheme\shell\open\command").GetValue('')
    Assert ($command -eq ('"' + (Join-Path $target 'FlClashZ.exe') + '" "%1"')) "Wrong handler: $scheme"
  }
  CheckForeign
  $smokeOutput = @(& "$PSScriptRoot/windows_smoke_test.ps1" -Bundle $target -RequireExistingConsent -KeepRunning)
  # Retain the process for cleanup even if the smoke output contract regresses.
  $liveApp = $smokeOutput | Where-Object { $_ -is [System.Diagnostics.Process] } | Select-Object -First 1
  Assert ($smokeOutput.Count -eq 1 -and $smokeOutput[0] -is [System.Diagnostics.Process]) '-KeepRunning must return exactly one Process object'
  Assert ($null -ne $liveApp -and !$liveApp.HasExited) 'App must be running before upgrade'
  WaitForOwnHelperService 'fresh install'

  # Simulate files and user lists left by a pre-Flowseal-2 installation.
  $zapretLists = Join-Path $target 'zapret\lists'
  $userListFixtures = @{
    'list-general-user.txt' = '# keep custom general entries' + [Environment]::NewLine + 'user.example'
    'list-exclude-user.txt' = '# keep custom exclusions' + [Environment]::NewLine + 'exclude.example'
    'ipset-exclude-user.txt' = '# keep custom IP exclusions' + [Environment]::NewLine + '203.0.113.7'
  }
  foreach ($entry in $userListFixtures.GetEnumerator()) {
    [IO.File]::WriteAllText((Join-Path $zapretLists $entry.Key), $entry.Value)
  }
  foreach ($legacyName in @('winws.exe', 'winws2-split.exe')) {
    [IO.File]::WriteAllText((Join-Path $target "zapret\$legacyName"), 'legacy-engine-fixture')
  }

  $ownProbeDir = Join-Path $target 'upgrade-probe'
  New-Item -ItemType Directory -Path $ownProbeDir -Force | Out-Null
  Copy-Item "$env:SystemRoot\System32\ping.exe" (Join-Path $ownProbeDir 'FlClashCore.exe')
  Copy-Item "$env:SystemRoot\System32\ping.exe" (Join-Path $foreign 'FlClashCore.exe')
  $ownCore = Start-Process (Join-Path $ownProbeDir 'FlClashCore.exe') -ArgumentList '-t','127.0.0.1' -WindowStyle Hidden -PassThru
  $foreignCore = Start-Process (Join-Path $foreign 'FlClashCore.exe') -ArgumentList '-t','127.0.0.1' -WindowStyle Hidden -PassThru
  Start-Sleep -Seconds 1
  Assert (!$ownCore.HasExited -and !$foreignCore.HasExited) 'Process probes must be running'
  # Reproduce the in-use identical driver case: reads are allowed, delete
  # and writes are denied. The upgrade must leave the exact file untouched.
  $driverPath = Join-Path $target 'zapret\WinDivert64.sys'
  $driverHash = (Get-FileHash -LiteralPath $driverPath -Algorithm SHA256).Hash
  $driverLock = [IO.File]::Open($driverPath, [IO.FileMode]::Open,
    [IO.FileAccess]::Read, [IO.FileShare]::Read)
  $upgradeLog = Join-Path $root 'upgrade.log'
  $process = Start-Process -FilePath $Installer -ArgumentList @('/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART',"/DIR=""$target""","/LOG=""$upgradeLog""") -Wait -PassThru
  if ($process.ExitCode -ne 0) { Get-Content $upgradeLog -ErrorAction SilentlyContinue; throw "Upgrade exit code: $($process.ExitCode)" }
  $driverLock.Dispose(); $driverLock = $null
  Assert ((Get-FileHash -LiteralPath $driverPath -Algorithm SHA256).Hash -eq $driverHash) 'Identical driver changed'
  Assert ((Get-Content -LiteralPath $upgradeLog -Raw).Contains('WinDivert64.sys matches bundled SHA-256')) 'Driver preservation was not exercised'
  Assert (!(Test-Path -LiteralPath (Join-Path $target 'zapret\driver-restart.sha256'))) 'Identical driver must not request a restart'
  foreach ($legacyName in @('winws.exe', 'winws2-split.exe')) {
    $legacyPath = Join-Path $target "zapret\$legacyName"
    Assert (!(Test-Path -LiteralPath $legacyPath)) "Retired engine survived upgrade: $legacyName"
  }
  foreach ($entry in $userListFixtures.GetEnumerator()) {
    $actual = Get-Content -LiteralPath (Join-Path $zapretLists $entry.Key) -Raw
    Assert ($actual -eq $entry.Value) "User-managed list was overwritten during upgrade: $($entry.Key)"
  }
  $liveApp.Refresh(); $ownCore.Refresh(); $foreignCore.Refresh()
  Assert ($liveApp.HasExited) 'Running application survived upgrade'
  Assert ($ownCore.HasExited) 'Owned orphan Core survived upgrade'
  Assert (!$foreignCore.HasExited) 'Foreign Core was terminated by upgrade'
  CheckForeign
  WaitForOwnHelperService 'upgrade'
  & "$PSScriptRoot/windows_smoke_test.ps1" -Bundle $target -RequireExistingConsent
  Remove-Item -LiteralPath $ownProbeDir -Recurse -Force
  $process = Start-Process -FilePath $uninstaller -ArgumentList @('/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART') -Wait -PassThru
  Assert ($process.ExitCode -eq 0) "Uninstaller exit code: $($process.ExitCode)"
  $uninstaller = $null
  Assert (!(Test-Path $ownKey)) 'FlClashZ uninstall key survived'
  Assert (!(Test-Path (Join-Path $target 'FlClashZ.exe'))) 'FlClashZ executable survived'
  Assert (!(Test-Path 'HKLM:\Software\Classes\flclashz')) 'FlClashZ handler survived'
  Assert (!(Test-Path 'HKLM:\Software\Classes\clashz')) 'ClashZ handler survived'
  WaitForOwnHelperServiceRemoval
  CheckForeign
  Write-Host 'Installer and uninstaller passed; FlClashX sentinels preserved.'

  # A real pending rename persists until reboot. Exercise it only on a
  # disposable hosted runner, never on a developer or self-hosted machine.
  if ($env:GITHUB_ACTIONS -eq 'true' -and $env:RUNNER_ENVIRONMENT -eq 'github-hosted') {
    $deferredTarget = Join-Path $root 'DeferredUpgrade'
    $deferredLog = Join-Path $root 'deferred.log'
    $args = @('/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART',
      '/RESTARTEXITCODE=3010',"/DIR=""$deferredTarget""")
    $process = Start-Process -FilePath $Installer -ArgumentList $args -Wait -PassThru
    Assert ($process.ExitCode -eq 0) 'Deferred fixture installation failed'
    $driver = Join-Path $deferredTarget 'zapret\WinDivert64.sys'
    $expected = (Get-FileHash -LiteralPath $driver -Algorithm SHA256).Hash
    # Do not load or register a fake kernel driver; only simulate its file lock.
    [IO.File]::WriteAllText($driver, 'old test driver')
    $driverLock = [IO.File]::Open($driver, [IO.FileMode]::Open,
      [IO.FileAccess]::Read, [IO.FileShare]::Read)
    $deferredFixture = $true
    $process = Start-Process -FilePath $Installer -ArgumentList ($args + "/LOG=""$deferredLog""") -Wait -PassThru
    if ($process.ExitCode -ne 3010) { Get-Content $deferredLog -ErrorAction SilentlyContinue }
    Assert ($process.ExitCode -eq 3010) 'Locked changed driver must finish setup with restart requested'
    $driverLock.Dispose(); $driverLock = $null
    $marker = Join-Path $deferredTarget 'zapret\driver-restart.sha256'
    Assert ((Get-Content -LiteralPath $marker -Raw).Trim() -eq $expected) 'Wrong pending driver SHA-256'
    Assert ((Get-Content -LiteralPath $driver -Raw) -eq 'old test driver') 'Locked driver changed before reboot'
    $pending = (Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name PendingFileRenameOperations).PendingFileRenameOperations
    Assert (@($pending | Where-Object { $_ -and $_.EndsWith($driver, [StringComparison]::OrdinalIgnoreCase) }).Count -gt 0) 'No queued replacement for the driver'
    CheckForeign
    Write-Host 'Deferred driver replacement queued; fixture retained until hosted runner disposal.'
  }
} finally {
  if ($driverLock) { $driverLock.Dispose() }
  if ($null -ne (GetOwnHelperService)) {
    & sc.exe stop $ownService | Out-Null
    & sc.exe delete $ownService | Out-Null
  }
  foreach ($probe in @($liveApp, $ownCore, $foreignCore)) {
    if ($probe -is [System.Diagnostics.Process]) {
      $probe.Refresh()
      if (!$probe.HasExited) { Stop-Process -Id $probe.Id -Force -ErrorAction SilentlyContinue }
      $probe.Dispose()
    }
  }
  if ($uninstaller -and (Test-Path -LiteralPath $uninstaller)) {
    Start-Process -FilePath $uninstaller -ArgumentList @('/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART') -Wait
  }
  if ('service' -in $created) { & sc.exe delete $service | Out-Null }
  if ('protocol' -in $created) { Remove-Item -LiteralPath $oldKey -Recurse -Force -ErrorAction SilentlyContinue }
  if ('run' -in $created) { Remove-ItemProperty -LiteralPath $runKey -Name FlClashX -ErrorAction SilentlyContinue }
  if ('uninstall' -in $created) { Remove-Item -LiteralPath $oldUninstall -Recurse -Force -ErrorAction SilentlyContinue }
  if (!$deferredFixture -and (Test-Path -LiteralPath $root)) { Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue }
}

# Run in a dedicated Windows test VM. With -Launch the script starts the GUI
# itself, so the sampled PID is bound to the hashed executable by construction;
# otherwise no processes are started or stopped.
param(
  [Parameter(Mandatory)][ValidatePattern('^v?[0-9]+\.[0-9]+\.[0-9]+(-dev)?$')] [string]$Version,
  [Parameter(Mandatory)][ValidatePattern('^[0-9a-fA-F]{40}$')] [string]$Commit,
  [int]$GuiPid,
  [Parameter(Mandatory)][string]$Scenario,
  [Parameter(Mandatory)][string]$Output,
  [string]$WorkloadId = '',
  [ValidateRange(10,1800)][int]$Seconds = 60,
  [ValidateRange(250,10000)][int]$IntervalMs = 1000,
  # An installed build often runs at a higher integrity level than the shell
  # taking the sample, and then Process.Path, MainModule and Win32_Process
  # ExecutablePath all come back empty. The bundle is then named by hand and
  # the processes by PID, the executable is hashed and versioned from disk,
  # and every row says the link is unverified rather than pretending it was
  # checked through the process.
  [string]$BundleDir = '',
  [int[]]$IncludePids = @(),
  # Start the GUI from -BundleDir and sample the process this script created:
  # the PID-to-executable link is proven by construction, not read through the
  # process. The launched process is stopped when sampling ends.
  [switch]$Launch
)
$ErrorActionPreference = 'Stop'
# Numbers must not depend on the shell locale: a ru-RU reader turns 3.8141 into
# 3,8141 and every downstream parser has to guess. Invariant from the first row.
[System.Threading.Thread]::CurrentThread.CurrentCulture = [System.Globalization.CultureInfo]::InvariantCulture
if (!$Launch -and $GuiPid -le 0) {
  throw '-GuiPid is required unless -Launch starts the GUI itself'
}
$launched = $null
if ($Launch) {
  if (!$BundleDir) { throw '-Launch needs -BundleDir naming the install directory' }
  $bundleRoot = (Resolve-Path -LiteralPath $BundleDir).Path
  $launchPath = Join-Path $bundleRoot 'FlClashZ.exe'
  if (!(Test-Path -LiteralPath $launchPath -PathType Leaf)) { throw "No FlClashZ.exe under $bundleRoot" }
  $launched = Start-Process -FilePath $launchPath -PassThru
  $GuiPid = $launched.Id
}
$gui = Get-Process -Id $GuiPid
if ($gui.ProcessName -ne 'FlClashZ') { throw 'Select the exact FlClashZ GUI PID' }
$pathVerified = [bool]$gui.Path
if (!$pathVerified) {
  if (!$BundleDir) {
    throw ('Process ' + $GuiPid + ' exposes no executable path from this shell; ' +
      'pass -BundleDir with the install directory and -IncludePids with the PIDs to sample')
  }
  $bundle = (Resolve-Path -LiteralPath $BundleDir).Path
  $guiPath = Join-Path $bundle 'FlClashZ.exe'
  if (!(Test-Path -LiteralPath $guiPath -PathType Leaf)) { throw "No FlClashZ.exe under $bundle" }
} else {
  $bundle = Split-Path -Parent $gui.Path
  $guiPath = $gui.Path
}
$guiStart = $gui.StartTime.Ticks
$gui.Dispose()
if (!(Test-Path -LiteralPath $guiPath -PathType Leaf)) { throw "No executable at $guiPath" }
$hash = (Get-FileHash -LiteralPath $guiPath -Algorithm SHA256).Hash
$versionInfo = (Get-Item -LiteralPath $guiPath).VersionInfo
$targets = @($IncludePids | Where-Object { $_ -gt 0 })
if ($targets -notcontains $GuiPid) { $targets = @($GuiPid) + $targets }
$targets = @($targets | Select-Object -Unique)
$names = @{'FlClashZ'='GUI';'FlClashCore'='Mihomo';'FlClashZHelperService'='Helper';'winws'='Zapret';'winws2'='Zapret'}
$cpuCount = [int](Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors
if ($cpuCount -lt 1) { throw 'Unable to determine machine logical processor count' }
$prev = @{}
$rows = [Collections.Generic.List[object]]::new()
$clock = [Diagnostics.Stopwatch]::StartNew()
$sampleCount = 0
$readFailures = 0
while ($clock.Elapsed.TotalSeconds -lt $Seconds) {
  $sampleCount++
  $guiSeen = $false
  foreach ($process in $(if ($pathVerified) {
        Get-Process -Name @($names.Keys) -ErrorAction SilentlyContinue
      } else {
        foreach ($target in $targets) { Get-Process -Id $target -ErrorAction SilentlyContinue }
      })) {
    try {
      if (!$pathVerified) {
        if (!$process -or $process.ProcessName -notin $names.Keys) { continue }
      } elseif (!$process.Path -or !$process.Path.StartsWith($bundle + '\', [StringComparison]::OrdinalIgnoreCase)) {
        continue
      }
      if ($process.ProcessName -eq 'FlClashZ' -and $process.Id -ne $GuiPid) { continue }
      $start = $process.StartTime.Ticks
      if ($process.Id -eq $GuiPid -and $start -ne $guiStart) {
        throw 'GUI PID was reused'
      }
      $identity = "$($process.Id):$start"
      $cpu = $process.TotalProcessorTime.TotalSeconds
      $at = $clock.Elapsed.TotalSeconds
      $previous = $prev[$identity]
      $percent = $null
      if ($previous -and $at -gt $previous.At -and $cpu -ge $previous.Cpu) {
        $percent = 100 * ($cpu - $previous.Cpu) / ($at - $previous.At) / $cpuCount
      }
      $prev[$identity] = @{At=$at;Cpu=$cpu}
      $rows.Add([pscustomobject]@{
        version=$Version;commit=$Commit;guiSha256=$hash;scenario=$Scenario;workloadId=$WorkloadId
        sample=$sampleCount;seconds=[Math]::Round($at,3);component=$names[$process.ProcessName];pid=$process.Id;processStartTicks=$start;processPathVerified=$pathVerified
        cpuPercentOfMachine=$percent;workingSetBytes=$process.WorkingSet64;privateBytes=$process.PrivateMemorySize64
      })
      if ($process.Id -eq $GuiPid) { $guiSeen = $true }
    } catch {
      # A service may exit between enumeration and reading. Do not invent zeroes.
      $readFailures++
    } finally { $process.Dispose() }
  }
  if (!$guiSeen) { throw 'Selected GUI disappeared or could not be sampled; repeat this scenario' }
  $remainingMs = [Math]::Ceiling(($Seconds - $clock.Elapsed.TotalSeconds) * 1000)
  if ($remainingMs -gt 0) { Start-Sleep -Milliseconds ([int][Math]::Min($IntervalMs, $remainingMs)) }
}
$clock.Stop()
if ($launched) {
  # The process this script started is done; leave nothing of it behind. If a
  # check below throws, the launched GUI is already gone with it.
  Stop-Process -Id $launched.Id -Force -ErrorAction SilentlyContinue
}
if (@($rows | Where-Object { $_.component -eq 'GUI' -and $null -ne $_.cpuPercentOfMachine }).Count -lt 1) { throw 'No comparable GUI CPU intervals' }
if ((Get-FileHash -LiteralPath $guiPath -Algorithm SHA256).Hash -ne $hash) { throw 'GUI executable changed during sampling' }
$rows | Export-Csv -LiteralPath $Output -NoTypeInformation -Encoding UTF8
$os = Get-CimInstance Win32_OperatingSystem
$cpuInfo = Get-CimInstance Win32_Processor
[pscustomobject]@{
  version=$Version;commit=$Commit;scenario=$Scenario;guiSha256=$hash;workloadId=$WorkloadId
  fileVersion=$versionInfo.FileVersion;productVersion=$versionInfo.ProductVersion
  bundle=$bundle;guiPath=$guiPath;processPathVerified=$pathVerified;sampledPids=$targets
  pidBinding=$(if ($launched) { 'launched-by-script' } elseif ($pathVerified) { 'process-path' } else { 'bundle-dir' })
  os=$os.Caption;osBuild=$os.BuildNumber;cpu=@($cpuInfo.Name);logicalProcessors=$cpuCount
  memoryBytes=[long]$os.TotalVisibleMemorySize * 1024
  durationSeconds=$Seconds;actualDurationSeconds=[Math]::Round($clock.Elapsed.TotalSeconds,3);intervalMs=$IntervalMs
  sampleCount=$sampleCount;readFailures=$readFailures
  components=@($rows | Select-Object -ExpandProperty component -Unique)
} | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath "$Output.metadata.json" -Encoding UTF8

# Missing components are not zero usage; check expected service state separately.
$missing = @('Mihomo','Helper','Zapret' | Where-Object { $_ -notin @($rows | Select-Object -ExpandProperty component -Unique) })
if ($missing.Count) { Write-Warning ("Components not sampled (may be stopped, inaccessible or outside the selected bundle): " + ($missing -join ', ')) }

# Run in a dedicated Windows test VM. No processes are started or stopped.
param(
  [Parameter(Mandatory)][ValidatePattern('^v?[0-9]+\.[0-9]+\.[0-9]+(-dev)?$')] [string]$Version,
  [Parameter(Mandatory)][ValidatePattern('^[0-9a-fA-F]{40}$')] [string]$Commit,
  [Parameter(Mandatory)][int]$GuiPid,
  [Parameter(Mandatory)][string]$Scenario,
  [Parameter(Mandatory)][string]$Output,
  [string]$WorkloadId = '',
  [ValidateRange(10,1800)][int]$Seconds = 60,
  [ValidateRange(250,10000)][int]$IntervalMs = 1000
)
$ErrorActionPreference = 'Stop'
$gui = Get-Process -Id $GuiPid
if ($gui.ProcessName -ne 'FlClashZ' -or !$gui.Path) { throw 'Select the exact FlClashZ GUI PID' }
$bundle = Split-Path -Parent $gui.Path
$guiPath = $gui.Path
$guiStart = $gui.StartTime.Ticks
$gui.Dispose()
$hash = (Get-FileHash -LiteralPath $guiPath -Algorithm SHA256).Hash
$versionInfo = (Get-Item -LiteralPath $guiPath).VersionInfo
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
  foreach ($process in Get-Process -Name @($names.Keys) -ErrorAction SilentlyContinue) {
    try {
      if (!$process.Path -or !$process.Path.StartsWith($bundle + '\', [StringComparison]::OrdinalIgnoreCase)) { continue }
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
        sample=$sampleCount;seconds=[Math]::Round($at,3);component=$names[$process.ProcessName];pid=$process.Id;processStartTicks=$start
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
if (@($rows | Where-Object { $_.component -eq 'GUI' -and $null -ne $_.cpuPercentOfMachine }).Count -lt 1) { throw 'No comparable GUI CPU intervals' }
if ((Get-FileHash -LiteralPath $guiPath -Algorithm SHA256).Hash -ne $hash) { throw 'GUI executable changed during sampling' }
$rows | Export-Csv -LiteralPath $Output -NoTypeInformation -Encoding UTF8
$os = Get-CimInstance Win32_OperatingSystem
$cpuInfo = Get-CimInstance Win32_Processor
[pscustomobject]@{
  version=$Version;commit=$Commit;scenario=$Scenario;guiSha256=$hash;workloadId=$WorkloadId
  fileVersion=$versionInfo.FileVersion;productVersion=$versionInfo.ProductVersion
  os=$os.Caption;osBuild=$os.BuildNumber;cpu=@($cpuInfo.Name);logicalProcessors=$cpuCount
  memoryBytes=[long]$os.TotalVisibleMemorySize * 1024
  durationSeconds=$Seconds;actualDurationSeconds=[Math]::Round($clock.Elapsed.TotalSeconds,3);intervalMs=$IntervalMs
  sampleCount=$sampleCount;readFailures=$readFailures
  components=@($rows | Select-Object -ExpandProperty component -Unique)
} | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath "$Output.metadata.json" -Encoding UTF8

# Missing components are not zero usage; check expected service state separately.
$missing = @('Mihomo','Helper','Zapret' | Where-Object { $_ -notin @($rows | Select-Object -ExpandProperty component -Unique) })
if ($missing.Count) { Write-Warning ("Components not sampled (may be stopped, inaccessible or outside the selected bundle): " + ($missing -join ', ')) }

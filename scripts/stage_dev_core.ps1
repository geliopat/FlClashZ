# Stage the already-published Windows amd64 z.8 core for a Dev client build.
# This script never runs or rebuilds the executable.
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$target = Join-Path $root 'libclash\windows\FlClashCore.exe'
$expected = 'dc779dd6cc607fc29f5544c2bac996725298f863fe699096732d462bb77f4818'
$url = 'https://github.com/geliopat/Clash.Meta/releases/download/flclashz-core-v1.19.34-z.8/FlClashCore.exe'
$parent = Split-Path -Parent $target
New-Item -ItemType Directory -Force -Path $parent | Out-Null
if (Test-Path -LiteralPath $target) {
    $existing = Get-Item -LiteralPath $target -Force
    if ($existing.PSIsContainer -or ($existing.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw 'Prebuilt core destination is not an ordinary file'
    }
    if ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -ieq $expected) {
        Write-Output $expected
        return
    }
}
$temp = Join-Path $parent ('.z8-' + [Guid]::NewGuid().ToString('N') + '.tmp')
try {
    Invoke-WebRequest -Uri $url -OutFile $temp
    if ((Get-FileHash -LiteralPath $temp -Algorithm SHA256).Hash -ine $expected) {
        throw 'Published z.8 asset does not match the reviewed SHA-256 pin'
    }
    Move-Item -LiteralPath $temp -Destination $target -Force
    if ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -ine $expected) {
        throw 'Staged z.8 core hash mismatch'
    }
    Write-Output $expected
} finally {
    if (Test-Path -LiteralPath $temp) {
        Remove-Item -LiteralPath $temp -Force
    }
}

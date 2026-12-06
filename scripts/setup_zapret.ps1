$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$Root = Split-Path -Parent $PSScriptRoot
$AssetDir = Join-Path $Root "windows\zapret"
$TempRoot = Join-Path $env:TEMP ("flclashz-zapret-" + [Guid]::NewGuid().ToString("N"))
$FlowsealZip = Join-Path $TempRoot "flowseal2.zip"
$FlowsealExtract = Join-Path $TempRoot "flowseal2"
$FlowsealUrl = "https://github.com/Flowseal/zapret-discord-youtube/releases/download/2.0.0/zapret-discord-youtube-2.0.0.zip"
$FlowsealSha256 = "d684dd566ff286a4c4fc5615e06455058859f01e98142e2853468a9509ac3d70"
$ZapretSourceCommit = "8dd17fcbcca405a50f497a6e2346ca263901d775"
$ZapretSourceBase = "https://raw.githubusercontent.com/geliopat/zapret2-gui/$ZapretSourceCommit"

function Get-PinnedArchive {
    param([string]$Url, [string]$Path, [string]$ExpectedSha256, [string]$Label)
    $CachePath = $null
    if ($env:FLCLASHZ_ZAPRET_CACHE_DIR) {
        New-Item -ItemType Directory -Path $env:FLCLASHZ_ZAPRET_CACHE_DIR -Force | Out-Null
        $CachePath = Join-Path $env:FLCLASHZ_ZAPRET_CACHE_DIR "$ExpectedSha256.zip"
    }
    if ($CachePath -and (Test-Path -LiteralPath $CachePath -PathType Leaf) -and
        (Get-FileHash -LiteralPath $CachePath -Algorithm SHA256).Hash -ieq $ExpectedSha256) {
        Write-Host "Cache hit: $Label"
        Copy-Item -LiteralPath $CachePath -Destination $Path -Force
    } else {
        Write-Host "Downloading $Label..."
        Invoke-WebRequest -Uri $Url -OutFile $Path
    }
    $Actual = (Get-FileHash -Path $Path -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($Actual -ne $ExpectedSha256.ToLowerInvariant()) {
        throw "SHA256 mismatch for $Label. Expected $ExpectedSha256, got $Actual."
    }
    if ($CachePath) { Copy-Item -LiteralPath $Path -Destination $CachePath -Force }
    Write-Host "Verified SHA256: $Label"
}

# Cache raw source files only when their Git blob identity is independently
# obtained from the tree at the already pinned commit. Never trust a digest
# stored next to a cached file as the source of truth.
$SourceBlobIds = @{}
if ($env:FLCLASHZ_ZAPRET_CACHE_DIR) {
    try {
        $Headers = @{ Accept = "application/vnd.github+json"; "User-Agent" = "FlClashZ-CI" }
        if ($env:GH_TOKEN) { $Headers["Authorization"] = "Bearer $env:GH_TOKEN" }
        $Commit = Invoke-RestMethod -Headers $Headers -Uri "https://api.github.com/repos/geliopat/zapret2-gui/git/commits/$ZapretSourceCommit"
        if ($Commit.sha -cne $ZapretSourceCommit -or $Commit.tree.sha -cnotmatch '^[0-9a-f]{40}$') { throw "Unexpected pinned source commit" }
        $TreeSha = $Commit.tree.sha
        $Tree = Invoke-RestMethod -Headers $Headers -Uri "https://api.github.com/repos/geliopat/zapret2-gui/git/trees/${TreeSha}?recursive=1"
        if ($Tree.truncated -or $Tree.sha -cne $TreeSha) { throw "Incomplete or unexpected pinned source tree" }
        foreach ($Entry in $Tree.tree) {
            if ($Entry.type -eq "blob" -and $Entry.sha -cmatch '^[0-9a-f]{40}$') {
                $SourceBlobIds[$Entry.path] = $Entry.sha
            }
        }
    } catch {
        $SourceBlobIds.Clear()
        Write-Warning "Pinned source tree unavailable; raw source cache disabled for this run."
    }
}

function Get-SourceBlobId {
    param([string]$Path)
    $Hash = & git hash-object --no-filters -- "$Path"
    if ($LASTEXITCODE -ne 0) { throw "Unable to hash pinned source file: $Path" }
    return "$Hash".Trim()
}

function Get-PinnedSourceFile {
    param([string]$Relative, [string]$Path)
    $Expected = $SourceBlobIds[$Relative]
    $Cached = $null
    if ($Expected) {
        $CacheDir = Join-Path $env:FLCLASHZ_ZAPRET_CACHE_DIR "blobs"
        New-Item -ItemType Directory -Path $CacheDir -Force | Out-Null
        $Cached = Join-Path $CacheDir $Expected
        if ((Test-Path -LiteralPath $Cached -PathType Leaf) -and (Get-SourceBlobId $Cached) -ceq $Expected) {
            Copy-Item -LiteralPath $Cached -Destination $Path -Force
            Write-Host "Cache hit: $Relative"
            return
        }
    }
    Invoke-WebRequest -Uri "$ZapretSourceBase/$Relative" -OutFile $Path
    if ($Expected) {
        if ((Get-SourceBlobId $Path) -cne $Expected) { throw "Git blob identity mismatch: $Relative" }
        Copy-Item -LiteralPath $Path -Destination $Cached -Force
    }
}

try {
    New-Item -ItemType Directory -Path $TempRoot -Force | Out-Null
    New-Item -ItemType Directory -Path $AssetDir -Force | Out-Null
    Get-ChildItem -Path $AssetDir -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force

    Get-PinnedArchive -Url $FlowsealUrl -Path $FlowsealZip -ExpectedSha256 $FlowsealSha256 -Label "Flowseal 2.0.0"
    Expand-Archive -Path $FlowsealZip -DestinationPath $FlowsealExtract -Force

    $FlowsealEngine = Get-ChildItem -Path $FlowsealExtract -Recurse -File -Filter "winws2.exe" | Select-Object -First 1
    if (-not $FlowsealEngine) { throw "The Flowseal 2 archive has no winws2.exe." }
    $FlowsealBin = $FlowsealEngine.Directory
    $FlowsealRoot = $FlowsealBin.Parent
    if (-not $FlowsealRoot) { throw "Unable to locate the Flowseal 2 archive root." }
    Get-ChildItem -LiteralPath $FlowsealBin.FullName -File | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $AssetDir -Force
    }

    $FlowsealLists = Join-Path $FlowsealRoot.FullName "lists"
    if (-not (Test-Path -LiteralPath $FlowsealLists -PathType Container)) {
        throw "The Flowseal 2 archive has no lists directory."
    }
    $ListsDir = Join-Path $AssetDir "lists"
    New-Item -ItemType Directory -Path $ListsDir -Force | Out-Null
    Get-ChildItem -LiteralPath $FlowsealLists -File | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $ListsDir -Force
    }

    $FlowsealLua = Join-Path $FlowsealRoot.FullName "lua"
    if (-not (Test-Path -LiteralPath $FlowsealLua -PathType Container)) {
        throw "The Flowseal 2 archive has no lua directory."
    }
    $LuaDir = Join-Path $AssetDir "lua"
    New-Item -ItemType Directory -Path $LuaDir -Force | Out-Null
    Get-ChildItem -LiteralPath $FlowsealLua -File | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $LuaDir -Force
    }

    $FlowsealProfileFiles = @(Get-ChildItem -LiteralPath $FlowsealRoot.FullName -File -Filter "general*.bat" | Sort-Object Name)
    # 24, not 26: Flowseal 2.0.0 dropped `general (YouTube WS).bat` and
    # `general (YouTube WS2).bat`, and the Helper catalog follows the archive.
    if ($FlowsealProfileFiles.Count -ne 24) {
        throw "Expected 24 Flowseal 2 profiles, found $($FlowsealProfileFiles.Count)."
    }
    $FlowsealProfileDir = Join-Path $AssetDir "strategies\flowseal2"
    New-Item -ItemType Directory -Path $FlowsealProfileDir -Force | Out-Null
    foreach ($Profile in $FlowsealProfileFiles) {
        Copy-Item -LiteralPath $Profile.FullName -Destination $FlowsealProfileDir -Force
    }

    $StrategySource = Join-Path $Root "services\helper\strategies"
    $StrategyDir = Join-Path $AssetDir "strategies"
    New-Item -ItemType Directory -Path $StrategyDir -Force | Out-Null

    # Keep the original zapret2-gui directory structure in the installed bundle.
    # The root copies are retained because the flagship and imported profiles
    # load the shared Lua libraries from the engine working directory.
    $LuaFiles = @(Get-ChildItem -LiteralPath $StrategySource -File -Filter "zapret-*.lua" | Sort-Object Name | ForEach-Object { $_.Name })
    if ($LuaFiles.Count -eq 0) { throw "No bundled Lua strategies found." }
    foreach ($Name in $LuaFiles) {
        $SourcePath = Join-Path $StrategySource $Name
        if (-not (Test-Path $SourcePath -PathType Leaf)) { throw "Bundled Lua strategy is missing: $SourcePath" }
        Copy-Item -Path $SourcePath -Destination (Join-Path $AssetDir $Name) -Force
        Copy-Item -Path $SourcePath -Destination (Join-Path $StrategyDir $Name) -Force
        if ((Get-Item (Join-Path $StrategyDir $Name)).Length -eq 0) { throw "Bundled Lua strategy is empty: $Name" }
    }

    $ImportedSource = Join-Path $StrategySource "imported"
    if (-not (Test-Path (Join-Path $ImportedSource "kinlay0") -PathType Container)) {
        throw "The pinned kinlay0 strategy folder is missing."
    }
    Copy-Item -Path $ImportedSource -Destination $StrategyDir -Recurse -Force
    $ImportedBatFiles = @(Get-ChildItem -Path (Join-Path $StrategyDir "imported\kinlay0") -File -Filter "*.bat")
    $SourceBatFiles = @(Get-ChildItem -LiteralPath (Join-Path $ImportedSource "kinlay0") -File -Filter "*.bat")
    if ($SourceBatFiles.Count -eq 0 -or $ImportedBatFiles.Count -ne $SourceBatFiles.Count) {
        throw "Expected $($SourceBatFiles.Count) pinned kinlay0 BAT strategies, found $($ImportedBatFiles.Count)."
    }
    foreach ($RequiredStrategy in @("zapret-antidpi.lua","zapret-discord-light.lua","zapret-extsplit.lua","zapret-firstbyte.lua","zapret-ipfrag.lua","zapret-sites-light.lua","zapret-syndata.lua","zapret-tspu-max.lua","zapret-yt4k.lua")) {
        if (-not (Test-Path (Join-Path $StrategyDir $RequiredStrategy) -PathType Leaf)) {
            throw "Required built-in Lua strategy is missing: $RequiredStrategy"
        }
    }
    foreach ($RequiredSource in @("translate.py","README.md","LICENSE")) {
        if (-not (Test-Path (Join-Path (Join-Path $StrategyDir "imported\kinlay0") $RequiredSource) -PathType Leaf)) {
            throw "Required kinlay0 source file is missing: $RequiredSource"
        }
    }

    $BlobFiles = @("ACTIVE_DISCORD_UDP.bin","ACTIVE_GAME_UDP.bin","quic_initial_4pda_to.bin","quic_initial_5ka_ru.bin","quic_initial_lemana_pro.bin","quic_initial_rutube_ru.bin","quic_initial_steam_chat_com.bin","quic_initial_steamcommunity_com.bin","quic_initial_steamstatic_com.bin","quic_initial_tencent_com.bin","quic_initial_www_google_com.bin","stun.bin","stun2.bin","tls_clienthello_4pda_to.bin","tls_clienthello_5ka_ru.bin","tls_clienthello_awswaf_com.bin","tls_clienthello_max_ru.bin","tls_clienthello_retext_ai.bin","tls_clienthello_sochi_park.bin","tls_clienthello_steam_chat_com.bin","tls_clienthello_steamstatic_com.bin","tls_clienthello_teamspeak_com.bin","tls_clienthello_www_google_com.bin","tls_clienthello_www_sferum_ru.bin")
    foreach ($Name in $BlobFiles) {
        $Path = Join-Path $AssetDir $Name
        if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
            Get-PinnedSourceFile -Relative "bin/$Name" -Path $Path
        }
        if ((Get-Item $Path).Length -eq 0) { throw "Downloaded payload is empty: $Name" }
    }

    $ListFiles = @("ipset-all.txt","ipset-exclude.txt","ipset-exclude-user.txt","list-exclude.txt","list-exclude-user.txt","list-general.txt","list-general-user.txt","list-google.txt")
    foreach ($Name in $ListFiles) {
        $Path = Join-Path $ListsDir $Name
        if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
            try {
                Get-PinnedSourceFile -Relative "lists/$Name" -Path $Path
            } catch {
                if ($Name.EndsWith("-user.txt") -and -not $SourceBlobIds["lists/$Name"]) { [System.IO.File]::WriteAllText($Path, "") } else { throw }
            }
        }
    }

    $Required = @("winws2.exe","WinDivert.dll","WinDivert64.sys","cygwin1.dll","lua\blobs.lua","lua\zapret-lib.lua","lua\zapret-antidpi.lua","lua\quic-upgrade.lua","lua\wssize-compensate.lua","zapret-lib.lua","zapret-antidpi.lua","ACTIVE_DISCORD_UDP.bin","ACTIVE_GAME_UDP.bin","quic_initial_www_google_com.bin","tls_clienthello_www_google_com.bin","tls_clienthello_max_ru.bin","stun2.bin")
    foreach ($Name in $Required) {
        $Path = Join-Path $AssetDir $Name
        if (-not (Test-Path $Path -PathType Leaf) -or (Get-Item $Path).Length -eq 0) { throw "Required Flowseal 2 asset is missing or empty: $Name" }
    }
    foreach ($RetiredEngine in @("winws.exe", "winws2-split.exe")) {
        if (Test-Path -LiteralPath (Join-Path $AssetDir $RetiredEngine)) {
            throw "Retired DPI engine must not be packaged: $RetiredEngine"
        }
    }
    $PackagedProfiles = @(Get-ChildItem -LiteralPath $FlowsealProfileDir -File -Filter "general*.bat")
    if ($PackagedProfiles.Count -ne 24) { throw "Expected 24 packaged Flowseal 2 profiles, found $($PackagedProfiles.Count)." }
    foreach ($Profile in $PackagedProfiles) {
        $ProfileText = Get-Content -LiteralPath $Profile.FullName -Raw
        foreach ($Match in [regex]::Matches($ProfileText, '%LUA%([^"\s^]+)')) {
            $Referenced = Join-Path $AssetDir ("lua\" + $Match.Groups[1].Value)
            if (-not (Test-Path -LiteralPath $Referenced -PathType Leaf)) { throw "Missing Flowseal Lua dependency: $Referenced" }
        }
        foreach ($Match in [regex]::Matches($ProfileText, '%LISTS%([^"\s^]+)')) {
            $Referenced = Join-Path $ListsDir $Match.Groups[1].Value
            if (-not (Test-Path -LiteralPath $Referenced -PathType Leaf)) { throw "Missing Flowseal list dependency: $Referenced" }
        }
    }
    # Only immutable binaries, payloads and packaged strategies are hashed.
    # User-editable lists remain outside the manifest.
    $Hashes = [ordered]@{}
    Get-ChildItem -Path $AssetDir -Recurse -File | Where-Object {
        $_.Extension -in @('.exe','.dll','.sys','.bin','.lua','.bat','.cmd')
    } | Sort-Object FullName | ForEach-Object {
        $Relative = [System.IO.Path]::GetRelativePath($AssetDir, $_.FullName).Replace('\','/')
        $Hashes[$Relative] = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    }
    $Hashes | ConvertTo-Json -Depth 3 | Set-Content -Path (Join-Path $AssetDir 'integrity.json') -Encoding utf8
    Write-Host "Flowseal 2.0.0 and compatible supplemental strategies staged in $AssetDir"
} finally {
    if (Test-Path $TempRoot) { Remove-Item -Path $TempRoot -Recurse -Force -ErrorAction SilentlyContinue }
}

# From the repository root, run pwsh -File tools/check.ps1
param(
    [string]$Godot = $env:GODOT_BIN,
    [switch]$Import,
    [switch]$Audit
)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
if (-not $Godot) {
    $Godot = (Get-Command godot -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
    if (-not $Godot -and $IsWindows) {
        $Godot = Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'Godot_v4.7.2-stable_win64_console.exe'
    }
}
if (-not $Godot -or -not (Get-Command $Godot -CommandType Application -ErrorAction SilentlyContinue)) {
    throw 'Pass -Godot with the path to Godot 4.7 (use the console executable on Windows).'
}
$version = & $Godot --headless --version
if ($version -notmatch '^4\.7\.') {
    throw "Expected Godot 4.7.x. Found $version. Set -Godot or GODOT_BIN to choose the executable."
}

$cache = Join-Path $project '.godot'
$testHome = Join-Path $cache 'check-user'
New-Item -Path $testHome -ItemType Directory -Force | Out-Null

function Invoke-ProjectCheck([string]$Name, [string[]]$Flags) {
    $log = Join-Path $cache "$Name.log"
    & $Godot --headless --path $project --log-file $log @Flags
    if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath $log -Pattern '^(SCRIPT |SHADER )?ERROR:' -Quiet)) {
        throw "Godot reported errors. See $log"
    }
}

$appData, $localData = $env:APPDATA, $env:LOCALAPPDATA
try {
    # Keep test saves and editor settings separate from the developer's on Windows.
    if ($IsWindows) {
        $env:APPDATA = $testHome
        $env:LOCALAPPDATA = $testHome
    }
    if ($Import -or -not (Test-Path -LiteralPath (Join-Path $cache 'global_script_class_cache.cfg'))) {
        Invoke-ProjectCheck 'check-import' @('--import')
    }
    $playtest = @('--fixed-fps', '60', '--quit-after', '38000', '--script', 'res://tools/playtest.gd')
    if ($Audit) { $playtest += @('--', '--audit') }
    Invoke-ProjectCheck 'check-playtest' $playtest
    if (-not (Select-String -LiteralPath (Join-Path $cache 'check-playtest.log') -Pattern '^PLAYTEST COMPLETE' -Quiet)) {
        throw 'Playtest exited before the last check.'
    }
} finally {
    if ($IsWindows) {
        $env:APPDATA = $appData
        $env:LOCALAPPDATA = $localData
    }
}

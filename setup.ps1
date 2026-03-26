# Claude Code Harness - Setup Script (PowerShell)
# Works on Windows PowerShell 5.1+ and PowerShell Core 7+
#
# Usage:
#   .\setup.ps1              # Install to ~/.claude/
#   .\setup.ps1 -DryRun      # Preview changes without installing
#   .\setup.ps1 -Force       # Overwrite existing settings.json

param(
    [switch]$DryRun,
    [switch]$Force,
    [switch]$Help
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ClaudeDir = Join-Path $env:USERPROFILE ".claude"

if ($Help) {
    Write-Host "Usage: .\setup.ps1 [-DryRun] [-Force]"
    Write-Host ""
    Write-Host "  -DryRun  Preview changes without installing"
    Write-Host "  -Force   Overwrite existing settings.json"
    exit 0
}

function Info($msg)  { Write-Host "[INFO]  $msg" -ForegroundColor Cyan }
function Warn($msg)  { Write-Host "[WARN]  $msg" -ForegroundColor Yellow }
function Ok($msg)    { Write-Host "[OK]    $msg" -ForegroundColor Green }
function Skip($msg)  { Write-Host "[SKIP]  $msg" -ForegroundColor DarkGray }

function Ensure-Dir($dir) {
    if (-not (Test-Path $dir)) {
        if ($DryRun) {
            Info "Would create directory: $dir"
        } else {
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
            Ok "Created directory: $dir"
        }
    }
}

function Copy-FileSafe($src, $dest, [bool]$overwrite = $true) {
    if (-not (Test-Path $src)) {
        Warn "Source not found: $src"
        return
    }

    if ((Test-Path $dest) -and (-not $overwrite)) {
        Skip "Already exists (not overwriting): $dest"
        return
    }

    if ($DryRun) {
        if (Test-Path $dest) {
            Info "Would overwrite: $dest"
        } else {
            Info "Would copy: $src -> $dest"
        }
    } else {
        $destDir = Split-Path -Parent $dest
        Ensure-Dir $destDir
        Copy-Item -Path $src -Destination $dest -Force
        Ok "Installed: $dest"
    }
}

function Copy-DirRecursive($src, $dest) {
    if (-not (Test-Path $src)) {
        Warn "Source directory not found: $src"
        return
    }

    Ensure-Dir $dest

    Get-ChildItem -Path $src -Recurse -File | ForEach-Object {
        $relativePath = $_.FullName.Substring($src.Length + 1)
        $destFile = Join-Path $dest $relativePath
        $destFileDir = Split-Path -Parent $destFile
        Ensure-Dir $destFileDir
        Copy-FileSafe $_.FullName $destFile $true
    }
}

Write-Host "========================================="
Write-Host "  Claude Code Harness Setup"
Write-Host "========================================="
Write-Host ""
if ($DryRun) {
    Write-Host "  Mode: DRY RUN (no changes will be made)" -ForegroundColor Yellow
    Write-Host ""
}
Write-Host "  Source:      $ScriptDir"
Write-Host "  Destination: $ClaudeDir"
Write-Host ""

# Step 1: Ensure base directories
Info "Step 1: Creating directories..."
Ensure-Dir $ClaudeDir
Ensure-Dir (Join-Path $ClaudeDir "scripts\hooks")
Ensure-Dir (Join-Path $ClaudeDir "scripts\lib")
Ensure-Dir (Join-Path $ClaudeDir "commands")
Ensure-Dir (Join-Path $ClaudeDir "sessions")
Ensure-Dir (Join-Path $ClaudeDir "session-data")
Ensure-Dir (Join-Path $ClaudeDir "skills\learned")
Write-Host ""

# Step 2: Copy scripts (hooks + lib)
Info "Step 2: Installing scripts..."
Copy-DirRecursive (Join-Path $ScriptDir "scripts") (Join-Path $ClaudeDir "scripts")
Write-Host ""

# Step 3: Copy commands
Info "Step 3: Installing commands..."
Copy-DirRecursive (Join-Path $ScriptDir "commands") (Join-Path $ClaudeDir "commands")
Write-Host ""

# Step 4: Install settings.json
Info "Step 4: Installing settings..."
$settingsSrc = Join-Path $ScriptDir "settings.template.json"
$settingsDest = Join-Path $ClaudeDir "settings.json"
if ($Force) {
    Copy-FileSafe $settingsSrc $settingsDest $true
} else {
    Copy-FileSafe $settingsSrc $settingsDest $false
}
Write-Host ""

# Step 5: Verify
Info "Step 5: Verification..."
if (-not $DryRun) {
    # Check Node.js
    try {
        $nodeVersion = & node --version 2>$null
        Ok "Node.js found: $nodeVersion"
    } catch {
        Warn "Node.js not found - hooks require Node.js to run"
    }

    # Verify key files
    $keyFiles = @(
        "scripts\hooks\session-start.js",
        "scripts\hooks\session-end.js",
        "scripts\lib\utils.js",
        "scripts\lib\session-manager.js",
        "scripts\lib\session-aliases.js",
        "settings.json"
    )

    foreach ($f in $keyFiles) {
        $fullPath = Join-Path $ClaudeDir $f
        if (Test-Path $fullPath) {
            Ok "Verified: $fullPath"
        } else {
            Warn "Missing: $fullPath"
        }
    }
}

Write-Host ""
Write-Host "========================================="
if ($DryRun) {
    Write-Host "  Dry run complete. No changes made."
} else {
    Write-Host "  Setup complete!" -ForegroundColor Green
}
Write-Host "========================================="
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Open a new Claude Code session to verify hooks work"
Write-Host "  2. Add project-specific permissions to ~/.claude/settings.json as needed"
Write-Host "  3. Install plugins: claude plugins install company@cc-company"
Write-Host ""

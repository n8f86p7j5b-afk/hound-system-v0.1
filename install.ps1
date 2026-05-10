# Hound System Installer for Windows
# Version: 0.1
# Supports: OpenClaw, Codex, and generic agents

$ErrorActionPreference = "Continue"
try {
    $Host.UI.RawUI.WindowTitle = "Hound System Installer"
} catch {
    # Non-interactive environment, ignore
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Hound System Installer" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$houndSource = Join-Path $scriptDir "hound"

if (-not (Test-Path $houndSource)) {
    Write-Host "[Error] hound/ directory not found in the same folder as this script." -ForegroundColor Red
    Write-Host "        Please ensure you extracted the full hound-system folder." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Detect installed agents
$installedAgents = @()
$homeDir = $env:USERPROFILE

# Check OpenClaw
$openclawSkills = Join-Path $homeDir ".openclaw\skills"
if (Test-Path (Join-Path $homeDir ".openclaw")) {
    $installedAgents += @{Name="OpenClaw"; Path=$openclawSkills}
}

# Check Codex
$codexPaths = @(
    (Join-Path $homeDir ".codex\skills"),
    (Join-Path $homeDir "AppData\Roaming\codex\skills"),
    (Join-Path $homeDir ".config\codex\skills")
)
$codexFound = $false
foreach ($cp in $codexPaths) {
    if (Test-Path (Split-Path $cp -Parent)) {
        $codexFound = $true
        $installedAgents += @{Name="Codex"; Path=$cp}
        break
    }
}

# Install to detected agents
$installCount = 0
foreach ($agent in $installedAgents) {
    $targetPath = Join-Path $agent.Path "hound"

    Write-Host "Detected $($agent.Name)" -ForegroundColor Green

    # Create skills directory if not exists
    if (-not (Test-Path $agent.Path)) {
        New-Item -ItemType Directory -Path $agent.Path -Force | Out-Null
    }

    # Remove old installation if exists
    if (Test-Path $targetPath) {
        Write-Host "  Removing old hound skill..." -ForegroundColor Yellow
        Remove-Item -Path $targetPath -Recurse -Force
    }

    # Copy new skill
    Write-Host "  Installing hound skill..." -ForegroundColor Yellow
    Copy-Item -Path $houndSource -Destination $targetPath -Recurse -Force
    Write-Host "  Installed to: $targetPath" -ForegroundColor Green
    $installCount++
}

# Create ~/.hound/ workspace
$houndWorkspace = Join-Path $homeDir ".hound"
if (-not (Test-Path $houndWorkspace)) {
    Write-Host ""
    Write-Host "Creating Hound workspace..." -ForegroundColor Cyan
    New-Item -ItemType Directory -Path $houndWorkspace -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $houndWorkspace "positions") -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $houndWorkspace "councils") -Force | Out-Null

    # Create default config.yaml
    $configContent = @"
hound:
  version: "0.1"
  initialized_at: "$(Get-Date -Format 'yyyy-MM-dd')"
  language: "zh"

access_control:
  mode: owner

owner:
  name: ""
  company: ""

positions:
  list: []
  active: null
"@
    $configPath = Join-Path $houndWorkspace "config.yaml"
    [System.IO.File]::WriteAllText($configPath, $configContent, [System.Text.UTF8Encoding]::new($false))

    Write-Host "  Workspace created at: $houndWorkspace" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "Hound workspace already exists at: $houndWorkspace" -ForegroundColor Yellow
}

# Dependency Check
Write-Host ""
Write-Host "Checking dependencies..." -ForegroundColor Cyan

$pythonAvailable = $false
$pythonVersion = ""
$playwrightAvailable = $false
$pdfAvailable = $false

# Check Python
$pythonCmds = @("python", "python3", "py")
foreach ($cmd in $pythonCmds) {
    try {
        $versionOutput = & $cmd --version 2>$null
        if ($versionOutput) {
            $pythonAvailable = $true
            $pythonVersion = $versionOutput
            break
        }
    } catch {
        # Command not found, try next
    }
}

if ($pythonAvailable) {
    Write-Host "  [OK] Python detected: $pythonVersion" -ForegroundColor Green
} else {
    Write-Host "  [MISSING] Python not detected" -ForegroundColor Yellow
}

# Check Playwright
if ($pythonAvailable) {
    try {
        $pyCode = "import playwright; print('OK')"
        $playwrightCheck = & python -c $pyCode 2>$null
        if ($playwrightCheck -eq "OK") {
            $playwrightAvailable = $true
            $pdfAvailable = $true
            Write-Host "  [OK] Playwright detected — PDF generation available" -ForegroundColor Green
        } else {
            Write-Host "  [MISSING] Playwright not installed" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "  [MISSING] Playwright not installed" -ForegroundColor Yellow
    }
} else {
    Write-Host "  [SKIP] Playwright check skipped (Python not available)" -ForegroundColor Gray
}

# Create/update dependencies.yaml
$depsContent = @"
dependencies:
  python:
    available: $pythonAvailable
    version: "$pythonVersion"
  playwright:
    available: $playwrightAvailable
  pdf_generation:
    available: $pdfAvailable
    fallback: "Markdown reports only"
  last_checked: "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"

notes: |
  PDF generation requires Playwright + Chromium.
  If not installed, the system still works normally, only PDF format reports are unavailable.
  Markdown reports contain complete evaluation content and do not affect core functionality.

install_commands:
  python: "Visit https://python.org/downloads"
  playwright: "pip install playwright && playwright install chromium"
"@

$depsPath = Join-Path $houndWorkspace "dependencies.yaml"
[System.IO.File]::WriteAllText($depsPath, $depsContent, [System.Text.UTF8Encoding]::new($false))
Write-Host "  Dependencies status saved to: $depsPath" -ForegroundColor Green

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Installation Complete" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if ($installCount -gt 0) {
    Write-Host "Installed to $installCount agent(s)." -ForegroundColor Green
    Write-Host ""
    Write-Host "Usage:" -ForegroundColor White
    Write-Host "  - Restart your agent (if needed)" -ForegroundColor Gray
    Write-Host "  - Say: '我要招一个[岗位]' or 'Use hound to evaluate this resume'" -ForegroundColor Gray
} else {
    Write-Host "No OpenClaw or Codex detected." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Manual installation options:" -ForegroundColor White
    Write-Host "  1. Copy 'hound/' folder to your agent's skills directory" -ForegroundColor Gray
    Write-Host "  2. Or paste 'hound/SKILL.md' content into your agent's system prompt" -ForegroundColor Gray
}

Write-Host ""
Write-Host "Workspace: $houndWorkspace" -ForegroundColor Gray
Write-Host ""
Read-Host "Press Enter to exit"

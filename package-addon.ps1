# Tamuko's Midnight Helper - Addon Packaging Script
# Usage: .\package-addon.ps1 [-Version "1.0.0"] [-NoTag]
#
# This script:
# 1. Validates the addon structure
# 2. Optionally tags the git repo
# 3. Creates a zip file for upload (CurseForge, WoWInterface, etc.)
# 4. Outputs to ./releases/ folder

param(
    [Parameter(Mandatory=$false)]
    [string]$Version = "",
    
    [Parameter(Mandatory=$false)]
    [switch]$NoTag = $false,
    
    [Parameter(Mandatory=$false)]
    [string]$ReleaseDir = "releases"
)

# Get script directory
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$AddonDir = Join-Path $ScriptDir "TamukosMidnightHelper"
$TOCFile = Join-Path $AddonDir "TamukosMidnightHelper.toc"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Addon Packaging Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Validate addon exists
if (-not (Test-Path $TOCFile)) {
    Write-Error "TOC file not found: $TOCFile"
    exit 1
}

# Parse version from TOC if not provided
if ([string]::IsNullOrWhiteSpace($Version)) {
    $TOCContent = Get-Content $TOCFile -Raw
    
    # Try to find ## Version: line
    if ($TOCContent -match '##\s+Version:\s+([^\r\n]+)') {
        $Version = $matches[1].Trim()
    }

    # "@project-version@" is a packager token, not a version: use the git tag instead
    if ([string]::IsNullOrWhiteSpace($Version) -or $Version -match '^@.*@$') {
        $Version = git -C $ScriptDir describe --tags --always 2>$null
        if ([string]::IsNullOrWhiteSpace($Version)) {
            Write-Warning "Could not determine a version. Using 'dev' as version."
            $Version = "dev"
        }
        $Version = "$Version".Trim() -replace '^v', ''
        $NoTag = $true  # the version came from git, nothing new to tag
    }
}

# Releases folder lives next to this script, not in the current directory
if (-not [IO.Path]::IsPathRooted($ReleaseDir)) {
    $ReleaseDir = Join-Path $ScriptDir $ReleaseDir
}

Write-Host "Addon Name:     TamukosMidnightHelper" -ForegroundColor White
Write-Host "Version:        $Version" -ForegroundColor White
Write-Host "Script Dir:     $ScriptDir" -ForegroundColor White
Write-Host ""

# Create releases folder if it doesn't exist
if (-not (Test-Path $ReleaseDir)) {
    New-Item -ItemType Directory -Path $ReleaseDir -Force | Out-Null
    Write-Host "Created releases folder: $ReleaseDir" -ForegroundColor Green
}

# Tag git repo (unless -NoTag is specified)
if (-not $NoTag) {
    Write-Host ""
    Write-Host "Tagging Git Repository..." -ForegroundColor Cyan
    
    $TagName = "v$Version"
    
    # Check if tag already exists
    $ExistingTag = git tag -l $TagName 2>$null
    if ($ExistingTag) {
        Write-Warning "Tag $TagName already exists. Skipping git tag."
    } else {
        try {
            git tag -a $TagName -m "Release version $Version" 2>$null
            if ($LASTEXITCODE -eq 0) {
                Write-Host "  Created tag: $TagName" -ForegroundColor Green
                Write-Host "  (Note: Use 'git push origin $TagName' to push the tag to remote)" -ForegroundColor Gray
            } else {
                Write-Warning "Failed to create git tag (git may not be in PATH or repo not initialized)"
            }
        } catch {
            Write-Warning "Failed to create git tag: $_"
        }
    }
}

# Create zip file
Write-Host ""
Write-Host "Creating Release Zip..." -ForegroundColor Cyan

$ZipName = "TamukosMidnightHelper-$Version.zip"
$ZipPath = Join-Path $ReleaseDir $ZipName

# Remove existing zip if present
if (Test-Path $ZipPath) {
    Remove-Item $ZipPath -Force
    Write-Host "  Removed existing: $ZipName" -ForegroundColor Yellow
}

# Files/folders to exclude from zip
$ExcludeDirs = @(
    ".git",
    ".vscode",
    "releases",
    ".gitignore"
)

# Build zip using PowerShell compression
try {
    # Create temporary copy of addon folder structure
    $TempDir = Join-Path $env:TEMP "TamukosMidnightHelper_temp"
    $TempAddonDir = Join-Path $TempDir "TamukosMidnightHelper"
    
    # Clean up any existing temp folder
    if (Test-Path $TempDir) {
        Remove-Item $TempDir -Recurse -Force
    }
    
    # Copy addon folder
    Copy-Item -Path $AddonDir -Destination $TempAddonDir -Recurse -Force
    
    # Update TOC version in the zip copy (only)
    $TempTOCFile = Join-Path $TempAddonDir "TamukosMidnightHelper.toc"
    $TOCContent = Get-Content $TempTOCFile -Raw
    $TOCContent = $TOCContent -replace '## Version: [^\r\n]+', "## Version: $Version"
    # UTF-8 without BOM (a BOM in front of "## Interface" breaks the TOC)
    [IO.File]::WriteAllText($TempTOCFile, $TOCContent, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "  Updated TOC version to: $Version (zip only)" -ForegroundColor Gray
    
    # Compress addon folder to zip
    Compress-Archive -Path $TempAddonDir -DestinationPath $ZipPath -Force
    
    # Clean up temp folder
    Remove-Item $TempDir -Recurse -Force
    
    $ZipSize = (Get-Item $ZipPath).Length / 1MB
    Write-Host "  Created: $ZipName ($([Math]::Round($ZipSize, 2)) MB)" -ForegroundColor Green
    Write-Host "  Location: $(Resolve-Path $ZipPath)" -ForegroundColor Green
    
} catch {
    Write-Error "Failed to create zip: $_"
    exit 1
}

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Packaging Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "  1. Upload $ZipName to:"
Write-Host "     - CurseForge: https://www.curseforge.com/wow/addons"
Write-Host "     - WoWInterface: https://www.wowinterface.com/addons.php"
Write-Host "     - GitHub Releases: https://github.com/yourusername/repo/releases"
Write-Host ""
if (-not $NoTag) {
    Write-Host "  2. Push the git tag:"
    Write-Host "     git push origin v$Version"
    Write-Host ""
}
Write-Host "  3. Create a release with changelog and upload the zip"
Write-Host ""
Write-Host "Zip location: $(Resolve-Path $ZipPath)" -ForegroundColor Cyan
Write-Host ""

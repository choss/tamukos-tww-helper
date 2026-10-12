# WoW Addon Renaming Script
# Renames the addon folder, TOC and every reference in the code
# Usage: .\rename-addon.ps1 -NewAddonName "MyCustomHelper" -NewNamespace "MCH" -NewSavedVars "MyCustomHelperDB" -NewTitle "My Custom Helper" [-NewAuthor "Me"] [-Force]

param(
    [Parameter(Mandatory=$true, HelpMessage="New addon name (no spaces, e.g., MyCustomHelper)")]
    [string]$NewAddonName,

    [Parameter(Mandatory=$true, HelpMessage="New short namespace (2-4 letters, e.g., MCH); also the slash command")]
    [string]$NewNamespace,

    [Parameter(Mandatory=$true, HelpMessage="New SavedVariables name (e.g., MyCustomHelperDB)")]
    [string]$NewSavedVars,

    [Parameter(Mandatory=$true, HelpMessage="New display title (e.g., 'My Custom Helper')")]
    [string]$NewTitle,

    [Parameter(Mandatory=$false, HelpMessage="New author name")]
    [string]$NewAuthor = "",

    [Parameter(Mandatory=$false, HelpMessage="Skip the confirmation prompt")]
    [switch]$Force
)

foreach ($pair in @(@("Addon name", $NewAddonName), @("Namespace", $NewNamespace), @("SavedVariables name", $NewSavedVars))) {
    if ($pair[1] -notmatch '^[A-Za-z_][A-Za-z0-9_]*$') {
        Write-Error "$($pair[0]) must be a valid Lua identifier (letters, digits, underscore; no spaces)"
        exit 1
    }
}

# Current values (what we're replacing)
$OldAddonName = "TamukosMidnightHelper"
$OldNamespace = "TMH"
$OldSavedVars = "TamukosMidnightHelperDB"
$OldSlashKey = "TAMUKOSMIDNIGHT"      # SLASH_TAMUKOSMIDNIGHT1 / SlashCmdList["TAMUKOSMIDNIGHT"]
$OldConfigSlashKey = "TMHCONFIG"      # SLASH_TMHCONFIG1 / SlashCmdList["TMHCONFIG"]
$OldTitle = "Tamuko's Midnight Helper"
$OldShortTitle = "Midnight Helper"    # chat prefix and tooltips

$NewSlashLower = $NewNamespace.ToLower()
$NewSlashKey = $NewAddonName.ToUpper()
$NewConfigSlashKey = $NewNamespace.ToUpper() + "CONFIG"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$AddonDir = Join-Path $ScriptDir $OldAddonName

if (-not (Test-Path $AddonDir)) {
    Write-Error "Addon directory '$AddonDir' not found!"
    exit 1
}

Write-Host "This will rename the addon:" -ForegroundColor Yellow
Write-Host "  Addon Name:     $OldAddonName -> $NewAddonName"
Write-Host "  Title:          $OldTitle -> $NewTitle"
Write-Host "  Namespace:      $OldNamespace -> $NewNamespace"
Write-Host "  SavedVariables: $OldSavedVars -> $NewSavedVars"
Write-Host "  Slash Commands: /tmh, /tmhconfig -> /$NewSlashLower, /${NewSlashLower}config"
Write-Host ""

if (-not $Force) {
    $confirm = Read-Host "Continue? (yes/no)"
    if ($confirm -ne "yes") {
        Write-Host "Aborted." -ForegroundColor Red
        exit 0
    }
}

# Write UTF-8 without BOM (a BOM in front of "## Interface" breaks the TOC)
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Update-File([string]$Path, [scriptblock]$Transform) {
    $content = [IO.File]::ReadAllText($Path)
    $updated = & $Transform $content
    if ($updated -ne $content) {
        [IO.File]::WriteAllText($Path, $updated, $Utf8NoBom)
        Write-Host "  Modified: $([IO.Path]::GetFileName($Path))" -ForegroundColor Green
    }
}

# Step 1: code files
Write-Host "[1/3] Updating .lua and .xml files..." -ForegroundColor Cyan
$codeFiles = Get-ChildItem -Path $AddonDir -Recurse -Include *.lua, *.xml | Where-Object { $_.FullName -notmatch '\\[Ll]ibs?\\' }
foreach ($file in $codeFiles) {
    Update-File $file.FullName {
        param($c)
        # Order matters: longer names first so prefixes don't get replaced twice
        $c = $c.Replace($OldSavedVars, $NewSavedVars)
        # Covers the global table, frame names, ADDON_LOADED checks and setting variable names
        $c = $c.Replace($OldAddonName, $NewAddonName)
        # SLASH_X1 = ..., _G["SLASH_X" .. i] = ... and SlashCmdList["X"] must keep matching
        $c = $c -creplace "\bSLASH_$OldSlashKey(\d|`")", "SLASH_$NewSlashKey`$1"
        $c = $c.Replace("SlashCmdList[`"$OldSlashKey`"]", "SlashCmdList[`"$NewSlashKey`"]")
        $c = $c -creplace "\bSLASH_$OldConfigSlashKey(\d|`")", "SLASH_$NewConfigSlashKey`$1"
        $c = $c.Replace("SlashCmdList[`"$OldConfigSlashKey`"]", "SlashCmdList[`"$NewConfigSlashKey`"]")
        $c = $c.Replace('"/tmhconfig"', "`"/${NewSlashLower}config`"")
        $c = $c.Replace('"/tmh"', "`"/$NewSlashLower`"")
        $c = $c.Replace('"/tamukosmidnight"', "`"/$($NewAddonName.ToLower())`"")
        $c = $c.Replace("/tmh ", "/$NewSlashLower ")
        $c = $c.Replace($OldTitle, $NewTitle)
        $c = $c.Replace($OldShortTitle, $NewTitle)
        $c = $c -creplace "\b$OldNamespace\b", $NewNamespace
        return $c
    }
}

# Step 2: TOC file
Write-Host "[2/3] Updating TOC file..." -ForegroundColor Cyan
$oldTocPath = Join-Path $AddonDir "$OldAddonName.toc"
if (Test-Path $oldTocPath) {
    Update-File $oldTocPath {
        param($c)
        $c = $c.Replace($OldSavedVars, $NewSavedVars)
        $c = $c.Replace($OldAddonName, $NewAddonName)
        $c = $c.Replace("## Title: $OldTitle", "## Title: $NewTitle")
        if ($NewAuthor -ne "") {
            $c = $c -replace "(?m)^## Author:.*$", "## Author: $NewAuthor"
        }
        return $c
    }
    Rename-Item -Path $oldTocPath -NewName "$NewAddonName.toc"
    Write-Host "  TOC renamed: $OldAddonName.toc -> $NewAddonName.toc" -ForegroundColor Green
} else {
    Write-Warning "  TOC file not found: $oldTocPath"
}

# Step 3: addon directory
Write-Host "[3/3] Renaming addon directory..." -ForegroundColor Cyan
$newAddonDir = Join-Path (Split-Path -Parent $AddonDir) $NewAddonName
if (Test-Path $newAddonDir) {
    Write-Warning "  Target directory already exists: $newAddonDir - rename it manually."
} else {
    Rename-Item -Path $AddonDir -NewName $NewAddonName
    Write-Host "  Directory renamed: $OldAddonName -> $NewAddonName" -ForegroundColor Green
}

Write-Host ""
Write-Host "Done. Review the changes with 'git diff', then update data.lua for your content." -ForegroundColor Green
Write-Host "In game: /$NewSlashLower debug, /$NewSlashLower toggle, /${NewSlashLower}config"

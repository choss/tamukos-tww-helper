# WoW Addon Renaming Script
# This script renames the addon and updates all references in the code
# Usage: .\rename-addon.ps1 -NewAddonName "MyCustomHelper" -NewNamespace "MCH" -NewSavedVars "MyCustomHelperSV"

param(
    [Parameter(Mandatory=$true, HelpMessage="New addon name (no spaces, e.g., MyCustomHelper)")]
    [string]$NewAddonName,
    
    [Parameter(Mandatory=$true, HelpMessage="New namespace/global variable (2-4 chars, e.g., MCH)")]
    [string]$NewNamespace,
    
    [Parameter(Mandatory=$true, HelpMessage="New SavedVariables name (e.g., MyCustomHelperSV)")]
    [string]$NewSavedVars,
    
    [Parameter(Mandatory=$true, HelpMessage="New display title (e.g., 'My Custom Helper')")]
    [string]$NewTitle,
    
    [Parameter(Mandatory=$false, HelpMessage="New author name")]
    [string]$NewAuthor = ""
)

# Validate inputs
if ($NewAddonName -match '\s') {
    Write-Error "Addon name cannot contain spaces"
    exit 1
}

if ($NewNamespace -match '\s') {
    Write-Error "Namespace cannot contain spaces"
    exit 1
}

if ($NewSavedVars -match '\s') {
    Write-Error "SavedVariables name cannot contain spaces"
    exit 1
}

# Current values (what we're replacing)
$OldAddonName = "TamukosMidnightHelper"
$OldNamespace = "TMH"
$OldSavedVars = "TamukosHelperSV"
$OldSlashCmd = "TWWH"
$OldSlashCmdLower = "twwh"
$OldTitle = "Tamuko's Midnight Helper"

# Derive new slash command from namespace
$NewSlashCmd = $NewNamespace.ToUpper()
$NewSlashCmdLower = $NewNamespace.ToLower()

# Get script directory
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$AddonDir = Join-Path $ScriptDir $OldAddonName

# Check if addon directory exists
if (-not (Test-Path $AddonDir)) {
    Write-Error "Addon directory '$AddonDir' not found!"
    exit 1
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "WoW Addon Renaming Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "This will rename the addon from:" -ForegroundColor Yellow
Write-Host "  Addon Name:     $OldAddonName -> $NewAddonName" -ForegroundColor White
Write-Host "  Title:          $OldTitle -> $NewTitle" -ForegroundColor White
Write-Host "  Namespace:      $OldNamespace -> $NewNamespace" -ForegroundColor White
Write-Host "  SavedVariables: $OldSavedVars -> $NewSavedVars" -ForegroundColor White
Write-Host "  Slash Command:  /$OldSlashCmdLower -> /$NewSlashCmdLower" -ForegroundColor White
Write-Host ""
Write-Host "Files in: $AddonDir" -ForegroundColor White
Write-Host ""

# Confirmation prompt
$confirm = Read-Host "Continue? (yes/no)"
if ($confirm -ne "yes") {
    Write-Host "Aborted." -ForegroundColor Red
    exit 0
}

Write-Host ""
Write-Host "Starting rename process..." -ForegroundColor Green
Write-Host ""

# Step 1: Update all .lua files
Write-Host "[1/4] Updating .lua files..." -ForegroundColor Cyan

$luaFiles = Get-ChildItem -Path $AddonDir -Filter "*.lua" -Recurse

foreach ($file in $luaFiles) {
    Write-Host "  Processing: $($file.Name)" -ForegroundColor Gray
    
    $content = Get-Content $file.FullName -Raw -Encoding UTF8
    $modified = $false
    
    # Replace namespace (TMH -> NewNamespace)
    # Be careful with whole-word matching
    if ($content -match [regex]::Escape($OldNamespace)) {
        $content = $content -replace "\b$OldNamespace\b", $NewNamespace
        $modified = $true
    }
    
    # Replace SavedVariables name
    if ($content -match [regex]::Escape($OldSavedVars)) {
        $content = $content -replace "\b$OldSavedVars\b", $NewSavedVars
        $modified = $true
    }
    
    # Replace addon name in strings (ADDON_LOADED checks)
    if ($content -match [regex]::Escape("`"$OldAddonName`"")) {
        $content = $content -replace [regex]::Escape("`"$OldAddonName`""), "`"$NewAddonName`""
        $modified = $true
    }
    
    # Replace slash commands in data.lua
    if ($file.Name -eq "data.lua") {
        # Primary command: "/tmh" -> "/newcmd"
        if ($content -match [regex]::Escape('"/tmh"')) {
            $content = $content -replace [regex]::Escape('"/tmh"'), "`"/$NewSlashCmdLower`""
            $modified = $true
        }
        # Config command: "/tmhconfig" -> "/newcmdconfig"
        if ($content -match [regex]::Escape('"/tmhconfig"')) {
            $content = $content -replace [regex]::Escape('"/tmhconfig"'), "`"/${NewSlashCmdLower}config`""
            $modified = $true
        }
        # Alternate config: "/tmh config" -> "/newcmd config"
        if ($content -match [regex]::Escape('"/tmh config"')) {
            $content = $content -replace [regex]::Escape('"/tmh config"'), "`"/$NewSlashCmdLower config`""
            $modified = $true
        }
        # Secondary command: "/tamukosmidnight" -> "/newname"
        if ($content -match [regex]::Escape('"/tamukosmidnight"')) {
            $content = $content -replace [regex]::Escape('"/tamukosmidnight"'), "`"/$($NewAddonName.ToLower())`""
            $modified = $true
        }
    }
    
    # Replace title strings in config_ui.lua
    if ($file.Name -eq "config_ui.lua") {
        # Settings.RegisterVerticalLayoutCategory("Tamuko's Midnight Helper")
        if ($content -match [regex]::Escape("`"$OldTitle`"")) {
            $content = $content -replace [regex]::Escape("`"$OldTitle`""), "`"$NewTitle`""
            $modified = $true
        }
    }
    
    if ($modified) {
        Set-Content -Path $file.FullName -Value $content -Encoding UTF8 -NoNewline
        Write-Host "    -> Modified" -ForegroundColor Green
    }
}

Write-Host "  Completed!" -ForegroundColor Green
Write-Host ""

# Step 2: Rename and update TOC file
Write-Host "[2/4] Updating TOC file..." -ForegroundColor Cyan

$oldTocPath = Join-Path $AddonDir "$OldAddonName.toc"
$newTocPath = Join-Path $AddonDir "$NewAddonName.toc"

if (Test-Path $oldTocPath) {
    $tocContent = Get-Content $oldTocPath -Raw -Encoding UTF8
    
    # Update SavedVariables line
    $tocContent = $tocContent -replace "## SavedVariables: $OldSavedVars", "## SavedVariables: $NewSavedVars"
    
    # Update Title
    $tocContent = $tocContent -replace [regex]::Escape("## Title: $OldTitle"), "## Title: $NewTitle"
    
    # Update Author if provided
    if ($NewAuthor -ne "") {
        $tocContent = $tocContent -replace "## Author:.*", "## Author: $NewAuthor"
    }
    
    # Save with new name
    Set-Content -Path $newTocPath -Value $tocContent -Encoding UTF8 -NoNewline
    
    # Remove old TOC file
    Remove-Item $oldTocPath
    
    Write-Host "  TOC file renamed: $OldAddonName.toc -> $NewAddonName.toc" -ForegroundColor Green
} else {
    Write-Warning "  TOC file not found: $oldTocPath"
}

Write-Host "  Completed!" -ForegroundColor Green
Write-Host ""

# Step 3: Rename addon directory
Write-Host "[3/4] Renaming addon directory..." -ForegroundColor Cyan

$parentDir = Split-Path -Parent $AddonDir
$newAddonDir = Join-Path $parentDir $NewAddonName

if (Test-Path $newAddonDir) {
    Write-Warning "  Target directory already exists: $newAddonDir"
    Write-Warning "  Skipping directory rename. Please rename manually."
} else {
    Rename-Item -Path $AddonDir -NewName $NewAddonName
    Write-Host "  Directory renamed: $OldAddonName -> $NewAddonName" -ForegroundColor Green
    $AddonDir = $newAddonDir
}

Write-Host "  Completed!" -ForegroundColor Green
Write-Host ""

# Step 4: Summary
Write-Host "[4/4] Summary" -ForegroundColor Cyan
Write-Host ""
Write-Host "Rename completed successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "Changes made:" -ForegroundColor Yellow
Write-Host "  - Updated $($luaFiles.Count) .lua files" -ForegroundColor White
Write-Host "  - Renamed TOC file" -ForegroundColor White
Write-Host "  - Renamed addon directory" -ForegroundColor White
Write-Host ""
Write-Host "New addon location: $AddonDir" -ForegroundColor White
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Review the changes (use git diff if in a repository)" -ForegroundColor White
Write-Host "  2. Update data.lua AutoVisibilityZones for your expansion/zones" -ForegroundColor White
Write-Host "  3. Update data.lua with your custom tracking content" -ForegroundColor White
Write-Host "  4. Update theme.lua with your custom colors" -ForegroundColor White
Write-Host "  5. Update defaults.lua with your custom settings" -ForegroundColor White
Write-Host "  6. Test in WoW with /reload" -ForegroundColor White
Write-Host "  7. Use /$NewSlashCmdLower debug to verify addon loaded" -ForegroundColor White
Write-Host ""
Write-Host "Your new slash commands:" -ForegroundColor Yellow
Write-Host "  /$NewSlashCmdLower debug    - Show module status" -ForegroundColor White
Write-Host "  /$NewSlashCmdLower toggle   - Show/hide addon" -ForegroundColor White
Write-Host "  /$NewSlashCmdLower reset    - Reset frame position" -ForegroundColor White
Write-Host ""

# Optional: Create backup info file
$backupInfo = @"
Addon Rename Summary
====================
Date: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

Original Values:
  Addon Name:     $OldAddonName
  Title:          $OldTitle
  Namespace:      $OldNamespace
  SavedVariables: $OldSavedVars
  Slash Command:  /$OldSlashCmdLower

New Values:
  Addon Name:     $NewAddonName
  Title:          $NewTitle
  Namespace:      $NewNamespace
  SavedVariables: $NewSavedVars
  Slash Command:  /$NewSlashCmdLower
  
Location: $AddonDir
"@

$backupInfoPath = Join-Path $AddonDir "RENAME_INFO.txt"
Set-Content -Path $backupInfoPath -Value $backupInfo -Encoding UTF8

Write-Host "Rename info saved to: RENAME_INFO.txt" -ForegroundColor Gray
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Done!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

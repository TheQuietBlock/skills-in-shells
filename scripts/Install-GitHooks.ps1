<#
.SYNOPSIS
    Installs the custom Git hooks for the repository.
.DESCRIPTION
    Copies hooks from the scripts/git-hooks directory to the .git/hooks directory.
.PARAMETER WhatIf
    Shows what would happen if the command runs without actually copying any files.
.PARAMETER Confirm
    Prompts for confirmation before executing.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepoRoot = Split-Path -Path $PSScriptRoot -Parent
$HooksSrcDir = Join-Path -Path $PSScriptRoot -ChildPath "git-hooks"

Write-Output "Starting Git hook installation..."

# 1. Validation
$HooksDestDir = (& git -C $RepoRoot rev-parse --git-path hooks 2>$null)
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($HooksDestDir)) {
    Write-Error "Not a Git repository at $RepoRoot." -ErrorAction Continue
    exit 1
}
if (-not [System.IO.Path]::IsPathRooted($HooksDestDir)) {
    $HooksDestDir = Join-Path -Path $RepoRoot -ChildPath $HooksDestDir
}

if (-not (Test-Path -Path $HooksSrcDir -PathType Container)) {
    Write-Error "Source hook directory not found at $HooksSrcDir" -ErrorAction Continue
    exit 1
}

# Ensure destination directory exists
if (-not (Test-Path -Path $HooksDestDir -PathType Container)) {
    if ($PSCmdlet.ShouldProcess($HooksDestDir, "Create Directory")) {
        New-Item -Path $HooksDestDir -ItemType Directory -Force | Out-Null
    }
}

# 2. Installation
$SourceHook = Join-Path -Path $HooksSrcDir -ChildPath "pre-push"
$DestHook = Join-Path -Path $HooksDestDir -ChildPath "pre-push"

if (Test-Path -Path $SourceHook -PathType Leaf) {
    if (Test-Path -Path $DestHook -PathType Leaf) {
        Write-Warning "Existing pre-push hook found at $DestHook and will be overwritten."
    }
    if ($PSCmdlet.ShouldProcess($DestHook, "Copy pre-push hook")) {
        Copy-Item -Path $SourceHook -Destination $DestHook -Force
        Write-Output "Successfully installed pre-push hook."
    }
} else {
    Write-Error "pre-push hook source file not found at $SourceHook" -ErrorAction Continue
    exit 1
}

Write-Output "Git hook installation completed."

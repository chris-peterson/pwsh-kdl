# https://just.systems/man/en/

# What this is, and every recipe there is
[private]
default:
    @echo ""
    @echo "  Kdl: read and write KDL documents from PowerShell, via KdlSharp"
    @echo ""
    @echo "  New here?          just demo    parse a sample file, narrated"
    @echo "  Before you push:   just check   tests and lint, the same gates as CI"
    @echo ""
    @just --list --unsorted --list-heading '' --list-prefix '    '
    @echo ""
    @echo "  Recipes run in pwsh 7.1+ and fetch KdlSharp on first use; see CONTRIBUTING.md."
    @echo ""

# Parse a sample file and walk its nodes, narrated
[group('start here')]
demo: restore
    #!/usr/bin/env pwsh
    Import-Module ./src/Kdl/Kdl.psd1 -Force
    $Path = './tests/fixtures/accounts.kdl'
    Write-Host "`n  The file:`n" -ForegroundColor Cyan
    Get-Content $Path | ForEach-Object { "    $_" }
    Write-Host "`n  Import-Kdl emits one plain object per top-level node:`n" -ForegroundColor Cyan
    Write-Host "    PS> Import-Kdl $Path"
    Import-Kdl $Path | Format-Table | Out-String | Write-Host
    Write-Host "  Each account's first argument is its name; its children carry the rest:`n" -ForegroundColor Cyan
    Write-Host "    PS> Import-Kdl $Path | Where-Object Name -eq 'account' | ..."
    Import-Kdl $Path | Where-Object Name -eq 'account' | ForEach-Object {
        $Child = @{}
        $_.Children | ForEach-Object { $Child[$_.Name] = $_.Arguments[0] }
        [pscustomobject]@{ Account = $_.Arguments[0]; Role = $Child['role']; TargetRole = $Child['target-role'] }
    } | Format-Table | Out-String | Write-Host
    Write-Host "  And back out, from objects you build yourself:`n" -ForegroundColor Cyan
    Write-Host "    PS> @{ Name = 'account'; Arguments = 'sandbox'; Children = @{ Name = 'role'; Arguments = 'admin' } } | ConvertTo-Kdl`n"
    @{ Name = 'account'; Arguments = 'sandbox'; Children = @{ Name = 'role'; Arguments = 'admin' } } | ConvertTo-Kdl | ForEach-Object { $_ -split "`n" } | ForEach-Object { "    $_" }
    Write-Host "  Try it yourself:  just run" -ForegroundColor Cyan

# Open pwsh with Kdl and its help loaded
[group('start here')]
run: restore help-export
    pwsh -NoExit -Command "Import-Module ./src/Kdl/Kdl.psd1 -Force; Get-Command -Module Kdl"

# Tests and lint, then regenerate the docs and help
[group('before you push')]
all: test lint help

# Tests and lint, without touching the tree
[group('before you push')]
check: test lint

# Pester suite in tests/
[group('before you push')]
test: restore
    #!/usr/bin/env pwsh
    Import-Module Pester
    $Config = New-PesterConfiguration
    $Config.Run.Path = './tests'
    $Config.Run.Exit = $true
    Invoke-Pester -Configuration $Config

# PSScriptAnalyzer over src/ and build/
[group('before you push')]
lint:
    #!/usr/bin/env pwsh
    # One path per call: piping several paths in alongside -Settings throws a NullReferenceException.
    $Results = foreach ($Path in './src', './build') { Invoke-ScriptAnalyzer -Path $Path -Recurse -Settings ./PSScriptAnalyzerSettings.ps1 }
    if ($Results) { $Results | Format-Table -AutoSize; exit 1 } else { Write-Host "No linting issues found." }

# Regenerate the cmdlet pages, then the help XML
[group('docs')]
help: help-update help-export

# Sync docs/Kdl/ pages with cmdlet signatures
[group('docs')]
help-update: restore
    pwsh -File ./docs/.support/scripts/Update-Help.ps1

# Build Get-Help XML from docs/ into the module
[group('docs')]
help-export:
    pwsh -File ./docs/.support/scripts/Export-Help.ps1

# Serve the docs site locally (needs docsify)
[group('docs')]
docs:
    docsify serve ./docs -o

# Preview a release's manifest and changelog edits
[group('release')]
release-preview version:
    pwsh -File ./build/Update-ReleaseArtifacts.ps1 -Version {{quote(version)}} -WhatIf

# The key is pasted at gh's hidden prompt, so it stays out of shell history and argv.
# It's an environment secret, so only the release job (which runs in that environment) can read it.
# Store the PowerShell Gallery API key for the release job
[group('release')]
set-publishing-key:
    #!/usr/bin/env bash
    set -euo pipefail
    gh api --silent -X PUT 'repos/{owner}/{repo}/environments/PowerShell%20Gallery'
    gh secret set PSGALLERY_API_KEY --env 'PowerShell Gallery'

# Fetch the pinned KdlSharp.dll into src/Kdl/lib
[group('if it will not load')]
restore:
    @pwsh -NoProfile -File ./build/Restore-KdlSharp.ps1

# Delete the restored DLL, help XML, test results
[group('if it will not load')]
clean:
    rm -rf src/Kdl/lib src/Kdl/en-US TestResults.xml

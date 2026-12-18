@{
    ModuleVersion = '0.1.1'

    PrivateData = @{
        PSData = @{
            LicenseUri = 'https://github.com/chris-peterson/pwsh-kdl/blob/main/LICENSE'
            ProjectUri = 'https://github.com/chris-peterson/pwsh-kdl'
            Tags = @(
                'KDL',
                'Configuration',
                'Parser',
                'PowerShell',
                'Module',
                'PSEdition_Core',
                'Windows',
                'Linux',
                'MacOS'
            )
            ReleaseNotes =
@'
### Changes
- `Import-Kdl` and `ConvertFrom-Kdl` emit one plain object per top-level node (`Name`, `Arguments`, `Properties`, `Children`, `Type`) with values as ordinary .NET types, instead of returning KdlSharp's `KdlDocument`. Your code no longer touches KdlSharp: `$Doc.Nodes | ... $_.Arguments[0].AsString()` becomes `Import-Kdl $Path | ... $_.Arguments[0]`.
- `ConvertTo-Kdl` takes those objects, or any object or hashtable with a `Name`, instead of a `KdlDocument`.

### Features
- `Export-Kdl` writes nodes to a file, with `-NoClobber` and `-WhatIf`.

### Bug Fixes
- `ConvertTo-Kdl` keeps every digit of numbers at or above 1e10 or below 0.0001. KdlSharp's writer shortened them to 7 significant digits, so `111111111111` came out as `1.111111E+011` and read back as `111111100000`.
- A number written with a decimal point, like `1.0`, stays one through a round trip.
'@
        }
    }

    GUID = '960b8949-0bef-4a3c-bf7e-bf38bdbba257'

    Author = 'Chris Peterson'
    CompanyName = 'Chris Peterson'
    Copyright = '(c) 2026'

    Description = 'Read and write KDL documents from PowerShell, via KdlSharp'
    PowerShellVersion = '7.1'
    CompatiblePSEditions = @('Core')

    RootModule = 'Kdl.psm1'
    TypesToProcess = @('Types.ps1xml')
    FormatsToProcess = @('Formats.ps1xml')
    FunctionsToExport = @(
        'ConvertFrom-Kdl'
        'ConvertTo-Kdl'
        'Export-Kdl'
        'Import-Kdl'
    )
    AliasesToExport = @()
}

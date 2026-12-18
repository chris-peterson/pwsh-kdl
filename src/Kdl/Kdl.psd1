@{
    ModuleVersion = '0.1.0'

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
### Features
- `Import-Kdl`, `ConvertFrom-Kdl`, and `ConvertTo-Kdl` read and write [KDL](https://kdl.dev/) documents through [KdlSharp](https://github.com/AndreyAkinshin/KdlSharp) 1.1.0.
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

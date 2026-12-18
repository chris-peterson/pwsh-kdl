@{
    ModuleVersion = '0.0.0'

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
Not yet released; the release job writes CHANGELOG.md's notes here.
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
    FunctionsToExport = @(
        'ConvertFrom-Kdl'
        'ConvertTo-Kdl'
        'Import-Kdl'
    )
    AliasesToExport = @()
}

BeforeAll {
    Get-Module Kdl -All | Remove-Module -Force -ErrorAction SilentlyContinue
    Import-Module $PSScriptRoot/../src/Kdl/Kdl.psd1 -Force

    $Fixture = Join-Path $PSScriptRoot 'fixtures/accounts.kdl'
}

Describe 'Import-Kdl' {
    It 'reads every top-level node' {
        (Import-Kdl $Fixture).Nodes.Name | Should -Be @('account', 'account', 'region')
    }

    It 'gives each account its name and children' {
        $Accounts = (Import-Kdl $Fixture).Nodes | Where-Object Name -eq 'account'

        $Accounts | ForEach-Object { $_.Arguments[0].AsString() } | Should -Be @('prod-admin', 'dev-readonly')
        $Accounts[0].Children | Where-Object Name -eq 'role' | ForEach-Object { $_.Arguments[0].AsString() } | Should -Be 'admin'
    }

    It 'takes files from Get-ChildItem' {
        $Documents = @(Get-Item $Fixture | Import-Kdl)
        $Documents | Should -HaveCount 1
    }

    It 'fails on a path that does not exist' {
        { Import-Kdl (Join-Path $TestDrive 'missing.kdl') } | Should -Throw
    }
}

Describe 'ConvertFrom-Kdl' {
    It 'parses a string' {
        $Node = ('server host="localhost" port=8080' | ConvertFrom-Kdl).Nodes[0]

        $Node.GetProperty('host').AsString() | Should -Be 'localhost'
        $Node.GetProperty('port').AsInt32() | Should -Be 8080
    }

    It 'joins lines piped one at a time' {
        $Document = Get-Content $Fixture | ConvertFrom-Kdl
        $Document.Nodes | Should -HaveCount 3
    }

    It 'reports where a document is malformed' {
        { 'a {' | ConvertFrom-Kdl } | Should -Throw '*line 1*'
    }

    It 'parses bare booleans as KDL v1 when asked' {
        $Value = ('node true' | ConvertFrom-Kdl -Version V1).Nodes[0].Arguments[0]
        $Value.AsBoolean() | Should -BeTrue
    }
}

Describe 'ConvertTo-Kdl' {
    It 'round-trips a document' {
        $Text = Import-Kdl $Fixture | ConvertTo-Kdl
        ($Text | ConvertFrom-Kdl).Nodes.Name | Should -Be @('account', 'account', 'region')
    }

    It 'writes v1 booleans when asked' {
        'node #true' | ConvertFrom-Kdl | ConvertTo-Kdl -Version V1 | Should -Match 'node true'
    }
}

Describe 'Kdl manifest' {
    It 'exports exactly what the manifest lists' {
        $Manifest = Import-PowerShellDataFile $PSScriptRoot/../src/Kdl/Kdl.psd1
        (Get-Command -Module Kdl).Name | Sort-Object | Should -Be ($Manifest.FunctionsToExport | Sort-Object)
    }
}

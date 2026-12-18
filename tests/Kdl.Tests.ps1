BeforeAll {
    Get-Module Kdl -All | Remove-Module -Force -ErrorAction SilentlyContinue
    Import-Module $PSScriptRoot/../src/Kdl/Kdl.psd1 -Force

    $Fixture = Join-Path $PSScriptRoot 'fixtures/accounts.kdl'
}

Describe 'Import-Kdl' {
    It 'emits one object per top-level node' {
        (Import-Kdl $Fixture).Name | Should -Be @('account', 'account', 'region')
    }

    It 'gives each account its name and children' {
        $Accounts = Import-Kdl $Fixture | Where-Object Name -eq 'account'

        $Accounts | ForEach-Object { $_.Arguments[0] } | Should -Be @('prod-admin', 'dev-readonly')
        ($Accounts[0].Children | Where-Object Name -eq 'role').Arguments[0] | Should -Be 'admin'
    }

    It 'returns plain objects, not KdlSharp types' {
        $Node = (Import-Kdl $Fixture)[0]

        $Node | Should -BeOfType [pscustomobject]
        $Node.PSObject.TypeNames[0] | Should -Be 'Kdl.Node'
        $Node.Arguments[0] | Should -BeOfType [string]
        $Node.Children[0] | Should -BeOfType [pscustomobject]
    }

    It 'takes files from Get-ChildItem' {
        (Get-Item $Fixture | Import-Kdl) | Should -HaveCount 3
    }

    It 'fails on a path that does not exist' {
        { Import-Kdl (Join-Path $TestDrive 'missing.kdl') } | Should -Throw
    }
}

Describe 'ConvertFrom-Kdl' {
    It 'exposes properties by name' {
        $Node = 'server host="localhost" port=8080' | ConvertFrom-Kdl

        $Node.Properties.host | Should -Be 'localhost'
        $Node.Properties.port | Should -Be 8080
    }

    It 'joins lines piped one at a time' {
        Get-Content $Fixture | ConvertFrom-Kdl | Should -HaveCount 3
    }

    It 'reports where a document is malformed' {
        { 'a {' | ConvertFrom-Kdl } | Should -Throw '*line 1*'
    }

    It 'maps values to .NET types the way ConvertFrom-Json does' -ForEach @(
        @{ Kdl = '42';      Expected = 42L;                          Type = [long] }
        @{ Kdl = '0xff';    Expected = 255L;                         Type = [long] }
        @{ Kdl = '1.5';     Expected = 1.5;                          Type = [double] }
        @{ Kdl = '1.0';     Expected = 1.0;                          Type = [double] }
        @{ Kdl = '#inf';    Expected = [double]::PositiveInfinity;   Type = [double] }
        @{ Kdl = '#true';   Expected = $true;                        Type = [bool] }
        @{ Kdl = 'bare';    Expected = 'bare';                       Type = [string] }
        @{ Kdl = '12345678901234567890123'; Expected = 12345678901234567890123d; Type = [decimal] }
    ) {
        $Value = ("node $Kdl" | ConvertFrom-Kdl).Arguments[0]
        $Value | Should -Be $Expected
        $Value | Should -BeOfType $Type
    }

    It 'maps #null to $null' {
        $Arguments = ('node #null' | ConvertFrom-Kdl).Arguments
        $Arguments | Should -HaveCount 1
        $Arguments[0] | Should -BeNullOrEmpty
    }

    It 'keeps the rightmost of repeated property keys' {
        ('node k=1 k=2' | ConvertFrom-Kdl).Properties.k | Should -Be 2
    }

    It 'keeps a node type annotation' {
        ('(server)web' | ConvertFrom-Kdl).Type | Should -Be 'server'
    }

    It 'parses bare booleans as KDL v1 when asked' {
        ('node true' | ConvertFrom-Kdl -Version V1).Arguments[0] | Should -BeTrue
    }
}

Describe 'ConvertTo-Kdl' {
    It 'round-trips a document' {
        $Text = Import-Kdl $Fixture | ConvertTo-Kdl
        $Text | Should -Be ((Get-Content $Fixture -Raw) -replace "`r`n", "`n")
    }

    It 'builds a document from hand-made objects' {
        $Server = [pscustomobject]@{
            Name       = 'server'
            Arguments  = 'web'
            Properties = [ordered]@{ port = 8080; tls = $true }
            Children   = @{ Name = 'db'; Arguments = @('pg', $null) }
        }

        $Server | ConvertTo-Kdl | Should -Be "server `"web`" port=8080 tls=#true {`n    db `"pg`" #null`n}`n"
    }

    It 'writes a node with no arguments, properties, or children' {
        @{ Name = 'empty' } | ConvertTo-Kdl | Should -Be "empty`n"
    }

    It 'keeps the decimal point on numbers that had one' {
        'node 1 1.0 2.5 -3.0' | ConvertFrom-Kdl | ConvertTo-Kdl | Should -Be "node 1 1.0 2.5 -3.0`n"
    }

    It 'keeps every digit of numbers KdlSharp would abbreviate' {
        $Text = 'account 111111111111 id=12345678901234567890123 tiny=0.00001234 { child 99999999999 }'
        $Text | ConvertFrom-Kdl | ConvertTo-Kdl | Should -Be "account 111111111111 id=12345678901234567890123 tiny=0.00001234 {`n    child 99999999999`n}`n"
    }

    It 'writes doubles as their shortest form' -ForEach @(
        @{ Value = 0.1;      Expected = '0.1' }
        @{ Value = [double]1; Expected = '1.0' }
        @{ Value = 1e20;     Expected = '100000000000000000000.0' }
        @{ Value = 123456789012.5; Expected = '123456789012.5' }
        @{ Value = 0.00001234;  Expected = '0.00001234' }
        @{ Value = [float]0.1; Expected = '0.1' }
    ) {
        @{ Name = 'n'; Arguments = $Value } | ConvertTo-Kdl | Should -Be "n $Expected`n"
    }

    It 'refuses a double KdlSharp cannot hold' -ForEach @(
        @{ Value = 1e300 }
        @{ Value = 1.5e-30 }
    ) {
        { @{ Name = 'n'; Arguments = $Value } | ConvertTo-Kdl } | Should -Throw "*Can't write*"
    }

    It 'writes v1 booleans when asked' {
        'node #true' | ConvertFrom-Kdl | ConvertTo-Kdl -Version V1 | Should -Match 'node true'
    }

    It 'rejects an object without a Name' {
        { [pscustomobject]@{ host = 'x' } | ConvertTo-Kdl } | Should -Throw '*needs a Name*'
    }

    It 'rejects a collection as a single value' {
        { @{ Name = 'n'; Arguments = @(, [byte[]](1, 2)) } | ConvertTo-Kdl } | Should -Throw "*single KDL value*"
    }

    It 'rejects a value it cannot write' {
        { @{ Name = 'n'; Arguments = [guid]::Empty } | ConvertTo-Kdl } | Should -Throw "*Can't write*"
    }
}

Describe 'Export-Kdl' {
    It 'writes what Import-Kdl reads back' {
        $Out = Join-Path $TestDrive 'out.kdl'
        Import-Kdl $Fixture | Export-Kdl $Out

        (Import-Kdl $Out).Name | Should -Be @('account', 'account', 'region')
        Get-Content $Out -Raw | Should -Be (Import-Kdl $Fixture | ConvertTo-Kdl)
    }

    It 'refuses to overwrite with -NoClobber' {
        $Out = Join-Path $TestDrive 'exists.kdl'
        Set-Content $Out 'old'

        { @{ Name = 'n' } | Export-Kdl $Out -NoClobber } | Should -Throw '*already exists*'
        Get-Content $Out | Should -Be 'old'
    }

    It 'writes nothing under -WhatIf' {
        $Out = Join-Path $TestDrive 'whatif.kdl'
        @{ Name = 'n' } | Export-Kdl $Out -WhatIf

        Test-Path $Out | Should -BeFalse
    }
}

Describe 'Kdl manifest' {
    It 'exports exactly what the manifest lists' {
        $Manifest = Import-PowerShellDataFile $PSScriptRoot/../src/Kdl/Kdl.psd1
        (Get-Command -Module Kdl).Name | Sort-Object | Should -Be ($Manifest.FunctionsToExport | Sort-Object)
    }
}

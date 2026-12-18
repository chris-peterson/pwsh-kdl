$KdlSharpPath = Join-Path $PSScriptRoot 'lib/KdlSharp.dll'
if (-not (Test-Path $KdlSharpPath)) {
    throw "KdlSharp.dll is missing from $(Split-Path $KdlSharpPath). In a clone of pwsh-kdl, run 'just restore'."
}
Add-Type -Path $KdlSharpPath

function Resolve-KdlParserSetting {
    param(
        [string]
        $Version
    )

    $Settings = [KdlSharp.Settings.KdlParserSettings]::new()
    $Settings.TargetVersion = [KdlSharp.KdlVersion]$Version
    $Settings
}

function ConvertFrom-Kdl {
    [CmdletBinding()]
    [OutputType([KdlSharp.KdlDocument])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [AllowEmptyString()]
        [string]
        $InputObject,

        [ValidateSet('Auto', 'V1', 'V2')]
        [string]
        $Version = 'Auto'
    )

    begin {
        $Lines = [System.Collections.Generic.List[string]]::new()
    }
    process {
        $Lines.Add($InputObject)
    }
    end {
        [KdlSharp.KdlDocument]::Parse(($Lines -join "`n"), (Resolve-KdlParserSetting $Version))
    }
}

function Import-Kdl {
    [CmdletBinding()]
    [OutputType([KdlSharp.KdlDocument])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [Alias('FullName')]
        [string]
        $Path,

        [ValidateSet('Auto', 'V1', 'V2')]
        [string]
        $Version = 'Auto'
    )

    process {
        $Resolved = Resolve-Path -LiteralPath $Path -ErrorAction Stop
        [KdlSharp.KdlDocument]::ParseFile($Resolved.ProviderPath, (Resolve-KdlParserSetting $Version))
    }
}

function ConvertTo-Kdl {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [KdlSharp.KdlDocument]
        $InputObject,

        [ValidateSet('V1', 'V2')]
        [string]
        $Version = 'V2'
    )

    process {
        $Settings = [KdlSharp.Settings.KdlFormatterSettings]::new()
        $Settings.TargetVersion = [KdlSharp.KdlVersion]$Version
        $InputObject.ToKdlString($Settings)
    }
}

Export-ModuleMember -Function ConvertFrom-Kdl, ConvertTo-Kdl, Import-Kdl

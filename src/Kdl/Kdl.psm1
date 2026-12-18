$KdlSharpPath = Join-Path $PSScriptRoot 'lib/KdlSharp.dll'
if (-not (Test-Path $KdlSharpPath)) {
    throw "KdlSharp.dll is missing from $(Split-Path $KdlSharpPath). In a clone of pwsh-kdl, run 'just restore'."
}
Add-Type -Path $KdlSharpPath

# KdlSharp is an implementation detail: every exported cmdlet takes and returns plain
# objects, so callers never hold a KdlSharp type. A node is a [pscustomobject] with
# Name, Arguments, Properties, Children, and Type (its annotation, if any).

function Resolve-KdlParserSetting {
    param(
        [string]
        $Version
    )

    $Settings = [KdlSharp.Settings.KdlParserSettings]::new()
    $Settings.TargetVersion = [KdlSharp.KdlVersion]$Version
    $Settings
}

function ConvertFrom-KdlValue {
    param(
        [KdlSharp.KdlValue]
        $Value
    )

    switch ($Value) {
        { $_ -is [KdlSharp.Values.KdlNull] }    { return $null }
        { $_ -is [KdlSharp.Values.KdlBoolean] } { return $_.Value }
        { $_ -is [KdlSharp.Values.KdlString] }  { return $_.Value }
        { $_ -is [KdlSharp.Values.KdlNumber] } {
            if ($_.IsPositiveInfinity) { return [double]::PositiveInfinity }
            if ($_.IsNegativeInfinity) { return [double]::NegativeInfinity }
            if ($_.IsNaN) { return [double]::NaN }

            # Like ConvertFrom-Json: numbers written with a decimal point (1.0, 2.5) as
            # [double], the rest as [long]. KdlSharp keeps the digits after the point as
            # the decimal's scale, so 1.0 is still distinguishable from 1.
            $Number = $_.Value
            if ($Number.Scale -gt 0) { return [double]$Number }
            if ($Number -ge [long]::MinValue -and $Number -le [long]::MaxValue) { return [long]$Number }
            return $Number
        }
        default { throw "Unsupported KDL value type: $($_.GetType().FullName)" }
    }
}

function ConvertFrom-KdlNode {
    param(
        [KdlSharp.KdlNode]
        $Node
    )

    $Arguments = [System.Collections.Generic.List[object]]::new()
    foreach ($Argument in $Node.Arguments) {
        $Arguments.Add((ConvertFrom-KdlValue $Argument))
    }

    # KDL lets a key repeat; the rightmost value wins.
    $Properties = [ordered]@{}
    foreach ($Property in $Node.Properties) {
        $Properties[$Property.Key] = ConvertFrom-KdlValue $Property.Value
    }

    $Children = [System.Collections.Generic.List[object]]::new()
    foreach ($Child in $Node.Children) {
        $Children.Add((ConvertFrom-KdlNode $Child))
    }

    [pscustomobject]@{
        PSTypeName = 'Kdl.Node'
        Name       = $Node.Name
        Arguments  = $Arguments.ToArray()
        Properties = [pscustomobject]$Properties
        Children   = $Children.ToArray()
        Type       = $Node.TypeAnnotation.TypeName
    }
}

function ConvertTo-KdlFloat {
    param(
        [object]
        $Value
    )

    # KdlSharp stores every number as a [decimal], and its own [double] conversion keeps
    # the binary noise (0.1 becomes 0.1000000000000000055511151231). Going through the
    # shortest round-trip text keeps 0.1 as 0.1.
    $Invariant = [cultureinfo]::InvariantCulture
    $Text = $Value.ToString('R', $Invariant)
    try {
        $Decimal = [decimal]::Parse($Text, [System.Globalization.NumberStyles]::Float, $Invariant)
    }
    catch [System.OverflowException] {
        throw "Can't write $Text as a KDL number: KdlSharp holds numbers as [decimal], which tops out near 7.9e28."
    }
    if ($Decimal -eq 0 -and $Value -ne 0) {
        throw "Can't write $Text as a KDL number: KdlSharp holds numbers as [decimal], which would round it to 0."
    }

    # A [double] always gets a decimal point, so 1.0 reads back as a [double], not a [long].
    if ($Decimal.Scale -eq 0) { $Decimal += [decimal]::new(0, 0, 0, $false, 1) }
    [KdlSharp.Values.KdlNumber]::new($Decimal, [KdlSharp.Values.KdlNumberFormat]::Decimal)
}

function ConvertTo-KdlValue {
    param(
        [AllowNull()]
        [object]
        $Value
    )

    # if/elseif rather than switch: switch enumerates a collection instead of testing it.
    if ($Value -is [System.Management.Automation.PSObject]) { $Value = $Value.BaseObject }

    if ($null -eq $Value) { [KdlSharp.Values.KdlNull]::Instance }
    elseif ($Value -is [bool]) { [KdlSharp.KdlValue]$Value }
    elseif ($Value -is [string] -or $Value -is [char]) { [KdlSharp.KdlValue][string]$Value }
    elseif ($Value -is [double] -or $Value -is [float]) {
        if ([double]::IsPositiveInfinity($Value)) { [KdlSharp.Values.KdlNumber]::PositiveInfinity() }
        elseif ([double]::IsNegativeInfinity($Value)) { [KdlSharp.Values.KdlNumber]::NegativeInfinity() }
        elseif ([double]::IsNaN($Value)) { [KdlSharp.Values.KdlNumber]::NaN() }
        else { ConvertTo-KdlFloat $Value }
    }
    elseif ($Value -is [enum]) { [KdlSharp.KdlValue]$Value.ToString() }
    elseif ($Value -is [decimal] -or $Value -is [uint64] -or $Value -is [System.Numerics.BigInteger]) { [KdlSharp.KdlValue][decimal]$Value }
    elseif ($Value -is [byte] -or $Value -is [sbyte] -or $Value -is [int16] -or $Value -is [uint16] -or
            $Value -is [int] -or $Value -is [uint32] -or $Value -is [long]) { [KdlSharp.KdlValue][long]$Value }
    elseif ($Value -is [datetime] -or $Value -is [datetimeoffset]) { [KdlSharp.KdlValue]$Value.ToString('o') }
    elseif ($Value -is [System.Collections.IEnumerable]) {
        throw "Can't write a $($Value.GetType().FullName) as a single KDL value; list each item in Arguments, or make it a child node."
    }
    else {
        throw "Can't write a $($Value.GetType().FullName) as a KDL value; pass a string, number, boolean, or `$null."
    }
}

function Get-KdlNodeMember {
    param(
        [object]
        $InputObject,

        [string]
        $Name
    )

    # Callers wrap list-valued members in @(), so letting an array unroll here is fine.
    if ($InputObject -is [System.Collections.IDictionary]) {
        if ($InputObject.Contains($Name)) { return $InputObject[$Name] }
        return
    }
    $Member = $InputObject.PSObject.Properties[$Name]
    if ($Member) { return $Member.Value }
}

# KdlSharp 1.1.0's document writer prints any number at or above 1e10, or below 0.0001,
# with .NET's "E" format: 7 significant digits, so 111111111111 is written 1.111111E+011
# and reads back as 111111100000. A value's own ToKdlString() is exact, so such numbers
# pass through the writer as unique placeholder strings and are swapped back afterwards.
# Drop this once https://github.com/AndreyAkinshin/KdlSharp/issues/21 is fixed.
function Protect-KdlNumber {
    param(
        [KdlSharp.KdlValue]
        $Value,

        [System.Collections.Generic.Dictionary[string, string]]
        $Placeholders
    )

    if ($Value -isnot [KdlSharp.Values.KdlNumber] -or $Value.IsSpecial) { return $Value }

    $Magnitude = [Math]::Abs($Value.Value)
    if ($Magnitude -eq 0 -or ($Magnitude -ge 0.0001 -and $Magnitude -lt 1e10)) { return $Value }

    $Token = "kdl-number-$([guid]::NewGuid().ToString('N'))"
    $Placeholders["`"$Token`""] = $Value.ToKdlString()
    [KdlSharp.KdlValue]$Token
}

function ConvertTo-KdlNode {
    param(
        [object]
        $InputObject,

        [System.Collections.Generic.Dictionary[string, string]]
        $Placeholders
    )

    $Name = Get-KdlNodeMember $InputObject 'Name'
    if ([string]::IsNullOrEmpty($Name)) {
        throw "Every KDL node needs a Name; got an object with properties: $(@($InputObject.PSObject.Properties.Name) -join ', ')."
    }

    $Type = Get-KdlNodeMember $InputObject 'Type'
    $Node = if ($Type) {
        [KdlSharp.KdlNode]::new([string]$Name, [KdlSharp.KdlAnnotation]::new([string]$Type))
    }
    else {
        [KdlSharp.KdlNode]::new([string]$Name)
    }

    foreach ($Argument in @(Get-KdlNodeMember $InputObject 'Arguments')) {
        $Node.AddArgument((Protect-KdlNumber (ConvertTo-KdlValue $Argument) $Placeholders)) | Out-Null
    }

    $Properties = Get-KdlNodeMember $InputObject 'Properties'
    if ($Properties -is [System.Collections.IDictionary]) {
        foreach ($Key in $Properties.Keys) {
            $Node.AddProperty([string]$Key, (Protect-KdlNumber (ConvertTo-KdlValue $Properties[$Key]) $Placeholders)) | Out-Null
        }
    }
    elseif ($null -ne $Properties) {
        foreach ($Property in $Properties.PSObject.Properties) {
            $Node.AddProperty($Property.Name, (Protect-KdlNumber (ConvertTo-KdlValue $Property.Value) $Placeholders)) | Out-Null
        }
    }

    foreach ($Child in @(Get-KdlNodeMember $InputObject 'Children')) {
        if ($null -ne $Child) {
            $Node.AddChild((ConvertTo-KdlNode $Child $Placeholders)) | Out-Null
        }
    }

    $Node
}

function Format-KdlDocument {
    param(
        [object[]]
        $Node,

        [string]
        $Version
    )

    $Placeholders = [System.Collections.Generic.Dictionary[string, string]]::new()
    $Document = [KdlSharp.KdlDocument]::new()
    foreach ($Item in $Node) {
        $Document.Nodes.Add((ConvertTo-KdlNode $Item $Placeholders))
    }

    $Settings = [KdlSharp.Settings.KdlFormatterSettings]::new()
    $Settings.TargetVersion = [KdlSharp.KdlVersion]$Version
    $Text = $Document.ToKdlString($Settings)

    foreach ($Placeholder in $Placeholders.GetEnumerator()) {
        $Text = $Text.Replace($Placeholder.Key, $Placeholder.Value)
    }
    $Text
}

function ConvertFrom-Kdl {
    [CmdletBinding()]
    [OutputType('Kdl.Node')]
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
        $Document = [KdlSharp.KdlDocument]::Parse(($Lines -join "`n"), (Resolve-KdlParserSetting $Version))
        foreach ($Node in $Document.Nodes) {
            ConvertFrom-KdlNode $Node
        }
    }
}

function Import-Kdl {
    [CmdletBinding()]
    [OutputType('Kdl.Node')]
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
        $Document = [KdlSharp.KdlDocument]::ParseFile($Resolved.ProviderPath, (Resolve-KdlParserSetting $Version))
        foreach ($Node in $Document.Nodes) {
            ConvertFrom-KdlNode $Node
        }
    }
}

function ConvertTo-Kdl {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [object[]]
        $InputObject,

        [ValidateSet('V1', 'V2')]
        [string]
        $Version = 'V2'
    )

    begin {
        $Nodes = [System.Collections.Generic.List[object]]::new()
    }
    process {
        $Nodes.AddRange($InputObject)
    }
    end {
        Format-KdlDocument -Node $Nodes.ToArray() -Version $Version
    }
}

function Export-Kdl {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [object[]]
        $InputObject,

        [Parameter(Mandatory, Position = 0)]
        [string]
        $Path,

        [ValidateSet('V1', 'V2')]
        [string]
        $Version = 'V2',

        [switch]
        $NoClobber
    )

    begin {
        $Nodes = [System.Collections.Generic.List[object]]::new()
    }
    process {
        $Nodes.AddRange($InputObject)
    }
    end {
        $Target = $PSCmdlet.GetUnresolvedProviderPathFromPSPath($Path)
        if ($NoClobber -and (Test-Path -LiteralPath $Target)) {
            throw "$Target already exists; leave off -NoClobber to overwrite it."
        }

        $Text = Format-KdlDocument -Node $Nodes.ToArray() -Version $Version
        if ($PSCmdlet.ShouldProcess($Target, "write $($Nodes.Count) KDL node(s)")) {
            Set-Content -LiteralPath $Target -Value $Text -NoNewline -Encoding utf8NoBOM
        }
    }
}

Export-ModuleMember -Function ConvertFrom-Kdl, ConvertTo-Kdl, Export-Kdl, Import-Kdl

<#
.SYNOPSIS
    Puts the pinned KdlSharp.dll into src/Kdl/lib/.

.DESCRIPTION
    Downloads the KdlSharp package from NuGet, checks the DLL against the hash
    pinned below, and copies it where Kdl.psm1 loads it from. The DLL is not
    committed; CI runs this before testing and publishing, so the published
    module carries it.

    Does nothing when the DLL already there matches the pin. To move to a new
    KdlSharp release, change $Version, run with -UpdatePin, review what it
    prints, and commit the new $Sha256.
#>
[CmdletBinding()]
param(
    [string]
    $Destination = (Join-Path $PSScriptRoot '../src/Kdl/lib'),

    # Print the hash of the downloaded DLL instead of enforcing the pin.
    [switch]
    $UpdatePin
)

$ErrorActionPreference = 'Stop'

$Version = '1.1.0'
$Sha256  = '9002CAAD042629E5A33608D6D8495C7447A75756E04B0F873D8B5DEF4A935CF8'

$Target = Join-Path $Destination 'KdlSharp.dll'
if (-not $UpdatePin -and (Test-Path $Target) -and (Get-FileHash $Target -Algorithm SHA256).Hash -eq $Sha256) {
    Write-Verbose "KdlSharp $Version already in place."
    return
}

$Work = Join-Path ([IO.Path]::GetTempPath()) "kdlsharp-$Version-$([guid]::NewGuid())"
New-Item -ItemType Directory -Path $Work | Out-Null
try {
    $Package = Join-Path $Work 'kdlsharp.nupkg'
    Invoke-WebRequest -Uri "https://api.nuget.org/v3-flatcontainer/kdlsharp/$Version/kdlsharp.$Version.nupkg" -OutFile $Package
    Expand-Archive -Path $Package -DestinationPath (Join-Path $Work 'pkg')

    $Dll  = Join-Path $Work 'pkg/lib/netstandard2.1/KdlSharp.dll'
    $Hash = (Get-FileHash $Dll -Algorithm SHA256).Hash

    if ($UpdatePin) {
        Write-Host "KdlSharp $Version DLL SHA256: $Hash"
        Write-Host "Set `$Sha256 in $PSCommandPath to this value once you trust it."
        return
    }
    if ($Hash -ne $Sha256) {
        throw "KdlSharp $Version DLL hash is $Hash, but $PSCommandPath pins $Sha256. Refusing to install it."
    }

    New-Item -ItemType Directory -Path $Destination -Force | Out-Null
    Copy-Item $Dll $Destination -Force
    Copy-Item (Join-Path $Work 'pkg/LICENSE') (Join-Path $Destination 'KdlSharp.LICENSE') -Force
    Write-Host "Restored KdlSharp $Version into $(Resolve-Path $Destination)." -ForegroundColor Green
}
finally {
    Remove-Item $Work -Recurse -Force -ErrorAction SilentlyContinue
}

# Kdl

> Read and write KDL documents from PowerShell

[![GitHub](https://img.shields.io/github/license/chris-peterson/pwsh-kdl)](https://github.com/chris-peterson/pwsh-kdl/blob/main/LICENSE)

## Overview

`Kdl` reads and writes [KDL](https://kdl.dev/) documents as plain PowerShell objects, the way `Import-Csv` and `ConvertFrom-Json` do for their formats. Parsing and formatting are done by [KdlSharp](https://github.com/AndreyAkinshin/KdlSharp), but no KdlSharp type reaches your code.

## Installation

```powershell
Install-PSResource Kdl
```

## Quick Start

```kdl
account "prod-admin" {
    role "admin"
}
region "us-west-2" default=#true
```

```powershell
# One object per top-level node
$Nodes = Import-Kdl ./accounts.kdl

# Each account's name, from its first argument
$Nodes | Where-Object Name -eq 'account' | ForEach-Object { $_.Arguments[0] }

# Properties by name
($Nodes | Where-Object Name -eq 'region').Properties.default

# Change something and write it back
$Nodes | Export-Kdl ./accounts.kdl
```

## Nodes

Every KDL node becomes a `[pscustomobject]` with these properties, and `ConvertTo-Kdl` and `Export-Kdl` take objects (or hashtables) of the same shape. Only `Name` is required when you build one yourself.

| Property | Holds |
|----------|-------|
| `Name` | The node name |
| `Arguments` | The positional values, as an array |
| `Properties` | The `key=value` pairs, as an object; read them as `.Properties.<key>`. When a key repeats, the last value wins, as the KDL spec says |
| `Children` | The child nodes, as an array of objects of this same shape |
| `Type` | The node's type annotation, such as `server` in `(server)web`, or `$null` |

Values map to .NET types the way `ConvertFrom-Json` maps JSON:

| KDL | PowerShell |
|-----|------------|
| `"text"`, `bare-word`, raw and multi-line strings | `[string]` |
| `42`, `0xff`, `0o17`, `0b101` | `[long]`, or `[decimal]` beyond its range |
| `1.5`, `1.0`, `#inf`, `#-inf`, `#nan` | `[double]`: any number written with a decimal point |
| `#true`, `#false` | `[bool]` |
| `#null` | `$null` |

On the way out, a `[double]` always keeps its decimal point, so `1.0` survives a round trip; `[datetime]` is written as an ISO 8601 string and an enum as its name. KdlSharp holds every number as a `[decimal]`, so a `[double]` beyond about ±7.9e28, or too small to survive as one, is refused rather than rounded. An exponent in the source, like `1e3`, comes back as `1000`.

Type annotations on individual values, like `(u8)7`, are dropped when parsing.

## Getting Help

```powershell
Get-Command -Module Kdl
Get-Help Import-Kdl -Full
```

## Links

- [KDL specification](https://kdl.dev/)
- [KdlSharp](https://github.com/AndreyAkinshin/KdlSharp)

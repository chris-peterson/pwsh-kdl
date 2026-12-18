# Kdl

> Read and write KDL documents from PowerShell

[![GitHub](https://img.shields.io/github/license/chris-peterson/pwsh-kdl)](https://github.com/chris-peterson/pwsh-kdl/blob/main/LICENSE)

## Overview

`Kdl` wraps [KdlSharp](https://github.com/AndreyAkinshin/KdlSharp) so PowerShell can parse and format [KDL](https://kdl.dev/) documents. Cmdlets return KdlSharp's own `KdlDocument`, so everything KdlSharp offers (queries, schema validation) is a method call away.

## Installation

```powershell
Install-PSResource Kdl
```

## Quick Start

```powershell
$Doc = Import-Kdl ./accounts.kdl

# Top-level nodes
$Doc.Nodes.Name

# Each account's name, from its first argument
$Doc.Nodes | Where-Object Name -eq 'account' | ForEach-Object { $_.Arguments[0].AsString() }

# KdlSharp's query language
$Doc.Query('account')

# Back to text
$Doc | ConvertTo-Kdl
```

## Getting Help

```powershell
Get-Command -Module Kdl
Get-Help Import-Kdl -Full
```

## Links

- [KDL specification](https://kdl.dev/)
- [KdlSharp](https://github.com/AndreyAkinshin/KdlSharp)

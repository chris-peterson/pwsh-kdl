---
document type: cmdlet
external help file: Kdl-Help.xml
HelpUri: https://chris-peterson.github.io/pwsh-kdl/#/Kdl/Import-Kdl
Locale: en-US
Module Name: Kdl
ms.date: 12/18/2026
PlatyPS schema version: 2024-05-01
title: Import-Kdl
---

# Import-Kdl

## SYNOPSIS

Reads a KDL file into one object per top-level node.

## SYNTAX

### __AllParameterSets

```
Import-Kdl [-Path] <string> [-Version <string>] [<CommonParameters>]
```

## ALIASES

## DESCRIPTION

Parses each file named and emits a plain object for each top-level node, the way Import-Csv emits one object per row. Accepts files piped from Get-ChildItem.

## EXAMPLES

### Example 1: List the accounts in a file

```powershell
Import-Kdl ./accounts.kdl | Where-Object Name -eq 'account' | ForEach-Object { $_.Arguments[0] }
```

### Example 2: Read a child node's value

```powershell
$Account = Import-Kdl ./accounts.kdl | Select-Object -First 1
($Account.Children | Where-Object Name -eq 'role').Arguments[0]
```

### Example 3: Parse every KDL file in a folder

```powershell
Get-ChildItem *.kdl | Import-Kdl
```

## PARAMETERS

### -Path

The KDL file to read.

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- FullName
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Version

The KDL version to parse as. Auto, the default, accepts either.

```yaml
Type: System.String
DefaultValue: Auto
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.String

A file path, or a file from Get-ChildItem.

## OUTPUTS

### Kdl.Node

One object per top-level node, across all files read.

## NOTES

Each node is a plain object with Name, Arguments, Properties, Children, and Type. See https://chris-peterson.github.io/pwsh-kdl/#/?id=nodes for how KDL values map to PowerShell types.

## RELATED LINKS

- [Export-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/Export-Kdl)
- [ConvertFrom-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/ConvertFrom-Kdl)
- [KDL specification](https://kdl.dev/)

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

Reads a KDL file into a KdlDocument.

## SYNTAX

### __AllParameterSets

```
Import-Kdl [-Path] <string> [-Version <string>] [<CommonParameters>]
```

## ALIASES

## DESCRIPTION

Parses each file named and returns one KdlSharp.KdlDocument per file.
Accepts
files piped from Get-ChildItem.

## EXAMPLES

### EXAMPLE 1

(Import-Kdl ./accounts.kdl).Nodes | Where-Object Name -eq 'account' | ForEach-Object { $_.Arguments[0].AsString() }

Lists the name of every account in the file.

### EXAMPLE 2

Get-ChildItem *.kdl | Import-Kdl

Parses every KDL file in the current directory.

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

The KDL version to parse as.
Auto, the default, accepts either.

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

### KdlSharp.KdlDocument

One parsed document per file. Walk `.Nodes`; each node has `.Name`, `.Arguments`, `.Properties`, and `.Children`.

## NOTES

## RELATED LINKS

- [ConvertFrom-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/ConvertFrom-Kdl)
- [ConvertTo-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/ConvertTo-Kdl)
- [KDL specification](https://kdl.dev/)

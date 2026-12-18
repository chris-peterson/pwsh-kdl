---
document type: cmdlet
external help file: Kdl-Help.xml
HelpUri: https://chris-peterson.github.io/pwsh-kdl/#/Kdl/ConvertFrom-Kdl
Locale: en-US
Module Name: Kdl
ms.date: 12/18/2026
PlatyPS schema version: 2024-05-01
title: ConvertFrom-Kdl
---

# ConvertFrom-Kdl

## SYNOPSIS

Parses KDL text into one object per top-level node.

## SYNTAX

### __AllParameterSets

```
ConvertFrom-Kdl [-InputObject] <string> [-Version <string>] [<CommonParameters>]
```

## ALIASES

## DESCRIPTION

Takes KDL text as a string, or as lines from the pipeline (such as Get-Content without -Raw), and emits a plain object for each top-level node. Children are nested objects of the same shape.

## EXAMPLES

### Example 1: Read a node's properties

```powershell
$Server = 'server host="localhost" port=8080' | ConvertFrom-Kdl
$Server.Properties.port   # 8080
```

### Example 2: Filter a file by node name

```powershell
Get-Content ./accounts.kdl | ConvertFrom-Kdl | Where-Object Name -eq 'account'
```

## PARAMETERS

### -InputObject

The KDL text. Lines piped in one at a time are joined before parsing.

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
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

KDL text, as one string or as lines piped in one at a time.

## OUTPUTS

### Kdl.Node

One object per top-level node.

## NOTES

Each node is a plain object with Name, Arguments, Properties, Children, and Type. See https://chris-peterson.github.io/pwsh-kdl/#/?id=nodes for how KDL values map to PowerShell types.

## RELATED LINKS

- [Import-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/Import-Kdl)
- [ConvertTo-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/ConvertTo-Kdl)
- [KDL specification](https://kdl.dev/)

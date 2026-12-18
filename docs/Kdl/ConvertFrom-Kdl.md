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

Parses KDL text into a KdlDocument.

## SYNTAX

### __AllParameterSets

```
ConvertFrom-Kdl [-InputObject] <string> [-Version <string>] [<CommonParameters>]
```

## ALIASES

## DESCRIPTION

Takes KDL text as a string, or as lines from the pipeline (such as Get-Content
without -Raw), and returns a KdlSharp.KdlDocument.
Walk its Nodes; each node
has a Name, Arguments, Properties, and Children.

## EXAMPLES

### EXAMPLE 1

'server host="localhost" port=8080' | ConvertFrom-Kdl

Parses a one-node document.

### EXAMPLE 2

(Get-Content -Raw ./accounts.kdl | ConvertFrom-Kdl).Nodes | Where-Object Name -eq 'account'

Lists the account nodes of a file.

## PARAMETERS

### -InputObject

The KDL text.
Lines piped in one at a time are joined before parsing.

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

KDL text, as one string or as lines piped in one at a time.

## OUTPUTS

### KdlSharp.KdlDocument

The parsed document. Walk `.Nodes`; each node has `.Name`, `.Arguments`, `.Properties`, and `.Children`.

## NOTES

## RELATED LINKS

- [Import-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/Import-Kdl)
- [ConvertTo-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/ConvertTo-Kdl)
- [KDL specification](https://kdl.dev/)

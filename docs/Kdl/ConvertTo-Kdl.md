---
document type: cmdlet
external help file: Kdl-Help.xml
HelpUri: https://chris-peterson.github.io/pwsh-kdl/#/Kdl/ConvertTo-Kdl
Locale: en-US
Module Name: Kdl
ms.date: 12/18/2026
PlatyPS schema version: 2024-05-01
title: ConvertTo-Kdl
---

# ConvertTo-Kdl

## SYNOPSIS

Writes a KdlDocument back out as KDL text.

## SYNTAX

### __AllParameterSets

```
ConvertTo-Kdl [-InputObject] <KdlDocument> [-Version <string>] [<CommonParameters>]
```

## ALIASES

## DESCRIPTION

Formats a KdlSharp.KdlDocument, such as one from Import-Kdl or ConvertFrom-Kdl,
as a KDL string.

## EXAMPLES

### EXAMPLE 1

Import-Kdl ./accounts.kdl | ConvertTo-Kdl

Round-trips a file through the parser and formatter.

## PARAMETERS

### -InputObject

The document to format.

```yaml
Type: KdlSharp.KdlDocument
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

The KDL version to write.
V2, the default, writes #true, #false, and #null.

```yaml
Type: System.String
DefaultValue: V2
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

### KdlSharp.KdlDocument

A document from Import-Kdl or ConvertFrom-Kdl.

## OUTPUTS

### System.String

The document as KDL text.

## NOTES

## RELATED LINKS

- [Import-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/Import-Kdl)
- [ConvertFrom-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/ConvertFrom-Kdl)

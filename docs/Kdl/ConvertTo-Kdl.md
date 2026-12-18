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

Formats node objects as KDL text.

## SYNTAX

### __AllParameterSets

```
ConvertTo-Kdl [-InputObject] <Object[]> [-Version <string>] [<CommonParameters>]
```

## ALIASES

## DESCRIPTION

Collects every object from the pipeline into one KDL document and returns it as a string. Takes the objects Import-Kdl and ConvertFrom-Kdl emit, or any object or hashtable with a Name and, optionally, Arguments, Properties, Children, and Type.

## EXAMPLES

### Example 1: Round-trip a file

```powershell
Import-Kdl ./accounts.kdl | ConvertTo-Kdl
```

### Example 2: Build a document by hand

```powershell
[pscustomobject]@{
    Name       = 'server'
    Arguments  = 'web'
    Properties = [ordered]@{ port = 8080; tls = $true }
    Children   = @{ Name = 'db'; Arguments = 'postgres' }
} | ConvertTo-Kdl

# server "web" port=8080 tls=#true {
#     db "postgres"
# }
```

## PARAMETERS

### -InputObject

The nodes to write. Each needs a Name; Arguments, Properties (a hashtable or object), Children, and Type are optional.

```yaml
Type: System.Object[]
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

The KDL version to write. V2, the default, writes #true, #false, and #null; V1 writes true, false, and null.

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

### System.Object[]

Node objects or hashtables.

## OUTPUTS

### System.String

The whole document as KDL text.

## NOTES

Each node is a plain object with Name, Arguments, Properties, Children, and Type. See https://chris-peterson.github.io/pwsh-kdl/#/?id=nodes for how KDL values map to PowerShell types.

## RELATED LINKS

- [Export-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/Export-Kdl)
- [ConvertFrom-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/ConvertFrom-Kdl)
- [KDL specification](https://kdl.dev/)

---
document type: cmdlet
external help file: Kdl-Help.xml
HelpUri: https://chris-peterson.github.io/pwsh-kdl/#/Kdl/Export-Kdl
Locale: en-US
Module Name: Kdl
ms.date: 12/18/2026
PlatyPS schema version: 2024-05-01
title: Export-Kdl
---

# Export-Kdl

## SYNOPSIS

Writes node objects to a KDL file.

## SYNTAX

### __AllParameterSets

```
Export-Kdl [-Path] <string> -InputObject <Object[]> [-Version <string>] [-NoClobber] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## ALIASES

## DESCRIPTION

Collects every object from the pipeline into one KDL document and writes it to a file, the way Export-Csv does. Takes the same input as ConvertTo-Kdl. Overwrites an existing file unless -NoClobber is set.

## EXAMPLES

### Example 1: Rewrite a file after changing it

```powershell
$Nodes = Import-Kdl ./accounts.kdl
($Nodes | Where-Object Name -eq 'region').Properties.default = $false
$Nodes | Export-Kdl ./accounts.kdl
```

### Example 2: Write a new file from hashtables

```powershell
@{ Name = 'account'; Arguments = 'sandbox'; Children = @{ Name = 'role'; Arguments = 'admin' } } |
    Export-Kdl ./sandbox.kdl -NoClobber
```

## PARAMETERS

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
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

### -InputObject

The nodes to write. Each needs a Name; Arguments, Properties (a hashtable or object), Children, and Type are optional.

```yaml
Type: System.Object[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -NoClobber

Fail instead of overwriting a file that already exists.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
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

### -Path

The file to write. Relative paths resolve against the current location.

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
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
DefaultValue: ''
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

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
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

### System.Object

None. Export-Kdl writes the file and returns nothing.

## NOTES

Each node is a plain object with Name, Arguments, Properties, Children, and Type. See https://chris-peterson.github.io/pwsh-kdl/#/?id=nodes for how KDL values map to PowerShell types.

## RELATED LINKS

- [Import-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/Import-Kdl)
- [ConvertTo-Kdl](https://chris-peterson.github.io/pwsh-kdl/#/Kdl/ConvertTo-Kdl)
- [KDL specification](https://kdl.dev/)

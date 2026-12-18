# Changelog

All notable changes to Kdl are recorded here, newest first.

## [Unreleased]

## [0.1.1] - 2026-12-18

### Changes
- `Import-Kdl` and `ConvertFrom-Kdl` emit one plain object per top-level node (`Name`, `Arguments`, `Properties`, `Children`, `Type`) with values as ordinary .NET types, instead of returning KdlSharp's `KdlDocument`. Your code no longer touches KdlSharp: `$Doc.Nodes | ... $_.Arguments[0].AsString()` becomes `Import-Kdl $Path | ... $_.Arguments[0]`.
- `ConvertTo-Kdl` takes those objects, or any object or hashtable with a `Name`, instead of a `KdlDocument`.

### Features
- `Export-Kdl` writes nodes to a file, with `-NoClobber` and `-WhatIf`.

### Bug Fixes
- `ConvertTo-Kdl` keeps every digit of numbers at or above 1e10 or below 0.0001. KdlSharp's writer shortened them to 7 significant digits, so `111111111111` came out as `1.111111E+011` and read back as `111111100000`.
- A number written with a decimal point, like `1.0`, stays one through a round trip.

## [0.1.0] - 2026-12-18

### Features
- `Import-Kdl`, `ConvertFrom-Kdl`, and `ConvertTo-Kdl` read and write [KDL](https://kdl.dev/) documents through [KdlSharp](https://github.com/AndreyAkinshin/KdlSharp) 1.1.0.

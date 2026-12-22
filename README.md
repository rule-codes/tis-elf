# tis-elf

Reads 64-bit ELF relocatable objects: sections, symbols and relocations, in plain Swift.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/tis-elf", branch: "main")`
- `.product(name: "TIS ELF", package: "tis-elf")`

## Products

- `TIS ELF` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### TIS_ELF

- `TIS.ELF` (enum)
- `TIS.ELF.Error` (enum)
- `TIS.ELF.File` (struct)
- `TIS.ELF.Machine` (enum)
- `TIS.ELF.Relocation` (struct)
- `TIS.ELF.Relocation.AArch64` (enum)
- `TIS.ELF.Relocation.AMD64` (enum)
- `TIS.ELF.Section` (struct)
- `TIS.ELF.Symbol` (struct)

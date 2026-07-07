[中文](./README.md) | [English](./README.en.md)

# tools

## Module Responsibility

The `tools/` directory contains host-side utilities used during build. In this tree the key file is `tools/build.c`, which creates the bootable `Image` consumed by BIOS and the boot assembly.

## Key Files

- `tools/build.c`: validates and combines boot sector, setup code, and system image.

## Core Data Structures

- Minix/a.out header expectations.
- `SETUP_SECTS` fixed setup size.
- Root-device major/minor bytes written into the boot sector.
- Raw output stream layout.

## Key Flows

```text
boot/bootsect + boot/setup + tools/system -> tools/build -> Image
```

`build.c` strips headers where needed, pads setup to four sectors, writes the root-device field, and emits a raw boot image to stdout.

## Relationships With Other Modules

- Top-level `Makefile` invokes `tools/build` after linking `tools/system`.
- `boot/bootsect.s` assumes the exact layout emitted by `build.c`.
- Root-device defaults come from the build command and kernel headers.

## Recommended Reading Order

1. Top-level `Makefile` `Image` target.
2. `tools/build.c` argument handling.
3. Bootsect validation and root-device writing.
4. Setup padding logic.
5. System image copying.

## Common Misunderstandings

- `tools/build` runs on the host; it is not part of the booted kernel.
- `Image` is a raw byte layout, not an executable for macOS/Linux user space.
- The four-sector setup limit is part of the boot ABI.
- Changing this tool requires matching changes in boot assembly.

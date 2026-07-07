[中文](./README.md) | [English](./README.en.md)

# boot

## Module Responsibility

The `boot/` directory contains the earliest code executed by the machine. It starts in 16-bit real mode, loads the rest of the kernel image, collects BIOS-provided hardware information, switches to protected mode, enables paging, and finally transfers control to `init/main.c`.

## Key Files

- `boot/bootsect.s`: first-stage boot sector loaded by BIOS at `0x7c00`.
- `boot/setup.s`: second-stage real-mode setup code.
- `boot/head.s`: first 32-bit protected-mode code and early paging setup.

## Core Data Structures

- Boot sector layout with the `0xAA55` signature.
- BIOS parameter area copied near `0x90000`.
- Temporary GDT and IDT descriptors.
- Early page directory and page tables used by `head.s`.
- Root-device field written by `tools/build.c` and consumed by `bootsect.s`.

## Key Flows

```text
BIOS -> boot/bootsect.s -> boot/setup.s -> boot/head.s -> init/main.c
```

`bootsect.s` relocates itself, loads setup and system sectors, then jumps to setup. `setup.s` gathers hardware data, prepares descriptor tables, enables A20, remaps the PIC, and enters protected mode. `head.s` initializes segments, stack, descriptors, and paging before entering C code.

## Relationships With Other Modules

- `tools/build.c` creates the image layout expected by `bootsect.s`.
- `init/main.c` is the first C function reached after boot assembly.
- `include/linux/config.h` defines constants such as root-device defaults.
- Later memory-management code assumes the early paging layout created here.

## Recommended Reading Order

1. `tools/build.c` for image layout.
2. `boot/bootsect.s` for BIOS loading and relocation.
3. `boot/setup.s` for real-mode hardware preparation.
4. `boot/head.s` for protected-mode and paging setup.
5. `init/main.c` for the C-side continuation.

## Common Misunderstandings

- Protected mode and paging are separate steps.
- Setup code can still call BIOS; `head.s` cannot.
- The `Image` file is a raw boot layout, not an archive format.
- `startup_32` is the actual label in `boot/head.s`.
- Early page tables map low memory so the kernel can continue running after paging is enabled.

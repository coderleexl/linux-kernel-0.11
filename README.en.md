[中文](./README.md) | [English](./README.en.md)

# Linux 0.11 Kernel Source Training Edition

This repository is a training-oriented Linux 0.11 source tree for new engineers. It preserves the original Linux 0.11 layout and historical coding style while adding teaching annotations, a module knowledge base, and a seven-day training curriculum.

## Repository Contents

- `boot/`: boot sector, setup stage, protected-mode entry, and early paging.
- `init/`: C entry point and early kernel initialization.
- `kernel/`: scheduling, processes, system calls, interrupts, traps, and driver subdirectories.
- `mm/`: physical pages, page tables, copy-on-write, and page-fault handling.
- `fs/`: Minix filesystem, inodes, buffer cache, pathname lookup, and file I/O.
- `lib/`: user-space syscall wrappers and small C library helpers.
- `include/`: kernel structures, constants, syscall declarations, and hardware definitions.
- `tools/`: host-side tooling for building the bootable `Image`.
- `docs/knowledge/`: module-oriented source knowledge base.
- `docs/training/`: seven-day onboarding curriculum.

## Reading Path

1. Start with the [knowledge base](docs/knowledge/README.en.md) to build a module map.
2. Follow [Day 1: Boot Flow](docs/training/day-01-boot.en.md) through [Day 7: System Calls and libc](docs/training/day-07-syscall-lib.en.md).
3. Return to the source and trace the main paths: boot, scheduling, memory, filesystem, device I/O, and system calls.

## Build Notes

Linux 0.11 targets 32-bit x86/i386 and a BIOS boot environment. The original Makefile expects historical tools such as `as86`, `ld86`, `gas`, `gld`, and old GCC options. Modern macOS cannot build or run this kernel natively; use an x86-compatible toolchain and boot the resulting image in QEMU or Bochs.

## Languages

Public documentation is available in Chinese and English. Chinese files are the default entry points; English files use the `.en.md` suffix.

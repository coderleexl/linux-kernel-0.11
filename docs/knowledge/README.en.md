[中文](./README.md) | [English](./README.en.md)

# Linux 0.11 Source Knowledge Base

This directory is the source map for the Linux 0.11 training project. It does not replace the source code; it prepares readers by explaining module boundaries, key data structures, typical call chains, and recommended reading order.

## Reading Path

1. `boot/`: BIOS loading, real-mode setup, protected-mode entry, and paging in `head.s`.
2. `init/` and `kernel/`: `main()` initialization order, traps, interrupts, scheduling, processes, and system-call entry.
3. `mm/`: physical page management, page tables, copy-on-write, and page faults.
4. `fs/`: file descriptors, pathnames, inodes, buffer cache, and block-device I/O.
5. `drivers/`: block request queues, hard disk, floppy, ramdisk, TTY, console, keyboard, and serial paths.
6. `lib/`: user-space syscall wrappers and the `_syscall` mechanism.
7. `include/`: structures, macros, syscall numbers, device registers, and kernel constants.
8. `tools/`: `tools/build.c` and the `bootsect + setup + system` image layout.

## Module Index

- [boot](boot/README.en.md): boot sector, setup, protected-mode entry, and early paging.
- [kernel](kernel/README.en.md): processes, scheduling, traps, interrupts, system calls, printk, and panic.
- [mm](mm/README.en.md): physical memory, page tables, copy-on-write, and page faults.
- [fs](fs/README.en.md): Minix filesystem, buffer cache, inodes, superblocks, pathname lookup, and read/write.
- [drivers](drivers/README.en.md): block and character drivers under `kernel/blk_drv/` and `kernel/chr_drv/`.
- [lib](lib/README.en.md): user-space syscall wrappers, strings, and simplified malloc.
- [tools](tools/README.en.md): image construction tooling.
- [include](include/README.en.md): public headers, kernel structures, syscall table declarations, and hardware macros.

## Practice Advice

- Read the training course first, then use this knowledge base for module-level lookup.
- For each flow, track the entry point, core state, and exit condition.
- Keep notes on shared state such as `current`, `task[]`, `mem_map[]`, `buffer_head`, `inode_table`, and `request[]`.
- For assembly, focus on registers, segment registers, stack layout, and jump targets.
- Preserve historical behavior; avoid modernizing the code while studying it.

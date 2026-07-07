[中文](./README.md) | [English](./README.en.md)

# mm

## Module Responsibility

The `mm/` directory manages physical pages, page tables, copy-on-write, and page faults. Linux 0.11 keeps this subsystem compact, making it useful for understanding early virtual memory design.

## Key Files

- `memory.c`: physical page accounting, page-table operations, COW, and fault handlers.
- `page.s`: low-level page-fault assembly entry.
- `include/linux/mm.h`: memory-related declarations.

## Core Data Structures

- `mem_map[]`: reference counts for physical pages.
- Page directory and page-table entries.
- `HIGH_MEMORY`, `LOW_MEM`, and page-size constants.
- Task LDT entries that define user-space address ranges.

## Key Flows

```text
page fault -> mm/page.s -> do_no_page()/do_wp_page() -> page table update -> iret
fork() -> copy_page_tables() -> write-protect shared pages
exit() -> free_page_tables() -> release process memory
```

## Relationships With Other Modules

- `kernel/fork.c` depends on `copy_page_tables()`.
- `fs/exec.c` uses memory routines when loading programs.
- `kernel/system_call.s` and traps route page faults into `page.s`.
- `include/linux/sched.h` links process state with address-space metadata.

## Recommended Reading Order

1. `include/linux/mm.h`
2. `mm/page.s`
3. `mm/memory.c` allocation helpers.
4. `copy_page_tables()` and `free_page_tables()`.
5. `do_wp_page()` and `do_no_page()`.

## Common Misunderstandings

- Copy-on-write is implemented by write-protecting shared mappings.
- `mem_map[]` counts physical page references, not virtual mappings directly.
- Page faults are normal control flow for demand loading and COW.
- Early paging from `boot/head.s` is only the initial layout; `mm/` manages runtime mappings.

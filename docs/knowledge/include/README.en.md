[中文](./README.md) | [English](./README.en.md)

# include

## Module Responsibility

The `include/` directory defines the interfaces shared by kernel, filesystem, drivers, and user-space wrappers. It contains Linux-specific headers, architecture helpers, and POSIX-like user-facing definitions.

## Key Files

- `include/linux/sched.h`: process and scheduler structures.
- `include/linux/fs.h`: filesystem, inode, file, superblock, and buffer structures.
- `include/linux/mm.h`: memory-management declarations.
- `include/linux/sys.h`: syscall table declarations.
- `include/linux/tty.h`: TTY structures and queues.
- `include/asm/*.h`: x86 inline assembly and segment helpers.
- `include/sys/*.h`, `unistd.h`, `fcntl.h`, `signal.h`: user-facing interfaces.

## Core Data Structures

- `task_struct`
- `m_inode`
- `super_block`
- `file`
- `buffer_head`
- `tty_struct`
- syscall and signal constants.

## Key Flows

Headers do not execute directly, but they define the contracts used by source flows:

```text
lib wrapper -> include/unistd.h -> system_call.s -> include/linux/sys.h -> sys_*()
fs/*.c -> include/linux/fs.h -> block drivers
kernel/*.c -> include/linux/sched.h -> scheduler/process state
```

## Relationships With Other Modules

- Every major subsystem depends on `include/linux/`.
- `include/asm/` binds C code to x86 instructions and segment access.
- User-space wrappers and kernel code share selected ABI-facing constants.

## Recommended Reading Order

1. `include/linux/sched.h`
2. `include/linux/fs.h`
3. `include/linux/mm.h`
4. `include/linux/tty.h`
5. `include/linux/sys.h`
6. `include/asm/*.h`
7. POSIX-like headers under `include/sys/` and root `include/`.

## Common Misunderstandings

- Headers are part of the architecture, not just declarations.
- Linux 0.11 exposes many implementation details through shared structures.
- `include/asm/` is x86-specific and blocks portability to non-x86 targets.
- Some headers serve both kernel and small user-space library code.

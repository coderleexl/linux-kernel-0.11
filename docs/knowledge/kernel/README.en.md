[中文](./README.md) | [English](./README.en.md)

# kernel

## Module Responsibility

The `kernel/` directory implements the core runtime of Linux 0.11: scheduling, process creation and exit, system calls, traps, signals, timers, panic handling, printing, and driver subdirectories.

## Key Files

- `sched.c`: scheduler, sleep/wakeup, timers, and task switching.
- `fork.c`: process creation and task slot setup.
- `exit.c`: process exit, wait, and reparenting.
- `signal.c`: signal delivery and handler setup.
- `system_call.s`: `int 0x80` entry path and return-to-user logic.
- `traps.c`: exception and trap-gate setup.
- `printk.c`, `panic.c`: kernel diagnostics.

## Core Data Structures

- `task_struct` and `task[]`.
- `current` task pointer.
- TSS/LDT descriptors for each task.
- System-call table and syscall numbers.
- Signal masks, alarms, and process states.

## Key Flows

```text
timer interrupt -> do_timer() -> schedule() -> switch_to()
lib wrapper -> int 0x80 -> system_call.s -> sys_call_table -> sys_*()
fork() -> sys_fork -> copy_process() -> new task_struct
```

## Relationships With Other Modules

- `mm/` provides copy-on-write and page-table copying for `fork()`.
- `fs/` provides file descriptors, inode references, and executable loading.
- `kernel/blk_drv/` and `kernel/chr_drv/` implement device-facing work.
- `include/linux/sched.h` defines process state shared across modules.

## Recommended Reading Order

1. `include/linux/sched.h`
2. `kernel/sched.c`
3. `kernel/system_call.s`
4. `kernel/fork.c`
5. `kernel/exit.c`
6. `kernel/signal.c`
7. `kernel/traps.c`

## Common Misunderstandings

- Linux 0.11 process switching depends heavily on x86 TSS/LDT hardware.
- `schedule()` chooses among a fixed-size task array, not modern run queues.
- `fork()` does not eagerly copy all memory; it relies on copy-on-write.
- Returning from a syscall may also trigger scheduling or signal handling.

[中文](./day-07-syscall-lib.md) | [English](./day-07-syscall-lib.en.md)

# System Calls, libc Wrappers, and Integration

## Learning Goals

- Understand user/kernel boundary, syscall wrappers, syscall table, and end-to-end source reading.
- Locate the source files that implement the day's main path.
- Explain the key data structures and state transitions before reading every line.
- Practice tracing one concrete path from entry point to return.

## Prerequisites

- Comfortable reading C and x86 assembly at a high level.
- Basic operating-system concepts: interrupts, processes, virtual memory, files, and devices.
- Awareness that Linux 0.11 targets 32-bit x86/i386, not modern macOS-native execution.

## Source Map

Use the Chinese source annotations and module README files as the primary map. Start from the files named in the corresponding Chinese training day, then follow calls into adjacent modules only when needed.

## Core Concepts

- Historical Linux 0.11 code is compact and stateful; many flows depend on global arrays and CPU registers.
- The important reading unit is a flow: entry point, shared state, helper calls, and exit condition.
- Assembly files usually establish machine state; C files usually operate on kernel data structures.

## Key Flows

```text
lib wrapper -> int 0x80 -> system_call.s -> sys_call_table -> sys_*()
```

Trace this flow once on paper before deep-reading helper functions.

## Call Chains

- Identify the first instruction or C function in the flow.
- Mark every boundary crossing: BIOS to boot code, assembly to C, user mode to kernel mode, filesystem to driver, or interrupt to scheduler.
- Record the structure or register that carries state across each boundary.

## Key Data Structures

Focus on the structures used by this day's flow. Common examples across the course include `task_struct`, `mem_map[]`, `buffer_head`, `m_inode`, `super_block`, `file`, `tty_struct`, descriptor tables, page tables, and request queues.

## File Reading Order

1. Read the module README for this day.
2. Read the main source file named in the source map.
3. Read the headers that define the structures used by that file.
4. Follow only the helper functions needed to complete the main flow.
5. Return to the training exercises and explain the path without looking at the source.

## Difficult Points

- Do not confuse historical implementation constraints with modern Linux behavior.
- Keep user-space, kernel-space, and hardware state separate.
- In assembly, track registers, stack layout, segment registers, and jump targets.
- In C, track global state and reference counts.

## Debugging or Experiment Suggestions

- Build only in a prepared x86-compatible Linux 0.11 environment.
- On macOS, treat this repository mainly as source material unless a cross-toolchain and emulator are configured.
- Use QEMU or Bochs for runtime experiments after a compatible `Image` is produced.
- Add notes beside the source rather than changing behavior while learning.

## Exercises

1. Draw the day's main call chain from memory.
2. List three pieces of state that change during the flow.
3. Identify one place where x86-specific behavior matters.
4. Explain what would break if a key structure field or register value were wrong.
5. Compare the Linux 0.11 mechanism with how modern Linux likely differs.

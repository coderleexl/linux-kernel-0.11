[中文](./README.md) | [English](./README.en.md)

# lib

## Module Responsibility

The `lib/` directory contains small user-space helpers and syscall wrappers used by the early system. It is not a full libc; it mainly demonstrates how user code crosses into the kernel.

## Key Files

- `_exit.c`, `close.c`, `dup.c`, `execve.c`, `open.c`, `setsid.c`, `wait.c`, `write.c`: syscall wrappers.
- `string.c`: string helpers.
- `ctype.c`: character classification.
- `malloc.c`: simplified allocator.
- `errno.c`: error variable storage.

## Core Data Structures

- Syscall wrapper macros from headers.
- User-space `errno`.
- Minimal heap metadata in `malloc.c`.

## Key Flows

```text
lib/open.c -> _syscall macro -> int 0x80 -> kernel/system_call.s -> sys_open()
lib/write.c -> sys_write -> fs/read_write.c or device path
```

## Relationships With Other Modules

- `include/unistd.h` defines syscall wrapper macros and numbers.
- `kernel/system_call.s` handles the actual transition.
- `fs/` and `kernel/` implement the backing `sys_*` functions.

## Recommended Reading Order

1. `include/unistd.h`
2. syscall wrapper files in `lib/`
3. `kernel/system_call.s`
4. matching `sys_*` implementation.
5. `string.c`, `ctype.c`, and `malloc.c` for support helpers.

## Common Misunderstandings

- These wrappers are user-space code, not kernel implementations.
- A wrapper and a `sys_*` function are separate layers.
- This directory is intentionally tiny compared with modern libc.
- Error handling crosses the user/kernel boundary through return values and `errno`.

# Linux 0.11 Training Annotation and Knowledge Base Design

## Objective

Build a training-oriented version of this Linux 0.11 source tree for new engineers. The result will combine Chinese teaching annotations in source files, a Markdown knowledge base for source lookup, and a day-by-day training curriculum.

The work covers the full repository, but implementation must proceed in stages so each phase is reviewable and useful on its own.

## Audience

The materials target two reader groups:

- Engineers with C experience but little kernel development background.
- Engineers with operating-system coursework who need a fast path into the Linux 0.11 source.

The content should explain kernel concepts and source flow, but it should not become a general C programming course.

## Product Structure

### Source Annotation Layer

Existing `.c`, `.s`, `.S`, and `.h` files will receive Chinese teaching annotations. The code behavior, historical naming, and original formatting style must remain intact.

Annotations should explain:

- File responsibility in Linux 0.11.
- Important functions and data structures.
- Hidden dependencies on global state, CPU state, page tables, interrupts, devices, or kernel conventions.
- Complex control flow, assembly transitions, and hardware interactions.

Annotations should not translate every simple statement line by line.

### Knowledge Base Layer

Create a source-oriented knowledge base under:

```text
docs/knowledge/
  README.md
  boot/
  kernel/
  mm/
  fs/
  drivers/
  lib/
  tools/
  include/
```

Each module `README.md` should use this structure:

```md
# Module Name

## Module Responsibility
## Key Files
## Core Data Structures
## Key Flows
## Relationships With Other Modules
## Recommended Reading Order
## Common Misunderstandings
```

Complex files may also receive dedicated pages such as:

```text
docs/knowledge/fs/inode.md
docs/knowledge/kernel/sched.md
docs/knowledge/mm/memory.md
```

Per-file pages should include:

```md
# path/to/file

## File Responsibility
## Core Functions
## Key Data Structures
## Typical Call Chains
## Reading Notes
```

### Training Layer

Create day-based training materials under:

```text
docs/training/
  day-01-boot.md
  day-02-init-kernel-basics.md
  day-03-scheduling-process.md
  day-04-memory.md
  day-05-filesystem.md
  day-06-drivers.md
  day-07-syscall-lib.md
```

Each day should use this combined training and source-reading structure:

```md
# Day N: Topic

## Learning Goals
## Prerequisites
## Source Map
## Core Concepts
## Key Flows
## Call Chains
## Key Data Structures
## File Reading Order
## Difficult Points
## Debugging or Experiment Suggestions
## Exercises
```

## Seven-Day Training Plan

1. **Day 1: Boot Flow**  
   Covers `boot/` and `tools/build.c`. Explain boot sector loading, setup code, protected-mode entry, and image construction.

2. **Day 2: Initialization and Kernel Basics**  
   Covers `init/main.c`, `kernel/traps.c`, and `kernel/printk.c`. Explain early initialization, trap setup, kernel printing, and the first transition toward user mode.

3. **Day 3: Scheduling and Processes**  
   Covers `kernel/sched.c`, `kernel/fork.c`, `kernel/exit.c`, and `kernel/signal.c`. Explain `task_struct`, scheduling, process creation, exit, wait, and signal delivery.

4. **Day 4: Memory Management**  
   Covers `mm/memory.c`, `mm/page.s`, and `include/linux/mm.h`. Explain physical pages, page tables, copy-on-write, page faults, and memory lifecycle.

5. **Day 5: File System**  
   Covers `fs/` and `include/linux/fs.h`. Explain superblocks, inodes, buffer cache interaction, pathname lookup, file descriptors, and read/write paths.

6. **Day 6: Device Drivers and I/O**  
   Covers `kernel/blk_drv/` and `kernel/chr_drv/`. Explain block request queues, hard disk and floppy paths, TTY, console, keyboard, and serial drivers.

7. **Day 7: System Calls, libc Wrappers, and Integration**  
   Covers `kernel/system_call.s`, `include/linux/sys.h`, and `lib/`. Explain system-call entry, syscall tables, user/kernel boundary conventions, libc stubs, and the full flow from user code to kernel services.

## Annotation Standard

Use an in-depth teaching style:

- Add a Chinese file header to major source files.
- Add function-level comments for important functions.
- Add paragraph comments around complex logic, not one comment per obvious line.
- For assembly, explain register roles, segment use, privilege transitions, stack layout, and jump intent.
- Preserve original code behavior and historical style.

Example:

```c
/*
 * fork() 的核心工作是复制当前进程的 task_struct，并为子进程建立
 * 独立的内核栈、TSS/LDT 和页表映射。Linux 0.11 采用写时复制，
 * 因此这里不会立即复制所有物理页。
 */
```

## Implementation Phases

### Phase 1: Documentation Skeleton

Create the full `docs/knowledge/` and `docs/training/` structure. Fill module overview pages with responsibilities, file maps, reading order, and core concepts.

### Phase 2: Mainline Annotation and Deep-Dive Content

Prioritize files that form the first useful training loop:

```text
boot/bootsect.s
boot/setup.s
boot/head.s
tools/build.c
init/main.c
kernel/system_call.s
kernel/sched.c
kernel/fork.c
kernel/traps.c
mm/memory.c
mm/page.s
fs/inode.c
fs/namei.c
kernel/blk_drv/ll_rw_blk.c
kernel/chr_drv/tty_io.c
```

For these files, add source annotations and matching knowledge-base or training content.

### Phase 3: Full Repository Completion

Continue through the remaining files in:

- `kernel/`
- `fs/`
- `mm/`
- `kernel/blk_drv/`
- `kernel/chr_drv/`
- `lib/`
- `tools/`
- `include/`

Each module should end with a complete overview and enough per-file detail to support source reading.

## Validation

Each phase must produce a clear changed-file list. Source edits must preserve code behavior. Markdown documents must be readable independently of the chat history.

Preferred validation is `make` or the narrowest affected subdirectory build, such as `cd fs && make`. If the historical Linux 0.11 toolchain is unavailable, record the missing toolchain issue and validate by static inspection of affected call paths, headers, and Makefile dependencies.

Do not generate or commit large binaries, disk images, or unrelated build outputs.

## Non-Goals

- Do not modernize Linux 0.11 code.
- Do not convert the project to a new build system.
- Do not add third-party dependencies.
- Do not rewrite the kernel into a tutorial implementation.
- Do not explain basic C syntax except when it interacts with kernel mechanisms.

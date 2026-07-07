# Linux 0.11 Training Knowledge Base Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a Chinese training annotation and Markdown knowledge base for the full Linux 0.11 source tree.

**Architecture:** Preserve the historical source tree and add explanatory material around it. Source files receive in-place Chinese teaching comments, while `docs/knowledge/` provides module and file reference material and `docs/training/` provides a seven-day new-engineer curriculum.

**Tech Stack:** Linux 0.11 C and x86 assembly source, Makefiles, Markdown documentation. Historical build tools include `as86`, `ld86`, `gas`, `gld`, and legacy GCC flags.

---

## File Structure

Create:

- `docs/knowledge/README.md`: top-level map of the Linux 0.11 knowledge base.
- `docs/knowledge/boot/README.md`: boot module overview.
- `docs/knowledge/kernel/README.md`: kernel core overview.
- `docs/knowledge/mm/README.md`: memory management overview.
- `docs/knowledge/fs/README.md`: filesystem overview.
- `docs/knowledge/drivers/README.md`: block and character driver overview.
- `docs/knowledge/lib/README.md`: libc wrapper overview.
- `docs/knowledge/tools/README.md`: image build tool overview.
- `docs/knowledge/include/README.md`: header and structure overview.
- `docs/training/day-01-boot.md`: boot-flow training day.
- `docs/training/day-02-init-kernel-basics.md`: initialization and kernel basics training day.
- `docs/training/day-03-scheduling-process.md`: scheduling and process training day.
- `docs/training/day-04-memory.md`: memory training day.
- `docs/training/day-05-filesystem.md`: filesystem training day.
- `docs/training/day-06-drivers.md`: driver and I/O training day.
- `docs/training/day-07-syscall-lib.md`: syscall and libc integration training day.

Modify first-pass mainline source files:

- `boot/bootsect.s`
- `boot/setup.s`
- `boot/head.s`
- `tools/build.c`
- `init/main.c`
- `kernel/system_call.s`
- `kernel/sched.c`
- `kernel/fork.c`
- `kernel/traps.c`
- `mm/memory.c`
- `mm/page.s`
- `fs/inode.c`
- `fs/namei.c`
- `kernel/blk_drv/ll_rw_blk.c`
- `kernel/chr_drv/tty_io.c`

Modify later full-coverage files:

- Remaining files under `kernel/`, `fs/`, `mm/`, `kernel/blk_drv/`, `kernel/chr_drv/`, `lib/`, `tools/`, and `include/`.

This checkout currently has no `.git` directory. Skip commit steps unless execution happens in a Git-backed copy.

---

### Task 1: Create Documentation Skeleton

**Files:**
- Create: `docs/knowledge/README.md`
- Create: `docs/knowledge/boot/README.md`
- Create: `docs/knowledge/kernel/README.md`
- Create: `docs/knowledge/mm/README.md`
- Create: `docs/knowledge/fs/README.md`
- Create: `docs/knowledge/drivers/README.md`
- Create: `docs/knowledge/lib/README.md`
- Create: `docs/knowledge/tools/README.md`
- Create: `docs/knowledge/include/README.md`
- Create: `docs/training/day-01-boot.md`
- Create: `docs/training/day-02-init-kernel-basics.md`
- Create: `docs/training/day-03-scheduling-process.md`
- Create: `docs/training/day-04-memory.md`
- Create: `docs/training/day-05-filesystem.md`
- Create: `docs/training/day-06-drivers.md`
- Create: `docs/training/day-07-syscall-lib.md`

- [ ] **Step 1: Create documentation directories**

Run:

```bash
mkdir -p docs/knowledge/{boot,kernel,mm,fs,drivers,lib,tools,include} docs/training
```

Expected: command exits with status 0.

- [ ] **Step 2: Write the knowledge base index**

Create `docs/knowledge/README.md` with this content:

```md
# Linux 0.11 源码知识库

本知识库面向新员工源码研读，按模块解释 Linux 0.11 的启动、初始化、进程、内存、文件系统、设备驱动、系统调用和用户态封装。

## 阅读路径

1. `boot/`：理解内核如何被装载并进入保护模式。
2. `kernel/`：理解中断、系统调用、调度和进程生命周期。
3. `mm/`：理解分页、缺页异常和写时复制。
4. `fs/`：理解超级块、inode、目录项和文件读写路径。
5. `drivers/`：理解块设备请求队列、TTY、控制台和键盘输入。
6. `lib/`：理解用户态系统调用封装。
7. `include/`：回看核心结构体和常量定义。

## 学习方法

先读模块 README，再按推荐顺序进入源码。遇到跨模块调用时，优先追踪调用链和状态变化，而不是逐行阅读所有实现。
```

- [ ] **Step 3: Write module README files**

For each module README, use the exact headings:

```md
# 模块名称

## 模块职责

## 关键文件

## 核心数据结构

## 关键流程

## 与其他模块的关系

## 推荐阅读顺序

## 常见误区
```

Replace `模块名称` with `boot`, `kernel`, `mm`, `fs`, `drivers`, `lib`, `tools`, or `include`, and fill each section with concrete facts from the corresponding source directory. Keep each README focused on 80-160 lines.

- [ ] **Step 4: Write seven training day files**

For each `docs/training/day-*.md`, use the exact headings:

```md
# Day N: 主题

## 学习目标

## 前置知识

## 源码地图

## 核心概念

## 关键流程

## 调用链

## 关键数据结构

## 逐文件阅读顺序

## 难点注解

## 调试/实验建议

## 练习题
```

Use the day mapping from `docs/superpowers/specs/2026-07-07-linux-011-training-knowledge-design.md`.

- [ ] **Step 5: Validate documentation skeleton**

Run:

```bash
find docs/knowledge docs/training -type f | sort
```

Expected: all 16 planned documentation files are listed.

---

### Task 2: Annotate Boot and Image Construction

**Files:**
- Modify: `boot/bootsect.s`
- Modify: `boot/setup.s`
- Modify: `boot/head.s`
- Modify: `tools/build.c`
- Modify: `docs/knowledge/boot/README.md`
- Modify: `docs/knowledge/tools/README.md`
- Modify: `docs/training/day-01-boot.md`

- [ ] **Step 1: Read boot files before editing**

Run:

```bash
sed -n '1,220p' boot/bootsect.s
sed -n '1,260p' boot/setup.s
sed -n '1,260p' boot/head.s
sed -n '1,260p' tools/build.c
```

Expected: identify boot sector loading, setup hardware probing, protected-mode transition, and image assembly responsibilities.

- [ ] **Step 2: Add Chinese file headers and paragraph comments**

Add comments explaining:

- `boot/bootsect.s`: BIOS entry, relocation, disk loading, root-device handling, and jump to setup.
- `boot/setup.s`: hardware parameter collection, GDT/IDT setup preparation, A20, PIC remap, and protected-mode handoff.
- `boot/head.s`: protected-mode entry, descriptor setup, paging setup, stack setup, and call into C initialization.
- `tools/build.c`: how boot sector, setup, and system image are combined into `Image`.

Use assembly comments compatible with existing style and avoid changing instructions.

- [ ] **Step 3: Update boot knowledge docs**

In `docs/knowledge/boot/README.md`, include this call chain:

```text
BIOS -> boot/bootsect.s -> boot/setup.s -> boot/head.s -> init/main.c
```

In `docs/knowledge/tools/README.md`, explain:

```text
boot/bootsect + boot/setup + tools/system -> tools/build -> Image
```

- [ ] **Step 4: Complete Day 1 training**

Update `docs/training/day-01-boot.md` with learning goals, source map, key flows, and exercises focused on boot loading and protected-mode entry.

- [ ] **Step 5: Validate boot annotations**

Run:

```bash
rg -n "中文|启动|保护模式|BIOS|分页|Image" boot tools docs/knowledge/boot docs/knowledge/tools docs/training/day-01-boot.md
```

Expected: comments and docs mention the core boot concepts without requiring code behavior changes.

---

### Task 3: Annotate Initialization, Traps, and System Call Entry

**Files:**
- Modify: `init/main.c`
- Modify: `kernel/traps.c`
- Modify: `kernel/system_call.s`
- Modify: `kernel/printk.c`
- Modify: `include/linux/sys.h`
- Modify: `docs/knowledge/kernel/README.md`
- Modify: `docs/training/day-02-init-kernel-basics.md`
- Modify: `docs/training/day-07-syscall-lib.md`

- [ ] **Step 1: Read initialization and entry files**

Run:

```bash
sed -n '1,260p' init/main.c
sed -n '1,260p' kernel/traps.c
sed -n '1,260p' kernel/system_call.s
sed -n '1,220p' kernel/printk.c
sed -n '1,220p' include/linux/sys.h
```

Expected: identify kernel initialization order, trap setup, syscall dispatch, and printk output path.

- [ ] **Step 2: Annotate initialization path**

Add Chinese comments explaining:

- `init/main.c`: memory sizing, buffer setup, device initialization, `move_to_user_mode()`, and first `fork()`.
- `kernel/traps.c`: IDT trap gate setup and exception handlers.
- `kernel/printk.c`: kernel formatting and console output role.

- [ ] **Step 3: Annotate system call entry**

In `kernel/system_call.s`, add comments explaining:

- user-to-kernel transition through interrupt gate.
- register save and restore conventions.
- syscall number dispatch through `sys_call_table`.
- signal and scheduling checks before return.

In `include/linux/sys.h`, explain the syscall table declaration role.

- [ ] **Step 4: Update Day 2 and Day 7 docs**

Day 2 must explain initialization order. Day 7 must include this syscall path:

```text
lib/*.c wrapper -> int 0x80 -> kernel/system_call.s -> sys_call_table -> sys_* function -> return to user mode
```

- [ ] **Step 5: Validate entry-path coverage**

Run:

```bash
rg -n "初始化|中断|异常|系统调用|sys_call_table|用户态|内核态" init kernel include/linux/sys.h docs/training/day-02-init-kernel-basics.md docs/training/day-07-syscall-lib.md
```

Expected: initialization, trap, and syscall concepts appear in source comments and docs.

---

### Task 4: Annotate Scheduling and Process Lifecycle

**Files:**
- Modify: `kernel/sched.c`
- Modify: `kernel/fork.c`
- Modify: `kernel/exit.c`
- Modify: `kernel/signal.c`
- Modify: `include/linux/sched.h`
- Modify: `docs/knowledge/kernel/README.md`
- Create: `docs/knowledge/kernel/sched.md`
- Modify: `docs/training/day-03-scheduling-process.md`

- [ ] **Step 1: Read process files**

Run:

```bash
sed -n '1,320p' kernel/sched.c
sed -n '1,260p' kernel/fork.c
sed -n '1,280p' kernel/exit.c
sed -n '1,260p' kernel/signal.c
sed -n '1,320p' include/linux/sched.h
```

Expected: identify `task_struct`, scheduling policy, sleep/wakeup, fork, exit, wait, and signal handling.

- [ ] **Step 2: Annotate scheduler**

In `kernel/sched.c`, explain:

- task array and `current`.
- timer tick and time slice accounting.
- `schedule()` selection logic.
- interruptible and uninterruptible sleep.
- alarm and signal interaction.

- [ ] **Step 3: Annotate process lifecycle files**

Add comments explaining:

- `kernel/fork.c`: task slot allocation, TSS/LDT setup, copy-on-write setup.
- `kernel/exit.c`: process termination, reparenting, wait semantics.
- `kernel/signal.c`: signal mask, handler setup, and delivery path.
- `include/linux/sched.h`: `task_struct`, descriptors, states, and scheduler-facing fields.

- [ ] **Step 4: Write scheduler deep-dive doc**

Create `docs/knowledge/kernel/sched.md` with:

```md
# kernel/sched.c

## 文件职责

## 核心函数

## 关键数据结构

## 典型调用链

## 阅读提示
```

Include the call chain:

```text
timer interrupt -> do_timer() -> schedule() -> switch_to()
```

- [ ] **Step 5: Complete Day 3 training**

Update `docs/training/day-03-scheduling-process.md` with `task_struct`, `fork()`, `schedule()`, `exit()`, `wait()`, and signal delivery exercises.

- [ ] **Step 6: Validate process coverage**

Run:

```bash
rg -n "调度|进程|task_struct|fork|写时复制|sleep|wake|signal|exit|wait" kernel include/linux/sched.h docs/knowledge/kernel docs/training/day-03-scheduling-process.md
```

Expected: scheduling and process lifecycle concepts are covered in comments and docs.

---

### Task 5: Annotate Memory Management

**Files:**
- Modify: `mm/memory.c`
- Modify: `mm/page.s`
- Modify: `include/linux/mm.h`
- Modify: `docs/knowledge/mm/README.md`
- Create: `docs/knowledge/mm/memory.md`
- Modify: `docs/training/day-04-memory.md`

- [ ] **Step 1: Read memory files**

Run:

```bash
sed -n '1,360p' mm/memory.c
sed -n '1,260p' mm/page.s
sed -n '1,220p' include/linux/mm.h
```

Expected: identify memory map, page tables, `mem_map`, copy-on-write, page faults, and page allocation.

- [ ] **Step 2: Annotate `mm/memory.c`**

Add comments explaining:

- physical page accounting.
- `get_free_page()` and `free_page()`.
- page-table walking.
- `copy_page_tables()` and copy-on-write.
- `do_wp_page()` and `do_no_page()`.

- [ ] **Step 3: Annotate page-fault assembly**

In `mm/page.s`, explain:

- fault entry.
- error-code handling.
- register preservation.
- calls into C page-fault handlers.

- [ ] **Step 4: Write memory deep-dive doc**

Create `docs/knowledge/mm/memory.md` with the standard per-file headings and include:

```text
page fault -> page.s -> do_no_page()/do_wp_page() -> page table update -> iret
```

- [ ] **Step 5: Complete Day 4 training**

Update `docs/training/day-04-memory.md` with exercises about page allocation, copy-on-write, and fault handling.

- [ ] **Step 6: Validate memory coverage**

Run:

```bash
rg -n "内存|分页|页表|缺页|写时复制|page fault|mem_map|物理页" mm include/linux/mm.h docs/knowledge/mm docs/training/day-04-memory.md
```

Expected: memory concepts are covered in source comments and docs.

---

### Task 6: Annotate File System Main Path

**Files:**
- Modify: `fs/inode.c`
- Modify: `fs/namei.c`
- Modify: `fs/open.c`
- Modify: `fs/read_write.c`
- Modify: `fs/buffer.c`
- Modify: `include/linux/fs.h`
- Modify: `docs/knowledge/fs/README.md`
- Create: `docs/knowledge/fs/inode.md`
- Create: `docs/knowledge/fs/namei.md`
- Modify: `docs/training/day-05-filesystem.md`

- [ ] **Step 1: Read filesystem main files**

Run:

```bash
sed -n '1,340p' fs/inode.c
sed -n '1,360p' fs/namei.c
sed -n '1,260p' fs/open.c
sed -n '1,260p' fs/read_write.c
sed -n '1,320p' fs/buffer.c
sed -n '1,360p' include/linux/fs.h
```

Expected: identify buffer cache, inode lifecycle, pathname lookup, file descriptor open/read/write path.

- [ ] **Step 2: Annotate filesystem core**

Add comments explaining:

- `fs/buffer.c`: buffer cache lookup, locking, and block I/O boundary.
- `fs/inode.c`: inode cache, reference counts, dirty flags, and block mapping.
- `fs/namei.c`: path parsing, directory lookup, create/link/unlink logic.
- `fs/open.c`: file descriptor allocation and permission path.
- `fs/read_write.c`: user-facing file read/write dispatch.
- `include/linux/fs.h`: superblock, inode, file, buffer head, and constants.

- [ ] **Step 3: Write filesystem deep-dive docs**

Create `docs/knowledge/fs/inode.md` and `docs/knowledge/fs/namei.md` with standard per-file headings.

Include these chains:

```text
open() -> sys_open() -> open_namei() -> iget()/namei() -> file table entry
read() -> sys_read() -> file_read()/block_read() -> buffer cache -> block device
```

- [ ] **Step 4: Complete Day 5 training**

Update `docs/training/day-05-filesystem.md` with exercises about pathname lookup, inode reference counts, and buffer cache behavior.

- [ ] **Step 5: Validate filesystem coverage**

Run:

```bash
rg -n "文件系统|inode|超级块|缓冲区|路径|目录|文件描述符|读写|buffer" fs include/linux/fs.h docs/knowledge/fs docs/training/day-05-filesystem.md
```

Expected: filesystem concepts are covered in source comments and docs.

---

### Task 7: Annotate Drivers and I/O

**Files:**
- Modify: `kernel/blk_drv/ll_rw_blk.c`
- Modify: `kernel/blk_drv/hd.c`
- Modify: `kernel/blk_drv/floppy.c`
- Modify: `kernel/blk_drv/ramdisk.c`
- Modify: `kernel/blk_drv/blk.h`
- Modify: `kernel/chr_drv/tty_io.c`
- Modify: `kernel/chr_drv/console.c`
- Modify: `kernel/chr_drv/keyboard.S`
- Modify: `kernel/chr_drv/serial.c`
- Modify: `kernel/chr_drv/tty_ioctl.c`
- Modify: `include/linux/tty.h`
- Modify: `docs/knowledge/drivers/README.md`
- Modify: `docs/training/day-06-drivers.md`

- [ ] **Step 1: Read driver files**

Run:

```bash
sed -n '1,320p' kernel/blk_drv/ll_rw_blk.c
sed -n '1,320p' kernel/blk_drv/hd.c
sed -n '1,260p' kernel/blk_drv/floppy.c
sed -n '1,220p' kernel/blk_drv/ramdisk.c
sed -n '1,220p' kernel/blk_drv/blk.h
sed -n '1,320p' kernel/chr_drv/tty_io.c
sed -n '1,320p' kernel/chr_drv/console.c
sed -n '1,260p' kernel/chr_drv/keyboard.S
sed -n '1,220p' kernel/chr_drv/serial.c
sed -n '1,240p' kernel/chr_drv/tty_ioctl.c
sed -n '1,260p' include/linux/tty.h
```

Expected: identify block request queues, hard disk/floppy/ramdisk flow, TTY queues, console output, keyboard input, serial I/O, and ioctl handling.

- [ ] **Step 2: Annotate block drivers**

Add comments explaining:

- request queue ordering and merging in `ll_rw_blk.c`.
- hard disk request issuing and interrupt completion in `hd.c`.
- floppy state machine in `floppy.c`.
- ramdisk initialization and block serving in `ramdisk.c`.
- shared block-driver macros and structures in `blk.h`.

- [ ] **Step 3: Annotate character drivers**

Add comments explaining:

- TTY read/write queues in `tty_io.c`.
- console rendering and cursor handling in `console.c`.
- keyboard scan-code handling in `keyboard.S`.
- serial port setup and interrupt path in `serial.c`.
- terminal configuration in `tty_ioctl.c`.
- `tty_struct` and queues in `include/linux/tty.h`.

- [ ] **Step 4: Complete drivers docs**

Update `docs/knowledge/drivers/README.md` with two sections:

```md
## 块设备路径

## 字符设备与 TTY 路径
```

Include:

```text
buffer cache -> ll_rw_block() -> request queue -> hd/floppy/ramdisk driver -> interrupt completion
keyboard interrupt -> keyboard.S -> tty queue -> tty_read()
```

- [ ] **Step 5: Complete Day 6 training**

Update `docs/training/day-06-drivers.md` with block I/O, TTY, console, keyboard, and serial exercises.

- [ ] **Step 6: Validate driver coverage**

Run:

```bash
rg -n "块设备|请求队列|中断完成|TTY|控制台|键盘|串口|字符设备" kernel/blk_drv kernel/chr_drv include/linux/tty.h docs/knowledge/drivers docs/training/day-06-drivers.md
```

Expected: driver concepts are covered in source comments and docs.

---

### Task 8: Annotate libc Wrappers, Headers, and Remaining Files

**Files:**
- Modify: `lib/*.c`
- Modify: `include/*.h`
- Modify: `include/asm/*.h`
- Modify: `include/sys/*.h`
- Modify: `include/linux/*.h`
- Modify: remaining `kernel/*.c`
- Modify: remaining `fs/*.c`
- Modify: `docs/knowledge/lib/README.md`
- Modify: `docs/knowledge/include/README.md`
- Modify: `docs/training/day-07-syscall-lib.md`

- [ ] **Step 1: Inventory remaining files**

Run:

```bash
find lib include kernel fs -type f | sort
```

Expected: list all files still needing annotation review.

- [ ] **Step 2: Annotate libc wrappers**

For each file in `lib/*.c`, add comments explaining whether it is:

- a syscall wrapper.
- a small C library helper.
- a process/session helper.

Keep wrapper comments concise and connect syscall wrappers to `int 0x80`.

- [ ] **Step 3: Annotate headers**

For headers under `include/`, add comments explaining:

- core structures.
- constants and bit flags.
- inline assembly helpers.
- user/kernel ABI-facing definitions.

Do not over-comment ordinary macro names whose purpose is already obvious.

- [ ] **Step 4: Annotate remaining kernel and fs support files**

Review and annotate remaining files not completed in earlier tasks. Focus on file responsibility and non-obvious logic. Do not duplicate detailed explanations already present in module deep-dive docs.

- [ ] **Step 5: Complete lib/include docs**

Update `docs/knowledge/lib/README.md` and `docs/knowledge/include/README.md` with syscall wrapper conventions, important headers, and a recommended rereading path after Day 7.

- [ ] **Step 6: Validate remaining coverage**

Run:

```bash
rg -n "系统调用|封装|结构体|常量|内核接口|用户态接口" lib include docs/knowledge/lib docs/knowledge/include docs/training/day-07-syscall-lib.md
```

Expected: wrapper and header concepts are covered in source comments and docs.

---

### Task 9: Final Cross-Reference and Static Validation

**Files:**
- Modify: `docs/knowledge/README.md`
- Modify: all `docs/knowledge/**/README.md`
- Modify: all `docs/training/day-*.md`

- [ ] **Step 1: Check documentation links and file references**

Run:

```bash
rg -n "`[^`]+`" docs/knowledge docs/training
find docs/knowledge docs/training -type f | sort
```

Expected: referenced paths correspond to real files or intentional command examples.

- [ ] **Step 2: Scan source annotations**

Run:

```bash
rg -n "TODO|TBD|FIXME|待定|以后补|暂略" boot init kernel mm fs lib include tools docs
```

Expected: no unfinished placeholders remain.

- [ ] **Step 3: Try a build if toolchain exists**

Run:

```bash
make
```

Expected if historical toolchain is installed: build reaches `Image`.  
Expected on a modern machine without the historical toolchain: fail with a missing tool or incompatible legacy compiler option. Record the exact failure in the final report.

- [ ] **Step 4: Run static source sanity checks**

Run:

```bash
find boot init kernel mm fs lib include tools -type f | sort
wc -l docs/knowledge/README.md docs/training/day-01-boot.md docs/training/day-07-syscall-lib.md
```

Expected: repository files remain present, and key docs are non-empty.

- [ ] **Step 5: Produce final implementation report**

Report:

- source files annotated.
- knowledge-base files created or updated.
- training files created or updated.
- build result or reason build could not run.
- any areas intentionally left for future expansion.

Do not claim build success unless `make` completed successfully.


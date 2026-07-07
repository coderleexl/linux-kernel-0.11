[中文](./README.md) | [English](./README.en.md)

# kernel

## 模块职责

- `kernel/` 是 Linux 0.11 的核心控制层。
- 它负责进程调度、系统调用入口、异常处理、中断返回和内核诊断。
- 它包含进程生命周期代码：fork、exit、wait、signal。
- 它包含时钟、定时器、sleep/wakeup 和软盘马达定时协作。
- 它包含 `printk`、`panic` 和 `vsprintf` 等早期内核可用的输出基础。
- 它还包含块设备和字符设备子目录，但驱动专题在 `drivers` 文档中展开。
- `kernel/system_call.s` 是用户态进入内核的关键门口。
- `kernel/sched.c` 是任务选择和任务切换的关键文件。
- `kernel/traps.c` 把 CPU 异常接入 C 处理函数。
- 该模块把 `boot/` 建好的 CPU 环境转化为可运行多进程内核。

## 关键文件

- `kernel/system_call.s`：`int 0x80` 入口、系统调用表调用和返回路径。
- `kernel/system_call.s`：包含 `_system_call`、`_sys_fork`、`_timer_interrupt` 等入口。
- `kernel/sched.c`：定义 `current`、`task[]`、`last_task_used_math`。
- `kernel/sched.c`：实现 `schedule()`、`sleep_on()`、`interruptible_sleep_on()`、`wake_up()`。
- `kernel/fork.c`：实现 `copy_mem()` 和 `copy_process()`。
- `kernel/exit.c`：实现 `do_exit()`、`sys_exit()`、`sys_waitpid()`、`sys_kill()`。
- `kernel/signal.c`：实现 `sys_signal()`、`sys_sigaction()`、`do_signal()`。
- `kernel/traps.c`：实现异常处理函数和 `trap_init()`。
- `kernel/printk.c`：实现 `printk()`，使用内部 1024 字节缓冲区。
- `kernel/vsprintf.c`：提供格式化字符串能力。
- `kernel/panic.c`：不可恢复错误时同步磁盘并停止。
- `kernel/sys.c`：实现 `sys_getpid`、`sys_setuid`、`sys_time` 等基础系统调用。
- `kernel/mktime.c`：把 CMOS 时间转换为 Unix 时间。
- `kernel/asm.s`：若干底层异常或协处理器相关入口。

## 核心数据结构

- `struct task_struct` 定义在 `include/linux/sched.h`。
- `task_struct.state` 表示运行、可中断睡眠、不可中断睡眠、僵死等状态。
- `task_struct.counter` 是动态时间片计数。
- `task_struct.priority` 用于重新计算时间片。
- `task_struct.signal` 和 `blocked` 保存待处理信号和屏蔽位。
- `task_struct.tss` 保存硬件任务切换所需寄存器现场。
- `task_struct.ldt` 保存每个进程的局部描述符。
- `task_struct.filp[NR_OPEN]` 连接进程和文件系统。
- `task[NR_TASKS]` 是固定大小进程表。
- `current` 指向当前运行任务。
- `init_task` 是 0 号任务的静态初始对象。
- `timer_list` 保存内核定时器回调和剩余 jiffies。
- `sys_call_table` 定义在 `include/linux/sys.h`，按系统调用号索引。

## 关键流程

- 初始化流程从 `init/main.c` 调用 `trap_init()` 和 `sched_init()` 开始。
- `sched_init()` 设置 TSS/LDT 描述符，初始化时钟中断和系统调用门。
- 用户态执行 `int 0x80` 后进入 `kernel/system_call.s`。
- `_system_call` 检查调用号，再通过 `_sys_call_table(,%eax,4)` 调用 C 函数。
- 系统调用返回前进入 `ret_from_sys_call`，检查当前任务、信号和调度条件。
- 时钟中断进入 `_timer_interrupt`，更新 jiffies 并调用 `do_timer()`。
- `do_timer()` 对用户态/内核态时间分别计数，并递减当前任务 `counter`。
- `schedule()` 扫描 `task[]`，选择 `TASK_RUNNING` 且 `counter` 最大的任务。
- `sys_fork` 由汇编保存寄存器后调用 `copy_process()`。
- `copy_process()` 分配一页保存子进程 `task_struct`，复制父进程字段。
- `copy_mem()` 设置子进程 LDT 并调用 `copy_page_tables()`。
- `do_exit()` 释放文件、工作目录、根目录、可执行 inode 和页表。
- `sys_waitpid()` 扫描子进程，处理僵死状态并向用户写回退出码。
- `do_signal()` 在系统调用返回用户态前修改用户栈，安排信号处理函数执行。

## 与其他模块的关系

- 与 `boot/` 的关系：`head.s` 进入 `main()` 后，kernel 初始化 CPU 异常和调度。
- 与 `mm/` 的关系：fork、exit、exec 都依赖页表复制、释放和缺页处理。
- 与 `fs/` 的关系：进程的 `pwd`、`root`、`executable` 和 `filp[]` 都是文件系统对象。
- 与 `drivers` 的关系：调度器为驱动等待队列、软盘马达定时和中断完成提供基础。
- 与 `lib/` 的关系：libc 封装通过 `int 0x80` 进入 `system_call.s`。
- 与 `include/` 的关系：大部分关键结构在 `include/linux/sched.h` 和 `include/linux/sys.h`。
- 与 `init/main.c` 的关系：初始化顺序决定 traps、sched、blk、chr、tty 等何时可用。

## 推荐阅读顺序

- 先读 `include/linux/sched.h`，掌握 `task_struct` 字段。
- 再读 `kernel/sched.c` 的全局变量、`sched_init()` 和 `schedule()`。
- 接着读 `kernel/system_call.s`，理解入口和返回路径。
- 继续读 `kernel/fork.c`，跟踪 `copy_process()`。
- 阅读 `kernel/exit.c`，把退出和 wait 路径补齐。
- 阅读 `kernel/signal.c`，理解返回用户态前的信号栈帧。
- 阅读 `kernel/traps.c`，理解异常门和错误诊断。
- 最后读 `printk.c`、`panic.c`、`sys.c`、`mktime.c` 等支撑文件。

## 常见误区

- `schedule()` 简短不代表调度机制简单，它依赖 `state`、`counter`、`priority` 和信号。
- Linux 0.11 使用固定 `task[]`，不是现代内核的动态进程链表模型。
- `fork` 不立即复制所有物理页，关键复制发生在页表和写保护位上。
- `system_call.s` 不只是入口，返回路径同样负责信号和抢占式调度检查。
- `TASK_INTERRUPTIBLE` 睡眠可能被信号唤醒，不能等同于普通等待。
- `panic()` 会调用 `sys_sync()`，说明文件系统状态也可能参与错误收尾。
- `printk()` 不是用户态 `printf()`，它依赖内核缓冲和 TTY/控制台路径。
- 进程切换不能只按 C 函数调用理解，TSS/LDT 和汇编宏参与了 CPU 状态切换。

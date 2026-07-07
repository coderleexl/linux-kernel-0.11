[中文](./day-03-scheduling-process.md) | [English](./day-03-scheduling-process.en.md)

# Day 3: 调度与进程

## 学习目标

- 理解 Linux 0.11 的 `task_struct`、任务数组和 `current`。
- 理解调度、睡眠唤醒、fork、exit、wait 和信号递送。
- 能说明系统调用返回路径如何触发调度和信号处理。

## 前置知识

- 进程状态、时间片、上下文切换和父子进程关系。
- x86 TSS/LDT 的基本作用。
- Unix 信号、wait 和僵尸进程概念。

## 源码地图

- `kernel/sched.c`：调度器、定时器、sleep/wakeup。
- `kernel/fork.c`：`copy_process()` 和子进程建立。
- `kernel/exit.c`：退出、释放资源、wait。
- `kernel/signal.c`：信号处理栈帧构造。
- `kernel/system_call.s`：系统调用返回前检查信号和调度。
- `include/linux/sched.h`：进程结构体定义。

## 核心概念

- Linux 0.11 使用固定大小 `task[]` 保存进程。
- `counter` 和 `priority` 决定调度选择，`state` 决定任务是否可运行。
- fork 复制进程描述符和页表，但物理页通过写时复制共享。
- exit 不会立即删除所有可见状态，父进程 wait 前会保留僵死信息。
- 信号处理通过修改用户栈和返回路径实现。

## 关键流程

1. 时钟中断减少当前进程时间片。
2. `schedule()` 扫描任务数组选择最大 `counter` 的可运行任务。
3. `sys_fork` 保存寄存器并调用 `copy_process()`。
4. `do_exit()` 释放文件、内存和子进程关系，唤醒父进程。
5. 系统调用返回前检查 pending signal 并调用 `do_signal()`。

## 调用链

```text
timer interrupt -> do_timer -> schedule
int 0x80 fork -> system_call.s -> sys_fork -> copy_process -> copy_page_tables
sys_exit -> do_exit -> release resources -> schedule
system_call return -> ret_from_sys_call -> do_signal
```

## 关键数据结构

- `struct task_struct`
- `task[NR_TASKS]`
- `struct tss_struct`
- `struct desc_struct`
- 信号位图、`sigaction` 数组和 blocked mask。

## 逐文件阅读顺序

1. `include/linux/sched.h`
2. `kernel/sched.c`
3. `kernel/fork.c`
4. `kernel/exit.c`
5. `kernel/signal.c`
6. `kernel/system_call.s` 的返回路径

## 难点注解

- 进程切换不是普通函数调用返回，TSS/LDT 和汇编宏参与了 CPU 状态切换。
- `interruptible_sleep_on()` 可能被信号打断，阅读时要区分可中断和不可中断睡眠。
- 信号递送通过构造用户态返回现场完成，不是直接在内核中执行用户处理函数。

## 调试/实验建议

- 手工模拟两个进程的 `counter` 衰减和重新计算。
- 画出 `fork` 后父子进程共享页表项和引用计数变化。
- 静态追踪 `waitpid` 如何发现并回收僵死子进程。

## 练习题

1. `TASK_INTERRUPTIBLE` 和 `TASK_UNINTERRUPTIBLE` 有什么区别？
2. 为什么 fork 后父子进程可以暂时共享物理页？
3. `do_exit()` 为什么需要唤醒父进程？
4. 信号为什么在系统调用返回路径处理？

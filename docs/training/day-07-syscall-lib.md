[中文](./day-07-syscall-lib.md) | [English](./day-07-syscall-lib.en.md)

# Day 7: 系统调用、libc 封装与整体串联

## 学习目标

- 理解用户态 libc 封装、`int 0x80`、系统调用表和 `sys_*` 实现之间的关系。
- 理解系统调用返回路径中的调度、信号和错误返回。
- 能把启动、进程、内存、文件系统和驱动串成一次完整用户操作。

## 前置知识

- 用户态/内核态、特权级和中断门基础。
- C 函数调用约定和寄存器传参。
- Unix 系统调用错误码和 `errno`。

## 源码地图

- `kernel/system_call.s`：系统调用入口和返回路径。
- `include/linux/sys.h`：系统调用表声明。
- `include/unistd.h`：系统调用号和 `_syscall` 宏。
- `lib/`：用户态封装和最小 C 库。
- `kernel/sys.c`、`fs/`、`mm/`、`kernel/fork.c` 等：具体系统调用实现。

## 核心概念

- `_syscallN` 宏把调用号和参数放入约定寄存器并触发 `int 0x80`。
- `system_call.s` 检查调用号，查 `sys_call_table`，调用内核函数。
- 返回用户态前可能先处理信号或触发调度。
- 负返回值在 libc 封装中转为 `errno` 和 `-1`。
- 系统调用是连接训练前六天所有模块的统一入口。

## 关键流程

1. 用户程序调用 `lib/open.c` 等封装。
2. `_syscall` 宏执行 `int 0x80`。
3. CPU 切到内核态并进入 `system_call.s`。
4. 汇编入口保存寄存器，按系统调用号调用 `sys_*`。
5. 返回前检查当前任务状态、信号和调度需要。
6. 用户态封装处理错误码并把结果返回给调用者。

## 调用链

```text
lib/open.c -> _syscall3(open) -> int 0x80 -> system_call.s -> sys_open -> fs/open.c
lib/write.c -> int 0x80 -> sys_write -> fs/read_write.c -> char/block device
lib/execve.c -> int 0x80 -> sys_execve -> fs/exec.c -> mm 缺页装入
lib/_exit.c -> int 0x80 -> sys_exit -> do_exit -> schedule
```

## 关键数据结构

- `sys_call_table`
- 系统调用号宏。
- 用户栈和内核栈上的寄存器保存现场。
- `errno`
- `task_struct` 中的信号、状态、文件描述符表和内存信息。

## 逐文件阅读顺序

1. `include/unistd.h`
2. `lib/open.c`、`lib/write.c`、`lib/execve.c`、`lib/_exit.c`
3. `include/linux/sys.h`
4. `kernel/system_call.s`
5. 对照阅读 `fs/open.c`、`fs/read_write.c`、`fs/exec.c`、`kernel/exit.c`
6. `lib/errno.c`、`lib/string.c`、`lib/malloc.c`

## 难点注解

- 系统调用号、表项顺序和 libc 宏必须一致，否则会调用错误内核函数。
- `system_call.s` 的返回路径比入口更容易漏读，调度和信号都在这里串联。
- 用户态指针传入内核后需要通过段访问宏读取，不等同于普通内核指针。

## 调试/实验建议

- 选择 `open`、`write`、`execve`、`exit` 各画一条从 libc 到内核实现的链路。
- 检查 `include/unistd.h` 的调用号和 `sys_call_table` 顺序是否对应。
- 静态推导一次系统调用失败如何变成用户态 `errno`。

## 练习题

1. `_syscall3(open, ...)` 展开后需要传递哪些信息？
2. 为什么系统调用返回前要检查信号？
3. `errno` 为什么在 libc 层设置，而不是直接由内核写用户变量？
4. 以 `write(1, buf, len)` 为例，串联 libc、系统调用、TTY/控制台路径。

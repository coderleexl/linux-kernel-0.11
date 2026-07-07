[中文](./day-02-init-kernel-basics.md) | [English](./day-02-init-kernel-basics.en.md)

# Day 2: 初始化与内核基础

## 学习目标

- 理解 `init/main.c` 中早期内核初始化顺序。
- 理解陷阱门初始化、异常处理和 `printk` 输出路径。
- 理解从内核初始化到第一个用户态进程的过渡准备。

## 前置知识

- C 入口函数、全局初始化和内核无标准运行时环境的约束。
- x86 异常、IDT、门描述符和特权级基础。
- 可变参数格式化输出的基本概念。

## 源码地图

- `init/main.c`：内核初始化主线和第一个进程创建。
- `kernel/traps.c`：异常处理函数和 `trap_init()`。
- `kernel/printk.c`：内核输出入口。
- `kernel/vsprintf.c`：格式化字符串支持。
- `kernel/panic.c`：不可恢复错误处理。

## 核心概念

- `main()` 由 `head.s` 调用，不是普通用户程序入口。
- 初始化顺序很重要：内存、陷阱、块设备、字符设备、TTY、时间、调度等都有依赖关系。
- `printk` 输出最终走 TTY/控制台相关路径，早期诊断依赖它。
- 异常门建立后，CPU 异常才能被内核捕获并转为诊断或处理。

## 关键流程

1. `main()` 根据启动参数确定内存边界和缓冲区。
2. 初始化内存、陷阱、块设备、字符设备、TTY 和调度器。
3. 开中断，切换到用户态形式的 init 任务执行。
4. 创建子进程运行 `/bin/sh` 或初始化脚本。
5. 异常发生时由 IDT 进入 `traps.c` 的处理函数。

## 调用链

```text
boot/head.s -> init/main.c:main -> trap_init / sched_init / buffer_init / tty_init
异常 -> 汇编入口 -> kernel/traps.c:do_* -> printk / panic
printk -> vsprintf -> tty_write/console 路径
```

## 关键数据结构

- `drive_info`、内存边界变量、根设备号。
- IDT 门描述符。
- `task[0]` 和 `current` 的初始状态。
- `printk` 使用的格式化缓冲区。

## 逐文件阅读顺序

1. `init/main.c`
2. `kernel/traps.c`
3. `kernel/printk.c`
4. `kernel/vsprintf.c`
5. `kernel/panic.c`

## 难点注解

- `move_to_user_mode()` 名字容易误导，它是把 0 号任务切到用户态权限执行的关键宏。
- 初始化函数之间并非可随意重排，例如中断、TTY 和调度器存在隐含依赖。
- `printk` 看似普通输出函数，实际依赖内核缓冲、TTY 和控制台初始化状态。

## 调试/实验建议

- 把 `main()` 中初始化调用按依赖关系画成图。
- 对照 `traps.c` 中每个 `set_trap_gate` 的向量号和处理函数。
- 静态追踪一次 `printk("...")` 到控制台输出的路径。

## 练习题

1. 为什么 `main()` 不是由 C 运行时直接调用？
2. `trap_init()` 必须在什么阶段完成，为什么？
3. 早期内核输出为什么不能依赖普通用户态 libc？
4. 0 号任务和后续 fork 出的进程有什么特殊关系？

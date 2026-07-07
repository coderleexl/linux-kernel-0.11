[中文](./day-06-drivers.md) | [English](./day-06-drivers.en.md)

# Day 6: 设备驱动与 I/O

## 学习目标

- 理解块设备统一请求队列和具体设备驱动的分工。
- 理解硬盘、软盘、ramdisk 的读写路径。
- 理解 TTY、控制台、键盘和串口的字符设备路径。

## 前置知识

- 主设备号/次设备号、块设备和字符设备区别。
- 中断驱动 I/O、端口 I/O 和等待队列基础。
- 终端行规程、输入队列和输出队列基本概念。

## 源码地图

- `kernel/blk_drv/blk.h`
- `kernel/blk_drv/ll_rw_blk.c`
- `kernel/blk_drv/hd.c`
- `kernel/blk_drv/floppy.c`
- `kernel/blk_drv/ramdisk.c`
- `kernel/chr_drv/tty_io.c`
- `kernel/chr_drv/console.c`
- `kernel/chr_drv/keyboard.S`
- `kernel/chr_drv/serial.c`
- `kernel/chr_drv/rs_io.s`
- `kernel/chr_drv/tty_ioctl.c`

## 核心概念

- 块设备读写统一封装成 `request`，再按主设备号分发。
- `buffer_head` 是文件系统和块设备之间的连接点。
- 硬盘和软盘请求通常由命令发出和中断完成两部分组成。
- TTY 抽象把键盘/串口输入、行规程和控制台/串口输出连接起来。
- 端口 I/O 宏把 C 代码连接到硬件寄存器。

## 关键流程

1. 文件系统提交 buffer 到 `ll_rw_block()`。
2. `make_request()` 分配并插入 `request[]`。
3. `blk_dev[major].request_fn()` 启动对应设备处理。
4. 设备中断到来后完成请求、更新 buffer 状态并唤醒等待者。
5. 字符输入由键盘/串口中断进入 TTY 队列，再被用户进程读取。

## 调用链

```text
bread/getblk -> ll_rw_block -> make_request -> do_hd_request/do_fd_request
硬盘中断 -> hd_interrupt -> end_request -> wake_up
keyboard interrupt -> keyboard.S -> do_tty_interrupt -> copy_to_cooked -> tty_read
tty_write -> con_write/rs_write -> 设备输出
```

## 关键数据结构

- `struct request`
- `struct blk_dev_struct`
- `struct buffer_head`
- `struct tty_struct`
- `struct tty_queue`
- 硬盘分区和软盘参数表。

## 逐文件阅读顺序

1. `kernel/blk_drv/blk.h`
2. `kernel/blk_drv/ll_rw_blk.c`
3. `kernel/blk_drv/hd.c`
4. `kernel/blk_drv/floppy.c`
5. `kernel/blk_drv/ramdisk.c`
6. `include/linux/tty.h`
7. `kernel/chr_drv/tty_io.c`
8. `kernel/chr_drv/console.c`
9. `kernel/chr_drv/keyboard.S`
10. `kernel/chr_drv/serial.c` 和 `rs_io.s`

## 难点注解

- 块请求队列中的请求生命周期跨越普通函数调用和硬件中断。
- 软盘驱动比硬盘驱动多出马达启动、校准和超时处理，阅读时要先抓主线。
- TTY 的 cooked/raw 队列和控制字符处理容易与具体显示设备混在一起。

## 调试/实验建议

- 手工跟踪一个 `bread()` 如何生成硬盘请求并被中断完成。
- 画出 TTY 三个队列之间的数据流。
- 对照 `include/asm/io.h` 标注驱动访问的端口读写点。

## 练习题

1. 为什么块设备需要统一请求队列？
2. `buffer_head` 在 I/O 完成时需要更新哪些状态？
3. 软盘驱动为什么需要定时器和马达状态？
4. TTY 为什么不是简单的字符数组？

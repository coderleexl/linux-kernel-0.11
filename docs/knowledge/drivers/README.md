[中文](./README.md) | [English](./README.en.md)

# drivers

## 模块职责

- Linux 0.11 没有顶层 `drivers/` 源码目录。
- 实际驱动源码位于 `kernel/blk_drv/` 和 `kernel/chr_drv/`。
- 本文档把块设备和字符设备作为一个驱动模块统一说明。
- 块设备驱动负责以块为单位处理硬盘、软盘和 ramdisk 请求。
- 字符设备驱动负责 TTY、控制台、键盘和串口等字节流设备。
- 驱动模块连接文件系统 buffer cache、硬件中断和进程等待队列。
- 它大量使用 `include/asm/io.h` 中的 `inb/outb` 端口 I/O 宏。
- 它依赖调度器提供 sleep/wakeup 和定时器。
- 它依赖中断入口把硬件完成事件带回内核。

## 关键文件

- `kernel/blk_drv/blk.h`：定义 `struct request`、`struct blk_dev_struct` 和 `CURRENT` 宏。
- `kernel/blk_drv/ll_rw_blk.c`：实现 `ll_rw_block()`、`make_request()`、`add_request()`。
- `kernel/blk_drv/ll_rw_blk.c`：定义 `request[NR_REQUEST]` 和 `blk_dev[NR_BLK_DEV]`。
- `kernel/blk_drv/hd.c`：硬盘参数、分区、控制器命令和中断处理。
- `kernel/blk_drv/hd.c`：实现 `sys_setup()`、`hd_out()`、`do_hd_request()`、`hd_init()`。
- `kernel/blk_drv/floppy.c`：软盘类型表、马达、DMA、寻道、校准和请求处理。
- `kernel/blk_drv/floppy.c`：实现 `do_fd_request()`、`floppy_on()`、`floppy_init()`。
- `kernel/blk_drv/ramdisk.c`：实现 `rd_init()`、`rd_load()`、`do_rd_request()`。
- `kernel/chr_drv/tty_io.c`：定义 `tty_table[]`，实现 TTY 读写和行规程。
- `kernel/chr_drv/console.c`：实现 `con_init()`、`con_write()` 和屏幕控制序列处理。
- `kernel/chr_drv/keyboard.S`：键盘中断、扫描码和控制键状态处理。
- `kernel/chr_drv/serial.c`：串口初始化和 `rs_write()`。
- `kernel/chr_drv/rs_io.s`：串口中断汇编入口。
- `kernel/chr_drv/tty_ioctl.c`：终端属性读取、设置和波特率处理。

## 核心数据结构

- `struct request` 保存 `dev`、`cmd`、`errors`、`sector`、`nr_sectors`。
- `struct request.buffer` 指向要读写的数据缓冲。
- `struct request.waiting` 是等待该请求完成的任务。
- `struct request.bh` 指向发起请求的 `buffer_head`。
- `struct request.next` 把请求串成队列。
- `struct blk_dev_struct` 保存 `request_fn` 和 `current_request`。
- `blk_dev[major]` 按主设备号找到具体块设备处理函数。
- `buffer_head.b_lock` 表示 buffer 正在参与 I/O。
- `tty_struct` 保存 `termios`、进程组、停止状态和 write 回调。
- `tty_queue` 保存 `data`、`head`、`tail`、`proc_list`。
- `tty_table[0]` 通常对应控制台，后续项对应串口。
- `hd_info[]` 保存硬盘柱面、磁头、扇区等参数。
- `hd[]` 保存分区起始扇区和长度。
- `floppy_struct` 保存软盘格式、扇区数、间隙、速率等参数。

## 关键流程

- 文件系统调用 `ll_rw_block(rw,bh)` 发起块 I/O。
- `ll_rw_block()` 根据 `bh->b_dev` 取主设备号。
- `make_request()` 锁住 buffer，并从 `request[]` 中找空闲请求。
- 读请求可使用全部请求项，写请求只使用后 2/3，避免写请求挤占读路径。
- `add_request()` 按电梯算法把请求插入设备队列。
- 若设备当前空闲，`add_request()` 直接调用该设备 `request_fn`。
- `do_hd_request()` 把线性扇区换算成柱面、磁头、扇区。
- `hd_out()` 向硬盘控制器端口写命令，并设置 `do_hd` 中断回调。
- 硬盘中断进入 `read_intr()` 或 `write_intr()`，完成扇区传输。
- `end_request()` 更新 `buffer_head` 状态，解锁 buffer，唤醒等待任务。
- `do_fd_request()` 处理软盘请求前要检查马达、介质变化、寻道和 DMA。
- `setup_DMA()` 为软盘传输设置 DMA 地址和长度。
- `rd_init()` 从内存中划出 ramdisk 区域，`rd_load()` 可把根设备内容装入 ramdisk。
- 字符设备读写从 `fs/char_dev.c` 的 `rw_char()` 按主设备号分发。
- TTY 输入由键盘或串口中断写入 read queue。
- `copy_to_cooked()` 处理规范模式、回显、信号字符和换行转换。
- `tty_read()` 从 secondary queue 复制给用户缓冲。
- `tty_write()` 把用户数据写入 write queue，再调用 `con_write()` 或 `rs_write()`。

## 与其他模块的关系

- 与 `fs/` 的关系：普通文件通过 buffer cache 进入块设备；设备文件通过 `rw_char()` 进入字符设备。
- 与 `kernel/sched.c` 的关系：请求等待、TTY 队列等待和软盘马达定时都需要 sleep/wakeup。
- 与 `kernel/system_call.s` 的关系：用户 read/write 系统调用最终可落到驱动路径。
- 与 `kernel/traps.c` 和初始化代码的关系：中断门必须安装后硬件中断才能正确进入驱动。
- 与 `include/linux/fs.h` 的关系：`buffer_head` 是块设备 I/O 的核心连接对象。
- 与 `include/linux/tty.h` 的关系：TTY 结构、队列宏和函数声明集中在该头文件。
- 与 `include/linux/hdreg.h`、`fdreg.h` 的关系：硬盘和软盘寄存器常量来自这些头文件。
- 与 `include/asm/io.h` 的关系：驱动通过端口 I/O 与硬件交互。

## 推荐阅读顺序

- 先读 `kernel/blk_drv/blk.h`，理解请求结构和宏。
- 阅读 `kernel/blk_drv/ll_rw_blk.c`，掌握统一块请求入口。
- 阅读 `kernel/blk_drv/hd.c`，跟踪一次硬盘读请求到中断完成。
- 阅读 `kernel/blk_drv/floppy.c`，重点看马达、DMA、seek、recalibrate。
- 阅读 `kernel/blk_drv/ramdisk.c`，作为无真实硬件中断的对照。
- 阅读 `include/linux/tty.h`，掌握 TTY 结构和队列。
- 阅读 `kernel/chr_drv/tty_io.c`，理解 read/write/line discipline。
- 阅读 `kernel/chr_drv/console.c` 和 `keyboard.S`，串起控制台输入输出。
- 最后阅读 `serial.c`、`rs_io.s`、`tty_ioctl.c`。

## 常见误区

- 块设备请求不是普通同步函数调用，请求生命周期跨越中断。
- `ll_rw_block()` 不知道硬盘细节，只做队列和主设备号分发。
- `buffer_head` 的锁和最新标志由 I/O 完成路径更新，不应在文件系统层假设已完成。
- 软盘驱动不是硬盘驱动的简单变体，它额外依赖马达、DMA 和控制器状态机。
- ramdisk 是块设备接口的内存实现，不等同于 buffer cache。
- TTY 不是单纯控制台显示，它包含输入处理、行规程、进程组和输出回调。
- 键盘中断写入的是 TTY 队列，不是直接返回给正在 read 的进程。
- 主设备号决定驱动分发，次设备号决定同类设备中的具体实例。
- 端口 I/O 宏有硬件副作用，阅读时要同时看设备手册式常量和调用顺序。
- `end_request()` 是理解块 I/O 完成和进程唤醒的关键点。

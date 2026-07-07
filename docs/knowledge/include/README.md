[中文](./README.md) | [English](./README.en.md)

# include

## 模块职责

- `include/` 是 Linux 0.11 的公共定义层。
- 它保存内核内部结构体、用户态接口常量和硬件相关宏。
- 它连接 C 代码、汇编代码和系统调用 ABI。
- 它定义进程、文件系统、内存管理、TTY 和设备寄存器相关结构。
- 它提供 `_syscall` 宏，使用户态封装能触发 `int 0x80`。
- 它提供 `get_fs_byte()`、`put_fs_byte()` 等用户空间访问辅助函数。
- 它提供 `inb/outb` 等端口 I/O 宏。
- 阅读实现文件前，通常应先查这里的结构体字段。
- Linux 0.11 的用户态和内核态头文件边界较薄，阅读时要看具体包含路径。

## 关键文件

- `include/linux/sched.h`：进程、调度、TSS/LDT、任务数组和调度函数声明。
- `include/linux/fs.h`：buffer、inode、file、superblock、目录项和文件系统函数声明。
- `include/linux/mm.h`：页管理函数和内存相关宏。
- `include/linux/sys.h`：系统调用函数声明和 `sys_call_table`。
- `include/linux/tty.h`：TTY 队列、TTY 结构和字符设备函数声明。
- `include/linux/config.h`：根设备、硬盘类型等配置常量。
- `include/linux/head.h`：启动后早期描述符相关声明。
- `include/linux/hdreg.h`：硬盘控制器寄存器和命令常量。
- `include/linux/fdreg.h`：软盘控制器寄存器和函数声明。
- `include/asm/system.h`：描述符设置、任务切换、中断开关等宏。
- `include/asm/segment.h`：通过 FS 段访问用户空间的内联函数。
- `include/asm/io.h`：端口 I/O 宏。
- `include/unistd.h`：系统调用号和 `_syscall0` 到 `_syscall3`。
- `include/string.h`：大量字符串和内存操作内联实现。
- `include/sys/*.h`：用户态可见的 stat、types、times、wait、utsname 等定义。

## 核心数据结构

- `struct task_struct` 包含进程状态、调度计数、信号、时间统计和亲属关系。
- `task_struct.ldt` 保存每进程局部描述符。
- `task_struct.tss` 保存硬件任务切换现场。
- `task_struct.filp[NR_OPEN]` 保存打开文件表指针。
- `task_struct.pwd`、`root`、`executable` 指向 inode。
- `struct desc_struct` 表示段描述符。
- `struct buffer_head` 表示一个缓存块及其锁、脏位、等待队列和链表关系。
- `struct m_inode` 表示内存 inode，包含引用计数、锁、设备号、inode 号和 zone。
- `struct file` 表示系统级打开文件项。
- `struct super_block` 保存文件系统位图和挂载信息。
- `struct tty_queue` 表示环形队列，含 `head`、`tail`、`proc_list` 和缓冲区。
- `struct tty_struct` 保存终端属性、进程组、队列和写函数。
- `fn_ptr sys_call_table[]` 是系统调用号到函数的映射。
- `struct hd_geometry`、硬盘/软盘寄存器常量支撑驱动代码。

## 关键流程

- 阅读 `kernel/sched.c` 前先看 `include/linux/sched.h` 的 `INIT_TASK` 和 `task_struct`。
- 阅读 `fs/` 前先看 `include/linux/fs.h` 中四个核心结构。
- 阅读 `mm/memory.c` 前先看 `include/linux/mm.h` 的页函数声明。
- 用户程序包含 `unistd.h` 后使用 `_syscallN` 生成系统调用封装。
- `_syscallN` 使用系统调用号，与 `include/linux/sys.h` 中表项顺序对应。
- 内核从用户空间复制字符串或参数时使用 `get_fs_byte()`、`put_fs_byte()` 等函数。
- `set_fs()` 改变 FS 段选择子，决定后续用户空间访问基准。
- 驱动访问硬件端口时使用 `inb()`、`outb()`、`inb_p()`、`outb_p()`。
- `asm/system.h` 的 `set_intr_gate()`、`set_trap_gate()` 支撑 `trap_init()`。
- `switch_to()` 宏触发任务切换，不能按普通 C 函数调用理解。
- `cli()`、`sti()` 等宏直接改变中断状态，影响并发和临界区。

## 与其他模块的关系

- 与 `kernel/` 的关系：调度、系统调用、陷阱和任务切换都依赖 `sched.h`、`sys.h`、`asm/system.h`。
- 与 `mm/` 的关系：页管理声明在 `mm.h`，进程段信息在 `sched.h`。
- 与 `fs/` 的关系：文件系统全部核心结构定义在 `fs.h`。
- 与 `drivers` 的关系：TTY、硬盘、软盘和端口 I/O 定义分布在 `tty.h`、`hdreg.h`、`fdreg.h`、`asm/io.h`。
- 与 `lib/` 的关系：用户态系统调用封装依赖 `unistd.h` 和用户可见的 `sys/*.h`。
- 与 `boot/` 的关系：保护模式、描述符和早期入口概念在 `head.h` 与 `asm/system.h` 中延续。
- 与构建系统的关系：`Makefile` 使用 `-nostdinc -Iinclude`，说明这些头文件替代宿主系统头。

## 推荐阅读顺序

- 先读 `include/linux/sched.h`，因为进程结构贯穿所有模块。
- 再读 `include/linux/fs.h`，掌握 inode、file、buffer 和 superblock。
- 阅读 `include/linux/mm.h`，配合 `mm/memory.c`。
- 阅读 `include/unistd.h` 和 `include/linux/sys.h`，建立系统调用编号到表项的关系。
- 阅读 `include/linux/tty.h`，再进入字符设备代码。
- 阅读 `include/asm/system.h`，重点看中断门、任务切换和中断开关宏。
- 阅读 `include/asm/segment.h`，理解用户指针访问。
- 阅读 `include/asm/io.h`，再进入硬盘、软盘、串口代码。
- 最后按需要查 `sys/*.h`、`errno.h`、`fcntl.h`、`signal.h`、`termios.h`。

## 常见误区

- 头文件不是附属材料，Linux 0.11 很多机制直接写在宏和结构体字段中。
- `task_struct` 字段不能孤立理解，许多字段由 fork、exit、sched、fs 共同维护。
- `sys_call_table` 的顺序就是 ABI，不能随意重排。
- `get_fs_byte()` 访问的是 FS 段下的地址，不是普通内核指针解引用。
- `asm/system.h` 宏可能改变 CPU 状态，不能当作无副作用 helper。
- `include/string.h` 的内联汇编实现可能比 `lib/string.c` 更关键。
- `-nostdinc -Iinclude` 意味着构建时优先使用本仓库头文件，而不是宿主系统头。
- 用户态可见常量和内核内部结构在本版本边界不清晰，阅读时要根据使用点判断语境。
- 现代 Linux 的头文件层次不能直接套到 0.11。
- 设备寄存器头文件服务真实端口 I/O，错误理解常量会导致驱动流程读错。

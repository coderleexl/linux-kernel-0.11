[中文](./README.md) | [English](./README.en.md)

# Linux 0.11 源码知识库

本目录是 Linux 0.11 训练项目的源码地图。它不替代源码本身，而是帮助读者在进入文件前先理解模块边界、关键数据结构、典型调用链和阅读顺序。

## 阅读路径

建议按系统启动和内核服务逐步展开：

1. `boot/`：从 BIOS 加载、实模式 setup、保护模式入口到 `head.s` 建立分页。
2. `init/` 与 `kernel/`：理解 `main()` 的初始化顺序、陷阱门、中断、调度、进程和系统调用入口。
3. `mm/`：阅读物理页管理、页表、写时复制和缺页处理。
4. `fs/`：沿文件描述符、路径名、inode、buffer cache、块设备读写理解文件系统。
5. `drivers/`：把块设备请求队列、硬盘/软盘/ramdisk、TTY、控制台、键盘和串口串起来。
6. `lib/`：理解用户态 libc 封装如何通过 `_syscall` 进入内核。
7. `include/`：回头查结构体、宏、系统调用号、设备寄存器和内核常量。
8. `tools/`：最后看 `tools/build.c`，理解 `bootsect + setup + system` 如何被拼成启动镜像。

## 模块索引

- [boot](boot/README.md)：启动扇区、setup、保护模式入口和早期分页。
- [kernel](kernel/README.md)：进程、调度、陷阱、中断、系统调用、printk 和 panic。
- [mm](mm/README.md)：物理内存、页表、写时复制、缺页异常。
- [fs](fs/README.md)：Minix 文件系统、buffer cache、inode、superblock、路径解析和 read/write。
- [drivers](drivers/README.md)：块设备和字符设备驱动，实际源码位于 `kernel/blk_drv/` 与 `kernel/chr_drv/`。
- [lib](lib/README.md)：用户态系统调用封装、字符串和简化 malloc。
- [tools](tools/README.md)：镜像构造工具。
- [include](include/README.md)：公共头文件、内核结构体、系统调用表声明和硬件相关宏。

## 实践建议

- 先按训练课程阅读主线文件，再用本知识库回查模块关系。
- 每读一个流程都同时看“入口、核心结构、退出条件”，例如系统调用要同时看 `system_call.s`、`sys_call_table` 和具体 `sys_*` 函数。
- Linux 0.11 大量状态保存在全局数组和硬件寄存器里，阅读时要记录 `current`、`task[]`、`mem_map[]`、`buffer_head`、`inode_table`、`request[]` 等共享对象。
- 对汇编文件重点看寄存器含义、段寄存器、栈布局和跳转目标，不要只按指令逐行翻译。
- 历史构建工具链与现代环境差异较大，源码学习应优先保持原始行为，不做现代化重写。

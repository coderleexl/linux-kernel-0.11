[中文](./README.md) | [English](./README.en.md)

# Linux 0.11 内核源码训练版

这是一个面向新员工培训和源码研读的 Linux 0.11 仓库。仓库保留原始 Linux 0.11 的目录结构和历史代码风格，并逐步补充中文教学注释、模块知识库和 Day 制培训材料。

## 仓库内容

- `boot/`：启动扇区、setup 阶段、保护模式入口和早期分页。
- `init/`：内核 C 入口和早期初始化流程。
- `kernel/`：调度、进程、系统调用、中断、异常和驱动子目录。
- `mm/`：物理页、页表、写时复制和缺页处理。
- `fs/`：Minix 文件系统、inode、buffer cache、路径解析和文件读写。
- `lib/`：用户态系统调用封装和小型 C 库函数。
- `include/`：内核结构体、常量、系统调用表和硬件相关定义。
- `tools/`：构造可启动 `Image` 的宿主机工具。
- `docs/knowledge/`：按模块组织的源码知识库。
- `docs/training/`：7 天新员工培训课程。

## 阅读入口

1. 先读 [源码知识库](docs/knowledge/README.md)，建立模块地图。
2. 再按 [Day 1 启动链路](docs/training/day-01-boot.md) 到 [Day 7 系统调用与 libc](docs/training/day-07-syscall-lib.md) 学习。
3. 最后回到源码，沿启动、调度、内存、文件系统、设备 I/O 和系统调用主线深读。

## 构建说明

Linux 0.11 面向 32 位 x86/i386 和 BIOS 启动环境。原始 Makefile 依赖 `as86`、`ld86`、`gas`、`gld` 以及老版本 GCC 参数。现代 macOS 不能原生编译运行该内核；通常需要 x86 交叉/兼容工具链，并在 QEMU 或 Bochs 中启动镜像。

## 语言

公开文档提供中英文入口。中文文件为默认入口，英文文件使用 `.en.md` 后缀。

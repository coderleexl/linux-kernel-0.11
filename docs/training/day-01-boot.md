[中文](./day-01-boot.md) | [English](./day-01-boot.en.md)

# Day 1: 启动链路

## 学习目标

- 理解 BIOS 如何把 `Image` 的首扇区交给 `boot/bootsect.s`，以及 boot sector 为什么必须自搬迁。
- 能说明 `tools/build.c` 生成的镜像布局如何被 `boot/bootsect.s` 的扇区读取逻辑消费。
- 能画出 `BIOS -> boot/bootsect.s -> boot/setup.s -> boot/head.s -> init/main.c` 的控制流。
- 能解释 `boot/setup.s` 为什么必须在进入保护模式前收集硬件参数、打开 A20 并重映射 PIC。
- 能说明 `boot/head.s` 如何建立早期 GDT/IDT、栈和分页，并通过 `ret` 进入 C 初始化。

## 前置知识

- x86 实模式和保护模式的基本区别。
- BIOS 从启动设备加载首扇区的约定。
- 段寄存器、远跳转、GDT/IDT、CR0、CR3 和分页基础。

## 源码地图

- `tools/build.c`：宿主机构建工具，执行 `boot/bootsect + boot/setup + tools/system -> tools/build -> Image`。
- `boot/bootsect.s`：BIOS 入口后的第一阶段加载器，负责自搬迁、读 setup、读 system、处理根设备并跳到 setup。
- `boot/setup.s`：实模式第二阶段，负责 BIOS 参数采集、system 搬移、临时 GDT/IDT、A20、PIC remap 和保护模式切换。
- `boot/head.s`：32 位保护模式入口，负责段寄存器、内核栈、早期 IDT/GDT、分页和进入 `init/main.c`。
- `init/main.c`：启动链路进入 C 代码后的初始化入口，本日只需要关注它接收来自 `head.s` 的控制权。

## 核心概念

- 启动扇区必须是 512 字节并带 `0xAA55` 签名。
- setup 仍能调用 BIOS，中断和硬件参数采集应在保护模式前完成。
- A20、GDT、IDT 和 CR0 是进入保护模式的关键。
- `head.s` 建立早期页表后，内核 C 代码才能按预期地址运行。
- `Image` 是连续字节流，不是普通归档文件；每一段的偏移都是启动 ABI。

## 关键流程

1. BIOS 加载 boot sector 到 `0x7c00`。
2. `bootsect.s` 从 `0x7c00` 自搬迁到 `0x90000`，设置临时栈，避免后续装载覆盖自己。
3. `bootsect.s` 用 BIOS `int 0x13` 把 setup 读到 `0x90200`，把 system 读到 `0x10000`。
4. `bootsect.s` 根据 `tools/build.c` 写入的 root device 字段或 BIOS 软盘参数确定根设备。
5. `bootsect.s` 远跳转到 `boot/setup.s`。
6. `setup.s` 保存光标、扩展内存、显示和硬盘参数到 `0x90000` 附近。
7. `setup.s` 关闭中断，把 system 从 `0x10000` 搬到 `0x00000` 开始的位置。
8. `setup.s` 加载临时 GDT/IDT，打开 A20，并把 8259A 的 IRQ 向量重映射到 `0x20-0x2f`。
9. `setup.s` 设置 `CR0.PE` 后远跳转，进入 `boot/head.s` 的 32 位保护模式入口。
10. `head.s` 初始化段寄存器、内核栈、早期 IDT/GDT，检查 A20 和 x87 状态。
11. `head.s` 创建页目录和 4 个页表，恒等映射低 16MB，设置 `CR3` 和 `CR0.PG` 打开分页。
12. `head.s` 在栈上构造调用帧，通过 `setup_paging` 的 `ret` 进入 `init/main.c`。

## 调用链

```text
BIOS -> boot/bootsect.s -> boot/setup.s -> boot/head.s -> init/main.c
boot/bootsect + boot/setup + tools/system -> tools/build -> Image
```

## 关键数据结构

- BIOS 参数区：保存光标、内存、显示和硬盘信息。
- GDT/IDT：保护模式下的段和中断入口描述符。
- 页目录/页表：早期 4 个页表映射低端内存。
- `Image`：按 boot sector、setup、system 顺序拼接的连续启动镜像。
- 根设备字段：位于 boot sector 末尾附近，由 `tools/build.c` 写入，由 `bootsect.s` 启动时读取。

## 逐文件阅读顺序

1. `tools/build.c`
2. `boot/bootsect.s`
3. `boot/setup.s`
4. `boot/head.s`

## 难点注解

- 同一个物理地址在实模式段:偏移和保护模式线性地址下含义不同。
- `setup.s` 与 `head.s` 的分界是阅读启动代码的核心分界。
- `head.s` 中的页表初始化看似独立，实际决定后续内核地址访问是否成立。
- 保护模式开启和分页开启是两个不同阶段：`setup.s` 只负责进入保护模式，分页由 `head.s` 完成。
- setup 补齐到 4 个扇区是 `Image` 布局 ABI，不是普通文件格式优化。
- A20、PIC remap、GDT/IDT 都是为了让 CPU 离开 BIOS 实模式后仍能按内核预期运行。

## 调试/实验建议

- 静态画出 `bootsect + setup + system` 的磁盘顺序和加载内存地址。
- 对照 `Makefile` 和 `tools/build.c` 检查镜像构造参数。
- 若有兼容工具链和模拟器，可在 `bootsect.s`、`setup.s` 的跳转点加断点观察寄存器。
- 用表格记录每个阶段还能不能调用 BIOS、当前 CPU 模式、关键入口地址和下一跳目标。
- 手工标注 `boot/head.s` 中页目录、4 个页表和 `_tmp_floppy_area` 的物理地址范围。

## 练习题

1. 为什么进入保护模式前要读取 BIOS 提供的硬件参数？
2. `tools/build.c` 为什么要检查 boot sector 签名？
3. `setup.s` 打开 A20 后解决了什么地址访问问题？
4. `head.s` 建立分页后才进入 `main()` 有什么好处？
5. `bootsect.s` 为什么要先从 `0x7c00` 搬迁到 `0x90000`？
6. 如果 `setup` 没有补齐到 4 个扇区，`system` 的加载会出现什么错位？
7. 为什么 PIC 的硬件中断向量不能继续留在 `0x08-0x0f`？
8. `head.s` 中低 16MB 恒等映射对开启分页瞬间有什么保护作用？

## 交付检查

- 能口述 `BIOS -> boot/bootsect.s -> boot/setup.s -> boot/head.s -> init/main.c`。
- 能口述 `boot/bootsect + boot/setup + tools/system -> tools/build -> Image`。
- 能指出每个阶段的 CPU 模式、关键地址和不能跨越的边界。

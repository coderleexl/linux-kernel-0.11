[中文](./README.md) | [English](./README.en.md)

# boot

## 模块职责

- `boot/` 是 Linux 0.11 从 BIOS 交到内核 C 入口前的全部启动链路。
- 总调用链是 `BIOS -> boot/bootsect.s -> boot/setup.s -> boot/head.s -> init/main.c`。
- 它运行在非常受限的环境中：先是 16 位实模式，随后切到 32 位保护模式。
- `bootsect.s` 负责第一阶段加载，把自身从 `0x7c00` 移到 `0x90000`。
- `bootsect.s` 继续从启动盘读取 `setup` 和 `system`。
- `setup.s` 负责读取 BIOS 可提供的硬件信息。
- `setup.s` 会保存光标位置、扩展内存大小、显示参数和硬盘参数。
- `setup.s` 还会移动 system 模块，为进入保护模式做准备。
- `head.s` 是 32 位入口，负责建立早期 IDT、GDT、栈和分页。
- 模块最终目标是跳到 `init/main.c` 的 `main()`。
- 这个目录的代码决定后续 C 代码能否按 Linux 0.11 的内存布局运行。

## 关键文件

- `boot/bootsect.s`：启动扇区，大小必须适配 BIOS 读取的 512 字节约定。
- `boot/bootsect.s`：使用 BIOS `int 0x13` 读取磁盘扇区。
- `boot/bootsect.s`：包含加载 setup 和 system 的循环逻辑。
- `boot/bootsect.s`：末尾必须有 `0xAA55` 启动签名。
- `boot/setup.s`：继续在实模式运行，因此还能调用 BIOS 中断。
- `boot/setup.s`：读取 `0x15` 内存信息、`0x10` 显示信息和硬盘参数表。
- `boot/setup.s`：将 system 从临时加载位置搬到低地址。
- `boot/setup.s`：设置临时 GDT/IDT，打开 A20，重编程 8259A。
- `boot/setup.s`：设置 CR0 保护模式位后远跳转到 32 位代码。
- `boot/head.s`：入口符号是 `startup_32`。
- `boot/head.s`：定义 `_pg_dir`、`_idt`、`_gdt`、`_tmp_floppy_area`。
- `boot/head.s`：建立 4 个早期页表，映射内核最初使用的低端内存。

## 核心数据结构

- BIOS 参数保存区位于 `0x90000` 附近，由 setup 写入，后续 `init/main.c` 读取。
- 光标位置、内存大小、显示参数和硬盘参数都不是 C 结构体，而是固定地址数据。
- GDT 描述符定义代码段和数据段的 base、limit 和属性。
- IDT 在启动早期先被置为空入口，真正异常门由 `kernel/traps.c` 后续建立。
- 页目录 `_pg_dir` 位于 `head.s` 起始处，是早期分页的根。
- 页表项低位保存 present、write、user 等标志，高位保存物理页框地址。
- `_tmp_floppy_area` 为软盘 DMA 提供 1024 字节临时缓冲。
- `head.s` 的栈是进入 C 代码前的内核栈基础。

## 关键流程

- 总览：`BIOS -> boot/bootsect.s -> boot/setup.s -> boot/head.s -> init/main.c`。
- BIOS 把启动盘第一个扇区加载到物理地址 `0x7c00`。
- `bootsect.s` 设置段寄存器和栈，再把自身复制到 `0x90000`。
- 控制流跳到搬迁后的 bootsect，避免覆盖 BIOS 初始加载区。
- bootsect 读取 setup 到 `0x90200` 附近。
- bootsect 读取 system 到 `0x10000`，读取量受镜像布局限制。
- setup 保存 BIOS 参数，再把 system 搬到从 `0x00000` 开始的位置。
- setup 打开 A20，避免 1MB 地址回绕。
- setup 重新设置中断控制器，使硬件中断向量不覆盖 CPU 异常向量。
- setup 加载 GDTR/IDTR，设置 CR0.PE。
- 远跳转刷新流水线和 CS，进入 `head.s` 的 32 位入口。
- `head.s` 初始化段寄存器、栈和空 IDT。
- `head.s` 调用 `setup_paging`，设置 CR3 和 CR0.PG。
- 分页开启后，`head.s` 通过栈构造参数并调用 `main()`。

## 启动交接细节

- BIOS 只装入第一个扇区，所以 `boot/bootsect.s` 必须自己负责读取 `setup` 和 `system`。
- `boot/bootsect.s` 仍处于实模式，能使用 BIOS `int 0x13` 读盘，也能用 BIOS `int 0x10` 显示启动信息。
- `boot/bootsect.s` 写入或保留根设备号，供后续挂载根文件系统时使用。
- `boot/setup.s` 是最后一个可以方便调用 BIOS 的阶段，因此硬件参数必须在这里收集并保存到 `0x90000` 附近。
- `boot/setup.s` 打开 A20、加载临时 GDT/IDT、重映射 PIC，再通过 `CR0.PE` 和远跳转进入保护模式。
- `boot/head.s` 已经不能依赖 BIOS；它建立 32 位段环境、临时 IDT/GDT、早期分页和内核栈。
- `boot/head.s` 使用 `ret` 进入 `init/main.c` 的 `_main`，从此启动流程转入 C 代码初始化。

## 与其他模块的关系

- 与 `tools/build.c` 强绑定：镜像顺序必须是 bootsect、setup、system。
- 与顶层 `Makefile` 相关：`Image` 目标调用 `tools/build` 生成最终镜像。
- 与 `init/main.c` 相关：`main()` 读取 setup 保存在 `0x90000` 附近的硬件信息。
- 与 `mm/` 相关：`head.s` 只建立早期分页，运行期页管理由 `mm/memory.c` 接管。
- 与 `kernel/traps.c` 相关：启动早期 IDT 是临时的，正式异常门由 `trap_init()` 设置。
- 与 `kernel/blk_drv/hd.c` 相关：硬盘参数来自 setup 保存的 BIOS 数据。
- 与 `kernel/blk_drv/floppy.c` 相关：`_tmp_floppy_area` 被软盘驱动声明使用。
- 与 `include/asm/system.h` 相关：后续 C 代码使用同类描述符和中断控制宏。

## 推荐阅读顺序

- 先读 `tools/build.c`，确认镜像物理布局。
- 再读 `boot/bootsect.s`，只抓加载地址、扇区读取和跳转。
- 接着读 `boot/setup.s`，标出 BIOS 参数写入地址。
- 继续读 `setup.s` 的 A20、8259A、GDT/IDT 和 CR0 切换部分。
- 最后读 `boot/head.s` 的 `startup_32` 到 `setup_paging`。
- 回看 `init/main.c` 中对启动参数的使用。
- 第二遍阅读时再逐条解释汇编指令。
- 不建议第一次阅读就陷入每个 BIOS 中断参数细节。

## 常见误区

- `bootsect.s` 不是完整 bootloader，它只是极小的第一阶段加载器。
- `setup.s` 能调用 BIOS，是因为它仍在实模式；`head.s` 不能再这样做。
- 进入保护模式不等于分页已经开启，分页由 `head.s` 后续设置。
- `head.s` 已是 32 位汇编，不能继续按实模式段:偏移模型阅读。
- `0x90000` 附近的数据不是随意缓冲区，而是后续内核初始化依赖的启动参数区。
- 早期 IDT 为空不代表系统没有异常机制，只是正式初始化尚未发生。
- A20 没打开时访问 1MB 以上地址会回绕，system 移动可能失效。
- `tools/build.c` 的长度和签名检查失败通常意味着启动镜像布局已经被破坏。

[中文](./README.md) | [English](./README.en.md)

# tools

## 模块职责

- `tools/` 保存构造 Linux 0.11 启动镜像的宿主机工具。
- 当前核心文件是 `tools/build.c`。
- 镜像构造链是 `boot/bootsect + boot/setup + tools/system -> tools/build -> Image`。
- `build.c` 不会被链接进内核，也不会在目标系统中运行。
- 它在构建阶段读取 bootsect、setup 和 system 三个输入。
- 它把这些输入按启动代码要求的顺序写成 `Image`。
- 它负责校验 boot sector 的长度和 BIOS 启动签名。
- 它负责按扇区边界补齐 setup。
- 它负责限制 system 的最大长度，避免启动加载约定被破坏。
- 该模块是 `Makefile` 和 `boot/` 之间的胶水。
- 读懂它能解释为什么启动汇编使用那些固定加载地址。

## 关键文件

- `tools/build.c`：镜像生成工具的完整实现。
- `tools/build.c:die()`：输出错误并退出。
- `tools/build.c:usage()`：提示参数格式。
- `tools/build.c:main()`：读取三个输入文件并写出镜像。
- 顶层 `Makefile`：构建 `tools/system` 并调用 build 工具生成 `Image`。
- `boot/bootsect.s`：build 输出的第一部分。
- `boot/setup.s`：build 输出的第二部分。
- 内核 `system`：由 `boot/head.o`、`init/main.o`、`kernel/`、`mm/`、`fs/`、`lib/` 等链接得到。
- `System.map`：构建产物之一，用于符号参考，但不是 build 工具输入。

## 核心数据结构

- `build.c` 使用普通文件描述符读取输入文件。
- 它用固定大小缓冲区暂存读入的数据。
- boot sector 的逻辑大小是 512 字节。
- boot sector 的最后两个字节必须是 `0x55`、`0xAA`。
- setup 的输出按扇区补齐，保证 bootsect 能按扇区加载。
- system 跟在 setup 之后，供 bootsect/setup 装入和移动。
- 镜像顺序是 `bootsect + setup + system`。
- 这个顺序是隐式 ABI，`boot/` 代码和 `Makefile` 都依赖它。
- system 长度上限来自 Linux 0.11 启动代码和早期内存布局约束。
- 错误处理通过 `die()` 直接终止构建，避免生成不可启动镜像。

## 关键流程

- 总览：`boot/bootsect + boot/setup + tools/system -> tools/build -> Image`。
- `main(argc,argv)` 首先检查参数数量。
- build 工具打开 bootsect 输入文件。
- 它读取 boot sector 内容并检查读取长度。
- 它检查 boot sector 的启动签名。
- 若签名不是 BIOS 需要的值，工具调用 `die()`。
- 它把 boot sector 写到输出。
- build 工具打开 setup 输入文件。
- 它读取 setup 内容并写到输出。
- setup 不足固定扇区区域时，工具用 0 补齐。
- 这保证后面的 system 从 boot 代码预期的扇区边界开始。
- build 工具打开 system 输入文件。
- 它循环读取 system 并写到输出。
- 它统计 system 总长度。
- system 超出限制时，工具报错退出。
- 输出完成后得到可由 BIOS 加载首扇区的 `Image`。
- 运行期第一条指令仍来自 `boot/bootsect.s`，不是 `build.c`。

## Image 布局说明

- `boot/bootsect` 经过 `tools/build` 检查后写入 `Image` 的第一个扇区。
- `boot/bootsect` 的末尾必须包含 BIOS 识别启动盘所需的 `0xAA55` 签名。
- `tools/build` 会把根设备号写入 boot sector 的固定偏移，供启动时的 root-device handling 使用。
- `boot/setup` 紧跟 boot sector，并被补齐到固定 4 个扇区。
- `tools/system` 紧跟 setup 区域，它的开头是 `boot/head.s` 产生的 32 位入口代码。
- `Image` 不是带目录的容器格式，而是启动代码按固定偏移消费的连续字节流。
- 因此 `tools/build.c` 的输出顺序必须和 `boot/bootsect.s` 的 BIOS 读盘顺序完全一致。

## 与其他模块的关系

- 与 `boot/bootsect.s` 的关系：bootsect 假设 setup 和 system 位于固定镜像位置。
- 与 `boot/setup.s` 的关系：setup 的大小和补齐方式影响 system 起始扇区。
- 与 `boot/head.s` 的关系：head 是 system 的早期入口代码之一。
- 与顶层 `Makefile` 的关系：`make` 先编译工具，再使用工具拼接镜像。
- 与 `kernel/`、`mm/`、`fs/`、`lib/` 的关系：这些对象最终链接为 system 输入。
- 与 `include/` 的关系：工具本身不使用内核头定义运行期结构。
- 与训练流程的关系：Day 1 应先理解 build 输出布局，再读 boot 代码加载逻辑。
- 与现代构建环境的关系：历史工具链名称和选项可能需要兼容环境，但不改变 `build.c` 语义。

## 推荐阅读顺序

- 先读顶层 `Makefile` 的 `Image` 目标。
- 确认 bootsect、setup、system 三个输入如何生成。
- 阅读 `tools/build.c` 的 `usage()` 和参数检查。
- 阅读 boot sector 读取和签名检查部分。
- 阅读 setup 读取和补齐部分。
- 阅读 system 读取、长度统计和限制检查部分。
- 回到 `boot/bootsect.s`，对照其读取 setup/system 的扇区逻辑。
- 再读 `boot/setup.s`，理解 system 被移动到哪里。
- 最后读 `boot/head.s`，确认 system 中 32 位入口如何接手。

## 常见误区

- `tools/build.c` 是宿主机程序，不是 Linux 0.11 内核代码。
- `build.c` 不负责解析 ELF 或现代可执行格式，它只按历史构建产物做拼接。
- boot sector 签名检查不是形式要求，而是 BIOS 是否承认可启动扇区的条件。
- setup 补齐不是浪费空间，而是保证 system 的磁盘偏移可被启动代码预测。
- system 过大不是普通文件大小问题，而会破坏启动加载和早期内存布局。
- `Image` 不是普通归档文件，不能随意插入元数据。
- `System.map` 与 `Image` 相关但不是启动镜像组成部分。
- 改动 `build.c` 的输出顺序会直接破坏 boot 目录中的加载假设。
- 构建工具链问题不应通过改源码语义解决，应先识别历史工具链约束。
- 对训练项目而言，本模块的重点是镜像布局，而不是现代构建系统设计。

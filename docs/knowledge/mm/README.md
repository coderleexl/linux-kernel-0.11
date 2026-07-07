[中文](./README.md) | [English](./README.en.md)

# mm

## 模块职责

- `mm/` 是 Linux 0.11 的运行期内存管理模块。
- 它接管 `boot/head.s` 建立的早期分页环境。
- 它维护物理页引用计数。
- 它负责页表复制、释放和写时复制。
- 它处理页异常中的写保护异常和不存在页异常。
- 它为 fork、exit、exec 和文件按需装入提供基础能力。
- Linux 0.11 没有现代 VMA，地址空间规则更多由 LDT 和页表函数隐含表达。
- 模块很小，但与进程、文件系统和可执行装入紧密耦合。

## 关键文件

- `mm/memory.c`：内存管理的主体 C 实现。
- `mm/memory.c`：定义 `HIGH_MEMORY` 和 `mem_map[PAGING_PAGES]`。
- `mm/memory.c`：实现 `get_free_page()` 和 `free_page()`。
- `mm/memory.c`：实现 `free_page_tables()` 和 `copy_page_tables()`。
- `mm/memory.c`：实现 `put_page()`、`un_wp_page()`、`do_wp_page()`。
- `mm/memory.c`：实现 `do_no_page()`、`try_to_share()`、`share_page()`。
- `mm/memory.c`：实现 `mem_init()` 和 `calc_mem()`。
- `mm/page.s`：页异常汇编入口 `_page_fault`。
- `mm/page.s`：读取 CR2 获得触发异常的线性地址。
- `mm/page.s`：根据 error code 分发到 `_do_wp_page` 或 `_do_no_page`。
- `include/linux/mm.h`：声明页管理函数和页大小相关常量。
- `include/linux/sched.h`：提供进程 LDT、代码段/数据段 limit 等内存上下文信息。

## 核心数据结构

- `mem_map[]` 是物理页引用计数数组。
- `mem_map[]` 只管理 `LOW_MEM` 以上的页。
- `LOW_MEM` 以下包含内核、缓冲区和不可普通分配的区域。
- `HIGH_MEMORY` 保存初始化后可用物理内存上限。
- `PAGING_PAGES` 表示可管理页数量。
- 页目录项保存页表物理地址和权限位。
- 页表项保存物理页地址和 present/write/user 等标志。
- `MAP_NR(addr)` 把物理地址换算为 `mem_map[]` 下标。
- `task_struct.start_code` 和 LDT base 决定进程线性地址范围。
- `executable` inode 被 `do_no_page()` 用于从文件补页。

## 关键流程

- `mem_init(start_mem,end_mem)` 先把全部 `mem_map[]` 标成 `USED`。
- `mem_init()` 再把 `start_mem` 到 `end_mem` 范围内的页标为 0，表示可分配。
- `get_free_page()` 从 `mem_map` 末尾向前找空闲页。
- `get_free_page()` 找到页后把引用计数置 1，并用 `rep stosl` 清零 4KB。
- `free_page(addr)` 检查地址范围，递减引用计数，归零后成为空闲页。
- `copy_page_tables(from,to,size)` 为 fork 复制页表。
- `copy_page_tables()` 对普通页表项清除写位，使父子进程共享只读映射。
- `copy_page_tables()` 对 `LOW_MEM` 以上物理页增加 `mem_map` 引用计数。
- `free_page_tables(from,size)` 释放页表项引用和页表页。
- `put_page(page,address)` 把分配到的物理页插入目标线性地址页表。
- `write_verify(address)` 在写用户页前检查是否需要触发写时复制。
- `_page_fault` 保存寄存器，取 CR2，再按异常类型调用 C 函数。
- `do_wp_page()` 处理写保护异常，最终调用 `un_wp_page()`。
- `un_wp_page()` 若物理页引用计数为 1，则直接恢复写权限。
- `un_wp_page()` 若物理页被共享，则分配新页并复制旧页内容。
- `do_no_page()` 处理不存在页，可能分配空页，也可能从可执行文件读取页面。
- `try_to_share()` 尝试与其他进程共享同一可执行文件页面。
- `share_page()` 扫描任务表，为 `do_no_page()` 寻找可共享页面。

## 与其他模块的关系

- 与 `boot/` 的关系：`head.s` 只建立早期恒等映射，运行期管理由 `mm/memory.c` 完成。
- 与 `kernel/fork.c` 的关系：`copy_mem()` 调用 `copy_page_tables()`。
- 与 `kernel/exit.c` 的关系：`do_exit()` 调用 `free_page_tables()` 释放地址空间。
- 与 `fs/exec.c` 的关系：exec 设置可执行 inode 和参数页，缺页时由 `do_no_page()` 补入。
- 与 `fs/inode.c` 的关系：可执行文件 inode 的引用影响页面共享判断。
- 与 `include/linux/mm.h` 的关系：页常量和函数声明集中在该头文件。
- 与 `include/asm/segment.h` 的关系：用户空间访问依赖 FS 段辅助函数。

## 推荐阅读顺序

- 先读 `include/linux/mm.h`，确认页大小和函数声明。
- 回看 `boot/head.s` 的 `setup_paging`，理解初始页表。
- 阅读 `mm/memory.c` 顶部常量、`HIGH_MEMORY` 和 `mem_map[]`。
- 阅读 `mem_init()`、`get_free_page()`、`free_page()`。
- 阅读 `copy_page_tables()`，重点标记写权限清除和引用计数增加。
- 阅读 `free_page_tables()`，对照进程退出路径。
- 阅读 `mm/page.s`，掌握 CR2 和 error code 分发。
- 阅读 `do_wp_page()`、`un_wp_page()`，理解写时复制。
- 阅读 `do_no_page()`、`try_to_share()`、`share_page()`，理解缺页装入和共享。
- 最后用 `calc_mem()` 检查页表统计逻辑作为复习。

## 常见误区

- `mem_map[]` 不是虚拟地址映射表，而是物理页引用计数表。
- 写时复制不是在 fork 时复制物理页，而是在写异常发生时复制。
- 清除页表写位必须同时影响父子映射，否则共享页不会触发写异常。
- `LOW_MEM` 以下地址不能按普通空闲页理解。
- `do_no_page()` 不只是分配零页，它还可能读取可执行文件内容。
- `try_to_share()` 依赖进程 `executable` inode 判断能否共享页面。
- Linux 0.11 没有 `vm_area_struct`，不要套用现代 Linux 的 VMA 阅读模型。
- `page.s` 中的 error code 判断是理解 `do_wp_page` 和 `do_no_page` 分流的关键。
- 页表项低 12 位不是地址，它们保存权限和状态标志。
- `free_page()` 对引用计数的处理决定共享页是否真的释放。

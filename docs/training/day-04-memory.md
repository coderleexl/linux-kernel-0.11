[中文](./day-04-memory.md) | [English](./day-04-memory.en.md)

# Day 4: 内存管理

## 学习目标

- 理解 Linux 0.11 的物理页分配、页表和引用计数。
- 理解 fork 的页表复制和写时复制。
- 理解页异常入口、写保护异常和缺页装入。

## 前置知识

- 80386 分页机制、页目录、页表和页表项标志。
- 虚拟地址、线性地址和物理地址的区别。
- 引用计数和 copy-on-write 基本概念。

## 源码地图

- `mm/memory.c`：内存管理核心。
- `mm/page.s`：页异常汇编入口。
- `include/linux/mm.h`：页相关宏和函数声明。
- `include/linux/sched.h`：进程 LDT 和地址空间边界。

## 核心概念

- `mem_map[]` 记录物理页引用计数。
- `get_free_page()` 返回清零后的物理页地址。
- `copy_page_tables()` 复制页表项并去掉写权限，实现写时复制。
- `do_wp_page()` 处理写保护异常。
- `do_no_page()` 处理不存在页，可能从可执行文件读取数据。

## 关键流程

1. `mem_init()` 根据内存边界初始化 `mem_map[]`。
2. fork 调用 `copy_page_tables()`，父子页表项共享物理页。
3. 子进程或父进程写共享页时触发页异常。
4. `page.s` 进入 C 处理函数，`do_wp_page()` 分配并复制新页。
5. 进程退出时 `free_page_tables()` 递减引用计数并释放页。

## 调用链

```text
init/main.c -> mem_init
sys_fork -> copy_process -> copy_mem -> copy_page_tables
page fault -> mm/page.s -> do_wp_page / do_no_page
do_exit -> free_page_tables -> free_page
```

## 关键数据结构

- `mem_map[]`
- 页目录项和页表项。
- `HIGH_MEMORY`
- 进程代码段/数据段 limit 和 base。

## 逐文件阅读顺序

1. `include/linux/mm.h`
2. `mm/memory.c` 的初始化和页分配函数
3. `mm/memory.c` 的页表复制/释放函数
4. `mm/page.s`
5. `mm/memory.c` 的 `do_wp_page()` 和 `do_no_page()`

## 难点注解

- Linux 0.11 没有现代 VMA，缺页逻辑与进程段和可执行文件信息直接耦合。
- 页表项的低位标志很关键，读代码时要同时看地址掩码和权限位。
- 写时复制需要父子双方页表都去掉写权限，否则无法捕获第一次写入。

## 调试/实验建议

- 画出 fork 前后同一虚拟页对应的页表项和 `mem_map` 变化。
- 手工推导一个页异常地址如何定位页目录项和页表项。
- 静态检查 `get_free_page()` 返回页如何被清零并插入页表。

## 练习题

1. `mem_map[]` 为什么使用引用计数而不是布尔占用标记？
2. 写时复制为什么要依赖页表写权限位？
3. `do_no_page()` 与 `do_wp_page()` 的触发条件有什么不同？
4. 进程退出时为什么必须释放页表而不只是释放 `task_struct`？

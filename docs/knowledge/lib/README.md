[中文](./README.md) | [English](./README.en.md)

# lib

## 模块职责

- `lib/` 提供 Linux 0.11 的最小 C 库片段。
- 它主要服务用户态初始化程序和简单用户程序。
- 它包含系统调用封装、字符串函数、字符分类、`errno` 和简单堆分配器。
- 它不是现代 glibc，也没有完整标准库目标。
- 系统调用封装展示用户态如何通过 `_syscall` 宏进入内核。
- 部分字符串和工具函数也被内核代码包含或复用。
- `lib/` 是理解用户态和内核态边界的最佳入口之一。
- 它与 `include/unistd.h`、`kernel/system_call.s`、`include/linux/sys.h` 必须一起阅读。

## 关键文件

- `lib/open.c`：实现可变参数 `open()`，最终触发 `open` 系统调用。
- `lib/close.c`：使用 `_syscall1(int,close,int,fd)`。
- `lib/write.c`：使用 `_syscall3(int,write,int,fd,const char *,buf,off_t,count)`。
- `lib/execve.c`：使用 `_syscall3(int,execve,const char *,file,char **,argv,char **,envp)`。
- `lib/wait.c`：封装 `waitpid`，并实现 `wait()` 调用 `waitpid(-1,...)`。
- `lib/_exit.c`：实现 `_exit()`，直接触发退出系统调用。
- `lib/setsid.c`：封装 `setsid`。
- `lib/dup.c`：封装 `dup`。
- `lib/errno.c`：定义全局 `int errno`。
- `lib/string.c`：提供非内联字符串函数支撑。
- `include/string.h`：包含大量 `extern inline` 字符串和内存操作函数。
- `lib/ctype.c`：定义 `_ctype[]` 和 `_ctmp`。
- `lib/malloc.c`：实现桶式小块分配器和 `free_s()`。
- `include/unistd.h`：定义系统调用号和 `_syscall0` 到 `_syscall3` 宏。

## 核心数据结构

- `errno` 保存最近一次系统调用封装转换出的错误号。
- `_syscallN` 宏约定 `eax` 放系统调用号。
- `_syscallN` 宏按参数数量把参数放入 `ebx`、`ecx`、`edx`。
- 系统调用返回值若为负数，封装层把 `errno` 设为 `-res` 并返回 `-1`。
- `struct bucket_desc` 是 `malloc.c` 的块描述符。
- `bucket_desc.page` 指向分配页。
- `bucket_desc.freeptr` 指向该页中下一个空闲块。
- `bucket_desc.refcnt` 记录该页中已分配块数量。
- `bucket_desc.bucket_size` 记录桶大小。
- `struct _bucket_dir` 把固定大小桶和描述符链表对应起来。
- `bucket_dir[]` 覆盖 16、32、64 到 4096 字节等不同分配粒度。
- `free_bucket_desc` 保存空闲 bucket 描述符链表。

## 关键流程

- 用户程序调用 `open()`、`write()`、`execve()` 等 libc 封装。
- 封装函数展开 `_syscallN` 宏。
- 宏把调用号和参数放到约定寄存器。
- 宏执行 `int $0x80`，CPU 进入内核系统调用门。
- `kernel/system_call.s` 检查调用号并查 `sys_call_table`。
- 内核执行对应 `sys_*` 函数后把结果放回 `eax`。
- `_syscallN` 宏检查返回值范围。
- 负错误返回被转成用户态 `errno` 和 `-1`。
- `open.c` 因为 mode 只在创建文件时需要，所以使用可变参数取第三参。
- `wait.c` 的 `wait()` 是 `waitpid(-1,wait_stat,0)` 的薄封装。
- `_exit()` 标记为 `volatile`，因为成功后不会返回调用者。
- `malloc()` 首先选择能容纳请求长度的 bucket。
- 若没有可用 `bucket_desc`，`init_bucket_desc()` 申请新页保存描述符。
- 若对应 bucket 没有空闲块，`malloc()` 申请一页并切成多个同大小块。
- `free_s(obj,size)` 根据 size 找 bucket，把对象挂回空闲链。
- `string.h` 中的内联汇编字符串函数使用 x86 字符串指令提高早期性能。

## 与其他模块的关系

- 与 `include/unistd.h` 的关系：系统调用号和 `_syscall` 宏在这里定义。
- 与 `include/linux/sys.h` 的关系：调用号顺序必须与 `sys_call_table` 一致。
- 与 `kernel/system_call.s` 的关系：`int 0x80` 后统一进入该汇编入口。
- 与 `fs/` 的关系：`open/read/write/execve` 封装最终调用文件系统相关 `sys_*`。
- 与 `kernel/exit.c` 的关系：`_exit`、`wait`、`setsid`、`dup` 等进入进程管理逻辑。
- 与 `mm/` 的关系：`malloc.c` 自身是用户态分配器，不等同于内核页分配。
- 与 `include/string.h` 的关系：字符串函数声明和大量内联实现不只在 `lib/string.c`。

## 推荐阅读顺序

- 先读 `include/unistd.h` 的系统调用号和 `_syscall` 宏。
- 阅读 `lib/write.c` 或 `lib/close.c`，看最简单封装。
- 阅读 `lib/open.c`，理解可变参数 mode。
- 对照 `kernel/system_call.s` 和 `include/linux/sys.h` 验证编号到表项的路径。
- 阅读 `lib/errno.c`，理解错误转换。
- 阅读 `lib/wait.c`、`lib/_exit.c`、`lib/execve.c`，连接进程和 exec。
- 阅读 `include/string.h` 和 `lib/string.c`，区分内联和外部实现。
- 最后阅读 `lib/malloc.c`，理解 bucket allocator。

## 常见误区

- `lib/` 中的 `open()` 不实现文件打开语义，真正实现是 `fs/open.c:sys_open()`。
- `_syscall` 宏不是普通函数调用，它会触发特权级切换。
- `errno` 是用户态约定，内核只返回负错误码。
- `malloc.c` 的 bucket 分配器不是内核 `get_free_page()`。
- `free_s()` 需要传入 size，这与现代 `free(ptr)` 接口不同。
- `string.h` 中很多函数是内联汇编，不能只查 `lib/string.c`。
- 系统调用号顺序错位会导致完全错误的内核函数被调用。
- `_exit()` 成功时不返回，因此调用后的用户态清理逻辑不会执行。
- `wait()` 只是 `waitpid` 的特例，不是独立内核系统调用。
- 这里的 C 库是历史自举环境的一部分，不应按完整 POSIX libc 期待功能。

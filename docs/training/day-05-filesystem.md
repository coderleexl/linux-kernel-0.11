[中文](./day-05-filesystem.md) | [English](./day-05-filesystem.en.md)

# Day 5: 文件系统

## 学习目标

- 理解 Linux 0.11 文件系统层的主要结构和读写路径。
- 理解 buffer cache、superblock、inode、file 和目录项的关系。
- 能跟踪一次 `open/read/write/exec` 到块设备请求的流程。

## 前置知识

- Unix 文件描述符、inode、目录树和设备文件概念。
- 块设备、缓存和同步/异步 I/O 基础。
- Minix 文件系统的超级块、位图、inode 和数据区布局。

## 源码地图

- `include/linux/fs.h`：文件系统核心结构。
- `fs/buffer.c`：块缓存。
- `fs/super.c`：超级块和根文件系统。
- `fs/inode.c`：inode 表和块映射。
- `fs/namei.c`：路径解析。
- `fs/open.c`、`fs/read_write.c`：文件操作系统调用。
- `fs/exec.c`：可执行文件装入。
- `fs/block_dev.c`、`fs/char_dev.c`：设备文件分发。

## 核心概念

- 进程文件描述符表指向全局 `file_table`，`file` 指向 inode。
- inode 描述文件对象，目录项把名字映射到 inode 号。
- buffer cache 是文件系统和块设备之间的核心缓存层。
- 普通文件、目录、块设备、字符设备和管道在读写时走不同分支。

## 关键流程

1. `mount_root()` 读取根设备超级块和根 inode。
2. `sys_open()` 解析路径、分配 fd 和 `file` 表项。
3. `sys_read()` 根据 inode 类型选择普通文件、设备或管道读。
4. 普通文件通过 `bmap()` 找到块号，再通过 `bread()` 读 buffer。
5. buffer cache 需要真实 I/O 时调用 `ll_rw_block()` 进入块驱动。

## 调用链

```text
sys_open -> open_namei/namei -> iget -> file_table
sys_read -> file_read -> bmap -> bread -> ll_rw_block -> block driver
sys_execve -> do_execve -> namei -> read executable -> mm 缺页协作
mount_root -> read_super -> iget(root)
```

## 关键数据结构

- `struct buffer_head`
- `struct m_inode`
- `struct super_block`
- `struct file`
- `struct dir_entry`
- inode/zone 位图。

## 逐文件阅读顺序

1. `include/linux/fs.h`
2. `fs/buffer.c`
3. `fs/super.c`
4. `fs/inode.c`
5. `fs/namei.c`
6. `fs/open.c`
7. `fs/read_write.c`
8. `fs/exec.c`

## 难点注解

- buffer 的锁、脏位、最新标志和等待队列共同决定 I/O 同步行为。
- `namei.c` 中父目录、目标名和目标 inode 的关系容易混淆。
- 设备文件的路径解析仍由文件系统完成，但读写会转到驱动。

## 调试/实验建议

- 画出 fd、`file`、inode、buffer、块设备请求之间的指针关系。
- 静态跟踪 `/etc/rc` 或 `/bin/sh` 的 `exec` 路径。
- 对照 `include/linux/fs.h` 标注每个结构的引用计数字段。

## 练习题

1. 为什么同一个 inode 可以被多个 fd 间接引用？
2. buffer cache 为什么需要同时记录设备号和块号？
3. `namei()` 和 `open_namei()` 的职责有什么不同？
4. 字符设备文件为什么不经过普通文件的块映射？

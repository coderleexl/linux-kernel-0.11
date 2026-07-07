[中文](./README.md) | [English](./README.en.md)

# fs

## 模块职责

- `fs/` 实现 Linux 0.11 的文件系统层。
- 它提供 Minix 文件系统元数据管理。
- 它实现 buffer cache，连接文件系统和块设备。
- 它维护系统级 inode 表、file 表和 superblock 表。
- 它实现路径解析、目录项增删、文件打开关闭和读写。
- 它处理普通文件、目录、块设备、字符设备和管道。
- 它实现 `execve` 所需的可执行文件读取和参数复制。
- 它向上承接系统调用，向下调用块设备和字符设备驱动。
- 文件系统层是进程、内存、驱动之间最密集的交叉点之一。

## 关键文件

- `include/linux/fs.h`：定义 `buffer_head`、`m_inode`、`file`、`super_block`。
- `fs/buffer.c`：实现 `getblk()`、`bread()`、`breada()`、`brelse()`、`buffer_init()`。
- `fs/super.c`：实现 `get_super()`、`read_super()`、`mount_root()`、`sys_mount()`。
- `fs/inode.c`：实现 `iget()`、`iput()`、`bmap()`、`create_block()`、`get_empty_inode()`。
- `fs/bitmap.c`：实现 `new_block()`、`free_block()`、`new_inode()`、`free_inode()`。
- `fs/namei.c`：实现 `namei()`、`open_namei()`、`sys_mkdir()`、`sys_unlink()`、`sys_link()`。
- `fs/open.c`：实现 `sys_open()`、`sys_close()`、`sys_chdir()`、`sys_chroot()`。
- `fs/read_write.c`：实现 `sys_read()`、`sys_write()`、`sys_lseek()`。
- `fs/file_dev.c`：实现普通文件 `file_read()` 和 `file_write()`。
- `fs/block_dev.c`：实现块设备文件读写。
- `fs/char_dev.c`：按主设备号把字符设备读写分发给 TTY、内存等设备。
- `fs/pipe.c`：实现管道 inode 和 `sys_pipe()`。
- `fs/exec.c`：实现 `do_execve()`、`copy_strings()`、`change_ldt()`。
- `fs/truncate.c`：释放 inode 的直接、一次间接和二次间接数据块。
- `fs/stat.c`、`fs/fcntl.c`、`fs/ioctl.c`：提供状态、fd 控制和 ioctl 系统调用。

## 核心数据结构

- `struct buffer_head` 保存块设备号、块号、脏位、锁、最新标志和等待队列。
- `buffer_head.b_data` 指向实际 1024 字节块数据。
- `hash_table[NR_HASH]` 用设备号和块号快速查找 buffer。
- `free_list` 串联可复用 buffer。
- `struct m_inode` 是内存 inode，包含磁盘 inode 字段和运行期字段。
- `m_inode.i_count` 是引用计数，`i_lock` 表示 inode 锁。
- `m_inode.i_dirt` 表示 inode 需要写回。
- `m_inode.i_pipe` 区分管道 inode。
- `m_inode.i_zone[]` 保存 Minix 直接、一次间接、二次间接块号。
- `struct file` 保存 `f_mode`、`f_flags`、`f_count`、`f_inode`、`f_pos`。
- `file_table[NR_FILE]` 是系统级打开文件表。
- `struct super_block` 保存 inode/zone 位图、根 inode 和挂载 inode。
- `super_block.s_imap[]` 和 `s_zmap[]` 保存位图 buffer。
- `struct dir_entry` 把文件名映射到 inode 号。

## 关键流程

- `buffer_init(buffer_end)` 在内核末尾和缓冲区末尾之间布置 buffer 头和数据区。
- `getblk(dev,block)` 先查 hash，再从 free list 选择合适 buffer。
- `bread(dev,block)` 通过 `getblk()` 取得 buffer，必要时调用 `ll_rw_block(READ,bh)`。
- `brelse(bh)` 解锁并唤醒等待者，把 buffer 还给缓存管理。
- `mount_root()` 读取根设备超级块，加载 inode/zone 位图，取得根 inode。
- `iget(dev,nr)` 从 `inode_table` 查找或读取指定 inode。
- `iput(inode)` 递减引用计数，必要时截断、写回或释放 inode。
- `_bmap(inode,block,create)` 把文件逻辑块映射到设备块。
- `namei(pathname)` 从当前目录或根目录开始逐级查找目录项。
- `open_namei()` 在 open 场景下处理创建、截断和权限检查。
- `sys_open()` 分配 fd 和 `file_table` 项，再把 inode 挂到 `file.f_inode`。
- `sys_close()` 清理 fd，递减 `file.f_count`，最终 `iput()` inode。
- `sys_read()` 根据 inode 类型分发到管道、字符设备、块设备、目录或普通文件。
- `sys_write()` 使用同样分发模式，普通文件最终进入 `file_write()`。
- `file_read()` 通过 `bmap()` 和 `bread()` 逐块复制到用户缓冲区。
- `file_write()` 必要时 `create_block()` 分配数据块并标记 buffer 脏。
- `do_execve()` 读取 a.out 头，复制 argv/envp，调整 LDT，关闭 close-on-exec fd。

## 与其他模块的关系

- 与 `kernel/` 的关系：系统调用从 `system_call.s` 进入 `sys_open`、`sys_read` 等函数。
- 与 `kernel/sched.c` 的关系：buffer、inode、管道和设备等待都依赖 sleep/wakeup。
- 与 `mm/` 的关系：`exec.c` 设置新地址空间，缺页时由 `mm/memory.c` 读取可执行文件页。
- 与 `drivers` 的关系：buffer cache 调用 `ll_rw_block()`，字符设备经 `rw_char()` 进入 TTY 等驱动。
- 与 `include/` 的关系：核心结构集中在 `include/linux/fs.h`。
- 与 `lib/` 的关系：用户态 `open/read/write/execve` 封装最终落到这里。

## 推荐阅读顺序

- 先读 `include/linux/fs.h`，把四个核心结构字段标出来。
- 阅读 `fs/buffer.c`，理解缓存块生命周期。
- 阅读 `fs/super.c` 的 `mount_root()`，建立根文件系统视角。
- 阅读 `fs/inode.c` 的 `iget()`、`iput()`、`bmap()`。
- 阅读 `fs/bitmap.c`，理解 inode 和数据块分配。
- 阅读 `fs/namei.c`，重点跟踪 `get_dir()`、`dir_namei()`、`namei()`、`open_namei()`。
- 阅读 `fs/open.c` 和 `fs/read_write.c`，连接系统调用入口。
- 阅读 `fs/file_dev.c`、`block_dev.c`、`char_dev.c`，区分文件类型分发。
- 最后阅读 `fs/exec.c`、`pipe.c`、`truncate.c` 作为专题。

## 常见误区

- 文件描述符不是 inode；fd 指向 `file`，`file` 再指向 inode。
- `buffer_head` 缓存的是设备块，不是某个文件专属缓存。
- `i_count` 和 `f_count` 是不同层级的引用计数。
- 目录本质上也是普通 inode 的数据内容，只是解释为 `dir_entry` 数组。
- 设备文件有 inode 和路径名，但读写语义由主次设备号决定。
- `namei()` 返回目标 inode，`open_namei()` 还要处理创建和打开标志。
- `bmap()` 只查找已有块，`create_block()` 才会按需分配。
- `execve` 不只是文件读取，还会重建用户栈、参数页和 LDT。
- buffer 的锁和等待队列决定 I/O 并发行为，不能忽略。
- Minix 文件系统限制和 Linux 0.11 的结构体字段紧密相关，不应套用 ext2 或现代 VFS 模型。

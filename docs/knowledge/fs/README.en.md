[中文](./README.md) | [English](./README.en.md)

# fs

## Module Responsibility

The `fs/` directory implements the Linux 0.11 filesystem layer around the Minix filesystem, file descriptors, inodes, superblocks, pathname lookup, buffer cache, pipes, and file read/write paths.

## Key Files

- `buffer.c`: buffer cache and block I/O boundary.
- `inode.c`: inode cache, reference counts, dirty state, and block mapping.
- `namei.c`: pathname parsing, directory lookup, create/link/unlink.
- `open.c`: open, close, permissions, and file descriptor setup.
- `read_write.c`: read/write syscall dispatch.
- `super.c`, `bitmap.c`, `truncate.c`, `exec.c`: filesystem support paths.

## Core Data Structures

- `struct buffer_head`
- `struct m_inode`
- `struct super_block`
- `struct file`
- `inode_table[]`, `file_table[]`, and buffer hash/free lists.

## Key Flows

```text
open() -> sys_open() -> open_namei() -> iget()/namei() -> file table entry
read() -> sys_read() -> file_read()/block_read() -> buffer cache -> block driver
pathname -> namei() -> directory entries -> inode
```

## Relationships With Other Modules

- Block I/O reaches `kernel/blk_drv/ll_rw_blk.c`.
- Processes hold file descriptors through `task_struct`.
- `exec.c` connects filesystem lookup with process memory setup.
- Device nodes connect filesystem metadata to drivers.

## Recommended Reading Order

1. `include/linux/fs.h`
2. `fs/buffer.c`
3. `fs/inode.c`
4. `fs/namei.c`
5. `fs/open.c`
6. `fs/read_write.c`
7. `fs/super.c` and support files.

## Common Misunderstandings

- A file descriptor, `struct file`, inode, and disk block are different layers.
- Buffer-cache state is shared across filesystem and block drivers.
- Pathname lookup mutates reference counts and can allocate or release inodes.
- Minix filesystem constraints shape many Linux 0.11 data structures.

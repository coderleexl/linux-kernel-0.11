[中文](./README.md) | [English](./README.en.md)

# drivers

## Module Responsibility

Linux 0.11 stores driver code under `kernel/blk_drv/` and `kernel/chr_drv/`. This documentation groups them as `drivers` because new readers usually need to understand the block-device path and the character/TTY path together.

## Key Files

- `kernel/blk_drv/ll_rw_blk.c`: generic block request queue.
- `kernel/blk_drv/hd.c`: hard-disk driver.
- `kernel/blk_drv/floppy.c`: floppy driver state machine.
- `kernel/blk_drv/ramdisk.c`: ramdisk support.
- `kernel/chr_drv/tty_io.c`: TTY queues and read/write.
- `kernel/chr_drv/console.c`: console output.
- `kernel/chr_drv/keyboard.S`: keyboard interrupt path.
- `kernel/chr_drv/serial.c`: serial port setup and interrupt handling.

## Core Data Structures

- `struct request`
- `request[]` queue
- `struct tty_struct`
- TTY read/write/secondary queues
- Device major/minor numbers

## Key Flows

```text
buffer cache -> ll_rw_block() -> request queue -> hd/floppy/ramdisk -> interrupt completion
keyboard interrupt -> keyboard.S -> tty queue -> tty_read()
console write -> tty_write() -> console.c
```

## Relationships With Other Modules

- `fs/buffer.c` submits block requests.
- `fs/read_write.c` routes device files to device operations.
- Scheduler sleep/wakeup is used while waiting for I/O.
- TTY input affects shell/user-process interaction.

## Recommended Reading Order

1. `kernel/blk_drv/blk.h`
2. `kernel/blk_drv/ll_rw_blk.c`
3. `kernel/blk_drv/hd.c`
4. `kernel/chr_drv/tty_io.c`
5. `kernel/chr_drv/console.c`
6. `kernel/chr_drv/keyboard.S`
7. `kernel/chr_drv/serial.c`

## Common Misunderstandings

- Block drivers are not called directly by most filesystem code; requests pass through a queue.
- Character devices often operate through queues rather than block buffers.
- Interrupt completion is part of the normal I/O control flow.
- TTY is both a device interface and a line-discipline mechanism.

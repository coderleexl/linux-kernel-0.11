!
! SYS_SIZE is the number of clicks (16 bytes) to be loaded.
! 0x3000 is 0x30000 bytes = 196kB, more than enough for current
! versions of linux
!
SYSSIZE = 0x3000
!
!	bootsect.s		(C) 1991 Linus Torvalds
!
! 中文注解：这是 BIOS 交给 Linux 0.11 的第一段代码。BIOS 只保证把
! 启动盘第一个 512 字节扇区装入 0x7c00 并跳到这里执行；此时仍是
! 16 位实模式，所以本文件依赖 BIOS 中断读盘、显示字符串，并在末尾
! 保留 0xAA55 签名。它的核心职责不是初始化内核，而是把后续 setup
! 和 system 装入约定内存位置，再把控制权交给 setup.s。
!
! bootsect.s is loaded at 0x7c00 by the bios-startup routines, and moves
! iself out of the way to address 0x90000, and jumps there.
!
! It then loads 'setup' directly after itself (0x90200), and the system
! at 0x10000, using BIOS interrupts. 
!
! NOTE! currently system is at most 8*65536 bytes long. This should be no
! problem, even in the future. I want to keep it simple. This 512 kB
! kernel size should be enough, especially as this doesn't contain the
! buffer cache as in minix
!
! The loader has been made as simple as possible, and continuos
! read errors will result in a unbreakable loop. Reboot by hand. It
! loads pretty fast by getting whole sectors at a time whenever possible.

.globl begtext, begdata, begbss, endtext, enddata, endbss
.text
begtext:
.data
begdata:
.bss
begbss:
.text

SETUPLEN = 4				! nr of setup-sectors
BOOTSEG  = 0x07c0			! original address of boot-sector
INITSEG  = 0x9000			! we move boot here - out of the way
SETUPSEG = 0x9020			! setup starts here
SYSSEG   = 0x1000			! system loaded at 0x10000 (65536).
ENDSEG   = SYSSEG + SYSSIZE		! where to stop loading

! ROOT_DEV:	0x000 - same type of floppy as boot.
!		0x301 - first partition on first drive etc
ROOT_DEV = 0x306

entry start
start:
! BIOS 从 0x7c00 开始执行 boot sector。这里先把 512 字节启动扇区
! 从 BOOTSEG:0 复制到 INITSEG:0，也就是物理地址 0x90000。这样做的
! 教学重点是“让出低地址装载区”：后面 system 会被 BIOS 读到 0x10000，
! setup 还会把它搬到 0x00000 开始的位置，原始 0x7c00 不能长期占用。
	mov	ax,#BOOTSEG
	mov	ds,ax
	mov	ax,#INITSEG
	mov	es,ax
	mov	cx,#256
	sub	si,si
	sub	di,di
	rep
	movw
	jmpi	go,INITSEG
go:	mov	ax,cs
	mov	ds,ax
	mov	es,ax
! put stack at 0x9ff00.
! 搬迁后的 bootsect 使用 0x9000 段，并把栈放到 0x9ff00 附近。
! 这个区域高于 bootsect/setup 保存区，低于 BIOS 常用高端区域，
! 足够支撑本阶段少量 call/int/push 操作。
	mov	ss,ax
	mov	sp,#0xFF00		! arbitrary value >>512

! load the setup-sectors directly after the bootblock.
! Note that 'es' is already set up.

load_setup:
! setup 固定紧跟 boot sector 存放在镜像里，因此从第 2 个扇区读起，
! 读入 INITSEG:0x0200，也就是物理地址 0x90200。读失败时复位软驱并
! 重试；这是早期启动代码的典型策略，保持逻辑极小，不做复杂错误恢复。
	mov	dx,#0x0000		! drive 0, head 0
	mov	cx,#0x0002		! sector 2, track 0
	mov	bx,#0x0200		! address = 512, in INITSEG
	mov	ax,#0x0200+SETUPLEN	! service 2, nr of sectors
	int	0x13			! read it
	jnc	ok_load_setup		! ok - continue
	mov	dx,#0x0000
	mov	ax,#0x0000		! reset the diskette
	int	0x13
	j	load_setup

ok_load_setup:

! Get disk drive parameters, specifically nr of sectors/track

! 通过 BIOS int 0x13/AH=08 取得每磁道扇区数。后面的 read_it 需要它
! 判断一次能读多少扇区，也用于 ROOT_DEV 为 0 时推断软盘根设备类型。
	mov	dl,#0x00
	mov	ax,#0x0800		! AH=8 is get drive parameters
	int	0x13
	mov	ch,#0x00
	seg cs
	mov	sectors,cx
	mov	ax,#INITSEG
	mov	es,ax

! Print some inane message

	mov	ah,#0x03		! read cursor pos
	xor	bh,bh
	int	0x10
	
	mov	cx,#24
	mov	bx,#0x0007		! page 0, attribute 7 (normal)
	mov	bp,#msg1
	mov	ax,#0x1301		! write string, move cursor
	int	0x10

! ok, we've written the message, now
! we want to load the system (at 0x10000)

! system 是由 head.s 和后续内核对象链接出的主体。bootsect 仍在实模式，
! 所以只能继续用 BIOS int 0x13 读盘；目标地址先选 0x10000，避开
! 0x90000 的启动参数区，也方便 setup.s 稍后整体搬到 0x00000。
	mov	ax,#SYSSEG
	mov	es,ax		! segment of 0x010000
	call	read_it
	call	kill_motor

! After that we check which root-device to use. If the device is
! defined (!= 0), nothing is done and the given device is used.
! Otherwise, either /dev/PS0 (2,28) or /dev/at0 (2,8), depending
! on the number of sectors that the BIOS reports currently.

! root_dev 位于启动扇区尾部，tools/build.c 可在生成 Image 时覆盖它。
! 若为 0，则这里按 BIOS 报告的软盘几何参数选择根设备；若无法识别，
! 代码故意停在 undef_root，避免带着错误根设备继续启动。
	seg cs
	mov	ax,root_dev
	cmp	ax,#0
	jne	root_defined
	seg cs
	mov	bx,sectors
	mov	ax,#0x0208		! /dev/ps0 - 1.2Mb
	cmp	bx,#15
	je	root_defined
	mov	ax,#0x021c		! /dev/PS0 - 1.44Mb
	cmp	bx,#18
	je	root_defined
undef_root:
	jmp undef_root
root_defined:
	seg cs
	mov	root_dev,ax

! after that (everyting loaded), we jump to
! the setup-routine loaded directly after
! the bootblock:

! 到这里 bootsect 的任务完成：setup 与 system 已在内存中，根设备号
! 已写回启动扇区数据区。远跳转到 SETUPSEG:0，把控制权交给 setup.s。
	jmpi	0,SETUPSEG

! This routine loads the system at address 0x10000, making sure
! no 64kB boundaries are crossed. We try to load it as fast as
! possible, loading whole tracks whenever we can.
!
! in:	es - starting address segment (normally 0x1000)
!
sread:	.word 1+SETUPLEN	! sectors read of current track
head:	.word 0			! current head
track:	.word 0			! current track

read_it:
! read_it 以 64KB 边界为单位推进 ES，避免 BIOS 一次读盘跨越 DMA/段
! 边界。它尽量整磁道读取以减少 BIOS 调用次数，但仍严格受 ENDSEG 限制，
! 因此 Image 中 system 的大小必须和 SYSSIZE/tools/build.c 的检查一致。
	mov ax,es
	test ax,#0x0fff
die:	jne die			! es must be at 64kB boundary
	xor bx,bx		! bx is starting address within segment
rp_read:
	mov ax,es
	cmp ax,#ENDSEG		! have we loaded all yet?
	jb ok1_read
	ret
ok1_read:
	seg cs
	mov ax,sectors
	sub ax,sread
	mov cx,ax
	shl cx,#9
	add cx,bx
	jnc ok2_read
	je ok2_read
	xor ax,ax
	sub ax,bx
	shr ax,#9
ok2_read:
	call read_track
	mov cx,ax
	add ax,sread
	seg cs
	cmp ax,sectors
	jne ok3_read
	mov ax,#1
	sub ax,head
	jne ok4_read
	inc track
ok4_read:
	mov head,ax
	xor ax,ax
ok3_read:
	mov sread,ax
	shl cx,#9
	add bx,cx
	jnc rp_read
	mov ax,es
	add ax,#0x1000
	mov es,ax
	xor bx,bx
	jmp rp_read

read_track:
! read_track 把当前 track/head/sread 转换成 BIOS int 0x13 的 CHS 参数。
! 如果 BIOS 报错，就复位控制器并重读同一段；这保持了加载流程的确定性，
! 也解释了为什么连续硬件错误会导致启动阶段停在这里。
	push ax
	push bx
	push cx
	push dx
	mov dx,track
	mov cx,sread
	inc cx
	mov ch,dl
	mov dx,head
	mov dh,dl
	mov dl,#0
	and dx,#0x0100
	mov ah,#2
	int 0x13
	jc bad_rt
	pop dx
	pop cx
	pop bx
	pop ax
	ret
bad_rt:	mov ax,#0
	mov dx,#0
	int 0x13
	pop dx
	pop cx
	pop bx
	pop ax
	jmp read_track

/*
 * This procedure turns off the floppy drive motor, so
 * that we enter the kernel in a known state, and
 * don't have to worry about it later.
 */
kill_motor:
! 读盘完成后关闭软驱马达，让后续内核进入一个已知硬件状态。真正的软盘
! 驱动稍后会重新接管控制器，而不是继承 bootsect 的临时状态。
	push dx
	mov dx,#0x3f2
	mov al,#0
	outb
	pop dx
	ret

sectors:
	.word 0

msg1:
	.byte 13,10
	.ascii "Loading system ..."
	.byte 13,10,13,10

.org 508
root_dev:
	.word ROOT_DEV
boot_flag:
	.word 0xAA55

.text
endtext:
.data
enddata:
.bss
endbss:

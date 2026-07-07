!
!	setup.s		(C) 1991 Linus Torvalds
!
! 中文注解：setup.s 是 16 位实模式的第二阶段启动代码。bootsect 已经
! 把它装入 0x90200，并把 system 装入 0x10000；本文件趁还能调用 BIOS
! 中断时收集硬件参数，然后移动 system、准备 GDT/IDT、打开 A20、重映射
! 8259A，最后设置 CR0.PE 并远跳转到 32 位保护模式入口 head.s。
!
! setup.s is responsible for getting the system data from the BIOS,
! and putting them into the appropriate places in system memory.
! both setup.s and system has been loaded by the bootblock.
!
! This code asks the bios for memory/disk/other parameters, and
! puts them in a "safe" place: 0x90000-0x901FF, ie where the
! boot-block used to be. It is then up to the protected mode
! system to read them from there before the area is overwritten
! for buffer-blocks.
!

! NOTE! These had better be the same as in bootsect.s!

INITSEG  = 0x9000	! we move boot here - out of the way
SYSSEG   = 0x1000	! system loaded at 0x10000 (65536).
SETUPSEG = 0x9020	! this is the current segment

.globl begtext, begdata, begbss, endtext, enddata, endbss
.text
begtext:
.data
begdata:
.bss
begbss:
.text

entry start
start:

! ok, the read went well so we get current cursor position and save it for
! posterity.

! 0x90000-0x901ff 原来是搬迁后的 bootsect 区域。进入 setup 后，这块
! 内存被重新用作启动参数表：后续 init/main.c 会按固定偏移读取这些值。
! 因此下面的 BIOS 查询不是普通日志，而是在保护模式前保存唯一可得的
! 机器配置快照。
	mov	ax,#INITSEG	! this is done in bootsect already, but...
	mov	ds,ax
	mov	ah,#0x03	! read cursor pos
	xor	bh,bh
	int	0x10		! save it in known place, con_init fetches
	mov	[0],dx		! it from 0x90000.

! Get memory size (extended mem, kB)

	mov	ah,#0x88
	int	0x15
	mov	[2],ax

! Get video-card data:

	mov	ah,#0x0f
	int	0x10
	mov	[4],bx		! bh = display page
	mov	[6],ax		! al = video mode, ah = window width

! check for EGA/VGA and some config parameters

	mov	ah,#0x12
	mov	bl,#0x10
	int	0x10
	mov	[8],ax
	mov	[10],bx
	mov	[12],cx

! Get hd0 data

! 硬盘参数表由 BIOS 放在中断向量表指向的位置。setup 把 hd0/hd1 的
! 16 字节参数复制到 0x90080/0x90090，避免进入保护模式后无法再依赖
! BIOS 数据结构和实模式中断。
	mov	ax,#0x0000
	mov	ds,ax
	lds	si,[4*0x41]
	mov	ax,#INITSEG
	mov	es,ax
	mov	di,#0x0080
	mov	cx,#0x10
	rep
	movsb

! Get hd1 data

	mov	ax,#0x0000
	mov	ds,ax
	lds	si,[4*0x46]
	mov	ax,#INITSEG
	mov	es,ax
	mov	di,#0x0090
	mov	cx,#0x10
	rep
	movsb

! Check that there IS a hd1 :-)

	mov	ax,#0x01500
	mov	dl,#0x81
	int	0x13
	jc	no_disk1
	cmp	ah,#3
	je	is_disk1
no_disk1:
	mov	ax,#INITSEG
	mov	es,ax
	mov	di,#0x0090
	mov	cx,#0x10
	mov	ax,#0x00
	rep
	stosb
is_disk1:

! now we want to move to protected mode ...

! 从这里开始准备离开 BIOS 世界。关中断是必须的：IDT/PIC/段寄存器即将
! 被重建，若此时响应硬件中断，CPU 会按旧向量或半初始化状态跳转。
	cli			! no interrupts allowed !

! first we move the system to it's rightful place

! bootsect 为了读盘方便先把 system 放到 0x10000。现在 setup 把它按
! 64KB 块向低地址搬移到 0x00000 开始的位置。head.s 的入口和页目录
! 都假定 system 已经处在这个最终物理布局中。
	mov	ax,#0x0000
	cld			! 'direction'=0, movs moves forward
do_move:
	mov	es,ax		! destination segment
	add	ax,#0x1000
	cmp	ax,#0x9000
	jz	end_move
	mov	ds,ax		! source segment
	sub	di,di
	sub	si,si
	mov 	cx,#0x8000
	rep
	movsw
	jmp	do_move

! then we load the segment descriptors

end_move:
! 临时 IDT 置为空，临时 GDT 提供从 0 开始、覆盖 8MB 的代码段和数据段。
! 这一步不是最终内核描述符表，只是为了让远跳转进入保护模式后有合法的
! CS/DS 选择子可用；head.s 随后会重新装载自己的 GDT/IDT。
	mov	ax,#SETUPSEG	! right, forgot this at first. didn't work :-)
	mov	ds,ax
	lidt	idt_48		! load idt with 0,0
	lgdt	gdt_48		! load gdt with whatever appropriate

! that was painless, now we enable A20

! A20 地址线必须打开，否则访问 1MB 以上地址会回绕到低端内存。system
! 和后续分页都会触及 1MB 以上区域；通过 8042 键盘控制器打开 A20 是
! 早期 PC 兼容机上的常见做法。
	call	empty_8042
	mov	al,#0xD1		! command write
	out	#0x64,al
	call	empty_8042
	mov	al,#0xDF		! A20 on
	out	#0x60,al
	call	empty_8042

! well, that went ok, I hope. Now we have to reprogram the interrupts :-(
! we put them right after the intel-reserved hardware interrupts, at
! int 0x20-0x2F. There they won't mess up anything. Sadly IBM really
! messed this up with the original PC, and they haven't been able to
! rectify it afterwards. Thus the bios puts interrupts at 0x08-0x0f,
! which is used for the internal hardware interrupts as well. We just
! have to reprogram the 8259's, and it isn't fun.

! 保护模式下 0x00-0x1f 是 CPU 异常向量。原 PC BIOS 把硬件 IRQ 放在
! 0x08-0x0f，会和异常冲突，所以这里把主/从 8259A 重映射到 0x20-0x2f。
! 最后屏蔽所有 IRQ，等内核完成正式 IDT 和驱动初始化后再按需打开。
	mov	al,#0x11		! initialization sequence
	out	#0x20,al		! send it to 8259A-1
	.word	0x00eb,0x00eb		! jmp $+2, jmp $+2
	out	#0xA0,al		! and to 8259A-2
	.word	0x00eb,0x00eb
	mov	al,#0x20		! start of hardware int's (0x20)
	out	#0x21,al
	.word	0x00eb,0x00eb
	mov	al,#0x28		! start of hardware int's 2 (0x28)
	out	#0xA1,al
	.word	0x00eb,0x00eb
	mov	al,#0x04		! 8259-1 is master
	out	#0x21,al
	.word	0x00eb,0x00eb
	mov	al,#0x02		! 8259-2 is slave
	out	#0xA1,al
	.word	0x00eb,0x00eb
	mov	al,#0x01		! 8086 mode for both
	out	#0x21,al
	.word	0x00eb,0x00eb
	out	#0xA1,al
	.word	0x00eb,0x00eb
	mov	al,#0xFF		! mask off all interrupts for now
	out	#0x21,al
	.word	0x00eb,0x00eb
	out	#0xA1,al

! well, that certainly wasn't fun :-(. Hopefully it works, and we don't
! need no steenking BIOS anyway (except for the initial loading :-).
! The BIOS-routine wants lots of unnecessary data, and it's less
! "interesting" anyway. This is how REAL programmers do it.
!
! Well, now's the time to actually move into protected mode. To make
! things as simple as possible, we do no register set-up or anything,
! we let the gnu-compiled 32-bit programs do that. We just jump to
! absolute address 0x00000, in 32-bit protected mode.

! lmsw 设置 CR0 的 PE 位后，CPU 进入保护模式；紧接着的远跳转用选择子
! 8 装入 CS，并清空预取队列。offset 0 对应刚被搬到物理地址 0 的
! system 入口，也就是 boot/head.s 的 startup_32。
	mov	ax,#0x0001	! protected mode (PE) bit
	lmsw	ax		! This is it!
	jmpi	0,8		! jmp offset 0 of segment 8 (cs)

! This routine checks that the keyboard command queue is empty
! No timeout is used - if this hangs there is something wrong with
! the machine, and we probably couldn't proceed anyway.
empty_8042:
! 等待 8042 输入缓冲为空后再发送命令/数据，避免 A20 控制命令被丢弃。
! 这里没有超时逻辑，因为启动阶段若基础控制器无响应，继续执行也没有意义。
	.word	0x00eb,0x00eb
	in	al,#0x64	! 8042 status port
	test	al,#2		! is input buffer full?
	jnz	empty_8042	! yes - loop
	ret

gdt:
! 这个 GDT 只服务于模式切换瞬间：空描述符、代码段、数据段。两段都从
! base 0 开始，limit 约 8MB，使刚进入保护模式的 head.s 可以继续按
! 线性地址等于物理地址的方式运行，直到它建立新的描述符表和分页。
	.word	0,0,0,0		! dummy

	.word	0x07FF		! 8Mb - limit=2047 (2048*4096=8Mb)
	.word	0x0000		! base address=0
	.word	0x9A00		! code read/exec
	.word	0x00C0		! granularity=4096, 386

	.word	0x07FF		! 8Mb - limit=2047 (2048*4096=8Mb)
	.word	0x0000		! base address=0
	.word	0x9200		! data read/write
	.word	0x00C0		! granularity=4096, 386

idt_48:
	.word	0			! idt limit=0
	.word	0,0			! idt base=0L

gdt_48:
	.word	0x800		! gdt limit=2048, 256 GDT entries
	.word	512+gdt,0x9	! gdt base = 0X9xxxx
	
.text
endtext:
.data
enddata:
.bss
endbss:

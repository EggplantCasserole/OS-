
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
    80000000:	0000a117          	auipc	sp,0xa
    80000004:	83010113          	addi	sp,sp,-2000 # 80009830 <stack0>
    80000008:	6505                	lui	a0,0x1
    8000000a:	f14025f3          	csrr	a1,mhartid
    8000000e:	0585                	addi	a1,a1,1
    80000010:	02b50533          	mul	a0,a0,a1
    80000014:	912a                	add	sp,sp,a0
    80000016:	070000ef          	jal	ra,80000086 <start>

000000008000001a <spin>:
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
// which arrive at timervec in kernelvec.S,
// which turns them into software interrupts for
// devintr() in trap.c.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	addi	s0,sp,16
// which hart (core) is this?
static inline uint64
r_mhartid()
{
  uint64 x;
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    80000022:	f14027f3          	csrr	a5,mhartid
  // each CPU has a separate source of timer interrupts.
  int id = r_mhartid();

  // ask the CLINT for a timer interrupt.
  int interval = 1000000; // cycles; about 1/10th second in qemu.
  *(uint64*)CLINT_MTIMECMP(id) = *(uint64*)CLINT_MTIME + interval;
    80000026:	0037969b          	slliw	a3,a5,0x3
    8000002a:	02004737          	lui	a4,0x2004
    8000002e:	96ba                	add	a3,a3,a4
    80000030:	0200c737          	lui	a4,0x200c
    80000034:	ff873603          	ld	a2,-8(a4) # 200bff8 <_entry-0x7dff4008>
    80000038:	000f4737          	lui	a4,0xf4
    8000003c:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000040:	963a                	add	a2,a2,a4
    80000042:	e290                	sd	a2,0(a3)

  // prepare information in scratch[] for timervec.
  // scratch[0..3] : space for timervec to save registers.
  // scratch[4] : address of CLINT MTIMECMP register.
  // scratch[5] : desired interval (in cycles) between timer interrupts.
  uint64 *scratch = &mscratch0[32 * id];
    80000044:	0057979b          	slliw	a5,a5,0x5
    80000048:	078e                	slli	a5,a5,0x3
    8000004a:	00009617          	auipc	a2,0x9
    8000004e:	fe660613          	addi	a2,a2,-26 # 80009030 <mscratch0>
    80000052:	97b2                	add	a5,a5,a2
  scratch[4] = CLINT_MTIMECMP(id);
    80000054:	f394                	sd	a3,32(a5)
  scratch[5] = interval;
    80000056:	f798                	sd	a4,40(a5)
}

static inline void 
w_mscratch(uint64 x)
{
  asm volatile("csrw mscratch, %0" : : "r" (x));
    80000058:	34079073          	csrw	mscratch,a5
  asm volatile("csrw mtvec, %0" : : "r" (x));
    8000005c:	00006797          	auipc	a5,0x6
    80000060:	ea478793          	addi	a5,a5,-348 # 80005f00 <timervec>
    80000064:	30579073          	csrw	mtvec,a5
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000068:	300027f3          	csrr	a5,mstatus

  // set the machine-mode trap handler.
  w_mtvec((uint64)timervec);

  // enable machine-mode interrupts.
  w_mstatus(r_mstatus() | MSTATUS_MIE);
    8000006c:	0087e793          	ori	a5,a5,8
  asm volatile("csrw mstatus, %0" : : "r" (x));
    80000070:	30079073          	csrw	mstatus,a5
  asm volatile("csrr %0, mie" : "=r" (x) );
    80000074:	304027f3          	csrr	a5,mie

  // enable machine-mode timer interrupts.
  w_mie(r_mie() | MIE_MTIE);
    80000078:	0807e793          	ori	a5,a5,128
  asm volatile("csrw mie, %0" : : "r" (x));
    8000007c:	30479073          	csrw	mie,a5
}
    80000080:	6422                	ld	s0,8(sp)
    80000082:	0141                	addi	sp,sp,16
    80000084:	8082                	ret

0000000080000086 <start>:
{
    80000086:	1141                	addi	sp,sp,-16
    80000088:	e406                	sd	ra,8(sp)
    8000008a:	e022                	sd	s0,0(sp)
    8000008c:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    8000008e:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80000092:	7779                	lui	a4,0xffffe
    80000094:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffd77df>
    80000098:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    8000009a:	6705                	lui	a4,0x1
    8000009c:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    800000a0:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    800000a2:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    800000a6:	00001797          	auipc	a5,0x1
    800000aa:	e1878793          	addi	a5,a5,-488 # 80000ebe <main>
    800000ae:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    800000b2:	4781                	li	a5,0
    800000b4:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    800000b8:	67c1                	lui	a5,0x10
    800000ba:	17fd                	addi	a5,a5,-1
    800000bc:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    800000c0:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    800000c4:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE | SIE_SSIE);
    800000c8:	2227e793          	ori	a5,a5,546
  asm volatile("csrw sie, %0" : : "r" (x));
    800000cc:	10479073          	csrw	sie,a5
  timerinit();
    800000d0:	00000097          	auipc	ra,0x0
    800000d4:	f4c080e7          	jalr	-180(ra) # 8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000d8:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000dc:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000de:	823e                	mv	tp,a5
  asm volatile("mret");
    800000e0:	30200073          	mret
}
    800000e4:	60a2                	ld	ra,8(sp)
    800000e6:	6402                	ld	s0,0(sp)
    800000e8:	0141                	addi	sp,sp,16
    800000ea:	8082                	ret

00000000800000ec <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000ec:	715d                	addi	sp,sp,-80
    800000ee:	e486                	sd	ra,72(sp)
    800000f0:	e0a2                	sd	s0,64(sp)
    800000f2:	fc26                	sd	s1,56(sp)
    800000f4:	f84a                	sd	s2,48(sp)
    800000f6:	f44e                	sd	s3,40(sp)
    800000f8:	f052                	sd	s4,32(sp)
    800000fa:	ec56                	sd	s5,24(sp)
    800000fc:	0880                	addi	s0,sp,80
    800000fe:	8a2a                	mv	s4,a0
    80000100:	84ae                	mv	s1,a1
    80000102:	89b2                	mv	s3,a2
  int i;

  acquire(&cons.lock);
    80000104:	00011517          	auipc	a0,0x11
    80000108:	72c50513          	addi	a0,a0,1836 # 80011830 <cons>
    8000010c:	00001097          	auipc	ra,0x1
    80000110:	b04080e7          	jalr	-1276(ra) # 80000c10 <acquire>
  for(i = 0; i < n; i++){
    80000114:	05305b63          	blez	s3,8000016a <consolewrite+0x7e>
    80000118:	4901                	li	s2,0
    char c;
    if(either_copyin(&c, user_src, src+i, 1) == -1)
    8000011a:	5afd                	li	s5,-1
    8000011c:	4685                	li	a3,1
    8000011e:	8626                	mv	a2,s1
    80000120:	85d2                	mv	a1,s4
    80000122:	fbf40513          	addi	a0,s0,-65
    80000126:	00002097          	auipc	ra,0x2
    8000012a:	1ea080e7          	jalr	490(ra) # 80002310 <either_copyin>
    8000012e:	01550c63          	beq	a0,s5,80000146 <consolewrite+0x5a>
      break;
    uartputc(c);
    80000132:	fbf44503          	lbu	a0,-65(s0)
    80000136:	00000097          	auipc	ra,0x0
    8000013a:	7aa080e7          	jalr	1962(ra) # 800008e0 <uartputc>
  for(i = 0; i < n; i++){
    8000013e:	2905                	addiw	s2,s2,1
    80000140:	0485                	addi	s1,s1,1
    80000142:	fd299de3          	bne	s3,s2,8000011c <consolewrite+0x30>
  }
  release(&cons.lock);
    80000146:	00011517          	auipc	a0,0x11
    8000014a:	6ea50513          	addi	a0,a0,1770 # 80011830 <cons>
    8000014e:	00001097          	auipc	ra,0x1
    80000152:	b76080e7          	jalr	-1162(ra) # 80000cc4 <release>

  return i;
}
    80000156:	854a                	mv	a0,s2
    80000158:	60a6                	ld	ra,72(sp)
    8000015a:	6406                	ld	s0,64(sp)
    8000015c:	74e2                	ld	s1,56(sp)
    8000015e:	7942                	ld	s2,48(sp)
    80000160:	79a2                	ld	s3,40(sp)
    80000162:	7a02                	ld	s4,32(sp)
    80000164:	6ae2                	ld	s5,24(sp)
    80000166:	6161                	addi	sp,sp,80
    80000168:	8082                	ret
  for(i = 0; i < n; i++){
    8000016a:	4901                	li	s2,0
    8000016c:	bfe9                	j	80000146 <consolewrite+0x5a>

000000008000016e <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    8000016e:	7119                	addi	sp,sp,-128
    80000170:	fc86                	sd	ra,120(sp)
    80000172:	f8a2                	sd	s0,112(sp)
    80000174:	f4a6                	sd	s1,104(sp)
    80000176:	f0ca                	sd	s2,96(sp)
    80000178:	ecce                	sd	s3,88(sp)
    8000017a:	e8d2                	sd	s4,80(sp)
    8000017c:	e4d6                	sd	s5,72(sp)
    8000017e:	e0da                	sd	s6,64(sp)
    80000180:	fc5e                	sd	s7,56(sp)
    80000182:	f862                	sd	s8,48(sp)
    80000184:	f466                	sd	s9,40(sp)
    80000186:	f06a                	sd	s10,32(sp)
    80000188:	ec6e                	sd	s11,24(sp)
    8000018a:	0100                	addi	s0,sp,128
    8000018c:	8b2a                	mv	s6,a0
    8000018e:	8aae                	mv	s5,a1
    80000190:	8a32                	mv	s4,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000192:	00060b9b          	sext.w	s7,a2
  acquire(&cons.lock);
    80000196:	00011517          	auipc	a0,0x11
    8000019a:	69a50513          	addi	a0,a0,1690 # 80011830 <cons>
    8000019e:	00001097          	auipc	ra,0x1
    800001a2:	a72080e7          	jalr	-1422(ra) # 80000c10 <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    800001a6:	00011497          	auipc	s1,0x11
    800001aa:	68a48493          	addi	s1,s1,1674 # 80011830 <cons>
      if(myproc()->killed){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001ae:	89a6                	mv	s3,s1
    800001b0:	00011917          	auipc	s2,0x11
    800001b4:	71890913          	addi	s2,s2,1816 # 800118c8 <cons+0x98>
    }

    c = cons.buf[cons.r++ % INPUT_BUF];

    if(c == C('D')){  // end-of-file
    800001b8:	4c91                	li	s9,4
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    800001ba:	5d7d                	li	s10,-1
      break;

    dst++;
    --n;

    if(c == '\n'){
    800001bc:	4da9                	li	s11,10
  while(n > 0){
    800001be:	07405863          	blez	s4,8000022e <consoleread+0xc0>
    while(cons.r == cons.w){
    800001c2:	0984a783          	lw	a5,152(s1)
    800001c6:	09c4a703          	lw	a4,156(s1)
    800001ca:	02f71463          	bne	a4,a5,800001f2 <consoleread+0x84>
      if(myproc()->killed){
    800001ce:	00002097          	auipc	ra,0x2
    800001d2:	9cc080e7          	jalr	-1588(ra) # 80001b9a <myproc>
    800001d6:	591c                	lw	a5,48(a0)
    800001d8:	e7b5                	bnez	a5,80000244 <consoleread+0xd6>
      sleep(&cons.r, &cons.lock);
    800001da:	85ce                	mv	a1,s3
    800001dc:	854a                	mv	a0,s2
    800001de:	00002097          	auipc	ra,0x2
    800001e2:	f82080e7          	jalr	-126(ra) # 80002160 <sleep>
    while(cons.r == cons.w){
    800001e6:	0984a783          	lw	a5,152(s1)
    800001ea:	09c4a703          	lw	a4,156(s1)
    800001ee:	fef700e3          	beq	a4,a5,800001ce <consoleread+0x60>
    c = cons.buf[cons.r++ % INPUT_BUF];
    800001f2:	0017871b          	addiw	a4,a5,1
    800001f6:	08e4ac23          	sw	a4,152(s1)
    800001fa:	07f7f713          	andi	a4,a5,127
    800001fe:	9726                	add	a4,a4,s1
    80000200:	01874703          	lbu	a4,24(a4)
    80000204:	00070c1b          	sext.w	s8,a4
    if(c == C('D')){  // end-of-file
    80000208:	079c0663          	beq	s8,s9,80000274 <consoleread+0x106>
    cbuf = c;
    8000020c:	f8e407a3          	sb	a4,-113(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000210:	4685                	li	a3,1
    80000212:	f8f40613          	addi	a2,s0,-113
    80000216:	85d6                	mv	a1,s5
    80000218:	855a                	mv	a0,s6
    8000021a:	00002097          	auipc	ra,0x2
    8000021e:	0a0080e7          	jalr	160(ra) # 800022ba <either_copyout>
    80000222:	01a50663          	beq	a0,s10,8000022e <consoleread+0xc0>
    dst++;
    80000226:	0a85                	addi	s5,s5,1
    --n;
    80000228:	3a7d                	addiw	s4,s4,-1
    if(c == '\n'){
    8000022a:	f9bc1ae3          	bne	s8,s11,800001be <consoleread+0x50>
      // a whole line has arrived, return to
      // the user-level read().
      break;
    }
  }
  release(&cons.lock);
    8000022e:	00011517          	auipc	a0,0x11
    80000232:	60250513          	addi	a0,a0,1538 # 80011830 <cons>
    80000236:	00001097          	auipc	ra,0x1
    8000023a:	a8e080e7          	jalr	-1394(ra) # 80000cc4 <release>

  return target - n;
    8000023e:	414b853b          	subw	a0,s7,s4
    80000242:	a811                	j	80000256 <consoleread+0xe8>
        release(&cons.lock);
    80000244:	00011517          	auipc	a0,0x11
    80000248:	5ec50513          	addi	a0,a0,1516 # 80011830 <cons>
    8000024c:	00001097          	auipc	ra,0x1
    80000250:	a78080e7          	jalr	-1416(ra) # 80000cc4 <release>
        return -1;
    80000254:	557d                	li	a0,-1
}
    80000256:	70e6                	ld	ra,120(sp)
    80000258:	7446                	ld	s0,112(sp)
    8000025a:	74a6                	ld	s1,104(sp)
    8000025c:	7906                	ld	s2,96(sp)
    8000025e:	69e6                	ld	s3,88(sp)
    80000260:	6a46                	ld	s4,80(sp)
    80000262:	6aa6                	ld	s5,72(sp)
    80000264:	6b06                	ld	s6,64(sp)
    80000266:	7be2                	ld	s7,56(sp)
    80000268:	7c42                	ld	s8,48(sp)
    8000026a:	7ca2                	ld	s9,40(sp)
    8000026c:	7d02                	ld	s10,32(sp)
    8000026e:	6de2                	ld	s11,24(sp)
    80000270:	6109                	addi	sp,sp,128
    80000272:	8082                	ret
      if(n < target){
    80000274:	000a071b          	sext.w	a4,s4
    80000278:	fb777be3          	bgeu	a4,s7,8000022e <consoleread+0xc0>
        cons.r--;
    8000027c:	00011717          	auipc	a4,0x11
    80000280:	64f72623          	sw	a5,1612(a4) # 800118c8 <cons+0x98>
    80000284:	b76d                	j	8000022e <consoleread+0xc0>

0000000080000286 <consputc>:
{
    80000286:	1141                	addi	sp,sp,-16
    80000288:	e406                	sd	ra,8(sp)
    8000028a:	e022                	sd	s0,0(sp)
    8000028c:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    8000028e:	10000793          	li	a5,256
    80000292:	00f50a63          	beq	a0,a5,800002a6 <consputc+0x20>
    uartputc_sync(c);
    80000296:	00000097          	auipc	ra,0x0
    8000029a:	564080e7          	jalr	1380(ra) # 800007fa <uartputc_sync>
}
    8000029e:	60a2                	ld	ra,8(sp)
    800002a0:	6402                	ld	s0,0(sp)
    800002a2:	0141                	addi	sp,sp,16
    800002a4:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    800002a6:	4521                	li	a0,8
    800002a8:	00000097          	auipc	ra,0x0
    800002ac:	552080e7          	jalr	1362(ra) # 800007fa <uartputc_sync>
    800002b0:	02000513          	li	a0,32
    800002b4:	00000097          	auipc	ra,0x0
    800002b8:	546080e7          	jalr	1350(ra) # 800007fa <uartputc_sync>
    800002bc:	4521                	li	a0,8
    800002be:	00000097          	auipc	ra,0x0
    800002c2:	53c080e7          	jalr	1340(ra) # 800007fa <uartputc_sync>
    800002c6:	bfe1                	j	8000029e <consputc+0x18>

00000000800002c8 <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002c8:	1101                	addi	sp,sp,-32
    800002ca:	ec06                	sd	ra,24(sp)
    800002cc:	e822                	sd	s0,16(sp)
    800002ce:	e426                	sd	s1,8(sp)
    800002d0:	e04a                	sd	s2,0(sp)
    800002d2:	1000                	addi	s0,sp,32
    800002d4:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002d6:	00011517          	auipc	a0,0x11
    800002da:	55a50513          	addi	a0,a0,1370 # 80011830 <cons>
    800002de:	00001097          	auipc	ra,0x1
    800002e2:	932080e7          	jalr	-1742(ra) # 80000c10 <acquire>

  switch(c){
    800002e6:	47d5                	li	a5,21
    800002e8:	0af48663          	beq	s1,a5,80000394 <consoleintr+0xcc>
    800002ec:	0297ca63          	blt	a5,s1,80000320 <consoleintr+0x58>
    800002f0:	47a1                	li	a5,8
    800002f2:	0ef48763          	beq	s1,a5,800003e0 <consoleintr+0x118>
    800002f6:	47c1                	li	a5,16
    800002f8:	10f49a63          	bne	s1,a5,8000040c <consoleintr+0x144>
  case C('P'):  // Print process list.
    procdump();
    800002fc:	00002097          	auipc	ra,0x2
    80000300:	06a080e7          	jalr	106(ra) # 80002366 <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    80000304:	00011517          	auipc	a0,0x11
    80000308:	52c50513          	addi	a0,a0,1324 # 80011830 <cons>
    8000030c:	00001097          	auipc	ra,0x1
    80000310:	9b8080e7          	jalr	-1608(ra) # 80000cc4 <release>
}
    80000314:	60e2                	ld	ra,24(sp)
    80000316:	6442                	ld	s0,16(sp)
    80000318:	64a2                	ld	s1,8(sp)
    8000031a:	6902                	ld	s2,0(sp)
    8000031c:	6105                	addi	sp,sp,32
    8000031e:	8082                	ret
  switch(c){
    80000320:	07f00793          	li	a5,127
    80000324:	0af48e63          	beq	s1,a5,800003e0 <consoleintr+0x118>
    if(c != 0 && cons.e-cons.r < INPUT_BUF){
    80000328:	00011717          	auipc	a4,0x11
    8000032c:	50870713          	addi	a4,a4,1288 # 80011830 <cons>
    80000330:	0a072783          	lw	a5,160(a4)
    80000334:	09872703          	lw	a4,152(a4)
    80000338:	9f99                	subw	a5,a5,a4
    8000033a:	07f00713          	li	a4,127
    8000033e:	fcf763e3          	bltu	a4,a5,80000304 <consoleintr+0x3c>
      c = (c == '\r') ? '\n' : c;
    80000342:	47b5                	li	a5,13
    80000344:	0cf48763          	beq	s1,a5,80000412 <consoleintr+0x14a>
      consputc(c);
    80000348:	8526                	mv	a0,s1
    8000034a:	00000097          	auipc	ra,0x0
    8000034e:	f3c080e7          	jalr	-196(ra) # 80000286 <consputc>
      cons.buf[cons.e++ % INPUT_BUF] = c;
    80000352:	00011797          	auipc	a5,0x11
    80000356:	4de78793          	addi	a5,a5,1246 # 80011830 <cons>
    8000035a:	0a07a703          	lw	a4,160(a5)
    8000035e:	0017069b          	addiw	a3,a4,1
    80000362:	0006861b          	sext.w	a2,a3
    80000366:	0ad7a023          	sw	a3,160(a5)
    8000036a:	07f77713          	andi	a4,a4,127
    8000036e:	97ba                	add	a5,a5,a4
    80000370:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e == cons.r+INPUT_BUF){
    80000374:	47a9                	li	a5,10
    80000376:	0cf48563          	beq	s1,a5,80000440 <consoleintr+0x178>
    8000037a:	4791                	li	a5,4
    8000037c:	0cf48263          	beq	s1,a5,80000440 <consoleintr+0x178>
    80000380:	00011797          	auipc	a5,0x11
    80000384:	5487a783          	lw	a5,1352(a5) # 800118c8 <cons+0x98>
    80000388:	0807879b          	addiw	a5,a5,128
    8000038c:	f6f61ce3          	bne	a2,a5,80000304 <consoleintr+0x3c>
      cons.buf[cons.e++ % INPUT_BUF] = c;
    80000390:	863e                	mv	a2,a5
    80000392:	a07d                	j	80000440 <consoleintr+0x178>
    while(cons.e != cons.w &&
    80000394:	00011717          	auipc	a4,0x11
    80000398:	49c70713          	addi	a4,a4,1180 # 80011830 <cons>
    8000039c:	0a072783          	lw	a5,160(a4)
    800003a0:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF] != '\n'){
    800003a4:	00011497          	auipc	s1,0x11
    800003a8:	48c48493          	addi	s1,s1,1164 # 80011830 <cons>
    while(cons.e != cons.w &&
    800003ac:	4929                	li	s2,10
    800003ae:	f4f70be3          	beq	a4,a5,80000304 <consoleintr+0x3c>
          cons.buf[(cons.e-1) % INPUT_BUF] != '\n'){
    800003b2:	37fd                	addiw	a5,a5,-1
    800003b4:	07f7f713          	andi	a4,a5,127
    800003b8:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    800003ba:	01874703          	lbu	a4,24(a4)
    800003be:	f52703e3          	beq	a4,s2,80000304 <consoleintr+0x3c>
      cons.e--;
    800003c2:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    800003c6:	10000513          	li	a0,256
    800003ca:	00000097          	auipc	ra,0x0
    800003ce:	ebc080e7          	jalr	-324(ra) # 80000286 <consputc>
    while(cons.e != cons.w &&
    800003d2:	0a04a783          	lw	a5,160(s1)
    800003d6:	09c4a703          	lw	a4,156(s1)
    800003da:	fcf71ce3          	bne	a4,a5,800003b2 <consoleintr+0xea>
    800003de:	b71d                	j	80000304 <consoleintr+0x3c>
    if(cons.e != cons.w){
    800003e0:	00011717          	auipc	a4,0x11
    800003e4:	45070713          	addi	a4,a4,1104 # 80011830 <cons>
    800003e8:	0a072783          	lw	a5,160(a4)
    800003ec:	09c72703          	lw	a4,156(a4)
    800003f0:	f0f70ae3          	beq	a4,a5,80000304 <consoleintr+0x3c>
      cons.e--;
    800003f4:	37fd                	addiw	a5,a5,-1
    800003f6:	00011717          	auipc	a4,0x11
    800003fa:	4cf72d23          	sw	a5,1242(a4) # 800118d0 <cons+0xa0>
      consputc(BACKSPACE);
    800003fe:	10000513          	li	a0,256
    80000402:	00000097          	auipc	ra,0x0
    80000406:	e84080e7          	jalr	-380(ra) # 80000286 <consputc>
    8000040a:	bded                	j	80000304 <consoleintr+0x3c>
    if(c != 0 && cons.e-cons.r < INPUT_BUF){
    8000040c:	ee048ce3          	beqz	s1,80000304 <consoleintr+0x3c>
    80000410:	bf21                	j	80000328 <consoleintr+0x60>
      consputc(c);
    80000412:	4529                	li	a0,10
    80000414:	00000097          	auipc	ra,0x0
    80000418:	e72080e7          	jalr	-398(ra) # 80000286 <consputc>
      cons.buf[cons.e++ % INPUT_BUF] = c;
    8000041c:	00011797          	auipc	a5,0x11
    80000420:	41478793          	addi	a5,a5,1044 # 80011830 <cons>
    80000424:	0a07a703          	lw	a4,160(a5)
    80000428:	0017069b          	addiw	a3,a4,1
    8000042c:	0006861b          	sext.w	a2,a3
    80000430:	0ad7a023          	sw	a3,160(a5)
    80000434:	07f77713          	andi	a4,a4,127
    80000438:	97ba                	add	a5,a5,a4
    8000043a:	4729                	li	a4,10
    8000043c:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    80000440:	00011797          	auipc	a5,0x11
    80000444:	48c7a623          	sw	a2,1164(a5) # 800118cc <cons+0x9c>
        wakeup(&cons.r);
    80000448:	00011517          	auipc	a0,0x11
    8000044c:	48050513          	addi	a0,a0,1152 # 800118c8 <cons+0x98>
    80000450:	00002097          	auipc	ra,0x2
    80000454:	d8e080e7          	jalr	-626(ra) # 800021de <wakeup>
    80000458:	b575                	j	80000304 <consoleintr+0x3c>

000000008000045a <consoleinit>:

void
consoleinit(void)
{
    8000045a:	1141                	addi	sp,sp,-16
    8000045c:	e406                	sd	ra,8(sp)
    8000045e:	e022                	sd	s0,0(sp)
    80000460:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    80000462:	00008597          	auipc	a1,0x8
    80000466:	bae58593          	addi	a1,a1,-1106 # 80008010 <etext+0x10>
    8000046a:	00011517          	auipc	a0,0x11
    8000046e:	3c650513          	addi	a0,a0,966 # 80011830 <cons>
    80000472:	00000097          	auipc	ra,0x0
    80000476:	70e080e7          	jalr	1806(ra) # 80000b80 <initlock>

  uartinit();
    8000047a:	00000097          	auipc	ra,0x0
    8000047e:	330080e7          	jalr	816(ra) # 800007aa <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000482:	00021797          	auipc	a5,0x21
    80000486:	72e78793          	addi	a5,a5,1838 # 80021bb0 <devsw>
    8000048a:	00000717          	auipc	a4,0x0
    8000048e:	ce470713          	addi	a4,a4,-796 # 8000016e <consoleread>
    80000492:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000494:	00000717          	auipc	a4,0x0
    80000498:	c5870713          	addi	a4,a4,-936 # 800000ec <consolewrite>
    8000049c:	ef98                	sd	a4,24(a5)
}
    8000049e:	60a2                	ld	ra,8(sp)
    800004a0:	6402                	ld	s0,0(sp)
    800004a2:	0141                	addi	sp,sp,16
    800004a4:	8082                	ret

00000000800004a6 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(int xx, int base, int sign)
{
    800004a6:	7179                	addi	sp,sp,-48
    800004a8:	f406                	sd	ra,40(sp)
    800004aa:	f022                	sd	s0,32(sp)
    800004ac:	ec26                	sd	s1,24(sp)
    800004ae:	e84a                	sd	s2,16(sp)
    800004b0:	1800                	addi	s0,sp,48
  char buf[16];
  int i;
  uint x;

  if(sign && (sign = xx < 0))
    800004b2:	c219                	beqz	a2,800004b8 <printint+0x12>
    800004b4:	08054663          	bltz	a0,80000540 <printint+0x9a>
    x = -xx;
  else
    x = xx;
    800004b8:	2501                	sext.w	a0,a0
    800004ba:	4881                	li	a7,0
    800004bc:	fd040693          	addi	a3,s0,-48

  i = 0;
    800004c0:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    800004c2:	2581                	sext.w	a1,a1
    800004c4:	00008617          	auipc	a2,0x8
    800004c8:	b7c60613          	addi	a2,a2,-1156 # 80008040 <digits>
    800004cc:	883a                	mv	a6,a4
    800004ce:	2705                	addiw	a4,a4,1
    800004d0:	02b577bb          	remuw	a5,a0,a1
    800004d4:	1782                	slli	a5,a5,0x20
    800004d6:	9381                	srli	a5,a5,0x20
    800004d8:	97b2                	add	a5,a5,a2
    800004da:	0007c783          	lbu	a5,0(a5)
    800004de:	00f68023          	sb	a5,0(a3)
  } while((x /= base) != 0);
    800004e2:	0005079b          	sext.w	a5,a0
    800004e6:	02b5553b          	divuw	a0,a0,a1
    800004ea:	0685                	addi	a3,a3,1
    800004ec:	feb7f0e3          	bgeu	a5,a1,800004cc <printint+0x26>

  if(sign)
    800004f0:	00088b63          	beqz	a7,80000506 <printint+0x60>
    buf[i++] = '-';
    800004f4:	fe040793          	addi	a5,s0,-32
    800004f8:	973e                	add	a4,a4,a5
    800004fa:	02d00793          	li	a5,45
    800004fe:	fef70823          	sb	a5,-16(a4)
    80000502:	0028071b          	addiw	a4,a6,2

  while(--i >= 0)
    80000506:	02e05763          	blez	a4,80000534 <printint+0x8e>
    8000050a:	fd040793          	addi	a5,s0,-48
    8000050e:	00e784b3          	add	s1,a5,a4
    80000512:	fff78913          	addi	s2,a5,-1
    80000516:	993a                	add	s2,s2,a4
    80000518:	377d                	addiw	a4,a4,-1
    8000051a:	1702                	slli	a4,a4,0x20
    8000051c:	9301                	srli	a4,a4,0x20
    8000051e:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    80000522:	fff4c503          	lbu	a0,-1(s1)
    80000526:	00000097          	auipc	ra,0x0
    8000052a:	d60080e7          	jalr	-672(ra) # 80000286 <consputc>
  while(--i >= 0)
    8000052e:	14fd                	addi	s1,s1,-1
    80000530:	ff2499e3          	bne	s1,s2,80000522 <printint+0x7c>
}
    80000534:	70a2                	ld	ra,40(sp)
    80000536:	7402                	ld	s0,32(sp)
    80000538:	64e2                	ld	s1,24(sp)
    8000053a:	6942                	ld	s2,16(sp)
    8000053c:	6145                	addi	sp,sp,48
    8000053e:	8082                	ret
    x = -xx;
    80000540:	40a0053b          	negw	a0,a0
  if(sign && (sign = xx < 0))
    80000544:	4885                	li	a7,1
    x = -xx;
    80000546:	bf9d                	j	800004bc <printint+0x16>

0000000080000548 <panic>:
    release(&pr.lock);
}

void
panic(char *s)
{
    80000548:	1101                	addi	sp,sp,-32
    8000054a:	ec06                	sd	ra,24(sp)
    8000054c:	e822                	sd	s0,16(sp)
    8000054e:	e426                	sd	s1,8(sp)
    80000550:	1000                	addi	s0,sp,32
    80000552:	84aa                	mv	s1,a0
  pr.locking = 0;
    80000554:	00011797          	auipc	a5,0x11
    80000558:	3807ae23          	sw	zero,924(a5) # 800118f0 <pr+0x18>
  printf("panic: ");
    8000055c:	00008517          	auipc	a0,0x8
    80000560:	abc50513          	addi	a0,a0,-1348 # 80008018 <etext+0x18>
    80000564:	00000097          	auipc	ra,0x0
    80000568:	02e080e7          	jalr	46(ra) # 80000592 <printf>
  printf(s);
    8000056c:	8526                	mv	a0,s1
    8000056e:	00000097          	auipc	ra,0x0
    80000572:	024080e7          	jalr	36(ra) # 80000592 <printf>
  printf("\n");
    80000576:	00008517          	auipc	a0,0x8
    8000057a:	b5250513          	addi	a0,a0,-1198 # 800080c8 <digits+0x88>
    8000057e:	00000097          	auipc	ra,0x0
    80000582:	014080e7          	jalr	20(ra) # 80000592 <printf>
  panicked = 1; // freeze uart output from other CPUs
    80000586:	4785                	li	a5,1
    80000588:	00009717          	auipc	a4,0x9
    8000058c:	a6f72c23          	sw	a5,-1416(a4) # 80009000 <panicked>
  for(;;)
    80000590:	a001                	j	80000590 <panic+0x48>

0000000080000592 <printf>:
{
    80000592:	7131                	addi	sp,sp,-192
    80000594:	fc86                	sd	ra,120(sp)
    80000596:	f8a2                	sd	s0,112(sp)
    80000598:	f4a6                	sd	s1,104(sp)
    8000059a:	f0ca                	sd	s2,96(sp)
    8000059c:	ecce                	sd	s3,88(sp)
    8000059e:	e8d2                	sd	s4,80(sp)
    800005a0:	e4d6                	sd	s5,72(sp)
    800005a2:	e0da                	sd	s6,64(sp)
    800005a4:	fc5e                	sd	s7,56(sp)
    800005a6:	f862                	sd	s8,48(sp)
    800005a8:	f466                	sd	s9,40(sp)
    800005aa:	f06a                	sd	s10,32(sp)
    800005ac:	ec6e                	sd	s11,24(sp)
    800005ae:	0100                	addi	s0,sp,128
    800005b0:	8a2a                	mv	s4,a0
    800005b2:	e40c                	sd	a1,8(s0)
    800005b4:	e810                	sd	a2,16(s0)
    800005b6:	ec14                	sd	a3,24(s0)
    800005b8:	f018                	sd	a4,32(s0)
    800005ba:	f41c                	sd	a5,40(s0)
    800005bc:	03043823          	sd	a6,48(s0)
    800005c0:	03143c23          	sd	a7,56(s0)
  locking = pr.locking;
    800005c4:	00011d97          	auipc	s11,0x11
    800005c8:	32cdad83          	lw	s11,812(s11) # 800118f0 <pr+0x18>
  if(locking)
    800005cc:	020d9b63          	bnez	s11,80000602 <printf+0x70>
  if (fmt == 0)
    800005d0:	040a0263          	beqz	s4,80000614 <printf+0x82>
  va_start(ap, fmt);
    800005d4:	00840793          	addi	a5,s0,8
    800005d8:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    800005dc:	000a4503          	lbu	a0,0(s4)
    800005e0:	16050263          	beqz	a0,80000744 <printf+0x1b2>
    800005e4:	4481                	li	s1,0
    if(c != '%'){
    800005e6:	02500a93          	li	s5,37
    switch(c){
    800005ea:	07000b13          	li	s6,112
  consputc('x');
    800005ee:	4d41                	li	s10,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800005f0:	00008b97          	auipc	s7,0x8
    800005f4:	a50b8b93          	addi	s7,s7,-1456 # 80008040 <digits>
    switch(c){
    800005f8:	07300c93          	li	s9,115
    800005fc:	06400c13          	li	s8,100
    80000600:	a82d                	j	8000063a <printf+0xa8>
    acquire(&pr.lock);
    80000602:	00011517          	auipc	a0,0x11
    80000606:	2d650513          	addi	a0,a0,726 # 800118d8 <pr>
    8000060a:	00000097          	auipc	ra,0x0
    8000060e:	606080e7          	jalr	1542(ra) # 80000c10 <acquire>
    80000612:	bf7d                	j	800005d0 <printf+0x3e>
    panic("null fmt");
    80000614:	00008517          	auipc	a0,0x8
    80000618:	a1450513          	addi	a0,a0,-1516 # 80008028 <etext+0x28>
    8000061c:	00000097          	auipc	ra,0x0
    80000620:	f2c080e7          	jalr	-212(ra) # 80000548 <panic>
      consputc(c);
    80000624:	00000097          	auipc	ra,0x0
    80000628:	c62080e7          	jalr	-926(ra) # 80000286 <consputc>
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    8000062c:	2485                	addiw	s1,s1,1
    8000062e:	009a07b3          	add	a5,s4,s1
    80000632:	0007c503          	lbu	a0,0(a5)
    80000636:	10050763          	beqz	a0,80000744 <printf+0x1b2>
    if(c != '%'){
    8000063a:	ff5515e3          	bne	a0,s5,80000624 <printf+0x92>
    c = fmt[++i] & 0xff;
    8000063e:	2485                	addiw	s1,s1,1
    80000640:	009a07b3          	add	a5,s4,s1
    80000644:	0007c783          	lbu	a5,0(a5)
    80000648:	0007891b          	sext.w	s2,a5
    if(c == 0)
    8000064c:	cfe5                	beqz	a5,80000744 <printf+0x1b2>
    switch(c){
    8000064e:	05678a63          	beq	a5,s6,800006a2 <printf+0x110>
    80000652:	02fb7663          	bgeu	s6,a5,8000067e <printf+0xec>
    80000656:	09978963          	beq	a5,s9,800006e8 <printf+0x156>
    8000065a:	07800713          	li	a4,120
    8000065e:	0ce79863          	bne	a5,a4,8000072e <printf+0x19c>
      printint(va_arg(ap, int), 16, 1);
    80000662:	f8843783          	ld	a5,-120(s0)
    80000666:	00878713          	addi	a4,a5,8
    8000066a:	f8e43423          	sd	a4,-120(s0)
    8000066e:	4605                	li	a2,1
    80000670:	85ea                	mv	a1,s10
    80000672:	4388                	lw	a0,0(a5)
    80000674:	00000097          	auipc	ra,0x0
    80000678:	e32080e7          	jalr	-462(ra) # 800004a6 <printint>
      break;
    8000067c:	bf45                	j	8000062c <printf+0x9a>
    switch(c){
    8000067e:	0b578263          	beq	a5,s5,80000722 <printf+0x190>
    80000682:	0b879663          	bne	a5,s8,8000072e <printf+0x19c>
      printint(va_arg(ap, int), 10, 1);
    80000686:	f8843783          	ld	a5,-120(s0)
    8000068a:	00878713          	addi	a4,a5,8
    8000068e:	f8e43423          	sd	a4,-120(s0)
    80000692:	4605                	li	a2,1
    80000694:	45a9                	li	a1,10
    80000696:	4388                	lw	a0,0(a5)
    80000698:	00000097          	auipc	ra,0x0
    8000069c:	e0e080e7          	jalr	-498(ra) # 800004a6 <printint>
      break;
    800006a0:	b771                	j	8000062c <printf+0x9a>
      printptr(va_arg(ap, uint64));
    800006a2:	f8843783          	ld	a5,-120(s0)
    800006a6:	00878713          	addi	a4,a5,8
    800006aa:	f8e43423          	sd	a4,-120(s0)
    800006ae:	0007b983          	ld	s3,0(a5)
  consputc('0');
    800006b2:	03000513          	li	a0,48
    800006b6:	00000097          	auipc	ra,0x0
    800006ba:	bd0080e7          	jalr	-1072(ra) # 80000286 <consputc>
  consputc('x');
    800006be:	07800513          	li	a0,120
    800006c2:	00000097          	auipc	ra,0x0
    800006c6:	bc4080e7          	jalr	-1084(ra) # 80000286 <consputc>
    800006ca:	896a                	mv	s2,s10
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006cc:	03c9d793          	srli	a5,s3,0x3c
    800006d0:	97de                	add	a5,a5,s7
    800006d2:	0007c503          	lbu	a0,0(a5)
    800006d6:	00000097          	auipc	ra,0x0
    800006da:	bb0080e7          	jalr	-1104(ra) # 80000286 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    800006de:	0992                	slli	s3,s3,0x4
    800006e0:	397d                	addiw	s2,s2,-1
    800006e2:	fe0915e3          	bnez	s2,800006cc <printf+0x13a>
    800006e6:	b799                	j	8000062c <printf+0x9a>
      if((s = va_arg(ap, char*)) == 0)
    800006e8:	f8843783          	ld	a5,-120(s0)
    800006ec:	00878713          	addi	a4,a5,8
    800006f0:	f8e43423          	sd	a4,-120(s0)
    800006f4:	0007b903          	ld	s2,0(a5)
    800006f8:	00090e63          	beqz	s2,80000714 <printf+0x182>
      for(; *s; s++)
    800006fc:	00094503          	lbu	a0,0(s2)
    80000700:	d515                	beqz	a0,8000062c <printf+0x9a>
        consputc(*s);
    80000702:	00000097          	auipc	ra,0x0
    80000706:	b84080e7          	jalr	-1148(ra) # 80000286 <consputc>
      for(; *s; s++)
    8000070a:	0905                	addi	s2,s2,1
    8000070c:	00094503          	lbu	a0,0(s2)
    80000710:	f96d                	bnez	a0,80000702 <printf+0x170>
    80000712:	bf29                	j	8000062c <printf+0x9a>
        s = "(null)";
    80000714:	00008917          	auipc	s2,0x8
    80000718:	90c90913          	addi	s2,s2,-1780 # 80008020 <etext+0x20>
      for(; *s; s++)
    8000071c:	02800513          	li	a0,40
    80000720:	b7cd                	j	80000702 <printf+0x170>
      consputc('%');
    80000722:	8556                	mv	a0,s5
    80000724:	00000097          	auipc	ra,0x0
    80000728:	b62080e7          	jalr	-1182(ra) # 80000286 <consputc>
      break;
    8000072c:	b701                	j	8000062c <printf+0x9a>
      consputc('%');
    8000072e:	8556                	mv	a0,s5
    80000730:	00000097          	auipc	ra,0x0
    80000734:	b56080e7          	jalr	-1194(ra) # 80000286 <consputc>
      consputc(c);
    80000738:	854a                	mv	a0,s2
    8000073a:	00000097          	auipc	ra,0x0
    8000073e:	b4c080e7          	jalr	-1204(ra) # 80000286 <consputc>
      break;
    80000742:	b5ed                	j	8000062c <printf+0x9a>
  if(locking)
    80000744:	020d9163          	bnez	s11,80000766 <printf+0x1d4>
}
    80000748:	70e6                	ld	ra,120(sp)
    8000074a:	7446                	ld	s0,112(sp)
    8000074c:	74a6                	ld	s1,104(sp)
    8000074e:	7906                	ld	s2,96(sp)
    80000750:	69e6                	ld	s3,88(sp)
    80000752:	6a46                	ld	s4,80(sp)
    80000754:	6aa6                	ld	s5,72(sp)
    80000756:	6b06                	ld	s6,64(sp)
    80000758:	7be2                	ld	s7,56(sp)
    8000075a:	7c42                	ld	s8,48(sp)
    8000075c:	7ca2                	ld	s9,40(sp)
    8000075e:	7d02                	ld	s10,32(sp)
    80000760:	6de2                	ld	s11,24(sp)
    80000762:	6129                	addi	sp,sp,192
    80000764:	8082                	ret
    release(&pr.lock);
    80000766:	00011517          	auipc	a0,0x11
    8000076a:	17250513          	addi	a0,a0,370 # 800118d8 <pr>
    8000076e:	00000097          	auipc	ra,0x0
    80000772:	556080e7          	jalr	1366(ra) # 80000cc4 <release>
}
    80000776:	bfc9                	j	80000748 <printf+0x1b6>

0000000080000778 <printfinit>:
    ;
}

void
printfinit(void)
{
    80000778:	1101                	addi	sp,sp,-32
    8000077a:	ec06                	sd	ra,24(sp)
    8000077c:	e822                	sd	s0,16(sp)
    8000077e:	e426                	sd	s1,8(sp)
    80000780:	1000                	addi	s0,sp,32
  initlock(&pr.lock, "pr");
    80000782:	00011497          	auipc	s1,0x11
    80000786:	15648493          	addi	s1,s1,342 # 800118d8 <pr>
    8000078a:	00008597          	auipc	a1,0x8
    8000078e:	8ae58593          	addi	a1,a1,-1874 # 80008038 <etext+0x38>
    80000792:	8526                	mv	a0,s1
    80000794:	00000097          	auipc	ra,0x0
    80000798:	3ec080e7          	jalr	1004(ra) # 80000b80 <initlock>
  pr.locking = 1;
    8000079c:	4785                	li	a5,1
    8000079e:	cc9c                	sw	a5,24(s1)
}
    800007a0:	60e2                	ld	ra,24(sp)
    800007a2:	6442                	ld	s0,16(sp)
    800007a4:	64a2                	ld	s1,8(sp)
    800007a6:	6105                	addi	sp,sp,32
    800007a8:	8082                	ret

00000000800007aa <uartinit>:

void uartstart();

void
uartinit(void)
{
    800007aa:	1141                	addi	sp,sp,-16
    800007ac:	e406                	sd	ra,8(sp)
    800007ae:	e022                	sd	s0,0(sp)
    800007b0:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    800007b2:	100007b7          	lui	a5,0x10000
    800007b6:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    800007ba:	f8000713          	li	a4,-128
    800007be:	00e781a3          	sb	a4,3(a5)

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    800007c2:	470d                	li	a4,3
    800007c4:	00e78023          	sb	a4,0(a5)

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    800007c8:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    800007cc:	00e781a3          	sb	a4,3(a5)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    800007d0:	469d                	li	a3,7
    800007d2:	00d78123          	sb	a3,2(a5)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    800007d6:	00e780a3          	sb	a4,1(a5)

  initlock(&uart_tx_lock, "uart");
    800007da:	00008597          	auipc	a1,0x8
    800007de:	87e58593          	addi	a1,a1,-1922 # 80008058 <digits+0x18>
    800007e2:	00011517          	auipc	a0,0x11
    800007e6:	11650513          	addi	a0,a0,278 # 800118f8 <uart_tx_lock>
    800007ea:	00000097          	auipc	ra,0x0
    800007ee:	396080e7          	jalr	918(ra) # 80000b80 <initlock>
}
    800007f2:	60a2                	ld	ra,8(sp)
    800007f4:	6402                	ld	s0,0(sp)
    800007f6:	0141                	addi	sp,sp,16
    800007f8:	8082                	ret

00000000800007fa <uartputc_sync>:
// use interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    800007fa:	1101                	addi	sp,sp,-32
    800007fc:	ec06                	sd	ra,24(sp)
    800007fe:	e822                	sd	s0,16(sp)
    80000800:	e426                	sd	s1,8(sp)
    80000802:	1000                	addi	s0,sp,32
    80000804:	84aa                	mv	s1,a0
  push_off();
    80000806:	00000097          	auipc	ra,0x0
    8000080a:	3be080e7          	jalr	958(ra) # 80000bc4 <push_off>

  if(panicked){
    8000080e:	00008797          	auipc	a5,0x8
    80000812:	7f27a783          	lw	a5,2034(a5) # 80009000 <panicked>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    80000816:	10000737          	lui	a4,0x10000
  if(panicked){
    8000081a:	c391                	beqz	a5,8000081e <uartputc_sync+0x24>
    for(;;)
    8000081c:	a001                	j	8000081c <uartputc_sync+0x22>
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000081e:	00574783          	lbu	a5,5(a4) # 10000005 <_entry-0x6ffffffb>
    80000822:	0ff7f793          	andi	a5,a5,255
    80000826:	0207f793          	andi	a5,a5,32
    8000082a:	dbf5                	beqz	a5,8000081e <uartputc_sync+0x24>
    ;
  WriteReg(THR, c);
    8000082c:	0ff4f793          	andi	a5,s1,255
    80000830:	10000737          	lui	a4,0x10000
    80000834:	00f70023          	sb	a5,0(a4) # 10000000 <_entry-0x70000000>

  pop_off();
    80000838:	00000097          	auipc	ra,0x0
    8000083c:	42c080e7          	jalr	1068(ra) # 80000c64 <pop_off>
}
    80000840:	60e2                	ld	ra,24(sp)
    80000842:	6442                	ld	s0,16(sp)
    80000844:	64a2                	ld	s1,8(sp)
    80000846:	6105                	addi	sp,sp,32
    80000848:	8082                	ret

000000008000084a <uartstart>:
// called from both the top- and bottom-half.
void
uartstart()
{
  while(1){
    if(uart_tx_w == uart_tx_r){
    8000084a:	00008797          	auipc	a5,0x8
    8000084e:	7ba7a783          	lw	a5,1978(a5) # 80009004 <uart_tx_r>
    80000852:	00008717          	auipc	a4,0x8
    80000856:	7b672703          	lw	a4,1974(a4) # 80009008 <uart_tx_w>
    8000085a:	08f70263          	beq	a4,a5,800008de <uartstart+0x94>
{
    8000085e:	7139                	addi	sp,sp,-64
    80000860:	fc06                	sd	ra,56(sp)
    80000862:	f822                	sd	s0,48(sp)
    80000864:	f426                	sd	s1,40(sp)
    80000866:	f04a                	sd	s2,32(sp)
    80000868:	ec4e                	sd	s3,24(sp)
    8000086a:	e852                	sd	s4,16(sp)
    8000086c:	e456                	sd	s5,8(sp)
    8000086e:	0080                	addi	s0,sp,64
      // transmit buffer is empty.
      return;
    }
    
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    80000870:	10000937          	lui	s2,0x10000
      // so we cannot give it another byte.
      // it will interrupt when it's ready for a new byte.
      return;
    }
    
    int c = uart_tx_buf[uart_tx_r];
    80000874:	00011a17          	auipc	s4,0x11
    80000878:	084a0a13          	addi	s4,s4,132 # 800118f8 <uart_tx_lock>
    uart_tx_r = (uart_tx_r + 1) % UART_TX_BUF_SIZE;
    8000087c:	00008497          	auipc	s1,0x8
    80000880:	78848493          	addi	s1,s1,1928 # 80009004 <uart_tx_r>
    if(uart_tx_w == uart_tx_r){
    80000884:	00008997          	auipc	s3,0x8
    80000888:	78498993          	addi	s3,s3,1924 # 80009008 <uart_tx_w>
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    8000088c:	00594703          	lbu	a4,5(s2) # 10000005 <_entry-0x6ffffffb>
    80000890:	0ff77713          	andi	a4,a4,255
    80000894:	02077713          	andi	a4,a4,32
    80000898:	cb15                	beqz	a4,800008cc <uartstart+0x82>
    int c = uart_tx_buf[uart_tx_r];
    8000089a:	00fa0733          	add	a4,s4,a5
    8000089e:	01874a83          	lbu	s5,24(a4)
    uart_tx_r = (uart_tx_r + 1) % UART_TX_BUF_SIZE;
    800008a2:	2785                	addiw	a5,a5,1
    800008a4:	41f7d71b          	sraiw	a4,a5,0x1f
    800008a8:	01b7571b          	srliw	a4,a4,0x1b
    800008ac:	9fb9                	addw	a5,a5,a4
    800008ae:	8bfd                	andi	a5,a5,31
    800008b0:	9f99                	subw	a5,a5,a4
    800008b2:	c09c                	sw	a5,0(s1)
    
    // maybe uartputc() is waiting for space in the buffer.
    wakeup(&uart_tx_r);
    800008b4:	8526                	mv	a0,s1
    800008b6:	00002097          	auipc	ra,0x2
    800008ba:	928080e7          	jalr	-1752(ra) # 800021de <wakeup>
    
    WriteReg(THR, c);
    800008be:	01590023          	sb	s5,0(s2)
    if(uart_tx_w == uart_tx_r){
    800008c2:	409c                	lw	a5,0(s1)
    800008c4:	0009a703          	lw	a4,0(s3)
    800008c8:	fcf712e3          	bne	a4,a5,8000088c <uartstart+0x42>
  }
}
    800008cc:	70e2                	ld	ra,56(sp)
    800008ce:	7442                	ld	s0,48(sp)
    800008d0:	74a2                	ld	s1,40(sp)
    800008d2:	7902                	ld	s2,32(sp)
    800008d4:	69e2                	ld	s3,24(sp)
    800008d6:	6a42                	ld	s4,16(sp)
    800008d8:	6aa2                	ld	s5,8(sp)
    800008da:	6121                	addi	sp,sp,64
    800008dc:	8082                	ret
    800008de:	8082                	ret

00000000800008e0 <uartputc>:
{
    800008e0:	7179                	addi	sp,sp,-48
    800008e2:	f406                	sd	ra,40(sp)
    800008e4:	f022                	sd	s0,32(sp)
    800008e6:	ec26                	sd	s1,24(sp)
    800008e8:	e84a                	sd	s2,16(sp)
    800008ea:	e44e                	sd	s3,8(sp)
    800008ec:	e052                	sd	s4,0(sp)
    800008ee:	1800                	addi	s0,sp,48
    800008f0:	89aa                	mv	s3,a0
  acquire(&uart_tx_lock);
    800008f2:	00011517          	auipc	a0,0x11
    800008f6:	00650513          	addi	a0,a0,6 # 800118f8 <uart_tx_lock>
    800008fa:	00000097          	auipc	ra,0x0
    800008fe:	316080e7          	jalr	790(ra) # 80000c10 <acquire>
  if(panicked){
    80000902:	00008797          	auipc	a5,0x8
    80000906:	6fe7a783          	lw	a5,1790(a5) # 80009000 <panicked>
    8000090a:	c391                	beqz	a5,8000090e <uartputc+0x2e>
    for(;;)
    8000090c:	a001                	j	8000090c <uartputc+0x2c>
    if(((uart_tx_w + 1) % UART_TX_BUF_SIZE) == uart_tx_r){
    8000090e:	00008717          	auipc	a4,0x8
    80000912:	6fa72703          	lw	a4,1786(a4) # 80009008 <uart_tx_w>
    80000916:	0017079b          	addiw	a5,a4,1
    8000091a:	41f7d69b          	sraiw	a3,a5,0x1f
    8000091e:	01b6d69b          	srliw	a3,a3,0x1b
    80000922:	9fb5                	addw	a5,a5,a3
    80000924:	8bfd                	andi	a5,a5,31
    80000926:	9f95                	subw	a5,a5,a3
    80000928:	00008697          	auipc	a3,0x8
    8000092c:	6dc6a683          	lw	a3,1756(a3) # 80009004 <uart_tx_r>
    80000930:	04f69263          	bne	a3,a5,80000974 <uartputc+0x94>
      sleep(&uart_tx_r, &uart_tx_lock);
    80000934:	00011a17          	auipc	s4,0x11
    80000938:	fc4a0a13          	addi	s4,s4,-60 # 800118f8 <uart_tx_lock>
    8000093c:	00008497          	auipc	s1,0x8
    80000940:	6c848493          	addi	s1,s1,1736 # 80009004 <uart_tx_r>
    if(((uart_tx_w + 1) % UART_TX_BUF_SIZE) == uart_tx_r){
    80000944:	00008917          	auipc	s2,0x8
    80000948:	6c490913          	addi	s2,s2,1732 # 80009008 <uart_tx_w>
      sleep(&uart_tx_r, &uart_tx_lock);
    8000094c:	85d2                	mv	a1,s4
    8000094e:	8526                	mv	a0,s1
    80000950:	00002097          	auipc	ra,0x2
    80000954:	810080e7          	jalr	-2032(ra) # 80002160 <sleep>
    if(((uart_tx_w + 1) % UART_TX_BUF_SIZE) == uart_tx_r){
    80000958:	00092703          	lw	a4,0(s2)
    8000095c:	0017079b          	addiw	a5,a4,1
    80000960:	41f7d69b          	sraiw	a3,a5,0x1f
    80000964:	01b6d69b          	srliw	a3,a3,0x1b
    80000968:	9fb5                	addw	a5,a5,a3
    8000096a:	8bfd                	andi	a5,a5,31
    8000096c:	9f95                	subw	a5,a5,a3
    8000096e:	4094                	lw	a3,0(s1)
    80000970:	fcf68ee3          	beq	a3,a5,8000094c <uartputc+0x6c>
      uart_tx_buf[uart_tx_w] = c;
    80000974:	00011497          	auipc	s1,0x11
    80000978:	f8448493          	addi	s1,s1,-124 # 800118f8 <uart_tx_lock>
    8000097c:	9726                	add	a4,a4,s1
    8000097e:	01370c23          	sb	s3,24(a4)
      uart_tx_w = (uart_tx_w + 1) % UART_TX_BUF_SIZE;
    80000982:	00008717          	auipc	a4,0x8
    80000986:	68f72323          	sw	a5,1670(a4) # 80009008 <uart_tx_w>
      uartstart();
    8000098a:	00000097          	auipc	ra,0x0
    8000098e:	ec0080e7          	jalr	-320(ra) # 8000084a <uartstart>
      release(&uart_tx_lock);
    80000992:	8526                	mv	a0,s1
    80000994:	00000097          	auipc	ra,0x0
    80000998:	330080e7          	jalr	816(ra) # 80000cc4 <release>
}
    8000099c:	70a2                	ld	ra,40(sp)
    8000099e:	7402                	ld	s0,32(sp)
    800009a0:	64e2                	ld	s1,24(sp)
    800009a2:	6942                	ld	s2,16(sp)
    800009a4:	69a2                	ld	s3,8(sp)
    800009a6:	6a02                	ld	s4,0(sp)
    800009a8:	6145                	addi	sp,sp,48
    800009aa:	8082                	ret

00000000800009ac <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    800009ac:	1141                	addi	sp,sp,-16
    800009ae:	e422                	sd	s0,8(sp)
    800009b0:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & 0x01){
    800009b2:	100007b7          	lui	a5,0x10000
    800009b6:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    800009ba:	8b85                	andi	a5,a5,1
    800009bc:	cb91                	beqz	a5,800009d0 <uartgetc+0x24>
    // input data is ready.
    return ReadReg(RHR);
    800009be:	100007b7          	lui	a5,0x10000
    800009c2:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
    800009c6:	0ff57513          	andi	a0,a0,255
  } else {
    return -1;
  }
}
    800009ca:	6422                	ld	s0,8(sp)
    800009cc:	0141                	addi	sp,sp,16
    800009ce:	8082                	ret
    return -1;
    800009d0:	557d                	li	a0,-1
    800009d2:	bfe5                	j	800009ca <uartgetc+0x1e>

00000000800009d4 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from trap.c.
void
uartintr(void)
{
    800009d4:	1101                	addi	sp,sp,-32
    800009d6:	ec06                	sd	ra,24(sp)
    800009d8:	e822                	sd	s0,16(sp)
    800009da:	e426                	sd	s1,8(sp)
    800009dc:	1000                	addi	s0,sp,32
  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    800009de:	54fd                	li	s1,-1
    int c = uartgetc();
    800009e0:	00000097          	auipc	ra,0x0
    800009e4:	fcc080e7          	jalr	-52(ra) # 800009ac <uartgetc>
    if(c == -1)
    800009e8:	00950763          	beq	a0,s1,800009f6 <uartintr+0x22>
      break;
    consoleintr(c);
    800009ec:	00000097          	auipc	ra,0x0
    800009f0:	8dc080e7          	jalr	-1828(ra) # 800002c8 <consoleintr>
  while(1){
    800009f4:	b7f5                	j	800009e0 <uartintr+0xc>
  }

  // send buffered characters.
  acquire(&uart_tx_lock);
    800009f6:	00011497          	auipc	s1,0x11
    800009fa:	f0248493          	addi	s1,s1,-254 # 800118f8 <uart_tx_lock>
    800009fe:	8526                	mv	a0,s1
    80000a00:	00000097          	auipc	ra,0x0
    80000a04:	210080e7          	jalr	528(ra) # 80000c10 <acquire>
  uartstart();
    80000a08:	00000097          	auipc	ra,0x0
    80000a0c:	e42080e7          	jalr	-446(ra) # 8000084a <uartstart>
  release(&uart_tx_lock);
    80000a10:	8526                	mv	a0,s1
    80000a12:	00000097          	auipc	ra,0x0
    80000a16:	2b2080e7          	jalr	690(ra) # 80000cc4 <release>
}
    80000a1a:	60e2                	ld	ra,24(sp)
    80000a1c:	6442                	ld	s0,16(sp)
    80000a1e:	64a2                	ld	s1,8(sp)
    80000a20:	6105                	addi	sp,sp,32
    80000a22:	8082                	ret

0000000080000a24 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a24:	1101                	addi	sp,sp,-32
    80000a26:	ec06                	sd	ra,24(sp)
    80000a28:	e822                	sd	s0,16(sp)
    80000a2a:	e426                	sd	s1,8(sp)
    80000a2c:	e04a                	sd	s2,0(sp)
    80000a2e:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000a30:	03451793          	slli	a5,a0,0x34
    80000a34:	ebb9                	bnez	a5,80000a8a <kfree+0x66>
    80000a36:	84aa                	mv	s1,a0
    80000a38:	00026797          	auipc	a5,0x26
    80000a3c:	5e878793          	addi	a5,a5,1512 # 80027020 <end>
    80000a40:	04f56563          	bltu	a0,a5,80000a8a <kfree+0x66>
    80000a44:	47c5                	li	a5,17
    80000a46:	07ee                	slli	a5,a5,0x1b
    80000a48:	04f57163          	bgeu	a0,a5,80000a8a <kfree+0x66>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a4c:	6605                	lui	a2,0x1
    80000a4e:	4585                	li	a1,1
    80000a50:	00000097          	auipc	ra,0x0
    80000a54:	2bc080e7          	jalr	700(ra) # 80000d0c <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a58:	00011917          	auipc	s2,0x11
    80000a5c:	ed890913          	addi	s2,s2,-296 # 80011930 <kmem>
    80000a60:	854a                	mv	a0,s2
    80000a62:	00000097          	auipc	ra,0x0
    80000a66:	1ae080e7          	jalr	430(ra) # 80000c10 <acquire>
  r->next = kmem.freelist;
    80000a6a:	01893783          	ld	a5,24(s2)
    80000a6e:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a70:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a74:	854a                	mv	a0,s2
    80000a76:	00000097          	auipc	ra,0x0
    80000a7a:	24e080e7          	jalr	590(ra) # 80000cc4 <release>
}
    80000a7e:	60e2                	ld	ra,24(sp)
    80000a80:	6442                	ld	s0,16(sp)
    80000a82:	64a2                	ld	s1,8(sp)
    80000a84:	6902                	ld	s2,0(sp)
    80000a86:	6105                	addi	sp,sp,32
    80000a88:	8082                	ret
    panic("kfree");
    80000a8a:	00007517          	auipc	a0,0x7
    80000a8e:	5d650513          	addi	a0,a0,1494 # 80008060 <digits+0x20>
    80000a92:	00000097          	auipc	ra,0x0
    80000a96:	ab6080e7          	jalr	-1354(ra) # 80000548 <panic>

0000000080000a9a <freerange>:
{
    80000a9a:	7179                	addi	sp,sp,-48
    80000a9c:	f406                	sd	ra,40(sp)
    80000a9e:	f022                	sd	s0,32(sp)
    80000aa0:	ec26                	sd	s1,24(sp)
    80000aa2:	e84a                	sd	s2,16(sp)
    80000aa4:	e44e                	sd	s3,8(sp)
    80000aa6:	e052                	sd	s4,0(sp)
    80000aa8:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000aaa:	6785                	lui	a5,0x1
    80000aac:	fff78493          	addi	s1,a5,-1 # fff <_entry-0x7ffff001>
    80000ab0:	94aa                	add	s1,s1,a0
    80000ab2:	757d                	lui	a0,0xfffff
    80000ab4:	8ce9                	and	s1,s1,a0
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ab6:	94be                	add	s1,s1,a5
    80000ab8:	0095ee63          	bltu	a1,s1,80000ad4 <freerange+0x3a>
    80000abc:	892e                	mv	s2,a1
    kfree(p);
    80000abe:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ac0:	6985                	lui	s3,0x1
    kfree(p);
    80000ac2:	01448533          	add	a0,s1,s4
    80000ac6:	00000097          	auipc	ra,0x0
    80000aca:	f5e080e7          	jalr	-162(ra) # 80000a24 <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ace:	94ce                	add	s1,s1,s3
    80000ad0:	fe9979e3          	bgeu	s2,s1,80000ac2 <freerange+0x28>
}
    80000ad4:	70a2                	ld	ra,40(sp)
    80000ad6:	7402                	ld	s0,32(sp)
    80000ad8:	64e2                	ld	s1,24(sp)
    80000ada:	6942                	ld	s2,16(sp)
    80000adc:	69a2                	ld	s3,8(sp)
    80000ade:	6a02                	ld	s4,0(sp)
    80000ae0:	6145                	addi	sp,sp,48
    80000ae2:	8082                	ret

0000000080000ae4 <kinit>:
{
    80000ae4:	1141                	addi	sp,sp,-16
    80000ae6:	e406                	sd	ra,8(sp)
    80000ae8:	e022                	sd	s0,0(sp)
    80000aea:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000aec:	00007597          	auipc	a1,0x7
    80000af0:	57c58593          	addi	a1,a1,1404 # 80008068 <digits+0x28>
    80000af4:	00011517          	auipc	a0,0x11
    80000af8:	e3c50513          	addi	a0,a0,-452 # 80011930 <kmem>
    80000afc:	00000097          	auipc	ra,0x0
    80000b00:	084080e7          	jalr	132(ra) # 80000b80 <initlock>
  freerange(end, (void*)PHYSTOP);
    80000b04:	45c5                	li	a1,17
    80000b06:	05ee                	slli	a1,a1,0x1b
    80000b08:	00026517          	auipc	a0,0x26
    80000b0c:	51850513          	addi	a0,a0,1304 # 80027020 <end>
    80000b10:	00000097          	auipc	ra,0x0
    80000b14:	f8a080e7          	jalr	-118(ra) # 80000a9a <freerange>
}
    80000b18:	60a2                	ld	ra,8(sp)
    80000b1a:	6402                	ld	s0,0(sp)
    80000b1c:	0141                	addi	sp,sp,16
    80000b1e:	8082                	ret

0000000080000b20 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b20:	1101                	addi	sp,sp,-32
    80000b22:	ec06                	sd	ra,24(sp)
    80000b24:	e822                	sd	s0,16(sp)
    80000b26:	e426                	sd	s1,8(sp)
    80000b28:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b2a:	00011497          	auipc	s1,0x11
    80000b2e:	e0648493          	addi	s1,s1,-506 # 80011930 <kmem>
    80000b32:	8526                	mv	a0,s1
    80000b34:	00000097          	auipc	ra,0x0
    80000b38:	0dc080e7          	jalr	220(ra) # 80000c10 <acquire>
  r = kmem.freelist;
    80000b3c:	6c84                	ld	s1,24(s1)
  if(r)
    80000b3e:	c885                	beqz	s1,80000b6e <kalloc+0x4e>
    kmem.freelist = r->next;
    80000b40:	609c                	ld	a5,0(s1)
    80000b42:	00011517          	auipc	a0,0x11
    80000b46:	dee50513          	addi	a0,a0,-530 # 80011930 <kmem>
    80000b4a:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000b4c:	00000097          	auipc	ra,0x0
    80000b50:	178080e7          	jalr	376(ra) # 80000cc4 <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000b54:	6605                	lui	a2,0x1
    80000b56:	4595                	li	a1,5
    80000b58:	8526                	mv	a0,s1
    80000b5a:	00000097          	auipc	ra,0x0
    80000b5e:	1b2080e7          	jalr	434(ra) # 80000d0c <memset>
  return (void*)r;
}
    80000b62:	8526                	mv	a0,s1
    80000b64:	60e2                	ld	ra,24(sp)
    80000b66:	6442                	ld	s0,16(sp)
    80000b68:	64a2                	ld	s1,8(sp)
    80000b6a:	6105                	addi	sp,sp,32
    80000b6c:	8082                	ret
  release(&kmem.lock);
    80000b6e:	00011517          	auipc	a0,0x11
    80000b72:	dc250513          	addi	a0,a0,-574 # 80011930 <kmem>
    80000b76:	00000097          	auipc	ra,0x0
    80000b7a:	14e080e7          	jalr	334(ra) # 80000cc4 <release>
  if(r)
    80000b7e:	b7d5                	j	80000b62 <kalloc+0x42>

0000000080000b80 <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000b80:	1141                	addi	sp,sp,-16
    80000b82:	e422                	sd	s0,8(sp)
    80000b84:	0800                	addi	s0,sp,16
  lk->name = name;
    80000b86:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000b88:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000b8c:	00053823          	sd	zero,16(a0)
}
    80000b90:	6422                	ld	s0,8(sp)
    80000b92:	0141                	addi	sp,sp,16
    80000b94:	8082                	ret

0000000080000b96 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000b96:	411c                	lw	a5,0(a0)
    80000b98:	e399                	bnez	a5,80000b9e <holding+0x8>
    80000b9a:	4501                	li	a0,0
  return r;
}
    80000b9c:	8082                	ret
{
    80000b9e:	1101                	addi	sp,sp,-32
    80000ba0:	ec06                	sd	ra,24(sp)
    80000ba2:	e822                	sd	s0,16(sp)
    80000ba4:	e426                	sd	s1,8(sp)
    80000ba6:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000ba8:	6904                	ld	s1,16(a0)
    80000baa:	00001097          	auipc	ra,0x1
    80000bae:	fd4080e7          	jalr	-44(ra) # 80001b7e <mycpu>
    80000bb2:	40a48533          	sub	a0,s1,a0
    80000bb6:	00153513          	seqz	a0,a0
}
    80000bba:	60e2                	ld	ra,24(sp)
    80000bbc:	6442                	ld	s0,16(sp)
    80000bbe:	64a2                	ld	s1,8(sp)
    80000bc0:	6105                	addi	sp,sp,32
    80000bc2:	8082                	ret

0000000080000bc4 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000bc4:	1101                	addi	sp,sp,-32
    80000bc6:	ec06                	sd	ra,24(sp)
    80000bc8:	e822                	sd	s0,16(sp)
    80000bca:	e426                	sd	s1,8(sp)
    80000bcc:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000bce:	100024f3          	csrr	s1,sstatus
    80000bd2:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000bd6:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000bd8:	10079073          	csrw	sstatus,a5
  int old = intr_get();

  intr_off();
  if(mycpu()->noff == 0)
    80000bdc:	00001097          	auipc	ra,0x1
    80000be0:	fa2080e7          	jalr	-94(ra) # 80001b7e <mycpu>
    80000be4:	5d3c                	lw	a5,120(a0)
    80000be6:	cf89                	beqz	a5,80000c00 <push_off+0x3c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000be8:	00001097          	auipc	ra,0x1
    80000bec:	f96080e7          	jalr	-106(ra) # 80001b7e <mycpu>
    80000bf0:	5d3c                	lw	a5,120(a0)
    80000bf2:	2785                	addiw	a5,a5,1
    80000bf4:	dd3c                	sw	a5,120(a0)
}
    80000bf6:	60e2                	ld	ra,24(sp)
    80000bf8:	6442                	ld	s0,16(sp)
    80000bfa:	64a2                	ld	s1,8(sp)
    80000bfc:	6105                	addi	sp,sp,32
    80000bfe:	8082                	ret
    mycpu()->intena = old;
    80000c00:	00001097          	auipc	ra,0x1
    80000c04:	f7e080e7          	jalr	-130(ra) # 80001b7e <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000c08:	8085                	srli	s1,s1,0x1
    80000c0a:	8885                	andi	s1,s1,1
    80000c0c:	dd64                	sw	s1,124(a0)
    80000c0e:	bfe9                	j	80000be8 <push_off+0x24>

0000000080000c10 <acquire>:
{
    80000c10:	1101                	addi	sp,sp,-32
    80000c12:	ec06                	sd	ra,24(sp)
    80000c14:	e822                	sd	s0,16(sp)
    80000c16:	e426                	sd	s1,8(sp)
    80000c18:	1000                	addi	s0,sp,32
    80000c1a:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000c1c:	00000097          	auipc	ra,0x0
    80000c20:	fa8080e7          	jalr	-88(ra) # 80000bc4 <push_off>
  if(holding(lk))
    80000c24:	8526                	mv	a0,s1
    80000c26:	00000097          	auipc	ra,0x0
    80000c2a:	f70080e7          	jalr	-144(ra) # 80000b96 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c2e:	4705                	li	a4,1
  if(holding(lk))
    80000c30:	e115                	bnez	a0,80000c54 <acquire+0x44>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c32:	87ba                	mv	a5,a4
    80000c34:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000c38:	2781                	sext.w	a5,a5
    80000c3a:	ffe5                	bnez	a5,80000c32 <acquire+0x22>
  __sync_synchronize();
    80000c3c:	0ff0000f          	fence
  lk->cpu = mycpu();
    80000c40:	00001097          	auipc	ra,0x1
    80000c44:	f3e080e7          	jalr	-194(ra) # 80001b7e <mycpu>
    80000c48:	e888                	sd	a0,16(s1)
}
    80000c4a:	60e2                	ld	ra,24(sp)
    80000c4c:	6442                	ld	s0,16(sp)
    80000c4e:	64a2                	ld	s1,8(sp)
    80000c50:	6105                	addi	sp,sp,32
    80000c52:	8082                	ret
    panic("acquire");
    80000c54:	00007517          	auipc	a0,0x7
    80000c58:	41c50513          	addi	a0,a0,1052 # 80008070 <digits+0x30>
    80000c5c:	00000097          	auipc	ra,0x0
    80000c60:	8ec080e7          	jalr	-1812(ra) # 80000548 <panic>

0000000080000c64 <pop_off>:

void
pop_off(void)
{
    80000c64:	1141                	addi	sp,sp,-16
    80000c66:	e406                	sd	ra,8(sp)
    80000c68:	e022                	sd	s0,0(sp)
    80000c6a:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c6c:	00001097          	auipc	ra,0x1
    80000c70:	f12080e7          	jalr	-238(ra) # 80001b7e <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c74:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c78:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000c7a:	e78d                	bnez	a5,80000ca4 <pop_off+0x40>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000c7c:	5d3c                	lw	a5,120(a0)
    80000c7e:	02f05b63          	blez	a5,80000cb4 <pop_off+0x50>
    panic("pop_off");
  c->noff -= 1;
    80000c82:	37fd                	addiw	a5,a5,-1
    80000c84:	0007871b          	sext.w	a4,a5
    80000c88:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000c8a:	eb09                	bnez	a4,80000c9c <pop_off+0x38>
    80000c8c:	5d7c                	lw	a5,124(a0)
    80000c8e:	c799                	beqz	a5,80000c9c <pop_off+0x38>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c90:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000c94:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c98:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000c9c:	60a2                	ld	ra,8(sp)
    80000c9e:	6402                	ld	s0,0(sp)
    80000ca0:	0141                	addi	sp,sp,16
    80000ca2:	8082                	ret
    panic("pop_off - interruptible");
    80000ca4:	00007517          	auipc	a0,0x7
    80000ca8:	3d450513          	addi	a0,a0,980 # 80008078 <digits+0x38>
    80000cac:	00000097          	auipc	ra,0x0
    80000cb0:	89c080e7          	jalr	-1892(ra) # 80000548 <panic>
    panic("pop_off");
    80000cb4:	00007517          	auipc	a0,0x7
    80000cb8:	3dc50513          	addi	a0,a0,988 # 80008090 <digits+0x50>
    80000cbc:	00000097          	auipc	ra,0x0
    80000cc0:	88c080e7          	jalr	-1908(ra) # 80000548 <panic>

0000000080000cc4 <release>:
{
    80000cc4:	1101                	addi	sp,sp,-32
    80000cc6:	ec06                	sd	ra,24(sp)
    80000cc8:	e822                	sd	s0,16(sp)
    80000cca:	e426                	sd	s1,8(sp)
    80000ccc:	1000                	addi	s0,sp,32
    80000cce:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000cd0:	00000097          	auipc	ra,0x0
    80000cd4:	ec6080e7          	jalr	-314(ra) # 80000b96 <holding>
    80000cd8:	c115                	beqz	a0,80000cfc <release+0x38>
  lk->cpu = 0;
    80000cda:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000cde:	0ff0000f          	fence
  __sync_lock_release(&lk->locked);
    80000ce2:	0f50000f          	fence	iorw,ow
    80000ce6:	0804a02f          	amoswap.w	zero,zero,(s1)
  pop_off();
    80000cea:	00000097          	auipc	ra,0x0
    80000cee:	f7a080e7          	jalr	-134(ra) # 80000c64 <pop_off>
}
    80000cf2:	60e2                	ld	ra,24(sp)
    80000cf4:	6442                	ld	s0,16(sp)
    80000cf6:	64a2                	ld	s1,8(sp)
    80000cf8:	6105                	addi	sp,sp,32
    80000cfa:	8082                	ret
    panic("release");
    80000cfc:	00007517          	auipc	a0,0x7
    80000d00:	39c50513          	addi	a0,a0,924 # 80008098 <digits+0x58>
    80000d04:	00000097          	auipc	ra,0x0
    80000d08:	844080e7          	jalr	-1980(ra) # 80000548 <panic>

0000000080000d0c <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000d0c:	1141                	addi	sp,sp,-16
    80000d0e:	e422                	sd	s0,8(sp)
    80000d10:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000d12:	ce09                	beqz	a2,80000d2c <memset+0x20>
    80000d14:	87aa                	mv	a5,a0
    80000d16:	fff6071b          	addiw	a4,a2,-1
    80000d1a:	1702                	slli	a4,a4,0x20
    80000d1c:	9301                	srli	a4,a4,0x20
    80000d1e:	0705                	addi	a4,a4,1
    80000d20:	972a                	add	a4,a4,a0
    cdst[i] = c;
    80000d22:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000d26:	0785                	addi	a5,a5,1
    80000d28:	fee79de3          	bne	a5,a4,80000d22 <memset+0x16>
  }
  return dst;
}
    80000d2c:	6422                	ld	s0,8(sp)
    80000d2e:	0141                	addi	sp,sp,16
    80000d30:	8082                	ret

0000000080000d32 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000d32:	1141                	addi	sp,sp,-16
    80000d34:	e422                	sd	s0,8(sp)
    80000d36:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000d38:	ca05                	beqz	a2,80000d68 <memcmp+0x36>
    80000d3a:	fff6069b          	addiw	a3,a2,-1
    80000d3e:	1682                	slli	a3,a3,0x20
    80000d40:	9281                	srli	a3,a3,0x20
    80000d42:	0685                	addi	a3,a3,1
    80000d44:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000d46:	00054783          	lbu	a5,0(a0)
    80000d4a:	0005c703          	lbu	a4,0(a1)
    80000d4e:	00e79863          	bne	a5,a4,80000d5e <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000d52:	0505                	addi	a0,a0,1
    80000d54:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000d56:	fed518e3          	bne	a0,a3,80000d46 <memcmp+0x14>
  }

  return 0;
    80000d5a:	4501                	li	a0,0
    80000d5c:	a019                	j	80000d62 <memcmp+0x30>
      return *s1 - *s2;
    80000d5e:	40e7853b          	subw	a0,a5,a4
}
    80000d62:	6422                	ld	s0,8(sp)
    80000d64:	0141                	addi	sp,sp,16
    80000d66:	8082                	ret
  return 0;
    80000d68:	4501                	li	a0,0
    80000d6a:	bfe5                	j	80000d62 <memcmp+0x30>

0000000080000d6c <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000d6c:	1141                	addi	sp,sp,-16
    80000d6e:	e422                	sd	s0,8(sp)
    80000d70:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000d72:	00a5f963          	bgeu	a1,a0,80000d84 <memmove+0x18>
    80000d76:	02061713          	slli	a4,a2,0x20
    80000d7a:	9301                	srli	a4,a4,0x20
    80000d7c:	00e587b3          	add	a5,a1,a4
    80000d80:	02f56563          	bltu	a0,a5,80000daa <memmove+0x3e>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000d84:	fff6069b          	addiw	a3,a2,-1
    80000d88:	ce11                	beqz	a2,80000da4 <memmove+0x38>
    80000d8a:	1682                	slli	a3,a3,0x20
    80000d8c:	9281                	srli	a3,a3,0x20
    80000d8e:	0685                	addi	a3,a3,1
    80000d90:	96ae                	add	a3,a3,a1
    80000d92:	87aa                	mv	a5,a0
      *d++ = *s++;
    80000d94:	0585                	addi	a1,a1,1
    80000d96:	0785                	addi	a5,a5,1
    80000d98:	fff5c703          	lbu	a4,-1(a1)
    80000d9c:	fee78fa3          	sb	a4,-1(a5)
    while(n-- > 0)
    80000da0:	fed59ae3          	bne	a1,a3,80000d94 <memmove+0x28>

  return dst;
}
    80000da4:	6422                	ld	s0,8(sp)
    80000da6:	0141                	addi	sp,sp,16
    80000da8:	8082                	ret
    d += n;
    80000daa:	972a                	add	a4,a4,a0
    while(n-- > 0)
    80000dac:	fff6069b          	addiw	a3,a2,-1
    80000db0:	da75                	beqz	a2,80000da4 <memmove+0x38>
    80000db2:	02069613          	slli	a2,a3,0x20
    80000db6:	9201                	srli	a2,a2,0x20
    80000db8:	fff64613          	not	a2,a2
    80000dbc:	963e                	add	a2,a2,a5
      *--d = *--s;
    80000dbe:	17fd                	addi	a5,a5,-1
    80000dc0:	177d                	addi	a4,a4,-1
    80000dc2:	0007c683          	lbu	a3,0(a5)
    80000dc6:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
    80000dca:	fec79ae3          	bne	a5,a2,80000dbe <memmove+0x52>
    80000dce:	bfd9                	j	80000da4 <memmove+0x38>

0000000080000dd0 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000dd0:	1141                	addi	sp,sp,-16
    80000dd2:	e406                	sd	ra,8(sp)
    80000dd4:	e022                	sd	s0,0(sp)
    80000dd6:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000dd8:	00000097          	auipc	ra,0x0
    80000ddc:	f94080e7          	jalr	-108(ra) # 80000d6c <memmove>
}
    80000de0:	60a2                	ld	ra,8(sp)
    80000de2:	6402                	ld	s0,0(sp)
    80000de4:	0141                	addi	sp,sp,16
    80000de6:	8082                	ret

0000000080000de8 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000de8:	1141                	addi	sp,sp,-16
    80000dea:	e422                	sd	s0,8(sp)
    80000dec:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000dee:	ce11                	beqz	a2,80000e0a <strncmp+0x22>
    80000df0:	00054783          	lbu	a5,0(a0)
    80000df4:	cf89                	beqz	a5,80000e0e <strncmp+0x26>
    80000df6:	0005c703          	lbu	a4,0(a1)
    80000dfa:	00f71a63          	bne	a4,a5,80000e0e <strncmp+0x26>
    n--, p++, q++;
    80000dfe:	367d                	addiw	a2,a2,-1
    80000e00:	0505                	addi	a0,a0,1
    80000e02:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000e04:	f675                	bnez	a2,80000df0 <strncmp+0x8>
  if(n == 0)
    return 0;
    80000e06:	4501                	li	a0,0
    80000e08:	a809                	j	80000e1a <strncmp+0x32>
    80000e0a:	4501                	li	a0,0
    80000e0c:	a039                	j	80000e1a <strncmp+0x32>
  if(n == 0)
    80000e0e:	ca09                	beqz	a2,80000e20 <strncmp+0x38>
  return (uchar)*p - (uchar)*q;
    80000e10:	00054503          	lbu	a0,0(a0)
    80000e14:	0005c783          	lbu	a5,0(a1)
    80000e18:	9d1d                	subw	a0,a0,a5
}
    80000e1a:	6422                	ld	s0,8(sp)
    80000e1c:	0141                	addi	sp,sp,16
    80000e1e:	8082                	ret
    return 0;
    80000e20:	4501                	li	a0,0
    80000e22:	bfe5                	j	80000e1a <strncmp+0x32>

0000000080000e24 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000e24:	1141                	addi	sp,sp,-16
    80000e26:	e422                	sd	s0,8(sp)
    80000e28:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000e2a:	872a                	mv	a4,a0
    80000e2c:	8832                	mv	a6,a2
    80000e2e:	367d                	addiw	a2,a2,-1
    80000e30:	01005963          	blez	a6,80000e42 <strncpy+0x1e>
    80000e34:	0705                	addi	a4,a4,1
    80000e36:	0005c783          	lbu	a5,0(a1)
    80000e3a:	fef70fa3          	sb	a5,-1(a4)
    80000e3e:	0585                	addi	a1,a1,1
    80000e40:	f7f5                	bnez	a5,80000e2c <strncpy+0x8>
    ;
  while(n-- > 0)
    80000e42:	00c05d63          	blez	a2,80000e5c <strncpy+0x38>
    80000e46:	86ba                	mv	a3,a4
    *s++ = 0;
    80000e48:	0685                	addi	a3,a3,1
    80000e4a:	fe068fa3          	sb	zero,-1(a3)
  while(n-- > 0)
    80000e4e:	fff6c793          	not	a5,a3
    80000e52:	9fb9                	addw	a5,a5,a4
    80000e54:	010787bb          	addw	a5,a5,a6
    80000e58:	fef048e3          	bgtz	a5,80000e48 <strncpy+0x24>
  return os;
}
    80000e5c:	6422                	ld	s0,8(sp)
    80000e5e:	0141                	addi	sp,sp,16
    80000e60:	8082                	ret

0000000080000e62 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000e62:	1141                	addi	sp,sp,-16
    80000e64:	e422                	sd	s0,8(sp)
    80000e66:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000e68:	02c05363          	blez	a2,80000e8e <safestrcpy+0x2c>
    80000e6c:	fff6069b          	addiw	a3,a2,-1
    80000e70:	1682                	slli	a3,a3,0x20
    80000e72:	9281                	srli	a3,a3,0x20
    80000e74:	96ae                	add	a3,a3,a1
    80000e76:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000e78:	00d58963          	beq	a1,a3,80000e8a <safestrcpy+0x28>
    80000e7c:	0585                	addi	a1,a1,1
    80000e7e:	0785                	addi	a5,a5,1
    80000e80:	fff5c703          	lbu	a4,-1(a1)
    80000e84:	fee78fa3          	sb	a4,-1(a5)
    80000e88:	fb65                	bnez	a4,80000e78 <safestrcpy+0x16>
    ;
  *s = 0;
    80000e8a:	00078023          	sb	zero,0(a5)
  return os;
}
    80000e8e:	6422                	ld	s0,8(sp)
    80000e90:	0141                	addi	sp,sp,16
    80000e92:	8082                	ret

0000000080000e94 <strlen>:

int
strlen(const char *s)
{
    80000e94:	1141                	addi	sp,sp,-16
    80000e96:	e422                	sd	s0,8(sp)
    80000e98:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000e9a:	00054783          	lbu	a5,0(a0)
    80000e9e:	cf91                	beqz	a5,80000eba <strlen+0x26>
    80000ea0:	0505                	addi	a0,a0,1
    80000ea2:	87aa                	mv	a5,a0
    80000ea4:	4685                	li	a3,1
    80000ea6:	9e89                	subw	a3,a3,a0
    80000ea8:	00f6853b          	addw	a0,a3,a5
    80000eac:	0785                	addi	a5,a5,1
    80000eae:	fff7c703          	lbu	a4,-1(a5)
    80000eb2:	fb7d                	bnez	a4,80000ea8 <strlen+0x14>
    ;
  return n;
}
    80000eb4:	6422                	ld	s0,8(sp)
    80000eb6:	0141                	addi	sp,sp,16
    80000eb8:	8082                	ret
  for(n = 0; s[n]; n++)
    80000eba:	4501                	li	a0,0
    80000ebc:	bfe5                	j	80000eb4 <strlen+0x20>

0000000080000ebe <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000ebe:	1141                	addi	sp,sp,-16
    80000ec0:	e406                	sd	ra,8(sp)
    80000ec2:	e022                	sd	s0,0(sp)
    80000ec4:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80000ec6:	00001097          	auipc	ra,0x1
    80000eca:	ca8080e7          	jalr	-856(ra) # 80001b6e <cpuid>
#endif    
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000ece:	00008717          	auipc	a4,0x8
    80000ed2:	13e70713          	addi	a4,a4,318 # 8000900c <started>
  if(cpuid() == 0){
    80000ed6:	c139                	beqz	a0,80000f1c <main+0x5e>
    while(started == 0)
    80000ed8:	431c                	lw	a5,0(a4)
    80000eda:	2781                	sext.w	a5,a5
    80000edc:	dff5                	beqz	a5,80000ed8 <main+0x1a>
      ;
    __sync_synchronize();
    80000ede:	0ff0000f          	fence
    printf("hart %d starting\n", cpuid());
    80000ee2:	00001097          	auipc	ra,0x1
    80000ee6:	c8c080e7          	jalr	-884(ra) # 80001b6e <cpuid>
    80000eea:	85aa                	mv	a1,a0
    80000eec:	00007517          	auipc	a0,0x7
    80000ef0:	1cc50513          	addi	a0,a0,460 # 800080b8 <digits+0x78>
    80000ef4:	fffff097          	auipc	ra,0xfffff
    80000ef8:	69e080e7          	jalr	1694(ra) # 80000592 <printf>
    kvminithart();    // turn on paging
    80000efc:	00000097          	auipc	ra,0x0
    80000f00:	0e0080e7          	jalr	224(ra) # 80000fdc <kvminithart>
    trapinithart();   // install kernel trap vector
    80000f04:	00002097          	auipc	ra,0x2
    80000f08:	a78080e7          	jalr	-1416(ra) # 8000297c <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000f0c:	00005097          	auipc	ra,0x5
    80000f10:	034080e7          	jalr	52(ra) # 80005f40 <plicinithart>
  }

  scheduler();        
    80000f14:	00001097          	auipc	ra,0x1
    80000f18:	f5e080e7          	jalr	-162(ra) # 80001e72 <scheduler>
    consoleinit();
    80000f1c:	fffff097          	auipc	ra,0xfffff
    80000f20:	53e080e7          	jalr	1342(ra) # 8000045a <consoleinit>
    statsinit();
    80000f24:	00005097          	auipc	ra,0x5
    80000f28:	7de080e7          	jalr	2014(ra) # 80006702 <statsinit>
    printfinit();
    80000f2c:	00000097          	auipc	ra,0x0
    80000f30:	84c080e7          	jalr	-1972(ra) # 80000778 <printfinit>
    printf("\n");
    80000f34:	00007517          	auipc	a0,0x7
    80000f38:	19450513          	addi	a0,a0,404 # 800080c8 <digits+0x88>
    80000f3c:	fffff097          	auipc	ra,0xfffff
    80000f40:	656080e7          	jalr	1622(ra) # 80000592 <printf>
    printf("xv6 kernel is booting\n");
    80000f44:	00007517          	auipc	a0,0x7
    80000f48:	15c50513          	addi	a0,a0,348 # 800080a0 <digits+0x60>
    80000f4c:	fffff097          	auipc	ra,0xfffff
    80000f50:	646080e7          	jalr	1606(ra) # 80000592 <printf>
    printf("\n");
    80000f54:	00007517          	auipc	a0,0x7
    80000f58:	17450513          	addi	a0,a0,372 # 800080c8 <digits+0x88>
    80000f5c:	fffff097          	auipc	ra,0xfffff
    80000f60:	636080e7          	jalr	1590(ra) # 80000592 <printf>
    kinit();         // physical page allocator
    80000f64:	00000097          	auipc	ra,0x0
    80000f68:	b80080e7          	jalr	-1152(ra) # 80000ae4 <kinit>
    kvminit();       // create kernel page table
    80000f6c:	00000097          	auipc	ra,0x0
    80000f70:	2a8080e7          	jalr	680(ra) # 80001214 <kvminit>
    kvminithart();   // turn on paging
    80000f74:	00000097          	auipc	ra,0x0
    80000f78:	068080e7          	jalr	104(ra) # 80000fdc <kvminithart>
    procinit();      // process table
    80000f7c:	00001097          	auipc	ra,0x1
    80000f80:	b22080e7          	jalr	-1246(ra) # 80001a9e <procinit>
    trapinit();      // trap vectors
    80000f84:	00002097          	auipc	ra,0x2
    80000f88:	9d0080e7          	jalr	-1584(ra) # 80002954 <trapinit>
    trapinithart();  // install kernel trap vector
    80000f8c:	00002097          	auipc	ra,0x2
    80000f90:	9f0080e7          	jalr	-1552(ra) # 8000297c <trapinithart>
    plicinit();      // set up interrupt controller
    80000f94:	00005097          	auipc	ra,0x5
    80000f98:	f96080e7          	jalr	-106(ra) # 80005f2a <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000f9c:	00005097          	auipc	ra,0x5
    80000fa0:	fa4080e7          	jalr	-92(ra) # 80005f40 <plicinithart>
    binit();         // buffer cache
    80000fa4:	00002097          	auipc	ra,0x2
    80000fa8:	11a080e7          	jalr	282(ra) # 800030be <binit>
    iinit();         // inode cache
    80000fac:	00002097          	auipc	ra,0x2
    80000fb0:	7aa080e7          	jalr	1962(ra) # 80003756 <iinit>
    fileinit();      // file table
    80000fb4:	00003097          	auipc	ra,0x3
    80000fb8:	744080e7          	jalr	1860(ra) # 800046f8 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000fbc:	00005097          	auipc	ra,0x5
    80000fc0:	08c080e7          	jalr	140(ra) # 80006048 <virtio_disk_init>
    userinit();      // first user process
    80000fc4:	00001097          	auipc	ra,0x1
    80000fc8:	668080e7          	jalr	1640(ra) # 8000262c <userinit>
    __sync_synchronize();
    80000fcc:	0ff0000f          	fence
    started = 1;
    80000fd0:	4785                	li	a5,1
    80000fd2:	00008717          	auipc	a4,0x8
    80000fd6:	02f72d23          	sw	a5,58(a4) # 8000900c <started>
    80000fda:	bf2d                	j	80000f14 <main+0x56>

0000000080000fdc <kvminithart>:

// Switch h/w page table register to the kernel's page table,
// and enable paging.
void
kvminithart()
{
    80000fdc:	1141                	addi	sp,sp,-16
    80000fde:	e422                	sd	s0,8(sp)
    80000fe0:	0800                	addi	s0,sp,16
  w_satp(MAKE_SATP(kernel_pagetable));
    80000fe2:	00008797          	auipc	a5,0x8
    80000fe6:	02e7b783          	ld	a5,46(a5) # 80009010 <kernel_pagetable>
    80000fea:	83b1                	srli	a5,a5,0xc
    80000fec:	577d                	li	a4,-1
    80000fee:	177e                	slli	a4,a4,0x3f
    80000ff0:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80000ff2:	18079073          	csrw	satp,a5
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    80000ff6:	12000073          	sfence.vma
  sfence_vma();
}
    80000ffa:	6422                	ld	s0,8(sp)
    80000ffc:	0141                	addi	sp,sp,16
    80000ffe:	8082                	ret

0000000080001000 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80001000:	7139                	addi	sp,sp,-64
    80001002:	fc06                	sd	ra,56(sp)
    80001004:	f822                	sd	s0,48(sp)
    80001006:	f426                	sd	s1,40(sp)
    80001008:	f04a                	sd	s2,32(sp)
    8000100a:	ec4e                	sd	s3,24(sp)
    8000100c:	e852                	sd	s4,16(sp)
    8000100e:	e456                	sd	s5,8(sp)
    80001010:	e05a                	sd	s6,0(sp)
    80001012:	0080                	addi	s0,sp,64
    80001014:	84aa                	mv	s1,a0
    80001016:	89ae                	mv	s3,a1
    80001018:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    8000101a:	57fd                	li	a5,-1
    8000101c:	83e9                	srli	a5,a5,0x1a
    8000101e:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80001020:	4b31                	li	s6,12
  if(va >= MAXVA)
    80001022:	04b7f263          	bgeu	a5,a1,80001066 <walk+0x66>
    panic("walk");
    80001026:	00007517          	auipc	a0,0x7
    8000102a:	0aa50513          	addi	a0,a0,170 # 800080d0 <digits+0x90>
    8000102e:	fffff097          	auipc	ra,0xfffff
    80001032:	51a080e7          	jalr	1306(ra) # 80000548 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80001036:	060a8663          	beqz	s5,800010a2 <walk+0xa2>
    8000103a:	00000097          	auipc	ra,0x0
    8000103e:	ae6080e7          	jalr	-1306(ra) # 80000b20 <kalloc>
    80001042:	84aa                	mv	s1,a0
    80001044:	c529                	beqz	a0,8000108e <walk+0x8e>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80001046:	6605                	lui	a2,0x1
    80001048:	4581                	li	a1,0
    8000104a:	00000097          	auipc	ra,0x0
    8000104e:	cc2080e7          	jalr	-830(ra) # 80000d0c <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80001052:	00c4d793          	srli	a5,s1,0xc
    80001056:	07aa                	slli	a5,a5,0xa
    80001058:	0017e793          	ori	a5,a5,1
    8000105c:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    80001060:	3a5d                	addiw	s4,s4,-9
    80001062:	036a0063          	beq	s4,s6,80001082 <walk+0x82>
    pte_t *pte = &pagetable[PX(level, va)];
    80001066:	0149d933          	srl	s2,s3,s4
    8000106a:	1ff97913          	andi	s2,s2,511
    8000106e:	090e                	slli	s2,s2,0x3
    80001070:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    80001072:	00093483          	ld	s1,0(s2)
    80001076:	0014f793          	andi	a5,s1,1
    8000107a:	dfd5                	beqz	a5,80001036 <walk+0x36>
      pagetable = (pagetable_t)PTE2PA(*pte);
    8000107c:	80a9                	srli	s1,s1,0xa
    8000107e:	04b2                	slli	s1,s1,0xc
    80001080:	b7c5                	j	80001060 <walk+0x60>
    }
  }
  return &pagetable[PX(0, va)];
    80001082:	00c9d513          	srli	a0,s3,0xc
    80001086:	1ff57513          	andi	a0,a0,511
    8000108a:	050e                	slli	a0,a0,0x3
    8000108c:	9526                	add	a0,a0,s1
}
    8000108e:	70e2                	ld	ra,56(sp)
    80001090:	7442                	ld	s0,48(sp)
    80001092:	74a2                	ld	s1,40(sp)
    80001094:	7902                	ld	s2,32(sp)
    80001096:	69e2                	ld	s3,24(sp)
    80001098:	6a42                	ld	s4,16(sp)
    8000109a:	6aa2                	ld	s5,8(sp)
    8000109c:	6b02                	ld	s6,0(sp)
    8000109e:	6121                	addi	sp,sp,64
    800010a0:	8082                	ret
        return 0;
    800010a2:	4501                	li	a0,0
    800010a4:	b7ed                	j	8000108e <walk+0x8e>

00000000800010a6 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    800010a6:	57fd                	li	a5,-1
    800010a8:	83e9                	srli	a5,a5,0x1a
    800010aa:	00b7f463          	bgeu	a5,a1,800010b2 <walkaddr+0xc>
    return 0;
    800010ae:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    800010b0:	8082                	ret
{
    800010b2:	1141                	addi	sp,sp,-16
    800010b4:	e406                	sd	ra,8(sp)
    800010b6:	e022                	sd	s0,0(sp)
    800010b8:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    800010ba:	4601                	li	a2,0
    800010bc:	00000097          	auipc	ra,0x0
    800010c0:	f44080e7          	jalr	-188(ra) # 80001000 <walk>
  if(pte == 0)
    800010c4:	c105                	beqz	a0,800010e4 <walkaddr+0x3e>
  if((*pte & PTE_V) == 0)
    800010c6:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    800010c8:	0117f693          	andi	a3,a5,17
    800010cc:	4745                	li	a4,17
    return 0;
    800010ce:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    800010d0:	00e68663          	beq	a3,a4,800010dc <walkaddr+0x36>
}
    800010d4:	60a2                	ld	ra,8(sp)
    800010d6:	6402                	ld	s0,0(sp)
    800010d8:	0141                	addi	sp,sp,16
    800010da:	8082                	ret
  pa = PTE2PA(*pte);
    800010dc:	00a7d513          	srli	a0,a5,0xa
    800010e0:	0532                	slli	a0,a0,0xc
  return pa;
    800010e2:	bfcd                	j	800010d4 <walkaddr+0x2e>
    return 0;
    800010e4:	4501                	li	a0,0
    800010e6:	b7fd                	j	800010d4 <walkaddr+0x2e>

00000000800010e8 <kvmpa>:
// a physical address. only needed for
// addresses on the stack.
// assumes va is page aligned.
uint64
kvmpa(uint64 va)
{
    800010e8:	1101                	addi	sp,sp,-32
    800010ea:	ec06                	sd	ra,24(sp)
    800010ec:	e822                	sd	s0,16(sp)
    800010ee:	e426                	sd	s1,8(sp)
    800010f0:	e04a                	sd	s2,0(sp)
    800010f2:	1000                	addi	s0,sp,32
    800010f4:	84aa                	mv	s1,a0
  uint64 off = va % PGSIZE;
    800010f6:	1552                	slli	a0,a0,0x34
    800010f8:	03455913          	srli	s2,a0,0x34
  pte_t *pte;
  uint64 pa;
  
  pte = walk(myproc()->kernel_pagetable, va, 0);
    800010fc:	00001097          	auipc	ra,0x1
    80001100:	a9e080e7          	jalr	-1378(ra) # 80001b9a <myproc>
    80001104:	4601                	li	a2,0
    80001106:	85a6                	mv	a1,s1
    80001108:	6d28                	ld	a0,88(a0)
    8000110a:	00000097          	auipc	ra,0x0
    8000110e:	ef6080e7          	jalr	-266(ra) # 80001000 <walk>
  if(pte == 0)
    80001112:	cd11                	beqz	a0,8000112e <kvmpa+0x46>
    panic("kvmpa");
  if((*pte & PTE_V) == 0)
    80001114:	6108                	ld	a0,0(a0)
    80001116:	00157793          	andi	a5,a0,1
    8000111a:	c395                	beqz	a5,8000113e <kvmpa+0x56>
    panic("kvmpa");
  pa = PTE2PA(*pte);
    8000111c:	8129                	srli	a0,a0,0xa
    8000111e:	0532                	slli	a0,a0,0xc
  return pa+off;
}
    80001120:	954a                	add	a0,a0,s2
    80001122:	60e2                	ld	ra,24(sp)
    80001124:	6442                	ld	s0,16(sp)
    80001126:	64a2                	ld	s1,8(sp)
    80001128:	6902                	ld	s2,0(sp)
    8000112a:	6105                	addi	sp,sp,32
    8000112c:	8082                	ret
    panic("kvmpa");
    8000112e:	00007517          	auipc	a0,0x7
    80001132:	faa50513          	addi	a0,a0,-86 # 800080d8 <digits+0x98>
    80001136:	fffff097          	auipc	ra,0xfffff
    8000113a:	412080e7          	jalr	1042(ra) # 80000548 <panic>
    panic("kvmpa");
    8000113e:	00007517          	auipc	a0,0x7
    80001142:	f9a50513          	addi	a0,a0,-102 # 800080d8 <digits+0x98>
    80001146:	fffff097          	auipc	ra,0xfffff
    8000114a:	402080e7          	jalr	1026(ra) # 80000548 <panic>

000000008000114e <mappages>:
// physical addresses starting at pa. va and size might not
// be page-aligned. Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    8000114e:	715d                	addi	sp,sp,-80
    80001150:	e486                	sd	ra,72(sp)
    80001152:	e0a2                	sd	s0,64(sp)
    80001154:	fc26                	sd	s1,56(sp)
    80001156:	f84a                	sd	s2,48(sp)
    80001158:	f44e                	sd	s3,40(sp)
    8000115a:	f052                	sd	s4,32(sp)
    8000115c:	ec56                	sd	s5,24(sp)
    8000115e:	e85a                	sd	s6,16(sp)
    80001160:	e45e                	sd	s7,8(sp)
    80001162:	0880                	addi	s0,sp,80
    80001164:	8aaa                	mv	s5,a0
    80001166:	8b3a                	mv	s6,a4
  uint64 a, last;
  pte_t *pte;

  a = PGROUNDDOWN(va);
    80001168:	777d                	lui	a4,0xfffff
    8000116a:	00e5f7b3          	and	a5,a1,a4
  last = PGROUNDDOWN(va + size - 1);
    8000116e:	167d                	addi	a2,a2,-1
    80001170:	00b609b3          	add	s3,a2,a1
    80001174:	00e9f9b3          	and	s3,s3,a4
  a = PGROUNDDOWN(va);
    80001178:	893e                	mv	s2,a5
    8000117a:	40f68a33          	sub	s4,a3,a5
    if(*pte & PTE_V)
      panic("remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    8000117e:	6b85                	lui	s7,0x1
    80001180:	012a04b3          	add	s1,s4,s2
    if((pte = walk(pagetable, a, 1)) == 0)
    80001184:	4605                	li	a2,1
    80001186:	85ca                	mv	a1,s2
    80001188:	8556                	mv	a0,s5
    8000118a:	00000097          	auipc	ra,0x0
    8000118e:	e76080e7          	jalr	-394(ra) # 80001000 <walk>
    80001192:	c51d                	beqz	a0,800011c0 <mappages+0x72>
    if(*pte & PTE_V)
    80001194:	611c                	ld	a5,0(a0)
    80001196:	8b85                	andi	a5,a5,1
    80001198:	ef81                	bnez	a5,800011b0 <mappages+0x62>
    *pte = PA2PTE(pa) | perm | PTE_V;
    8000119a:	80b1                	srli	s1,s1,0xc
    8000119c:	04aa                	slli	s1,s1,0xa
    8000119e:	0164e4b3          	or	s1,s1,s6
    800011a2:	0014e493          	ori	s1,s1,1
    800011a6:	e104                	sd	s1,0(a0)
    if(a == last)
    800011a8:	03390863          	beq	s2,s3,800011d8 <mappages+0x8a>
    a += PGSIZE;
    800011ac:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    800011ae:	bfc9                	j	80001180 <mappages+0x32>
      panic("remap");
    800011b0:	00007517          	auipc	a0,0x7
    800011b4:	f3050513          	addi	a0,a0,-208 # 800080e0 <digits+0xa0>
    800011b8:	fffff097          	auipc	ra,0xfffff
    800011bc:	390080e7          	jalr	912(ra) # 80000548 <panic>
      return -1;
    800011c0:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    800011c2:	60a6                	ld	ra,72(sp)
    800011c4:	6406                	ld	s0,64(sp)
    800011c6:	74e2                	ld	s1,56(sp)
    800011c8:	7942                	ld	s2,48(sp)
    800011ca:	79a2                	ld	s3,40(sp)
    800011cc:	7a02                	ld	s4,32(sp)
    800011ce:	6ae2                	ld	s5,24(sp)
    800011d0:	6b42                	ld	s6,16(sp)
    800011d2:	6ba2                	ld	s7,8(sp)
    800011d4:	6161                	addi	sp,sp,80
    800011d6:	8082                	ret
  return 0;
    800011d8:	4501                	li	a0,0
    800011da:	b7e5                	j	800011c2 <mappages+0x74>

00000000800011dc <kvmmap>:
{
    800011dc:	1141                	addi	sp,sp,-16
    800011de:	e406                	sd	ra,8(sp)
    800011e0:	e022                	sd	s0,0(sp)
    800011e2:	0800                	addi	s0,sp,16
    800011e4:	8736                	mv	a4,a3
  if(mappages(kernel_pagetable, va, sz, pa, perm) != 0)
    800011e6:	86ae                	mv	a3,a1
    800011e8:	85aa                	mv	a1,a0
    800011ea:	00008517          	auipc	a0,0x8
    800011ee:	e2653503          	ld	a0,-474(a0) # 80009010 <kernel_pagetable>
    800011f2:	00000097          	auipc	ra,0x0
    800011f6:	f5c080e7          	jalr	-164(ra) # 8000114e <mappages>
    800011fa:	e509                	bnez	a0,80001204 <kvmmap+0x28>
}
    800011fc:	60a2                	ld	ra,8(sp)
    800011fe:	6402                	ld	s0,0(sp)
    80001200:	0141                	addi	sp,sp,16
    80001202:	8082                	ret
    panic("kvmmap");
    80001204:	00007517          	auipc	a0,0x7
    80001208:	ee450513          	addi	a0,a0,-284 # 800080e8 <digits+0xa8>
    8000120c:	fffff097          	auipc	ra,0xfffff
    80001210:	33c080e7          	jalr	828(ra) # 80000548 <panic>

0000000080001214 <kvminit>:
{
    80001214:	1101                	addi	sp,sp,-32
    80001216:	ec06                	sd	ra,24(sp)
    80001218:	e822                	sd	s0,16(sp)
    8000121a:	e426                	sd	s1,8(sp)
    8000121c:	1000                	addi	s0,sp,32
  kernel_pagetable = (pagetable_t) kalloc();
    8000121e:	00000097          	auipc	ra,0x0
    80001222:	902080e7          	jalr	-1790(ra) # 80000b20 <kalloc>
    80001226:	00008797          	auipc	a5,0x8
    8000122a:	dea7b523          	sd	a0,-534(a5) # 80009010 <kernel_pagetable>
  memset(kernel_pagetable, 0, PGSIZE);
    8000122e:	6605                	lui	a2,0x1
    80001230:	4581                	li	a1,0
    80001232:	00000097          	auipc	ra,0x0
    80001236:	ada080e7          	jalr	-1318(ra) # 80000d0c <memset>
  kvmmap(UART0, UART0, PGSIZE, PTE_R | PTE_W);
    8000123a:	4699                	li	a3,6
    8000123c:	6605                	lui	a2,0x1
    8000123e:	100005b7          	lui	a1,0x10000
    80001242:	10000537          	lui	a0,0x10000
    80001246:	00000097          	auipc	ra,0x0
    8000124a:	f96080e7          	jalr	-106(ra) # 800011dc <kvmmap>
  kvmmap(VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    8000124e:	4699                	li	a3,6
    80001250:	6605                	lui	a2,0x1
    80001252:	100015b7          	lui	a1,0x10001
    80001256:	10001537          	lui	a0,0x10001
    8000125a:	00000097          	auipc	ra,0x0
    8000125e:	f82080e7          	jalr	-126(ra) # 800011dc <kvmmap>
  kvmmap(CLINT, CLINT, 0x10000, PTE_R | PTE_W);
    80001262:	4699                	li	a3,6
    80001264:	6641                	lui	a2,0x10
    80001266:	020005b7          	lui	a1,0x2000
    8000126a:	02000537          	lui	a0,0x2000
    8000126e:	00000097          	auipc	ra,0x0
    80001272:	f6e080e7          	jalr	-146(ra) # 800011dc <kvmmap>
  kvmmap(PLIC, PLIC, 0x400000, PTE_R | PTE_W);
    80001276:	4699                	li	a3,6
    80001278:	00400637          	lui	a2,0x400
    8000127c:	0c0005b7          	lui	a1,0xc000
    80001280:	0c000537          	lui	a0,0xc000
    80001284:	00000097          	auipc	ra,0x0
    80001288:	f58080e7          	jalr	-168(ra) # 800011dc <kvmmap>
  kvmmap(KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    8000128c:	00007497          	auipc	s1,0x7
    80001290:	d7448493          	addi	s1,s1,-652 # 80008000 <etext>
    80001294:	46a9                	li	a3,10
    80001296:	80007617          	auipc	a2,0x80007
    8000129a:	d6a60613          	addi	a2,a2,-662 # 8000 <_entry-0x7fff8000>
    8000129e:	4585                	li	a1,1
    800012a0:	05fe                	slli	a1,a1,0x1f
    800012a2:	852e                	mv	a0,a1
    800012a4:	00000097          	auipc	ra,0x0
    800012a8:	f38080e7          	jalr	-200(ra) # 800011dc <kvmmap>
  kvmmap((uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    800012ac:	4699                	li	a3,6
    800012ae:	4645                	li	a2,17
    800012b0:	066e                	slli	a2,a2,0x1b
    800012b2:	8e05                	sub	a2,a2,s1
    800012b4:	85a6                	mv	a1,s1
    800012b6:	8526                	mv	a0,s1
    800012b8:	00000097          	auipc	ra,0x0
    800012bc:	f24080e7          	jalr	-220(ra) # 800011dc <kvmmap>
  kvmmap(TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    800012c0:	46a9                	li	a3,10
    800012c2:	6605                	lui	a2,0x1
    800012c4:	00006597          	auipc	a1,0x6
    800012c8:	d3c58593          	addi	a1,a1,-708 # 80007000 <_trampoline>
    800012cc:	04000537          	lui	a0,0x4000
    800012d0:	157d                	addi	a0,a0,-1
    800012d2:	0532                	slli	a0,a0,0xc
    800012d4:	00000097          	auipc	ra,0x0
    800012d8:	f08080e7          	jalr	-248(ra) # 800011dc <kvmmap>
}
    800012dc:	60e2                	ld	ra,24(sp)
    800012de:	6442                	ld	s0,16(sp)
    800012e0:	64a2                	ld	s1,8(sp)
    800012e2:	6105                	addi	sp,sp,32
    800012e4:	8082                	ret

00000000800012e6 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. The mappings must exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    800012e6:	715d                	addi	sp,sp,-80
    800012e8:	e486                	sd	ra,72(sp)
    800012ea:	e0a2                	sd	s0,64(sp)
    800012ec:	fc26                	sd	s1,56(sp)
    800012ee:	f84a                	sd	s2,48(sp)
    800012f0:	f44e                	sd	s3,40(sp)
    800012f2:	f052                	sd	s4,32(sp)
    800012f4:	ec56                	sd	s5,24(sp)
    800012f6:	e85a                	sd	s6,16(sp)
    800012f8:	e45e                	sd	s7,8(sp)
    800012fa:	0880                	addi	s0,sp,80
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    800012fc:	03459793          	slli	a5,a1,0x34
    80001300:	e795                	bnez	a5,8000132c <uvmunmap+0x46>
    80001302:	8a2a                	mv	s4,a0
    80001304:	892e                	mv	s2,a1
    80001306:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001308:	0632                	slli	a2,a2,0xc
    8000130a:	00b609b3          	add	s3,a2,a1
    if((pte = walk(pagetable, a, 0)) == 0)
      panic("uvmunmap: walk");
    if((*pte & PTE_V) == 0)
      panic("uvmunmap: not mapped");
    if(PTE_FLAGS(*pte) == PTE_V)
    8000130e:	4b85                	li	s7,1
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001310:	6b05                	lui	s6,0x1
    80001312:	0735e863          	bltu	a1,s3,80001382 <uvmunmap+0x9c>
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
  }
}
    80001316:	60a6                	ld	ra,72(sp)
    80001318:	6406                	ld	s0,64(sp)
    8000131a:	74e2                	ld	s1,56(sp)
    8000131c:	7942                	ld	s2,48(sp)
    8000131e:	79a2                	ld	s3,40(sp)
    80001320:	7a02                	ld	s4,32(sp)
    80001322:	6ae2                	ld	s5,24(sp)
    80001324:	6b42                	ld	s6,16(sp)
    80001326:	6ba2                	ld	s7,8(sp)
    80001328:	6161                	addi	sp,sp,80
    8000132a:	8082                	ret
    panic("uvmunmap: not aligned");
    8000132c:	00007517          	auipc	a0,0x7
    80001330:	dc450513          	addi	a0,a0,-572 # 800080f0 <digits+0xb0>
    80001334:	fffff097          	auipc	ra,0xfffff
    80001338:	214080e7          	jalr	532(ra) # 80000548 <panic>
      panic("uvmunmap: walk");
    8000133c:	00007517          	auipc	a0,0x7
    80001340:	dcc50513          	addi	a0,a0,-564 # 80008108 <digits+0xc8>
    80001344:	fffff097          	auipc	ra,0xfffff
    80001348:	204080e7          	jalr	516(ra) # 80000548 <panic>
      panic("uvmunmap: not mapped");
    8000134c:	00007517          	auipc	a0,0x7
    80001350:	dcc50513          	addi	a0,a0,-564 # 80008118 <digits+0xd8>
    80001354:	fffff097          	auipc	ra,0xfffff
    80001358:	1f4080e7          	jalr	500(ra) # 80000548 <panic>
      panic("uvmunmap: not a leaf");
    8000135c:	00007517          	auipc	a0,0x7
    80001360:	dd450513          	addi	a0,a0,-556 # 80008130 <digits+0xf0>
    80001364:	fffff097          	auipc	ra,0xfffff
    80001368:	1e4080e7          	jalr	484(ra) # 80000548 <panic>
      uint64 pa = PTE2PA(*pte);
    8000136c:	8129                	srli	a0,a0,0xa
      kfree((void*)pa);
    8000136e:	0532                	slli	a0,a0,0xc
    80001370:	fffff097          	auipc	ra,0xfffff
    80001374:	6b4080e7          	jalr	1716(ra) # 80000a24 <kfree>
    *pte = 0;
    80001378:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    8000137c:	995a                	add	s2,s2,s6
    8000137e:	f9397ce3          	bgeu	s2,s3,80001316 <uvmunmap+0x30>
    if((pte = walk(pagetable, a, 0)) == 0)
    80001382:	4601                	li	a2,0
    80001384:	85ca                	mv	a1,s2
    80001386:	8552                	mv	a0,s4
    80001388:	00000097          	auipc	ra,0x0
    8000138c:	c78080e7          	jalr	-904(ra) # 80001000 <walk>
    80001390:	84aa                	mv	s1,a0
    80001392:	d54d                	beqz	a0,8000133c <uvmunmap+0x56>
    if((*pte & PTE_V) == 0)
    80001394:	6108                	ld	a0,0(a0)
    80001396:	00157793          	andi	a5,a0,1
    8000139a:	dbcd                	beqz	a5,8000134c <uvmunmap+0x66>
    if(PTE_FLAGS(*pte) == PTE_V)
    8000139c:	3ff57793          	andi	a5,a0,1023
    800013a0:	fb778ee3          	beq	a5,s7,8000135c <uvmunmap+0x76>
    if(do_free){
    800013a4:	fc0a8ae3          	beqz	s5,80001378 <uvmunmap+0x92>
    800013a8:	b7d1                	j	8000136c <uvmunmap+0x86>

00000000800013aa <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    800013aa:	1101                	addi	sp,sp,-32
    800013ac:	ec06                	sd	ra,24(sp)
    800013ae:	e822                	sd	s0,16(sp)
    800013b0:	e426                	sd	s1,8(sp)
    800013b2:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    800013b4:	fffff097          	auipc	ra,0xfffff
    800013b8:	76c080e7          	jalr	1900(ra) # 80000b20 <kalloc>
    800013bc:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800013be:	c519                	beqz	a0,800013cc <uvmcreate+0x22>
    return 0;
  memset(pagetable, 0, PGSIZE);
    800013c0:	6605                	lui	a2,0x1
    800013c2:	4581                	li	a1,0
    800013c4:	00000097          	auipc	ra,0x0
    800013c8:	948080e7          	jalr	-1720(ra) # 80000d0c <memset>
  return pagetable;
}
    800013cc:	8526                	mv	a0,s1
    800013ce:	60e2                	ld	ra,24(sp)
    800013d0:	6442                	ld	s0,16(sp)
    800013d2:	64a2                	ld	s1,8(sp)
    800013d4:	6105                	addi	sp,sp,32
    800013d6:	8082                	ret

00000000800013d8 <uvminit>:
// Load the user initcode into address 0 of pagetable,
// for the very first process.
// sz must be less than a page.
void
uvminit(pagetable_t pagetable, uchar *src, uint sz)
{
    800013d8:	7179                	addi	sp,sp,-48
    800013da:	f406                	sd	ra,40(sp)
    800013dc:	f022                	sd	s0,32(sp)
    800013de:	ec26                	sd	s1,24(sp)
    800013e0:	e84a                	sd	s2,16(sp)
    800013e2:	e44e                	sd	s3,8(sp)
    800013e4:	e052                	sd	s4,0(sp)
    800013e6:	1800                	addi	s0,sp,48
  char *mem;

  if(sz >= PGSIZE)
    800013e8:	6785                	lui	a5,0x1
    800013ea:	04f67863          	bgeu	a2,a5,8000143a <uvminit+0x62>
    800013ee:	8a2a                	mv	s4,a0
    800013f0:	89ae                	mv	s3,a1
    800013f2:	84b2                	mv	s1,a2
    panic("inituvm: more than a page");
  mem = kalloc();
    800013f4:	fffff097          	auipc	ra,0xfffff
    800013f8:	72c080e7          	jalr	1836(ra) # 80000b20 <kalloc>
    800013fc:	892a                	mv	s2,a0
  memset(mem, 0, PGSIZE);
    800013fe:	6605                	lui	a2,0x1
    80001400:	4581                	li	a1,0
    80001402:	00000097          	auipc	ra,0x0
    80001406:	90a080e7          	jalr	-1782(ra) # 80000d0c <memset>
  mappages(pagetable, 0, PGSIZE, (uint64)mem, PTE_W|PTE_R|PTE_X|PTE_U);
    8000140a:	4779                	li	a4,30
    8000140c:	86ca                	mv	a3,s2
    8000140e:	6605                	lui	a2,0x1
    80001410:	4581                	li	a1,0
    80001412:	8552                	mv	a0,s4
    80001414:	00000097          	auipc	ra,0x0
    80001418:	d3a080e7          	jalr	-710(ra) # 8000114e <mappages>
  memmove(mem, src, sz);
    8000141c:	8626                	mv	a2,s1
    8000141e:	85ce                	mv	a1,s3
    80001420:	854a                	mv	a0,s2
    80001422:	00000097          	auipc	ra,0x0
    80001426:	94a080e7          	jalr	-1718(ra) # 80000d6c <memmove>
}
    8000142a:	70a2                	ld	ra,40(sp)
    8000142c:	7402                	ld	s0,32(sp)
    8000142e:	64e2                	ld	s1,24(sp)
    80001430:	6942                	ld	s2,16(sp)
    80001432:	69a2                	ld	s3,8(sp)
    80001434:	6a02                	ld	s4,0(sp)
    80001436:	6145                	addi	sp,sp,48
    80001438:	8082                	ret
    panic("inituvm: more than a page");
    8000143a:	00007517          	auipc	a0,0x7
    8000143e:	d0e50513          	addi	a0,a0,-754 # 80008148 <digits+0x108>
    80001442:	fffff097          	auipc	ra,0xfffff
    80001446:	106080e7          	jalr	262(ra) # 80000548 <panic>

000000008000144a <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    8000144a:	1101                	addi	sp,sp,-32
    8000144c:	ec06                	sd	ra,24(sp)
    8000144e:	e822                	sd	s0,16(sp)
    80001450:	e426                	sd	s1,8(sp)
    80001452:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    80001454:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    80001456:	00b67d63          	bgeu	a2,a1,80001470 <uvmdealloc+0x26>
    8000145a:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    8000145c:	6785                	lui	a5,0x1
    8000145e:	17fd                	addi	a5,a5,-1
    80001460:	00f60733          	add	a4,a2,a5
    80001464:	767d                	lui	a2,0xfffff
    80001466:	8f71                	and	a4,a4,a2
    80001468:	97ae                	add	a5,a5,a1
    8000146a:	8ff1                	and	a5,a5,a2
    8000146c:	00f76863          	bltu	a4,a5,8000147c <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    80001470:	8526                	mv	a0,s1
    80001472:	60e2                	ld	ra,24(sp)
    80001474:	6442                	ld	s0,16(sp)
    80001476:	64a2                	ld	s1,8(sp)
    80001478:	6105                	addi	sp,sp,32
    8000147a:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    8000147c:	8f99                	sub	a5,a5,a4
    8000147e:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    80001480:	4685                	li	a3,1
    80001482:	0007861b          	sext.w	a2,a5
    80001486:	85ba                	mv	a1,a4
    80001488:	00000097          	auipc	ra,0x0
    8000148c:	e5e080e7          	jalr	-418(ra) # 800012e6 <uvmunmap>
    80001490:	b7c5                	j	80001470 <uvmdealloc+0x26>

0000000080001492 <uvmalloc>:
  if(newsz < oldsz)
    80001492:	0ab66163          	bltu	a2,a1,80001534 <uvmalloc+0xa2>
{
    80001496:	7139                	addi	sp,sp,-64
    80001498:	fc06                	sd	ra,56(sp)
    8000149a:	f822                	sd	s0,48(sp)
    8000149c:	f426                	sd	s1,40(sp)
    8000149e:	f04a                	sd	s2,32(sp)
    800014a0:	ec4e                	sd	s3,24(sp)
    800014a2:	e852                	sd	s4,16(sp)
    800014a4:	e456                	sd	s5,8(sp)
    800014a6:	0080                	addi	s0,sp,64
    800014a8:	8aaa                	mv	s5,a0
    800014aa:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    800014ac:	6985                	lui	s3,0x1
    800014ae:	19fd                	addi	s3,s3,-1
    800014b0:	95ce                	add	a1,a1,s3
    800014b2:	79fd                	lui	s3,0xfffff
    800014b4:	0135f9b3          	and	s3,a1,s3
  for(a = oldsz; a < newsz; a += PGSIZE){
    800014b8:	08c9f063          	bgeu	s3,a2,80001538 <uvmalloc+0xa6>
    800014bc:	894e                	mv	s2,s3
    mem = kalloc();
    800014be:	fffff097          	auipc	ra,0xfffff
    800014c2:	662080e7          	jalr	1634(ra) # 80000b20 <kalloc>
    800014c6:	84aa                	mv	s1,a0
    if(mem == 0){
    800014c8:	c51d                	beqz	a0,800014f6 <uvmalloc+0x64>
    memset(mem, 0, PGSIZE);
    800014ca:	6605                	lui	a2,0x1
    800014cc:	4581                	li	a1,0
    800014ce:	00000097          	auipc	ra,0x0
    800014d2:	83e080e7          	jalr	-1986(ra) # 80000d0c <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_W|PTE_X|PTE_R|PTE_U) != 0){
    800014d6:	4779                	li	a4,30
    800014d8:	86a6                	mv	a3,s1
    800014da:	6605                	lui	a2,0x1
    800014dc:	85ca                	mv	a1,s2
    800014de:	8556                	mv	a0,s5
    800014e0:	00000097          	auipc	ra,0x0
    800014e4:	c6e080e7          	jalr	-914(ra) # 8000114e <mappages>
    800014e8:	e905                	bnez	a0,80001518 <uvmalloc+0x86>
  for(a = oldsz; a < newsz; a += PGSIZE){
    800014ea:	6785                	lui	a5,0x1
    800014ec:	993e                	add	s2,s2,a5
    800014ee:	fd4968e3          	bltu	s2,s4,800014be <uvmalloc+0x2c>
  return newsz;
    800014f2:	8552                	mv	a0,s4
    800014f4:	a809                	j	80001506 <uvmalloc+0x74>
      uvmdealloc(pagetable, a, oldsz);
    800014f6:	864e                	mv	a2,s3
    800014f8:	85ca                	mv	a1,s2
    800014fa:	8556                	mv	a0,s5
    800014fc:	00000097          	auipc	ra,0x0
    80001500:	f4e080e7          	jalr	-178(ra) # 8000144a <uvmdealloc>
      return 0;
    80001504:	4501                	li	a0,0
}
    80001506:	70e2                	ld	ra,56(sp)
    80001508:	7442                	ld	s0,48(sp)
    8000150a:	74a2                	ld	s1,40(sp)
    8000150c:	7902                	ld	s2,32(sp)
    8000150e:	69e2                	ld	s3,24(sp)
    80001510:	6a42                	ld	s4,16(sp)
    80001512:	6aa2                	ld	s5,8(sp)
    80001514:	6121                	addi	sp,sp,64
    80001516:	8082                	ret
      kfree(mem);
    80001518:	8526                	mv	a0,s1
    8000151a:	fffff097          	auipc	ra,0xfffff
    8000151e:	50a080e7          	jalr	1290(ra) # 80000a24 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001522:	864e                	mv	a2,s3
    80001524:	85ca                	mv	a1,s2
    80001526:	8556                	mv	a0,s5
    80001528:	00000097          	auipc	ra,0x0
    8000152c:	f22080e7          	jalr	-222(ra) # 8000144a <uvmdealloc>
      return 0;
    80001530:	4501                	li	a0,0
    80001532:	bfd1                	j	80001506 <uvmalloc+0x74>
    return oldsz;
    80001534:	852e                	mv	a0,a1
}
    80001536:	8082                	ret
  return newsz;
    80001538:	8532                	mv	a0,a2
    8000153a:	b7f1                	j	80001506 <uvmalloc+0x74>

000000008000153c <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    8000153c:	7179                	addi	sp,sp,-48
    8000153e:	f406                	sd	ra,40(sp)
    80001540:	f022                	sd	s0,32(sp)
    80001542:	ec26                	sd	s1,24(sp)
    80001544:	e84a                	sd	s2,16(sp)
    80001546:	e44e                	sd	s3,8(sp)
    80001548:	e052                	sd	s4,0(sp)
    8000154a:	1800                	addi	s0,sp,48
    8000154c:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    8000154e:	84aa                	mv	s1,a0
    80001550:	6905                	lui	s2,0x1
    80001552:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    80001554:	4985                	li	s3,1
    80001556:	a821                	j	8000156e <freewalk+0x32>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    80001558:	8129                	srli	a0,a0,0xa
      freewalk((pagetable_t)child);
    8000155a:	0532                	slli	a0,a0,0xc
    8000155c:	00000097          	auipc	ra,0x0
    80001560:	fe0080e7          	jalr	-32(ra) # 8000153c <freewalk>
      pagetable[i] = 0;
    80001564:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    80001568:	04a1                	addi	s1,s1,8
    8000156a:	03248163          	beq	s1,s2,8000158c <freewalk+0x50>
    pte_t pte = pagetable[i];
    8000156e:	6088                	ld	a0,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    80001570:	00f57793          	andi	a5,a0,15
    80001574:	ff3782e3          	beq	a5,s3,80001558 <freewalk+0x1c>
    } else if(pte & PTE_V){
    80001578:	8905                	andi	a0,a0,1
    8000157a:	d57d                	beqz	a0,80001568 <freewalk+0x2c>
      panic("freewalk: leaf");
    8000157c:	00007517          	auipc	a0,0x7
    80001580:	bec50513          	addi	a0,a0,-1044 # 80008168 <digits+0x128>
    80001584:	fffff097          	auipc	ra,0xfffff
    80001588:	fc4080e7          	jalr	-60(ra) # 80000548 <panic>
    }
  }
  kfree((void*)pagetable);
    8000158c:	8552                	mv	a0,s4
    8000158e:	fffff097          	auipc	ra,0xfffff
    80001592:	496080e7          	jalr	1174(ra) # 80000a24 <kfree>
}
    80001596:	70a2                	ld	ra,40(sp)
    80001598:	7402                	ld	s0,32(sp)
    8000159a:	64e2                	ld	s1,24(sp)
    8000159c:	6942                	ld	s2,16(sp)
    8000159e:	69a2                	ld	s3,8(sp)
    800015a0:	6a02                	ld	s4,0(sp)
    800015a2:	6145                	addi	sp,sp,48
    800015a4:	8082                	ret

00000000800015a6 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    800015a6:	1101                	addi	sp,sp,-32
    800015a8:	ec06                	sd	ra,24(sp)
    800015aa:	e822                	sd	s0,16(sp)
    800015ac:	e426                	sd	s1,8(sp)
    800015ae:	1000                	addi	s0,sp,32
    800015b0:	84aa                	mv	s1,a0
  if(sz > 0)
    800015b2:	e999                	bnez	a1,800015c8 <uvmfree+0x22>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    800015b4:	8526                	mv	a0,s1
    800015b6:	00000097          	auipc	ra,0x0
    800015ba:	f86080e7          	jalr	-122(ra) # 8000153c <freewalk>
}
    800015be:	60e2                	ld	ra,24(sp)
    800015c0:	6442                	ld	s0,16(sp)
    800015c2:	64a2                	ld	s1,8(sp)
    800015c4:	6105                	addi	sp,sp,32
    800015c6:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    800015c8:	6605                	lui	a2,0x1
    800015ca:	167d                	addi	a2,a2,-1
    800015cc:	962e                	add	a2,a2,a1
    800015ce:	4685                	li	a3,1
    800015d0:	8231                	srli	a2,a2,0xc
    800015d2:	4581                	li	a1,0
    800015d4:	00000097          	auipc	ra,0x0
    800015d8:	d12080e7          	jalr	-750(ra) # 800012e6 <uvmunmap>
    800015dc:	bfe1                	j	800015b4 <uvmfree+0xe>

00000000800015de <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    800015de:	c679                	beqz	a2,800016ac <uvmcopy+0xce>
{
    800015e0:	715d                	addi	sp,sp,-80
    800015e2:	e486                	sd	ra,72(sp)
    800015e4:	e0a2                	sd	s0,64(sp)
    800015e6:	fc26                	sd	s1,56(sp)
    800015e8:	f84a                	sd	s2,48(sp)
    800015ea:	f44e                	sd	s3,40(sp)
    800015ec:	f052                	sd	s4,32(sp)
    800015ee:	ec56                	sd	s5,24(sp)
    800015f0:	e85a                	sd	s6,16(sp)
    800015f2:	e45e                	sd	s7,8(sp)
    800015f4:	0880                	addi	s0,sp,80
    800015f6:	8b2a                	mv	s6,a0
    800015f8:	8aae                	mv	s5,a1
    800015fa:	8a32                	mv	s4,a2
  for(i = 0; i < sz; i += PGSIZE){
    800015fc:	4981                	li	s3,0
    if((pte = walk(old, i, 0)) == 0)
    800015fe:	4601                	li	a2,0
    80001600:	85ce                	mv	a1,s3
    80001602:	855a                	mv	a0,s6
    80001604:	00000097          	auipc	ra,0x0
    80001608:	9fc080e7          	jalr	-1540(ra) # 80001000 <walk>
    8000160c:	c531                	beqz	a0,80001658 <uvmcopy+0x7a>
      panic("uvmcopy: pte should exist");
    if((*pte & PTE_V) == 0)
    8000160e:	6118                	ld	a4,0(a0)
    80001610:	00177793          	andi	a5,a4,1
    80001614:	cbb1                	beqz	a5,80001668 <uvmcopy+0x8a>
      panic("uvmcopy: page not present");
    pa = PTE2PA(*pte);
    80001616:	00a75593          	srli	a1,a4,0xa
    8000161a:	00c59b93          	slli	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    8000161e:	3ff77493          	andi	s1,a4,1023
    if((mem = kalloc()) == 0)
    80001622:	fffff097          	auipc	ra,0xfffff
    80001626:	4fe080e7          	jalr	1278(ra) # 80000b20 <kalloc>
    8000162a:	892a                	mv	s2,a0
    8000162c:	c939                	beqz	a0,80001682 <uvmcopy+0xa4>
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    8000162e:	6605                	lui	a2,0x1
    80001630:	85de                	mv	a1,s7
    80001632:	fffff097          	auipc	ra,0xfffff
    80001636:	73a080e7          	jalr	1850(ra) # 80000d6c <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    8000163a:	8726                	mv	a4,s1
    8000163c:	86ca                	mv	a3,s2
    8000163e:	6605                	lui	a2,0x1
    80001640:	85ce                	mv	a1,s3
    80001642:	8556                	mv	a0,s5
    80001644:	00000097          	auipc	ra,0x0
    80001648:	b0a080e7          	jalr	-1270(ra) # 8000114e <mappages>
    8000164c:	e515                	bnez	a0,80001678 <uvmcopy+0x9a>
  for(i = 0; i < sz; i += PGSIZE){
    8000164e:	6785                	lui	a5,0x1
    80001650:	99be                	add	s3,s3,a5
    80001652:	fb49e6e3          	bltu	s3,s4,800015fe <uvmcopy+0x20>
    80001656:	a081                	j	80001696 <uvmcopy+0xb8>
      panic("uvmcopy: pte should exist");
    80001658:	00007517          	auipc	a0,0x7
    8000165c:	b2050513          	addi	a0,a0,-1248 # 80008178 <digits+0x138>
    80001660:	fffff097          	auipc	ra,0xfffff
    80001664:	ee8080e7          	jalr	-280(ra) # 80000548 <panic>
      panic("uvmcopy: page not present");
    80001668:	00007517          	auipc	a0,0x7
    8000166c:	b3050513          	addi	a0,a0,-1232 # 80008198 <digits+0x158>
    80001670:	fffff097          	auipc	ra,0xfffff
    80001674:	ed8080e7          	jalr	-296(ra) # 80000548 <panic>
      kfree(mem);
    80001678:	854a                	mv	a0,s2
    8000167a:	fffff097          	auipc	ra,0xfffff
    8000167e:	3aa080e7          	jalr	938(ra) # 80000a24 <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80001682:	4685                	li	a3,1
    80001684:	00c9d613          	srli	a2,s3,0xc
    80001688:	4581                	li	a1,0
    8000168a:	8556                	mv	a0,s5
    8000168c:	00000097          	auipc	ra,0x0
    80001690:	c5a080e7          	jalr	-934(ra) # 800012e6 <uvmunmap>
  return -1;
    80001694:	557d                	li	a0,-1
}
    80001696:	60a6                	ld	ra,72(sp)
    80001698:	6406                	ld	s0,64(sp)
    8000169a:	74e2                	ld	s1,56(sp)
    8000169c:	7942                	ld	s2,48(sp)
    8000169e:	79a2                	ld	s3,40(sp)
    800016a0:	7a02                	ld	s4,32(sp)
    800016a2:	6ae2                	ld	s5,24(sp)
    800016a4:	6b42                	ld	s6,16(sp)
    800016a6:	6ba2                	ld	s7,8(sp)
    800016a8:	6161                	addi	sp,sp,80
    800016aa:	8082                	ret
  return 0;
    800016ac:	4501                	li	a0,0
}
    800016ae:	8082                	ret

00000000800016b0 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800016b0:	1141                	addi	sp,sp,-16
    800016b2:	e406                	sd	ra,8(sp)
    800016b4:	e022                	sd	s0,0(sp)
    800016b6:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    800016b8:	4601                	li	a2,0
    800016ba:	00000097          	auipc	ra,0x0
    800016be:	946080e7          	jalr	-1722(ra) # 80001000 <walk>
  if(pte == 0)
    800016c2:	c901                	beqz	a0,800016d2 <uvmclear+0x22>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800016c4:	611c                	ld	a5,0(a0)
    800016c6:	9bbd                	andi	a5,a5,-17
    800016c8:	e11c                	sd	a5,0(a0)
}
    800016ca:	60a2                	ld	ra,8(sp)
    800016cc:	6402                	ld	s0,0(sp)
    800016ce:	0141                	addi	sp,sp,16
    800016d0:	8082                	ret
    panic("uvmclear");
    800016d2:	00007517          	auipc	a0,0x7
    800016d6:	ae650513          	addi	a0,a0,-1306 # 800081b8 <digits+0x178>
    800016da:	fffff097          	auipc	ra,0xfffff
    800016de:	e6e080e7          	jalr	-402(ra) # 80000548 <panic>

00000000800016e2 <copyout>:
int
copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    800016e2:	c6bd                	beqz	a3,80001750 <copyout+0x6e>
{
    800016e4:	715d                	addi	sp,sp,-80
    800016e6:	e486                	sd	ra,72(sp)
    800016e8:	e0a2                	sd	s0,64(sp)
    800016ea:	fc26                	sd	s1,56(sp)
    800016ec:	f84a                	sd	s2,48(sp)
    800016ee:	f44e                	sd	s3,40(sp)
    800016f0:	f052                	sd	s4,32(sp)
    800016f2:	ec56                	sd	s5,24(sp)
    800016f4:	e85a                	sd	s6,16(sp)
    800016f6:	e45e                	sd	s7,8(sp)
    800016f8:	e062                	sd	s8,0(sp)
    800016fa:	0880                	addi	s0,sp,80
    800016fc:	8b2a                	mv	s6,a0
    800016fe:	8c2e                	mv	s8,a1
    80001700:	8a32                	mv	s4,a2
    80001702:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(dstva);
    80001704:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (dstva - va0);
    80001706:	6a85                	lui	s5,0x1
    80001708:	a015                	j	8000172c <copyout+0x4a>
    if(n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    8000170a:	9562                	add	a0,a0,s8
    8000170c:	0004861b          	sext.w	a2,s1
    80001710:	85d2                	mv	a1,s4
    80001712:	41250533          	sub	a0,a0,s2
    80001716:	fffff097          	auipc	ra,0xfffff
    8000171a:	656080e7          	jalr	1622(ra) # 80000d6c <memmove>

    len -= n;
    8000171e:	409989b3          	sub	s3,s3,s1
    src += n;
    80001722:	9a26                	add	s4,s4,s1
    dstva = va0 + PGSIZE;
    80001724:	01590c33          	add	s8,s2,s5
  while(len > 0){
    80001728:	02098263          	beqz	s3,8000174c <copyout+0x6a>
    va0 = PGROUNDDOWN(dstva);
    8000172c:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    80001730:	85ca                	mv	a1,s2
    80001732:	855a                	mv	a0,s6
    80001734:	00000097          	auipc	ra,0x0
    80001738:	972080e7          	jalr	-1678(ra) # 800010a6 <walkaddr>
    if(pa0 == 0)
    8000173c:	cd01                	beqz	a0,80001754 <copyout+0x72>
    n = PGSIZE - (dstva - va0);
    8000173e:	418904b3          	sub	s1,s2,s8
    80001742:	94d6                	add	s1,s1,s5
    if(n > len)
    80001744:	fc99f3e3          	bgeu	s3,s1,8000170a <copyout+0x28>
    80001748:	84ce                	mv	s1,s3
    8000174a:	b7c1                	j	8000170a <copyout+0x28>
  }
  return 0;
    8000174c:	4501                	li	a0,0
    8000174e:	a021                	j	80001756 <copyout+0x74>
    80001750:	4501                	li	a0,0
}
    80001752:	8082                	ret
      return -1;
    80001754:	557d                	li	a0,-1
}
    80001756:	60a6                	ld	ra,72(sp)
    80001758:	6406                	ld	s0,64(sp)
    8000175a:	74e2                	ld	s1,56(sp)
    8000175c:	7942                	ld	s2,48(sp)
    8000175e:	79a2                	ld	s3,40(sp)
    80001760:	7a02                	ld	s4,32(sp)
    80001762:	6ae2                	ld	s5,24(sp)
    80001764:	6b42                	ld	s6,16(sp)
    80001766:	6ba2                	ld	s7,8(sp)
    80001768:	6c02                	ld	s8,0(sp)
    8000176a:	6161                	addi	sp,sp,80
    8000176c:	8082                	ret

000000008000176e <copyin>:
// Copy from user to kernel.
// Copy len bytes to dst from virtual address srcva in a given page table.
// Return 0 on success, -1 on error.
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
    8000176e:	1141                	addi	sp,sp,-16
    80001770:	e406                	sd	ra,8(sp)
    80001772:	e022                	sd	s0,0(sp)
    80001774:	0800                	addi	s0,sp,16
    dst += n;
    srcva = va0 + PGSIZE;
  }
  return 0;
  */
   return copyin_new(pagetable, dst, srcva, len);
    80001776:	00005097          	auipc	ra,0x5
    8000177a:	dda080e7          	jalr	-550(ra) # 80006550 <copyin_new>
}
    8000177e:	60a2                	ld	ra,8(sp)
    80001780:	6402                	ld	s0,0(sp)
    80001782:	0141                	addi	sp,sp,16
    80001784:	8082                	ret

0000000080001786 <copyinstr>:
// Copy bytes to dst from virtual address srcva in a given page table,
// until a '\0', or max.
// Return 0 on success, -1 on error.
int
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
    80001786:	1141                	addi	sp,sp,-16
    80001788:	e406                	sd	ra,8(sp)
    8000178a:	e022                	sd	s0,0(sp)
    8000178c:	0800                	addi	s0,sp,16
  if(got_null){
    return 0;
  } else {
    return -1;
  */
  return copyinstr_new(pagetable, dst, srcva, max);
    8000178e:	00005097          	auipc	ra,0x5
    80001792:	e2a080e7          	jalr	-470(ra) # 800065b8 <copyinstr_new>
  
}
    80001796:	60a2                	ld	ra,8(sp)
    80001798:	6402                	ld	s0,0(sp)
    8000179a:	0141                	addi	sp,sp,16
    8000179c:	8082                	ret

000000008000179e <_vmprintf>:
//Lab3: page tables
// pagetable：所要打印的页表，level：页表的层级
void
_vmprintf(pagetable_t pagetable, int level){    
    8000179e:	7159                	addi	sp,sp,-112
    800017a0:	f486                	sd	ra,104(sp)
    800017a2:	f0a2                	sd	s0,96(sp)
    800017a4:	eca6                	sd	s1,88(sp)
    800017a6:	e8ca                	sd	s2,80(sp)
    800017a8:	e4ce                	sd	s3,72(sp)
    800017aa:	e0d2                	sd	s4,64(sp)
    800017ac:	fc56                	sd	s5,56(sp)
    800017ae:	f85a                	sd	s6,48(sp)
    800017b0:	f45e                	sd	s7,40(sp)
    800017b2:	f062                	sd	s8,32(sp)
    800017b4:	ec66                	sd	s9,24(sp)
    800017b6:	e86a                	sd	s10,16(sp)
    800017b8:	e46e                	sd	s11,8(sp)
    800017ba:	1880                	addi	s0,sp,112
    800017bc:	8aae                	mv	s5,a1
  for(int i = 0; i < 512; i++){
    800017be:	8a2a                	mv	s4,a0
    800017c0:	4981                	li	s3,0
    pte_t pte = pagetable[i];
    if(pte & PTE_V){                  //判断页表是否有效
      for(int j = 0; j < level; j++){
    800017c2:	4d01                	li	s10,0
        if(j)
          printf(" ");
        printf("..");
    800017c4:	00007b17          	auipc	s6,0x7
    800017c8:	a0cb0b13          	addi	s6,s6,-1524 # 800081d0 <digits+0x190>
          printf(" ");
    800017cc:	00007b97          	auipc	s7,0x7
    800017d0:	9fcb8b93          	addi	s7,s7,-1540 # 800081c8 <digits+0x188>
      }

      uint64 child = PTE2PA(pte);
      printf("%d: pte %p pa %p\n", i, pte, child);
    800017d4:	00007c97          	auipc	s9,0x7
    800017d8:	a04c8c93          	addi	s9,s9,-1532 # 800081d8 <digits+0x198>
      if((pte & (PTE_R | PTE_W | PTE_X)) == 0){  //判断是否不在最后一层。
        // this PTE points to a lower-level page table.
        _vmprintf((pagetable_t)child, level+1);
    800017dc:	00158d9b          	addiw	s11,a1,1
  for(int i = 0; i < 512; i++){
    800017e0:	20000c13          	li	s8,512
    800017e4:	a099                	j	8000182a <_vmprintf+0x8c>
          printf(" ");
    800017e6:	855e                	mv	a0,s7
    800017e8:	fffff097          	auipc	ra,0xfffff
    800017ec:	daa080e7          	jalr	-598(ra) # 80000592 <printf>
        printf("..");
    800017f0:	855a                	mv	a0,s6
    800017f2:	fffff097          	auipc	ra,0xfffff
    800017f6:	da0080e7          	jalr	-608(ra) # 80000592 <printf>
      for(int j = 0; j < level; j++){
    800017fa:	2485                	addiw	s1,s1,1
    800017fc:	009a8463          	beq	s5,s1,80001804 <_vmprintf+0x66>
        if(j)
    80001800:	f0fd                	bnez	s1,800017e6 <_vmprintf+0x48>
    80001802:	b7fd                	j	800017f0 <_vmprintf+0x52>
      uint64 child = PTE2PA(pte);
    80001804:	00a95493          	srli	s1,s2,0xa
    80001808:	04b2                	slli	s1,s1,0xc
      printf("%d: pte %p pa %p\n", i, pte, child);
    8000180a:	86a6                	mv	a3,s1
    8000180c:	864a                	mv	a2,s2
    8000180e:	85ce                	mv	a1,s3
    80001810:	8566                	mv	a0,s9
    80001812:	fffff097          	auipc	ra,0xfffff
    80001816:	d80080e7          	jalr	-640(ra) # 80000592 <printf>
      if((pte & (PTE_R | PTE_W | PTE_X)) == 0){  //判断是否不在最后一层。
    8000181a:	00e97913          	andi	s2,s2,14
    8000181e:	00090f63          	beqz	s2,8000183c <_vmprintf+0x9e>
  for(int i = 0; i < 512; i++){
    80001822:	2985                	addiw	s3,s3,1
    80001824:	0a21                	addi	s4,s4,8
    80001826:	03898263          	beq	s3,s8,8000184a <_vmprintf+0xac>
    pte_t pte = pagetable[i];
    8000182a:	000a3903          	ld	s2,0(s4) # fffffffffffff000 <end+0xffffffff7ffd7fe0>
    if(pte & PTE_V){                  //判断页表是否有效
    8000182e:	00197793          	andi	a5,s2,1
    80001832:	dbe5                	beqz	a5,80001822 <_vmprintf+0x84>
      for(int j = 0; j < level; j++){
    80001834:	84ea                	mv	s1,s10
    80001836:	fb504de3          	bgtz	s5,800017f0 <_vmprintf+0x52>
    8000183a:	b7e9                	j	80001804 <_vmprintf+0x66>
        _vmprintf((pagetable_t)child, level+1);
    8000183c:	85ee                	mv	a1,s11
    8000183e:	8526                	mv	a0,s1
    80001840:	00000097          	auipc	ra,0x0
    80001844:	f5e080e7          	jalr	-162(ra) # 8000179e <_vmprintf>
    80001848:	bfe9                	j	80001822 <_vmprintf+0x84>
      }
      
    }

  }
}
    8000184a:	70a6                	ld	ra,104(sp)
    8000184c:	7406                	ld	s0,96(sp)
    8000184e:	64e6                	ld	s1,88(sp)
    80001850:	6946                	ld	s2,80(sp)
    80001852:	69a6                	ld	s3,72(sp)
    80001854:	6a06                	ld	s4,64(sp)
    80001856:	7ae2                	ld	s5,56(sp)
    80001858:	7b42                	ld	s6,48(sp)
    8000185a:	7ba2                	ld	s7,40(sp)
    8000185c:	7c02                	ld	s8,32(sp)
    8000185e:	6ce2                	ld	s9,24(sp)
    80001860:	6d42                	ld	s10,16(sp)
    80001862:	6da2                	ld	s11,8(sp)
    80001864:	6165                	addi	sp,sp,112
    80001866:	8082                	ret

0000000080001868 <vmprint>:

void
vmprint(pagetable_t pagetable){
    80001868:	1101                	addi	sp,sp,-32
    8000186a:	ec06                	sd	ra,24(sp)
    8000186c:	e822                	sd	s0,16(sp)
    8000186e:	e426                	sd	s1,8(sp)
    80001870:	1000                	addi	s0,sp,32
    80001872:	84aa                	mv	s1,a0
  printf("page table %p\n",pagetable);
    80001874:	85aa                	mv	a1,a0
    80001876:	00007517          	auipc	a0,0x7
    8000187a:	97a50513          	addi	a0,a0,-1670 # 800081f0 <digits+0x1b0>
    8000187e:	fffff097          	auipc	ra,0xfffff
    80001882:	d14080e7          	jalr	-748(ra) # 80000592 <printf>
  _vmprintf(pagetable, 1);
    80001886:	4585                	li	a1,1
    80001888:	8526                	mv	a0,s1
    8000188a:	00000097          	auipc	ra,0x0
    8000188e:	f14080e7          	jalr	-236(ra) # 8000179e <_vmprintf>
}
    80001892:	60e2                	ld	ra,24(sp)
    80001894:	6442                	ld	s0,16(sp)
    80001896:	64a2                	ld	s1,8(sp)
    80001898:	6105                	addi	sp,sp,32
    8000189a:	8082                	ret

000000008000189c <uvmmap>:
// 仿造kvmmap
void
uvmmap(pagetable_t pagetable, uint64 va, uint64 pa, uint64 sz, int perm){
    8000189c:	1141                	addi	sp,sp,-16
    8000189e:	e406                	sd	ra,8(sp)
    800018a0:	e022                	sd	s0,0(sp)
    800018a2:	0800                	addi	s0,sp,16
    800018a4:	87b6                	mv	a5,a3
  if(mappages(pagetable, va, sz, pa, perm) != 0)
    800018a6:	86b2                	mv	a3,a2
    800018a8:	863e                	mv	a2,a5
    800018aa:	00000097          	auipc	ra,0x0
    800018ae:	8a4080e7          	jalr	-1884(ra) # 8000114e <mappages>
    800018b2:	e509                	bnez	a0,800018bc <uvmmap+0x20>
    panic("uvmmap");
}
    800018b4:	60a2                	ld	ra,8(sp)
    800018b6:	6402                	ld	s0,0(sp)
    800018b8:	0141                	addi	sp,sp,16
    800018ba:	8082                	ret
    panic("uvmmap");
    800018bc:	00007517          	auipc	a0,0x7
    800018c0:	94450513          	addi	a0,a0,-1724 # 80008200 <digits+0x1c0>
    800018c4:	fffff097          	auipc	ra,0xfffff
    800018c8:	c84080e7          	jalr	-892(ra) # 80000548 <panic>

00000000800018cc <proc_kpt_init>:

//用于在allocproc中初始化进程的内核页表,allocproc 在 proc.c 里面
pagetable_t
proc_kpt_init(){
    800018cc:	1101                	addi	sp,sp,-32
    800018ce:	ec06                	sd	ra,24(sp)
    800018d0:	e822                	sd	s0,16(sp)
    800018d2:	e426                	sd	s1,8(sp)
    800018d4:	e04a                	sd	s2,0(sp)
    800018d6:	1000                	addi	s0,sp,32
  pagetable_t kernelpt = uvmcreate();
    800018d8:	00000097          	auipc	ra,0x0
    800018dc:	ad2080e7          	jalr	-1326(ra) # 800013aa <uvmcreate>
    800018e0:	84aa                	mv	s1,a0
  if (kernelpt == 0) return 0;
    800018e2:	c94d                	beqz	a0,80001994 <proc_kpt_init+0xc8>
  //接下来和 kvmmap是一样的
  
  //异步寄存器
  uvmmap(kernelpt, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800018e4:	4719                	li	a4,6
    800018e6:	6685                	lui	a3,0x1
    800018e8:	10000637          	lui	a2,0x10000
    800018ec:	100005b7          	lui	a1,0x10000
    800018f0:	00000097          	auipc	ra,0x0
    800018f4:	fac080e7          	jalr	-84(ra) # 8000189c <uvmmap>
  //虚拟内存磁盘接口
  uvmmap(kernelpt, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800018f8:	4719                	li	a4,6
    800018fa:	6685                	lui	a3,0x1
    800018fc:	10001637          	lui	a2,0x10001
    80001900:	100015b7          	lui	a1,0x10001
    80001904:	8526                	mv	a0,s1
    80001906:	00000097          	auipc	ra,0x0
    8000190a:	f96080e7          	jalr	-106(ra) # 8000189c <uvmmap>
  //CLINIT
  uvmmap(kernelpt,CLINT, CLINT, 0x10000, PTE_R | PTE_W);
    8000190e:	4719                	li	a4,6
    80001910:	66c1                	lui	a3,0x10
    80001912:	02000637          	lui	a2,0x2000
    80001916:	020005b7          	lui	a1,0x2000
    8000191a:	8526                	mv	a0,s1
    8000191c:	00000097          	auipc	ra,0x0
    80001920:	f80080e7          	jalr	-128(ra) # 8000189c <uvmmap>
  //PLIC
  uvmmap(kernelpt,PLIC, PLIC, 0x400000, PTE_R | PTE_W);
    80001924:	4719                	li	a4,6
    80001926:	004006b7          	lui	a3,0x400
    8000192a:	0c000637          	lui	a2,0xc000
    8000192e:	0c0005b7          	lui	a1,0xc000
    80001932:	8526                	mv	a0,s1
    80001934:	00000097          	auipc	ra,0x0
    80001938:	f68080e7          	jalr	-152(ra) # 8000189c <uvmmap>
  // map kernel text executable and read-only.
  uvmmap(kernelpt, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    8000193c:	00006917          	auipc	s2,0x6
    80001940:	6c490913          	addi	s2,s2,1732 # 80008000 <etext>
    80001944:	4729                	li	a4,10
    80001946:	80006697          	auipc	a3,0x80006
    8000194a:	6ba68693          	addi	a3,a3,1722 # 8000 <_entry-0x7fff8000>
    8000194e:	4605                	li	a2,1
    80001950:	067e                	slli	a2,a2,0x1f
    80001952:	85b2                	mv	a1,a2
    80001954:	8526                	mv	a0,s1
    80001956:	00000097          	auipc	ra,0x0
    8000195a:	f46080e7          	jalr	-186(ra) # 8000189c <uvmmap>
  // map kernel data and the physical RAM we'll make use of.
  uvmmap(kernelpt, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    8000195e:	4719                	li	a4,6
    80001960:	46c5                	li	a3,17
    80001962:	06ee                	slli	a3,a3,0x1b
    80001964:	412686b3          	sub	a3,a3,s2
    80001968:	864a                	mv	a2,s2
    8000196a:	85ca                	mv	a1,s2
    8000196c:	8526                	mv	a0,s1
    8000196e:	00000097          	auipc	ra,0x0
    80001972:	f2e080e7          	jalr	-210(ra) # 8000189c <uvmmap>
  // map the trampoline for trap entry/exit to
  // the highest virtual address in the kernel.
  uvmmap(kernelpt, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    80001976:	4729                	li	a4,10
    80001978:	6685                	lui	a3,0x1
    8000197a:	00005617          	auipc	a2,0x5
    8000197e:	68660613          	addi	a2,a2,1670 # 80007000 <_trampoline>
    80001982:	040005b7          	lui	a1,0x4000
    80001986:	15fd                	addi	a1,a1,-1
    80001988:	05b2                	slli	a1,a1,0xc
    8000198a:	8526                	mv	a0,s1
    8000198c:	00000097          	auipc	ra,0x0
    80001990:	f10080e7          	jalr	-240(ra) # 8000189c <uvmmap>

  return kernelpt;
}
    80001994:	8526                	mv	a0,s1
    80001996:	60e2                	ld	ra,24(sp)
    80001998:	6442                	ld	s0,16(sp)
    8000199a:	64a2                	ld	s1,8(sp)
    8000199c:	6902                	ld	s2,0(sp)
    8000199e:	6105                	addi	sp,sp,32
    800019a0:	8082                	ret

00000000800019a2 <proc_inithart>:

void
proc_inithart(pagetable_t kpt){
    800019a2:	1141                	addi	sp,sp,-16
    800019a4:	e422                	sd	s0,8(sp)
    800019a6:	0800                	addi	s0,sp,16
  w_satp(MAKE_SATP(kpt));
    800019a8:	8131                	srli	a0,a0,0xc
    800019aa:	57fd                	li	a5,-1
    800019ac:	17fe                	slli	a5,a5,0x3f
    800019ae:	8d5d                	or	a0,a0,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    800019b0:	18051073          	csrw	satp,a0
  asm volatile("sfence.vma zero, zero");
    800019b4:	12000073          	sfence.vma
  sfence_vma();
}
    800019b8:	6422                	ld	s0,8(sp)
    800019ba:	0141                	addi	sp,sp,16
    800019bc:	8082                	ret

00000000800019be <u2kvmcopy>:
// Lab3-3 
// 将用户页表拷贝到内核页表
// copy the user page table into its kernel page table from 'begin' to 'end'  - lab3-3
void
u2kvmcopy(pagetable_t upagetable, pagetable_t kernelpt, uint64 begin, uint64 end){
    800019be:	715d                	addi	sp,sp,-80
    800019c0:	e486                	sd	ra,72(sp)
    800019c2:	e0a2                	sd	s0,64(sp)
    800019c4:	fc26                	sd	s1,56(sp)
    800019c6:	f84a                	sd	s2,48(sp)
    800019c8:	f44e                	sd	s3,40(sp)
    800019ca:	f052                	sd	s4,32(sp)
    800019cc:	ec56                	sd	s5,24(sp)
    800019ce:	e85a                	sd	s6,16(sp)
    800019d0:	e45e                	sd	s7,8(sp)
    800019d2:	0880                	addi	s0,sp,80
  pte_t *pte_from, *pte_to;
  uint64 pa, i;
  uint flags;
  uint64 begin_page = PGROUNDUP(begin);     // 向上取整‘
    800019d4:	6485                	lui	s1,0x1
    800019d6:	14fd                	addi	s1,s1,-1
    800019d8:	9626                	add	a2,a2,s1
    800019da:	74fd                	lui	s1,0xfffff
    800019dc:	8cf1                	and	s1,s1,a2
  for(i = begin_page; i < end; i+= PGSIZE){
    800019de:	04d4f363          	bgeu	s1,a3,80001a24 <u2kvmcopy+0x66>
    800019e2:	8a2a                	mv	s4,a0
    800019e4:	8aae                	mv	s5,a1
    800019e6:	89b6                	mv	s3,a3
    if((pte_to = walk(kernelpt, i, 1)) == 0)
      panic("u2kvmcopy: pte walk failed");
    pa = PTE2PA(*pte_from);
    flags = PTE_FLAGS(*pte_from) & (~PTE_U);
    // 直接映射物理地址给内核页表
    *pte_to = PA2PTE(pa) | flags;
    800019e8:	7b7d                	lui	s6,0xfffff
    800019ea:	002b5b13          	srli	s6,s6,0x2
  for(i = begin_page; i < end; i+= PGSIZE){
    800019ee:	6b85                	lui	s7,0x1
    if((pte_from = walk(upagetable, i ,0)) == 0)
    800019f0:	4601                	li	a2,0
    800019f2:	85a6                	mv	a1,s1
    800019f4:	8552                	mv	a0,s4
    800019f6:	fffff097          	auipc	ra,0xfffff
    800019fa:	60a080e7          	jalr	1546(ra) # 80001000 <walk>
    800019fe:	892a                	mv	s2,a0
    80001a00:	cd0d                	beqz	a0,80001a3a <u2kvmcopy+0x7c>
    if((pte_to = walk(kernelpt, i, 1)) == 0)
    80001a02:	4605                	li	a2,1
    80001a04:	85a6                	mv	a1,s1
    80001a06:	8556                	mv	a0,s5
    80001a08:	fffff097          	auipc	ra,0xfffff
    80001a0c:	5f8080e7          	jalr	1528(ra) # 80001000 <walk>
    80001a10:	cd0d                	beqz	a0,80001a4a <u2kvmcopy+0x8c>
    pa = PTE2PA(*pte_from);
    80001a12:	00093703          	ld	a4,0(s2)
    *pte_to = PA2PTE(pa) | flags;
    80001a16:	3efb6793          	ori	a5,s6,1007
    80001a1a:	8ff9                	and	a5,a5,a4
    80001a1c:	e11c                	sd	a5,0(a0)
  for(i = begin_page; i < end; i+= PGSIZE){
    80001a1e:	94de                	add	s1,s1,s7
    80001a20:	fd34e8e3          	bltu	s1,s3,800019f0 <u2kvmcopy+0x32>
  }
}
    80001a24:	60a6                	ld	ra,72(sp)
    80001a26:	6406                	ld	s0,64(sp)
    80001a28:	74e2                	ld	s1,56(sp)
    80001a2a:	7942                	ld	s2,48(sp)
    80001a2c:	79a2                	ld	s3,40(sp)
    80001a2e:	7a02                	ld	s4,32(sp)
    80001a30:	6ae2                	ld	s5,24(sp)
    80001a32:	6b42                	ld	s6,16(sp)
    80001a34:	6ba2                	ld	s7,8(sp)
    80001a36:	6161                	addi	sp,sp,80
    80001a38:	8082                	ret
      panic("u2kvmcopy: src pte does not exist");
    80001a3a:	00006517          	auipc	a0,0x6
    80001a3e:	7ce50513          	addi	a0,a0,1998 # 80008208 <digits+0x1c8>
    80001a42:	fffff097          	auipc	ra,0xfffff
    80001a46:	b06080e7          	jalr	-1274(ra) # 80000548 <panic>
      panic("u2kvmcopy: pte walk failed");
    80001a4a:	00006517          	auipc	a0,0x6
    80001a4e:	7e650513          	addi	a0,a0,2022 # 80008230 <digits+0x1f0>
    80001a52:	fffff097          	auipc	ra,0xfffff
    80001a56:	af6080e7          	jalr	-1290(ra) # 80000548 <panic>

0000000080001a5a <wakeup1>:

// Wake up p if it is sleeping in wait(); used by exit().
// Caller must hold p->lock.
static void
wakeup1(struct proc *p)
{
    80001a5a:	1101                	addi	sp,sp,-32
    80001a5c:	ec06                	sd	ra,24(sp)
    80001a5e:	e822                	sd	s0,16(sp)
    80001a60:	e426                	sd	s1,8(sp)
    80001a62:	1000                	addi	s0,sp,32
    80001a64:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001a66:	fffff097          	auipc	ra,0xfffff
    80001a6a:	130080e7          	jalr	304(ra) # 80000b96 <holding>
    80001a6e:	c909                	beqz	a0,80001a80 <wakeup1+0x26>
    panic("wakeup1");
  if(p->chan == p && p->state == SLEEPING) {
    80001a70:	749c                	ld	a5,40(s1)
    80001a72:	00978f63          	beq	a5,s1,80001a90 <wakeup1+0x36>
    p->state = RUNNABLE;
  }
}
    80001a76:	60e2                	ld	ra,24(sp)
    80001a78:	6442                	ld	s0,16(sp)
    80001a7a:	64a2                	ld	s1,8(sp)
    80001a7c:	6105                	addi	sp,sp,32
    80001a7e:	8082                	ret
    panic("wakeup1");
    80001a80:	00006517          	auipc	a0,0x6
    80001a84:	7d050513          	addi	a0,a0,2000 # 80008250 <digits+0x210>
    80001a88:	fffff097          	auipc	ra,0xfffff
    80001a8c:	ac0080e7          	jalr	-1344(ra) # 80000548 <panic>
  if(p->chan == p && p->state == SLEEPING) {
    80001a90:	4c98                	lw	a4,24(s1)
    80001a92:	4785                	li	a5,1
    80001a94:	fef711e3          	bne	a4,a5,80001a76 <wakeup1+0x1c>
    p->state = RUNNABLE;
    80001a98:	4789                	li	a5,2
    80001a9a:	cc9c                	sw	a5,24(s1)
}
    80001a9c:	bfe9                	j	80001a76 <wakeup1+0x1c>

0000000080001a9e <procinit>:
{
    80001a9e:	715d                	addi	sp,sp,-80
    80001aa0:	e486                	sd	ra,72(sp)
    80001aa2:	e0a2                	sd	s0,64(sp)
    80001aa4:	fc26                	sd	s1,56(sp)
    80001aa6:	f84a                	sd	s2,48(sp)
    80001aa8:	f44e                	sd	s3,40(sp)
    80001aaa:	f052                	sd	s4,32(sp)
    80001aac:	ec56                	sd	s5,24(sp)
    80001aae:	e85a                	sd	s6,16(sp)
    80001ab0:	e45e                	sd	s7,8(sp)
    80001ab2:	0880                	addi	s0,sp,80
  initlock(&pid_lock, "nextpid");
    80001ab4:	00006597          	auipc	a1,0x6
    80001ab8:	7a458593          	addi	a1,a1,1956 # 80008258 <digits+0x218>
    80001abc:	00010517          	auipc	a0,0x10
    80001ac0:	e9450513          	addi	a0,a0,-364 # 80011950 <pid_lock>
    80001ac4:	fffff097          	auipc	ra,0xfffff
    80001ac8:	0bc080e7          	jalr	188(ra) # 80000b80 <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001acc:	00010917          	auipc	s2,0x10
    80001ad0:	29c90913          	addi	s2,s2,668 # 80011d68 <proc>
      initlock(&p->lock, "proc");
    80001ad4:	00006b97          	auipc	s7,0x6
    80001ad8:	78cb8b93          	addi	s7,s7,1932 # 80008260 <digits+0x220>
      uint64 va = KSTACK((int) (p - proc));
    80001adc:	8b4a                	mv	s6,s2
    80001ade:	00006a97          	auipc	s5,0x6
    80001ae2:	522a8a93          	addi	s5,s5,1314 # 80008000 <etext>
    80001ae6:	040009b7          	lui	s3,0x4000
    80001aea:	19fd                	addi	s3,s3,-1
    80001aec:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80001aee:	00016a17          	auipc	s4,0x16
    80001af2:	e7aa0a13          	addi	s4,s4,-390 # 80017968 <tickslock>
      initlock(&p->lock, "proc");
    80001af6:	85de                	mv	a1,s7
    80001af8:	854a                	mv	a0,s2
    80001afa:	fffff097          	auipc	ra,0xfffff
    80001afe:	086080e7          	jalr	134(ra) # 80000b80 <initlock>
      char *pa = kalloc();
    80001b02:	fffff097          	auipc	ra,0xfffff
    80001b06:	01e080e7          	jalr	30(ra) # 80000b20 <kalloc>
    80001b0a:	85aa                	mv	a1,a0
      if(pa == 0)
    80001b0c:	c929                	beqz	a0,80001b5e <procinit+0xc0>
      uint64 va = KSTACK((int) (p - proc));
    80001b0e:	416904b3          	sub	s1,s2,s6
    80001b12:	8491                	srai	s1,s1,0x4
    80001b14:	000ab783          	ld	a5,0(s5)
    80001b18:	02f484b3          	mul	s1,s1,a5
    80001b1c:	2485                	addiw	s1,s1,1
    80001b1e:	00d4949b          	slliw	s1,s1,0xd
    80001b22:	409984b3          	sub	s1,s3,s1
      kvmmap(va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001b26:	4699                	li	a3,6
    80001b28:	6605                	lui	a2,0x1
    80001b2a:	8526                	mv	a0,s1
    80001b2c:	fffff097          	auipc	ra,0xfffff
    80001b30:	6b0080e7          	jalr	1712(ra) # 800011dc <kvmmap>
      p->kstack = va;
    80001b34:	04993023          	sd	s1,64(s2)
  for(p = proc; p < &proc[NPROC]; p++) {
    80001b38:	17090913          	addi	s2,s2,368
    80001b3c:	fb491de3          	bne	s2,s4,80001af6 <procinit+0x58>
  kvminithart();
    80001b40:	fffff097          	auipc	ra,0xfffff
    80001b44:	49c080e7          	jalr	1180(ra) # 80000fdc <kvminithart>
}
    80001b48:	60a6                	ld	ra,72(sp)
    80001b4a:	6406                	ld	s0,64(sp)
    80001b4c:	74e2                	ld	s1,56(sp)
    80001b4e:	7942                	ld	s2,48(sp)
    80001b50:	79a2                	ld	s3,40(sp)
    80001b52:	7a02                	ld	s4,32(sp)
    80001b54:	6ae2                	ld	s5,24(sp)
    80001b56:	6b42                	ld	s6,16(sp)
    80001b58:	6ba2                	ld	s7,8(sp)
    80001b5a:	6161                	addi	sp,sp,80
    80001b5c:	8082                	ret
        panic("kalloc");
    80001b5e:	00006517          	auipc	a0,0x6
    80001b62:	70a50513          	addi	a0,a0,1802 # 80008268 <digits+0x228>
    80001b66:	fffff097          	auipc	ra,0xfffff
    80001b6a:	9e2080e7          	jalr	-1566(ra) # 80000548 <panic>

0000000080001b6e <cpuid>:
{
    80001b6e:	1141                	addi	sp,sp,-16
    80001b70:	e422                	sd	s0,8(sp)
    80001b72:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80001b74:	8512                	mv	a0,tp
}
    80001b76:	2501                	sext.w	a0,a0
    80001b78:	6422                	ld	s0,8(sp)
    80001b7a:	0141                	addi	sp,sp,16
    80001b7c:	8082                	ret

0000000080001b7e <mycpu>:
mycpu(void) {
    80001b7e:	1141                	addi	sp,sp,-16
    80001b80:	e422                	sd	s0,8(sp)
    80001b82:	0800                	addi	s0,sp,16
    80001b84:	8792                	mv	a5,tp
  struct cpu *c = &cpus[id];
    80001b86:	2781                	sext.w	a5,a5
    80001b88:	079e                	slli	a5,a5,0x7
}
    80001b8a:	00010517          	auipc	a0,0x10
    80001b8e:	dde50513          	addi	a0,a0,-546 # 80011968 <cpus>
    80001b92:	953e                	add	a0,a0,a5
    80001b94:	6422                	ld	s0,8(sp)
    80001b96:	0141                	addi	sp,sp,16
    80001b98:	8082                	ret

0000000080001b9a <myproc>:
myproc(void) {
    80001b9a:	1101                	addi	sp,sp,-32
    80001b9c:	ec06                	sd	ra,24(sp)
    80001b9e:	e822                	sd	s0,16(sp)
    80001ba0:	e426                	sd	s1,8(sp)
    80001ba2:	1000                	addi	s0,sp,32
  push_off();
    80001ba4:	fffff097          	auipc	ra,0xfffff
    80001ba8:	020080e7          	jalr	32(ra) # 80000bc4 <push_off>
    80001bac:	8792                	mv	a5,tp
  struct proc *p = c->proc;
    80001bae:	2781                	sext.w	a5,a5
    80001bb0:	079e                	slli	a5,a5,0x7
    80001bb2:	00010717          	auipc	a4,0x10
    80001bb6:	d9e70713          	addi	a4,a4,-610 # 80011950 <pid_lock>
    80001bba:	97ba                	add	a5,a5,a4
    80001bbc:	6f84                	ld	s1,24(a5)
  pop_off();
    80001bbe:	fffff097          	auipc	ra,0xfffff
    80001bc2:	0a6080e7          	jalr	166(ra) # 80000c64 <pop_off>
}
    80001bc6:	8526                	mv	a0,s1
    80001bc8:	60e2                	ld	ra,24(sp)
    80001bca:	6442                	ld	s0,16(sp)
    80001bcc:	64a2                	ld	s1,8(sp)
    80001bce:	6105                	addi	sp,sp,32
    80001bd0:	8082                	ret

0000000080001bd2 <forkret>:
{
    80001bd2:	1141                	addi	sp,sp,-16
    80001bd4:	e406                	sd	ra,8(sp)
    80001bd6:	e022                	sd	s0,0(sp)
    80001bd8:	0800                	addi	s0,sp,16
  release(&myproc()->lock);
    80001bda:	00000097          	auipc	ra,0x0
    80001bde:	fc0080e7          	jalr	-64(ra) # 80001b9a <myproc>
    80001be2:	fffff097          	auipc	ra,0xfffff
    80001be6:	0e2080e7          	jalr	226(ra) # 80000cc4 <release>
  if (first) {
    80001bea:	00007797          	auipc	a5,0x7
    80001bee:	ce67a783          	lw	a5,-794(a5) # 800088d0 <first.1702>
    80001bf2:	eb89                	bnez	a5,80001c04 <forkret+0x32>
  usertrapret();
    80001bf4:	00001097          	auipc	ra,0x1
    80001bf8:	da0080e7          	jalr	-608(ra) # 80002994 <usertrapret>
}
    80001bfc:	60a2                	ld	ra,8(sp)
    80001bfe:	6402                	ld	s0,0(sp)
    80001c00:	0141                	addi	sp,sp,16
    80001c02:	8082                	ret
    first = 0;
    80001c04:	00007797          	auipc	a5,0x7
    80001c08:	cc07a623          	sw	zero,-820(a5) # 800088d0 <first.1702>
    fsinit(ROOTDEV);
    80001c0c:	4505                	li	a0,1
    80001c0e:	00002097          	auipc	ra,0x2
    80001c12:	ac8080e7          	jalr	-1336(ra) # 800036d6 <fsinit>
    80001c16:	bff9                	j	80001bf4 <forkret+0x22>

0000000080001c18 <allocpid>:
allocpid() {
    80001c18:	1101                	addi	sp,sp,-32
    80001c1a:	ec06                	sd	ra,24(sp)
    80001c1c:	e822                	sd	s0,16(sp)
    80001c1e:	e426                	sd	s1,8(sp)
    80001c20:	e04a                	sd	s2,0(sp)
    80001c22:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001c24:	00010917          	auipc	s2,0x10
    80001c28:	d2c90913          	addi	s2,s2,-724 # 80011950 <pid_lock>
    80001c2c:	854a                	mv	a0,s2
    80001c2e:	fffff097          	auipc	ra,0xfffff
    80001c32:	fe2080e7          	jalr	-30(ra) # 80000c10 <acquire>
  pid = nextpid;
    80001c36:	00007797          	auipc	a5,0x7
    80001c3a:	c9e78793          	addi	a5,a5,-866 # 800088d4 <nextpid>
    80001c3e:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001c40:	0014871b          	addiw	a4,s1,1
    80001c44:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001c46:	854a                	mv	a0,s2
    80001c48:	fffff097          	auipc	ra,0xfffff
    80001c4c:	07c080e7          	jalr	124(ra) # 80000cc4 <release>
}
    80001c50:	8526                	mv	a0,s1
    80001c52:	60e2                	ld	ra,24(sp)
    80001c54:	6442                	ld	s0,16(sp)
    80001c56:	64a2                	ld	s1,8(sp)
    80001c58:	6902                	ld	s2,0(sp)
    80001c5a:	6105                	addi	sp,sp,32
    80001c5c:	8082                	ret

0000000080001c5e <proc_pagetable>:
{
    80001c5e:	1101                	addi	sp,sp,-32
    80001c60:	ec06                	sd	ra,24(sp)
    80001c62:	e822                	sd	s0,16(sp)
    80001c64:	e426                	sd	s1,8(sp)
    80001c66:	e04a                	sd	s2,0(sp)
    80001c68:	1000                	addi	s0,sp,32
    80001c6a:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001c6c:	fffff097          	auipc	ra,0xfffff
    80001c70:	73e080e7          	jalr	1854(ra) # 800013aa <uvmcreate>
    80001c74:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001c76:	c121                	beqz	a0,80001cb6 <proc_pagetable+0x58>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001c78:	4729                	li	a4,10
    80001c7a:	00005697          	auipc	a3,0x5
    80001c7e:	38668693          	addi	a3,a3,902 # 80007000 <_trampoline>
    80001c82:	6605                	lui	a2,0x1
    80001c84:	040005b7          	lui	a1,0x4000
    80001c88:	15fd                	addi	a1,a1,-1
    80001c8a:	05b2                	slli	a1,a1,0xc
    80001c8c:	fffff097          	auipc	ra,0xfffff
    80001c90:	4c2080e7          	jalr	1218(ra) # 8000114e <mappages>
    80001c94:	02054863          	bltz	a0,80001cc4 <proc_pagetable+0x66>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001c98:	4719                	li	a4,6
    80001c9a:	06093683          	ld	a3,96(s2)
    80001c9e:	6605                	lui	a2,0x1
    80001ca0:	020005b7          	lui	a1,0x2000
    80001ca4:	15fd                	addi	a1,a1,-1
    80001ca6:	05b6                	slli	a1,a1,0xd
    80001ca8:	8526                	mv	a0,s1
    80001caa:	fffff097          	auipc	ra,0xfffff
    80001cae:	4a4080e7          	jalr	1188(ra) # 8000114e <mappages>
    80001cb2:	02054163          	bltz	a0,80001cd4 <proc_pagetable+0x76>
}
    80001cb6:	8526                	mv	a0,s1
    80001cb8:	60e2                	ld	ra,24(sp)
    80001cba:	6442                	ld	s0,16(sp)
    80001cbc:	64a2                	ld	s1,8(sp)
    80001cbe:	6902                	ld	s2,0(sp)
    80001cc0:	6105                	addi	sp,sp,32
    80001cc2:	8082                	ret
    uvmfree(pagetable, 0);
    80001cc4:	4581                	li	a1,0
    80001cc6:	8526                	mv	a0,s1
    80001cc8:	00000097          	auipc	ra,0x0
    80001ccc:	8de080e7          	jalr	-1826(ra) # 800015a6 <uvmfree>
    return 0;
    80001cd0:	4481                	li	s1,0
    80001cd2:	b7d5                	j	80001cb6 <proc_pagetable+0x58>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001cd4:	4681                	li	a3,0
    80001cd6:	4605                	li	a2,1
    80001cd8:	040005b7          	lui	a1,0x4000
    80001cdc:	15fd                	addi	a1,a1,-1
    80001cde:	05b2                	slli	a1,a1,0xc
    80001ce0:	8526                	mv	a0,s1
    80001ce2:	fffff097          	auipc	ra,0xfffff
    80001ce6:	604080e7          	jalr	1540(ra) # 800012e6 <uvmunmap>
    uvmfree(pagetable, 0);
    80001cea:	4581                	li	a1,0
    80001cec:	8526                	mv	a0,s1
    80001cee:	00000097          	auipc	ra,0x0
    80001cf2:	8b8080e7          	jalr	-1864(ra) # 800015a6 <uvmfree>
    return 0;
    80001cf6:	4481                	li	s1,0
    80001cf8:	bf7d                	j	80001cb6 <proc_pagetable+0x58>

0000000080001cfa <proc_freepagetable>:
{
    80001cfa:	1101                	addi	sp,sp,-32
    80001cfc:	ec06                	sd	ra,24(sp)
    80001cfe:	e822                	sd	s0,16(sp)
    80001d00:	e426                	sd	s1,8(sp)
    80001d02:	e04a                	sd	s2,0(sp)
    80001d04:	1000                	addi	s0,sp,32
    80001d06:	84aa                	mv	s1,a0
    80001d08:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001d0a:	4681                	li	a3,0
    80001d0c:	4605                	li	a2,1
    80001d0e:	040005b7          	lui	a1,0x4000
    80001d12:	15fd                	addi	a1,a1,-1
    80001d14:	05b2                	slli	a1,a1,0xc
    80001d16:	fffff097          	auipc	ra,0xfffff
    80001d1a:	5d0080e7          	jalr	1488(ra) # 800012e6 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001d1e:	4681                	li	a3,0
    80001d20:	4605                	li	a2,1
    80001d22:	020005b7          	lui	a1,0x2000
    80001d26:	15fd                	addi	a1,a1,-1
    80001d28:	05b6                	slli	a1,a1,0xd
    80001d2a:	8526                	mv	a0,s1
    80001d2c:	fffff097          	auipc	ra,0xfffff
    80001d30:	5ba080e7          	jalr	1466(ra) # 800012e6 <uvmunmap>
  uvmfree(pagetable, sz);
    80001d34:	85ca                	mv	a1,s2
    80001d36:	8526                	mv	a0,s1
    80001d38:	00000097          	auipc	ra,0x0
    80001d3c:	86e080e7          	jalr	-1938(ra) # 800015a6 <uvmfree>
}
    80001d40:	60e2                	ld	ra,24(sp)
    80001d42:	6442                	ld	s0,16(sp)
    80001d44:	64a2                	ld	s1,8(sp)
    80001d46:	6902                	ld	s2,0(sp)
    80001d48:	6105                	addi	sp,sp,32
    80001d4a:	8082                	ret

0000000080001d4c <growproc>:
{
    80001d4c:	7179                	addi	sp,sp,-48
    80001d4e:	f406                	sd	ra,40(sp)
    80001d50:	f022                	sd	s0,32(sp)
    80001d52:	ec26                	sd	s1,24(sp)
    80001d54:	e84a                	sd	s2,16(sp)
    80001d56:	e44e                	sd	s3,8(sp)
    80001d58:	e052                	sd	s4,0(sp)
    80001d5a:	1800                	addi	s0,sp,48
    80001d5c:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001d5e:	00000097          	auipc	ra,0x0
    80001d62:	e3c080e7          	jalr	-452(ra) # 80001b9a <myproc>
    80001d66:	892a                	mv	s2,a0
  sz = p->sz;
    80001d68:	652c                	ld	a1,72(a0)
    80001d6a:	0005899b          	sext.w	s3,a1
  if(n > 0){
    80001d6e:	06905b63          	blez	s1,80001de4 <growproc+0x98>
    if(PGROUNDUP(sz + n) >= PLIC){
    80001d72:	00048a1b          	sext.w	s4,s1
    80001d76:	013484bb          	addw	s1,s1,s3
    80001d7a:	6785                	lui	a5,0x1
    80001d7c:	37fd                	addiw	a5,a5,-1
    80001d7e:	9fa5                	addw	a5,a5,s1
    80001d80:	777d                	lui	a4,0xfffff
    80001d82:	8ff9                	and	a5,a5,a4
    80001d84:	2781                	sext.w	a5,a5
    80001d86:	0c000737          	lui	a4,0xc000
    80001d8a:	06e7fd63          	bgeu	a5,a4,80001e04 <growproc+0xb8>
    if((sz = uvmalloc(p->pagetable, sz, sz + n)) == 0) {
    80001d8e:	02049613          	slli	a2,s1,0x20
    80001d92:	9201                	srli	a2,a2,0x20
    80001d94:	1582                	slli	a1,a1,0x20
    80001d96:	9181                	srli	a1,a1,0x20
    80001d98:	6928                	ld	a0,80(a0)
    80001d9a:	fffff097          	auipc	ra,0xfffff
    80001d9e:	6f8080e7          	jalr	1784(ra) # 80001492 <uvmalloc>
    80001da2:	0005099b          	sext.w	s3,a0
    80001da6:	06098163          	beqz	s3,80001e08 <growproc+0xbc>
    u2kvmcopy(p->pagetable, p->kernel_pagetable, sz - n, sz);
    80001daa:	4149863b          	subw	a2,s3,s4
    80001dae:	02051693          	slli	a3,a0,0x20
    80001db2:	9281                	srli	a3,a3,0x20
    80001db4:	1602                	slli	a2,a2,0x20
    80001db6:	9201                	srli	a2,a2,0x20
    80001db8:	05893583          	ld	a1,88(s2)
    80001dbc:	05093503          	ld	a0,80(s2)
    80001dc0:	00000097          	auipc	ra,0x0
    80001dc4:	bfe080e7          	jalr	-1026(ra) # 800019be <u2kvmcopy>
  p->sz = sz;
    80001dc8:	02099613          	slli	a2,s3,0x20
    80001dcc:	9201                	srli	a2,a2,0x20
    80001dce:	04c93423          	sd	a2,72(s2)
  return 0;
    80001dd2:	4501                	li	a0,0
}
    80001dd4:	70a2                	ld	ra,40(sp)
    80001dd6:	7402                	ld	s0,32(sp)
    80001dd8:	64e2                	ld	s1,24(sp)
    80001dda:	6942                	ld	s2,16(sp)
    80001ddc:	69a2                	ld	s3,8(sp)
    80001dde:	6a02                	ld	s4,0(sp)
    80001de0:	6145                	addi	sp,sp,48
    80001de2:	8082                	ret
  } else if(n < 0){
    80001de4:	fe04d2e3          	bgez	s1,80001dc8 <growproc+0x7c>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001de8:	0134863b          	addw	a2,s1,s3
    80001dec:	1602                	slli	a2,a2,0x20
    80001dee:	9201                	srli	a2,a2,0x20
    80001df0:	1582                	slli	a1,a1,0x20
    80001df2:	9181                	srli	a1,a1,0x20
    80001df4:	6928                	ld	a0,80(a0)
    80001df6:	fffff097          	auipc	ra,0xfffff
    80001dfa:	654080e7          	jalr	1620(ra) # 8000144a <uvmdealloc>
    80001dfe:	0005099b          	sext.w	s3,a0
    80001e02:	b7d9                	j	80001dc8 <growproc+0x7c>
      return -1;
    80001e04:	557d                	li	a0,-1
    80001e06:	b7f9                	j	80001dd4 <growproc+0x88>
      return -1;
    80001e08:	557d                	li	a0,-1
    80001e0a:	b7e9                	j	80001dd4 <growproc+0x88>

0000000080001e0c <reparent>:
{
    80001e0c:	7179                	addi	sp,sp,-48
    80001e0e:	f406                	sd	ra,40(sp)
    80001e10:	f022                	sd	s0,32(sp)
    80001e12:	ec26                	sd	s1,24(sp)
    80001e14:	e84a                	sd	s2,16(sp)
    80001e16:	e44e                	sd	s3,8(sp)
    80001e18:	e052                	sd	s4,0(sp)
    80001e1a:	1800                	addi	s0,sp,48
    80001e1c:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80001e1e:	00010497          	auipc	s1,0x10
    80001e22:	f4a48493          	addi	s1,s1,-182 # 80011d68 <proc>
      pp->parent = initproc;
    80001e26:	00007a17          	auipc	s4,0x7
    80001e2a:	1f2a0a13          	addi	s4,s4,498 # 80009018 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80001e2e:	00016997          	auipc	s3,0x16
    80001e32:	b3a98993          	addi	s3,s3,-1222 # 80017968 <tickslock>
    80001e36:	a029                	j	80001e40 <reparent+0x34>
    80001e38:	17048493          	addi	s1,s1,368
    80001e3c:	03348363          	beq	s1,s3,80001e62 <reparent+0x56>
    if(pp->parent == p){
    80001e40:	709c                	ld	a5,32(s1)
    80001e42:	ff279be3          	bne	a5,s2,80001e38 <reparent+0x2c>
      acquire(&pp->lock);
    80001e46:	8526                	mv	a0,s1
    80001e48:	fffff097          	auipc	ra,0xfffff
    80001e4c:	dc8080e7          	jalr	-568(ra) # 80000c10 <acquire>
      pp->parent = initproc;
    80001e50:	000a3783          	ld	a5,0(s4)
    80001e54:	f09c                	sd	a5,32(s1)
      release(&pp->lock);
    80001e56:	8526                	mv	a0,s1
    80001e58:	fffff097          	auipc	ra,0xfffff
    80001e5c:	e6c080e7          	jalr	-404(ra) # 80000cc4 <release>
    80001e60:	bfe1                	j	80001e38 <reparent+0x2c>
}
    80001e62:	70a2                	ld	ra,40(sp)
    80001e64:	7402                	ld	s0,32(sp)
    80001e66:	64e2                	ld	s1,24(sp)
    80001e68:	6942                	ld	s2,16(sp)
    80001e6a:	69a2                	ld	s3,8(sp)
    80001e6c:	6a02                	ld	s4,0(sp)
    80001e6e:	6145                	addi	sp,sp,48
    80001e70:	8082                	ret

0000000080001e72 <scheduler>:
{
    80001e72:	715d                	addi	sp,sp,-80
    80001e74:	e486                	sd	ra,72(sp)
    80001e76:	e0a2                	sd	s0,64(sp)
    80001e78:	fc26                	sd	s1,56(sp)
    80001e7a:	f84a                	sd	s2,48(sp)
    80001e7c:	f44e                	sd	s3,40(sp)
    80001e7e:	f052                	sd	s4,32(sp)
    80001e80:	ec56                	sd	s5,24(sp)
    80001e82:	e85a                	sd	s6,16(sp)
    80001e84:	e45e                	sd	s7,8(sp)
    80001e86:	e062                	sd	s8,0(sp)
    80001e88:	0880                	addi	s0,sp,80
    80001e8a:	8792                	mv	a5,tp
  int id = r_tp();
    80001e8c:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001e8e:	00779b13          	slli	s6,a5,0x7
    80001e92:	00010717          	auipc	a4,0x10
    80001e96:	abe70713          	addi	a4,a4,-1346 # 80011950 <pid_lock>
    80001e9a:	975a                	add	a4,a4,s6
    80001e9c:	00073c23          	sd	zero,24(a4)
        swtch(&c->context, &p->context);
    80001ea0:	00010717          	auipc	a4,0x10
    80001ea4:	ad070713          	addi	a4,a4,-1328 # 80011970 <cpus+0x8>
    80001ea8:	9b3a                	add	s6,s6,a4
        p->state = RUNNING;
    80001eaa:	4c0d                	li	s8,3
        c->proc = p;
    80001eac:	079e                	slli	a5,a5,0x7
    80001eae:	00010a17          	auipc	s4,0x10
    80001eb2:	aa2a0a13          	addi	s4,s4,-1374 # 80011950 <pid_lock>
    80001eb6:	9a3e                	add	s4,s4,a5
    for(p = proc; p < &proc[NPROC]; p++) {
    80001eb8:	00016997          	auipc	s3,0x16
    80001ebc:	ab098993          	addi	s3,s3,-1360 # 80017968 <tickslock>
        found = 1;
    80001ec0:	4b85                	li	s7,1
    80001ec2:	a0a5                	j	80001f2a <scheduler+0xb8>
        p->state = RUNNING;
    80001ec4:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001ec8:	009a3c23          	sd	s1,24(s4)
        proc_inithart(p->kernel_pagetable);
    80001ecc:	6ca8                	ld	a0,88(s1)
    80001ece:	00000097          	auipc	ra,0x0
    80001ed2:	ad4080e7          	jalr	-1324(ra) # 800019a2 <proc_inithart>
        swtch(&c->context, &p->context);
    80001ed6:	06848593          	addi	a1,s1,104
    80001eda:	855a                	mv	a0,s6
    80001edc:	00001097          	auipc	ra,0x1
    80001ee0:	a0e080e7          	jalr	-1522(ra) # 800028ea <swtch>
        kvminithart();
    80001ee4:	fffff097          	auipc	ra,0xfffff
    80001ee8:	0f8080e7          	jalr	248(ra) # 80000fdc <kvminithart>
        c->proc = 0;
    80001eec:	000a3c23          	sd	zero,24(s4)
        found = 1;
    80001ef0:	8ade                	mv	s5,s7
      release(&p->lock);
    80001ef2:	8526                	mv	a0,s1
    80001ef4:	fffff097          	auipc	ra,0xfffff
    80001ef8:	dd0080e7          	jalr	-560(ra) # 80000cc4 <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80001efc:	17048493          	addi	s1,s1,368
    80001f00:	01348b63          	beq	s1,s3,80001f16 <scheduler+0xa4>
      acquire(&p->lock);
    80001f04:	8526                	mv	a0,s1
    80001f06:	fffff097          	auipc	ra,0xfffff
    80001f0a:	d0a080e7          	jalr	-758(ra) # 80000c10 <acquire>
      if(p->state == RUNNABLE) {
    80001f0e:	4c9c                	lw	a5,24(s1)
    80001f10:	ff2791e3          	bne	a5,s2,80001ef2 <scheduler+0x80>
    80001f14:	bf45                	j	80001ec4 <scheduler+0x52>
    if(found == 0) {
    80001f16:	000a9a63          	bnez	s5,80001f2a <scheduler+0xb8>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001f1a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001f1e:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001f22:	10079073          	csrw	sstatus,a5
      asm volatile("wfi");
    80001f26:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001f2a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001f2e:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001f32:	10079073          	csrw	sstatus,a5
    int found = 0;
    80001f36:	4a81                	li	s5,0
    for(p = proc; p < &proc[NPROC]; p++) {
    80001f38:	00010497          	auipc	s1,0x10
    80001f3c:	e3048493          	addi	s1,s1,-464 # 80011d68 <proc>
      if(p->state == RUNNABLE) {
    80001f40:	4909                	li	s2,2
    80001f42:	b7c9                	j	80001f04 <scheduler+0x92>

0000000080001f44 <sched>:
{
    80001f44:	7179                	addi	sp,sp,-48
    80001f46:	f406                	sd	ra,40(sp)
    80001f48:	f022                	sd	s0,32(sp)
    80001f4a:	ec26                	sd	s1,24(sp)
    80001f4c:	e84a                	sd	s2,16(sp)
    80001f4e:	e44e                	sd	s3,8(sp)
    80001f50:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001f52:	00000097          	auipc	ra,0x0
    80001f56:	c48080e7          	jalr	-952(ra) # 80001b9a <myproc>
    80001f5a:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001f5c:	fffff097          	auipc	ra,0xfffff
    80001f60:	c3a080e7          	jalr	-966(ra) # 80000b96 <holding>
    80001f64:	c93d                	beqz	a0,80001fda <sched+0x96>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001f66:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80001f68:	2781                	sext.w	a5,a5
    80001f6a:	079e                	slli	a5,a5,0x7
    80001f6c:	00010717          	auipc	a4,0x10
    80001f70:	9e470713          	addi	a4,a4,-1564 # 80011950 <pid_lock>
    80001f74:	97ba                	add	a5,a5,a4
    80001f76:	0907a703          	lw	a4,144(a5) # 1090 <_entry-0x7fffef70>
    80001f7a:	4785                	li	a5,1
    80001f7c:	06f71763          	bne	a4,a5,80001fea <sched+0xa6>
  if(p->state == RUNNING)
    80001f80:	4c98                	lw	a4,24(s1)
    80001f82:	478d                	li	a5,3
    80001f84:	06f70b63          	beq	a4,a5,80001ffa <sched+0xb6>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001f88:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001f8c:	8b89                	andi	a5,a5,2
  if(intr_get())
    80001f8e:	efb5                	bnez	a5,8000200a <sched+0xc6>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001f90:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001f92:	00010917          	auipc	s2,0x10
    80001f96:	9be90913          	addi	s2,s2,-1602 # 80011950 <pid_lock>
    80001f9a:	2781                	sext.w	a5,a5
    80001f9c:	079e                	slli	a5,a5,0x7
    80001f9e:	97ca                	add	a5,a5,s2
    80001fa0:	0947a983          	lw	s3,148(a5)
    80001fa4:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001fa6:	2781                	sext.w	a5,a5
    80001fa8:	079e                	slli	a5,a5,0x7
    80001faa:	00010597          	auipc	a1,0x10
    80001fae:	9c658593          	addi	a1,a1,-1594 # 80011970 <cpus+0x8>
    80001fb2:	95be                	add	a1,a1,a5
    80001fb4:	06848513          	addi	a0,s1,104
    80001fb8:	00001097          	auipc	ra,0x1
    80001fbc:	932080e7          	jalr	-1742(ra) # 800028ea <swtch>
    80001fc0:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001fc2:	2781                	sext.w	a5,a5
    80001fc4:	079e                	slli	a5,a5,0x7
    80001fc6:	97ca                	add	a5,a5,s2
    80001fc8:	0937aa23          	sw	s3,148(a5)
}
    80001fcc:	70a2                	ld	ra,40(sp)
    80001fce:	7402                	ld	s0,32(sp)
    80001fd0:	64e2                	ld	s1,24(sp)
    80001fd2:	6942                	ld	s2,16(sp)
    80001fd4:	69a2                	ld	s3,8(sp)
    80001fd6:	6145                	addi	sp,sp,48
    80001fd8:	8082                	ret
    panic("sched p->lock");
    80001fda:	00006517          	auipc	a0,0x6
    80001fde:	29650513          	addi	a0,a0,662 # 80008270 <digits+0x230>
    80001fe2:	ffffe097          	auipc	ra,0xffffe
    80001fe6:	566080e7          	jalr	1382(ra) # 80000548 <panic>
    panic("sched locks");
    80001fea:	00006517          	auipc	a0,0x6
    80001fee:	29650513          	addi	a0,a0,662 # 80008280 <digits+0x240>
    80001ff2:	ffffe097          	auipc	ra,0xffffe
    80001ff6:	556080e7          	jalr	1366(ra) # 80000548 <panic>
    panic("sched running");
    80001ffa:	00006517          	auipc	a0,0x6
    80001ffe:	29650513          	addi	a0,a0,662 # 80008290 <digits+0x250>
    80002002:	ffffe097          	auipc	ra,0xffffe
    80002006:	546080e7          	jalr	1350(ra) # 80000548 <panic>
    panic("sched interruptible");
    8000200a:	00006517          	auipc	a0,0x6
    8000200e:	29650513          	addi	a0,a0,662 # 800082a0 <digits+0x260>
    80002012:	ffffe097          	auipc	ra,0xffffe
    80002016:	536080e7          	jalr	1334(ra) # 80000548 <panic>

000000008000201a <exit>:
{
    8000201a:	7179                	addi	sp,sp,-48
    8000201c:	f406                	sd	ra,40(sp)
    8000201e:	f022                	sd	s0,32(sp)
    80002020:	ec26                	sd	s1,24(sp)
    80002022:	e84a                	sd	s2,16(sp)
    80002024:	e44e                	sd	s3,8(sp)
    80002026:	e052                	sd	s4,0(sp)
    80002028:	1800                	addi	s0,sp,48
    8000202a:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    8000202c:	00000097          	auipc	ra,0x0
    80002030:	b6e080e7          	jalr	-1170(ra) # 80001b9a <myproc>
    80002034:	89aa                	mv	s3,a0
  if(p == initproc)
    80002036:	00007797          	auipc	a5,0x7
    8000203a:	fe27b783          	ld	a5,-30(a5) # 80009018 <initproc>
    8000203e:	0d850493          	addi	s1,a0,216
    80002042:	15850913          	addi	s2,a0,344
    80002046:	02a79363          	bne	a5,a0,8000206c <exit+0x52>
    panic("init exiting");
    8000204a:	00006517          	auipc	a0,0x6
    8000204e:	26e50513          	addi	a0,a0,622 # 800082b8 <digits+0x278>
    80002052:	ffffe097          	auipc	ra,0xffffe
    80002056:	4f6080e7          	jalr	1270(ra) # 80000548 <panic>
      fileclose(f);
    8000205a:	00002097          	auipc	ra,0x2
    8000205e:	782080e7          	jalr	1922(ra) # 800047dc <fileclose>
      p->ofile[fd] = 0;
    80002062:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    80002066:	04a1                	addi	s1,s1,8
    80002068:	01248563          	beq	s1,s2,80002072 <exit+0x58>
    if(p->ofile[fd]){
    8000206c:	6088                	ld	a0,0(s1)
    8000206e:	f575                	bnez	a0,8000205a <exit+0x40>
    80002070:	bfdd                	j	80002066 <exit+0x4c>
  begin_op();
    80002072:	00002097          	auipc	ra,0x2
    80002076:	298080e7          	jalr	664(ra) # 8000430a <begin_op>
  iput(p->cwd);
    8000207a:	1589b503          	ld	a0,344(s3)
    8000207e:	00002097          	auipc	ra,0x2
    80002082:	a8a080e7          	jalr	-1398(ra) # 80003b08 <iput>
  end_op();
    80002086:	00002097          	auipc	ra,0x2
    8000208a:	304080e7          	jalr	772(ra) # 8000438a <end_op>
  p->cwd = 0;
    8000208e:	1409bc23          	sd	zero,344(s3)
  acquire(&initproc->lock);
    80002092:	00007497          	auipc	s1,0x7
    80002096:	f8648493          	addi	s1,s1,-122 # 80009018 <initproc>
    8000209a:	6088                	ld	a0,0(s1)
    8000209c:	fffff097          	auipc	ra,0xfffff
    800020a0:	b74080e7          	jalr	-1164(ra) # 80000c10 <acquire>
  wakeup1(initproc);
    800020a4:	6088                	ld	a0,0(s1)
    800020a6:	00000097          	auipc	ra,0x0
    800020aa:	9b4080e7          	jalr	-1612(ra) # 80001a5a <wakeup1>
  release(&initproc->lock);
    800020ae:	6088                	ld	a0,0(s1)
    800020b0:	fffff097          	auipc	ra,0xfffff
    800020b4:	c14080e7          	jalr	-1004(ra) # 80000cc4 <release>
  acquire(&p->lock);
    800020b8:	854e                	mv	a0,s3
    800020ba:	fffff097          	auipc	ra,0xfffff
    800020be:	b56080e7          	jalr	-1194(ra) # 80000c10 <acquire>
  struct proc *original_parent = p->parent;
    800020c2:	0209b483          	ld	s1,32(s3)
  release(&p->lock);
    800020c6:	854e                	mv	a0,s3
    800020c8:	fffff097          	auipc	ra,0xfffff
    800020cc:	bfc080e7          	jalr	-1028(ra) # 80000cc4 <release>
  acquire(&original_parent->lock);
    800020d0:	8526                	mv	a0,s1
    800020d2:	fffff097          	auipc	ra,0xfffff
    800020d6:	b3e080e7          	jalr	-1218(ra) # 80000c10 <acquire>
  acquire(&p->lock);
    800020da:	854e                	mv	a0,s3
    800020dc:	fffff097          	auipc	ra,0xfffff
    800020e0:	b34080e7          	jalr	-1228(ra) # 80000c10 <acquire>
  reparent(p);
    800020e4:	854e                	mv	a0,s3
    800020e6:	00000097          	auipc	ra,0x0
    800020ea:	d26080e7          	jalr	-730(ra) # 80001e0c <reparent>
  wakeup1(original_parent);
    800020ee:	8526                	mv	a0,s1
    800020f0:	00000097          	auipc	ra,0x0
    800020f4:	96a080e7          	jalr	-1686(ra) # 80001a5a <wakeup1>
  p->xstate = status;
    800020f8:	0349aa23          	sw	s4,52(s3)
  p->state = ZOMBIE;
    800020fc:	4791                	li	a5,4
    800020fe:	00f9ac23          	sw	a5,24(s3)
  release(&original_parent->lock);
    80002102:	8526                	mv	a0,s1
    80002104:	fffff097          	auipc	ra,0xfffff
    80002108:	bc0080e7          	jalr	-1088(ra) # 80000cc4 <release>
  sched();
    8000210c:	00000097          	auipc	ra,0x0
    80002110:	e38080e7          	jalr	-456(ra) # 80001f44 <sched>
  panic("zombie exit");
    80002114:	00006517          	auipc	a0,0x6
    80002118:	1b450513          	addi	a0,a0,436 # 800082c8 <digits+0x288>
    8000211c:	ffffe097          	auipc	ra,0xffffe
    80002120:	42c080e7          	jalr	1068(ra) # 80000548 <panic>

0000000080002124 <yield>:
{
    80002124:	1101                	addi	sp,sp,-32
    80002126:	ec06                	sd	ra,24(sp)
    80002128:	e822                	sd	s0,16(sp)
    8000212a:	e426                	sd	s1,8(sp)
    8000212c:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    8000212e:	00000097          	auipc	ra,0x0
    80002132:	a6c080e7          	jalr	-1428(ra) # 80001b9a <myproc>
    80002136:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002138:	fffff097          	auipc	ra,0xfffff
    8000213c:	ad8080e7          	jalr	-1320(ra) # 80000c10 <acquire>
  p->state = RUNNABLE;
    80002140:	4789                	li	a5,2
    80002142:	cc9c                	sw	a5,24(s1)
  sched();
    80002144:	00000097          	auipc	ra,0x0
    80002148:	e00080e7          	jalr	-512(ra) # 80001f44 <sched>
  release(&p->lock);
    8000214c:	8526                	mv	a0,s1
    8000214e:	fffff097          	auipc	ra,0xfffff
    80002152:	b76080e7          	jalr	-1162(ra) # 80000cc4 <release>
}
    80002156:	60e2                	ld	ra,24(sp)
    80002158:	6442                	ld	s0,16(sp)
    8000215a:	64a2                	ld	s1,8(sp)
    8000215c:	6105                	addi	sp,sp,32
    8000215e:	8082                	ret

0000000080002160 <sleep>:
{
    80002160:	7179                	addi	sp,sp,-48
    80002162:	f406                	sd	ra,40(sp)
    80002164:	f022                	sd	s0,32(sp)
    80002166:	ec26                	sd	s1,24(sp)
    80002168:	e84a                	sd	s2,16(sp)
    8000216a:	e44e                	sd	s3,8(sp)
    8000216c:	1800                	addi	s0,sp,48
    8000216e:	89aa                	mv	s3,a0
    80002170:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002172:	00000097          	auipc	ra,0x0
    80002176:	a28080e7          	jalr	-1496(ra) # 80001b9a <myproc>
    8000217a:	84aa                	mv	s1,a0
  if(lk != &p->lock){  //DOC: sleeplock0
    8000217c:	05250663          	beq	a0,s2,800021c8 <sleep+0x68>
    acquire(&p->lock);  //DOC: sleeplock1
    80002180:	fffff097          	auipc	ra,0xfffff
    80002184:	a90080e7          	jalr	-1392(ra) # 80000c10 <acquire>
    release(lk);
    80002188:	854a                	mv	a0,s2
    8000218a:	fffff097          	auipc	ra,0xfffff
    8000218e:	b3a080e7          	jalr	-1222(ra) # 80000cc4 <release>
  p->chan = chan;
    80002192:	0334b423          	sd	s3,40(s1)
  p->state = SLEEPING;
    80002196:	4785                	li	a5,1
    80002198:	cc9c                	sw	a5,24(s1)
  sched();
    8000219a:	00000097          	auipc	ra,0x0
    8000219e:	daa080e7          	jalr	-598(ra) # 80001f44 <sched>
  p->chan = 0;
    800021a2:	0204b423          	sd	zero,40(s1)
    release(&p->lock);
    800021a6:	8526                	mv	a0,s1
    800021a8:	fffff097          	auipc	ra,0xfffff
    800021ac:	b1c080e7          	jalr	-1252(ra) # 80000cc4 <release>
    acquire(lk);
    800021b0:	854a                	mv	a0,s2
    800021b2:	fffff097          	auipc	ra,0xfffff
    800021b6:	a5e080e7          	jalr	-1442(ra) # 80000c10 <acquire>
}
    800021ba:	70a2                	ld	ra,40(sp)
    800021bc:	7402                	ld	s0,32(sp)
    800021be:	64e2                	ld	s1,24(sp)
    800021c0:	6942                	ld	s2,16(sp)
    800021c2:	69a2                	ld	s3,8(sp)
    800021c4:	6145                	addi	sp,sp,48
    800021c6:	8082                	ret
  p->chan = chan;
    800021c8:	03353423          	sd	s3,40(a0)
  p->state = SLEEPING;
    800021cc:	4785                	li	a5,1
    800021ce:	cd1c                	sw	a5,24(a0)
  sched();
    800021d0:	00000097          	auipc	ra,0x0
    800021d4:	d74080e7          	jalr	-652(ra) # 80001f44 <sched>
  p->chan = 0;
    800021d8:	0204b423          	sd	zero,40(s1)
  if(lk != &p->lock){
    800021dc:	bff9                	j	800021ba <sleep+0x5a>

00000000800021de <wakeup>:
{
    800021de:	7139                	addi	sp,sp,-64
    800021e0:	fc06                	sd	ra,56(sp)
    800021e2:	f822                	sd	s0,48(sp)
    800021e4:	f426                	sd	s1,40(sp)
    800021e6:	f04a                	sd	s2,32(sp)
    800021e8:	ec4e                	sd	s3,24(sp)
    800021ea:	e852                	sd	s4,16(sp)
    800021ec:	e456                	sd	s5,8(sp)
    800021ee:	0080                	addi	s0,sp,64
    800021f0:	8a2a                	mv	s4,a0
  for(p = proc; p < &proc[NPROC]; p++) {
    800021f2:	00010497          	auipc	s1,0x10
    800021f6:	b7648493          	addi	s1,s1,-1162 # 80011d68 <proc>
    if(p->state == SLEEPING && p->chan == chan) {
    800021fa:	4985                	li	s3,1
      p->state = RUNNABLE;
    800021fc:	4a89                	li	s5,2
  for(p = proc; p < &proc[NPROC]; p++) {
    800021fe:	00015917          	auipc	s2,0x15
    80002202:	76a90913          	addi	s2,s2,1898 # 80017968 <tickslock>
    80002206:	a821                	j	8000221e <wakeup+0x40>
      p->state = RUNNABLE;
    80002208:	0154ac23          	sw	s5,24(s1)
    release(&p->lock);
    8000220c:	8526                	mv	a0,s1
    8000220e:	fffff097          	auipc	ra,0xfffff
    80002212:	ab6080e7          	jalr	-1354(ra) # 80000cc4 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80002216:	17048493          	addi	s1,s1,368
    8000221a:	01248e63          	beq	s1,s2,80002236 <wakeup+0x58>
    acquire(&p->lock);
    8000221e:	8526                	mv	a0,s1
    80002220:	fffff097          	auipc	ra,0xfffff
    80002224:	9f0080e7          	jalr	-1552(ra) # 80000c10 <acquire>
    if(p->state == SLEEPING && p->chan == chan) {
    80002228:	4c9c                	lw	a5,24(s1)
    8000222a:	ff3791e3          	bne	a5,s3,8000220c <wakeup+0x2e>
    8000222e:	749c                	ld	a5,40(s1)
    80002230:	fd479ee3          	bne	a5,s4,8000220c <wakeup+0x2e>
    80002234:	bfd1                	j	80002208 <wakeup+0x2a>
}
    80002236:	70e2                	ld	ra,56(sp)
    80002238:	7442                	ld	s0,48(sp)
    8000223a:	74a2                	ld	s1,40(sp)
    8000223c:	7902                	ld	s2,32(sp)
    8000223e:	69e2                	ld	s3,24(sp)
    80002240:	6a42                	ld	s4,16(sp)
    80002242:	6aa2                	ld	s5,8(sp)
    80002244:	6121                	addi	sp,sp,64
    80002246:	8082                	ret

0000000080002248 <kill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kill(int pid)
{
    80002248:	7179                	addi	sp,sp,-48
    8000224a:	f406                	sd	ra,40(sp)
    8000224c:	f022                	sd	s0,32(sp)
    8000224e:	ec26                	sd	s1,24(sp)
    80002250:	e84a                	sd	s2,16(sp)
    80002252:	e44e                	sd	s3,8(sp)
    80002254:	1800                	addi	s0,sp,48
    80002256:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    80002258:	00010497          	auipc	s1,0x10
    8000225c:	b1048493          	addi	s1,s1,-1264 # 80011d68 <proc>
    80002260:	00015997          	auipc	s3,0x15
    80002264:	70898993          	addi	s3,s3,1800 # 80017968 <tickslock>
    acquire(&p->lock);
    80002268:	8526                	mv	a0,s1
    8000226a:	fffff097          	auipc	ra,0xfffff
    8000226e:	9a6080e7          	jalr	-1626(ra) # 80000c10 <acquire>
    if(p->pid == pid){
    80002272:	5c9c                	lw	a5,56(s1)
    80002274:	01278d63          	beq	a5,s2,8000228e <kill+0x46>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002278:	8526                	mv	a0,s1
    8000227a:	fffff097          	auipc	ra,0xfffff
    8000227e:	a4a080e7          	jalr	-1462(ra) # 80000cc4 <release>
  for(p = proc; p < &proc[NPROC]; p++){
    80002282:	17048493          	addi	s1,s1,368
    80002286:	ff3491e3          	bne	s1,s3,80002268 <kill+0x20>
  }
  return -1;
    8000228a:	557d                	li	a0,-1
    8000228c:	a829                	j	800022a6 <kill+0x5e>
      p->killed = 1;
    8000228e:	4785                	li	a5,1
    80002290:	d89c                	sw	a5,48(s1)
      if(p->state == SLEEPING){
    80002292:	4c98                	lw	a4,24(s1)
    80002294:	4785                	li	a5,1
    80002296:	00f70f63          	beq	a4,a5,800022b4 <kill+0x6c>
      release(&p->lock);
    8000229a:	8526                	mv	a0,s1
    8000229c:	fffff097          	auipc	ra,0xfffff
    800022a0:	a28080e7          	jalr	-1496(ra) # 80000cc4 <release>
      return 0;
    800022a4:	4501                	li	a0,0
}
    800022a6:	70a2                	ld	ra,40(sp)
    800022a8:	7402                	ld	s0,32(sp)
    800022aa:	64e2                	ld	s1,24(sp)
    800022ac:	6942                	ld	s2,16(sp)
    800022ae:	69a2                	ld	s3,8(sp)
    800022b0:	6145                	addi	sp,sp,48
    800022b2:	8082                	ret
        p->state = RUNNABLE;
    800022b4:	4789                	li	a5,2
    800022b6:	cc9c                	sw	a5,24(s1)
    800022b8:	b7cd                	j	8000229a <kill+0x52>

00000000800022ba <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    800022ba:	7179                	addi	sp,sp,-48
    800022bc:	f406                	sd	ra,40(sp)
    800022be:	f022                	sd	s0,32(sp)
    800022c0:	ec26                	sd	s1,24(sp)
    800022c2:	e84a                	sd	s2,16(sp)
    800022c4:	e44e                	sd	s3,8(sp)
    800022c6:	e052                	sd	s4,0(sp)
    800022c8:	1800                	addi	s0,sp,48
    800022ca:	84aa                	mv	s1,a0
    800022cc:	892e                	mv	s2,a1
    800022ce:	89b2                	mv	s3,a2
    800022d0:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800022d2:	00000097          	auipc	ra,0x0
    800022d6:	8c8080e7          	jalr	-1848(ra) # 80001b9a <myproc>
  if(user_dst){
    800022da:	c08d                	beqz	s1,800022fc <either_copyout+0x42>
    return copyout(p->pagetable, dst, src, len);
    800022dc:	86d2                	mv	a3,s4
    800022de:	864e                	mv	a2,s3
    800022e0:	85ca                	mv	a1,s2
    800022e2:	6928                	ld	a0,80(a0)
    800022e4:	fffff097          	auipc	ra,0xfffff
    800022e8:	3fe080e7          	jalr	1022(ra) # 800016e2 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    800022ec:	70a2                	ld	ra,40(sp)
    800022ee:	7402                	ld	s0,32(sp)
    800022f0:	64e2                	ld	s1,24(sp)
    800022f2:	6942                	ld	s2,16(sp)
    800022f4:	69a2                	ld	s3,8(sp)
    800022f6:	6a02                	ld	s4,0(sp)
    800022f8:	6145                	addi	sp,sp,48
    800022fa:	8082                	ret
    memmove((char *)dst, src, len);
    800022fc:	000a061b          	sext.w	a2,s4
    80002300:	85ce                	mv	a1,s3
    80002302:	854a                	mv	a0,s2
    80002304:	fffff097          	auipc	ra,0xfffff
    80002308:	a68080e7          	jalr	-1432(ra) # 80000d6c <memmove>
    return 0;
    8000230c:	8526                	mv	a0,s1
    8000230e:	bff9                	j	800022ec <either_copyout+0x32>

0000000080002310 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80002310:	7179                	addi	sp,sp,-48
    80002312:	f406                	sd	ra,40(sp)
    80002314:	f022                	sd	s0,32(sp)
    80002316:	ec26                	sd	s1,24(sp)
    80002318:	e84a                	sd	s2,16(sp)
    8000231a:	e44e                	sd	s3,8(sp)
    8000231c:	e052                	sd	s4,0(sp)
    8000231e:	1800                	addi	s0,sp,48
    80002320:	892a                	mv	s2,a0
    80002322:	84ae                	mv	s1,a1
    80002324:	89b2                	mv	s3,a2
    80002326:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80002328:	00000097          	auipc	ra,0x0
    8000232c:	872080e7          	jalr	-1934(ra) # 80001b9a <myproc>
  if(user_src){
    80002330:	c08d                	beqz	s1,80002352 <either_copyin+0x42>
    return copyin(p->pagetable, dst, src, len);
    80002332:	86d2                	mv	a3,s4
    80002334:	864e                	mv	a2,s3
    80002336:	85ca                	mv	a1,s2
    80002338:	6928                	ld	a0,80(a0)
    8000233a:	fffff097          	auipc	ra,0xfffff
    8000233e:	434080e7          	jalr	1076(ra) # 8000176e <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    80002342:	70a2                	ld	ra,40(sp)
    80002344:	7402                	ld	s0,32(sp)
    80002346:	64e2                	ld	s1,24(sp)
    80002348:	6942                	ld	s2,16(sp)
    8000234a:	69a2                	ld	s3,8(sp)
    8000234c:	6a02                	ld	s4,0(sp)
    8000234e:	6145                	addi	sp,sp,48
    80002350:	8082                	ret
    memmove(dst, (char*)src, len);
    80002352:	000a061b          	sext.w	a2,s4
    80002356:	85ce                	mv	a1,s3
    80002358:	854a                	mv	a0,s2
    8000235a:	fffff097          	auipc	ra,0xfffff
    8000235e:	a12080e7          	jalr	-1518(ra) # 80000d6c <memmove>
    return 0;
    80002362:	8526                	mv	a0,s1
    80002364:	bff9                	j	80002342 <either_copyin+0x32>

0000000080002366 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    80002366:	715d                	addi	sp,sp,-80
    80002368:	e486                	sd	ra,72(sp)
    8000236a:	e0a2                	sd	s0,64(sp)
    8000236c:	fc26                	sd	s1,56(sp)
    8000236e:	f84a                	sd	s2,48(sp)
    80002370:	f44e                	sd	s3,40(sp)
    80002372:	f052                	sd	s4,32(sp)
    80002374:	ec56                	sd	s5,24(sp)
    80002376:	e85a                	sd	s6,16(sp)
    80002378:	e45e                	sd	s7,8(sp)
    8000237a:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    8000237c:	00006517          	auipc	a0,0x6
    80002380:	d4c50513          	addi	a0,a0,-692 # 800080c8 <digits+0x88>
    80002384:	ffffe097          	auipc	ra,0xffffe
    80002388:	20e080e7          	jalr	526(ra) # 80000592 <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    8000238c:	00010497          	auipc	s1,0x10
    80002390:	b3c48493          	addi	s1,s1,-1220 # 80011ec8 <proc+0x160>
    80002394:	00015917          	auipc	s2,0x15
    80002398:	73490913          	addi	s2,s2,1844 # 80017ac8 <bcache+0x148>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000239c:	4b11                	li	s6,4
      state = states[p->state];
    else
      state = "???";
    8000239e:	00006997          	auipc	s3,0x6
    800023a2:	f3a98993          	addi	s3,s3,-198 # 800082d8 <digits+0x298>
    printf("%d %s %s", p->pid, state, p->name);
    800023a6:	00006a97          	auipc	s5,0x6
    800023aa:	f3aa8a93          	addi	s5,s5,-198 # 800082e0 <digits+0x2a0>
    printf("\n");
    800023ae:	00006a17          	auipc	s4,0x6
    800023b2:	d1aa0a13          	addi	s4,s4,-742 # 800080c8 <digits+0x88>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800023b6:	00006b97          	auipc	s7,0x6
    800023ba:	f7ab8b93          	addi	s7,s7,-134 # 80008330 <states.1742>
    800023be:	a00d                	j	800023e0 <procdump+0x7a>
    printf("%d %s %s", p->pid, state, p->name);
    800023c0:	ed86a583          	lw	a1,-296(a3)
    800023c4:	8556                	mv	a0,s5
    800023c6:	ffffe097          	auipc	ra,0xffffe
    800023ca:	1cc080e7          	jalr	460(ra) # 80000592 <printf>
    printf("\n");
    800023ce:	8552                	mv	a0,s4
    800023d0:	ffffe097          	auipc	ra,0xffffe
    800023d4:	1c2080e7          	jalr	450(ra) # 80000592 <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    800023d8:	17048493          	addi	s1,s1,368
    800023dc:	03248163          	beq	s1,s2,800023fe <procdump+0x98>
    if(p->state == UNUSED)
    800023e0:	86a6                	mv	a3,s1
    800023e2:	eb84a783          	lw	a5,-328(s1)
    800023e6:	dbed                	beqz	a5,800023d8 <procdump+0x72>
      state = "???";
    800023e8:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800023ea:	fcfb6be3          	bltu	s6,a5,800023c0 <procdump+0x5a>
    800023ee:	1782                	slli	a5,a5,0x20
    800023f0:	9381                	srli	a5,a5,0x20
    800023f2:	078e                	slli	a5,a5,0x3
    800023f4:	97de                	add	a5,a5,s7
    800023f6:	6390                	ld	a2,0(a5)
    800023f8:	f661                	bnez	a2,800023c0 <procdump+0x5a>
      state = "???";
    800023fa:	864e                	mv	a2,s3
    800023fc:	b7d1                	j	800023c0 <procdump+0x5a>
  }
}
    800023fe:	60a6                	ld	ra,72(sp)
    80002400:	6406                	ld	s0,64(sp)
    80002402:	74e2                	ld	s1,56(sp)
    80002404:	7942                	ld	s2,48(sp)
    80002406:	79a2                	ld	s3,40(sp)
    80002408:	7a02                	ld	s4,32(sp)
    8000240a:	6ae2                	ld	s5,24(sp)
    8000240c:	6b42                	ld	s6,16(sp)
    8000240e:	6ba2                	ld	s7,8(sp)
    80002410:	6161                	addi	sp,sp,80
    80002412:	8082                	ret

0000000080002414 <proc_freekernelpt>:

void
proc_freekernelpt(pagetable_t kernelpt){
    80002414:	7179                	addi	sp,sp,-48
    80002416:	f406                	sd	ra,40(sp)
    80002418:	f022                	sd	s0,32(sp)
    8000241a:	ec26                	sd	s1,24(sp)
    8000241c:	e84a                	sd	s2,16(sp)
    8000241e:	e44e                	sd	s3,8(sp)
    80002420:	1800                	addi	s0,sp,48
    80002422:	89aa                	mv	s3,a0
  // 和freewalk 相似
  // 一个页表中有 2^9 = 512 个 PTE
  for(int i = 0; i < 512; i++){
    80002424:	84aa                	mv	s1,a0
    80002426:	6905                	lui	s2,0x1
    80002428:	992a                	add	s2,s2,a0
    8000242a:	a811                	j	8000243e <proc_freekernelpt+0x2a>
    pte_t pte = kernelpt[i];
    if((pte & PTE_V)){    //PTE有效
      kernelpt[i] = 0;
      if((pte & (PTE_R | PTE_W | PTE_X)) == 0){
        uint64 child = PTE2PA(pte);
    8000242c:	8129                	srli	a0,a0,0xa
        proc_freekernelpt((pagetable_t)child);
    8000242e:	0532                	slli	a0,a0,0xc
    80002430:	00000097          	auipc	ra,0x0
    80002434:	fe4080e7          	jalr	-28(ra) # 80002414 <proc_freekernelpt>
  for(int i = 0; i < 512; i++){
    80002438:	04a1                	addi	s1,s1,8
    8000243a:	01248c63          	beq	s1,s2,80002452 <proc_freekernelpt+0x3e>
    pte_t pte = kernelpt[i];
    8000243e:	6088                	ld	a0,0(s1)
    if((pte & PTE_V)){    //PTE有效
    80002440:	00157793          	andi	a5,a0,1
    80002444:	dbf5                	beqz	a5,80002438 <proc_freekernelpt+0x24>
      kernelpt[i] = 0;
    80002446:	0004b023          	sd	zero,0(s1)
      if((pte & (PTE_R | PTE_W | PTE_X)) == 0){
    8000244a:	00e57793          	andi	a5,a0,14
    8000244e:	f7ed                	bnez	a5,80002438 <proc_freekernelpt+0x24>
    80002450:	bff1                	j	8000242c <proc_freekernelpt+0x18>
      }
    }
  }
  kfree((void*)kernelpt);
    80002452:	854e                	mv	a0,s3
    80002454:	ffffe097          	auipc	ra,0xffffe
    80002458:	5d0080e7          	jalr	1488(ra) # 80000a24 <kfree>
}
    8000245c:	70a2                	ld	ra,40(sp)
    8000245e:	7402                	ld	s0,32(sp)
    80002460:	64e2                	ld	s1,24(sp)
    80002462:	6942                	ld	s2,16(sp)
    80002464:	69a2                	ld	s3,8(sp)
    80002466:	6145                	addi	sp,sp,48
    80002468:	8082                	ret

000000008000246a <freeproc>:
{
    8000246a:	1101                	addi	sp,sp,-32
    8000246c:	ec06                	sd	ra,24(sp)
    8000246e:	e822                	sd	s0,16(sp)
    80002470:	e426                	sd	s1,8(sp)
    80002472:	1000                	addi	s0,sp,32
    80002474:	84aa                	mv	s1,a0
  if(p->trapframe)
    80002476:	7128                	ld	a0,96(a0)
    80002478:	c509                	beqz	a0,80002482 <freeproc+0x18>
    kfree((void*)p->trapframe);
    8000247a:	ffffe097          	auipc	ra,0xffffe
    8000247e:	5aa080e7          	jalr	1450(ra) # 80000a24 <kfree>
  p->trapframe = 0;
    80002482:	0604b023          	sd	zero,96(s1)
  if(p->pagetable)
    80002486:	68a8                	ld	a0,80(s1)
    80002488:	c511                	beqz	a0,80002494 <freeproc+0x2a>
    proc_freepagetable(p->pagetable, p->sz);
    8000248a:	64ac                	ld	a1,72(s1)
    8000248c:	00000097          	auipc	ra,0x0
    80002490:	86e080e7          	jalr	-1938(ra) # 80001cfa <proc_freepagetable>
  p->pagetable = 0;
    80002494:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80002498:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    8000249c:	0204ac23          	sw	zero,56(s1)
  p->parent = 0;
    800024a0:	0204b023          	sd	zero,32(s1)
  p->name[0] = 0;
    800024a4:	16048023          	sb	zero,352(s1)
  p->chan = 0;
    800024a8:	0204b423          	sd	zero,40(s1)
  p->killed = 0;
    800024ac:	0204a823          	sw	zero,48(s1)
  p->xstate = 0;
    800024b0:	0204aa23          	sw	zero,52(s1)
  if(p->kstack)
    800024b4:	60ac                	ld	a1,64(s1)
    800024b6:	e195                	bnez	a1,800024da <freeproc+0x70>
  p->kstack = 0;
    800024b8:	0404b023          	sd	zero,64(s1)
  if(p->kernel_pagetable){
    800024bc:	6ca8                	ld	a0,88(s1)
    800024be:	c509                	beqz	a0,800024c8 <freeproc+0x5e>
    proc_freekernelpt(p->kernel_pagetable);
    800024c0:	00000097          	auipc	ra,0x0
    800024c4:	f54080e7          	jalr	-172(ra) # 80002414 <proc_freekernelpt>
  p->kernel_pagetable = 0;
    800024c8:	0404bc23          	sd	zero,88(s1)
  p->state = UNUSED;
    800024cc:	0004ac23          	sw	zero,24(s1)
}
    800024d0:	60e2                	ld	ra,24(sp)
    800024d2:	6442                	ld	s0,16(sp)
    800024d4:	64a2                	ld	s1,8(sp)
    800024d6:	6105                	addi	sp,sp,32
    800024d8:	8082                	ret
    uvmunmap(p->kernel_pagetable, p->kstack, 1, 1);
    800024da:	4685                	li	a3,1
    800024dc:	4605                	li	a2,1
    800024de:	6ca8                	ld	a0,88(s1)
    800024e0:	fffff097          	auipc	ra,0xfffff
    800024e4:	e06080e7          	jalr	-506(ra) # 800012e6 <uvmunmap>
    800024e8:	bfc1                	j	800024b8 <freeproc+0x4e>

00000000800024ea <allocproc>:
{
    800024ea:	1101                	addi	sp,sp,-32
    800024ec:	ec06                	sd	ra,24(sp)
    800024ee:	e822                	sd	s0,16(sp)
    800024f0:	e426                	sd	s1,8(sp)
    800024f2:	e04a                	sd	s2,0(sp)
    800024f4:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    800024f6:	00010497          	auipc	s1,0x10
    800024fa:	87248493          	addi	s1,s1,-1934 # 80011d68 <proc>
    800024fe:	00015917          	auipc	s2,0x15
    80002502:	46a90913          	addi	s2,s2,1130 # 80017968 <tickslock>
    acquire(&p->lock);
    80002506:	8526                	mv	a0,s1
    80002508:	ffffe097          	auipc	ra,0xffffe
    8000250c:	708080e7          	jalr	1800(ra) # 80000c10 <acquire>
    if(p->state == UNUSED) {
    80002510:	4c9c                	lw	a5,24(s1)
    80002512:	cf81                	beqz	a5,8000252a <allocproc+0x40>
      release(&p->lock);
    80002514:	8526                	mv	a0,s1
    80002516:	ffffe097          	auipc	ra,0xffffe
    8000251a:	7ae080e7          	jalr	1966(ra) # 80000cc4 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    8000251e:	17048493          	addi	s1,s1,368
    80002522:	ff2492e3          	bne	s1,s2,80002506 <allocproc+0x1c>
  return 0;
    80002526:	4481                	li	s1,0
    80002528:	a065                	j	800025d0 <allocproc+0xe6>
  p->pid = allocpid();
    8000252a:	fffff097          	auipc	ra,0xfffff
    8000252e:	6ee080e7          	jalr	1774(ra) # 80001c18 <allocpid>
    80002532:	dc88                	sw	a0,56(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80002534:	ffffe097          	auipc	ra,0xffffe
    80002538:	5ec080e7          	jalr	1516(ra) # 80000b20 <kalloc>
    8000253c:	892a                	mv	s2,a0
    8000253e:	f0a8                	sd	a0,96(s1)
    80002540:	cd59                	beqz	a0,800025de <allocproc+0xf4>
  p->pagetable = proc_pagetable(p);
    80002542:	8526                	mv	a0,s1
    80002544:	fffff097          	auipc	ra,0xfffff
    80002548:	71a080e7          	jalr	1818(ra) # 80001c5e <proc_pagetable>
    8000254c:	892a                	mv	s2,a0
    8000254e:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80002550:	cd51                	beqz	a0,800025ec <allocproc+0x102>
  p->kernel_pagetable = proc_kpt_init();
    80002552:	fffff097          	auipc	ra,0xfffff
    80002556:	37a080e7          	jalr	890(ra) # 800018cc <proc_kpt_init>
    8000255a:	892a                	mv	s2,a0
    8000255c:	eca8                	sd	a0,88(s1)
  if(p->kernel_pagetable == 0){
    8000255e:	c15d                	beqz	a0,80002604 <allocproc+0x11a>
  char *pa = kalloc();
    80002560:	ffffe097          	auipc	ra,0xffffe
    80002564:	5c0080e7          	jalr	1472(ra) # 80000b20 <kalloc>
    80002568:	862a                	mv	a2,a0
  if(pa == 0)
    8000256a:	c94d                	beqz	a0,8000261c <allocproc+0x132>
  uint64 va = KSTACK((int) (p - proc));
    8000256c:	0000f797          	auipc	a5,0xf
    80002570:	7fc78793          	addi	a5,a5,2044 # 80011d68 <proc>
    80002574:	40f487b3          	sub	a5,s1,a5
    80002578:	8791                	srai	a5,a5,0x4
    8000257a:	00006717          	auipc	a4,0x6
    8000257e:	a8673703          	ld	a4,-1402(a4) # 80008000 <etext>
    80002582:	02e787b3          	mul	a5,a5,a4
    80002586:	2785                	addiw	a5,a5,1
    80002588:	00d7979b          	slliw	a5,a5,0xd
    8000258c:	04000937          	lui	s2,0x4000
    80002590:	197d                	addi	s2,s2,-1
    80002592:	0932                	slli	s2,s2,0xc
    80002594:	40f90933          	sub	s2,s2,a5
  uvmmap(p->kernel_pagetable,va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80002598:	4719                	li	a4,6
    8000259a:	6685                	lui	a3,0x1
    8000259c:	85ca                	mv	a1,s2
    8000259e:	6ca8                	ld	a0,88(s1)
    800025a0:	fffff097          	auipc	ra,0xfffff
    800025a4:	2fc080e7          	jalr	764(ra) # 8000189c <uvmmap>
  p->kstack = va;
    800025a8:	0524b023          	sd	s2,64(s1)
  memset(&p->context, 0, sizeof(p->context));
    800025ac:	07000613          	li	a2,112
    800025b0:	4581                	li	a1,0
    800025b2:	06848513          	addi	a0,s1,104
    800025b6:	ffffe097          	auipc	ra,0xffffe
    800025ba:	756080e7          	jalr	1878(ra) # 80000d0c <memset>
  p->context.ra = (uint64)forkret;
    800025be:	fffff797          	auipc	a5,0xfffff
    800025c2:	61478793          	addi	a5,a5,1556 # 80001bd2 <forkret>
    800025c6:	f4bc                	sd	a5,104(s1)
  p->context.sp = p->kstack + PGSIZE;
    800025c8:	60bc                	ld	a5,64(s1)
    800025ca:	6705                	lui	a4,0x1
    800025cc:	97ba                	add	a5,a5,a4
    800025ce:	f8bc                	sd	a5,112(s1)
}
    800025d0:	8526                	mv	a0,s1
    800025d2:	60e2                	ld	ra,24(sp)
    800025d4:	6442                	ld	s0,16(sp)
    800025d6:	64a2                	ld	s1,8(sp)
    800025d8:	6902                	ld	s2,0(sp)
    800025da:	6105                	addi	sp,sp,32
    800025dc:	8082                	ret
    release(&p->lock);
    800025de:	8526                	mv	a0,s1
    800025e0:	ffffe097          	auipc	ra,0xffffe
    800025e4:	6e4080e7          	jalr	1764(ra) # 80000cc4 <release>
    return 0;
    800025e8:	84ca                	mv	s1,s2
    800025ea:	b7dd                	j	800025d0 <allocproc+0xe6>
    freeproc(p);
    800025ec:	8526                	mv	a0,s1
    800025ee:	00000097          	auipc	ra,0x0
    800025f2:	e7c080e7          	jalr	-388(ra) # 8000246a <freeproc>
    release(&p->lock);
    800025f6:	8526                	mv	a0,s1
    800025f8:	ffffe097          	auipc	ra,0xffffe
    800025fc:	6cc080e7          	jalr	1740(ra) # 80000cc4 <release>
    return 0;
    80002600:	84ca                	mv	s1,s2
    80002602:	b7f9                	j	800025d0 <allocproc+0xe6>
    freeproc(p);
    80002604:	8526                	mv	a0,s1
    80002606:	00000097          	auipc	ra,0x0
    8000260a:	e64080e7          	jalr	-412(ra) # 8000246a <freeproc>
    release(&p->lock);
    8000260e:	8526                	mv	a0,s1
    80002610:	ffffe097          	auipc	ra,0xffffe
    80002614:	6b4080e7          	jalr	1716(ra) # 80000cc4 <release>
    return 0;
    80002618:	84ca                	mv	s1,s2
    8000261a:	bf5d                	j	800025d0 <allocproc+0xe6>
    panic("kalloc");
    8000261c:	00006517          	auipc	a0,0x6
    80002620:	c4c50513          	addi	a0,a0,-948 # 80008268 <digits+0x228>
    80002624:	ffffe097          	auipc	ra,0xffffe
    80002628:	f24080e7          	jalr	-220(ra) # 80000548 <panic>

000000008000262c <userinit>:
{
    8000262c:	1101                	addi	sp,sp,-32
    8000262e:	ec06                	sd	ra,24(sp)
    80002630:	e822                	sd	s0,16(sp)
    80002632:	e426                	sd	s1,8(sp)
    80002634:	e04a                	sd	s2,0(sp)
    80002636:	1000                	addi	s0,sp,32
  p = allocproc();
    80002638:	00000097          	auipc	ra,0x0
    8000263c:	eb2080e7          	jalr	-334(ra) # 800024ea <allocproc>
    80002640:	84aa                	mv	s1,a0
  initproc = p;
    80002642:	00007797          	auipc	a5,0x7
    80002646:	9ca7bb23          	sd	a0,-1578(a5) # 80009018 <initproc>
  uvminit(p->pagetable, initcode, sizeof(initcode));
    8000264a:	03400613          	li	a2,52
    8000264e:	00006597          	auipc	a1,0x6
    80002652:	29258593          	addi	a1,a1,658 # 800088e0 <initcode>
    80002656:	6928                	ld	a0,80(a0)
    80002658:	fffff097          	auipc	ra,0xfffff
    8000265c:	d80080e7          	jalr	-640(ra) # 800013d8 <uvminit>
  p->sz = PGSIZE;
    80002660:	6905                	lui	s2,0x1
    80002662:	0524b423          	sd	s2,72(s1)
  u2kvmcopy(p->pagetable, p->kernel_pagetable, 0, p->sz);
    80002666:	6685                	lui	a3,0x1
    80002668:	4601                	li	a2,0
    8000266a:	6cac                	ld	a1,88(s1)
    8000266c:	68a8                	ld	a0,80(s1)
    8000266e:	fffff097          	auipc	ra,0xfffff
    80002672:	350080e7          	jalr	848(ra) # 800019be <u2kvmcopy>
  p->trapframe->epc = 0;      // user program counter
    80002676:	70bc                	ld	a5,96(s1)
    80002678:	0007bc23          	sd	zero,24(a5)
  p->trapframe->sp = PGSIZE;  // user stack pointer
    8000267c:	70bc                	ld	a5,96(s1)
    8000267e:	0327b823          	sd	s2,48(a5)
  safestrcpy(p->name, "initcode", sizeof(p->name));
    80002682:	4641                	li	a2,16
    80002684:	00006597          	auipc	a1,0x6
    80002688:	c6c58593          	addi	a1,a1,-916 # 800082f0 <digits+0x2b0>
    8000268c:	16048513          	addi	a0,s1,352
    80002690:	ffffe097          	auipc	ra,0xffffe
    80002694:	7d2080e7          	jalr	2002(ra) # 80000e62 <safestrcpy>
  p->cwd = namei("/");
    80002698:	00006517          	auipc	a0,0x6
    8000269c:	c6850513          	addi	a0,a0,-920 # 80008300 <digits+0x2c0>
    800026a0:	00002097          	auipc	ra,0x2
    800026a4:	a5e080e7          	jalr	-1442(ra) # 800040fe <namei>
    800026a8:	14a4bc23          	sd	a0,344(s1)
  p->state = RUNNABLE;
    800026ac:	4789                	li	a5,2
    800026ae:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    800026b0:	8526                	mv	a0,s1
    800026b2:	ffffe097          	auipc	ra,0xffffe
    800026b6:	612080e7          	jalr	1554(ra) # 80000cc4 <release>
}
    800026ba:	60e2                	ld	ra,24(sp)
    800026bc:	6442                	ld	s0,16(sp)
    800026be:	64a2                	ld	s1,8(sp)
    800026c0:	6902                	ld	s2,0(sp)
    800026c2:	6105                	addi	sp,sp,32
    800026c4:	8082                	ret

00000000800026c6 <fork>:
{
    800026c6:	7179                	addi	sp,sp,-48
    800026c8:	f406                	sd	ra,40(sp)
    800026ca:	f022                	sd	s0,32(sp)
    800026cc:	ec26                	sd	s1,24(sp)
    800026ce:	e84a                	sd	s2,16(sp)
    800026d0:	e44e                	sd	s3,8(sp)
    800026d2:	e052                	sd	s4,0(sp)
    800026d4:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    800026d6:	fffff097          	auipc	ra,0xfffff
    800026da:	4c4080e7          	jalr	1220(ra) # 80001b9a <myproc>
    800026de:	892a                	mv	s2,a0
  if((np = allocproc()) == 0){
    800026e0:	00000097          	auipc	ra,0x0
    800026e4:	e0a080e7          	jalr	-502(ra) # 800024ea <allocproc>
    800026e8:	c97d                	beqz	a0,800027de <fork+0x118>
    800026ea:	89aa                	mv	s3,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    800026ec:	04893603          	ld	a2,72(s2) # 1048 <_entry-0x7fffefb8>
    800026f0:	692c                	ld	a1,80(a0)
    800026f2:	05093503          	ld	a0,80(s2)
    800026f6:	fffff097          	auipc	ra,0xfffff
    800026fa:	ee8080e7          	jalr	-280(ra) # 800015de <uvmcopy>
    800026fe:	06054163          	bltz	a0,80002760 <fork+0x9a>
  np->sz = p->sz;
    80002702:	04893683          	ld	a3,72(s2)
    80002706:	04d9b423          	sd	a3,72(s3)
  u2kvmcopy(np->pagetable, np->kernel_pagetable, 0, np->sz);
    8000270a:	4601                	li	a2,0
    8000270c:	0589b583          	ld	a1,88(s3)
    80002710:	0509b503          	ld	a0,80(s3)
    80002714:	fffff097          	auipc	ra,0xfffff
    80002718:	2aa080e7          	jalr	682(ra) # 800019be <u2kvmcopy>
  np->parent = p;
    8000271c:	0329b023          	sd	s2,32(s3)
  *(np->trapframe) = *(p->trapframe);
    80002720:	06093683          	ld	a3,96(s2)
    80002724:	87b6                	mv	a5,a3
    80002726:	0609b703          	ld	a4,96(s3)
    8000272a:	12068693          	addi	a3,a3,288 # 1120 <_entry-0x7fffeee0>
    8000272e:	0007b803          	ld	a6,0(a5)
    80002732:	6788                	ld	a0,8(a5)
    80002734:	6b8c                	ld	a1,16(a5)
    80002736:	6f90                	ld	a2,24(a5)
    80002738:	01073023          	sd	a6,0(a4) # 1000 <_entry-0x7ffff000>
    8000273c:	e708                	sd	a0,8(a4)
    8000273e:	eb0c                	sd	a1,16(a4)
    80002740:	ef10                	sd	a2,24(a4)
    80002742:	02078793          	addi	a5,a5,32
    80002746:	02070713          	addi	a4,a4,32
    8000274a:	fed792e3          	bne	a5,a3,8000272e <fork+0x68>
  np->trapframe->a0 = 0;
    8000274e:	0609b783          	ld	a5,96(s3)
    80002752:	0607b823          	sd	zero,112(a5)
    80002756:	0d800493          	li	s1,216
  for(i = 0; i < NOFILE; i++)
    8000275a:	15800a13          	li	s4,344
    8000275e:	a03d                	j	8000278c <fork+0xc6>
    freeproc(np);
    80002760:	854e                	mv	a0,s3
    80002762:	00000097          	auipc	ra,0x0
    80002766:	d08080e7          	jalr	-760(ra) # 8000246a <freeproc>
    release(&np->lock);
    8000276a:	854e                	mv	a0,s3
    8000276c:	ffffe097          	auipc	ra,0xffffe
    80002770:	558080e7          	jalr	1368(ra) # 80000cc4 <release>
    return -1;
    80002774:	54fd                	li	s1,-1
    80002776:	a899                	j	800027cc <fork+0x106>
      np->ofile[i] = filedup(p->ofile[i]);
    80002778:	00002097          	auipc	ra,0x2
    8000277c:	012080e7          	jalr	18(ra) # 8000478a <filedup>
    80002780:	009987b3          	add	a5,s3,s1
    80002784:	e388                	sd	a0,0(a5)
  for(i = 0; i < NOFILE; i++)
    80002786:	04a1                	addi	s1,s1,8
    80002788:	01448763          	beq	s1,s4,80002796 <fork+0xd0>
    if(p->ofile[i])
    8000278c:	009907b3          	add	a5,s2,s1
    80002790:	6388                	ld	a0,0(a5)
    80002792:	f17d                	bnez	a0,80002778 <fork+0xb2>
    80002794:	bfcd                	j	80002786 <fork+0xc0>
  np->cwd = idup(p->cwd);
    80002796:	15893503          	ld	a0,344(s2)
    8000279a:	00001097          	auipc	ra,0x1
    8000279e:	176080e7          	jalr	374(ra) # 80003910 <idup>
    800027a2:	14a9bc23          	sd	a0,344(s3)
  safestrcpy(np->name, p->name, sizeof(p->name));
    800027a6:	4641                	li	a2,16
    800027a8:	16090593          	addi	a1,s2,352
    800027ac:	16098513          	addi	a0,s3,352
    800027b0:	ffffe097          	auipc	ra,0xffffe
    800027b4:	6b2080e7          	jalr	1714(ra) # 80000e62 <safestrcpy>
  pid = np->pid;
    800027b8:	0389a483          	lw	s1,56(s3)
  np->state = RUNNABLE;
    800027bc:	4789                	li	a5,2
    800027be:	00f9ac23          	sw	a5,24(s3)
  release(&np->lock);
    800027c2:	854e                	mv	a0,s3
    800027c4:	ffffe097          	auipc	ra,0xffffe
    800027c8:	500080e7          	jalr	1280(ra) # 80000cc4 <release>
}
    800027cc:	8526                	mv	a0,s1
    800027ce:	70a2                	ld	ra,40(sp)
    800027d0:	7402                	ld	s0,32(sp)
    800027d2:	64e2                	ld	s1,24(sp)
    800027d4:	6942                	ld	s2,16(sp)
    800027d6:	69a2                	ld	s3,8(sp)
    800027d8:	6a02                	ld	s4,0(sp)
    800027da:	6145                	addi	sp,sp,48
    800027dc:	8082                	ret
    return -1;
    800027de:	54fd                	li	s1,-1
    800027e0:	b7f5                	j	800027cc <fork+0x106>

00000000800027e2 <wait>:
{
    800027e2:	715d                	addi	sp,sp,-80
    800027e4:	e486                	sd	ra,72(sp)
    800027e6:	e0a2                	sd	s0,64(sp)
    800027e8:	fc26                	sd	s1,56(sp)
    800027ea:	f84a                	sd	s2,48(sp)
    800027ec:	f44e                	sd	s3,40(sp)
    800027ee:	f052                	sd	s4,32(sp)
    800027f0:	ec56                	sd	s5,24(sp)
    800027f2:	e85a                	sd	s6,16(sp)
    800027f4:	e45e                	sd	s7,8(sp)
    800027f6:	e062                	sd	s8,0(sp)
    800027f8:	0880                	addi	s0,sp,80
    800027fa:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    800027fc:	fffff097          	auipc	ra,0xfffff
    80002800:	39e080e7          	jalr	926(ra) # 80001b9a <myproc>
    80002804:	892a                	mv	s2,a0
  acquire(&p->lock);
    80002806:	8c2a                	mv	s8,a0
    80002808:	ffffe097          	auipc	ra,0xffffe
    8000280c:	408080e7          	jalr	1032(ra) # 80000c10 <acquire>
    havekids = 0;
    80002810:	4b81                	li	s7,0
        if(np->state == ZOMBIE){
    80002812:	4a11                	li	s4,4
    for(np = proc; np < &proc[NPROC]; np++){
    80002814:	00015997          	auipc	s3,0x15
    80002818:	15498993          	addi	s3,s3,340 # 80017968 <tickslock>
        havekids = 1;
    8000281c:	4a85                	li	s5,1
    havekids = 0;
    8000281e:	875e                	mv	a4,s7
    for(np = proc; np < &proc[NPROC]; np++){
    80002820:	0000f497          	auipc	s1,0xf
    80002824:	54848493          	addi	s1,s1,1352 # 80011d68 <proc>
    80002828:	a08d                	j	8000288a <wait+0xa8>
          pid = np->pid;
    8000282a:	0384a983          	lw	s3,56(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&np->xstate,
    8000282e:	000b0e63          	beqz	s6,8000284a <wait+0x68>
    80002832:	4691                	li	a3,4
    80002834:	03448613          	addi	a2,s1,52
    80002838:	85da                	mv	a1,s6
    8000283a:	05093503          	ld	a0,80(s2)
    8000283e:	fffff097          	auipc	ra,0xfffff
    80002842:	ea4080e7          	jalr	-348(ra) # 800016e2 <copyout>
    80002846:	02054263          	bltz	a0,8000286a <wait+0x88>
          freeproc(np);
    8000284a:	8526                	mv	a0,s1
    8000284c:	00000097          	auipc	ra,0x0
    80002850:	c1e080e7          	jalr	-994(ra) # 8000246a <freeproc>
          release(&np->lock);
    80002854:	8526                	mv	a0,s1
    80002856:	ffffe097          	auipc	ra,0xffffe
    8000285a:	46e080e7          	jalr	1134(ra) # 80000cc4 <release>
          release(&p->lock);
    8000285e:	854a                	mv	a0,s2
    80002860:	ffffe097          	auipc	ra,0xffffe
    80002864:	464080e7          	jalr	1124(ra) # 80000cc4 <release>
          return pid;
    80002868:	a8a9                	j	800028c2 <wait+0xe0>
            release(&np->lock);
    8000286a:	8526                	mv	a0,s1
    8000286c:	ffffe097          	auipc	ra,0xffffe
    80002870:	458080e7          	jalr	1112(ra) # 80000cc4 <release>
            release(&p->lock);
    80002874:	854a                	mv	a0,s2
    80002876:	ffffe097          	auipc	ra,0xffffe
    8000287a:	44e080e7          	jalr	1102(ra) # 80000cc4 <release>
            return -1;
    8000287e:	59fd                	li	s3,-1
    80002880:	a089                	j	800028c2 <wait+0xe0>
    for(np = proc; np < &proc[NPROC]; np++){
    80002882:	17048493          	addi	s1,s1,368
    80002886:	03348463          	beq	s1,s3,800028ae <wait+0xcc>
      if(np->parent == p){
    8000288a:	709c                	ld	a5,32(s1)
    8000288c:	ff279be3          	bne	a5,s2,80002882 <wait+0xa0>
        acquire(&np->lock);
    80002890:	8526                	mv	a0,s1
    80002892:	ffffe097          	auipc	ra,0xffffe
    80002896:	37e080e7          	jalr	894(ra) # 80000c10 <acquire>
        if(np->state == ZOMBIE){
    8000289a:	4c9c                	lw	a5,24(s1)
    8000289c:	f94787e3          	beq	a5,s4,8000282a <wait+0x48>
        release(&np->lock);
    800028a0:	8526                	mv	a0,s1
    800028a2:	ffffe097          	auipc	ra,0xffffe
    800028a6:	422080e7          	jalr	1058(ra) # 80000cc4 <release>
        havekids = 1;
    800028aa:	8756                	mv	a4,s5
    800028ac:	bfd9                	j	80002882 <wait+0xa0>
    if(!havekids || p->killed){
    800028ae:	c701                	beqz	a4,800028b6 <wait+0xd4>
    800028b0:	03092783          	lw	a5,48(s2)
    800028b4:	c785                	beqz	a5,800028dc <wait+0xfa>
      release(&p->lock);
    800028b6:	854a                	mv	a0,s2
    800028b8:	ffffe097          	auipc	ra,0xffffe
    800028bc:	40c080e7          	jalr	1036(ra) # 80000cc4 <release>
      return -1;
    800028c0:	59fd                	li	s3,-1
}
    800028c2:	854e                	mv	a0,s3
    800028c4:	60a6                	ld	ra,72(sp)
    800028c6:	6406                	ld	s0,64(sp)
    800028c8:	74e2                	ld	s1,56(sp)
    800028ca:	7942                	ld	s2,48(sp)
    800028cc:	79a2                	ld	s3,40(sp)
    800028ce:	7a02                	ld	s4,32(sp)
    800028d0:	6ae2                	ld	s5,24(sp)
    800028d2:	6b42                	ld	s6,16(sp)
    800028d4:	6ba2                	ld	s7,8(sp)
    800028d6:	6c02                	ld	s8,0(sp)
    800028d8:	6161                	addi	sp,sp,80
    800028da:	8082                	ret
    sleep(p, &p->lock);  //DOC: wait-sleep
    800028dc:	85e2                	mv	a1,s8
    800028de:	854a                	mv	a0,s2
    800028e0:	00000097          	auipc	ra,0x0
    800028e4:	880080e7          	jalr	-1920(ra) # 80002160 <sleep>
    havekids = 0;
    800028e8:	bf1d                	j	8000281e <wait+0x3c>

00000000800028ea <swtch>:
    800028ea:	00153023          	sd	ra,0(a0)
    800028ee:	00253423          	sd	sp,8(a0)
    800028f2:	e900                	sd	s0,16(a0)
    800028f4:	ed04                	sd	s1,24(a0)
    800028f6:	03253023          	sd	s2,32(a0)
    800028fa:	03353423          	sd	s3,40(a0)
    800028fe:	03453823          	sd	s4,48(a0)
    80002902:	03553c23          	sd	s5,56(a0)
    80002906:	05653023          	sd	s6,64(a0)
    8000290a:	05753423          	sd	s7,72(a0)
    8000290e:	05853823          	sd	s8,80(a0)
    80002912:	05953c23          	sd	s9,88(a0)
    80002916:	07a53023          	sd	s10,96(a0)
    8000291a:	07b53423          	sd	s11,104(a0)
    8000291e:	0005b083          	ld	ra,0(a1)
    80002922:	0085b103          	ld	sp,8(a1)
    80002926:	6980                	ld	s0,16(a1)
    80002928:	6d84                	ld	s1,24(a1)
    8000292a:	0205b903          	ld	s2,32(a1)
    8000292e:	0285b983          	ld	s3,40(a1)
    80002932:	0305ba03          	ld	s4,48(a1)
    80002936:	0385ba83          	ld	s5,56(a1)
    8000293a:	0405bb03          	ld	s6,64(a1)
    8000293e:	0485bb83          	ld	s7,72(a1)
    80002942:	0505bc03          	ld	s8,80(a1)
    80002946:	0585bc83          	ld	s9,88(a1)
    8000294a:	0605bd03          	ld	s10,96(a1)
    8000294e:	0685bd83          	ld	s11,104(a1)
    80002952:	8082                	ret

0000000080002954 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80002954:	1141                	addi	sp,sp,-16
    80002956:	e406                	sd	ra,8(sp)
    80002958:	e022                	sd	s0,0(sp)
    8000295a:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    8000295c:	00006597          	auipc	a1,0x6
    80002960:	9fc58593          	addi	a1,a1,-1540 # 80008358 <states.1742+0x28>
    80002964:	00015517          	auipc	a0,0x15
    80002968:	00450513          	addi	a0,a0,4 # 80017968 <tickslock>
    8000296c:	ffffe097          	auipc	ra,0xffffe
    80002970:	214080e7          	jalr	532(ra) # 80000b80 <initlock>
}
    80002974:	60a2                	ld	ra,8(sp)
    80002976:	6402                	ld	s0,0(sp)
    80002978:	0141                	addi	sp,sp,16
    8000297a:	8082                	ret

000000008000297c <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    8000297c:	1141                	addi	sp,sp,-16
    8000297e:	e422                	sd	s0,8(sp)
    80002980:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002982:	00003797          	auipc	a5,0x3
    80002986:	4ee78793          	addi	a5,a5,1262 # 80005e70 <kernelvec>
    8000298a:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    8000298e:	6422                	ld	s0,8(sp)
    80002990:	0141                	addi	sp,sp,16
    80002992:	8082                	ret

0000000080002994 <usertrapret>:
//
// return to user space
//
void
usertrapret(void)
{
    80002994:	1141                	addi	sp,sp,-16
    80002996:	e406                	sd	ra,8(sp)
    80002998:	e022                	sd	s0,0(sp)
    8000299a:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    8000299c:	fffff097          	auipc	ra,0xfffff
    800029a0:	1fe080e7          	jalr	510(ra) # 80001b9a <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800029a4:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    800029a8:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800029aa:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(), so turn off interrupts until
  // we're back in user space, where usertrap() is correct.
  intr_off();

  // send syscalls, interrupts, and exceptions to trampoline.S
  w_stvec(TRAMPOLINE + (uservec - trampoline));
    800029ae:	00004617          	auipc	a2,0x4
    800029b2:	65260613          	addi	a2,a2,1618 # 80007000 <_trampoline>
    800029b6:	00004697          	auipc	a3,0x4
    800029ba:	64a68693          	addi	a3,a3,1610 # 80007000 <_trampoline>
    800029be:	8e91                	sub	a3,a3,a2
    800029c0:	040007b7          	lui	a5,0x4000
    800029c4:	17fd                	addi	a5,a5,-1
    800029c6:	07b2                	slli	a5,a5,0xc
    800029c8:	96be                	add	a3,a3,a5
  asm volatile("csrw stvec, %0" : : "r" (x));
    800029ca:	10569073          	csrw	stvec,a3

  // set up trapframe values that uservec will need when
  // the process next re-enters the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    800029ce:	7138                	ld	a4,96(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    800029d0:	180026f3          	csrr	a3,satp
    800029d4:	e314                	sd	a3,0(a4)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    800029d6:	7138                	ld	a4,96(a0)
    800029d8:	6134                	ld	a3,64(a0)
    800029da:	6585                	lui	a1,0x1
    800029dc:	96ae                	add	a3,a3,a1
    800029de:	e714                	sd	a3,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    800029e0:	7138                	ld	a4,96(a0)
    800029e2:	00000697          	auipc	a3,0x0
    800029e6:	13868693          	addi	a3,a3,312 # 80002b1a <usertrap>
    800029ea:	eb14                	sd	a3,16(a4)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    800029ec:	7138                	ld	a4,96(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    800029ee:	8692                	mv	a3,tp
    800029f0:	f314                	sd	a3,32(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800029f2:	100026f3          	csrr	a3,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    800029f6:	eff6f693          	andi	a3,a3,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    800029fa:	0206e693          	ori	a3,a3,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800029fe:	10069073          	csrw	sstatus,a3
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002a02:	7138                	ld	a4,96(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002a04:	6f18                	ld	a4,24(a4)
    80002a06:	14171073          	csrw	sepc,a4

  // tell trampoline.S the user page table to switch to.
  uint64 satp = MAKE_SATP(p->pagetable);
    80002a0a:	692c                	ld	a1,80(a0)
    80002a0c:	81b1                	srli	a1,a1,0xc

  // jump to trampoline.S at the top of memory, which 
  // switches to the user page table, restores user registers,
  // and switches to user mode with sret.
  uint64 fn = TRAMPOLINE + (userret - trampoline);
    80002a0e:	00004717          	auipc	a4,0x4
    80002a12:	68270713          	addi	a4,a4,1666 # 80007090 <userret>
    80002a16:	8f11                	sub	a4,a4,a2
    80002a18:	97ba                	add	a5,a5,a4
  ((void (*)(uint64,uint64))fn)(TRAPFRAME, satp);
    80002a1a:	577d                	li	a4,-1
    80002a1c:	177e                	slli	a4,a4,0x3f
    80002a1e:	8dd9                	or	a1,a1,a4
    80002a20:	02000537          	lui	a0,0x2000
    80002a24:	157d                	addi	a0,a0,-1
    80002a26:	0536                	slli	a0,a0,0xd
    80002a28:	9782                	jalr	a5
}
    80002a2a:	60a2                	ld	ra,8(sp)
    80002a2c:	6402                	ld	s0,0(sp)
    80002a2e:	0141                	addi	sp,sp,16
    80002a30:	8082                	ret

0000000080002a32 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002a32:	1101                	addi	sp,sp,-32
    80002a34:	ec06                	sd	ra,24(sp)
    80002a36:	e822                	sd	s0,16(sp)
    80002a38:	e426                	sd	s1,8(sp)
    80002a3a:	1000                	addi	s0,sp,32
  acquire(&tickslock);
    80002a3c:	00015497          	auipc	s1,0x15
    80002a40:	f2c48493          	addi	s1,s1,-212 # 80017968 <tickslock>
    80002a44:	8526                	mv	a0,s1
    80002a46:	ffffe097          	auipc	ra,0xffffe
    80002a4a:	1ca080e7          	jalr	458(ra) # 80000c10 <acquire>
  ticks++;
    80002a4e:	00006517          	auipc	a0,0x6
    80002a52:	5d250513          	addi	a0,a0,1490 # 80009020 <ticks>
    80002a56:	411c                	lw	a5,0(a0)
    80002a58:	2785                	addiw	a5,a5,1
    80002a5a:	c11c                	sw	a5,0(a0)
  wakeup(&ticks);
    80002a5c:	fffff097          	auipc	ra,0xfffff
    80002a60:	782080e7          	jalr	1922(ra) # 800021de <wakeup>
  release(&tickslock);
    80002a64:	8526                	mv	a0,s1
    80002a66:	ffffe097          	auipc	ra,0xffffe
    80002a6a:	25e080e7          	jalr	606(ra) # 80000cc4 <release>
}
    80002a6e:	60e2                	ld	ra,24(sp)
    80002a70:	6442                	ld	s0,16(sp)
    80002a72:	64a2                	ld	s1,8(sp)
    80002a74:	6105                	addi	sp,sp,32
    80002a76:	8082                	ret

0000000080002a78 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80002a78:	1101                	addi	sp,sp,-32
    80002a7a:	ec06                	sd	ra,24(sp)
    80002a7c:	e822                	sd	s0,16(sp)
    80002a7e:	e426                	sd	s1,8(sp)
    80002a80:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002a82:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if((scause & 0x8000000000000000L) &&
    80002a86:	00074d63          	bltz	a4,80002aa0 <devintr+0x28>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000001L){
    80002a8a:	57fd                	li	a5,-1
    80002a8c:	17fe                	slli	a5,a5,0x3f
    80002a8e:	0785                	addi	a5,a5,1
    // the SSIP bit in sip.
    w_sip(r_sip() & ~2);

    return 2;
  } else {
    return 0;
    80002a90:	4501                	li	a0,0
  } else if(scause == 0x8000000000000001L){
    80002a92:	06f70363          	beq	a4,a5,80002af8 <devintr+0x80>
  }
}
    80002a96:	60e2                	ld	ra,24(sp)
    80002a98:	6442                	ld	s0,16(sp)
    80002a9a:	64a2                	ld	s1,8(sp)
    80002a9c:	6105                	addi	sp,sp,32
    80002a9e:	8082                	ret
     (scause & 0xff) == 9){
    80002aa0:	0ff77793          	andi	a5,a4,255
  if((scause & 0x8000000000000000L) &&
    80002aa4:	46a5                	li	a3,9
    80002aa6:	fed792e3          	bne	a5,a3,80002a8a <devintr+0x12>
    int irq = plic_claim();
    80002aaa:	00003097          	auipc	ra,0x3
    80002aae:	4ce080e7          	jalr	1230(ra) # 80005f78 <plic_claim>
    80002ab2:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    80002ab4:	47a9                	li	a5,10
    80002ab6:	02f50763          	beq	a0,a5,80002ae4 <devintr+0x6c>
    } else if(irq == VIRTIO0_IRQ){
    80002aba:	4785                	li	a5,1
    80002abc:	02f50963          	beq	a0,a5,80002aee <devintr+0x76>
    return 1;
    80002ac0:	4505                	li	a0,1
    } else if(irq){
    80002ac2:	d8f1                	beqz	s1,80002a96 <devintr+0x1e>
      printf("unexpected interrupt irq=%d\n", irq);
    80002ac4:	85a6                	mv	a1,s1
    80002ac6:	00006517          	auipc	a0,0x6
    80002aca:	89a50513          	addi	a0,a0,-1894 # 80008360 <states.1742+0x30>
    80002ace:	ffffe097          	auipc	ra,0xffffe
    80002ad2:	ac4080e7          	jalr	-1340(ra) # 80000592 <printf>
      plic_complete(irq);
    80002ad6:	8526                	mv	a0,s1
    80002ad8:	00003097          	auipc	ra,0x3
    80002adc:	4c4080e7          	jalr	1220(ra) # 80005f9c <plic_complete>
    return 1;
    80002ae0:	4505                	li	a0,1
    80002ae2:	bf55                	j	80002a96 <devintr+0x1e>
      uartintr();
    80002ae4:	ffffe097          	auipc	ra,0xffffe
    80002ae8:	ef0080e7          	jalr	-272(ra) # 800009d4 <uartintr>
    80002aec:	b7ed                	j	80002ad6 <devintr+0x5e>
      virtio_disk_intr();
    80002aee:	00004097          	auipc	ra,0x4
    80002af2:	948080e7          	jalr	-1720(ra) # 80006436 <virtio_disk_intr>
    80002af6:	b7c5                	j	80002ad6 <devintr+0x5e>
    if(cpuid() == 0){
    80002af8:	fffff097          	auipc	ra,0xfffff
    80002afc:	076080e7          	jalr	118(ra) # 80001b6e <cpuid>
    80002b00:	c901                	beqz	a0,80002b10 <devintr+0x98>
  asm volatile("csrr %0, sip" : "=r" (x) );
    80002b02:	144027f3          	csrr	a5,sip
    w_sip(r_sip() & ~2);
    80002b06:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sip, %0" : : "r" (x));
    80002b08:	14479073          	csrw	sip,a5
    return 2;
    80002b0c:	4509                	li	a0,2
    80002b0e:	b761                	j	80002a96 <devintr+0x1e>
      clockintr();
    80002b10:	00000097          	auipc	ra,0x0
    80002b14:	f22080e7          	jalr	-222(ra) # 80002a32 <clockintr>
    80002b18:	b7ed                	j	80002b02 <devintr+0x8a>

0000000080002b1a <usertrap>:
{
    80002b1a:	1101                	addi	sp,sp,-32
    80002b1c:	ec06                	sd	ra,24(sp)
    80002b1e:	e822                	sd	s0,16(sp)
    80002b20:	e426                	sd	s1,8(sp)
    80002b22:	e04a                	sd	s2,0(sp)
    80002b24:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002b26:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    80002b2a:	1007f793          	andi	a5,a5,256
    80002b2e:	e3ad                	bnez	a5,80002b90 <usertrap+0x76>
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002b30:	00003797          	auipc	a5,0x3
    80002b34:	34078793          	addi	a5,a5,832 # 80005e70 <kernelvec>
    80002b38:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80002b3c:	fffff097          	auipc	ra,0xfffff
    80002b40:	05e080e7          	jalr	94(ra) # 80001b9a <myproc>
    80002b44:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80002b46:	713c                	ld	a5,96(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002b48:	14102773          	csrr	a4,sepc
    80002b4c:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002b4e:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    80002b52:	47a1                	li	a5,8
    80002b54:	04f71c63          	bne	a4,a5,80002bac <usertrap+0x92>
    if(p->killed)
    80002b58:	591c                	lw	a5,48(a0)
    80002b5a:	e3b9                	bnez	a5,80002ba0 <usertrap+0x86>
    p->trapframe->epc += 4;
    80002b5c:	70b8                	ld	a4,96(s1)
    80002b5e:	6f1c                	ld	a5,24(a4)
    80002b60:	0791                	addi	a5,a5,4
    80002b62:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002b64:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002b68:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002b6c:	10079073          	csrw	sstatus,a5
    syscall();
    80002b70:	00000097          	auipc	ra,0x0
    80002b74:	2e0080e7          	jalr	736(ra) # 80002e50 <syscall>
  if(p->killed)
    80002b78:	589c                	lw	a5,48(s1)
    80002b7a:	ebc1                	bnez	a5,80002c0a <usertrap+0xf0>
  usertrapret();
    80002b7c:	00000097          	auipc	ra,0x0
    80002b80:	e18080e7          	jalr	-488(ra) # 80002994 <usertrapret>
}
    80002b84:	60e2                	ld	ra,24(sp)
    80002b86:	6442                	ld	s0,16(sp)
    80002b88:	64a2                	ld	s1,8(sp)
    80002b8a:	6902                	ld	s2,0(sp)
    80002b8c:	6105                	addi	sp,sp,32
    80002b8e:	8082                	ret
    panic("usertrap: not from user mode");
    80002b90:	00005517          	auipc	a0,0x5
    80002b94:	7f050513          	addi	a0,a0,2032 # 80008380 <states.1742+0x50>
    80002b98:	ffffe097          	auipc	ra,0xffffe
    80002b9c:	9b0080e7          	jalr	-1616(ra) # 80000548 <panic>
      exit(-1);
    80002ba0:	557d                	li	a0,-1
    80002ba2:	fffff097          	auipc	ra,0xfffff
    80002ba6:	478080e7          	jalr	1144(ra) # 8000201a <exit>
    80002baa:	bf4d                	j	80002b5c <usertrap+0x42>
  } else if((which_dev = devintr()) != 0){
    80002bac:	00000097          	auipc	ra,0x0
    80002bb0:	ecc080e7          	jalr	-308(ra) # 80002a78 <devintr>
    80002bb4:	892a                	mv	s2,a0
    80002bb6:	c501                	beqz	a0,80002bbe <usertrap+0xa4>
  if(p->killed)
    80002bb8:	589c                	lw	a5,48(s1)
    80002bba:	c3a1                	beqz	a5,80002bfa <usertrap+0xe0>
    80002bbc:	a815                	j	80002bf0 <usertrap+0xd6>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002bbe:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause %p pid=%d\n", r_scause(), p->pid);
    80002bc2:	5c90                	lw	a2,56(s1)
    80002bc4:	00005517          	auipc	a0,0x5
    80002bc8:	7dc50513          	addi	a0,a0,2012 # 800083a0 <states.1742+0x70>
    80002bcc:	ffffe097          	auipc	ra,0xffffe
    80002bd0:	9c6080e7          	jalr	-1594(ra) # 80000592 <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002bd4:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002bd8:	14302673          	csrr	a2,stval
    printf("            sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002bdc:	00005517          	auipc	a0,0x5
    80002be0:	7f450513          	addi	a0,a0,2036 # 800083d0 <states.1742+0xa0>
    80002be4:	ffffe097          	auipc	ra,0xffffe
    80002be8:	9ae080e7          	jalr	-1618(ra) # 80000592 <printf>
    p->killed = 1;
    80002bec:	4785                	li	a5,1
    80002bee:	d89c                	sw	a5,48(s1)
    exit(-1);
    80002bf0:	557d                	li	a0,-1
    80002bf2:	fffff097          	auipc	ra,0xfffff
    80002bf6:	428080e7          	jalr	1064(ra) # 8000201a <exit>
  if(which_dev == 2)
    80002bfa:	4789                	li	a5,2
    80002bfc:	f8f910e3          	bne	s2,a5,80002b7c <usertrap+0x62>
    yield();
    80002c00:	fffff097          	auipc	ra,0xfffff
    80002c04:	524080e7          	jalr	1316(ra) # 80002124 <yield>
    80002c08:	bf95                	j	80002b7c <usertrap+0x62>
  int which_dev = 0;
    80002c0a:	4901                	li	s2,0
    80002c0c:	b7d5                	j	80002bf0 <usertrap+0xd6>

0000000080002c0e <kerneltrap>:
{
    80002c0e:	7179                	addi	sp,sp,-48
    80002c10:	f406                	sd	ra,40(sp)
    80002c12:	f022                	sd	s0,32(sp)
    80002c14:	ec26                	sd	s1,24(sp)
    80002c16:	e84a                	sd	s2,16(sp)
    80002c18:	e44e                	sd	s3,8(sp)
    80002c1a:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002c1c:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002c20:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002c24:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    80002c28:	1004f793          	andi	a5,s1,256
    80002c2c:	cb85                	beqz	a5,80002c5c <kerneltrap+0x4e>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002c2e:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002c32:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    80002c34:	ef85                	bnez	a5,80002c6c <kerneltrap+0x5e>
  if((which_dev = devintr()) == 0){
    80002c36:	00000097          	auipc	ra,0x0
    80002c3a:	e42080e7          	jalr	-446(ra) # 80002a78 <devintr>
    80002c3e:	cd1d                	beqz	a0,80002c7c <kerneltrap+0x6e>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002c40:	4789                	li	a5,2
    80002c42:	06f50a63          	beq	a0,a5,80002cb6 <kerneltrap+0xa8>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002c46:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002c4a:	10049073          	csrw	sstatus,s1
}
    80002c4e:	70a2                	ld	ra,40(sp)
    80002c50:	7402                	ld	s0,32(sp)
    80002c52:	64e2                	ld	s1,24(sp)
    80002c54:	6942                	ld	s2,16(sp)
    80002c56:	69a2                	ld	s3,8(sp)
    80002c58:	6145                	addi	sp,sp,48
    80002c5a:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002c5c:	00005517          	auipc	a0,0x5
    80002c60:	79450513          	addi	a0,a0,1940 # 800083f0 <states.1742+0xc0>
    80002c64:	ffffe097          	auipc	ra,0xffffe
    80002c68:	8e4080e7          	jalr	-1820(ra) # 80000548 <panic>
    panic("kerneltrap: interrupts enabled");
    80002c6c:	00005517          	auipc	a0,0x5
    80002c70:	7ac50513          	addi	a0,a0,1964 # 80008418 <states.1742+0xe8>
    80002c74:	ffffe097          	auipc	ra,0xffffe
    80002c78:	8d4080e7          	jalr	-1836(ra) # 80000548 <panic>
    printf("scause %p\n", scause);
    80002c7c:	85ce                	mv	a1,s3
    80002c7e:	00005517          	auipc	a0,0x5
    80002c82:	7ba50513          	addi	a0,a0,1978 # 80008438 <states.1742+0x108>
    80002c86:	ffffe097          	auipc	ra,0xffffe
    80002c8a:	90c080e7          	jalr	-1780(ra) # 80000592 <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002c8e:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002c92:	14302673          	csrr	a2,stval
    printf("sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002c96:	00005517          	auipc	a0,0x5
    80002c9a:	7b250513          	addi	a0,a0,1970 # 80008448 <states.1742+0x118>
    80002c9e:	ffffe097          	auipc	ra,0xffffe
    80002ca2:	8f4080e7          	jalr	-1804(ra) # 80000592 <printf>
    panic("kerneltrap");
    80002ca6:	00005517          	auipc	a0,0x5
    80002caa:	7ba50513          	addi	a0,a0,1978 # 80008460 <states.1742+0x130>
    80002cae:	ffffe097          	auipc	ra,0xffffe
    80002cb2:	89a080e7          	jalr	-1894(ra) # 80000548 <panic>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002cb6:	fffff097          	auipc	ra,0xfffff
    80002cba:	ee4080e7          	jalr	-284(ra) # 80001b9a <myproc>
    80002cbe:	d541                	beqz	a0,80002c46 <kerneltrap+0x38>
    80002cc0:	fffff097          	auipc	ra,0xfffff
    80002cc4:	eda080e7          	jalr	-294(ra) # 80001b9a <myproc>
    80002cc8:	4d18                	lw	a4,24(a0)
    80002cca:	478d                	li	a5,3
    80002ccc:	f6f71de3          	bne	a4,a5,80002c46 <kerneltrap+0x38>
    yield();
    80002cd0:	fffff097          	auipc	ra,0xfffff
    80002cd4:	454080e7          	jalr	1108(ra) # 80002124 <yield>
    80002cd8:	b7bd                	j	80002c46 <kerneltrap+0x38>

0000000080002cda <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002cda:	1101                	addi	sp,sp,-32
    80002cdc:	ec06                	sd	ra,24(sp)
    80002cde:	e822                	sd	s0,16(sp)
    80002ce0:	e426                	sd	s1,8(sp)
    80002ce2:	1000                	addi	s0,sp,32
    80002ce4:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002ce6:	fffff097          	auipc	ra,0xfffff
    80002cea:	eb4080e7          	jalr	-332(ra) # 80001b9a <myproc>
  switch (n) {
    80002cee:	4795                	li	a5,5
    80002cf0:	0497e163          	bltu	a5,s1,80002d32 <argraw+0x58>
    80002cf4:	048a                	slli	s1,s1,0x2
    80002cf6:	00005717          	auipc	a4,0x5
    80002cfa:	7a270713          	addi	a4,a4,1954 # 80008498 <states.1742+0x168>
    80002cfe:	94ba                	add	s1,s1,a4
    80002d00:	409c                	lw	a5,0(s1)
    80002d02:	97ba                	add	a5,a5,a4
    80002d04:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002d06:	713c                	ld	a5,96(a0)
    80002d08:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002d0a:	60e2                	ld	ra,24(sp)
    80002d0c:	6442                	ld	s0,16(sp)
    80002d0e:	64a2                	ld	s1,8(sp)
    80002d10:	6105                	addi	sp,sp,32
    80002d12:	8082                	ret
    return p->trapframe->a1;
    80002d14:	713c                	ld	a5,96(a0)
    80002d16:	7fa8                	ld	a0,120(a5)
    80002d18:	bfcd                	j	80002d0a <argraw+0x30>
    return p->trapframe->a2;
    80002d1a:	713c                	ld	a5,96(a0)
    80002d1c:	63c8                	ld	a0,128(a5)
    80002d1e:	b7f5                	j	80002d0a <argraw+0x30>
    return p->trapframe->a3;
    80002d20:	713c                	ld	a5,96(a0)
    80002d22:	67c8                	ld	a0,136(a5)
    80002d24:	b7dd                	j	80002d0a <argraw+0x30>
    return p->trapframe->a4;
    80002d26:	713c                	ld	a5,96(a0)
    80002d28:	6bc8                	ld	a0,144(a5)
    80002d2a:	b7c5                	j	80002d0a <argraw+0x30>
    return p->trapframe->a5;
    80002d2c:	713c                	ld	a5,96(a0)
    80002d2e:	6fc8                	ld	a0,152(a5)
    80002d30:	bfe9                	j	80002d0a <argraw+0x30>
  panic("argraw");
    80002d32:	00005517          	auipc	a0,0x5
    80002d36:	73e50513          	addi	a0,a0,1854 # 80008470 <states.1742+0x140>
    80002d3a:	ffffe097          	auipc	ra,0xffffe
    80002d3e:	80e080e7          	jalr	-2034(ra) # 80000548 <panic>

0000000080002d42 <fetchaddr>:
{
    80002d42:	1101                	addi	sp,sp,-32
    80002d44:	ec06                	sd	ra,24(sp)
    80002d46:	e822                	sd	s0,16(sp)
    80002d48:	e426                	sd	s1,8(sp)
    80002d4a:	e04a                	sd	s2,0(sp)
    80002d4c:	1000                	addi	s0,sp,32
    80002d4e:	84aa                	mv	s1,a0
    80002d50:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002d52:	fffff097          	auipc	ra,0xfffff
    80002d56:	e48080e7          	jalr	-440(ra) # 80001b9a <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz)
    80002d5a:	653c                	ld	a5,72(a0)
    80002d5c:	02f4f863          	bgeu	s1,a5,80002d8c <fetchaddr+0x4a>
    80002d60:	00848713          	addi	a4,s1,8
    80002d64:	02e7e663          	bltu	a5,a4,80002d90 <fetchaddr+0x4e>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002d68:	46a1                	li	a3,8
    80002d6a:	8626                	mv	a2,s1
    80002d6c:	85ca                	mv	a1,s2
    80002d6e:	6928                	ld	a0,80(a0)
    80002d70:	fffff097          	auipc	ra,0xfffff
    80002d74:	9fe080e7          	jalr	-1538(ra) # 8000176e <copyin>
    80002d78:	00a03533          	snez	a0,a0
    80002d7c:	40a00533          	neg	a0,a0
}
    80002d80:	60e2                	ld	ra,24(sp)
    80002d82:	6442                	ld	s0,16(sp)
    80002d84:	64a2                	ld	s1,8(sp)
    80002d86:	6902                	ld	s2,0(sp)
    80002d88:	6105                	addi	sp,sp,32
    80002d8a:	8082                	ret
    return -1;
    80002d8c:	557d                	li	a0,-1
    80002d8e:	bfcd                	j	80002d80 <fetchaddr+0x3e>
    80002d90:	557d                	li	a0,-1
    80002d92:	b7fd                	j	80002d80 <fetchaddr+0x3e>

0000000080002d94 <fetchstr>:
{
    80002d94:	7179                	addi	sp,sp,-48
    80002d96:	f406                	sd	ra,40(sp)
    80002d98:	f022                	sd	s0,32(sp)
    80002d9a:	ec26                	sd	s1,24(sp)
    80002d9c:	e84a                	sd	s2,16(sp)
    80002d9e:	e44e                	sd	s3,8(sp)
    80002da0:	1800                	addi	s0,sp,48
    80002da2:	892a                	mv	s2,a0
    80002da4:	84ae                	mv	s1,a1
    80002da6:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80002da8:	fffff097          	auipc	ra,0xfffff
    80002dac:	df2080e7          	jalr	-526(ra) # 80001b9a <myproc>
  int err = copyinstr(p->pagetable, buf, addr, max);
    80002db0:	86ce                	mv	a3,s3
    80002db2:	864a                	mv	a2,s2
    80002db4:	85a6                	mv	a1,s1
    80002db6:	6928                	ld	a0,80(a0)
    80002db8:	fffff097          	auipc	ra,0xfffff
    80002dbc:	9ce080e7          	jalr	-1586(ra) # 80001786 <copyinstr>
  if(err < 0)
    80002dc0:	00054763          	bltz	a0,80002dce <fetchstr+0x3a>
  return strlen(buf);
    80002dc4:	8526                	mv	a0,s1
    80002dc6:	ffffe097          	auipc	ra,0xffffe
    80002dca:	0ce080e7          	jalr	206(ra) # 80000e94 <strlen>
}
    80002dce:	70a2                	ld	ra,40(sp)
    80002dd0:	7402                	ld	s0,32(sp)
    80002dd2:	64e2                	ld	s1,24(sp)
    80002dd4:	6942                	ld	s2,16(sp)
    80002dd6:	69a2                	ld	s3,8(sp)
    80002dd8:	6145                	addi	sp,sp,48
    80002dda:	8082                	ret

0000000080002ddc <argint>:

// Fetch the nth 32-bit system call argument.
int
argint(int n, int *ip)
{
    80002ddc:	1101                	addi	sp,sp,-32
    80002dde:	ec06                	sd	ra,24(sp)
    80002de0:	e822                	sd	s0,16(sp)
    80002de2:	e426                	sd	s1,8(sp)
    80002de4:	1000                	addi	s0,sp,32
    80002de6:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002de8:	00000097          	auipc	ra,0x0
    80002dec:	ef2080e7          	jalr	-270(ra) # 80002cda <argraw>
    80002df0:	c088                	sw	a0,0(s1)
  return 0;
}
    80002df2:	4501                	li	a0,0
    80002df4:	60e2                	ld	ra,24(sp)
    80002df6:	6442                	ld	s0,16(sp)
    80002df8:	64a2                	ld	s1,8(sp)
    80002dfa:	6105                	addi	sp,sp,32
    80002dfc:	8082                	ret

0000000080002dfe <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
int
argaddr(int n, uint64 *ip)
{
    80002dfe:	1101                	addi	sp,sp,-32
    80002e00:	ec06                	sd	ra,24(sp)
    80002e02:	e822                	sd	s0,16(sp)
    80002e04:	e426                	sd	s1,8(sp)
    80002e06:	1000                	addi	s0,sp,32
    80002e08:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002e0a:	00000097          	auipc	ra,0x0
    80002e0e:	ed0080e7          	jalr	-304(ra) # 80002cda <argraw>
    80002e12:	e088                	sd	a0,0(s1)
  return 0;
}
    80002e14:	4501                	li	a0,0
    80002e16:	60e2                	ld	ra,24(sp)
    80002e18:	6442                	ld	s0,16(sp)
    80002e1a:	64a2                	ld	s1,8(sp)
    80002e1c:	6105                	addi	sp,sp,32
    80002e1e:	8082                	ret

0000000080002e20 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002e20:	1101                	addi	sp,sp,-32
    80002e22:	ec06                	sd	ra,24(sp)
    80002e24:	e822                	sd	s0,16(sp)
    80002e26:	e426                	sd	s1,8(sp)
    80002e28:	e04a                	sd	s2,0(sp)
    80002e2a:	1000                	addi	s0,sp,32
    80002e2c:	84ae                	mv	s1,a1
    80002e2e:	8932                	mv	s2,a2
  *ip = argraw(n);
    80002e30:	00000097          	auipc	ra,0x0
    80002e34:	eaa080e7          	jalr	-342(ra) # 80002cda <argraw>
  uint64 addr;
  if(argaddr(n, &addr) < 0)
    return -1;
  return fetchstr(addr, buf, max);
    80002e38:	864a                	mv	a2,s2
    80002e3a:	85a6                	mv	a1,s1
    80002e3c:	00000097          	auipc	ra,0x0
    80002e40:	f58080e7          	jalr	-168(ra) # 80002d94 <fetchstr>
}
    80002e44:	60e2                	ld	ra,24(sp)
    80002e46:	6442                	ld	s0,16(sp)
    80002e48:	64a2                	ld	s1,8(sp)
    80002e4a:	6902                	ld	s2,0(sp)
    80002e4c:	6105                	addi	sp,sp,32
    80002e4e:	8082                	ret

0000000080002e50 <syscall>:
[SYS_close]   sys_close,
};

void
syscall(void)
{
    80002e50:	1101                	addi	sp,sp,-32
    80002e52:	ec06                	sd	ra,24(sp)
    80002e54:	e822                	sd	s0,16(sp)
    80002e56:	e426                	sd	s1,8(sp)
    80002e58:	e04a                	sd	s2,0(sp)
    80002e5a:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002e5c:	fffff097          	auipc	ra,0xfffff
    80002e60:	d3e080e7          	jalr	-706(ra) # 80001b9a <myproc>
    80002e64:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002e66:	06053903          	ld	s2,96(a0)
    80002e6a:	0a893783          	ld	a5,168(s2)
    80002e6e:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002e72:	37fd                	addiw	a5,a5,-1
    80002e74:	4751                	li	a4,20
    80002e76:	00f76f63          	bltu	a4,a5,80002e94 <syscall+0x44>
    80002e7a:	00369713          	slli	a4,a3,0x3
    80002e7e:	00005797          	auipc	a5,0x5
    80002e82:	63278793          	addi	a5,a5,1586 # 800084b0 <syscalls>
    80002e86:	97ba                	add	a5,a5,a4
    80002e88:	639c                	ld	a5,0(a5)
    80002e8a:	c789                	beqz	a5,80002e94 <syscall+0x44>
    p->trapframe->a0 = syscalls[num]();
    80002e8c:	9782                	jalr	a5
    80002e8e:	06a93823          	sd	a0,112(s2)
    80002e92:	a839                	j	80002eb0 <syscall+0x60>
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002e94:	16048613          	addi	a2,s1,352
    80002e98:	5c8c                	lw	a1,56(s1)
    80002e9a:	00005517          	auipc	a0,0x5
    80002e9e:	5de50513          	addi	a0,a0,1502 # 80008478 <states.1742+0x148>
    80002ea2:	ffffd097          	auipc	ra,0xffffd
    80002ea6:	6f0080e7          	jalr	1776(ra) # 80000592 <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002eaa:	70bc                	ld	a5,96(s1)
    80002eac:	577d                	li	a4,-1
    80002eae:	fbb8                	sd	a4,112(a5)
  }
}
    80002eb0:	60e2                	ld	ra,24(sp)
    80002eb2:	6442                	ld	s0,16(sp)
    80002eb4:	64a2                	ld	s1,8(sp)
    80002eb6:	6902                	ld	s2,0(sp)
    80002eb8:	6105                	addi	sp,sp,32
    80002eba:	8082                	ret

0000000080002ebc <sys_exit>:
#include "spinlock.h"
#include "proc.h"

uint64
sys_exit(void)
{
    80002ebc:	1101                	addi	sp,sp,-32
    80002ebe:	ec06                	sd	ra,24(sp)
    80002ec0:	e822                	sd	s0,16(sp)
    80002ec2:	1000                	addi	s0,sp,32
  int n;
  if(argint(0, &n) < 0)
    80002ec4:	fec40593          	addi	a1,s0,-20
    80002ec8:	4501                	li	a0,0
    80002eca:	00000097          	auipc	ra,0x0
    80002ece:	f12080e7          	jalr	-238(ra) # 80002ddc <argint>
    return -1;
    80002ed2:	57fd                	li	a5,-1
  if(argint(0, &n) < 0)
    80002ed4:	00054963          	bltz	a0,80002ee6 <sys_exit+0x2a>
  exit(n);
    80002ed8:	fec42503          	lw	a0,-20(s0)
    80002edc:	fffff097          	auipc	ra,0xfffff
    80002ee0:	13e080e7          	jalr	318(ra) # 8000201a <exit>
  return 0;  // not reached
    80002ee4:	4781                	li	a5,0
}
    80002ee6:	853e                	mv	a0,a5
    80002ee8:	60e2                	ld	ra,24(sp)
    80002eea:	6442                	ld	s0,16(sp)
    80002eec:	6105                	addi	sp,sp,32
    80002eee:	8082                	ret

0000000080002ef0 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002ef0:	1141                	addi	sp,sp,-16
    80002ef2:	e406                	sd	ra,8(sp)
    80002ef4:	e022                	sd	s0,0(sp)
    80002ef6:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002ef8:	fffff097          	auipc	ra,0xfffff
    80002efc:	ca2080e7          	jalr	-862(ra) # 80001b9a <myproc>
}
    80002f00:	5d08                	lw	a0,56(a0)
    80002f02:	60a2                	ld	ra,8(sp)
    80002f04:	6402                	ld	s0,0(sp)
    80002f06:	0141                	addi	sp,sp,16
    80002f08:	8082                	ret

0000000080002f0a <sys_fork>:

uint64
sys_fork(void)
{
    80002f0a:	1141                	addi	sp,sp,-16
    80002f0c:	e406                	sd	ra,8(sp)
    80002f0e:	e022                	sd	s0,0(sp)
    80002f10:	0800                	addi	s0,sp,16
  return fork();
    80002f12:	fffff097          	auipc	ra,0xfffff
    80002f16:	7b4080e7          	jalr	1972(ra) # 800026c6 <fork>
}
    80002f1a:	60a2                	ld	ra,8(sp)
    80002f1c:	6402                	ld	s0,0(sp)
    80002f1e:	0141                	addi	sp,sp,16
    80002f20:	8082                	ret

0000000080002f22 <sys_wait>:

uint64
sys_wait(void)
{
    80002f22:	1101                	addi	sp,sp,-32
    80002f24:	ec06                	sd	ra,24(sp)
    80002f26:	e822                	sd	s0,16(sp)
    80002f28:	1000                	addi	s0,sp,32
  uint64 p;
  if(argaddr(0, &p) < 0)
    80002f2a:	fe840593          	addi	a1,s0,-24
    80002f2e:	4501                	li	a0,0
    80002f30:	00000097          	auipc	ra,0x0
    80002f34:	ece080e7          	jalr	-306(ra) # 80002dfe <argaddr>
    80002f38:	87aa                	mv	a5,a0
    return -1;
    80002f3a:	557d                	li	a0,-1
  if(argaddr(0, &p) < 0)
    80002f3c:	0007c863          	bltz	a5,80002f4c <sys_wait+0x2a>
  return wait(p);
    80002f40:	fe843503          	ld	a0,-24(s0)
    80002f44:	00000097          	auipc	ra,0x0
    80002f48:	89e080e7          	jalr	-1890(ra) # 800027e2 <wait>
}
    80002f4c:	60e2                	ld	ra,24(sp)
    80002f4e:	6442                	ld	s0,16(sp)
    80002f50:	6105                	addi	sp,sp,32
    80002f52:	8082                	ret

0000000080002f54 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002f54:	7179                	addi	sp,sp,-48
    80002f56:	f406                	sd	ra,40(sp)
    80002f58:	f022                	sd	s0,32(sp)
    80002f5a:	ec26                	sd	s1,24(sp)
    80002f5c:	1800                	addi	s0,sp,48
  int addr;
  int n;

  if(argint(0, &n) < 0)
    80002f5e:	fdc40593          	addi	a1,s0,-36
    80002f62:	4501                	li	a0,0
    80002f64:	00000097          	auipc	ra,0x0
    80002f68:	e78080e7          	jalr	-392(ra) # 80002ddc <argint>
    80002f6c:	87aa                	mv	a5,a0
    return -1;
    80002f6e:	557d                	li	a0,-1
  if(argint(0, &n) < 0)
    80002f70:	0207c063          	bltz	a5,80002f90 <sys_sbrk+0x3c>
  addr = myproc()->sz;
    80002f74:	fffff097          	auipc	ra,0xfffff
    80002f78:	c26080e7          	jalr	-986(ra) # 80001b9a <myproc>
    80002f7c:	4524                	lw	s1,72(a0)
  if(growproc(n) < 0)
    80002f7e:	fdc42503          	lw	a0,-36(s0)
    80002f82:	fffff097          	auipc	ra,0xfffff
    80002f86:	dca080e7          	jalr	-566(ra) # 80001d4c <growproc>
    80002f8a:	00054863          	bltz	a0,80002f9a <sys_sbrk+0x46>
    return -1;
  return addr;
    80002f8e:	8526                	mv	a0,s1
}
    80002f90:	70a2                	ld	ra,40(sp)
    80002f92:	7402                	ld	s0,32(sp)
    80002f94:	64e2                	ld	s1,24(sp)
    80002f96:	6145                	addi	sp,sp,48
    80002f98:	8082                	ret
    return -1;
    80002f9a:	557d                	li	a0,-1
    80002f9c:	bfd5                	j	80002f90 <sys_sbrk+0x3c>

0000000080002f9e <sys_sleep>:

uint64
sys_sleep(void)
{
    80002f9e:	7139                	addi	sp,sp,-64
    80002fa0:	fc06                	sd	ra,56(sp)
    80002fa2:	f822                	sd	s0,48(sp)
    80002fa4:	f426                	sd	s1,40(sp)
    80002fa6:	f04a                	sd	s2,32(sp)
    80002fa8:	ec4e                	sd	s3,24(sp)
    80002faa:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  if(argint(0, &n) < 0)
    80002fac:	fcc40593          	addi	a1,s0,-52
    80002fb0:	4501                	li	a0,0
    80002fb2:	00000097          	auipc	ra,0x0
    80002fb6:	e2a080e7          	jalr	-470(ra) # 80002ddc <argint>
    return -1;
    80002fba:	57fd                	li	a5,-1
  if(argint(0, &n) < 0)
    80002fbc:	06054563          	bltz	a0,80003026 <sys_sleep+0x88>
  acquire(&tickslock);
    80002fc0:	00015517          	auipc	a0,0x15
    80002fc4:	9a850513          	addi	a0,a0,-1624 # 80017968 <tickslock>
    80002fc8:	ffffe097          	auipc	ra,0xffffe
    80002fcc:	c48080e7          	jalr	-952(ra) # 80000c10 <acquire>
  ticks0 = ticks;
    80002fd0:	00006917          	auipc	s2,0x6
    80002fd4:	05092903          	lw	s2,80(s2) # 80009020 <ticks>
  while(ticks - ticks0 < n){
    80002fd8:	fcc42783          	lw	a5,-52(s0)
    80002fdc:	cf85                	beqz	a5,80003014 <sys_sleep+0x76>
    if(myproc()->killed){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80002fde:	00015997          	auipc	s3,0x15
    80002fe2:	98a98993          	addi	s3,s3,-1654 # 80017968 <tickslock>
    80002fe6:	00006497          	auipc	s1,0x6
    80002fea:	03a48493          	addi	s1,s1,58 # 80009020 <ticks>
    if(myproc()->killed){
    80002fee:	fffff097          	auipc	ra,0xfffff
    80002ff2:	bac080e7          	jalr	-1108(ra) # 80001b9a <myproc>
    80002ff6:	591c                	lw	a5,48(a0)
    80002ff8:	ef9d                	bnez	a5,80003036 <sys_sleep+0x98>
    sleep(&ticks, &tickslock);
    80002ffa:	85ce                	mv	a1,s3
    80002ffc:	8526                	mv	a0,s1
    80002ffe:	fffff097          	auipc	ra,0xfffff
    80003002:	162080e7          	jalr	354(ra) # 80002160 <sleep>
  while(ticks - ticks0 < n){
    80003006:	409c                	lw	a5,0(s1)
    80003008:	412787bb          	subw	a5,a5,s2
    8000300c:	fcc42703          	lw	a4,-52(s0)
    80003010:	fce7efe3          	bltu	a5,a4,80002fee <sys_sleep+0x50>
  }
  release(&tickslock);
    80003014:	00015517          	auipc	a0,0x15
    80003018:	95450513          	addi	a0,a0,-1708 # 80017968 <tickslock>
    8000301c:	ffffe097          	auipc	ra,0xffffe
    80003020:	ca8080e7          	jalr	-856(ra) # 80000cc4 <release>
  return 0;
    80003024:	4781                	li	a5,0
}
    80003026:	853e                	mv	a0,a5
    80003028:	70e2                	ld	ra,56(sp)
    8000302a:	7442                	ld	s0,48(sp)
    8000302c:	74a2                	ld	s1,40(sp)
    8000302e:	7902                	ld	s2,32(sp)
    80003030:	69e2                	ld	s3,24(sp)
    80003032:	6121                	addi	sp,sp,64
    80003034:	8082                	ret
      release(&tickslock);
    80003036:	00015517          	auipc	a0,0x15
    8000303a:	93250513          	addi	a0,a0,-1742 # 80017968 <tickslock>
    8000303e:	ffffe097          	auipc	ra,0xffffe
    80003042:	c86080e7          	jalr	-890(ra) # 80000cc4 <release>
      return -1;
    80003046:	57fd                	li	a5,-1
    80003048:	bff9                	j	80003026 <sys_sleep+0x88>

000000008000304a <sys_kill>:

uint64
sys_kill(void)
{
    8000304a:	1101                	addi	sp,sp,-32
    8000304c:	ec06                	sd	ra,24(sp)
    8000304e:	e822                	sd	s0,16(sp)
    80003050:	1000                	addi	s0,sp,32
  int pid;

  if(argint(0, &pid) < 0)
    80003052:	fec40593          	addi	a1,s0,-20
    80003056:	4501                	li	a0,0
    80003058:	00000097          	auipc	ra,0x0
    8000305c:	d84080e7          	jalr	-636(ra) # 80002ddc <argint>
    80003060:	87aa                	mv	a5,a0
    return -1;
    80003062:	557d                	li	a0,-1
  if(argint(0, &pid) < 0)
    80003064:	0007c863          	bltz	a5,80003074 <sys_kill+0x2a>
  return kill(pid);
    80003068:	fec42503          	lw	a0,-20(s0)
    8000306c:	fffff097          	auipc	ra,0xfffff
    80003070:	1dc080e7          	jalr	476(ra) # 80002248 <kill>
}
    80003074:	60e2                	ld	ra,24(sp)
    80003076:	6442                	ld	s0,16(sp)
    80003078:	6105                	addi	sp,sp,32
    8000307a:	8082                	ret

000000008000307c <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    8000307c:	1101                	addi	sp,sp,-32
    8000307e:	ec06                	sd	ra,24(sp)
    80003080:	e822                	sd	s0,16(sp)
    80003082:	e426                	sd	s1,8(sp)
    80003084:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80003086:	00015517          	auipc	a0,0x15
    8000308a:	8e250513          	addi	a0,a0,-1822 # 80017968 <tickslock>
    8000308e:	ffffe097          	auipc	ra,0xffffe
    80003092:	b82080e7          	jalr	-1150(ra) # 80000c10 <acquire>
  xticks = ticks;
    80003096:	00006497          	auipc	s1,0x6
    8000309a:	f8a4a483          	lw	s1,-118(s1) # 80009020 <ticks>
  release(&tickslock);
    8000309e:	00015517          	auipc	a0,0x15
    800030a2:	8ca50513          	addi	a0,a0,-1846 # 80017968 <tickslock>
    800030a6:	ffffe097          	auipc	ra,0xffffe
    800030aa:	c1e080e7          	jalr	-994(ra) # 80000cc4 <release>
  return xticks;
}
    800030ae:	02049513          	slli	a0,s1,0x20
    800030b2:	9101                	srli	a0,a0,0x20
    800030b4:	60e2                	ld	ra,24(sp)
    800030b6:	6442                	ld	s0,16(sp)
    800030b8:	64a2                	ld	s1,8(sp)
    800030ba:	6105                	addi	sp,sp,32
    800030bc:	8082                	ret

00000000800030be <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    800030be:	7179                	addi	sp,sp,-48
    800030c0:	f406                	sd	ra,40(sp)
    800030c2:	f022                	sd	s0,32(sp)
    800030c4:	ec26                	sd	s1,24(sp)
    800030c6:	e84a                	sd	s2,16(sp)
    800030c8:	e44e                	sd	s3,8(sp)
    800030ca:	e052                	sd	s4,0(sp)
    800030cc:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    800030ce:	00005597          	auipc	a1,0x5
    800030d2:	49258593          	addi	a1,a1,1170 # 80008560 <syscalls+0xb0>
    800030d6:	00015517          	auipc	a0,0x15
    800030da:	8aa50513          	addi	a0,a0,-1878 # 80017980 <bcache>
    800030de:	ffffe097          	auipc	ra,0xffffe
    800030e2:	aa2080e7          	jalr	-1374(ra) # 80000b80 <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    800030e6:	0001d797          	auipc	a5,0x1d
    800030ea:	89a78793          	addi	a5,a5,-1894 # 8001f980 <bcache+0x8000>
    800030ee:	0001d717          	auipc	a4,0x1d
    800030f2:	afa70713          	addi	a4,a4,-1286 # 8001fbe8 <bcache+0x8268>
    800030f6:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    800030fa:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    800030fe:	00015497          	auipc	s1,0x15
    80003102:	89a48493          	addi	s1,s1,-1894 # 80017998 <bcache+0x18>
    b->next = bcache.head.next;
    80003106:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80003108:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    8000310a:	00005a17          	auipc	s4,0x5
    8000310e:	45ea0a13          	addi	s4,s4,1118 # 80008568 <syscalls+0xb8>
    b->next = bcache.head.next;
    80003112:	2b893783          	ld	a5,696(s2)
    80003116:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80003118:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    8000311c:	85d2                	mv	a1,s4
    8000311e:	01048513          	addi	a0,s1,16
    80003122:	00001097          	auipc	ra,0x1
    80003126:	4ac080e7          	jalr	1196(ra) # 800045ce <initsleeplock>
    bcache.head.next->prev = b;
    8000312a:	2b893783          	ld	a5,696(s2)
    8000312e:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80003130:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80003134:	45848493          	addi	s1,s1,1112
    80003138:	fd349de3          	bne	s1,s3,80003112 <binit+0x54>
  }
}
    8000313c:	70a2                	ld	ra,40(sp)
    8000313e:	7402                	ld	s0,32(sp)
    80003140:	64e2                	ld	s1,24(sp)
    80003142:	6942                	ld	s2,16(sp)
    80003144:	69a2                	ld	s3,8(sp)
    80003146:	6a02                	ld	s4,0(sp)
    80003148:	6145                	addi	sp,sp,48
    8000314a:	8082                	ret

000000008000314c <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    8000314c:	7179                	addi	sp,sp,-48
    8000314e:	f406                	sd	ra,40(sp)
    80003150:	f022                	sd	s0,32(sp)
    80003152:	ec26                	sd	s1,24(sp)
    80003154:	e84a                	sd	s2,16(sp)
    80003156:	e44e                	sd	s3,8(sp)
    80003158:	1800                	addi	s0,sp,48
    8000315a:	89aa                	mv	s3,a0
    8000315c:	892e                	mv	s2,a1
  acquire(&bcache.lock);
    8000315e:	00015517          	auipc	a0,0x15
    80003162:	82250513          	addi	a0,a0,-2014 # 80017980 <bcache>
    80003166:	ffffe097          	auipc	ra,0xffffe
    8000316a:	aaa080e7          	jalr	-1366(ra) # 80000c10 <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    8000316e:	0001d497          	auipc	s1,0x1d
    80003172:	aca4b483          	ld	s1,-1334(s1) # 8001fc38 <bcache+0x82b8>
    80003176:	0001d797          	auipc	a5,0x1d
    8000317a:	a7278793          	addi	a5,a5,-1422 # 8001fbe8 <bcache+0x8268>
    8000317e:	02f48f63          	beq	s1,a5,800031bc <bread+0x70>
    80003182:	873e                	mv	a4,a5
    80003184:	a021                	j	8000318c <bread+0x40>
    80003186:	68a4                	ld	s1,80(s1)
    80003188:	02e48a63          	beq	s1,a4,800031bc <bread+0x70>
    if(b->dev == dev && b->blockno == blockno){
    8000318c:	449c                	lw	a5,8(s1)
    8000318e:	ff379ce3          	bne	a5,s3,80003186 <bread+0x3a>
    80003192:	44dc                	lw	a5,12(s1)
    80003194:	ff2799e3          	bne	a5,s2,80003186 <bread+0x3a>
      b->refcnt++;
    80003198:	40bc                	lw	a5,64(s1)
    8000319a:	2785                	addiw	a5,a5,1
    8000319c:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    8000319e:	00014517          	auipc	a0,0x14
    800031a2:	7e250513          	addi	a0,a0,2018 # 80017980 <bcache>
    800031a6:	ffffe097          	auipc	ra,0xffffe
    800031aa:	b1e080e7          	jalr	-1250(ra) # 80000cc4 <release>
      acquiresleep(&b->lock);
    800031ae:	01048513          	addi	a0,s1,16
    800031b2:	00001097          	auipc	ra,0x1
    800031b6:	456080e7          	jalr	1110(ra) # 80004608 <acquiresleep>
      return b;
    800031ba:	a8b9                	j	80003218 <bread+0xcc>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    800031bc:	0001d497          	auipc	s1,0x1d
    800031c0:	a744b483          	ld	s1,-1420(s1) # 8001fc30 <bcache+0x82b0>
    800031c4:	0001d797          	auipc	a5,0x1d
    800031c8:	a2478793          	addi	a5,a5,-1500 # 8001fbe8 <bcache+0x8268>
    800031cc:	00f48863          	beq	s1,a5,800031dc <bread+0x90>
    800031d0:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    800031d2:	40bc                	lw	a5,64(s1)
    800031d4:	cf81                	beqz	a5,800031ec <bread+0xa0>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    800031d6:	64a4                	ld	s1,72(s1)
    800031d8:	fee49de3          	bne	s1,a4,800031d2 <bread+0x86>
  panic("bget: no buffers");
    800031dc:	00005517          	auipc	a0,0x5
    800031e0:	39450513          	addi	a0,a0,916 # 80008570 <syscalls+0xc0>
    800031e4:	ffffd097          	auipc	ra,0xffffd
    800031e8:	364080e7          	jalr	868(ra) # 80000548 <panic>
      b->dev = dev;
    800031ec:	0134a423          	sw	s3,8(s1)
      b->blockno = blockno;
    800031f0:	0124a623          	sw	s2,12(s1)
      b->valid = 0;
    800031f4:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    800031f8:	4785                	li	a5,1
    800031fa:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    800031fc:	00014517          	auipc	a0,0x14
    80003200:	78450513          	addi	a0,a0,1924 # 80017980 <bcache>
    80003204:	ffffe097          	auipc	ra,0xffffe
    80003208:	ac0080e7          	jalr	-1344(ra) # 80000cc4 <release>
      acquiresleep(&b->lock);
    8000320c:	01048513          	addi	a0,s1,16
    80003210:	00001097          	auipc	ra,0x1
    80003214:	3f8080e7          	jalr	1016(ra) # 80004608 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80003218:	409c                	lw	a5,0(s1)
    8000321a:	cb89                	beqz	a5,8000322c <bread+0xe0>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    8000321c:	8526                	mv	a0,s1
    8000321e:	70a2                	ld	ra,40(sp)
    80003220:	7402                	ld	s0,32(sp)
    80003222:	64e2                	ld	s1,24(sp)
    80003224:	6942                	ld	s2,16(sp)
    80003226:	69a2                	ld	s3,8(sp)
    80003228:	6145                	addi	sp,sp,48
    8000322a:	8082                	ret
    virtio_disk_rw(b, 0);
    8000322c:	4581                	li	a1,0
    8000322e:	8526                	mv	a0,s1
    80003230:	00003097          	auipc	ra,0x3
    80003234:	f5c080e7          	jalr	-164(ra) # 8000618c <virtio_disk_rw>
    b->valid = 1;
    80003238:	4785                	li	a5,1
    8000323a:	c09c                	sw	a5,0(s1)
  return b;
    8000323c:	b7c5                	j	8000321c <bread+0xd0>

000000008000323e <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    8000323e:	1101                	addi	sp,sp,-32
    80003240:	ec06                	sd	ra,24(sp)
    80003242:	e822                	sd	s0,16(sp)
    80003244:	e426                	sd	s1,8(sp)
    80003246:	1000                	addi	s0,sp,32
    80003248:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    8000324a:	0541                	addi	a0,a0,16
    8000324c:	00001097          	auipc	ra,0x1
    80003250:	456080e7          	jalr	1110(ra) # 800046a2 <holdingsleep>
    80003254:	cd01                	beqz	a0,8000326c <bwrite+0x2e>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80003256:	4585                	li	a1,1
    80003258:	8526                	mv	a0,s1
    8000325a:	00003097          	auipc	ra,0x3
    8000325e:	f32080e7          	jalr	-206(ra) # 8000618c <virtio_disk_rw>
}
    80003262:	60e2                	ld	ra,24(sp)
    80003264:	6442                	ld	s0,16(sp)
    80003266:	64a2                	ld	s1,8(sp)
    80003268:	6105                	addi	sp,sp,32
    8000326a:	8082                	ret
    panic("bwrite");
    8000326c:	00005517          	auipc	a0,0x5
    80003270:	31c50513          	addi	a0,a0,796 # 80008588 <syscalls+0xd8>
    80003274:	ffffd097          	auipc	ra,0xffffd
    80003278:	2d4080e7          	jalr	724(ra) # 80000548 <panic>

000000008000327c <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    8000327c:	1101                	addi	sp,sp,-32
    8000327e:	ec06                	sd	ra,24(sp)
    80003280:	e822                	sd	s0,16(sp)
    80003282:	e426                	sd	s1,8(sp)
    80003284:	e04a                	sd	s2,0(sp)
    80003286:	1000                	addi	s0,sp,32
    80003288:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    8000328a:	01050913          	addi	s2,a0,16
    8000328e:	854a                	mv	a0,s2
    80003290:	00001097          	auipc	ra,0x1
    80003294:	412080e7          	jalr	1042(ra) # 800046a2 <holdingsleep>
    80003298:	c92d                	beqz	a0,8000330a <brelse+0x8e>
    panic("brelse");

  releasesleep(&b->lock);
    8000329a:	854a                	mv	a0,s2
    8000329c:	00001097          	auipc	ra,0x1
    800032a0:	3c2080e7          	jalr	962(ra) # 8000465e <releasesleep>

  acquire(&bcache.lock);
    800032a4:	00014517          	auipc	a0,0x14
    800032a8:	6dc50513          	addi	a0,a0,1756 # 80017980 <bcache>
    800032ac:	ffffe097          	auipc	ra,0xffffe
    800032b0:	964080e7          	jalr	-1692(ra) # 80000c10 <acquire>
  b->refcnt--;
    800032b4:	40bc                	lw	a5,64(s1)
    800032b6:	37fd                	addiw	a5,a5,-1
    800032b8:	0007871b          	sext.w	a4,a5
    800032bc:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    800032be:	eb05                	bnez	a4,800032ee <brelse+0x72>
    // no one is waiting for it.
    b->next->prev = b->prev;
    800032c0:	68bc                	ld	a5,80(s1)
    800032c2:	64b8                	ld	a4,72(s1)
    800032c4:	e7b8                	sd	a4,72(a5)
    b->prev->next = b->next;
    800032c6:	64bc                	ld	a5,72(s1)
    800032c8:	68b8                	ld	a4,80(s1)
    800032ca:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    800032cc:	0001c797          	auipc	a5,0x1c
    800032d0:	6b478793          	addi	a5,a5,1716 # 8001f980 <bcache+0x8000>
    800032d4:	2b87b703          	ld	a4,696(a5)
    800032d8:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    800032da:	0001d717          	auipc	a4,0x1d
    800032de:	90e70713          	addi	a4,a4,-1778 # 8001fbe8 <bcache+0x8268>
    800032e2:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    800032e4:	2b87b703          	ld	a4,696(a5)
    800032e8:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    800032ea:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    800032ee:	00014517          	auipc	a0,0x14
    800032f2:	69250513          	addi	a0,a0,1682 # 80017980 <bcache>
    800032f6:	ffffe097          	auipc	ra,0xffffe
    800032fa:	9ce080e7          	jalr	-1586(ra) # 80000cc4 <release>
}
    800032fe:	60e2                	ld	ra,24(sp)
    80003300:	6442                	ld	s0,16(sp)
    80003302:	64a2                	ld	s1,8(sp)
    80003304:	6902                	ld	s2,0(sp)
    80003306:	6105                	addi	sp,sp,32
    80003308:	8082                	ret
    panic("brelse");
    8000330a:	00005517          	auipc	a0,0x5
    8000330e:	28650513          	addi	a0,a0,646 # 80008590 <syscalls+0xe0>
    80003312:	ffffd097          	auipc	ra,0xffffd
    80003316:	236080e7          	jalr	566(ra) # 80000548 <panic>

000000008000331a <bpin>:

void
bpin(struct buf *b) {
    8000331a:	1101                	addi	sp,sp,-32
    8000331c:	ec06                	sd	ra,24(sp)
    8000331e:	e822                	sd	s0,16(sp)
    80003320:	e426                	sd	s1,8(sp)
    80003322:	1000                	addi	s0,sp,32
    80003324:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003326:	00014517          	auipc	a0,0x14
    8000332a:	65a50513          	addi	a0,a0,1626 # 80017980 <bcache>
    8000332e:	ffffe097          	auipc	ra,0xffffe
    80003332:	8e2080e7          	jalr	-1822(ra) # 80000c10 <acquire>
  b->refcnt++;
    80003336:	40bc                	lw	a5,64(s1)
    80003338:	2785                	addiw	a5,a5,1
    8000333a:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    8000333c:	00014517          	auipc	a0,0x14
    80003340:	64450513          	addi	a0,a0,1604 # 80017980 <bcache>
    80003344:	ffffe097          	auipc	ra,0xffffe
    80003348:	980080e7          	jalr	-1664(ra) # 80000cc4 <release>
}
    8000334c:	60e2                	ld	ra,24(sp)
    8000334e:	6442                	ld	s0,16(sp)
    80003350:	64a2                	ld	s1,8(sp)
    80003352:	6105                	addi	sp,sp,32
    80003354:	8082                	ret

0000000080003356 <bunpin>:

void
bunpin(struct buf *b) {
    80003356:	1101                	addi	sp,sp,-32
    80003358:	ec06                	sd	ra,24(sp)
    8000335a:	e822                	sd	s0,16(sp)
    8000335c:	e426                	sd	s1,8(sp)
    8000335e:	1000                	addi	s0,sp,32
    80003360:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003362:	00014517          	auipc	a0,0x14
    80003366:	61e50513          	addi	a0,a0,1566 # 80017980 <bcache>
    8000336a:	ffffe097          	auipc	ra,0xffffe
    8000336e:	8a6080e7          	jalr	-1882(ra) # 80000c10 <acquire>
  b->refcnt--;
    80003372:	40bc                	lw	a5,64(s1)
    80003374:	37fd                	addiw	a5,a5,-1
    80003376:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003378:	00014517          	auipc	a0,0x14
    8000337c:	60850513          	addi	a0,a0,1544 # 80017980 <bcache>
    80003380:	ffffe097          	auipc	ra,0xffffe
    80003384:	944080e7          	jalr	-1724(ra) # 80000cc4 <release>
}
    80003388:	60e2                	ld	ra,24(sp)
    8000338a:	6442                	ld	s0,16(sp)
    8000338c:	64a2                	ld	s1,8(sp)
    8000338e:	6105                	addi	sp,sp,32
    80003390:	8082                	ret

0000000080003392 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80003392:	1101                	addi	sp,sp,-32
    80003394:	ec06                	sd	ra,24(sp)
    80003396:	e822                	sd	s0,16(sp)
    80003398:	e426                	sd	s1,8(sp)
    8000339a:	e04a                	sd	s2,0(sp)
    8000339c:	1000                	addi	s0,sp,32
    8000339e:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    800033a0:	00d5d59b          	srliw	a1,a1,0xd
    800033a4:	0001d797          	auipc	a5,0x1d
    800033a8:	cb87a783          	lw	a5,-840(a5) # 8002005c <sb+0x1c>
    800033ac:	9dbd                	addw	a1,a1,a5
    800033ae:	00000097          	auipc	ra,0x0
    800033b2:	d9e080e7          	jalr	-610(ra) # 8000314c <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    800033b6:	0074f713          	andi	a4,s1,7
    800033ba:	4785                	li	a5,1
    800033bc:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    800033c0:	14ce                	slli	s1,s1,0x33
    800033c2:	90d9                	srli	s1,s1,0x36
    800033c4:	00950733          	add	a4,a0,s1
    800033c8:	05874703          	lbu	a4,88(a4)
    800033cc:	00e7f6b3          	and	a3,a5,a4
    800033d0:	c69d                	beqz	a3,800033fe <bfree+0x6c>
    800033d2:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    800033d4:	94aa                	add	s1,s1,a0
    800033d6:	fff7c793          	not	a5,a5
    800033da:	8ff9                	and	a5,a5,a4
    800033dc:	04f48c23          	sb	a5,88(s1)
  log_write(bp);
    800033e0:	00001097          	auipc	ra,0x1
    800033e4:	100080e7          	jalr	256(ra) # 800044e0 <log_write>
  brelse(bp);
    800033e8:	854a                	mv	a0,s2
    800033ea:	00000097          	auipc	ra,0x0
    800033ee:	e92080e7          	jalr	-366(ra) # 8000327c <brelse>
}
    800033f2:	60e2                	ld	ra,24(sp)
    800033f4:	6442                	ld	s0,16(sp)
    800033f6:	64a2                	ld	s1,8(sp)
    800033f8:	6902                	ld	s2,0(sp)
    800033fa:	6105                	addi	sp,sp,32
    800033fc:	8082                	ret
    panic("freeing free block");
    800033fe:	00005517          	auipc	a0,0x5
    80003402:	19a50513          	addi	a0,a0,410 # 80008598 <syscalls+0xe8>
    80003406:	ffffd097          	auipc	ra,0xffffd
    8000340a:	142080e7          	jalr	322(ra) # 80000548 <panic>

000000008000340e <balloc>:
{
    8000340e:	711d                	addi	sp,sp,-96
    80003410:	ec86                	sd	ra,88(sp)
    80003412:	e8a2                	sd	s0,80(sp)
    80003414:	e4a6                	sd	s1,72(sp)
    80003416:	e0ca                	sd	s2,64(sp)
    80003418:	fc4e                	sd	s3,56(sp)
    8000341a:	f852                	sd	s4,48(sp)
    8000341c:	f456                	sd	s5,40(sp)
    8000341e:	f05a                	sd	s6,32(sp)
    80003420:	ec5e                	sd	s7,24(sp)
    80003422:	e862                	sd	s8,16(sp)
    80003424:	e466                	sd	s9,8(sp)
    80003426:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80003428:	0001d797          	auipc	a5,0x1d
    8000342c:	c1c7a783          	lw	a5,-996(a5) # 80020044 <sb+0x4>
    80003430:	cbd1                	beqz	a5,800034c4 <balloc+0xb6>
    80003432:	8baa                	mv	s7,a0
    80003434:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80003436:	0001db17          	auipc	s6,0x1d
    8000343a:	c0ab0b13          	addi	s6,s6,-1014 # 80020040 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000343e:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    80003440:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003442:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80003444:	6c89                	lui	s9,0x2
    80003446:	a831                	j	80003462 <balloc+0x54>
    brelse(bp);
    80003448:	854a                	mv	a0,s2
    8000344a:	00000097          	auipc	ra,0x0
    8000344e:	e32080e7          	jalr	-462(ra) # 8000327c <brelse>
  for(b = 0; b < sb.size; b += BPB){
    80003452:	015c87bb          	addw	a5,s9,s5
    80003456:	00078a9b          	sext.w	s5,a5
    8000345a:	004b2703          	lw	a4,4(s6)
    8000345e:	06eaf363          	bgeu	s5,a4,800034c4 <balloc+0xb6>
    bp = bread(dev, BBLOCK(b, sb));
    80003462:	41fad79b          	sraiw	a5,s5,0x1f
    80003466:	0137d79b          	srliw	a5,a5,0x13
    8000346a:	015787bb          	addw	a5,a5,s5
    8000346e:	40d7d79b          	sraiw	a5,a5,0xd
    80003472:	01cb2583          	lw	a1,28(s6)
    80003476:	9dbd                	addw	a1,a1,a5
    80003478:	855e                	mv	a0,s7
    8000347a:	00000097          	auipc	ra,0x0
    8000347e:	cd2080e7          	jalr	-814(ra) # 8000314c <bread>
    80003482:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003484:	004b2503          	lw	a0,4(s6)
    80003488:	000a849b          	sext.w	s1,s5
    8000348c:	8662                	mv	a2,s8
    8000348e:	faa4fde3          	bgeu	s1,a0,80003448 <balloc+0x3a>
      m = 1 << (bi % 8);
    80003492:	41f6579b          	sraiw	a5,a2,0x1f
    80003496:	01d7d69b          	srliw	a3,a5,0x1d
    8000349a:	00c6873b          	addw	a4,a3,a2
    8000349e:	00777793          	andi	a5,a4,7
    800034a2:	9f95                	subw	a5,a5,a3
    800034a4:	00f997bb          	sllw	a5,s3,a5
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    800034a8:	4037571b          	sraiw	a4,a4,0x3
    800034ac:	00e906b3          	add	a3,s2,a4
    800034b0:	0586c683          	lbu	a3,88(a3)
    800034b4:	00d7f5b3          	and	a1,a5,a3
    800034b8:	cd91                	beqz	a1,800034d4 <balloc+0xc6>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800034ba:	2605                	addiw	a2,a2,1
    800034bc:	2485                	addiw	s1,s1,1
    800034be:	fd4618e3          	bne	a2,s4,8000348e <balloc+0x80>
    800034c2:	b759                	j	80003448 <balloc+0x3a>
  panic("balloc: out of blocks");
    800034c4:	00005517          	auipc	a0,0x5
    800034c8:	0ec50513          	addi	a0,a0,236 # 800085b0 <syscalls+0x100>
    800034cc:	ffffd097          	auipc	ra,0xffffd
    800034d0:	07c080e7          	jalr	124(ra) # 80000548 <panic>
        bp->data[bi/8] |= m;  // Mark block in use.
    800034d4:	974a                	add	a4,a4,s2
    800034d6:	8fd5                	or	a5,a5,a3
    800034d8:	04f70c23          	sb	a5,88(a4)
        log_write(bp);
    800034dc:	854a                	mv	a0,s2
    800034de:	00001097          	auipc	ra,0x1
    800034e2:	002080e7          	jalr	2(ra) # 800044e0 <log_write>
        brelse(bp);
    800034e6:	854a                	mv	a0,s2
    800034e8:	00000097          	auipc	ra,0x0
    800034ec:	d94080e7          	jalr	-620(ra) # 8000327c <brelse>
  bp = bread(dev, bno);
    800034f0:	85a6                	mv	a1,s1
    800034f2:	855e                	mv	a0,s7
    800034f4:	00000097          	auipc	ra,0x0
    800034f8:	c58080e7          	jalr	-936(ra) # 8000314c <bread>
    800034fc:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    800034fe:	40000613          	li	a2,1024
    80003502:	4581                	li	a1,0
    80003504:	05850513          	addi	a0,a0,88
    80003508:	ffffe097          	auipc	ra,0xffffe
    8000350c:	804080e7          	jalr	-2044(ra) # 80000d0c <memset>
  log_write(bp);
    80003510:	854a                	mv	a0,s2
    80003512:	00001097          	auipc	ra,0x1
    80003516:	fce080e7          	jalr	-50(ra) # 800044e0 <log_write>
  brelse(bp);
    8000351a:	854a                	mv	a0,s2
    8000351c:	00000097          	auipc	ra,0x0
    80003520:	d60080e7          	jalr	-672(ra) # 8000327c <brelse>
}
    80003524:	8526                	mv	a0,s1
    80003526:	60e6                	ld	ra,88(sp)
    80003528:	6446                	ld	s0,80(sp)
    8000352a:	64a6                	ld	s1,72(sp)
    8000352c:	6906                	ld	s2,64(sp)
    8000352e:	79e2                	ld	s3,56(sp)
    80003530:	7a42                	ld	s4,48(sp)
    80003532:	7aa2                	ld	s5,40(sp)
    80003534:	7b02                	ld	s6,32(sp)
    80003536:	6be2                	ld	s7,24(sp)
    80003538:	6c42                	ld	s8,16(sp)
    8000353a:	6ca2                	ld	s9,8(sp)
    8000353c:	6125                	addi	sp,sp,96
    8000353e:	8082                	ret

0000000080003540 <bmap>:

// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
static uint
bmap(struct inode *ip, uint bn)
{
    80003540:	7179                	addi	sp,sp,-48
    80003542:	f406                	sd	ra,40(sp)
    80003544:	f022                	sd	s0,32(sp)
    80003546:	ec26                	sd	s1,24(sp)
    80003548:	e84a                	sd	s2,16(sp)
    8000354a:	e44e                	sd	s3,8(sp)
    8000354c:	e052                	sd	s4,0(sp)
    8000354e:	1800                	addi	s0,sp,48
    80003550:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    80003552:	47ad                	li	a5,11
    80003554:	04b7fe63          	bgeu	a5,a1,800035b0 <bmap+0x70>
    if((addr = ip->addrs[bn]) == 0)
      ip->addrs[bn] = addr = balloc(ip->dev);
    return addr;
  }
  bn -= NDIRECT;
    80003558:	ff45849b          	addiw	s1,a1,-12
    8000355c:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    80003560:	0ff00793          	li	a5,255
    80003564:	0ae7e363          	bltu	a5,a4,8000360a <bmap+0xca>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0)
    80003568:	08052583          	lw	a1,128(a0)
    8000356c:	c5ad                	beqz	a1,800035d6 <bmap+0x96>
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
    bp = bread(ip->dev, addr);
    8000356e:	00092503          	lw	a0,0(s2)
    80003572:	00000097          	auipc	ra,0x0
    80003576:	bda080e7          	jalr	-1062(ra) # 8000314c <bread>
    8000357a:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    8000357c:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    80003580:	02049593          	slli	a1,s1,0x20
    80003584:	9181                	srli	a1,a1,0x20
    80003586:	058a                	slli	a1,a1,0x2
    80003588:	00b784b3          	add	s1,a5,a1
    8000358c:	0004a983          	lw	s3,0(s1)
    80003590:	04098d63          	beqz	s3,800035ea <bmap+0xaa>
      a[bn] = addr = balloc(ip->dev);
      log_write(bp);
    }
    brelse(bp);
    80003594:	8552                	mv	a0,s4
    80003596:	00000097          	auipc	ra,0x0
    8000359a:	ce6080e7          	jalr	-794(ra) # 8000327c <brelse>
    return addr;
  }

  panic("bmap: out of range");
}
    8000359e:	854e                	mv	a0,s3
    800035a0:	70a2                	ld	ra,40(sp)
    800035a2:	7402                	ld	s0,32(sp)
    800035a4:	64e2                	ld	s1,24(sp)
    800035a6:	6942                	ld	s2,16(sp)
    800035a8:	69a2                	ld	s3,8(sp)
    800035aa:	6a02                	ld	s4,0(sp)
    800035ac:	6145                	addi	sp,sp,48
    800035ae:	8082                	ret
    if((addr = ip->addrs[bn]) == 0)
    800035b0:	02059493          	slli	s1,a1,0x20
    800035b4:	9081                	srli	s1,s1,0x20
    800035b6:	048a                	slli	s1,s1,0x2
    800035b8:	94aa                	add	s1,s1,a0
    800035ba:	0504a983          	lw	s3,80(s1)
    800035be:	fe0990e3          	bnez	s3,8000359e <bmap+0x5e>
      ip->addrs[bn] = addr = balloc(ip->dev);
    800035c2:	4108                	lw	a0,0(a0)
    800035c4:	00000097          	auipc	ra,0x0
    800035c8:	e4a080e7          	jalr	-438(ra) # 8000340e <balloc>
    800035cc:	0005099b          	sext.w	s3,a0
    800035d0:	0534a823          	sw	s3,80(s1)
    800035d4:	b7e9                	j	8000359e <bmap+0x5e>
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
    800035d6:	4108                	lw	a0,0(a0)
    800035d8:	00000097          	auipc	ra,0x0
    800035dc:	e36080e7          	jalr	-458(ra) # 8000340e <balloc>
    800035e0:	0005059b          	sext.w	a1,a0
    800035e4:	08b92023          	sw	a1,128(s2)
    800035e8:	b759                	j	8000356e <bmap+0x2e>
      a[bn] = addr = balloc(ip->dev);
    800035ea:	00092503          	lw	a0,0(s2)
    800035ee:	00000097          	auipc	ra,0x0
    800035f2:	e20080e7          	jalr	-480(ra) # 8000340e <balloc>
    800035f6:	0005099b          	sext.w	s3,a0
    800035fa:	0134a023          	sw	s3,0(s1)
      log_write(bp);
    800035fe:	8552                	mv	a0,s4
    80003600:	00001097          	auipc	ra,0x1
    80003604:	ee0080e7          	jalr	-288(ra) # 800044e0 <log_write>
    80003608:	b771                	j	80003594 <bmap+0x54>
  panic("bmap: out of range");
    8000360a:	00005517          	auipc	a0,0x5
    8000360e:	fbe50513          	addi	a0,a0,-66 # 800085c8 <syscalls+0x118>
    80003612:	ffffd097          	auipc	ra,0xffffd
    80003616:	f36080e7          	jalr	-202(ra) # 80000548 <panic>

000000008000361a <iget>:
{
    8000361a:	7179                	addi	sp,sp,-48
    8000361c:	f406                	sd	ra,40(sp)
    8000361e:	f022                	sd	s0,32(sp)
    80003620:	ec26                	sd	s1,24(sp)
    80003622:	e84a                	sd	s2,16(sp)
    80003624:	e44e                	sd	s3,8(sp)
    80003626:	e052                	sd	s4,0(sp)
    80003628:	1800                	addi	s0,sp,48
    8000362a:	89aa                	mv	s3,a0
    8000362c:	8a2e                	mv	s4,a1
  acquire(&icache.lock);
    8000362e:	0001d517          	auipc	a0,0x1d
    80003632:	a3250513          	addi	a0,a0,-1486 # 80020060 <icache>
    80003636:	ffffd097          	auipc	ra,0xffffd
    8000363a:	5da080e7          	jalr	1498(ra) # 80000c10 <acquire>
  empty = 0;
    8000363e:	4901                	li	s2,0
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
    80003640:	0001d497          	auipc	s1,0x1d
    80003644:	a3848493          	addi	s1,s1,-1480 # 80020078 <icache+0x18>
    80003648:	0001e697          	auipc	a3,0x1e
    8000364c:	4c068693          	addi	a3,a3,1216 # 80021b08 <log>
    80003650:	a039                	j	8000365e <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80003652:	02090b63          	beqz	s2,80003688 <iget+0x6e>
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
    80003656:	08848493          	addi	s1,s1,136
    8000365a:	02d48a63          	beq	s1,a3,8000368e <iget+0x74>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    8000365e:	449c                	lw	a5,8(s1)
    80003660:	fef059e3          	blez	a5,80003652 <iget+0x38>
    80003664:	4098                	lw	a4,0(s1)
    80003666:	ff3716e3          	bne	a4,s3,80003652 <iget+0x38>
    8000366a:	40d8                	lw	a4,4(s1)
    8000366c:	ff4713e3          	bne	a4,s4,80003652 <iget+0x38>
      ip->ref++;
    80003670:	2785                	addiw	a5,a5,1
    80003672:	c49c                	sw	a5,8(s1)
      release(&icache.lock);
    80003674:	0001d517          	auipc	a0,0x1d
    80003678:	9ec50513          	addi	a0,a0,-1556 # 80020060 <icache>
    8000367c:	ffffd097          	auipc	ra,0xffffd
    80003680:	648080e7          	jalr	1608(ra) # 80000cc4 <release>
      return ip;
    80003684:	8926                	mv	s2,s1
    80003686:	a03d                	j	800036b4 <iget+0x9a>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80003688:	f7f9                	bnez	a5,80003656 <iget+0x3c>
    8000368a:	8926                	mv	s2,s1
    8000368c:	b7e9                	j	80003656 <iget+0x3c>
  if(empty == 0)
    8000368e:	02090c63          	beqz	s2,800036c6 <iget+0xac>
  ip->dev = dev;
    80003692:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80003696:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    8000369a:	4785                	li	a5,1
    8000369c:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    800036a0:	04092023          	sw	zero,64(s2)
  release(&icache.lock);
    800036a4:	0001d517          	auipc	a0,0x1d
    800036a8:	9bc50513          	addi	a0,a0,-1604 # 80020060 <icache>
    800036ac:	ffffd097          	auipc	ra,0xffffd
    800036b0:	618080e7          	jalr	1560(ra) # 80000cc4 <release>
}
    800036b4:	854a                	mv	a0,s2
    800036b6:	70a2                	ld	ra,40(sp)
    800036b8:	7402                	ld	s0,32(sp)
    800036ba:	64e2                	ld	s1,24(sp)
    800036bc:	6942                	ld	s2,16(sp)
    800036be:	69a2                	ld	s3,8(sp)
    800036c0:	6a02                	ld	s4,0(sp)
    800036c2:	6145                	addi	sp,sp,48
    800036c4:	8082                	ret
    panic("iget: no inodes");
    800036c6:	00005517          	auipc	a0,0x5
    800036ca:	f1a50513          	addi	a0,a0,-230 # 800085e0 <syscalls+0x130>
    800036ce:	ffffd097          	auipc	ra,0xffffd
    800036d2:	e7a080e7          	jalr	-390(ra) # 80000548 <panic>

00000000800036d6 <fsinit>:
fsinit(int dev) {
    800036d6:	7179                	addi	sp,sp,-48
    800036d8:	f406                	sd	ra,40(sp)
    800036da:	f022                	sd	s0,32(sp)
    800036dc:	ec26                	sd	s1,24(sp)
    800036de:	e84a                	sd	s2,16(sp)
    800036e0:	e44e                	sd	s3,8(sp)
    800036e2:	1800                	addi	s0,sp,48
    800036e4:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    800036e6:	4585                	li	a1,1
    800036e8:	00000097          	auipc	ra,0x0
    800036ec:	a64080e7          	jalr	-1436(ra) # 8000314c <bread>
    800036f0:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    800036f2:	0001d997          	auipc	s3,0x1d
    800036f6:	94e98993          	addi	s3,s3,-1714 # 80020040 <sb>
    800036fa:	02000613          	li	a2,32
    800036fe:	05850593          	addi	a1,a0,88
    80003702:	854e                	mv	a0,s3
    80003704:	ffffd097          	auipc	ra,0xffffd
    80003708:	668080e7          	jalr	1640(ra) # 80000d6c <memmove>
  brelse(bp);
    8000370c:	8526                	mv	a0,s1
    8000370e:	00000097          	auipc	ra,0x0
    80003712:	b6e080e7          	jalr	-1170(ra) # 8000327c <brelse>
  if(sb.magic != FSMAGIC)
    80003716:	0009a703          	lw	a4,0(s3)
    8000371a:	102037b7          	lui	a5,0x10203
    8000371e:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003722:	02f71263          	bne	a4,a5,80003746 <fsinit+0x70>
  initlog(dev, &sb);
    80003726:	0001d597          	auipc	a1,0x1d
    8000372a:	91a58593          	addi	a1,a1,-1766 # 80020040 <sb>
    8000372e:	854a                	mv	a0,s2
    80003730:	00001097          	auipc	ra,0x1
    80003734:	b38080e7          	jalr	-1224(ra) # 80004268 <initlog>
}
    80003738:	70a2                	ld	ra,40(sp)
    8000373a:	7402                	ld	s0,32(sp)
    8000373c:	64e2                	ld	s1,24(sp)
    8000373e:	6942                	ld	s2,16(sp)
    80003740:	69a2                	ld	s3,8(sp)
    80003742:	6145                	addi	sp,sp,48
    80003744:	8082                	ret
    panic("invalid file system");
    80003746:	00005517          	auipc	a0,0x5
    8000374a:	eaa50513          	addi	a0,a0,-342 # 800085f0 <syscalls+0x140>
    8000374e:	ffffd097          	auipc	ra,0xffffd
    80003752:	dfa080e7          	jalr	-518(ra) # 80000548 <panic>

0000000080003756 <iinit>:
{
    80003756:	7179                	addi	sp,sp,-48
    80003758:	f406                	sd	ra,40(sp)
    8000375a:	f022                	sd	s0,32(sp)
    8000375c:	ec26                	sd	s1,24(sp)
    8000375e:	e84a                	sd	s2,16(sp)
    80003760:	e44e                	sd	s3,8(sp)
    80003762:	1800                	addi	s0,sp,48
  initlock(&icache.lock, "icache");
    80003764:	00005597          	auipc	a1,0x5
    80003768:	ea458593          	addi	a1,a1,-348 # 80008608 <syscalls+0x158>
    8000376c:	0001d517          	auipc	a0,0x1d
    80003770:	8f450513          	addi	a0,a0,-1804 # 80020060 <icache>
    80003774:	ffffd097          	auipc	ra,0xffffd
    80003778:	40c080e7          	jalr	1036(ra) # 80000b80 <initlock>
  for(i = 0; i < NINODE; i++) {
    8000377c:	0001d497          	auipc	s1,0x1d
    80003780:	90c48493          	addi	s1,s1,-1780 # 80020088 <icache+0x28>
    80003784:	0001e997          	auipc	s3,0x1e
    80003788:	39498993          	addi	s3,s3,916 # 80021b18 <log+0x10>
    initsleeplock(&icache.inode[i].lock, "inode");
    8000378c:	00005917          	auipc	s2,0x5
    80003790:	e8490913          	addi	s2,s2,-380 # 80008610 <syscalls+0x160>
    80003794:	85ca                	mv	a1,s2
    80003796:	8526                	mv	a0,s1
    80003798:	00001097          	auipc	ra,0x1
    8000379c:	e36080e7          	jalr	-458(ra) # 800045ce <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    800037a0:	08848493          	addi	s1,s1,136
    800037a4:	ff3498e3          	bne	s1,s3,80003794 <iinit+0x3e>
}
    800037a8:	70a2                	ld	ra,40(sp)
    800037aa:	7402                	ld	s0,32(sp)
    800037ac:	64e2                	ld	s1,24(sp)
    800037ae:	6942                	ld	s2,16(sp)
    800037b0:	69a2                	ld	s3,8(sp)
    800037b2:	6145                	addi	sp,sp,48
    800037b4:	8082                	ret

00000000800037b6 <ialloc>:
{
    800037b6:	715d                	addi	sp,sp,-80
    800037b8:	e486                	sd	ra,72(sp)
    800037ba:	e0a2                	sd	s0,64(sp)
    800037bc:	fc26                	sd	s1,56(sp)
    800037be:	f84a                	sd	s2,48(sp)
    800037c0:	f44e                	sd	s3,40(sp)
    800037c2:	f052                	sd	s4,32(sp)
    800037c4:	ec56                	sd	s5,24(sp)
    800037c6:	e85a                	sd	s6,16(sp)
    800037c8:	e45e                	sd	s7,8(sp)
    800037ca:	0880                	addi	s0,sp,80
  for(inum = 1; inum < sb.ninodes; inum++){
    800037cc:	0001d717          	auipc	a4,0x1d
    800037d0:	88072703          	lw	a4,-1920(a4) # 8002004c <sb+0xc>
    800037d4:	4785                	li	a5,1
    800037d6:	04e7fa63          	bgeu	a5,a4,8000382a <ialloc+0x74>
    800037da:	8aaa                	mv	s5,a0
    800037dc:	8bae                	mv	s7,a1
    800037de:	4485                	li	s1,1
    bp = bread(dev, IBLOCK(inum, sb));
    800037e0:	0001da17          	auipc	s4,0x1d
    800037e4:	860a0a13          	addi	s4,s4,-1952 # 80020040 <sb>
    800037e8:	00048b1b          	sext.w	s6,s1
    800037ec:	0044d593          	srli	a1,s1,0x4
    800037f0:	018a2783          	lw	a5,24(s4)
    800037f4:	9dbd                	addw	a1,a1,a5
    800037f6:	8556                	mv	a0,s5
    800037f8:	00000097          	auipc	ra,0x0
    800037fc:	954080e7          	jalr	-1708(ra) # 8000314c <bread>
    80003800:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    80003802:	05850993          	addi	s3,a0,88
    80003806:	00f4f793          	andi	a5,s1,15
    8000380a:	079a                	slli	a5,a5,0x6
    8000380c:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    8000380e:	00099783          	lh	a5,0(s3)
    80003812:	c785                	beqz	a5,8000383a <ialloc+0x84>
    brelse(bp);
    80003814:	00000097          	auipc	ra,0x0
    80003818:	a68080e7          	jalr	-1432(ra) # 8000327c <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    8000381c:	0485                	addi	s1,s1,1
    8000381e:	00ca2703          	lw	a4,12(s4)
    80003822:	0004879b          	sext.w	a5,s1
    80003826:	fce7e1e3          	bltu	a5,a4,800037e8 <ialloc+0x32>
  panic("ialloc: no inodes");
    8000382a:	00005517          	auipc	a0,0x5
    8000382e:	dee50513          	addi	a0,a0,-530 # 80008618 <syscalls+0x168>
    80003832:	ffffd097          	auipc	ra,0xffffd
    80003836:	d16080e7          	jalr	-746(ra) # 80000548 <panic>
      memset(dip, 0, sizeof(*dip));
    8000383a:	04000613          	li	a2,64
    8000383e:	4581                	li	a1,0
    80003840:	854e                	mv	a0,s3
    80003842:	ffffd097          	auipc	ra,0xffffd
    80003846:	4ca080e7          	jalr	1226(ra) # 80000d0c <memset>
      dip->type = type;
    8000384a:	01799023          	sh	s7,0(s3)
      log_write(bp);   // mark it allocated on the disk
    8000384e:	854a                	mv	a0,s2
    80003850:	00001097          	auipc	ra,0x1
    80003854:	c90080e7          	jalr	-880(ra) # 800044e0 <log_write>
      brelse(bp);
    80003858:	854a                	mv	a0,s2
    8000385a:	00000097          	auipc	ra,0x0
    8000385e:	a22080e7          	jalr	-1502(ra) # 8000327c <brelse>
      return iget(dev, inum);
    80003862:	85da                	mv	a1,s6
    80003864:	8556                	mv	a0,s5
    80003866:	00000097          	auipc	ra,0x0
    8000386a:	db4080e7          	jalr	-588(ra) # 8000361a <iget>
}
    8000386e:	60a6                	ld	ra,72(sp)
    80003870:	6406                	ld	s0,64(sp)
    80003872:	74e2                	ld	s1,56(sp)
    80003874:	7942                	ld	s2,48(sp)
    80003876:	79a2                	ld	s3,40(sp)
    80003878:	7a02                	ld	s4,32(sp)
    8000387a:	6ae2                	ld	s5,24(sp)
    8000387c:	6b42                	ld	s6,16(sp)
    8000387e:	6ba2                	ld	s7,8(sp)
    80003880:	6161                	addi	sp,sp,80
    80003882:	8082                	ret

0000000080003884 <iupdate>:
{
    80003884:	1101                	addi	sp,sp,-32
    80003886:	ec06                	sd	ra,24(sp)
    80003888:	e822                	sd	s0,16(sp)
    8000388a:	e426                	sd	s1,8(sp)
    8000388c:	e04a                	sd	s2,0(sp)
    8000388e:	1000                	addi	s0,sp,32
    80003890:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003892:	415c                	lw	a5,4(a0)
    80003894:	0047d79b          	srliw	a5,a5,0x4
    80003898:	0001c597          	auipc	a1,0x1c
    8000389c:	7c05a583          	lw	a1,1984(a1) # 80020058 <sb+0x18>
    800038a0:	9dbd                	addw	a1,a1,a5
    800038a2:	4108                	lw	a0,0(a0)
    800038a4:	00000097          	auipc	ra,0x0
    800038a8:	8a8080e7          	jalr	-1880(ra) # 8000314c <bread>
    800038ac:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    800038ae:	05850793          	addi	a5,a0,88
    800038b2:	40c8                	lw	a0,4(s1)
    800038b4:	893d                	andi	a0,a0,15
    800038b6:	051a                	slli	a0,a0,0x6
    800038b8:	953e                	add	a0,a0,a5
  dip->type = ip->type;
    800038ba:	04449703          	lh	a4,68(s1)
    800038be:	00e51023          	sh	a4,0(a0)
  dip->major = ip->major;
    800038c2:	04649703          	lh	a4,70(s1)
    800038c6:	00e51123          	sh	a4,2(a0)
  dip->minor = ip->minor;
    800038ca:	04849703          	lh	a4,72(s1)
    800038ce:	00e51223          	sh	a4,4(a0)
  dip->nlink = ip->nlink;
    800038d2:	04a49703          	lh	a4,74(s1)
    800038d6:	00e51323          	sh	a4,6(a0)
  dip->size = ip->size;
    800038da:	44f8                	lw	a4,76(s1)
    800038dc:	c518                	sw	a4,8(a0)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800038de:	03400613          	li	a2,52
    800038e2:	05048593          	addi	a1,s1,80
    800038e6:	0531                	addi	a0,a0,12
    800038e8:	ffffd097          	auipc	ra,0xffffd
    800038ec:	484080e7          	jalr	1156(ra) # 80000d6c <memmove>
  log_write(bp);
    800038f0:	854a                	mv	a0,s2
    800038f2:	00001097          	auipc	ra,0x1
    800038f6:	bee080e7          	jalr	-1042(ra) # 800044e0 <log_write>
  brelse(bp);
    800038fa:	854a                	mv	a0,s2
    800038fc:	00000097          	auipc	ra,0x0
    80003900:	980080e7          	jalr	-1664(ra) # 8000327c <brelse>
}
    80003904:	60e2                	ld	ra,24(sp)
    80003906:	6442                	ld	s0,16(sp)
    80003908:	64a2                	ld	s1,8(sp)
    8000390a:	6902                	ld	s2,0(sp)
    8000390c:	6105                	addi	sp,sp,32
    8000390e:	8082                	ret

0000000080003910 <idup>:
{
    80003910:	1101                	addi	sp,sp,-32
    80003912:	ec06                	sd	ra,24(sp)
    80003914:	e822                	sd	s0,16(sp)
    80003916:	e426                	sd	s1,8(sp)
    80003918:	1000                	addi	s0,sp,32
    8000391a:	84aa                	mv	s1,a0
  acquire(&icache.lock);
    8000391c:	0001c517          	auipc	a0,0x1c
    80003920:	74450513          	addi	a0,a0,1860 # 80020060 <icache>
    80003924:	ffffd097          	auipc	ra,0xffffd
    80003928:	2ec080e7          	jalr	748(ra) # 80000c10 <acquire>
  ip->ref++;
    8000392c:	449c                	lw	a5,8(s1)
    8000392e:	2785                	addiw	a5,a5,1
    80003930:	c49c                	sw	a5,8(s1)
  release(&icache.lock);
    80003932:	0001c517          	auipc	a0,0x1c
    80003936:	72e50513          	addi	a0,a0,1838 # 80020060 <icache>
    8000393a:	ffffd097          	auipc	ra,0xffffd
    8000393e:	38a080e7          	jalr	906(ra) # 80000cc4 <release>
}
    80003942:	8526                	mv	a0,s1
    80003944:	60e2                	ld	ra,24(sp)
    80003946:	6442                	ld	s0,16(sp)
    80003948:	64a2                	ld	s1,8(sp)
    8000394a:	6105                	addi	sp,sp,32
    8000394c:	8082                	ret

000000008000394e <ilock>:
{
    8000394e:	1101                	addi	sp,sp,-32
    80003950:	ec06                	sd	ra,24(sp)
    80003952:	e822                	sd	s0,16(sp)
    80003954:	e426                	sd	s1,8(sp)
    80003956:	e04a                	sd	s2,0(sp)
    80003958:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    8000395a:	c115                	beqz	a0,8000397e <ilock+0x30>
    8000395c:	84aa                	mv	s1,a0
    8000395e:	451c                	lw	a5,8(a0)
    80003960:	00f05f63          	blez	a5,8000397e <ilock+0x30>
  acquiresleep(&ip->lock);
    80003964:	0541                	addi	a0,a0,16
    80003966:	00001097          	auipc	ra,0x1
    8000396a:	ca2080e7          	jalr	-862(ra) # 80004608 <acquiresleep>
  if(ip->valid == 0){
    8000396e:	40bc                	lw	a5,64(s1)
    80003970:	cf99                	beqz	a5,8000398e <ilock+0x40>
}
    80003972:	60e2                	ld	ra,24(sp)
    80003974:	6442                	ld	s0,16(sp)
    80003976:	64a2                	ld	s1,8(sp)
    80003978:	6902                	ld	s2,0(sp)
    8000397a:	6105                	addi	sp,sp,32
    8000397c:	8082                	ret
    panic("ilock");
    8000397e:	00005517          	auipc	a0,0x5
    80003982:	cb250513          	addi	a0,a0,-846 # 80008630 <syscalls+0x180>
    80003986:	ffffd097          	auipc	ra,0xffffd
    8000398a:	bc2080e7          	jalr	-1086(ra) # 80000548 <panic>
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000398e:	40dc                	lw	a5,4(s1)
    80003990:	0047d79b          	srliw	a5,a5,0x4
    80003994:	0001c597          	auipc	a1,0x1c
    80003998:	6c45a583          	lw	a1,1732(a1) # 80020058 <sb+0x18>
    8000399c:	9dbd                	addw	a1,a1,a5
    8000399e:	4088                	lw	a0,0(s1)
    800039a0:	fffff097          	auipc	ra,0xfffff
    800039a4:	7ac080e7          	jalr	1964(ra) # 8000314c <bread>
    800039a8:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    800039aa:	05850593          	addi	a1,a0,88
    800039ae:	40dc                	lw	a5,4(s1)
    800039b0:	8bbd                	andi	a5,a5,15
    800039b2:	079a                	slli	a5,a5,0x6
    800039b4:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    800039b6:	00059783          	lh	a5,0(a1)
    800039ba:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    800039be:	00259783          	lh	a5,2(a1)
    800039c2:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    800039c6:	00459783          	lh	a5,4(a1)
    800039ca:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    800039ce:	00659783          	lh	a5,6(a1)
    800039d2:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    800039d6:	459c                	lw	a5,8(a1)
    800039d8:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    800039da:	03400613          	li	a2,52
    800039de:	05b1                	addi	a1,a1,12
    800039e0:	05048513          	addi	a0,s1,80
    800039e4:	ffffd097          	auipc	ra,0xffffd
    800039e8:	388080e7          	jalr	904(ra) # 80000d6c <memmove>
    brelse(bp);
    800039ec:	854a                	mv	a0,s2
    800039ee:	00000097          	auipc	ra,0x0
    800039f2:	88e080e7          	jalr	-1906(ra) # 8000327c <brelse>
    ip->valid = 1;
    800039f6:	4785                	li	a5,1
    800039f8:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    800039fa:	04449783          	lh	a5,68(s1)
    800039fe:	fbb5                	bnez	a5,80003972 <ilock+0x24>
      panic("ilock: no type");
    80003a00:	00005517          	auipc	a0,0x5
    80003a04:	c3850513          	addi	a0,a0,-968 # 80008638 <syscalls+0x188>
    80003a08:	ffffd097          	auipc	ra,0xffffd
    80003a0c:	b40080e7          	jalr	-1216(ra) # 80000548 <panic>

0000000080003a10 <iunlock>:
{
    80003a10:	1101                	addi	sp,sp,-32
    80003a12:	ec06                	sd	ra,24(sp)
    80003a14:	e822                	sd	s0,16(sp)
    80003a16:	e426                	sd	s1,8(sp)
    80003a18:	e04a                	sd	s2,0(sp)
    80003a1a:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80003a1c:	c905                	beqz	a0,80003a4c <iunlock+0x3c>
    80003a1e:	84aa                	mv	s1,a0
    80003a20:	01050913          	addi	s2,a0,16
    80003a24:	854a                	mv	a0,s2
    80003a26:	00001097          	auipc	ra,0x1
    80003a2a:	c7c080e7          	jalr	-900(ra) # 800046a2 <holdingsleep>
    80003a2e:	cd19                	beqz	a0,80003a4c <iunlock+0x3c>
    80003a30:	449c                	lw	a5,8(s1)
    80003a32:	00f05d63          	blez	a5,80003a4c <iunlock+0x3c>
  releasesleep(&ip->lock);
    80003a36:	854a                	mv	a0,s2
    80003a38:	00001097          	auipc	ra,0x1
    80003a3c:	c26080e7          	jalr	-986(ra) # 8000465e <releasesleep>
}
    80003a40:	60e2                	ld	ra,24(sp)
    80003a42:	6442                	ld	s0,16(sp)
    80003a44:	64a2                	ld	s1,8(sp)
    80003a46:	6902                	ld	s2,0(sp)
    80003a48:	6105                	addi	sp,sp,32
    80003a4a:	8082                	ret
    panic("iunlock");
    80003a4c:	00005517          	auipc	a0,0x5
    80003a50:	bfc50513          	addi	a0,a0,-1028 # 80008648 <syscalls+0x198>
    80003a54:	ffffd097          	auipc	ra,0xffffd
    80003a58:	af4080e7          	jalr	-1292(ra) # 80000548 <panic>

0000000080003a5c <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003a5c:	7179                	addi	sp,sp,-48
    80003a5e:	f406                	sd	ra,40(sp)
    80003a60:	f022                	sd	s0,32(sp)
    80003a62:	ec26                	sd	s1,24(sp)
    80003a64:	e84a                	sd	s2,16(sp)
    80003a66:	e44e                	sd	s3,8(sp)
    80003a68:	e052                	sd	s4,0(sp)
    80003a6a:	1800                	addi	s0,sp,48
    80003a6c:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80003a6e:	05050493          	addi	s1,a0,80
    80003a72:	08050913          	addi	s2,a0,128
    80003a76:	a021                	j	80003a7e <itrunc+0x22>
    80003a78:	0491                	addi	s1,s1,4
    80003a7a:	01248d63          	beq	s1,s2,80003a94 <itrunc+0x38>
    if(ip->addrs[i]){
    80003a7e:	408c                	lw	a1,0(s1)
    80003a80:	dde5                	beqz	a1,80003a78 <itrunc+0x1c>
      bfree(ip->dev, ip->addrs[i]);
    80003a82:	0009a503          	lw	a0,0(s3)
    80003a86:	00000097          	auipc	ra,0x0
    80003a8a:	90c080e7          	jalr	-1780(ra) # 80003392 <bfree>
      ip->addrs[i] = 0;
    80003a8e:	0004a023          	sw	zero,0(s1)
    80003a92:	b7dd                	j	80003a78 <itrunc+0x1c>
    }
  }

  if(ip->addrs[NDIRECT]){
    80003a94:	0809a583          	lw	a1,128(s3)
    80003a98:	e185                	bnez	a1,80003ab8 <itrunc+0x5c>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003a9a:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003a9e:	854e                	mv	a0,s3
    80003aa0:	00000097          	auipc	ra,0x0
    80003aa4:	de4080e7          	jalr	-540(ra) # 80003884 <iupdate>
}
    80003aa8:	70a2                	ld	ra,40(sp)
    80003aaa:	7402                	ld	s0,32(sp)
    80003aac:	64e2                	ld	s1,24(sp)
    80003aae:	6942                	ld	s2,16(sp)
    80003ab0:	69a2                	ld	s3,8(sp)
    80003ab2:	6a02                	ld	s4,0(sp)
    80003ab4:	6145                	addi	sp,sp,48
    80003ab6:	8082                	ret
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003ab8:	0009a503          	lw	a0,0(s3)
    80003abc:	fffff097          	auipc	ra,0xfffff
    80003ac0:	690080e7          	jalr	1680(ra) # 8000314c <bread>
    80003ac4:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80003ac6:	05850493          	addi	s1,a0,88
    80003aca:	45850913          	addi	s2,a0,1112
    80003ace:	a811                	j	80003ae2 <itrunc+0x86>
        bfree(ip->dev, a[j]);
    80003ad0:	0009a503          	lw	a0,0(s3)
    80003ad4:	00000097          	auipc	ra,0x0
    80003ad8:	8be080e7          	jalr	-1858(ra) # 80003392 <bfree>
    for(j = 0; j < NINDIRECT; j++){
    80003adc:	0491                	addi	s1,s1,4
    80003ade:	01248563          	beq	s1,s2,80003ae8 <itrunc+0x8c>
      if(a[j])
    80003ae2:	408c                	lw	a1,0(s1)
    80003ae4:	dde5                	beqz	a1,80003adc <itrunc+0x80>
    80003ae6:	b7ed                	j	80003ad0 <itrunc+0x74>
    brelse(bp);
    80003ae8:	8552                	mv	a0,s4
    80003aea:	fffff097          	auipc	ra,0xfffff
    80003aee:	792080e7          	jalr	1938(ra) # 8000327c <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003af2:	0809a583          	lw	a1,128(s3)
    80003af6:	0009a503          	lw	a0,0(s3)
    80003afa:	00000097          	auipc	ra,0x0
    80003afe:	898080e7          	jalr	-1896(ra) # 80003392 <bfree>
    ip->addrs[NDIRECT] = 0;
    80003b02:	0809a023          	sw	zero,128(s3)
    80003b06:	bf51                	j	80003a9a <itrunc+0x3e>

0000000080003b08 <iput>:
{
    80003b08:	1101                	addi	sp,sp,-32
    80003b0a:	ec06                	sd	ra,24(sp)
    80003b0c:	e822                	sd	s0,16(sp)
    80003b0e:	e426                	sd	s1,8(sp)
    80003b10:	e04a                	sd	s2,0(sp)
    80003b12:	1000                	addi	s0,sp,32
    80003b14:	84aa                	mv	s1,a0
  acquire(&icache.lock);
    80003b16:	0001c517          	auipc	a0,0x1c
    80003b1a:	54a50513          	addi	a0,a0,1354 # 80020060 <icache>
    80003b1e:	ffffd097          	auipc	ra,0xffffd
    80003b22:	0f2080e7          	jalr	242(ra) # 80000c10 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003b26:	4498                	lw	a4,8(s1)
    80003b28:	4785                	li	a5,1
    80003b2a:	02f70363          	beq	a4,a5,80003b50 <iput+0x48>
  ip->ref--;
    80003b2e:	449c                	lw	a5,8(s1)
    80003b30:	37fd                	addiw	a5,a5,-1
    80003b32:	c49c                	sw	a5,8(s1)
  release(&icache.lock);
    80003b34:	0001c517          	auipc	a0,0x1c
    80003b38:	52c50513          	addi	a0,a0,1324 # 80020060 <icache>
    80003b3c:	ffffd097          	auipc	ra,0xffffd
    80003b40:	188080e7          	jalr	392(ra) # 80000cc4 <release>
}
    80003b44:	60e2                	ld	ra,24(sp)
    80003b46:	6442                	ld	s0,16(sp)
    80003b48:	64a2                	ld	s1,8(sp)
    80003b4a:	6902                	ld	s2,0(sp)
    80003b4c:	6105                	addi	sp,sp,32
    80003b4e:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003b50:	40bc                	lw	a5,64(s1)
    80003b52:	dff1                	beqz	a5,80003b2e <iput+0x26>
    80003b54:	04a49783          	lh	a5,74(s1)
    80003b58:	fbf9                	bnez	a5,80003b2e <iput+0x26>
    acquiresleep(&ip->lock);
    80003b5a:	01048913          	addi	s2,s1,16
    80003b5e:	854a                	mv	a0,s2
    80003b60:	00001097          	auipc	ra,0x1
    80003b64:	aa8080e7          	jalr	-1368(ra) # 80004608 <acquiresleep>
    release(&icache.lock);
    80003b68:	0001c517          	auipc	a0,0x1c
    80003b6c:	4f850513          	addi	a0,a0,1272 # 80020060 <icache>
    80003b70:	ffffd097          	auipc	ra,0xffffd
    80003b74:	154080e7          	jalr	340(ra) # 80000cc4 <release>
    itrunc(ip);
    80003b78:	8526                	mv	a0,s1
    80003b7a:	00000097          	auipc	ra,0x0
    80003b7e:	ee2080e7          	jalr	-286(ra) # 80003a5c <itrunc>
    ip->type = 0;
    80003b82:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    80003b86:	8526                	mv	a0,s1
    80003b88:	00000097          	auipc	ra,0x0
    80003b8c:	cfc080e7          	jalr	-772(ra) # 80003884 <iupdate>
    ip->valid = 0;
    80003b90:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80003b94:	854a                	mv	a0,s2
    80003b96:	00001097          	auipc	ra,0x1
    80003b9a:	ac8080e7          	jalr	-1336(ra) # 8000465e <releasesleep>
    acquire(&icache.lock);
    80003b9e:	0001c517          	auipc	a0,0x1c
    80003ba2:	4c250513          	addi	a0,a0,1218 # 80020060 <icache>
    80003ba6:	ffffd097          	auipc	ra,0xffffd
    80003baa:	06a080e7          	jalr	106(ra) # 80000c10 <acquire>
    80003bae:	b741                	j	80003b2e <iput+0x26>

0000000080003bb0 <iunlockput>:
{
    80003bb0:	1101                	addi	sp,sp,-32
    80003bb2:	ec06                	sd	ra,24(sp)
    80003bb4:	e822                	sd	s0,16(sp)
    80003bb6:	e426                	sd	s1,8(sp)
    80003bb8:	1000                	addi	s0,sp,32
    80003bba:	84aa                	mv	s1,a0
  iunlock(ip);
    80003bbc:	00000097          	auipc	ra,0x0
    80003bc0:	e54080e7          	jalr	-428(ra) # 80003a10 <iunlock>
  iput(ip);
    80003bc4:	8526                	mv	a0,s1
    80003bc6:	00000097          	auipc	ra,0x0
    80003bca:	f42080e7          	jalr	-190(ra) # 80003b08 <iput>
}
    80003bce:	60e2                	ld	ra,24(sp)
    80003bd0:	6442                	ld	s0,16(sp)
    80003bd2:	64a2                	ld	s1,8(sp)
    80003bd4:	6105                	addi	sp,sp,32
    80003bd6:	8082                	ret

0000000080003bd8 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003bd8:	1141                	addi	sp,sp,-16
    80003bda:	e422                	sd	s0,8(sp)
    80003bdc:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003bde:	411c                	lw	a5,0(a0)
    80003be0:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003be2:	415c                	lw	a5,4(a0)
    80003be4:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003be6:	04451783          	lh	a5,68(a0)
    80003bea:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003bee:	04a51783          	lh	a5,74(a0)
    80003bf2:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003bf6:	04c56783          	lwu	a5,76(a0)
    80003bfa:	e99c                	sd	a5,16(a1)
}
    80003bfc:	6422                	ld	s0,8(sp)
    80003bfe:	0141                	addi	sp,sp,16
    80003c00:	8082                	ret

0000000080003c02 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003c02:	457c                	lw	a5,76(a0)
    80003c04:	0ed7e863          	bltu	a5,a3,80003cf4 <readi+0xf2>
{
    80003c08:	7159                	addi	sp,sp,-112
    80003c0a:	f486                	sd	ra,104(sp)
    80003c0c:	f0a2                	sd	s0,96(sp)
    80003c0e:	eca6                	sd	s1,88(sp)
    80003c10:	e8ca                	sd	s2,80(sp)
    80003c12:	e4ce                	sd	s3,72(sp)
    80003c14:	e0d2                	sd	s4,64(sp)
    80003c16:	fc56                	sd	s5,56(sp)
    80003c18:	f85a                	sd	s6,48(sp)
    80003c1a:	f45e                	sd	s7,40(sp)
    80003c1c:	f062                	sd	s8,32(sp)
    80003c1e:	ec66                	sd	s9,24(sp)
    80003c20:	e86a                	sd	s10,16(sp)
    80003c22:	e46e                	sd	s11,8(sp)
    80003c24:	1880                	addi	s0,sp,112
    80003c26:	8baa                	mv	s7,a0
    80003c28:	8c2e                	mv	s8,a1
    80003c2a:	8ab2                	mv	s5,a2
    80003c2c:	84b6                	mv	s1,a3
    80003c2e:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003c30:	9f35                	addw	a4,a4,a3
    return 0;
    80003c32:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80003c34:	08d76f63          	bltu	a4,a3,80003cd2 <readi+0xd0>
  if(off + n > ip->size)
    80003c38:	00e7f463          	bgeu	a5,a4,80003c40 <readi+0x3e>
    n = ip->size - off;
    80003c3c:	40d78b3b          	subw	s6,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003c40:	0a0b0863          	beqz	s6,80003cf0 <readi+0xee>
    80003c44:	4981                	li	s3,0
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    m = min(n - tot, BSIZE - off%BSIZE);
    80003c46:	40000d13          	li	s10,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003c4a:	5cfd                	li	s9,-1
    80003c4c:	a82d                	j	80003c86 <readi+0x84>
    80003c4e:	020a1d93          	slli	s11,s4,0x20
    80003c52:	020ddd93          	srli	s11,s11,0x20
    80003c56:	05890613          	addi	a2,s2,88
    80003c5a:	86ee                	mv	a3,s11
    80003c5c:	963a                	add	a2,a2,a4
    80003c5e:	85d6                	mv	a1,s5
    80003c60:	8562                	mv	a0,s8
    80003c62:	ffffe097          	auipc	ra,0xffffe
    80003c66:	658080e7          	jalr	1624(ra) # 800022ba <either_copyout>
    80003c6a:	05950d63          	beq	a0,s9,80003cc4 <readi+0xc2>
      brelse(bp);
      break;
    }
    brelse(bp);
    80003c6e:	854a                	mv	a0,s2
    80003c70:	fffff097          	auipc	ra,0xfffff
    80003c74:	60c080e7          	jalr	1548(ra) # 8000327c <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003c78:	013a09bb          	addw	s3,s4,s3
    80003c7c:	009a04bb          	addw	s1,s4,s1
    80003c80:	9aee                	add	s5,s5,s11
    80003c82:	0569f663          	bgeu	s3,s6,80003cce <readi+0xcc>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    80003c86:	000ba903          	lw	s2,0(s7)
    80003c8a:	00a4d59b          	srliw	a1,s1,0xa
    80003c8e:	855e                	mv	a0,s7
    80003c90:	00000097          	auipc	ra,0x0
    80003c94:	8b0080e7          	jalr	-1872(ra) # 80003540 <bmap>
    80003c98:	0005059b          	sext.w	a1,a0
    80003c9c:	854a                	mv	a0,s2
    80003c9e:	fffff097          	auipc	ra,0xfffff
    80003ca2:	4ae080e7          	jalr	1198(ra) # 8000314c <bread>
    80003ca6:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003ca8:	3ff4f713          	andi	a4,s1,1023
    80003cac:	40ed07bb          	subw	a5,s10,a4
    80003cb0:	413b06bb          	subw	a3,s6,s3
    80003cb4:	8a3e                	mv	s4,a5
    80003cb6:	2781                	sext.w	a5,a5
    80003cb8:	0006861b          	sext.w	a2,a3
    80003cbc:	f8f679e3          	bgeu	a2,a5,80003c4e <readi+0x4c>
    80003cc0:	8a36                	mv	s4,a3
    80003cc2:	b771                	j	80003c4e <readi+0x4c>
      brelse(bp);
    80003cc4:	854a                	mv	a0,s2
    80003cc6:	fffff097          	auipc	ra,0xfffff
    80003cca:	5b6080e7          	jalr	1462(ra) # 8000327c <brelse>
  }
  return tot;
    80003cce:	0009851b          	sext.w	a0,s3
}
    80003cd2:	70a6                	ld	ra,104(sp)
    80003cd4:	7406                	ld	s0,96(sp)
    80003cd6:	64e6                	ld	s1,88(sp)
    80003cd8:	6946                	ld	s2,80(sp)
    80003cda:	69a6                	ld	s3,72(sp)
    80003cdc:	6a06                	ld	s4,64(sp)
    80003cde:	7ae2                	ld	s5,56(sp)
    80003ce0:	7b42                	ld	s6,48(sp)
    80003ce2:	7ba2                	ld	s7,40(sp)
    80003ce4:	7c02                	ld	s8,32(sp)
    80003ce6:	6ce2                	ld	s9,24(sp)
    80003ce8:	6d42                	ld	s10,16(sp)
    80003cea:	6da2                	ld	s11,8(sp)
    80003cec:	6165                	addi	sp,sp,112
    80003cee:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003cf0:	89da                	mv	s3,s6
    80003cf2:	bff1                	j	80003cce <readi+0xcc>
    return 0;
    80003cf4:	4501                	li	a0,0
}
    80003cf6:	8082                	ret

0000000080003cf8 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003cf8:	457c                	lw	a5,76(a0)
    80003cfa:	10d7e663          	bltu	a5,a3,80003e06 <writei+0x10e>
{
    80003cfe:	7159                	addi	sp,sp,-112
    80003d00:	f486                	sd	ra,104(sp)
    80003d02:	f0a2                	sd	s0,96(sp)
    80003d04:	eca6                	sd	s1,88(sp)
    80003d06:	e8ca                	sd	s2,80(sp)
    80003d08:	e4ce                	sd	s3,72(sp)
    80003d0a:	e0d2                	sd	s4,64(sp)
    80003d0c:	fc56                	sd	s5,56(sp)
    80003d0e:	f85a                	sd	s6,48(sp)
    80003d10:	f45e                	sd	s7,40(sp)
    80003d12:	f062                	sd	s8,32(sp)
    80003d14:	ec66                	sd	s9,24(sp)
    80003d16:	e86a                	sd	s10,16(sp)
    80003d18:	e46e                	sd	s11,8(sp)
    80003d1a:	1880                	addi	s0,sp,112
    80003d1c:	8baa                	mv	s7,a0
    80003d1e:	8c2e                	mv	s8,a1
    80003d20:	8ab2                	mv	s5,a2
    80003d22:	8936                	mv	s2,a3
    80003d24:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003d26:	00e687bb          	addw	a5,a3,a4
    80003d2a:	0ed7e063          	bltu	a5,a3,80003e0a <writei+0x112>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80003d2e:	00043737          	lui	a4,0x43
    80003d32:	0cf76e63          	bltu	a4,a5,80003e0e <writei+0x116>
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003d36:	0a0b0763          	beqz	s6,80003de4 <writei+0xec>
    80003d3a:	4a01                	li	s4,0
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    m = min(n - tot, BSIZE - off%BSIZE);
    80003d3c:	40000d13          	li	s10,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003d40:	5cfd                	li	s9,-1
    80003d42:	a091                	j	80003d86 <writei+0x8e>
    80003d44:	02099d93          	slli	s11,s3,0x20
    80003d48:	020ddd93          	srli	s11,s11,0x20
    80003d4c:	05848513          	addi	a0,s1,88
    80003d50:	86ee                	mv	a3,s11
    80003d52:	8656                	mv	a2,s5
    80003d54:	85e2                	mv	a1,s8
    80003d56:	953a                	add	a0,a0,a4
    80003d58:	ffffe097          	auipc	ra,0xffffe
    80003d5c:	5b8080e7          	jalr	1464(ra) # 80002310 <either_copyin>
    80003d60:	07950263          	beq	a0,s9,80003dc4 <writei+0xcc>
      brelse(bp);
      break;
    }
    log_write(bp);
    80003d64:	8526                	mv	a0,s1
    80003d66:	00000097          	auipc	ra,0x0
    80003d6a:	77a080e7          	jalr	1914(ra) # 800044e0 <log_write>
    brelse(bp);
    80003d6e:	8526                	mv	a0,s1
    80003d70:	fffff097          	auipc	ra,0xfffff
    80003d74:	50c080e7          	jalr	1292(ra) # 8000327c <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003d78:	01498a3b          	addw	s4,s3,s4
    80003d7c:	0129893b          	addw	s2,s3,s2
    80003d80:	9aee                	add	s5,s5,s11
    80003d82:	056a7663          	bgeu	s4,s6,80003dce <writei+0xd6>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    80003d86:	000ba483          	lw	s1,0(s7)
    80003d8a:	00a9559b          	srliw	a1,s2,0xa
    80003d8e:	855e                	mv	a0,s7
    80003d90:	fffff097          	auipc	ra,0xfffff
    80003d94:	7b0080e7          	jalr	1968(ra) # 80003540 <bmap>
    80003d98:	0005059b          	sext.w	a1,a0
    80003d9c:	8526                	mv	a0,s1
    80003d9e:	fffff097          	auipc	ra,0xfffff
    80003da2:	3ae080e7          	jalr	942(ra) # 8000314c <bread>
    80003da6:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003da8:	3ff97713          	andi	a4,s2,1023
    80003dac:	40ed07bb          	subw	a5,s10,a4
    80003db0:	414b06bb          	subw	a3,s6,s4
    80003db4:	89be                	mv	s3,a5
    80003db6:	2781                	sext.w	a5,a5
    80003db8:	0006861b          	sext.w	a2,a3
    80003dbc:	f8f674e3          	bgeu	a2,a5,80003d44 <writei+0x4c>
    80003dc0:	89b6                	mv	s3,a3
    80003dc2:	b749                	j	80003d44 <writei+0x4c>
      brelse(bp);
    80003dc4:	8526                	mv	a0,s1
    80003dc6:	fffff097          	auipc	ra,0xfffff
    80003dca:	4b6080e7          	jalr	1206(ra) # 8000327c <brelse>
  }

  if(n > 0){
    if(off > ip->size)
    80003dce:	04cba783          	lw	a5,76(s7)
    80003dd2:	0127f463          	bgeu	a5,s2,80003dda <writei+0xe2>
      ip->size = off;
    80003dd6:	052ba623          	sw	s2,76(s7)
    // write the i-node back to disk even if the size didn't change
    // because the loop above might have called bmap() and added a new
    // block to ip->addrs[].
    iupdate(ip);
    80003dda:	855e                	mv	a0,s7
    80003ddc:	00000097          	auipc	ra,0x0
    80003de0:	aa8080e7          	jalr	-1368(ra) # 80003884 <iupdate>
  }

  return n;
    80003de4:	000b051b          	sext.w	a0,s6
}
    80003de8:	70a6                	ld	ra,104(sp)
    80003dea:	7406                	ld	s0,96(sp)
    80003dec:	64e6                	ld	s1,88(sp)
    80003dee:	6946                	ld	s2,80(sp)
    80003df0:	69a6                	ld	s3,72(sp)
    80003df2:	6a06                	ld	s4,64(sp)
    80003df4:	7ae2                	ld	s5,56(sp)
    80003df6:	7b42                	ld	s6,48(sp)
    80003df8:	7ba2                	ld	s7,40(sp)
    80003dfa:	7c02                	ld	s8,32(sp)
    80003dfc:	6ce2                	ld	s9,24(sp)
    80003dfe:	6d42                	ld	s10,16(sp)
    80003e00:	6da2                	ld	s11,8(sp)
    80003e02:	6165                	addi	sp,sp,112
    80003e04:	8082                	ret
    return -1;
    80003e06:	557d                	li	a0,-1
}
    80003e08:	8082                	ret
    return -1;
    80003e0a:	557d                	li	a0,-1
    80003e0c:	bff1                	j	80003de8 <writei+0xf0>
    return -1;
    80003e0e:	557d                	li	a0,-1
    80003e10:	bfe1                	j	80003de8 <writei+0xf0>

0000000080003e12 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003e12:	1141                	addi	sp,sp,-16
    80003e14:	e406                	sd	ra,8(sp)
    80003e16:	e022                	sd	s0,0(sp)
    80003e18:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003e1a:	4639                	li	a2,14
    80003e1c:	ffffd097          	auipc	ra,0xffffd
    80003e20:	fcc080e7          	jalr	-52(ra) # 80000de8 <strncmp>
}
    80003e24:	60a2                	ld	ra,8(sp)
    80003e26:	6402                	ld	s0,0(sp)
    80003e28:	0141                	addi	sp,sp,16
    80003e2a:	8082                	ret

0000000080003e2c <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003e2c:	7139                	addi	sp,sp,-64
    80003e2e:	fc06                	sd	ra,56(sp)
    80003e30:	f822                	sd	s0,48(sp)
    80003e32:	f426                	sd	s1,40(sp)
    80003e34:	f04a                	sd	s2,32(sp)
    80003e36:	ec4e                	sd	s3,24(sp)
    80003e38:	e852                	sd	s4,16(sp)
    80003e3a:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80003e3c:	04451703          	lh	a4,68(a0)
    80003e40:	4785                	li	a5,1
    80003e42:	00f71a63          	bne	a4,a5,80003e56 <dirlookup+0x2a>
    80003e46:	892a                	mv	s2,a0
    80003e48:	89ae                	mv	s3,a1
    80003e4a:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    80003e4c:	457c                	lw	a5,76(a0)
    80003e4e:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003e50:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003e52:	e79d                	bnez	a5,80003e80 <dirlookup+0x54>
    80003e54:	a8a5                	j	80003ecc <dirlookup+0xa0>
    panic("dirlookup not DIR");
    80003e56:	00004517          	auipc	a0,0x4
    80003e5a:	7fa50513          	addi	a0,a0,2042 # 80008650 <syscalls+0x1a0>
    80003e5e:	ffffc097          	auipc	ra,0xffffc
    80003e62:	6ea080e7          	jalr	1770(ra) # 80000548 <panic>
      panic("dirlookup read");
    80003e66:	00005517          	auipc	a0,0x5
    80003e6a:	80250513          	addi	a0,a0,-2046 # 80008668 <syscalls+0x1b8>
    80003e6e:	ffffc097          	auipc	ra,0xffffc
    80003e72:	6da080e7          	jalr	1754(ra) # 80000548 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003e76:	24c1                	addiw	s1,s1,16
    80003e78:	04c92783          	lw	a5,76(s2)
    80003e7c:	04f4f763          	bgeu	s1,a5,80003eca <dirlookup+0x9e>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003e80:	4741                	li	a4,16
    80003e82:	86a6                	mv	a3,s1
    80003e84:	fc040613          	addi	a2,s0,-64
    80003e88:	4581                	li	a1,0
    80003e8a:	854a                	mv	a0,s2
    80003e8c:	00000097          	auipc	ra,0x0
    80003e90:	d76080e7          	jalr	-650(ra) # 80003c02 <readi>
    80003e94:	47c1                	li	a5,16
    80003e96:	fcf518e3          	bne	a0,a5,80003e66 <dirlookup+0x3a>
    if(de.inum == 0)
    80003e9a:	fc045783          	lhu	a5,-64(s0)
    80003e9e:	dfe1                	beqz	a5,80003e76 <dirlookup+0x4a>
    if(namecmp(name, de.name) == 0){
    80003ea0:	fc240593          	addi	a1,s0,-62
    80003ea4:	854e                	mv	a0,s3
    80003ea6:	00000097          	auipc	ra,0x0
    80003eaa:	f6c080e7          	jalr	-148(ra) # 80003e12 <namecmp>
    80003eae:	f561                	bnez	a0,80003e76 <dirlookup+0x4a>
      if(poff)
    80003eb0:	000a0463          	beqz	s4,80003eb8 <dirlookup+0x8c>
        *poff = off;
    80003eb4:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    80003eb8:	fc045583          	lhu	a1,-64(s0)
    80003ebc:	00092503          	lw	a0,0(s2)
    80003ec0:	fffff097          	auipc	ra,0xfffff
    80003ec4:	75a080e7          	jalr	1882(ra) # 8000361a <iget>
    80003ec8:	a011                	j	80003ecc <dirlookup+0xa0>
  return 0;
    80003eca:	4501                	li	a0,0
}
    80003ecc:	70e2                	ld	ra,56(sp)
    80003ece:	7442                	ld	s0,48(sp)
    80003ed0:	74a2                	ld	s1,40(sp)
    80003ed2:	7902                	ld	s2,32(sp)
    80003ed4:	69e2                	ld	s3,24(sp)
    80003ed6:	6a42                	ld	s4,16(sp)
    80003ed8:	6121                	addi	sp,sp,64
    80003eda:	8082                	ret

0000000080003edc <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80003edc:	711d                	addi	sp,sp,-96
    80003ede:	ec86                	sd	ra,88(sp)
    80003ee0:	e8a2                	sd	s0,80(sp)
    80003ee2:	e4a6                	sd	s1,72(sp)
    80003ee4:	e0ca                	sd	s2,64(sp)
    80003ee6:	fc4e                	sd	s3,56(sp)
    80003ee8:	f852                	sd	s4,48(sp)
    80003eea:	f456                	sd	s5,40(sp)
    80003eec:	f05a                	sd	s6,32(sp)
    80003eee:	ec5e                	sd	s7,24(sp)
    80003ef0:	e862                	sd	s8,16(sp)
    80003ef2:	e466                	sd	s9,8(sp)
    80003ef4:	1080                	addi	s0,sp,96
    80003ef6:	84aa                	mv	s1,a0
    80003ef8:	8b2e                	mv	s6,a1
    80003efa:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003efc:	00054703          	lbu	a4,0(a0)
    80003f00:	02f00793          	li	a5,47
    80003f04:	02f70363          	beq	a4,a5,80003f2a <namex+0x4e>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003f08:	ffffe097          	auipc	ra,0xffffe
    80003f0c:	c92080e7          	jalr	-878(ra) # 80001b9a <myproc>
    80003f10:	15853503          	ld	a0,344(a0)
    80003f14:	00000097          	auipc	ra,0x0
    80003f18:	9fc080e7          	jalr	-1540(ra) # 80003910 <idup>
    80003f1c:	89aa                	mv	s3,a0
  while(*path == '/')
    80003f1e:	02f00913          	li	s2,47
  len = path - s;
    80003f22:	4b81                	li	s7,0
  if(len >= DIRSIZ)
    80003f24:	4cb5                	li	s9,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003f26:	4c05                	li	s8,1
    80003f28:	a865                	j	80003fe0 <namex+0x104>
    ip = iget(ROOTDEV, ROOTINO);
    80003f2a:	4585                	li	a1,1
    80003f2c:	4505                	li	a0,1
    80003f2e:	fffff097          	auipc	ra,0xfffff
    80003f32:	6ec080e7          	jalr	1772(ra) # 8000361a <iget>
    80003f36:	89aa                	mv	s3,a0
    80003f38:	b7dd                	j	80003f1e <namex+0x42>
      iunlockput(ip);
    80003f3a:	854e                	mv	a0,s3
    80003f3c:	00000097          	auipc	ra,0x0
    80003f40:	c74080e7          	jalr	-908(ra) # 80003bb0 <iunlockput>
      return 0;
    80003f44:	4981                	li	s3,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003f46:	854e                	mv	a0,s3
    80003f48:	60e6                	ld	ra,88(sp)
    80003f4a:	6446                	ld	s0,80(sp)
    80003f4c:	64a6                	ld	s1,72(sp)
    80003f4e:	6906                	ld	s2,64(sp)
    80003f50:	79e2                	ld	s3,56(sp)
    80003f52:	7a42                	ld	s4,48(sp)
    80003f54:	7aa2                	ld	s5,40(sp)
    80003f56:	7b02                	ld	s6,32(sp)
    80003f58:	6be2                	ld	s7,24(sp)
    80003f5a:	6c42                	ld	s8,16(sp)
    80003f5c:	6ca2                	ld	s9,8(sp)
    80003f5e:	6125                	addi	sp,sp,96
    80003f60:	8082                	ret
      iunlock(ip);
    80003f62:	854e                	mv	a0,s3
    80003f64:	00000097          	auipc	ra,0x0
    80003f68:	aac080e7          	jalr	-1364(ra) # 80003a10 <iunlock>
      return ip;
    80003f6c:	bfe9                	j	80003f46 <namex+0x6a>
      iunlockput(ip);
    80003f6e:	854e                	mv	a0,s3
    80003f70:	00000097          	auipc	ra,0x0
    80003f74:	c40080e7          	jalr	-960(ra) # 80003bb0 <iunlockput>
      return 0;
    80003f78:	89d2                	mv	s3,s4
    80003f7a:	b7f1                	j	80003f46 <namex+0x6a>
  len = path - s;
    80003f7c:	40b48633          	sub	a2,s1,a1
    80003f80:	00060a1b          	sext.w	s4,a2
  if(len >= DIRSIZ)
    80003f84:	094cd463          	bge	s9,s4,8000400c <namex+0x130>
    memmove(name, s, DIRSIZ);
    80003f88:	4639                	li	a2,14
    80003f8a:	8556                	mv	a0,s5
    80003f8c:	ffffd097          	auipc	ra,0xffffd
    80003f90:	de0080e7          	jalr	-544(ra) # 80000d6c <memmove>
  while(*path == '/')
    80003f94:	0004c783          	lbu	a5,0(s1)
    80003f98:	01279763          	bne	a5,s2,80003fa6 <namex+0xca>
    path++;
    80003f9c:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003f9e:	0004c783          	lbu	a5,0(s1)
    80003fa2:	ff278de3          	beq	a5,s2,80003f9c <namex+0xc0>
    ilock(ip);
    80003fa6:	854e                	mv	a0,s3
    80003fa8:	00000097          	auipc	ra,0x0
    80003fac:	9a6080e7          	jalr	-1626(ra) # 8000394e <ilock>
    if(ip->type != T_DIR){
    80003fb0:	04499783          	lh	a5,68(s3)
    80003fb4:	f98793e3          	bne	a5,s8,80003f3a <namex+0x5e>
    if(nameiparent && *path == '\0'){
    80003fb8:	000b0563          	beqz	s6,80003fc2 <namex+0xe6>
    80003fbc:	0004c783          	lbu	a5,0(s1)
    80003fc0:	d3cd                	beqz	a5,80003f62 <namex+0x86>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003fc2:	865e                	mv	a2,s7
    80003fc4:	85d6                	mv	a1,s5
    80003fc6:	854e                	mv	a0,s3
    80003fc8:	00000097          	auipc	ra,0x0
    80003fcc:	e64080e7          	jalr	-412(ra) # 80003e2c <dirlookup>
    80003fd0:	8a2a                	mv	s4,a0
    80003fd2:	dd51                	beqz	a0,80003f6e <namex+0x92>
    iunlockput(ip);
    80003fd4:	854e                	mv	a0,s3
    80003fd6:	00000097          	auipc	ra,0x0
    80003fda:	bda080e7          	jalr	-1062(ra) # 80003bb0 <iunlockput>
    ip = next;
    80003fde:	89d2                	mv	s3,s4
  while(*path == '/')
    80003fe0:	0004c783          	lbu	a5,0(s1)
    80003fe4:	05279763          	bne	a5,s2,80004032 <namex+0x156>
    path++;
    80003fe8:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003fea:	0004c783          	lbu	a5,0(s1)
    80003fee:	ff278de3          	beq	a5,s2,80003fe8 <namex+0x10c>
  if(*path == 0)
    80003ff2:	c79d                	beqz	a5,80004020 <namex+0x144>
    path++;
    80003ff4:	85a6                	mv	a1,s1
  len = path - s;
    80003ff6:	8a5e                	mv	s4,s7
    80003ff8:	865e                	mv	a2,s7
  while(*path != '/' && *path != 0)
    80003ffa:	01278963          	beq	a5,s2,8000400c <namex+0x130>
    80003ffe:	dfbd                	beqz	a5,80003f7c <namex+0xa0>
    path++;
    80004000:	0485                	addi	s1,s1,1
  while(*path != '/' && *path != 0)
    80004002:	0004c783          	lbu	a5,0(s1)
    80004006:	ff279ce3          	bne	a5,s2,80003ffe <namex+0x122>
    8000400a:	bf8d                	j	80003f7c <namex+0xa0>
    memmove(name, s, len);
    8000400c:	2601                	sext.w	a2,a2
    8000400e:	8556                	mv	a0,s5
    80004010:	ffffd097          	auipc	ra,0xffffd
    80004014:	d5c080e7          	jalr	-676(ra) # 80000d6c <memmove>
    name[len] = 0;
    80004018:	9a56                	add	s4,s4,s5
    8000401a:	000a0023          	sb	zero,0(s4)
    8000401e:	bf9d                	j	80003f94 <namex+0xb8>
  if(nameiparent){
    80004020:	f20b03e3          	beqz	s6,80003f46 <namex+0x6a>
    iput(ip);
    80004024:	854e                	mv	a0,s3
    80004026:	00000097          	auipc	ra,0x0
    8000402a:	ae2080e7          	jalr	-1310(ra) # 80003b08 <iput>
    return 0;
    8000402e:	4981                	li	s3,0
    80004030:	bf19                	j	80003f46 <namex+0x6a>
  if(*path == 0)
    80004032:	d7fd                	beqz	a5,80004020 <namex+0x144>
  while(*path != '/' && *path != 0)
    80004034:	0004c783          	lbu	a5,0(s1)
    80004038:	85a6                	mv	a1,s1
    8000403a:	b7d1                	j	80003ffe <namex+0x122>

000000008000403c <dirlink>:
{
    8000403c:	7139                	addi	sp,sp,-64
    8000403e:	fc06                	sd	ra,56(sp)
    80004040:	f822                	sd	s0,48(sp)
    80004042:	f426                	sd	s1,40(sp)
    80004044:	f04a                	sd	s2,32(sp)
    80004046:	ec4e                	sd	s3,24(sp)
    80004048:	e852                	sd	s4,16(sp)
    8000404a:	0080                	addi	s0,sp,64
    8000404c:	892a                	mv	s2,a0
    8000404e:	8a2e                	mv	s4,a1
    80004050:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80004052:	4601                	li	a2,0
    80004054:	00000097          	auipc	ra,0x0
    80004058:	dd8080e7          	jalr	-552(ra) # 80003e2c <dirlookup>
    8000405c:	e93d                	bnez	a0,800040d2 <dirlink+0x96>
  for(off = 0; off < dp->size; off += sizeof(de)){
    8000405e:	04c92483          	lw	s1,76(s2)
    80004062:	c49d                	beqz	s1,80004090 <dirlink+0x54>
    80004064:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004066:	4741                	li	a4,16
    80004068:	86a6                	mv	a3,s1
    8000406a:	fc040613          	addi	a2,s0,-64
    8000406e:	4581                	li	a1,0
    80004070:	854a                	mv	a0,s2
    80004072:	00000097          	auipc	ra,0x0
    80004076:	b90080e7          	jalr	-1136(ra) # 80003c02 <readi>
    8000407a:	47c1                	li	a5,16
    8000407c:	06f51163          	bne	a0,a5,800040de <dirlink+0xa2>
    if(de.inum == 0)
    80004080:	fc045783          	lhu	a5,-64(s0)
    80004084:	c791                	beqz	a5,80004090 <dirlink+0x54>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80004086:	24c1                	addiw	s1,s1,16
    80004088:	04c92783          	lw	a5,76(s2)
    8000408c:	fcf4ede3          	bltu	s1,a5,80004066 <dirlink+0x2a>
  strncpy(de.name, name, DIRSIZ);
    80004090:	4639                	li	a2,14
    80004092:	85d2                	mv	a1,s4
    80004094:	fc240513          	addi	a0,s0,-62
    80004098:	ffffd097          	auipc	ra,0xffffd
    8000409c:	d8c080e7          	jalr	-628(ra) # 80000e24 <strncpy>
  de.inum = inum;
    800040a0:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800040a4:	4741                	li	a4,16
    800040a6:	86a6                	mv	a3,s1
    800040a8:	fc040613          	addi	a2,s0,-64
    800040ac:	4581                	li	a1,0
    800040ae:	854a                	mv	a0,s2
    800040b0:	00000097          	auipc	ra,0x0
    800040b4:	c48080e7          	jalr	-952(ra) # 80003cf8 <writei>
    800040b8:	872a                	mv	a4,a0
    800040ba:	47c1                	li	a5,16
  return 0;
    800040bc:	4501                	li	a0,0
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800040be:	02f71863          	bne	a4,a5,800040ee <dirlink+0xb2>
}
    800040c2:	70e2                	ld	ra,56(sp)
    800040c4:	7442                	ld	s0,48(sp)
    800040c6:	74a2                	ld	s1,40(sp)
    800040c8:	7902                	ld	s2,32(sp)
    800040ca:	69e2                	ld	s3,24(sp)
    800040cc:	6a42                	ld	s4,16(sp)
    800040ce:	6121                	addi	sp,sp,64
    800040d0:	8082                	ret
    iput(ip);
    800040d2:	00000097          	auipc	ra,0x0
    800040d6:	a36080e7          	jalr	-1482(ra) # 80003b08 <iput>
    return -1;
    800040da:	557d                	li	a0,-1
    800040dc:	b7dd                	j	800040c2 <dirlink+0x86>
      panic("dirlink read");
    800040de:	00004517          	auipc	a0,0x4
    800040e2:	59a50513          	addi	a0,a0,1434 # 80008678 <syscalls+0x1c8>
    800040e6:	ffffc097          	auipc	ra,0xffffc
    800040ea:	462080e7          	jalr	1122(ra) # 80000548 <panic>
    panic("dirlink");
    800040ee:	00004517          	auipc	a0,0x4
    800040f2:	6a250513          	addi	a0,a0,1698 # 80008790 <syscalls+0x2e0>
    800040f6:	ffffc097          	auipc	ra,0xffffc
    800040fa:	452080e7          	jalr	1106(ra) # 80000548 <panic>

00000000800040fe <namei>:

struct inode*
namei(char *path)
{
    800040fe:	1101                	addi	sp,sp,-32
    80004100:	ec06                	sd	ra,24(sp)
    80004102:	e822                	sd	s0,16(sp)
    80004104:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80004106:	fe040613          	addi	a2,s0,-32
    8000410a:	4581                	li	a1,0
    8000410c:	00000097          	auipc	ra,0x0
    80004110:	dd0080e7          	jalr	-560(ra) # 80003edc <namex>
}
    80004114:	60e2                	ld	ra,24(sp)
    80004116:	6442                	ld	s0,16(sp)
    80004118:	6105                	addi	sp,sp,32
    8000411a:	8082                	ret

000000008000411c <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    8000411c:	1141                	addi	sp,sp,-16
    8000411e:	e406                	sd	ra,8(sp)
    80004120:	e022                	sd	s0,0(sp)
    80004122:	0800                	addi	s0,sp,16
    80004124:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80004126:	4585                	li	a1,1
    80004128:	00000097          	auipc	ra,0x0
    8000412c:	db4080e7          	jalr	-588(ra) # 80003edc <namex>
}
    80004130:	60a2                	ld	ra,8(sp)
    80004132:	6402                	ld	s0,0(sp)
    80004134:	0141                	addi	sp,sp,16
    80004136:	8082                	ret

0000000080004138 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80004138:	1101                	addi	sp,sp,-32
    8000413a:	ec06                	sd	ra,24(sp)
    8000413c:	e822                	sd	s0,16(sp)
    8000413e:	e426                	sd	s1,8(sp)
    80004140:	e04a                	sd	s2,0(sp)
    80004142:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80004144:	0001e917          	auipc	s2,0x1e
    80004148:	9c490913          	addi	s2,s2,-1596 # 80021b08 <log>
    8000414c:	01892583          	lw	a1,24(s2)
    80004150:	02892503          	lw	a0,40(s2)
    80004154:	fffff097          	auipc	ra,0xfffff
    80004158:	ff8080e7          	jalr	-8(ra) # 8000314c <bread>
    8000415c:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    8000415e:	02c92683          	lw	a3,44(s2)
    80004162:	cd34                	sw	a3,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80004164:	02d05763          	blez	a3,80004192 <write_head+0x5a>
    80004168:	0001e797          	auipc	a5,0x1e
    8000416c:	9d078793          	addi	a5,a5,-1584 # 80021b38 <log+0x30>
    80004170:	05c50713          	addi	a4,a0,92
    80004174:	36fd                	addiw	a3,a3,-1
    80004176:	1682                	slli	a3,a3,0x20
    80004178:	9281                	srli	a3,a3,0x20
    8000417a:	068a                	slli	a3,a3,0x2
    8000417c:	0001e617          	auipc	a2,0x1e
    80004180:	9c060613          	addi	a2,a2,-1600 # 80021b3c <log+0x34>
    80004184:	96b2                	add	a3,a3,a2
    hb->block[i] = log.lh.block[i];
    80004186:	4390                	lw	a2,0(a5)
    80004188:	c310                	sw	a2,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    8000418a:	0791                	addi	a5,a5,4
    8000418c:	0711                	addi	a4,a4,4
    8000418e:	fed79ce3          	bne	a5,a3,80004186 <write_head+0x4e>
  }
  bwrite(buf);
    80004192:	8526                	mv	a0,s1
    80004194:	fffff097          	auipc	ra,0xfffff
    80004198:	0aa080e7          	jalr	170(ra) # 8000323e <bwrite>
  brelse(buf);
    8000419c:	8526                	mv	a0,s1
    8000419e:	fffff097          	auipc	ra,0xfffff
    800041a2:	0de080e7          	jalr	222(ra) # 8000327c <brelse>
}
    800041a6:	60e2                	ld	ra,24(sp)
    800041a8:	6442                	ld	s0,16(sp)
    800041aa:	64a2                	ld	s1,8(sp)
    800041ac:	6902                	ld	s2,0(sp)
    800041ae:	6105                	addi	sp,sp,32
    800041b0:	8082                	ret

00000000800041b2 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    800041b2:	0001e797          	auipc	a5,0x1e
    800041b6:	9827a783          	lw	a5,-1662(a5) # 80021b34 <log+0x2c>
    800041ba:	0af05663          	blez	a5,80004266 <install_trans+0xb4>
{
    800041be:	7139                	addi	sp,sp,-64
    800041c0:	fc06                	sd	ra,56(sp)
    800041c2:	f822                	sd	s0,48(sp)
    800041c4:	f426                	sd	s1,40(sp)
    800041c6:	f04a                	sd	s2,32(sp)
    800041c8:	ec4e                	sd	s3,24(sp)
    800041ca:	e852                	sd	s4,16(sp)
    800041cc:	e456                	sd	s5,8(sp)
    800041ce:	0080                	addi	s0,sp,64
    800041d0:	0001ea97          	auipc	s5,0x1e
    800041d4:	968a8a93          	addi	s5,s5,-1688 # 80021b38 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    800041d8:	4a01                	li	s4,0
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    800041da:	0001e997          	auipc	s3,0x1e
    800041de:	92e98993          	addi	s3,s3,-1746 # 80021b08 <log>
    800041e2:	0189a583          	lw	a1,24(s3)
    800041e6:	014585bb          	addw	a1,a1,s4
    800041ea:	2585                	addiw	a1,a1,1
    800041ec:	0289a503          	lw	a0,40(s3)
    800041f0:	fffff097          	auipc	ra,0xfffff
    800041f4:	f5c080e7          	jalr	-164(ra) # 8000314c <bread>
    800041f8:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    800041fa:	000aa583          	lw	a1,0(s5)
    800041fe:	0289a503          	lw	a0,40(s3)
    80004202:	fffff097          	auipc	ra,0xfffff
    80004206:	f4a080e7          	jalr	-182(ra) # 8000314c <bread>
    8000420a:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    8000420c:	40000613          	li	a2,1024
    80004210:	05890593          	addi	a1,s2,88
    80004214:	05850513          	addi	a0,a0,88
    80004218:	ffffd097          	auipc	ra,0xffffd
    8000421c:	b54080e7          	jalr	-1196(ra) # 80000d6c <memmove>
    bwrite(dbuf);  // write dst to disk
    80004220:	8526                	mv	a0,s1
    80004222:	fffff097          	auipc	ra,0xfffff
    80004226:	01c080e7          	jalr	28(ra) # 8000323e <bwrite>
    bunpin(dbuf);
    8000422a:	8526                	mv	a0,s1
    8000422c:	fffff097          	auipc	ra,0xfffff
    80004230:	12a080e7          	jalr	298(ra) # 80003356 <bunpin>
    brelse(lbuf);
    80004234:	854a                	mv	a0,s2
    80004236:	fffff097          	auipc	ra,0xfffff
    8000423a:	046080e7          	jalr	70(ra) # 8000327c <brelse>
    brelse(dbuf);
    8000423e:	8526                	mv	a0,s1
    80004240:	fffff097          	auipc	ra,0xfffff
    80004244:	03c080e7          	jalr	60(ra) # 8000327c <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004248:	2a05                	addiw	s4,s4,1
    8000424a:	0a91                	addi	s5,s5,4
    8000424c:	02c9a783          	lw	a5,44(s3)
    80004250:	f8fa49e3          	blt	s4,a5,800041e2 <install_trans+0x30>
}
    80004254:	70e2                	ld	ra,56(sp)
    80004256:	7442                	ld	s0,48(sp)
    80004258:	74a2                	ld	s1,40(sp)
    8000425a:	7902                	ld	s2,32(sp)
    8000425c:	69e2                	ld	s3,24(sp)
    8000425e:	6a42                	ld	s4,16(sp)
    80004260:	6aa2                	ld	s5,8(sp)
    80004262:	6121                	addi	sp,sp,64
    80004264:	8082                	ret
    80004266:	8082                	ret

0000000080004268 <initlog>:
{
    80004268:	7179                	addi	sp,sp,-48
    8000426a:	f406                	sd	ra,40(sp)
    8000426c:	f022                	sd	s0,32(sp)
    8000426e:	ec26                	sd	s1,24(sp)
    80004270:	e84a                	sd	s2,16(sp)
    80004272:	e44e                	sd	s3,8(sp)
    80004274:	1800                	addi	s0,sp,48
    80004276:	892a                	mv	s2,a0
    80004278:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    8000427a:	0001e497          	auipc	s1,0x1e
    8000427e:	88e48493          	addi	s1,s1,-1906 # 80021b08 <log>
    80004282:	00004597          	auipc	a1,0x4
    80004286:	40658593          	addi	a1,a1,1030 # 80008688 <syscalls+0x1d8>
    8000428a:	8526                	mv	a0,s1
    8000428c:	ffffd097          	auipc	ra,0xffffd
    80004290:	8f4080e7          	jalr	-1804(ra) # 80000b80 <initlock>
  log.start = sb->logstart;
    80004294:	0149a583          	lw	a1,20(s3)
    80004298:	cc8c                	sw	a1,24(s1)
  log.size = sb->nlog;
    8000429a:	0109a783          	lw	a5,16(s3)
    8000429e:	ccdc                	sw	a5,28(s1)
  log.dev = dev;
    800042a0:	0324a423          	sw	s2,40(s1)
  struct buf *buf = bread(log.dev, log.start);
    800042a4:	854a                	mv	a0,s2
    800042a6:	fffff097          	auipc	ra,0xfffff
    800042aa:	ea6080e7          	jalr	-346(ra) # 8000314c <bread>
  log.lh.n = lh->n;
    800042ae:	4d3c                	lw	a5,88(a0)
    800042b0:	d4dc                	sw	a5,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    800042b2:	02f05563          	blez	a5,800042dc <initlog+0x74>
    800042b6:	05c50713          	addi	a4,a0,92
    800042ba:	0001e697          	auipc	a3,0x1e
    800042be:	87e68693          	addi	a3,a3,-1922 # 80021b38 <log+0x30>
    800042c2:	37fd                	addiw	a5,a5,-1
    800042c4:	1782                	slli	a5,a5,0x20
    800042c6:	9381                	srli	a5,a5,0x20
    800042c8:	078a                	slli	a5,a5,0x2
    800042ca:	06050613          	addi	a2,a0,96
    800042ce:	97b2                	add	a5,a5,a2
    log.lh.block[i] = lh->block[i];
    800042d0:	4310                	lw	a2,0(a4)
    800042d2:	c290                	sw	a2,0(a3)
  for (i = 0; i < log.lh.n; i++) {
    800042d4:	0711                	addi	a4,a4,4
    800042d6:	0691                	addi	a3,a3,4
    800042d8:	fef71ce3          	bne	a4,a5,800042d0 <initlog+0x68>
  brelse(buf);
    800042dc:	fffff097          	auipc	ra,0xfffff
    800042e0:	fa0080e7          	jalr	-96(ra) # 8000327c <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(); // if committed, copy from log to disk
    800042e4:	00000097          	auipc	ra,0x0
    800042e8:	ece080e7          	jalr	-306(ra) # 800041b2 <install_trans>
  log.lh.n = 0;
    800042ec:	0001e797          	auipc	a5,0x1e
    800042f0:	8407a423          	sw	zero,-1976(a5) # 80021b34 <log+0x2c>
  write_head(); // clear the log
    800042f4:	00000097          	auipc	ra,0x0
    800042f8:	e44080e7          	jalr	-444(ra) # 80004138 <write_head>
}
    800042fc:	70a2                	ld	ra,40(sp)
    800042fe:	7402                	ld	s0,32(sp)
    80004300:	64e2                	ld	s1,24(sp)
    80004302:	6942                	ld	s2,16(sp)
    80004304:	69a2                	ld	s3,8(sp)
    80004306:	6145                	addi	sp,sp,48
    80004308:	8082                	ret

000000008000430a <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    8000430a:	1101                	addi	sp,sp,-32
    8000430c:	ec06                	sd	ra,24(sp)
    8000430e:	e822                	sd	s0,16(sp)
    80004310:	e426                	sd	s1,8(sp)
    80004312:	e04a                	sd	s2,0(sp)
    80004314:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004316:	0001d517          	auipc	a0,0x1d
    8000431a:	7f250513          	addi	a0,a0,2034 # 80021b08 <log>
    8000431e:	ffffd097          	auipc	ra,0xffffd
    80004322:	8f2080e7          	jalr	-1806(ra) # 80000c10 <acquire>
  while(1){
    if(log.committing){
    80004326:	0001d497          	auipc	s1,0x1d
    8000432a:	7e248493          	addi	s1,s1,2018 # 80021b08 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    8000432e:	4979                	li	s2,30
    80004330:	a039                	j	8000433e <begin_op+0x34>
      sleep(&log, &log.lock);
    80004332:	85a6                	mv	a1,s1
    80004334:	8526                	mv	a0,s1
    80004336:	ffffe097          	auipc	ra,0xffffe
    8000433a:	e2a080e7          	jalr	-470(ra) # 80002160 <sleep>
    if(log.committing){
    8000433e:	50dc                	lw	a5,36(s1)
    80004340:	fbed                	bnez	a5,80004332 <begin_op+0x28>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    80004342:	509c                	lw	a5,32(s1)
    80004344:	0017871b          	addiw	a4,a5,1
    80004348:	0007069b          	sext.w	a3,a4
    8000434c:	0027179b          	slliw	a5,a4,0x2
    80004350:	9fb9                	addw	a5,a5,a4
    80004352:	0017979b          	slliw	a5,a5,0x1
    80004356:	54d8                	lw	a4,44(s1)
    80004358:	9fb9                	addw	a5,a5,a4
    8000435a:	00f95963          	bge	s2,a5,8000436c <begin_op+0x62>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    8000435e:	85a6                	mv	a1,s1
    80004360:	8526                	mv	a0,s1
    80004362:	ffffe097          	auipc	ra,0xffffe
    80004366:	dfe080e7          	jalr	-514(ra) # 80002160 <sleep>
    8000436a:	bfd1                	j	8000433e <begin_op+0x34>
    } else {
      log.outstanding += 1;
    8000436c:	0001d517          	auipc	a0,0x1d
    80004370:	79c50513          	addi	a0,a0,1948 # 80021b08 <log>
    80004374:	d114                	sw	a3,32(a0)
      release(&log.lock);
    80004376:	ffffd097          	auipc	ra,0xffffd
    8000437a:	94e080e7          	jalr	-1714(ra) # 80000cc4 <release>
      break;
    }
  }
}
    8000437e:	60e2                	ld	ra,24(sp)
    80004380:	6442                	ld	s0,16(sp)
    80004382:	64a2                	ld	s1,8(sp)
    80004384:	6902                	ld	s2,0(sp)
    80004386:	6105                	addi	sp,sp,32
    80004388:	8082                	ret

000000008000438a <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    8000438a:	7139                	addi	sp,sp,-64
    8000438c:	fc06                	sd	ra,56(sp)
    8000438e:	f822                	sd	s0,48(sp)
    80004390:	f426                	sd	s1,40(sp)
    80004392:	f04a                	sd	s2,32(sp)
    80004394:	ec4e                	sd	s3,24(sp)
    80004396:	e852                	sd	s4,16(sp)
    80004398:	e456                	sd	s5,8(sp)
    8000439a:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    8000439c:	0001d497          	auipc	s1,0x1d
    800043a0:	76c48493          	addi	s1,s1,1900 # 80021b08 <log>
    800043a4:	8526                	mv	a0,s1
    800043a6:	ffffd097          	auipc	ra,0xffffd
    800043aa:	86a080e7          	jalr	-1942(ra) # 80000c10 <acquire>
  log.outstanding -= 1;
    800043ae:	509c                	lw	a5,32(s1)
    800043b0:	37fd                	addiw	a5,a5,-1
    800043b2:	0007891b          	sext.w	s2,a5
    800043b6:	d09c                	sw	a5,32(s1)
  if(log.committing)
    800043b8:	50dc                	lw	a5,36(s1)
    800043ba:	efb9                	bnez	a5,80004418 <end_op+0x8e>
    panic("log.committing");
  if(log.outstanding == 0){
    800043bc:	06091663          	bnez	s2,80004428 <end_op+0x9e>
    do_commit = 1;
    log.committing = 1;
    800043c0:	0001d497          	auipc	s1,0x1d
    800043c4:	74848493          	addi	s1,s1,1864 # 80021b08 <log>
    800043c8:	4785                	li	a5,1
    800043ca:	d0dc                	sw	a5,36(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    800043cc:	8526                	mv	a0,s1
    800043ce:	ffffd097          	auipc	ra,0xffffd
    800043d2:	8f6080e7          	jalr	-1802(ra) # 80000cc4 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    800043d6:	54dc                	lw	a5,44(s1)
    800043d8:	06f04763          	bgtz	a5,80004446 <end_op+0xbc>
    acquire(&log.lock);
    800043dc:	0001d497          	auipc	s1,0x1d
    800043e0:	72c48493          	addi	s1,s1,1836 # 80021b08 <log>
    800043e4:	8526                	mv	a0,s1
    800043e6:	ffffd097          	auipc	ra,0xffffd
    800043ea:	82a080e7          	jalr	-2006(ra) # 80000c10 <acquire>
    log.committing = 0;
    800043ee:	0204a223          	sw	zero,36(s1)
    wakeup(&log);
    800043f2:	8526                	mv	a0,s1
    800043f4:	ffffe097          	auipc	ra,0xffffe
    800043f8:	dea080e7          	jalr	-534(ra) # 800021de <wakeup>
    release(&log.lock);
    800043fc:	8526                	mv	a0,s1
    800043fe:	ffffd097          	auipc	ra,0xffffd
    80004402:	8c6080e7          	jalr	-1850(ra) # 80000cc4 <release>
}
    80004406:	70e2                	ld	ra,56(sp)
    80004408:	7442                	ld	s0,48(sp)
    8000440a:	74a2                	ld	s1,40(sp)
    8000440c:	7902                	ld	s2,32(sp)
    8000440e:	69e2                	ld	s3,24(sp)
    80004410:	6a42                	ld	s4,16(sp)
    80004412:	6aa2                	ld	s5,8(sp)
    80004414:	6121                	addi	sp,sp,64
    80004416:	8082                	ret
    panic("log.committing");
    80004418:	00004517          	auipc	a0,0x4
    8000441c:	27850513          	addi	a0,a0,632 # 80008690 <syscalls+0x1e0>
    80004420:	ffffc097          	auipc	ra,0xffffc
    80004424:	128080e7          	jalr	296(ra) # 80000548 <panic>
    wakeup(&log);
    80004428:	0001d497          	auipc	s1,0x1d
    8000442c:	6e048493          	addi	s1,s1,1760 # 80021b08 <log>
    80004430:	8526                	mv	a0,s1
    80004432:	ffffe097          	auipc	ra,0xffffe
    80004436:	dac080e7          	jalr	-596(ra) # 800021de <wakeup>
  release(&log.lock);
    8000443a:	8526                	mv	a0,s1
    8000443c:	ffffd097          	auipc	ra,0xffffd
    80004440:	888080e7          	jalr	-1912(ra) # 80000cc4 <release>
  if(do_commit){
    80004444:	b7c9                	j	80004406 <end_op+0x7c>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004446:	0001da97          	auipc	s5,0x1d
    8000444a:	6f2a8a93          	addi	s5,s5,1778 # 80021b38 <log+0x30>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    8000444e:	0001da17          	auipc	s4,0x1d
    80004452:	6baa0a13          	addi	s4,s4,1722 # 80021b08 <log>
    80004456:	018a2583          	lw	a1,24(s4)
    8000445a:	012585bb          	addw	a1,a1,s2
    8000445e:	2585                	addiw	a1,a1,1
    80004460:	028a2503          	lw	a0,40(s4)
    80004464:	fffff097          	auipc	ra,0xfffff
    80004468:	ce8080e7          	jalr	-792(ra) # 8000314c <bread>
    8000446c:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    8000446e:	000aa583          	lw	a1,0(s5)
    80004472:	028a2503          	lw	a0,40(s4)
    80004476:	fffff097          	auipc	ra,0xfffff
    8000447a:	cd6080e7          	jalr	-810(ra) # 8000314c <bread>
    8000447e:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80004480:	40000613          	li	a2,1024
    80004484:	05850593          	addi	a1,a0,88
    80004488:	05848513          	addi	a0,s1,88
    8000448c:	ffffd097          	auipc	ra,0xffffd
    80004490:	8e0080e7          	jalr	-1824(ra) # 80000d6c <memmove>
    bwrite(to);  // write the log
    80004494:	8526                	mv	a0,s1
    80004496:	fffff097          	auipc	ra,0xfffff
    8000449a:	da8080e7          	jalr	-600(ra) # 8000323e <bwrite>
    brelse(from);
    8000449e:	854e                	mv	a0,s3
    800044a0:	fffff097          	auipc	ra,0xfffff
    800044a4:	ddc080e7          	jalr	-548(ra) # 8000327c <brelse>
    brelse(to);
    800044a8:	8526                	mv	a0,s1
    800044aa:	fffff097          	auipc	ra,0xfffff
    800044ae:	dd2080e7          	jalr	-558(ra) # 8000327c <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800044b2:	2905                	addiw	s2,s2,1
    800044b4:	0a91                	addi	s5,s5,4
    800044b6:	02ca2783          	lw	a5,44(s4)
    800044ba:	f8f94ee3          	blt	s2,a5,80004456 <end_op+0xcc>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    800044be:	00000097          	auipc	ra,0x0
    800044c2:	c7a080e7          	jalr	-902(ra) # 80004138 <write_head>
    install_trans(); // Now install writes to home locations
    800044c6:	00000097          	auipc	ra,0x0
    800044ca:	cec080e7          	jalr	-788(ra) # 800041b2 <install_trans>
    log.lh.n = 0;
    800044ce:	0001d797          	auipc	a5,0x1d
    800044d2:	6607a323          	sw	zero,1638(a5) # 80021b34 <log+0x2c>
    write_head();    // Erase the transaction from the log
    800044d6:	00000097          	auipc	ra,0x0
    800044da:	c62080e7          	jalr	-926(ra) # 80004138 <write_head>
    800044de:	bdfd                	j	800043dc <end_op+0x52>

00000000800044e0 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    800044e0:	1101                	addi	sp,sp,-32
    800044e2:	ec06                	sd	ra,24(sp)
    800044e4:	e822                	sd	s0,16(sp)
    800044e6:	e426                	sd	s1,8(sp)
    800044e8:	e04a                	sd	s2,0(sp)
    800044ea:	1000                	addi	s0,sp,32
  int i;

  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
    800044ec:	0001d717          	auipc	a4,0x1d
    800044f0:	64872703          	lw	a4,1608(a4) # 80021b34 <log+0x2c>
    800044f4:	47f5                	li	a5,29
    800044f6:	08e7c063          	blt	a5,a4,80004576 <log_write+0x96>
    800044fa:	84aa                	mv	s1,a0
    800044fc:	0001d797          	auipc	a5,0x1d
    80004500:	6287a783          	lw	a5,1576(a5) # 80021b24 <log+0x1c>
    80004504:	37fd                	addiw	a5,a5,-1
    80004506:	06f75863          	bge	a4,a5,80004576 <log_write+0x96>
    panic("too big a transaction");
  if (log.outstanding < 1)
    8000450a:	0001d797          	auipc	a5,0x1d
    8000450e:	61e7a783          	lw	a5,1566(a5) # 80021b28 <log+0x20>
    80004512:	06f05a63          	blez	a5,80004586 <log_write+0xa6>
    panic("log_write outside of trans");

  acquire(&log.lock);
    80004516:	0001d917          	auipc	s2,0x1d
    8000451a:	5f290913          	addi	s2,s2,1522 # 80021b08 <log>
    8000451e:	854a                	mv	a0,s2
    80004520:	ffffc097          	auipc	ra,0xffffc
    80004524:	6f0080e7          	jalr	1776(ra) # 80000c10 <acquire>
  for (i = 0; i < log.lh.n; i++) {
    80004528:	02c92603          	lw	a2,44(s2)
    8000452c:	06c05563          	blez	a2,80004596 <log_write+0xb6>
    if (log.lh.block[i] == b->blockno)   // log absorbtion
    80004530:	44cc                	lw	a1,12(s1)
    80004532:	0001d717          	auipc	a4,0x1d
    80004536:	60670713          	addi	a4,a4,1542 # 80021b38 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    8000453a:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorbtion
    8000453c:	4314                	lw	a3,0(a4)
    8000453e:	04b68d63          	beq	a3,a1,80004598 <log_write+0xb8>
  for (i = 0; i < log.lh.n; i++) {
    80004542:	2785                	addiw	a5,a5,1
    80004544:	0711                	addi	a4,a4,4
    80004546:	fec79be3          	bne	a5,a2,8000453c <log_write+0x5c>
      break;
  }
  log.lh.block[i] = b->blockno;
    8000454a:	0621                	addi	a2,a2,8
    8000454c:	060a                	slli	a2,a2,0x2
    8000454e:	0001d797          	auipc	a5,0x1d
    80004552:	5ba78793          	addi	a5,a5,1466 # 80021b08 <log>
    80004556:	963e                	add	a2,a2,a5
    80004558:	44dc                	lw	a5,12(s1)
    8000455a:	ca1c                	sw	a5,16(a2)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    8000455c:	8526                	mv	a0,s1
    8000455e:	fffff097          	auipc	ra,0xfffff
    80004562:	dbc080e7          	jalr	-580(ra) # 8000331a <bpin>
    log.lh.n++;
    80004566:	0001d717          	auipc	a4,0x1d
    8000456a:	5a270713          	addi	a4,a4,1442 # 80021b08 <log>
    8000456e:	575c                	lw	a5,44(a4)
    80004570:	2785                	addiw	a5,a5,1
    80004572:	d75c                	sw	a5,44(a4)
    80004574:	a83d                	j	800045b2 <log_write+0xd2>
    panic("too big a transaction");
    80004576:	00004517          	auipc	a0,0x4
    8000457a:	12a50513          	addi	a0,a0,298 # 800086a0 <syscalls+0x1f0>
    8000457e:	ffffc097          	auipc	ra,0xffffc
    80004582:	fca080e7          	jalr	-54(ra) # 80000548 <panic>
    panic("log_write outside of trans");
    80004586:	00004517          	auipc	a0,0x4
    8000458a:	13250513          	addi	a0,a0,306 # 800086b8 <syscalls+0x208>
    8000458e:	ffffc097          	auipc	ra,0xffffc
    80004592:	fba080e7          	jalr	-70(ra) # 80000548 <panic>
  for (i = 0; i < log.lh.n; i++) {
    80004596:	4781                	li	a5,0
  log.lh.block[i] = b->blockno;
    80004598:	00878713          	addi	a4,a5,8
    8000459c:	00271693          	slli	a3,a4,0x2
    800045a0:	0001d717          	auipc	a4,0x1d
    800045a4:	56870713          	addi	a4,a4,1384 # 80021b08 <log>
    800045a8:	9736                	add	a4,a4,a3
    800045aa:	44d4                	lw	a3,12(s1)
    800045ac:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) {  // Add new block to log?
    800045ae:	faf607e3          	beq	a2,a5,8000455c <log_write+0x7c>
  }
  release(&log.lock);
    800045b2:	0001d517          	auipc	a0,0x1d
    800045b6:	55650513          	addi	a0,a0,1366 # 80021b08 <log>
    800045ba:	ffffc097          	auipc	ra,0xffffc
    800045be:	70a080e7          	jalr	1802(ra) # 80000cc4 <release>
}
    800045c2:	60e2                	ld	ra,24(sp)
    800045c4:	6442                	ld	s0,16(sp)
    800045c6:	64a2                	ld	s1,8(sp)
    800045c8:	6902                	ld	s2,0(sp)
    800045ca:	6105                	addi	sp,sp,32
    800045cc:	8082                	ret

00000000800045ce <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    800045ce:	1101                	addi	sp,sp,-32
    800045d0:	ec06                	sd	ra,24(sp)
    800045d2:	e822                	sd	s0,16(sp)
    800045d4:	e426                	sd	s1,8(sp)
    800045d6:	e04a                	sd	s2,0(sp)
    800045d8:	1000                	addi	s0,sp,32
    800045da:	84aa                	mv	s1,a0
    800045dc:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    800045de:	00004597          	auipc	a1,0x4
    800045e2:	0fa58593          	addi	a1,a1,250 # 800086d8 <syscalls+0x228>
    800045e6:	0521                	addi	a0,a0,8
    800045e8:	ffffc097          	auipc	ra,0xffffc
    800045ec:	598080e7          	jalr	1432(ra) # 80000b80 <initlock>
  lk->name = name;
    800045f0:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    800045f4:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800045f8:	0204a423          	sw	zero,40(s1)
}
    800045fc:	60e2                	ld	ra,24(sp)
    800045fe:	6442                	ld	s0,16(sp)
    80004600:	64a2                	ld	s1,8(sp)
    80004602:	6902                	ld	s2,0(sp)
    80004604:	6105                	addi	sp,sp,32
    80004606:	8082                	ret

0000000080004608 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004608:	1101                	addi	sp,sp,-32
    8000460a:	ec06                	sd	ra,24(sp)
    8000460c:	e822                	sd	s0,16(sp)
    8000460e:	e426                	sd	s1,8(sp)
    80004610:	e04a                	sd	s2,0(sp)
    80004612:	1000                	addi	s0,sp,32
    80004614:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004616:	00850913          	addi	s2,a0,8
    8000461a:	854a                	mv	a0,s2
    8000461c:	ffffc097          	auipc	ra,0xffffc
    80004620:	5f4080e7          	jalr	1524(ra) # 80000c10 <acquire>
  while (lk->locked) {
    80004624:	409c                	lw	a5,0(s1)
    80004626:	cb89                	beqz	a5,80004638 <acquiresleep+0x30>
    sleep(lk, &lk->lk);
    80004628:	85ca                	mv	a1,s2
    8000462a:	8526                	mv	a0,s1
    8000462c:	ffffe097          	auipc	ra,0xffffe
    80004630:	b34080e7          	jalr	-1228(ra) # 80002160 <sleep>
  while (lk->locked) {
    80004634:	409c                	lw	a5,0(s1)
    80004636:	fbed                	bnez	a5,80004628 <acquiresleep+0x20>
  }
  lk->locked = 1;
    80004638:	4785                	li	a5,1
    8000463a:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    8000463c:	ffffd097          	auipc	ra,0xffffd
    80004640:	55e080e7          	jalr	1374(ra) # 80001b9a <myproc>
    80004644:	5d1c                	lw	a5,56(a0)
    80004646:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80004648:	854a                	mv	a0,s2
    8000464a:	ffffc097          	auipc	ra,0xffffc
    8000464e:	67a080e7          	jalr	1658(ra) # 80000cc4 <release>
}
    80004652:	60e2                	ld	ra,24(sp)
    80004654:	6442                	ld	s0,16(sp)
    80004656:	64a2                	ld	s1,8(sp)
    80004658:	6902                	ld	s2,0(sp)
    8000465a:	6105                	addi	sp,sp,32
    8000465c:	8082                	ret

000000008000465e <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    8000465e:	1101                	addi	sp,sp,-32
    80004660:	ec06                	sd	ra,24(sp)
    80004662:	e822                	sd	s0,16(sp)
    80004664:	e426                	sd	s1,8(sp)
    80004666:	e04a                	sd	s2,0(sp)
    80004668:	1000                	addi	s0,sp,32
    8000466a:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000466c:	00850913          	addi	s2,a0,8
    80004670:	854a                	mv	a0,s2
    80004672:	ffffc097          	auipc	ra,0xffffc
    80004676:	59e080e7          	jalr	1438(ra) # 80000c10 <acquire>
  lk->locked = 0;
    8000467a:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000467e:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004682:	8526                	mv	a0,s1
    80004684:	ffffe097          	auipc	ra,0xffffe
    80004688:	b5a080e7          	jalr	-1190(ra) # 800021de <wakeup>
  release(&lk->lk);
    8000468c:	854a                	mv	a0,s2
    8000468e:	ffffc097          	auipc	ra,0xffffc
    80004692:	636080e7          	jalr	1590(ra) # 80000cc4 <release>
}
    80004696:	60e2                	ld	ra,24(sp)
    80004698:	6442                	ld	s0,16(sp)
    8000469a:	64a2                	ld	s1,8(sp)
    8000469c:	6902                	ld	s2,0(sp)
    8000469e:	6105                	addi	sp,sp,32
    800046a0:	8082                	ret

00000000800046a2 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800046a2:	7179                	addi	sp,sp,-48
    800046a4:	f406                	sd	ra,40(sp)
    800046a6:	f022                	sd	s0,32(sp)
    800046a8:	ec26                	sd	s1,24(sp)
    800046aa:	e84a                	sd	s2,16(sp)
    800046ac:	e44e                	sd	s3,8(sp)
    800046ae:	1800                	addi	s0,sp,48
    800046b0:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    800046b2:	00850913          	addi	s2,a0,8
    800046b6:	854a                	mv	a0,s2
    800046b8:	ffffc097          	auipc	ra,0xffffc
    800046bc:	558080e7          	jalr	1368(ra) # 80000c10 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    800046c0:	409c                	lw	a5,0(s1)
    800046c2:	ef99                	bnez	a5,800046e0 <holdingsleep+0x3e>
    800046c4:	4481                	li	s1,0
  release(&lk->lk);
    800046c6:	854a                	mv	a0,s2
    800046c8:	ffffc097          	auipc	ra,0xffffc
    800046cc:	5fc080e7          	jalr	1532(ra) # 80000cc4 <release>
  return r;
}
    800046d0:	8526                	mv	a0,s1
    800046d2:	70a2                	ld	ra,40(sp)
    800046d4:	7402                	ld	s0,32(sp)
    800046d6:	64e2                	ld	s1,24(sp)
    800046d8:	6942                	ld	s2,16(sp)
    800046da:	69a2                	ld	s3,8(sp)
    800046dc:	6145                	addi	sp,sp,48
    800046de:	8082                	ret
  r = lk->locked && (lk->pid == myproc()->pid);
    800046e0:	0284a983          	lw	s3,40(s1)
    800046e4:	ffffd097          	auipc	ra,0xffffd
    800046e8:	4b6080e7          	jalr	1206(ra) # 80001b9a <myproc>
    800046ec:	5d04                	lw	s1,56(a0)
    800046ee:	413484b3          	sub	s1,s1,s3
    800046f2:	0014b493          	seqz	s1,s1
    800046f6:	bfc1                	j	800046c6 <holdingsleep+0x24>

00000000800046f8 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    800046f8:	1141                	addi	sp,sp,-16
    800046fa:	e406                	sd	ra,8(sp)
    800046fc:	e022                	sd	s0,0(sp)
    800046fe:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80004700:	00004597          	auipc	a1,0x4
    80004704:	fe858593          	addi	a1,a1,-24 # 800086e8 <syscalls+0x238>
    80004708:	0001d517          	auipc	a0,0x1d
    8000470c:	54850513          	addi	a0,a0,1352 # 80021c50 <ftable>
    80004710:	ffffc097          	auipc	ra,0xffffc
    80004714:	470080e7          	jalr	1136(ra) # 80000b80 <initlock>
}
    80004718:	60a2                	ld	ra,8(sp)
    8000471a:	6402                	ld	s0,0(sp)
    8000471c:	0141                	addi	sp,sp,16
    8000471e:	8082                	ret

0000000080004720 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80004720:	1101                	addi	sp,sp,-32
    80004722:	ec06                	sd	ra,24(sp)
    80004724:	e822                	sd	s0,16(sp)
    80004726:	e426                	sd	s1,8(sp)
    80004728:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    8000472a:	0001d517          	auipc	a0,0x1d
    8000472e:	52650513          	addi	a0,a0,1318 # 80021c50 <ftable>
    80004732:	ffffc097          	auipc	ra,0xffffc
    80004736:	4de080e7          	jalr	1246(ra) # 80000c10 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    8000473a:	0001d497          	auipc	s1,0x1d
    8000473e:	52e48493          	addi	s1,s1,1326 # 80021c68 <ftable+0x18>
    80004742:	0001e717          	auipc	a4,0x1e
    80004746:	4c670713          	addi	a4,a4,1222 # 80022c08 <ftable+0xfb8>
    if(f->ref == 0){
    8000474a:	40dc                	lw	a5,4(s1)
    8000474c:	cf99                	beqz	a5,8000476a <filealloc+0x4a>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    8000474e:	02848493          	addi	s1,s1,40
    80004752:	fee49ce3          	bne	s1,a4,8000474a <filealloc+0x2a>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004756:	0001d517          	auipc	a0,0x1d
    8000475a:	4fa50513          	addi	a0,a0,1274 # 80021c50 <ftable>
    8000475e:	ffffc097          	auipc	ra,0xffffc
    80004762:	566080e7          	jalr	1382(ra) # 80000cc4 <release>
  return 0;
    80004766:	4481                	li	s1,0
    80004768:	a819                	j	8000477e <filealloc+0x5e>
      f->ref = 1;
    8000476a:	4785                	li	a5,1
    8000476c:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    8000476e:	0001d517          	auipc	a0,0x1d
    80004772:	4e250513          	addi	a0,a0,1250 # 80021c50 <ftable>
    80004776:	ffffc097          	auipc	ra,0xffffc
    8000477a:	54e080e7          	jalr	1358(ra) # 80000cc4 <release>
}
    8000477e:	8526                	mv	a0,s1
    80004780:	60e2                	ld	ra,24(sp)
    80004782:	6442                	ld	s0,16(sp)
    80004784:	64a2                	ld	s1,8(sp)
    80004786:	6105                	addi	sp,sp,32
    80004788:	8082                	ret

000000008000478a <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    8000478a:	1101                	addi	sp,sp,-32
    8000478c:	ec06                	sd	ra,24(sp)
    8000478e:	e822                	sd	s0,16(sp)
    80004790:	e426                	sd	s1,8(sp)
    80004792:	1000                	addi	s0,sp,32
    80004794:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004796:	0001d517          	auipc	a0,0x1d
    8000479a:	4ba50513          	addi	a0,a0,1210 # 80021c50 <ftable>
    8000479e:	ffffc097          	auipc	ra,0xffffc
    800047a2:	472080e7          	jalr	1138(ra) # 80000c10 <acquire>
  if(f->ref < 1)
    800047a6:	40dc                	lw	a5,4(s1)
    800047a8:	02f05263          	blez	a5,800047cc <filedup+0x42>
    panic("filedup");
  f->ref++;
    800047ac:	2785                	addiw	a5,a5,1
    800047ae:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800047b0:	0001d517          	auipc	a0,0x1d
    800047b4:	4a050513          	addi	a0,a0,1184 # 80021c50 <ftable>
    800047b8:	ffffc097          	auipc	ra,0xffffc
    800047bc:	50c080e7          	jalr	1292(ra) # 80000cc4 <release>
  return f;
}
    800047c0:	8526                	mv	a0,s1
    800047c2:	60e2                	ld	ra,24(sp)
    800047c4:	6442                	ld	s0,16(sp)
    800047c6:	64a2                	ld	s1,8(sp)
    800047c8:	6105                	addi	sp,sp,32
    800047ca:	8082                	ret
    panic("filedup");
    800047cc:	00004517          	auipc	a0,0x4
    800047d0:	f2450513          	addi	a0,a0,-220 # 800086f0 <syscalls+0x240>
    800047d4:	ffffc097          	auipc	ra,0xffffc
    800047d8:	d74080e7          	jalr	-652(ra) # 80000548 <panic>

00000000800047dc <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    800047dc:	7139                	addi	sp,sp,-64
    800047de:	fc06                	sd	ra,56(sp)
    800047e0:	f822                	sd	s0,48(sp)
    800047e2:	f426                	sd	s1,40(sp)
    800047e4:	f04a                	sd	s2,32(sp)
    800047e6:	ec4e                	sd	s3,24(sp)
    800047e8:	e852                	sd	s4,16(sp)
    800047ea:	e456                	sd	s5,8(sp)
    800047ec:	0080                	addi	s0,sp,64
    800047ee:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    800047f0:	0001d517          	auipc	a0,0x1d
    800047f4:	46050513          	addi	a0,a0,1120 # 80021c50 <ftable>
    800047f8:	ffffc097          	auipc	ra,0xffffc
    800047fc:	418080e7          	jalr	1048(ra) # 80000c10 <acquire>
  if(f->ref < 1)
    80004800:	40dc                	lw	a5,4(s1)
    80004802:	06f05163          	blez	a5,80004864 <fileclose+0x88>
    panic("fileclose");
  if(--f->ref > 0){
    80004806:	37fd                	addiw	a5,a5,-1
    80004808:	0007871b          	sext.w	a4,a5
    8000480c:	c0dc                	sw	a5,4(s1)
    8000480e:	06e04363          	bgtz	a4,80004874 <fileclose+0x98>
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004812:	0004a903          	lw	s2,0(s1)
    80004816:	0094ca83          	lbu	s5,9(s1)
    8000481a:	0104ba03          	ld	s4,16(s1)
    8000481e:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    80004822:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80004826:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    8000482a:	0001d517          	auipc	a0,0x1d
    8000482e:	42650513          	addi	a0,a0,1062 # 80021c50 <ftable>
    80004832:	ffffc097          	auipc	ra,0xffffc
    80004836:	492080e7          	jalr	1170(ra) # 80000cc4 <release>

  if(ff.type == FD_PIPE){
    8000483a:	4785                	li	a5,1
    8000483c:	04f90d63          	beq	s2,a5,80004896 <fileclose+0xba>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    80004840:	3979                	addiw	s2,s2,-2
    80004842:	4785                	li	a5,1
    80004844:	0527e063          	bltu	a5,s2,80004884 <fileclose+0xa8>
    begin_op();
    80004848:	00000097          	auipc	ra,0x0
    8000484c:	ac2080e7          	jalr	-1342(ra) # 8000430a <begin_op>
    iput(ff.ip);
    80004850:	854e                	mv	a0,s3
    80004852:	fffff097          	auipc	ra,0xfffff
    80004856:	2b6080e7          	jalr	694(ra) # 80003b08 <iput>
    end_op();
    8000485a:	00000097          	auipc	ra,0x0
    8000485e:	b30080e7          	jalr	-1232(ra) # 8000438a <end_op>
    80004862:	a00d                	j	80004884 <fileclose+0xa8>
    panic("fileclose");
    80004864:	00004517          	auipc	a0,0x4
    80004868:	e9450513          	addi	a0,a0,-364 # 800086f8 <syscalls+0x248>
    8000486c:	ffffc097          	auipc	ra,0xffffc
    80004870:	cdc080e7          	jalr	-804(ra) # 80000548 <panic>
    release(&ftable.lock);
    80004874:	0001d517          	auipc	a0,0x1d
    80004878:	3dc50513          	addi	a0,a0,988 # 80021c50 <ftable>
    8000487c:	ffffc097          	auipc	ra,0xffffc
    80004880:	448080e7          	jalr	1096(ra) # 80000cc4 <release>
  }
}
    80004884:	70e2                	ld	ra,56(sp)
    80004886:	7442                	ld	s0,48(sp)
    80004888:	74a2                	ld	s1,40(sp)
    8000488a:	7902                	ld	s2,32(sp)
    8000488c:	69e2                	ld	s3,24(sp)
    8000488e:	6a42                	ld	s4,16(sp)
    80004890:	6aa2                	ld	s5,8(sp)
    80004892:	6121                	addi	sp,sp,64
    80004894:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80004896:	85d6                	mv	a1,s5
    80004898:	8552                	mv	a0,s4
    8000489a:	00000097          	auipc	ra,0x0
    8000489e:	372080e7          	jalr	882(ra) # 80004c0c <pipeclose>
    800048a2:	b7cd                	j	80004884 <fileclose+0xa8>

00000000800048a4 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800048a4:	715d                	addi	sp,sp,-80
    800048a6:	e486                	sd	ra,72(sp)
    800048a8:	e0a2                	sd	s0,64(sp)
    800048aa:	fc26                	sd	s1,56(sp)
    800048ac:	f84a                	sd	s2,48(sp)
    800048ae:	f44e                	sd	s3,40(sp)
    800048b0:	0880                	addi	s0,sp,80
    800048b2:	84aa                	mv	s1,a0
    800048b4:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    800048b6:	ffffd097          	auipc	ra,0xffffd
    800048ba:	2e4080e7          	jalr	740(ra) # 80001b9a <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    800048be:	409c                	lw	a5,0(s1)
    800048c0:	37f9                	addiw	a5,a5,-2
    800048c2:	4705                	li	a4,1
    800048c4:	04f76763          	bltu	a4,a5,80004912 <filestat+0x6e>
    800048c8:	892a                	mv	s2,a0
    ilock(f->ip);
    800048ca:	6c88                	ld	a0,24(s1)
    800048cc:	fffff097          	auipc	ra,0xfffff
    800048d0:	082080e7          	jalr	130(ra) # 8000394e <ilock>
    stati(f->ip, &st);
    800048d4:	fb840593          	addi	a1,s0,-72
    800048d8:	6c88                	ld	a0,24(s1)
    800048da:	fffff097          	auipc	ra,0xfffff
    800048de:	2fe080e7          	jalr	766(ra) # 80003bd8 <stati>
    iunlock(f->ip);
    800048e2:	6c88                	ld	a0,24(s1)
    800048e4:	fffff097          	auipc	ra,0xfffff
    800048e8:	12c080e7          	jalr	300(ra) # 80003a10 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    800048ec:	46e1                	li	a3,24
    800048ee:	fb840613          	addi	a2,s0,-72
    800048f2:	85ce                	mv	a1,s3
    800048f4:	05093503          	ld	a0,80(s2)
    800048f8:	ffffd097          	auipc	ra,0xffffd
    800048fc:	dea080e7          	jalr	-534(ra) # 800016e2 <copyout>
    80004900:	41f5551b          	sraiw	a0,a0,0x1f
      return -1;
    return 0;
  }
  return -1;
}
    80004904:	60a6                	ld	ra,72(sp)
    80004906:	6406                	ld	s0,64(sp)
    80004908:	74e2                	ld	s1,56(sp)
    8000490a:	7942                	ld	s2,48(sp)
    8000490c:	79a2                	ld	s3,40(sp)
    8000490e:	6161                	addi	sp,sp,80
    80004910:	8082                	ret
  return -1;
    80004912:	557d                	li	a0,-1
    80004914:	bfc5                	j	80004904 <filestat+0x60>

0000000080004916 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004916:	7179                	addi	sp,sp,-48
    80004918:	f406                	sd	ra,40(sp)
    8000491a:	f022                	sd	s0,32(sp)
    8000491c:	ec26                	sd	s1,24(sp)
    8000491e:	e84a                	sd	s2,16(sp)
    80004920:	e44e                	sd	s3,8(sp)
    80004922:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80004924:	00854783          	lbu	a5,8(a0)
    80004928:	c3d5                	beqz	a5,800049cc <fileread+0xb6>
    8000492a:	84aa                	mv	s1,a0
    8000492c:	89ae                	mv	s3,a1
    8000492e:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    80004930:	411c                	lw	a5,0(a0)
    80004932:	4705                	li	a4,1
    80004934:	04e78963          	beq	a5,a4,80004986 <fileread+0x70>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004938:	470d                	li	a4,3
    8000493a:	04e78d63          	beq	a5,a4,80004994 <fileread+0x7e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    8000493e:	4709                	li	a4,2
    80004940:	06e79e63          	bne	a5,a4,800049bc <fileread+0xa6>
    ilock(f->ip);
    80004944:	6d08                	ld	a0,24(a0)
    80004946:	fffff097          	auipc	ra,0xfffff
    8000494a:	008080e7          	jalr	8(ra) # 8000394e <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    8000494e:	874a                	mv	a4,s2
    80004950:	5094                	lw	a3,32(s1)
    80004952:	864e                	mv	a2,s3
    80004954:	4585                	li	a1,1
    80004956:	6c88                	ld	a0,24(s1)
    80004958:	fffff097          	auipc	ra,0xfffff
    8000495c:	2aa080e7          	jalr	682(ra) # 80003c02 <readi>
    80004960:	892a                	mv	s2,a0
    80004962:	00a05563          	blez	a0,8000496c <fileread+0x56>
      f->off += r;
    80004966:	509c                	lw	a5,32(s1)
    80004968:	9fa9                	addw	a5,a5,a0
    8000496a:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    8000496c:	6c88                	ld	a0,24(s1)
    8000496e:	fffff097          	auipc	ra,0xfffff
    80004972:	0a2080e7          	jalr	162(ra) # 80003a10 <iunlock>
  } else {
    panic("fileread");
  }

  return r;
}
    80004976:	854a                	mv	a0,s2
    80004978:	70a2                	ld	ra,40(sp)
    8000497a:	7402                	ld	s0,32(sp)
    8000497c:	64e2                	ld	s1,24(sp)
    8000497e:	6942                	ld	s2,16(sp)
    80004980:	69a2                	ld	s3,8(sp)
    80004982:	6145                	addi	sp,sp,48
    80004984:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004986:	6908                	ld	a0,16(a0)
    80004988:	00000097          	auipc	ra,0x0
    8000498c:	418080e7          	jalr	1048(ra) # 80004da0 <piperead>
    80004990:	892a                	mv	s2,a0
    80004992:	b7d5                	j	80004976 <fileread+0x60>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004994:	02451783          	lh	a5,36(a0)
    80004998:	03079693          	slli	a3,a5,0x30
    8000499c:	92c1                	srli	a3,a3,0x30
    8000499e:	4725                	li	a4,9
    800049a0:	02d76863          	bltu	a4,a3,800049d0 <fileread+0xba>
    800049a4:	0792                	slli	a5,a5,0x4
    800049a6:	0001d717          	auipc	a4,0x1d
    800049aa:	20a70713          	addi	a4,a4,522 # 80021bb0 <devsw>
    800049ae:	97ba                	add	a5,a5,a4
    800049b0:	639c                	ld	a5,0(a5)
    800049b2:	c38d                	beqz	a5,800049d4 <fileread+0xbe>
    r = devsw[f->major].read(1, addr, n);
    800049b4:	4505                	li	a0,1
    800049b6:	9782                	jalr	a5
    800049b8:	892a                	mv	s2,a0
    800049ba:	bf75                	j	80004976 <fileread+0x60>
    panic("fileread");
    800049bc:	00004517          	auipc	a0,0x4
    800049c0:	d4c50513          	addi	a0,a0,-692 # 80008708 <syscalls+0x258>
    800049c4:	ffffc097          	auipc	ra,0xffffc
    800049c8:	b84080e7          	jalr	-1148(ra) # 80000548 <panic>
    return -1;
    800049cc:	597d                	li	s2,-1
    800049ce:	b765                	j	80004976 <fileread+0x60>
      return -1;
    800049d0:	597d                	li	s2,-1
    800049d2:	b755                	j	80004976 <fileread+0x60>
    800049d4:	597d                	li	s2,-1
    800049d6:	b745                	j	80004976 <fileread+0x60>

00000000800049d8 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    800049d8:	00954783          	lbu	a5,9(a0)
    800049dc:	14078563          	beqz	a5,80004b26 <filewrite+0x14e>
{
    800049e0:	715d                	addi	sp,sp,-80
    800049e2:	e486                	sd	ra,72(sp)
    800049e4:	e0a2                	sd	s0,64(sp)
    800049e6:	fc26                	sd	s1,56(sp)
    800049e8:	f84a                	sd	s2,48(sp)
    800049ea:	f44e                	sd	s3,40(sp)
    800049ec:	f052                	sd	s4,32(sp)
    800049ee:	ec56                	sd	s5,24(sp)
    800049f0:	e85a                	sd	s6,16(sp)
    800049f2:	e45e                	sd	s7,8(sp)
    800049f4:	e062                	sd	s8,0(sp)
    800049f6:	0880                	addi	s0,sp,80
    800049f8:	892a                	mv	s2,a0
    800049fa:	8aae                	mv	s5,a1
    800049fc:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    800049fe:	411c                	lw	a5,0(a0)
    80004a00:	4705                	li	a4,1
    80004a02:	02e78263          	beq	a5,a4,80004a26 <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004a06:	470d                	li	a4,3
    80004a08:	02e78563          	beq	a5,a4,80004a32 <filewrite+0x5a>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    80004a0c:	4709                	li	a4,2
    80004a0e:	10e79463          	bne	a5,a4,80004b16 <filewrite+0x13e>
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    80004a12:	0ec05e63          	blez	a2,80004b0e <filewrite+0x136>
    int i = 0;
    80004a16:	4981                	li	s3,0
    80004a18:	6b05                	lui	s6,0x1
    80004a1a:	c00b0b13          	addi	s6,s6,-1024 # c00 <_entry-0x7ffff400>
    80004a1e:	6b85                	lui	s7,0x1
    80004a20:	c00b8b9b          	addiw	s7,s7,-1024
    80004a24:	a851                	j	80004ab8 <filewrite+0xe0>
    ret = pipewrite(f->pipe, addr, n);
    80004a26:	6908                	ld	a0,16(a0)
    80004a28:	00000097          	auipc	ra,0x0
    80004a2c:	254080e7          	jalr	596(ra) # 80004c7c <pipewrite>
    80004a30:	a85d                	j	80004ae6 <filewrite+0x10e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004a32:	02451783          	lh	a5,36(a0)
    80004a36:	03079693          	slli	a3,a5,0x30
    80004a3a:	92c1                	srli	a3,a3,0x30
    80004a3c:	4725                	li	a4,9
    80004a3e:	0ed76663          	bltu	a4,a3,80004b2a <filewrite+0x152>
    80004a42:	0792                	slli	a5,a5,0x4
    80004a44:	0001d717          	auipc	a4,0x1d
    80004a48:	16c70713          	addi	a4,a4,364 # 80021bb0 <devsw>
    80004a4c:	97ba                	add	a5,a5,a4
    80004a4e:	679c                	ld	a5,8(a5)
    80004a50:	cff9                	beqz	a5,80004b2e <filewrite+0x156>
    ret = devsw[f->major].write(1, addr, n);
    80004a52:	4505                	li	a0,1
    80004a54:	9782                	jalr	a5
    80004a56:	a841                	j	80004ae6 <filewrite+0x10e>
    80004a58:	00048c1b          	sext.w	s8,s1
      int n1 = n - i;
      if(n1 > max)
        n1 = max;

      begin_op();
    80004a5c:	00000097          	auipc	ra,0x0
    80004a60:	8ae080e7          	jalr	-1874(ra) # 8000430a <begin_op>
      ilock(f->ip);
    80004a64:	01893503          	ld	a0,24(s2)
    80004a68:	fffff097          	auipc	ra,0xfffff
    80004a6c:	ee6080e7          	jalr	-282(ra) # 8000394e <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004a70:	8762                	mv	a4,s8
    80004a72:	02092683          	lw	a3,32(s2)
    80004a76:	01598633          	add	a2,s3,s5
    80004a7a:	4585                	li	a1,1
    80004a7c:	01893503          	ld	a0,24(s2)
    80004a80:	fffff097          	auipc	ra,0xfffff
    80004a84:	278080e7          	jalr	632(ra) # 80003cf8 <writei>
    80004a88:	84aa                	mv	s1,a0
    80004a8a:	02a05f63          	blez	a0,80004ac8 <filewrite+0xf0>
        f->off += r;
    80004a8e:	02092783          	lw	a5,32(s2)
    80004a92:	9fa9                	addw	a5,a5,a0
    80004a94:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004a98:	01893503          	ld	a0,24(s2)
    80004a9c:	fffff097          	auipc	ra,0xfffff
    80004aa0:	f74080e7          	jalr	-140(ra) # 80003a10 <iunlock>
      end_op();
    80004aa4:	00000097          	auipc	ra,0x0
    80004aa8:	8e6080e7          	jalr	-1818(ra) # 8000438a <end_op>

      if(r < 0)
        break;
      if(r != n1)
    80004aac:	049c1963          	bne	s8,s1,80004afe <filewrite+0x126>
        panic("short filewrite");
      i += r;
    80004ab0:	013489bb          	addw	s3,s1,s3
    while(i < n){
    80004ab4:	0349d663          	bge	s3,s4,80004ae0 <filewrite+0x108>
      int n1 = n - i;
    80004ab8:	413a07bb          	subw	a5,s4,s3
      if(n1 > max)
    80004abc:	84be                	mv	s1,a5
    80004abe:	2781                	sext.w	a5,a5
    80004ac0:	f8fb5ce3          	bge	s6,a5,80004a58 <filewrite+0x80>
    80004ac4:	84de                	mv	s1,s7
    80004ac6:	bf49                	j	80004a58 <filewrite+0x80>
      iunlock(f->ip);
    80004ac8:	01893503          	ld	a0,24(s2)
    80004acc:	fffff097          	auipc	ra,0xfffff
    80004ad0:	f44080e7          	jalr	-188(ra) # 80003a10 <iunlock>
      end_op();
    80004ad4:	00000097          	auipc	ra,0x0
    80004ad8:	8b6080e7          	jalr	-1866(ra) # 8000438a <end_op>
      if(r < 0)
    80004adc:	fc04d8e3          	bgez	s1,80004aac <filewrite+0xd4>
    }
    ret = (i == n ? n : -1);
    80004ae0:	8552                	mv	a0,s4
    80004ae2:	033a1863          	bne	s4,s3,80004b12 <filewrite+0x13a>
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004ae6:	60a6                	ld	ra,72(sp)
    80004ae8:	6406                	ld	s0,64(sp)
    80004aea:	74e2                	ld	s1,56(sp)
    80004aec:	7942                	ld	s2,48(sp)
    80004aee:	79a2                	ld	s3,40(sp)
    80004af0:	7a02                	ld	s4,32(sp)
    80004af2:	6ae2                	ld	s5,24(sp)
    80004af4:	6b42                	ld	s6,16(sp)
    80004af6:	6ba2                	ld	s7,8(sp)
    80004af8:	6c02                	ld	s8,0(sp)
    80004afa:	6161                	addi	sp,sp,80
    80004afc:	8082                	ret
        panic("short filewrite");
    80004afe:	00004517          	auipc	a0,0x4
    80004b02:	c1a50513          	addi	a0,a0,-998 # 80008718 <syscalls+0x268>
    80004b06:	ffffc097          	auipc	ra,0xffffc
    80004b0a:	a42080e7          	jalr	-1470(ra) # 80000548 <panic>
    int i = 0;
    80004b0e:	4981                	li	s3,0
    80004b10:	bfc1                	j	80004ae0 <filewrite+0x108>
    ret = (i == n ? n : -1);
    80004b12:	557d                	li	a0,-1
    80004b14:	bfc9                	j	80004ae6 <filewrite+0x10e>
    panic("filewrite");
    80004b16:	00004517          	auipc	a0,0x4
    80004b1a:	c1250513          	addi	a0,a0,-1006 # 80008728 <syscalls+0x278>
    80004b1e:	ffffc097          	auipc	ra,0xffffc
    80004b22:	a2a080e7          	jalr	-1494(ra) # 80000548 <panic>
    return -1;
    80004b26:	557d                	li	a0,-1
}
    80004b28:	8082                	ret
      return -1;
    80004b2a:	557d                	li	a0,-1
    80004b2c:	bf6d                	j	80004ae6 <filewrite+0x10e>
    80004b2e:	557d                	li	a0,-1
    80004b30:	bf5d                	j	80004ae6 <filewrite+0x10e>

0000000080004b32 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004b32:	7179                	addi	sp,sp,-48
    80004b34:	f406                	sd	ra,40(sp)
    80004b36:	f022                	sd	s0,32(sp)
    80004b38:	ec26                	sd	s1,24(sp)
    80004b3a:	e84a                	sd	s2,16(sp)
    80004b3c:	e44e                	sd	s3,8(sp)
    80004b3e:	e052                	sd	s4,0(sp)
    80004b40:	1800                	addi	s0,sp,48
    80004b42:	84aa                	mv	s1,a0
    80004b44:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004b46:	0005b023          	sd	zero,0(a1)
    80004b4a:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004b4e:	00000097          	auipc	ra,0x0
    80004b52:	bd2080e7          	jalr	-1070(ra) # 80004720 <filealloc>
    80004b56:	e088                	sd	a0,0(s1)
    80004b58:	c551                	beqz	a0,80004be4 <pipealloc+0xb2>
    80004b5a:	00000097          	auipc	ra,0x0
    80004b5e:	bc6080e7          	jalr	-1082(ra) # 80004720 <filealloc>
    80004b62:	00aa3023          	sd	a0,0(s4)
    80004b66:	c92d                	beqz	a0,80004bd8 <pipealloc+0xa6>
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80004b68:	ffffc097          	auipc	ra,0xffffc
    80004b6c:	fb8080e7          	jalr	-72(ra) # 80000b20 <kalloc>
    80004b70:	892a                	mv	s2,a0
    80004b72:	c125                	beqz	a0,80004bd2 <pipealloc+0xa0>
    goto bad;
  pi->readopen = 1;
    80004b74:	4985                	li	s3,1
    80004b76:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004b7a:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004b7e:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004b82:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004b86:	00004597          	auipc	a1,0x4
    80004b8a:	bb258593          	addi	a1,a1,-1102 # 80008738 <syscalls+0x288>
    80004b8e:	ffffc097          	auipc	ra,0xffffc
    80004b92:	ff2080e7          	jalr	-14(ra) # 80000b80 <initlock>
  (*f0)->type = FD_PIPE;
    80004b96:	609c                	ld	a5,0(s1)
    80004b98:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004b9c:	609c                	ld	a5,0(s1)
    80004b9e:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004ba2:	609c                	ld	a5,0(s1)
    80004ba4:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004ba8:	609c                	ld	a5,0(s1)
    80004baa:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004bae:	000a3783          	ld	a5,0(s4)
    80004bb2:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004bb6:	000a3783          	ld	a5,0(s4)
    80004bba:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004bbe:	000a3783          	ld	a5,0(s4)
    80004bc2:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004bc6:	000a3783          	ld	a5,0(s4)
    80004bca:	0127b823          	sd	s2,16(a5)
  return 0;
    80004bce:	4501                	li	a0,0
    80004bd0:	a025                	j	80004bf8 <pipealloc+0xc6>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    80004bd2:	6088                	ld	a0,0(s1)
    80004bd4:	e501                	bnez	a0,80004bdc <pipealloc+0xaa>
    80004bd6:	a039                	j	80004be4 <pipealloc+0xb2>
    80004bd8:	6088                	ld	a0,0(s1)
    80004bda:	c51d                	beqz	a0,80004c08 <pipealloc+0xd6>
    fileclose(*f0);
    80004bdc:	00000097          	auipc	ra,0x0
    80004be0:	c00080e7          	jalr	-1024(ra) # 800047dc <fileclose>
  if(*f1)
    80004be4:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004be8:	557d                	li	a0,-1
  if(*f1)
    80004bea:	c799                	beqz	a5,80004bf8 <pipealloc+0xc6>
    fileclose(*f1);
    80004bec:	853e                	mv	a0,a5
    80004bee:	00000097          	auipc	ra,0x0
    80004bf2:	bee080e7          	jalr	-1042(ra) # 800047dc <fileclose>
  return -1;
    80004bf6:	557d                	li	a0,-1
}
    80004bf8:	70a2                	ld	ra,40(sp)
    80004bfa:	7402                	ld	s0,32(sp)
    80004bfc:	64e2                	ld	s1,24(sp)
    80004bfe:	6942                	ld	s2,16(sp)
    80004c00:	69a2                	ld	s3,8(sp)
    80004c02:	6a02                	ld	s4,0(sp)
    80004c04:	6145                	addi	sp,sp,48
    80004c06:	8082                	ret
  return -1;
    80004c08:	557d                	li	a0,-1
    80004c0a:	b7fd                	j	80004bf8 <pipealloc+0xc6>

0000000080004c0c <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004c0c:	1101                	addi	sp,sp,-32
    80004c0e:	ec06                	sd	ra,24(sp)
    80004c10:	e822                	sd	s0,16(sp)
    80004c12:	e426                	sd	s1,8(sp)
    80004c14:	e04a                	sd	s2,0(sp)
    80004c16:	1000                	addi	s0,sp,32
    80004c18:	84aa                	mv	s1,a0
    80004c1a:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004c1c:	ffffc097          	auipc	ra,0xffffc
    80004c20:	ff4080e7          	jalr	-12(ra) # 80000c10 <acquire>
  if(writable){
    80004c24:	02090d63          	beqz	s2,80004c5e <pipeclose+0x52>
    pi->writeopen = 0;
    80004c28:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004c2c:	21848513          	addi	a0,s1,536
    80004c30:	ffffd097          	auipc	ra,0xffffd
    80004c34:	5ae080e7          	jalr	1454(ra) # 800021de <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    80004c38:	2204b783          	ld	a5,544(s1)
    80004c3c:	eb95                	bnez	a5,80004c70 <pipeclose+0x64>
    release(&pi->lock);
    80004c3e:	8526                	mv	a0,s1
    80004c40:	ffffc097          	auipc	ra,0xffffc
    80004c44:	084080e7          	jalr	132(ra) # 80000cc4 <release>
    kfree((char*)pi);
    80004c48:	8526                	mv	a0,s1
    80004c4a:	ffffc097          	auipc	ra,0xffffc
    80004c4e:	dda080e7          	jalr	-550(ra) # 80000a24 <kfree>
  } else
    release(&pi->lock);
}
    80004c52:	60e2                	ld	ra,24(sp)
    80004c54:	6442                	ld	s0,16(sp)
    80004c56:	64a2                	ld	s1,8(sp)
    80004c58:	6902                	ld	s2,0(sp)
    80004c5a:	6105                	addi	sp,sp,32
    80004c5c:	8082                	ret
    pi->readopen = 0;
    80004c5e:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004c62:	21c48513          	addi	a0,s1,540
    80004c66:	ffffd097          	auipc	ra,0xffffd
    80004c6a:	578080e7          	jalr	1400(ra) # 800021de <wakeup>
    80004c6e:	b7e9                	j	80004c38 <pipeclose+0x2c>
    release(&pi->lock);
    80004c70:	8526                	mv	a0,s1
    80004c72:	ffffc097          	auipc	ra,0xffffc
    80004c76:	052080e7          	jalr	82(ra) # 80000cc4 <release>
}
    80004c7a:	bfe1                	j	80004c52 <pipeclose+0x46>

0000000080004c7c <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004c7c:	7119                	addi	sp,sp,-128
    80004c7e:	fc86                	sd	ra,120(sp)
    80004c80:	f8a2                	sd	s0,112(sp)
    80004c82:	f4a6                	sd	s1,104(sp)
    80004c84:	f0ca                	sd	s2,96(sp)
    80004c86:	ecce                	sd	s3,88(sp)
    80004c88:	e8d2                	sd	s4,80(sp)
    80004c8a:	e4d6                	sd	s5,72(sp)
    80004c8c:	e0da                	sd	s6,64(sp)
    80004c8e:	fc5e                	sd	s7,56(sp)
    80004c90:	f862                	sd	s8,48(sp)
    80004c92:	f466                	sd	s9,40(sp)
    80004c94:	f06a                	sd	s10,32(sp)
    80004c96:	ec6e                	sd	s11,24(sp)
    80004c98:	0100                	addi	s0,sp,128
    80004c9a:	84aa                	mv	s1,a0
    80004c9c:	8cae                	mv	s9,a1
    80004c9e:	8b32                	mv	s6,a2
  int i;
  char ch;
  struct proc *pr = myproc();
    80004ca0:	ffffd097          	auipc	ra,0xffffd
    80004ca4:	efa080e7          	jalr	-262(ra) # 80001b9a <myproc>
    80004ca8:	892a                	mv	s2,a0

  acquire(&pi->lock);
    80004caa:	8526                	mv	a0,s1
    80004cac:	ffffc097          	auipc	ra,0xffffc
    80004cb0:	f64080e7          	jalr	-156(ra) # 80000c10 <acquire>
  for(i = 0; i < n; i++){
    80004cb4:	0d605963          	blez	s6,80004d86 <pipewrite+0x10a>
    80004cb8:	89a6                	mv	s3,s1
    80004cba:	3b7d                	addiw	s6,s6,-1
    80004cbc:	1b02                	slli	s6,s6,0x20
    80004cbe:	020b5b13          	srli	s6,s6,0x20
    80004cc2:	4b81                	li	s7,0
    while(pi->nwrite == pi->nread + PIPESIZE){  //DOC: pipewrite-full
      if(pi->readopen == 0 || pr->killed){
        release(&pi->lock);
        return -1;
      }
      wakeup(&pi->nread);
    80004cc4:	21848a93          	addi	s5,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80004cc8:	21c48a13          	addi	s4,s1,540
    }
    if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004ccc:	5dfd                	li	s11,-1
    80004cce:	000b8d1b          	sext.w	s10,s7
    80004cd2:	8c6a                	mv	s8,s10
    while(pi->nwrite == pi->nread + PIPESIZE){  //DOC: pipewrite-full
    80004cd4:	2184a783          	lw	a5,536(s1)
    80004cd8:	21c4a703          	lw	a4,540(s1)
    80004cdc:	2007879b          	addiw	a5,a5,512
    80004ce0:	02f71b63          	bne	a4,a5,80004d16 <pipewrite+0x9a>
      if(pi->readopen == 0 || pr->killed){
    80004ce4:	2204a783          	lw	a5,544(s1)
    80004ce8:	cbad                	beqz	a5,80004d5a <pipewrite+0xde>
    80004cea:	03092783          	lw	a5,48(s2)
    80004cee:	e7b5                	bnez	a5,80004d5a <pipewrite+0xde>
      wakeup(&pi->nread);
    80004cf0:	8556                	mv	a0,s5
    80004cf2:	ffffd097          	auipc	ra,0xffffd
    80004cf6:	4ec080e7          	jalr	1260(ra) # 800021de <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80004cfa:	85ce                	mv	a1,s3
    80004cfc:	8552                	mv	a0,s4
    80004cfe:	ffffd097          	auipc	ra,0xffffd
    80004d02:	462080e7          	jalr	1122(ra) # 80002160 <sleep>
    while(pi->nwrite == pi->nread + PIPESIZE){  //DOC: pipewrite-full
    80004d06:	2184a783          	lw	a5,536(s1)
    80004d0a:	21c4a703          	lw	a4,540(s1)
    80004d0e:	2007879b          	addiw	a5,a5,512
    80004d12:	fcf709e3          	beq	a4,a5,80004ce4 <pipewrite+0x68>
    if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004d16:	4685                	li	a3,1
    80004d18:	019b8633          	add	a2,s7,s9
    80004d1c:	f8f40593          	addi	a1,s0,-113
    80004d20:	05093503          	ld	a0,80(s2)
    80004d24:	ffffd097          	auipc	ra,0xffffd
    80004d28:	a4a080e7          	jalr	-1462(ra) # 8000176e <copyin>
    80004d2c:	05b50e63          	beq	a0,s11,80004d88 <pipewrite+0x10c>
      break;
    pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004d30:	21c4a783          	lw	a5,540(s1)
    80004d34:	0017871b          	addiw	a4,a5,1
    80004d38:	20e4ae23          	sw	a4,540(s1)
    80004d3c:	1ff7f793          	andi	a5,a5,511
    80004d40:	97a6                	add	a5,a5,s1
    80004d42:	f8f44703          	lbu	a4,-113(s0)
    80004d46:	00e78c23          	sb	a4,24(a5)
  for(i = 0; i < n; i++){
    80004d4a:	001d0c1b          	addiw	s8,s10,1
    80004d4e:	001b8793          	addi	a5,s7,1 # 1001 <_entry-0x7fffefff>
    80004d52:	036b8b63          	beq	s7,s6,80004d88 <pipewrite+0x10c>
    80004d56:	8bbe                	mv	s7,a5
    80004d58:	bf9d                	j	80004cce <pipewrite+0x52>
        release(&pi->lock);
    80004d5a:	8526                	mv	a0,s1
    80004d5c:	ffffc097          	auipc	ra,0xffffc
    80004d60:	f68080e7          	jalr	-152(ra) # 80000cc4 <release>
        return -1;
    80004d64:	5c7d                	li	s8,-1
  }
  wakeup(&pi->nread);
  release(&pi->lock);
  return i;
}
    80004d66:	8562                	mv	a0,s8
    80004d68:	70e6                	ld	ra,120(sp)
    80004d6a:	7446                	ld	s0,112(sp)
    80004d6c:	74a6                	ld	s1,104(sp)
    80004d6e:	7906                	ld	s2,96(sp)
    80004d70:	69e6                	ld	s3,88(sp)
    80004d72:	6a46                	ld	s4,80(sp)
    80004d74:	6aa6                	ld	s5,72(sp)
    80004d76:	6b06                	ld	s6,64(sp)
    80004d78:	7be2                	ld	s7,56(sp)
    80004d7a:	7c42                	ld	s8,48(sp)
    80004d7c:	7ca2                	ld	s9,40(sp)
    80004d7e:	7d02                	ld	s10,32(sp)
    80004d80:	6de2                	ld	s11,24(sp)
    80004d82:	6109                	addi	sp,sp,128
    80004d84:	8082                	ret
  for(i = 0; i < n; i++){
    80004d86:	4c01                	li	s8,0
  wakeup(&pi->nread);
    80004d88:	21848513          	addi	a0,s1,536
    80004d8c:	ffffd097          	auipc	ra,0xffffd
    80004d90:	452080e7          	jalr	1106(ra) # 800021de <wakeup>
  release(&pi->lock);
    80004d94:	8526                	mv	a0,s1
    80004d96:	ffffc097          	auipc	ra,0xffffc
    80004d9a:	f2e080e7          	jalr	-210(ra) # 80000cc4 <release>
  return i;
    80004d9e:	b7e1                	j	80004d66 <pipewrite+0xea>

0000000080004da0 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004da0:	715d                	addi	sp,sp,-80
    80004da2:	e486                	sd	ra,72(sp)
    80004da4:	e0a2                	sd	s0,64(sp)
    80004da6:	fc26                	sd	s1,56(sp)
    80004da8:	f84a                	sd	s2,48(sp)
    80004daa:	f44e                	sd	s3,40(sp)
    80004dac:	f052                	sd	s4,32(sp)
    80004dae:	ec56                	sd	s5,24(sp)
    80004db0:	e85a                	sd	s6,16(sp)
    80004db2:	0880                	addi	s0,sp,80
    80004db4:	84aa                	mv	s1,a0
    80004db6:	892e                	mv	s2,a1
    80004db8:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004dba:	ffffd097          	auipc	ra,0xffffd
    80004dbe:	de0080e7          	jalr	-544(ra) # 80001b9a <myproc>
    80004dc2:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    80004dc4:	8b26                	mv	s6,s1
    80004dc6:	8526                	mv	a0,s1
    80004dc8:	ffffc097          	auipc	ra,0xffffc
    80004dcc:	e48080e7          	jalr	-440(ra) # 80000c10 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004dd0:	2184a703          	lw	a4,536(s1)
    80004dd4:	21c4a783          	lw	a5,540(s1)
    if(pr->killed){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004dd8:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004ddc:	02f71463          	bne	a4,a5,80004e04 <piperead+0x64>
    80004de0:	2244a783          	lw	a5,548(s1)
    80004de4:	c385                	beqz	a5,80004e04 <piperead+0x64>
    if(pr->killed){
    80004de6:	030a2783          	lw	a5,48(s4)
    80004dea:	ebc1                	bnez	a5,80004e7a <piperead+0xda>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004dec:	85da                	mv	a1,s6
    80004dee:	854e                	mv	a0,s3
    80004df0:	ffffd097          	auipc	ra,0xffffd
    80004df4:	370080e7          	jalr	880(ra) # 80002160 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004df8:	2184a703          	lw	a4,536(s1)
    80004dfc:	21c4a783          	lw	a5,540(s1)
    80004e00:	fef700e3          	beq	a4,a5,80004de0 <piperead+0x40>
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004e04:	09505263          	blez	s5,80004e88 <piperead+0xe8>
    80004e08:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004e0a:	5b7d                	li	s6,-1
    if(pi->nread == pi->nwrite)
    80004e0c:	2184a783          	lw	a5,536(s1)
    80004e10:	21c4a703          	lw	a4,540(s1)
    80004e14:	02f70d63          	beq	a4,a5,80004e4e <piperead+0xae>
    ch = pi->data[pi->nread++ % PIPESIZE];
    80004e18:	0017871b          	addiw	a4,a5,1
    80004e1c:	20e4ac23          	sw	a4,536(s1)
    80004e20:	1ff7f793          	andi	a5,a5,511
    80004e24:	97a6                	add	a5,a5,s1
    80004e26:	0187c783          	lbu	a5,24(a5)
    80004e2a:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004e2e:	4685                	li	a3,1
    80004e30:	fbf40613          	addi	a2,s0,-65
    80004e34:	85ca                	mv	a1,s2
    80004e36:	050a3503          	ld	a0,80(s4)
    80004e3a:	ffffd097          	auipc	ra,0xffffd
    80004e3e:	8a8080e7          	jalr	-1880(ra) # 800016e2 <copyout>
    80004e42:	01650663          	beq	a0,s6,80004e4e <piperead+0xae>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004e46:	2985                	addiw	s3,s3,1
    80004e48:	0905                	addi	s2,s2,1
    80004e4a:	fd3a91e3          	bne	s5,s3,80004e0c <piperead+0x6c>
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80004e4e:	21c48513          	addi	a0,s1,540
    80004e52:	ffffd097          	auipc	ra,0xffffd
    80004e56:	38c080e7          	jalr	908(ra) # 800021de <wakeup>
  release(&pi->lock);
    80004e5a:	8526                	mv	a0,s1
    80004e5c:	ffffc097          	auipc	ra,0xffffc
    80004e60:	e68080e7          	jalr	-408(ra) # 80000cc4 <release>
  return i;
}
    80004e64:	854e                	mv	a0,s3
    80004e66:	60a6                	ld	ra,72(sp)
    80004e68:	6406                	ld	s0,64(sp)
    80004e6a:	74e2                	ld	s1,56(sp)
    80004e6c:	7942                	ld	s2,48(sp)
    80004e6e:	79a2                	ld	s3,40(sp)
    80004e70:	7a02                	ld	s4,32(sp)
    80004e72:	6ae2                	ld	s5,24(sp)
    80004e74:	6b42                	ld	s6,16(sp)
    80004e76:	6161                	addi	sp,sp,80
    80004e78:	8082                	ret
      release(&pi->lock);
    80004e7a:	8526                	mv	a0,s1
    80004e7c:	ffffc097          	auipc	ra,0xffffc
    80004e80:	e48080e7          	jalr	-440(ra) # 80000cc4 <release>
      return -1;
    80004e84:	59fd                	li	s3,-1
    80004e86:	bff9                	j	80004e64 <piperead+0xc4>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004e88:	4981                	li	s3,0
    80004e8a:	b7d1                	j	80004e4e <piperead+0xae>

0000000080004e8c <exec>:

static int loadseg(pde_t *pgdir, uint64 addr, struct inode *ip, uint offset, uint sz);

int
exec(char *path, char **argv)
{
    80004e8c:	df010113          	addi	sp,sp,-528
    80004e90:	20113423          	sd	ra,520(sp)
    80004e94:	20813023          	sd	s0,512(sp)
    80004e98:	ffa6                	sd	s1,504(sp)
    80004e9a:	fbca                	sd	s2,496(sp)
    80004e9c:	f7ce                	sd	s3,488(sp)
    80004e9e:	f3d2                	sd	s4,480(sp)
    80004ea0:	efd6                	sd	s5,472(sp)
    80004ea2:	ebda                	sd	s6,464(sp)
    80004ea4:	e7de                	sd	s7,456(sp)
    80004ea6:	e3e2                	sd	s8,448(sp)
    80004ea8:	ff66                	sd	s9,440(sp)
    80004eaa:	fb6a                	sd	s10,432(sp)
    80004eac:	f76e                	sd	s11,424(sp)
    80004eae:	0c00                	addi	s0,sp,528
    80004eb0:	84aa                	mv	s1,a0
    80004eb2:	dea43c23          	sd	a0,-520(s0)
    80004eb6:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG+1], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004eba:	ffffd097          	auipc	ra,0xffffd
    80004ebe:	ce0080e7          	jalr	-800(ra) # 80001b9a <myproc>
    80004ec2:	892a                	mv	s2,a0

  begin_op();
    80004ec4:	fffff097          	auipc	ra,0xfffff
    80004ec8:	446080e7          	jalr	1094(ra) # 8000430a <begin_op>

  if((ip = namei(path)) == 0){
    80004ecc:	8526                	mv	a0,s1
    80004ece:	fffff097          	auipc	ra,0xfffff
    80004ed2:	230080e7          	jalr	560(ra) # 800040fe <namei>
    80004ed6:	c92d                	beqz	a0,80004f48 <exec+0xbc>
    80004ed8:	84aa                	mv	s1,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004eda:	fffff097          	auipc	ra,0xfffff
    80004ede:	a74080e7          	jalr	-1420(ra) # 8000394e <ilock>

  // Check ELF header
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004ee2:	04000713          	li	a4,64
    80004ee6:	4681                	li	a3,0
    80004ee8:	e4840613          	addi	a2,s0,-440
    80004eec:	4581                	li	a1,0
    80004eee:	8526                	mv	a0,s1
    80004ef0:	fffff097          	auipc	ra,0xfffff
    80004ef4:	d12080e7          	jalr	-750(ra) # 80003c02 <readi>
    80004ef8:	04000793          	li	a5,64
    80004efc:	00f51a63          	bne	a0,a5,80004f10 <exec+0x84>
    goto bad;
  if(elf.magic != ELF_MAGIC)
    80004f00:	e4842703          	lw	a4,-440(s0)
    80004f04:	464c47b7          	lui	a5,0x464c4
    80004f08:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004f0c:	04f70463          	beq	a4,a5,80004f54 <exec+0xc8>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80004f10:	8526                	mv	a0,s1
    80004f12:	fffff097          	auipc	ra,0xfffff
    80004f16:	c9e080e7          	jalr	-866(ra) # 80003bb0 <iunlockput>
    end_op();
    80004f1a:	fffff097          	auipc	ra,0xfffff
    80004f1e:	470080e7          	jalr	1136(ra) # 8000438a <end_op>
  }
  return -1;
    80004f22:	557d                	li	a0,-1
}
    80004f24:	20813083          	ld	ra,520(sp)
    80004f28:	20013403          	ld	s0,512(sp)
    80004f2c:	74fe                	ld	s1,504(sp)
    80004f2e:	795e                	ld	s2,496(sp)
    80004f30:	79be                	ld	s3,488(sp)
    80004f32:	7a1e                	ld	s4,480(sp)
    80004f34:	6afe                	ld	s5,472(sp)
    80004f36:	6b5e                	ld	s6,464(sp)
    80004f38:	6bbe                	ld	s7,456(sp)
    80004f3a:	6c1e                	ld	s8,448(sp)
    80004f3c:	7cfa                	ld	s9,440(sp)
    80004f3e:	7d5a                	ld	s10,432(sp)
    80004f40:	7dba                	ld	s11,424(sp)
    80004f42:	21010113          	addi	sp,sp,528
    80004f46:	8082                	ret
    end_op();
    80004f48:	fffff097          	auipc	ra,0xfffff
    80004f4c:	442080e7          	jalr	1090(ra) # 8000438a <end_op>
    return -1;
    80004f50:	557d                	li	a0,-1
    80004f52:	bfc9                	j	80004f24 <exec+0x98>
  if((pagetable = proc_pagetable(p)) == 0)
    80004f54:	854a                	mv	a0,s2
    80004f56:	ffffd097          	auipc	ra,0xffffd
    80004f5a:	d08080e7          	jalr	-760(ra) # 80001c5e <proc_pagetable>
    80004f5e:	8baa                	mv	s7,a0
    80004f60:	d945                	beqz	a0,80004f10 <exec+0x84>
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004f62:	e6842983          	lw	s3,-408(s0)
    80004f66:	e8045783          	lhu	a5,-384(s0)
    80004f6a:	c7ad                	beqz	a5,80004fd4 <exec+0x148>
  uint64 argc, sz = 0, sp, ustack[MAXARG+1], stackbase;
    80004f6c:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004f6e:	4b01                	li	s6,0
    if(ph.vaddr % PGSIZE != 0)
    80004f70:	6c85                	lui	s9,0x1
    80004f72:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004f76:	def43823          	sd	a5,-528(s0)
    80004f7a:	ac99                	j	800051d0 <exec+0x344>
    panic("loadseg: va must be page aligned");

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    80004f7c:	00003517          	auipc	a0,0x3
    80004f80:	7c450513          	addi	a0,a0,1988 # 80008740 <syscalls+0x290>
    80004f84:	ffffb097          	auipc	ra,0xffffb
    80004f88:	5c4080e7          	jalr	1476(ra) # 80000548 <panic>
    if(sz - i < PGSIZE)
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    80004f8c:	8756                	mv	a4,s5
    80004f8e:	012d86bb          	addw	a3,s11,s2
    80004f92:	4581                	li	a1,0
    80004f94:	8526                	mv	a0,s1
    80004f96:	fffff097          	auipc	ra,0xfffff
    80004f9a:	c6c080e7          	jalr	-916(ra) # 80003c02 <readi>
    80004f9e:	2501                	sext.w	a0,a0
    80004fa0:	1caa9f63          	bne	s5,a0,8000517e <exec+0x2f2>
  for(i = 0; i < sz; i += PGSIZE){
    80004fa4:	6785                	lui	a5,0x1
    80004fa6:	0127893b          	addw	s2,a5,s2
    80004faa:	77fd                	lui	a5,0xfffff
    80004fac:	01478a3b          	addw	s4,a5,s4
    80004fb0:	21897763          	bgeu	s2,s8,800051be <exec+0x332>
    pa = walkaddr(pagetable, va + i);
    80004fb4:	02091593          	slli	a1,s2,0x20
    80004fb8:	9181                	srli	a1,a1,0x20
    80004fba:	95ea                	add	a1,a1,s10
    80004fbc:	855e                	mv	a0,s7
    80004fbe:	ffffc097          	auipc	ra,0xffffc
    80004fc2:	0e8080e7          	jalr	232(ra) # 800010a6 <walkaddr>
    80004fc6:	862a                	mv	a2,a0
    if(pa == 0)
    80004fc8:	d955                	beqz	a0,80004f7c <exec+0xf0>
      n = PGSIZE;
    80004fca:	8ae6                	mv	s5,s9
    if(sz - i < PGSIZE)
    80004fcc:	fd9a70e3          	bgeu	s4,s9,80004f8c <exec+0x100>
      n = sz - i;
    80004fd0:	8ad2                	mv	s5,s4
    80004fd2:	bf6d                	j	80004f8c <exec+0x100>
  uint64 argc, sz = 0, sp, ustack[MAXARG+1], stackbase;
    80004fd4:	4901                	li	s2,0
  iunlockput(ip);
    80004fd6:	8526                	mv	a0,s1
    80004fd8:	fffff097          	auipc	ra,0xfffff
    80004fdc:	bd8080e7          	jalr	-1064(ra) # 80003bb0 <iunlockput>
  end_op();
    80004fe0:	fffff097          	auipc	ra,0xfffff
    80004fe4:	3aa080e7          	jalr	938(ra) # 8000438a <end_op>
  p = myproc();
    80004fe8:	ffffd097          	auipc	ra,0xffffd
    80004fec:	bb2080e7          	jalr	-1102(ra) # 80001b9a <myproc>
    80004ff0:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    80004ff2:	04853d03          	ld	s10,72(a0)
  sz = PGROUNDUP(sz);
    80004ff6:	6785                	lui	a5,0x1
    80004ff8:	17fd                	addi	a5,a5,-1
    80004ffa:	993e                	add	s2,s2,a5
    80004ffc:	757d                	lui	a0,0xfffff
    80004ffe:	00a977b3          	and	a5,s2,a0
    80005002:	e0f43423          	sd	a5,-504(s0)
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE)) == 0)
    80005006:	6609                	lui	a2,0x2
    80005008:	963e                	add	a2,a2,a5
    8000500a:	85be                	mv	a1,a5
    8000500c:	855e                	mv	a0,s7
    8000500e:	ffffc097          	auipc	ra,0xffffc
    80005012:	484080e7          	jalr	1156(ra) # 80001492 <uvmalloc>
    80005016:	8b2a                	mv	s6,a0
  ip = 0;
    80005018:	4481                	li	s1,0
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE)) == 0)
    8000501a:	16050263          	beqz	a0,8000517e <exec+0x2f2>
  uvmclear(pagetable, sz-2*PGSIZE);
    8000501e:	75f9                	lui	a1,0xffffe
    80005020:	95aa                	add	a1,a1,a0
    80005022:	855e                	mv	a0,s7
    80005024:	ffffc097          	auipc	ra,0xffffc
    80005028:	68c080e7          	jalr	1676(ra) # 800016b0 <uvmclear>
  stackbase = sp - PGSIZE;
    8000502c:	7c7d                	lui	s8,0xfffff
    8000502e:	9c5a                	add	s8,s8,s6
  for(argc = 0; argv[argc]; argc++) {
    80005030:	e0043783          	ld	a5,-512(s0)
    80005034:	6388                	ld	a0,0(a5)
    80005036:	c535                	beqz	a0,800050a2 <exec+0x216>
    80005038:	e8840993          	addi	s3,s0,-376
    8000503c:	f8840c93          	addi	s9,s0,-120
  sp = sz;
    80005040:	895a                	mv	s2,s6
    sp -= strlen(argv[argc]) + 1;
    80005042:	ffffc097          	auipc	ra,0xffffc
    80005046:	e52080e7          	jalr	-430(ra) # 80000e94 <strlen>
    8000504a:	2505                	addiw	a0,a0,1
    8000504c:	40a90933          	sub	s2,s2,a0
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80005050:	ff097913          	andi	s2,s2,-16
    if(sp < stackbase)
    80005054:	15896963          	bltu	s2,s8,800051a6 <exec+0x31a>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80005058:	e0043d83          	ld	s11,-512(s0)
    8000505c:	000dba03          	ld	s4,0(s11)
    80005060:	8552                	mv	a0,s4
    80005062:	ffffc097          	auipc	ra,0xffffc
    80005066:	e32080e7          	jalr	-462(ra) # 80000e94 <strlen>
    8000506a:	0015069b          	addiw	a3,a0,1
    8000506e:	8652                	mv	a2,s4
    80005070:	85ca                	mv	a1,s2
    80005072:	855e                	mv	a0,s7
    80005074:	ffffc097          	auipc	ra,0xffffc
    80005078:	66e080e7          	jalr	1646(ra) # 800016e2 <copyout>
    8000507c:	12054963          	bltz	a0,800051ae <exec+0x322>
    ustack[argc] = sp;
    80005080:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80005084:	0485                	addi	s1,s1,1
    80005086:	008d8793          	addi	a5,s11,8
    8000508a:	e0f43023          	sd	a5,-512(s0)
    8000508e:	008db503          	ld	a0,8(s11)
    80005092:	c911                	beqz	a0,800050a6 <exec+0x21a>
    if(argc >= MAXARG)
    80005094:	09a1                	addi	s3,s3,8
    80005096:	fb3c96e3          	bne	s9,s3,80005042 <exec+0x1b6>
  sz = sz1;
    8000509a:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    8000509e:	4481                	li	s1,0
    800050a0:	a8f9                	j	8000517e <exec+0x2f2>
  sp = sz;
    800050a2:	895a                	mv	s2,s6
  for(argc = 0; argv[argc]; argc++) {
    800050a4:	4481                	li	s1,0
  ustack[argc] = 0;
    800050a6:	00349793          	slli	a5,s1,0x3
    800050aa:	f9040713          	addi	a4,s0,-112
    800050ae:	97ba                	add	a5,a5,a4
    800050b0:	ee07bc23          	sd	zero,-264(a5) # ef8 <_entry-0x7ffff108>
  sp -= (argc+1) * sizeof(uint64);
    800050b4:	00148693          	addi	a3,s1,1
    800050b8:	068e                	slli	a3,a3,0x3
    800050ba:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    800050be:	ff097913          	andi	s2,s2,-16
  if(sp < stackbase)
    800050c2:	01897663          	bgeu	s2,s8,800050ce <exec+0x242>
  sz = sz1;
    800050c6:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    800050ca:	4481                	li	s1,0
    800050cc:	a84d                	j	8000517e <exec+0x2f2>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    800050ce:	e8840613          	addi	a2,s0,-376
    800050d2:	85ca                	mv	a1,s2
    800050d4:	855e                	mv	a0,s7
    800050d6:	ffffc097          	auipc	ra,0xffffc
    800050da:	60c080e7          	jalr	1548(ra) # 800016e2 <copyout>
    800050de:	0c054c63          	bltz	a0,800051b6 <exec+0x32a>
  p->trapframe->a1 = sp;
    800050e2:	060ab783          	ld	a5,96(s5)
    800050e6:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    800050ea:	df843783          	ld	a5,-520(s0)
    800050ee:	0007c703          	lbu	a4,0(a5)
    800050f2:	cf11                	beqz	a4,8000510e <exec+0x282>
    800050f4:	0785                	addi	a5,a5,1
    if(*s == '/')
    800050f6:	02f00693          	li	a3,47
    800050fa:	a029                	j	80005104 <exec+0x278>
  for(last=s=path; *s; s++)
    800050fc:	0785                	addi	a5,a5,1
    800050fe:	fff7c703          	lbu	a4,-1(a5)
    80005102:	c711                	beqz	a4,8000510e <exec+0x282>
    if(*s == '/')
    80005104:	fed71ce3          	bne	a4,a3,800050fc <exec+0x270>
      last = s+1;
    80005108:	def43c23          	sd	a5,-520(s0)
    8000510c:	bfc5                	j	800050fc <exec+0x270>
  safestrcpy(p->name, last, sizeof(p->name));
    8000510e:	4641                	li	a2,16
    80005110:	df843583          	ld	a1,-520(s0)
    80005114:	160a8513          	addi	a0,s5,352
    80005118:	ffffc097          	auipc	ra,0xffffc
    8000511c:	d4a080e7          	jalr	-694(ra) # 80000e62 <safestrcpy>
  oldpagetable = p->pagetable;
    80005120:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    80005124:	057ab823          	sd	s7,80(s5)
  p->sz = sz;
    80005128:	056ab423          	sd	s6,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    8000512c:	060ab783          	ld	a5,96(s5)
    80005130:	e6043703          	ld	a4,-416(s0)
    80005134:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80005136:	060ab783          	ld	a5,96(s5)
    8000513a:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    8000513e:	85ea                	mv	a1,s10
    80005140:	ffffd097          	auipc	ra,0xffffd
    80005144:	bba080e7          	jalr	-1094(ra) # 80001cfa <proc_freepagetable>
  u2kvmcopy(p->pagetable, p->kernel_pagetable, 0, sz);
    80005148:	86da                	mv	a3,s6
    8000514a:	4601                	li	a2,0
    8000514c:	058ab583          	ld	a1,88(s5)
    80005150:	050ab503          	ld	a0,80(s5)
    80005154:	ffffd097          	auipc	ra,0xffffd
    80005158:	86a080e7          	jalr	-1942(ra) # 800019be <u2kvmcopy>
  if(p->pid==1) vmprint(p->pagetable);
    8000515c:	038aa703          	lw	a4,56(s5)
    80005160:	4785                	li	a5,1
    80005162:	00f70563          	beq	a4,a5,8000516c <exec+0x2e0>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80005166:	0004851b          	sext.w	a0,s1
    8000516a:	bb6d                	j	80004f24 <exec+0x98>
  if(p->pid==1) vmprint(p->pagetable);
    8000516c:	050ab503          	ld	a0,80(s5)
    80005170:	ffffc097          	auipc	ra,0xffffc
    80005174:	6f8080e7          	jalr	1784(ra) # 80001868 <vmprint>
    80005178:	b7fd                	j	80005166 <exec+0x2da>
    8000517a:	e1243423          	sd	s2,-504(s0)
    proc_freepagetable(pagetable, sz);
    8000517e:	e0843583          	ld	a1,-504(s0)
    80005182:	855e                	mv	a0,s7
    80005184:	ffffd097          	auipc	ra,0xffffd
    80005188:	b76080e7          	jalr	-1162(ra) # 80001cfa <proc_freepagetable>
  if(ip){
    8000518c:	d80492e3          	bnez	s1,80004f10 <exec+0x84>
  return -1;
    80005190:	557d                	li	a0,-1
    80005192:	bb49                	j	80004f24 <exec+0x98>
    80005194:	e1243423          	sd	s2,-504(s0)
    80005198:	b7dd                	j	8000517e <exec+0x2f2>
    8000519a:	e1243423          	sd	s2,-504(s0)
    8000519e:	b7c5                	j	8000517e <exec+0x2f2>
    800051a0:	e1243423          	sd	s2,-504(s0)
    800051a4:	bfe9                	j	8000517e <exec+0x2f2>
  sz = sz1;
    800051a6:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    800051aa:	4481                	li	s1,0
    800051ac:	bfc9                	j	8000517e <exec+0x2f2>
  sz = sz1;
    800051ae:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    800051b2:	4481                	li	s1,0
    800051b4:	b7e9                	j	8000517e <exec+0x2f2>
  sz = sz1;
    800051b6:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    800051ba:	4481                	li	s1,0
    800051bc:	b7c9                	j	8000517e <exec+0x2f2>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz)) == 0)
    800051be:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800051c2:	2b05                	addiw	s6,s6,1
    800051c4:	0389899b          	addiw	s3,s3,56
    800051c8:	e8045783          	lhu	a5,-384(s0)
    800051cc:	e0fb55e3          	bge	s6,a5,80004fd6 <exec+0x14a>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    800051d0:	2981                	sext.w	s3,s3
    800051d2:	03800713          	li	a4,56
    800051d6:	86ce                	mv	a3,s3
    800051d8:	e1040613          	addi	a2,s0,-496
    800051dc:	4581                	li	a1,0
    800051de:	8526                	mv	a0,s1
    800051e0:	fffff097          	auipc	ra,0xfffff
    800051e4:	a22080e7          	jalr	-1502(ra) # 80003c02 <readi>
    800051e8:	03800793          	li	a5,56
    800051ec:	f8f517e3          	bne	a0,a5,8000517a <exec+0x2ee>
    if(ph.type != ELF_PROG_LOAD)
    800051f0:	e1042783          	lw	a5,-496(s0)
    800051f4:	4705                	li	a4,1
    800051f6:	fce796e3          	bne	a5,a4,800051c2 <exec+0x336>
    if(ph.memsz < ph.filesz)
    800051fa:	e3843603          	ld	a2,-456(s0)
    800051fe:	e3043783          	ld	a5,-464(s0)
    80005202:	f8f669e3          	bltu	a2,a5,80005194 <exec+0x308>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80005206:	e2043783          	ld	a5,-480(s0)
    8000520a:	963e                	add	a2,a2,a5
    8000520c:	f8f667e3          	bltu	a2,a5,8000519a <exec+0x30e>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz)) == 0)
    80005210:	85ca                	mv	a1,s2
    80005212:	855e                	mv	a0,s7
    80005214:	ffffc097          	auipc	ra,0xffffc
    80005218:	27e080e7          	jalr	638(ra) # 80001492 <uvmalloc>
    8000521c:	e0a43423          	sd	a0,-504(s0)
    80005220:	d141                	beqz	a0,800051a0 <exec+0x314>
    if(ph.vaddr % PGSIZE != 0)
    80005222:	e2043d03          	ld	s10,-480(s0)
    80005226:	df043783          	ld	a5,-528(s0)
    8000522a:	00fd77b3          	and	a5,s10,a5
    8000522e:	fba1                	bnez	a5,8000517e <exec+0x2f2>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80005230:	e1842d83          	lw	s11,-488(s0)
    80005234:	e3042c03          	lw	s8,-464(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80005238:	f80c03e3          	beqz	s8,800051be <exec+0x332>
    8000523c:	8a62                	mv	s4,s8
    8000523e:	4901                	li	s2,0
    80005240:	bb95                	j	80004fb4 <exec+0x128>

0000000080005242 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80005242:	7179                	addi	sp,sp,-48
    80005244:	f406                	sd	ra,40(sp)
    80005246:	f022                	sd	s0,32(sp)
    80005248:	ec26                	sd	s1,24(sp)
    8000524a:	e84a                	sd	s2,16(sp)
    8000524c:	1800                	addi	s0,sp,48
    8000524e:	892e                	mv	s2,a1
    80005250:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  if(argint(n, &fd) < 0)
    80005252:	fdc40593          	addi	a1,s0,-36
    80005256:	ffffe097          	auipc	ra,0xffffe
    8000525a:	b86080e7          	jalr	-1146(ra) # 80002ddc <argint>
    8000525e:	04054063          	bltz	a0,8000529e <argfd+0x5c>
    return -1;
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80005262:	fdc42703          	lw	a4,-36(s0)
    80005266:	47bd                	li	a5,15
    80005268:	02e7ed63          	bltu	a5,a4,800052a2 <argfd+0x60>
    8000526c:	ffffd097          	auipc	ra,0xffffd
    80005270:	92e080e7          	jalr	-1746(ra) # 80001b9a <myproc>
    80005274:	fdc42703          	lw	a4,-36(s0)
    80005278:	01a70793          	addi	a5,a4,26
    8000527c:	078e                	slli	a5,a5,0x3
    8000527e:	953e                	add	a0,a0,a5
    80005280:	651c                	ld	a5,8(a0)
    80005282:	c395                	beqz	a5,800052a6 <argfd+0x64>
    return -1;
  if(pfd)
    80005284:	00090463          	beqz	s2,8000528c <argfd+0x4a>
    *pfd = fd;
    80005288:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    8000528c:	4501                	li	a0,0
  if(pf)
    8000528e:	c091                	beqz	s1,80005292 <argfd+0x50>
    *pf = f;
    80005290:	e09c                	sd	a5,0(s1)
}
    80005292:	70a2                	ld	ra,40(sp)
    80005294:	7402                	ld	s0,32(sp)
    80005296:	64e2                	ld	s1,24(sp)
    80005298:	6942                	ld	s2,16(sp)
    8000529a:	6145                	addi	sp,sp,48
    8000529c:	8082                	ret
    return -1;
    8000529e:	557d                	li	a0,-1
    800052a0:	bfcd                	j	80005292 <argfd+0x50>
    return -1;
    800052a2:	557d                	li	a0,-1
    800052a4:	b7fd                	j	80005292 <argfd+0x50>
    800052a6:	557d                	li	a0,-1
    800052a8:	b7ed                	j	80005292 <argfd+0x50>

00000000800052aa <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    800052aa:	1101                	addi	sp,sp,-32
    800052ac:	ec06                	sd	ra,24(sp)
    800052ae:	e822                	sd	s0,16(sp)
    800052b0:	e426                	sd	s1,8(sp)
    800052b2:	1000                	addi	s0,sp,32
    800052b4:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    800052b6:	ffffd097          	auipc	ra,0xffffd
    800052ba:	8e4080e7          	jalr	-1820(ra) # 80001b9a <myproc>
    800052be:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    800052c0:	0d850793          	addi	a5,a0,216 # fffffffffffff0d8 <end+0xffffffff7ffd80b8>
    800052c4:	4501                	li	a0,0
    800052c6:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    800052c8:	6398                	ld	a4,0(a5)
    800052ca:	cb19                	beqz	a4,800052e0 <fdalloc+0x36>
  for(fd = 0; fd < NOFILE; fd++){
    800052cc:	2505                	addiw	a0,a0,1
    800052ce:	07a1                	addi	a5,a5,8
    800052d0:	fed51ce3          	bne	a0,a3,800052c8 <fdalloc+0x1e>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    800052d4:	557d                	li	a0,-1
}
    800052d6:	60e2                	ld	ra,24(sp)
    800052d8:	6442                	ld	s0,16(sp)
    800052da:	64a2                	ld	s1,8(sp)
    800052dc:	6105                	addi	sp,sp,32
    800052de:	8082                	ret
      p->ofile[fd] = f;
    800052e0:	01a50793          	addi	a5,a0,26
    800052e4:	078e                	slli	a5,a5,0x3
    800052e6:	963e                	add	a2,a2,a5
    800052e8:	e604                	sd	s1,8(a2)
      return fd;
    800052ea:	b7f5                	j	800052d6 <fdalloc+0x2c>

00000000800052ec <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    800052ec:	715d                	addi	sp,sp,-80
    800052ee:	e486                	sd	ra,72(sp)
    800052f0:	e0a2                	sd	s0,64(sp)
    800052f2:	fc26                	sd	s1,56(sp)
    800052f4:	f84a                	sd	s2,48(sp)
    800052f6:	f44e                	sd	s3,40(sp)
    800052f8:	f052                	sd	s4,32(sp)
    800052fa:	ec56                	sd	s5,24(sp)
    800052fc:	0880                	addi	s0,sp,80
    800052fe:	89ae                	mv	s3,a1
    80005300:	8ab2                	mv	s5,a2
    80005302:	8a36                	mv	s4,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80005304:	fb040593          	addi	a1,s0,-80
    80005308:	fffff097          	auipc	ra,0xfffff
    8000530c:	e14080e7          	jalr	-492(ra) # 8000411c <nameiparent>
    80005310:	892a                	mv	s2,a0
    80005312:	12050f63          	beqz	a0,80005450 <create+0x164>
    return 0;

  ilock(dp);
    80005316:	ffffe097          	auipc	ra,0xffffe
    8000531a:	638080e7          	jalr	1592(ra) # 8000394e <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    8000531e:	4601                	li	a2,0
    80005320:	fb040593          	addi	a1,s0,-80
    80005324:	854a                	mv	a0,s2
    80005326:	fffff097          	auipc	ra,0xfffff
    8000532a:	b06080e7          	jalr	-1274(ra) # 80003e2c <dirlookup>
    8000532e:	84aa                	mv	s1,a0
    80005330:	c921                	beqz	a0,80005380 <create+0x94>
    iunlockput(dp);
    80005332:	854a                	mv	a0,s2
    80005334:	fffff097          	auipc	ra,0xfffff
    80005338:	87c080e7          	jalr	-1924(ra) # 80003bb0 <iunlockput>
    ilock(ip);
    8000533c:	8526                	mv	a0,s1
    8000533e:	ffffe097          	auipc	ra,0xffffe
    80005342:	610080e7          	jalr	1552(ra) # 8000394e <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80005346:	2981                	sext.w	s3,s3
    80005348:	4789                	li	a5,2
    8000534a:	02f99463          	bne	s3,a5,80005372 <create+0x86>
    8000534e:	0444d783          	lhu	a5,68(s1)
    80005352:	37f9                	addiw	a5,a5,-2
    80005354:	17c2                	slli	a5,a5,0x30
    80005356:	93c1                	srli	a5,a5,0x30
    80005358:	4705                	li	a4,1
    8000535a:	00f76c63          	bltu	a4,a5,80005372 <create+0x86>
    panic("create: dirlink");

  iunlockput(dp);

  return ip;
}
    8000535e:	8526                	mv	a0,s1
    80005360:	60a6                	ld	ra,72(sp)
    80005362:	6406                	ld	s0,64(sp)
    80005364:	74e2                	ld	s1,56(sp)
    80005366:	7942                	ld	s2,48(sp)
    80005368:	79a2                	ld	s3,40(sp)
    8000536a:	7a02                	ld	s4,32(sp)
    8000536c:	6ae2                	ld	s5,24(sp)
    8000536e:	6161                	addi	sp,sp,80
    80005370:	8082                	ret
    iunlockput(ip);
    80005372:	8526                	mv	a0,s1
    80005374:	fffff097          	auipc	ra,0xfffff
    80005378:	83c080e7          	jalr	-1988(ra) # 80003bb0 <iunlockput>
    return 0;
    8000537c:	4481                	li	s1,0
    8000537e:	b7c5                	j	8000535e <create+0x72>
  if((ip = ialloc(dp->dev, type)) == 0)
    80005380:	85ce                	mv	a1,s3
    80005382:	00092503          	lw	a0,0(s2)
    80005386:	ffffe097          	auipc	ra,0xffffe
    8000538a:	430080e7          	jalr	1072(ra) # 800037b6 <ialloc>
    8000538e:	84aa                	mv	s1,a0
    80005390:	c529                	beqz	a0,800053da <create+0xee>
  ilock(ip);
    80005392:	ffffe097          	auipc	ra,0xffffe
    80005396:	5bc080e7          	jalr	1468(ra) # 8000394e <ilock>
  ip->major = major;
    8000539a:	05549323          	sh	s5,70(s1)
  ip->minor = minor;
    8000539e:	05449423          	sh	s4,72(s1)
  ip->nlink = 1;
    800053a2:	4785                	li	a5,1
    800053a4:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800053a8:	8526                	mv	a0,s1
    800053aa:	ffffe097          	auipc	ra,0xffffe
    800053ae:	4da080e7          	jalr	1242(ra) # 80003884 <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    800053b2:	2981                	sext.w	s3,s3
    800053b4:	4785                	li	a5,1
    800053b6:	02f98a63          	beq	s3,a5,800053ea <create+0xfe>
  if(dirlink(dp, name, ip->inum) < 0)
    800053ba:	40d0                	lw	a2,4(s1)
    800053bc:	fb040593          	addi	a1,s0,-80
    800053c0:	854a                	mv	a0,s2
    800053c2:	fffff097          	auipc	ra,0xfffff
    800053c6:	c7a080e7          	jalr	-902(ra) # 8000403c <dirlink>
    800053ca:	06054b63          	bltz	a0,80005440 <create+0x154>
  iunlockput(dp);
    800053ce:	854a                	mv	a0,s2
    800053d0:	ffffe097          	auipc	ra,0xffffe
    800053d4:	7e0080e7          	jalr	2016(ra) # 80003bb0 <iunlockput>
  return ip;
    800053d8:	b759                	j	8000535e <create+0x72>
    panic("create: ialloc");
    800053da:	00003517          	auipc	a0,0x3
    800053de:	38650513          	addi	a0,a0,902 # 80008760 <syscalls+0x2b0>
    800053e2:	ffffb097          	auipc	ra,0xffffb
    800053e6:	166080e7          	jalr	358(ra) # 80000548 <panic>
    dp->nlink++;  // for ".."
    800053ea:	04a95783          	lhu	a5,74(s2)
    800053ee:	2785                	addiw	a5,a5,1
    800053f0:	04f91523          	sh	a5,74(s2)
    iupdate(dp);
    800053f4:	854a                	mv	a0,s2
    800053f6:	ffffe097          	auipc	ra,0xffffe
    800053fa:	48e080e7          	jalr	1166(ra) # 80003884 <iupdate>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    800053fe:	40d0                	lw	a2,4(s1)
    80005400:	00003597          	auipc	a1,0x3
    80005404:	37058593          	addi	a1,a1,880 # 80008770 <syscalls+0x2c0>
    80005408:	8526                	mv	a0,s1
    8000540a:	fffff097          	auipc	ra,0xfffff
    8000540e:	c32080e7          	jalr	-974(ra) # 8000403c <dirlink>
    80005412:	00054f63          	bltz	a0,80005430 <create+0x144>
    80005416:	00492603          	lw	a2,4(s2)
    8000541a:	00003597          	auipc	a1,0x3
    8000541e:	db658593          	addi	a1,a1,-586 # 800081d0 <digits+0x190>
    80005422:	8526                	mv	a0,s1
    80005424:	fffff097          	auipc	ra,0xfffff
    80005428:	c18080e7          	jalr	-1000(ra) # 8000403c <dirlink>
    8000542c:	f80557e3          	bgez	a0,800053ba <create+0xce>
      panic("create dots");
    80005430:	00003517          	auipc	a0,0x3
    80005434:	34850513          	addi	a0,a0,840 # 80008778 <syscalls+0x2c8>
    80005438:	ffffb097          	auipc	ra,0xffffb
    8000543c:	110080e7          	jalr	272(ra) # 80000548 <panic>
    panic("create: dirlink");
    80005440:	00003517          	auipc	a0,0x3
    80005444:	34850513          	addi	a0,a0,840 # 80008788 <syscalls+0x2d8>
    80005448:	ffffb097          	auipc	ra,0xffffb
    8000544c:	100080e7          	jalr	256(ra) # 80000548 <panic>
    return 0;
    80005450:	84aa                	mv	s1,a0
    80005452:	b731                	j	8000535e <create+0x72>

0000000080005454 <sys_dup>:
{
    80005454:	7179                	addi	sp,sp,-48
    80005456:	f406                	sd	ra,40(sp)
    80005458:	f022                	sd	s0,32(sp)
    8000545a:	ec26                	sd	s1,24(sp)
    8000545c:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    8000545e:	fd840613          	addi	a2,s0,-40
    80005462:	4581                	li	a1,0
    80005464:	4501                	li	a0,0
    80005466:	00000097          	auipc	ra,0x0
    8000546a:	ddc080e7          	jalr	-548(ra) # 80005242 <argfd>
    return -1;
    8000546e:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80005470:	02054363          	bltz	a0,80005496 <sys_dup+0x42>
  if((fd=fdalloc(f)) < 0)
    80005474:	fd843503          	ld	a0,-40(s0)
    80005478:	00000097          	auipc	ra,0x0
    8000547c:	e32080e7          	jalr	-462(ra) # 800052aa <fdalloc>
    80005480:	84aa                	mv	s1,a0
    return -1;
    80005482:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80005484:	00054963          	bltz	a0,80005496 <sys_dup+0x42>
  filedup(f);
    80005488:	fd843503          	ld	a0,-40(s0)
    8000548c:	fffff097          	auipc	ra,0xfffff
    80005490:	2fe080e7          	jalr	766(ra) # 8000478a <filedup>
  return fd;
    80005494:	87a6                	mv	a5,s1
}
    80005496:	853e                	mv	a0,a5
    80005498:	70a2                	ld	ra,40(sp)
    8000549a:	7402                	ld	s0,32(sp)
    8000549c:	64e2                	ld	s1,24(sp)
    8000549e:	6145                	addi	sp,sp,48
    800054a0:	8082                	ret

00000000800054a2 <sys_read>:
{
    800054a2:	7179                	addi	sp,sp,-48
    800054a4:	f406                	sd	ra,40(sp)
    800054a6:	f022                	sd	s0,32(sp)
    800054a8:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800054aa:	fe840613          	addi	a2,s0,-24
    800054ae:	4581                	li	a1,0
    800054b0:	4501                	li	a0,0
    800054b2:	00000097          	auipc	ra,0x0
    800054b6:	d90080e7          	jalr	-624(ra) # 80005242 <argfd>
    return -1;
    800054ba:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800054bc:	04054163          	bltz	a0,800054fe <sys_read+0x5c>
    800054c0:	fe440593          	addi	a1,s0,-28
    800054c4:	4509                	li	a0,2
    800054c6:	ffffe097          	auipc	ra,0xffffe
    800054ca:	916080e7          	jalr	-1770(ra) # 80002ddc <argint>
    return -1;
    800054ce:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800054d0:	02054763          	bltz	a0,800054fe <sys_read+0x5c>
    800054d4:	fd840593          	addi	a1,s0,-40
    800054d8:	4505                	li	a0,1
    800054da:	ffffe097          	auipc	ra,0xffffe
    800054de:	924080e7          	jalr	-1756(ra) # 80002dfe <argaddr>
    return -1;
    800054e2:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800054e4:	00054d63          	bltz	a0,800054fe <sys_read+0x5c>
  return fileread(f, p, n);
    800054e8:	fe442603          	lw	a2,-28(s0)
    800054ec:	fd843583          	ld	a1,-40(s0)
    800054f0:	fe843503          	ld	a0,-24(s0)
    800054f4:	fffff097          	auipc	ra,0xfffff
    800054f8:	422080e7          	jalr	1058(ra) # 80004916 <fileread>
    800054fc:	87aa                	mv	a5,a0
}
    800054fe:	853e                	mv	a0,a5
    80005500:	70a2                	ld	ra,40(sp)
    80005502:	7402                	ld	s0,32(sp)
    80005504:	6145                	addi	sp,sp,48
    80005506:	8082                	ret

0000000080005508 <sys_write>:
{
    80005508:	7179                	addi	sp,sp,-48
    8000550a:	f406                	sd	ra,40(sp)
    8000550c:	f022                	sd	s0,32(sp)
    8000550e:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80005510:	fe840613          	addi	a2,s0,-24
    80005514:	4581                	li	a1,0
    80005516:	4501                	li	a0,0
    80005518:	00000097          	auipc	ra,0x0
    8000551c:	d2a080e7          	jalr	-726(ra) # 80005242 <argfd>
    return -1;
    80005520:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80005522:	04054163          	bltz	a0,80005564 <sys_write+0x5c>
    80005526:	fe440593          	addi	a1,s0,-28
    8000552a:	4509                	li	a0,2
    8000552c:	ffffe097          	auipc	ra,0xffffe
    80005530:	8b0080e7          	jalr	-1872(ra) # 80002ddc <argint>
    return -1;
    80005534:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80005536:	02054763          	bltz	a0,80005564 <sys_write+0x5c>
    8000553a:	fd840593          	addi	a1,s0,-40
    8000553e:	4505                	li	a0,1
    80005540:	ffffe097          	auipc	ra,0xffffe
    80005544:	8be080e7          	jalr	-1858(ra) # 80002dfe <argaddr>
    return -1;
    80005548:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    8000554a:	00054d63          	bltz	a0,80005564 <sys_write+0x5c>
  return filewrite(f, p, n);
    8000554e:	fe442603          	lw	a2,-28(s0)
    80005552:	fd843583          	ld	a1,-40(s0)
    80005556:	fe843503          	ld	a0,-24(s0)
    8000555a:	fffff097          	auipc	ra,0xfffff
    8000555e:	47e080e7          	jalr	1150(ra) # 800049d8 <filewrite>
    80005562:	87aa                	mv	a5,a0
}
    80005564:	853e                	mv	a0,a5
    80005566:	70a2                	ld	ra,40(sp)
    80005568:	7402                	ld	s0,32(sp)
    8000556a:	6145                	addi	sp,sp,48
    8000556c:	8082                	ret

000000008000556e <sys_close>:
{
    8000556e:	1101                	addi	sp,sp,-32
    80005570:	ec06                	sd	ra,24(sp)
    80005572:	e822                	sd	s0,16(sp)
    80005574:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80005576:	fe040613          	addi	a2,s0,-32
    8000557a:	fec40593          	addi	a1,s0,-20
    8000557e:	4501                	li	a0,0
    80005580:	00000097          	auipc	ra,0x0
    80005584:	cc2080e7          	jalr	-830(ra) # 80005242 <argfd>
    return -1;
    80005588:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    8000558a:	02054463          	bltz	a0,800055b2 <sys_close+0x44>
  myproc()->ofile[fd] = 0;
    8000558e:	ffffc097          	auipc	ra,0xffffc
    80005592:	60c080e7          	jalr	1548(ra) # 80001b9a <myproc>
    80005596:	fec42783          	lw	a5,-20(s0)
    8000559a:	07e9                	addi	a5,a5,26
    8000559c:	078e                	slli	a5,a5,0x3
    8000559e:	97aa                	add	a5,a5,a0
    800055a0:	0007b423          	sd	zero,8(a5)
  fileclose(f);
    800055a4:	fe043503          	ld	a0,-32(s0)
    800055a8:	fffff097          	auipc	ra,0xfffff
    800055ac:	234080e7          	jalr	564(ra) # 800047dc <fileclose>
  return 0;
    800055b0:	4781                	li	a5,0
}
    800055b2:	853e                	mv	a0,a5
    800055b4:	60e2                	ld	ra,24(sp)
    800055b6:	6442                	ld	s0,16(sp)
    800055b8:	6105                	addi	sp,sp,32
    800055ba:	8082                	ret

00000000800055bc <sys_fstat>:
{
    800055bc:	1101                	addi	sp,sp,-32
    800055be:	ec06                	sd	ra,24(sp)
    800055c0:	e822                	sd	s0,16(sp)
    800055c2:	1000                	addi	s0,sp,32
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    800055c4:	fe840613          	addi	a2,s0,-24
    800055c8:	4581                	li	a1,0
    800055ca:	4501                	li	a0,0
    800055cc:	00000097          	auipc	ra,0x0
    800055d0:	c76080e7          	jalr	-906(ra) # 80005242 <argfd>
    return -1;
    800055d4:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    800055d6:	02054563          	bltz	a0,80005600 <sys_fstat+0x44>
    800055da:	fe040593          	addi	a1,s0,-32
    800055de:	4505                	li	a0,1
    800055e0:	ffffe097          	auipc	ra,0xffffe
    800055e4:	81e080e7          	jalr	-2018(ra) # 80002dfe <argaddr>
    return -1;
    800055e8:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    800055ea:	00054b63          	bltz	a0,80005600 <sys_fstat+0x44>
  return filestat(f, st);
    800055ee:	fe043583          	ld	a1,-32(s0)
    800055f2:	fe843503          	ld	a0,-24(s0)
    800055f6:	fffff097          	auipc	ra,0xfffff
    800055fa:	2ae080e7          	jalr	686(ra) # 800048a4 <filestat>
    800055fe:	87aa                	mv	a5,a0
}
    80005600:	853e                	mv	a0,a5
    80005602:	60e2                	ld	ra,24(sp)
    80005604:	6442                	ld	s0,16(sp)
    80005606:	6105                	addi	sp,sp,32
    80005608:	8082                	ret

000000008000560a <sys_link>:
{
    8000560a:	7169                	addi	sp,sp,-304
    8000560c:	f606                	sd	ra,296(sp)
    8000560e:	f222                	sd	s0,288(sp)
    80005610:	ee26                	sd	s1,280(sp)
    80005612:	ea4a                	sd	s2,272(sp)
    80005614:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005616:	08000613          	li	a2,128
    8000561a:	ed040593          	addi	a1,s0,-304
    8000561e:	4501                	li	a0,0
    80005620:	ffffe097          	auipc	ra,0xffffe
    80005624:	800080e7          	jalr	-2048(ra) # 80002e20 <argstr>
    return -1;
    80005628:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000562a:	10054e63          	bltz	a0,80005746 <sys_link+0x13c>
    8000562e:	08000613          	li	a2,128
    80005632:	f5040593          	addi	a1,s0,-176
    80005636:	4505                	li	a0,1
    80005638:	ffffd097          	auipc	ra,0xffffd
    8000563c:	7e8080e7          	jalr	2024(ra) # 80002e20 <argstr>
    return -1;
    80005640:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005642:	10054263          	bltz	a0,80005746 <sys_link+0x13c>
  begin_op();
    80005646:	fffff097          	auipc	ra,0xfffff
    8000564a:	cc4080e7          	jalr	-828(ra) # 8000430a <begin_op>
  if((ip = namei(old)) == 0){
    8000564e:	ed040513          	addi	a0,s0,-304
    80005652:	fffff097          	auipc	ra,0xfffff
    80005656:	aac080e7          	jalr	-1364(ra) # 800040fe <namei>
    8000565a:	84aa                	mv	s1,a0
    8000565c:	c551                	beqz	a0,800056e8 <sys_link+0xde>
  ilock(ip);
    8000565e:	ffffe097          	auipc	ra,0xffffe
    80005662:	2f0080e7          	jalr	752(ra) # 8000394e <ilock>
  if(ip->type == T_DIR){
    80005666:	04449703          	lh	a4,68(s1)
    8000566a:	4785                	li	a5,1
    8000566c:	08f70463          	beq	a4,a5,800056f4 <sys_link+0xea>
  ip->nlink++;
    80005670:	04a4d783          	lhu	a5,74(s1)
    80005674:	2785                	addiw	a5,a5,1
    80005676:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000567a:	8526                	mv	a0,s1
    8000567c:	ffffe097          	auipc	ra,0xffffe
    80005680:	208080e7          	jalr	520(ra) # 80003884 <iupdate>
  iunlock(ip);
    80005684:	8526                	mv	a0,s1
    80005686:	ffffe097          	auipc	ra,0xffffe
    8000568a:	38a080e7          	jalr	906(ra) # 80003a10 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    8000568e:	fd040593          	addi	a1,s0,-48
    80005692:	f5040513          	addi	a0,s0,-176
    80005696:	fffff097          	auipc	ra,0xfffff
    8000569a:	a86080e7          	jalr	-1402(ra) # 8000411c <nameiparent>
    8000569e:	892a                	mv	s2,a0
    800056a0:	c935                	beqz	a0,80005714 <sys_link+0x10a>
  ilock(dp);
    800056a2:	ffffe097          	auipc	ra,0xffffe
    800056a6:	2ac080e7          	jalr	684(ra) # 8000394e <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    800056aa:	00092703          	lw	a4,0(s2)
    800056ae:	409c                	lw	a5,0(s1)
    800056b0:	04f71d63          	bne	a4,a5,8000570a <sys_link+0x100>
    800056b4:	40d0                	lw	a2,4(s1)
    800056b6:	fd040593          	addi	a1,s0,-48
    800056ba:	854a                	mv	a0,s2
    800056bc:	fffff097          	auipc	ra,0xfffff
    800056c0:	980080e7          	jalr	-1664(ra) # 8000403c <dirlink>
    800056c4:	04054363          	bltz	a0,8000570a <sys_link+0x100>
  iunlockput(dp);
    800056c8:	854a                	mv	a0,s2
    800056ca:	ffffe097          	auipc	ra,0xffffe
    800056ce:	4e6080e7          	jalr	1254(ra) # 80003bb0 <iunlockput>
  iput(ip);
    800056d2:	8526                	mv	a0,s1
    800056d4:	ffffe097          	auipc	ra,0xffffe
    800056d8:	434080e7          	jalr	1076(ra) # 80003b08 <iput>
  end_op();
    800056dc:	fffff097          	auipc	ra,0xfffff
    800056e0:	cae080e7          	jalr	-850(ra) # 8000438a <end_op>
  return 0;
    800056e4:	4781                	li	a5,0
    800056e6:	a085                	j	80005746 <sys_link+0x13c>
    end_op();
    800056e8:	fffff097          	auipc	ra,0xfffff
    800056ec:	ca2080e7          	jalr	-862(ra) # 8000438a <end_op>
    return -1;
    800056f0:	57fd                	li	a5,-1
    800056f2:	a891                	j	80005746 <sys_link+0x13c>
    iunlockput(ip);
    800056f4:	8526                	mv	a0,s1
    800056f6:	ffffe097          	auipc	ra,0xffffe
    800056fa:	4ba080e7          	jalr	1210(ra) # 80003bb0 <iunlockput>
    end_op();
    800056fe:	fffff097          	auipc	ra,0xfffff
    80005702:	c8c080e7          	jalr	-884(ra) # 8000438a <end_op>
    return -1;
    80005706:	57fd                	li	a5,-1
    80005708:	a83d                	j	80005746 <sys_link+0x13c>
    iunlockput(dp);
    8000570a:	854a                	mv	a0,s2
    8000570c:	ffffe097          	auipc	ra,0xffffe
    80005710:	4a4080e7          	jalr	1188(ra) # 80003bb0 <iunlockput>
  ilock(ip);
    80005714:	8526                	mv	a0,s1
    80005716:	ffffe097          	auipc	ra,0xffffe
    8000571a:	238080e7          	jalr	568(ra) # 8000394e <ilock>
  ip->nlink--;
    8000571e:	04a4d783          	lhu	a5,74(s1)
    80005722:	37fd                	addiw	a5,a5,-1
    80005724:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005728:	8526                	mv	a0,s1
    8000572a:	ffffe097          	auipc	ra,0xffffe
    8000572e:	15a080e7          	jalr	346(ra) # 80003884 <iupdate>
  iunlockput(ip);
    80005732:	8526                	mv	a0,s1
    80005734:	ffffe097          	auipc	ra,0xffffe
    80005738:	47c080e7          	jalr	1148(ra) # 80003bb0 <iunlockput>
  end_op();
    8000573c:	fffff097          	auipc	ra,0xfffff
    80005740:	c4e080e7          	jalr	-946(ra) # 8000438a <end_op>
  return -1;
    80005744:	57fd                	li	a5,-1
}
    80005746:	853e                	mv	a0,a5
    80005748:	70b2                	ld	ra,296(sp)
    8000574a:	7412                	ld	s0,288(sp)
    8000574c:	64f2                	ld	s1,280(sp)
    8000574e:	6952                	ld	s2,272(sp)
    80005750:	6155                	addi	sp,sp,304
    80005752:	8082                	ret

0000000080005754 <sys_unlink>:
{
    80005754:	7151                	addi	sp,sp,-240
    80005756:	f586                	sd	ra,232(sp)
    80005758:	f1a2                	sd	s0,224(sp)
    8000575a:	eda6                	sd	s1,216(sp)
    8000575c:	e9ca                	sd	s2,208(sp)
    8000575e:	e5ce                	sd	s3,200(sp)
    80005760:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80005762:	08000613          	li	a2,128
    80005766:	f3040593          	addi	a1,s0,-208
    8000576a:	4501                	li	a0,0
    8000576c:	ffffd097          	auipc	ra,0xffffd
    80005770:	6b4080e7          	jalr	1716(ra) # 80002e20 <argstr>
    80005774:	18054163          	bltz	a0,800058f6 <sys_unlink+0x1a2>
  begin_op();
    80005778:	fffff097          	auipc	ra,0xfffff
    8000577c:	b92080e7          	jalr	-1134(ra) # 8000430a <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80005780:	fb040593          	addi	a1,s0,-80
    80005784:	f3040513          	addi	a0,s0,-208
    80005788:	fffff097          	auipc	ra,0xfffff
    8000578c:	994080e7          	jalr	-1644(ra) # 8000411c <nameiparent>
    80005790:	84aa                	mv	s1,a0
    80005792:	c979                	beqz	a0,80005868 <sys_unlink+0x114>
  ilock(dp);
    80005794:	ffffe097          	auipc	ra,0xffffe
    80005798:	1ba080e7          	jalr	442(ra) # 8000394e <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    8000579c:	00003597          	auipc	a1,0x3
    800057a0:	fd458593          	addi	a1,a1,-44 # 80008770 <syscalls+0x2c0>
    800057a4:	fb040513          	addi	a0,s0,-80
    800057a8:	ffffe097          	auipc	ra,0xffffe
    800057ac:	66a080e7          	jalr	1642(ra) # 80003e12 <namecmp>
    800057b0:	14050a63          	beqz	a0,80005904 <sys_unlink+0x1b0>
    800057b4:	00003597          	auipc	a1,0x3
    800057b8:	a1c58593          	addi	a1,a1,-1508 # 800081d0 <digits+0x190>
    800057bc:	fb040513          	addi	a0,s0,-80
    800057c0:	ffffe097          	auipc	ra,0xffffe
    800057c4:	652080e7          	jalr	1618(ra) # 80003e12 <namecmp>
    800057c8:	12050e63          	beqz	a0,80005904 <sys_unlink+0x1b0>
  if((ip = dirlookup(dp, name, &off)) == 0)
    800057cc:	f2c40613          	addi	a2,s0,-212
    800057d0:	fb040593          	addi	a1,s0,-80
    800057d4:	8526                	mv	a0,s1
    800057d6:	ffffe097          	auipc	ra,0xffffe
    800057da:	656080e7          	jalr	1622(ra) # 80003e2c <dirlookup>
    800057de:	892a                	mv	s2,a0
    800057e0:	12050263          	beqz	a0,80005904 <sys_unlink+0x1b0>
  ilock(ip);
    800057e4:	ffffe097          	auipc	ra,0xffffe
    800057e8:	16a080e7          	jalr	362(ra) # 8000394e <ilock>
  if(ip->nlink < 1)
    800057ec:	04a91783          	lh	a5,74(s2)
    800057f0:	08f05263          	blez	a5,80005874 <sys_unlink+0x120>
  if(ip->type == T_DIR && !isdirempty(ip)){
    800057f4:	04491703          	lh	a4,68(s2)
    800057f8:	4785                	li	a5,1
    800057fa:	08f70563          	beq	a4,a5,80005884 <sys_unlink+0x130>
  memset(&de, 0, sizeof(de));
    800057fe:	4641                	li	a2,16
    80005800:	4581                	li	a1,0
    80005802:	fc040513          	addi	a0,s0,-64
    80005806:	ffffb097          	auipc	ra,0xffffb
    8000580a:	506080e7          	jalr	1286(ra) # 80000d0c <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000580e:	4741                	li	a4,16
    80005810:	f2c42683          	lw	a3,-212(s0)
    80005814:	fc040613          	addi	a2,s0,-64
    80005818:	4581                	li	a1,0
    8000581a:	8526                	mv	a0,s1
    8000581c:	ffffe097          	auipc	ra,0xffffe
    80005820:	4dc080e7          	jalr	1244(ra) # 80003cf8 <writei>
    80005824:	47c1                	li	a5,16
    80005826:	0af51563          	bne	a0,a5,800058d0 <sys_unlink+0x17c>
  if(ip->type == T_DIR){
    8000582a:	04491703          	lh	a4,68(s2)
    8000582e:	4785                	li	a5,1
    80005830:	0af70863          	beq	a4,a5,800058e0 <sys_unlink+0x18c>
  iunlockput(dp);
    80005834:	8526                	mv	a0,s1
    80005836:	ffffe097          	auipc	ra,0xffffe
    8000583a:	37a080e7          	jalr	890(ra) # 80003bb0 <iunlockput>
  ip->nlink--;
    8000583e:	04a95783          	lhu	a5,74(s2)
    80005842:	37fd                	addiw	a5,a5,-1
    80005844:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005848:	854a                	mv	a0,s2
    8000584a:	ffffe097          	auipc	ra,0xffffe
    8000584e:	03a080e7          	jalr	58(ra) # 80003884 <iupdate>
  iunlockput(ip);
    80005852:	854a                	mv	a0,s2
    80005854:	ffffe097          	auipc	ra,0xffffe
    80005858:	35c080e7          	jalr	860(ra) # 80003bb0 <iunlockput>
  end_op();
    8000585c:	fffff097          	auipc	ra,0xfffff
    80005860:	b2e080e7          	jalr	-1234(ra) # 8000438a <end_op>
  return 0;
    80005864:	4501                	li	a0,0
    80005866:	a84d                	j	80005918 <sys_unlink+0x1c4>
    end_op();
    80005868:	fffff097          	auipc	ra,0xfffff
    8000586c:	b22080e7          	jalr	-1246(ra) # 8000438a <end_op>
    return -1;
    80005870:	557d                	li	a0,-1
    80005872:	a05d                	j	80005918 <sys_unlink+0x1c4>
    panic("unlink: nlink < 1");
    80005874:	00003517          	auipc	a0,0x3
    80005878:	f2450513          	addi	a0,a0,-220 # 80008798 <syscalls+0x2e8>
    8000587c:	ffffb097          	auipc	ra,0xffffb
    80005880:	ccc080e7          	jalr	-820(ra) # 80000548 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005884:	04c92703          	lw	a4,76(s2)
    80005888:	02000793          	li	a5,32
    8000588c:	f6e7f9e3          	bgeu	a5,a4,800057fe <sys_unlink+0xaa>
    80005890:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005894:	4741                	li	a4,16
    80005896:	86ce                	mv	a3,s3
    80005898:	f1840613          	addi	a2,s0,-232
    8000589c:	4581                	li	a1,0
    8000589e:	854a                	mv	a0,s2
    800058a0:	ffffe097          	auipc	ra,0xffffe
    800058a4:	362080e7          	jalr	866(ra) # 80003c02 <readi>
    800058a8:	47c1                	li	a5,16
    800058aa:	00f51b63          	bne	a0,a5,800058c0 <sys_unlink+0x16c>
    if(de.inum != 0)
    800058ae:	f1845783          	lhu	a5,-232(s0)
    800058b2:	e7a1                	bnez	a5,800058fa <sys_unlink+0x1a6>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    800058b4:	29c1                	addiw	s3,s3,16
    800058b6:	04c92783          	lw	a5,76(s2)
    800058ba:	fcf9ede3          	bltu	s3,a5,80005894 <sys_unlink+0x140>
    800058be:	b781                	j	800057fe <sys_unlink+0xaa>
      panic("isdirempty: readi");
    800058c0:	00003517          	auipc	a0,0x3
    800058c4:	ef050513          	addi	a0,a0,-272 # 800087b0 <syscalls+0x300>
    800058c8:	ffffb097          	auipc	ra,0xffffb
    800058cc:	c80080e7          	jalr	-896(ra) # 80000548 <panic>
    panic("unlink: writei");
    800058d0:	00003517          	auipc	a0,0x3
    800058d4:	ef850513          	addi	a0,a0,-264 # 800087c8 <syscalls+0x318>
    800058d8:	ffffb097          	auipc	ra,0xffffb
    800058dc:	c70080e7          	jalr	-912(ra) # 80000548 <panic>
    dp->nlink--;
    800058e0:	04a4d783          	lhu	a5,74(s1)
    800058e4:	37fd                	addiw	a5,a5,-1
    800058e6:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800058ea:	8526                	mv	a0,s1
    800058ec:	ffffe097          	auipc	ra,0xffffe
    800058f0:	f98080e7          	jalr	-104(ra) # 80003884 <iupdate>
    800058f4:	b781                	j	80005834 <sys_unlink+0xe0>
    return -1;
    800058f6:	557d                	li	a0,-1
    800058f8:	a005                	j	80005918 <sys_unlink+0x1c4>
    iunlockput(ip);
    800058fa:	854a                	mv	a0,s2
    800058fc:	ffffe097          	auipc	ra,0xffffe
    80005900:	2b4080e7          	jalr	692(ra) # 80003bb0 <iunlockput>
  iunlockput(dp);
    80005904:	8526                	mv	a0,s1
    80005906:	ffffe097          	auipc	ra,0xffffe
    8000590a:	2aa080e7          	jalr	682(ra) # 80003bb0 <iunlockput>
  end_op();
    8000590e:	fffff097          	auipc	ra,0xfffff
    80005912:	a7c080e7          	jalr	-1412(ra) # 8000438a <end_op>
  return -1;
    80005916:	557d                	li	a0,-1
}
    80005918:	70ae                	ld	ra,232(sp)
    8000591a:	740e                	ld	s0,224(sp)
    8000591c:	64ee                	ld	s1,216(sp)
    8000591e:	694e                	ld	s2,208(sp)
    80005920:	69ae                	ld	s3,200(sp)
    80005922:	616d                	addi	sp,sp,240
    80005924:	8082                	ret

0000000080005926 <sys_open>:

uint64
sys_open(void)
{
    80005926:	7131                	addi	sp,sp,-192
    80005928:	fd06                	sd	ra,184(sp)
    8000592a:	f922                	sd	s0,176(sp)
    8000592c:	f526                	sd	s1,168(sp)
    8000592e:	f14a                	sd	s2,160(sp)
    80005930:	ed4e                	sd	s3,152(sp)
    80005932:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  if((n = argstr(0, path, MAXPATH)) < 0 || argint(1, &omode) < 0)
    80005934:	08000613          	li	a2,128
    80005938:	f5040593          	addi	a1,s0,-176
    8000593c:	4501                	li	a0,0
    8000593e:	ffffd097          	auipc	ra,0xffffd
    80005942:	4e2080e7          	jalr	1250(ra) # 80002e20 <argstr>
    return -1;
    80005946:	54fd                	li	s1,-1
  if((n = argstr(0, path, MAXPATH)) < 0 || argint(1, &omode) < 0)
    80005948:	0c054163          	bltz	a0,80005a0a <sys_open+0xe4>
    8000594c:	f4c40593          	addi	a1,s0,-180
    80005950:	4505                	li	a0,1
    80005952:	ffffd097          	auipc	ra,0xffffd
    80005956:	48a080e7          	jalr	1162(ra) # 80002ddc <argint>
    8000595a:	0a054863          	bltz	a0,80005a0a <sys_open+0xe4>

  begin_op();
    8000595e:	fffff097          	auipc	ra,0xfffff
    80005962:	9ac080e7          	jalr	-1620(ra) # 8000430a <begin_op>

  if(omode & O_CREATE){
    80005966:	f4c42783          	lw	a5,-180(s0)
    8000596a:	2007f793          	andi	a5,a5,512
    8000596e:	cbdd                	beqz	a5,80005a24 <sys_open+0xfe>
    ip = create(path, T_FILE, 0, 0);
    80005970:	4681                	li	a3,0
    80005972:	4601                	li	a2,0
    80005974:	4589                	li	a1,2
    80005976:	f5040513          	addi	a0,s0,-176
    8000597a:	00000097          	auipc	ra,0x0
    8000597e:	972080e7          	jalr	-1678(ra) # 800052ec <create>
    80005982:	892a                	mv	s2,a0
    if(ip == 0){
    80005984:	c959                	beqz	a0,80005a1a <sys_open+0xf4>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80005986:	04491703          	lh	a4,68(s2)
    8000598a:	478d                	li	a5,3
    8000598c:	00f71763          	bne	a4,a5,8000599a <sys_open+0x74>
    80005990:	04695703          	lhu	a4,70(s2)
    80005994:	47a5                	li	a5,9
    80005996:	0ce7ec63          	bltu	a5,a4,80005a6e <sys_open+0x148>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    8000599a:	fffff097          	auipc	ra,0xfffff
    8000599e:	d86080e7          	jalr	-634(ra) # 80004720 <filealloc>
    800059a2:	89aa                	mv	s3,a0
    800059a4:	10050263          	beqz	a0,80005aa8 <sys_open+0x182>
    800059a8:	00000097          	auipc	ra,0x0
    800059ac:	902080e7          	jalr	-1790(ra) # 800052aa <fdalloc>
    800059b0:	84aa                	mv	s1,a0
    800059b2:	0e054663          	bltz	a0,80005a9e <sys_open+0x178>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    800059b6:	04491703          	lh	a4,68(s2)
    800059ba:	478d                	li	a5,3
    800059bc:	0cf70463          	beq	a4,a5,80005a84 <sys_open+0x15e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    800059c0:	4789                	li	a5,2
    800059c2:	00f9a023          	sw	a5,0(s3)
    f->off = 0;
    800059c6:	0209a023          	sw	zero,32(s3)
  }
  f->ip = ip;
    800059ca:	0129bc23          	sd	s2,24(s3)
  f->readable = !(omode & O_WRONLY);
    800059ce:	f4c42783          	lw	a5,-180(s0)
    800059d2:	0017c713          	xori	a4,a5,1
    800059d6:	8b05                	andi	a4,a4,1
    800059d8:	00e98423          	sb	a4,8(s3)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    800059dc:	0037f713          	andi	a4,a5,3
    800059e0:	00e03733          	snez	a4,a4
    800059e4:	00e984a3          	sb	a4,9(s3)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    800059e8:	4007f793          	andi	a5,a5,1024
    800059ec:	c791                	beqz	a5,800059f8 <sys_open+0xd2>
    800059ee:	04491703          	lh	a4,68(s2)
    800059f2:	4789                	li	a5,2
    800059f4:	08f70f63          	beq	a4,a5,80005a92 <sys_open+0x16c>
    itrunc(ip);
  }

  iunlock(ip);
    800059f8:	854a                	mv	a0,s2
    800059fa:	ffffe097          	auipc	ra,0xffffe
    800059fe:	016080e7          	jalr	22(ra) # 80003a10 <iunlock>
  end_op();
    80005a02:	fffff097          	auipc	ra,0xfffff
    80005a06:	988080e7          	jalr	-1656(ra) # 8000438a <end_op>

  return fd;
}
    80005a0a:	8526                	mv	a0,s1
    80005a0c:	70ea                	ld	ra,184(sp)
    80005a0e:	744a                	ld	s0,176(sp)
    80005a10:	74aa                	ld	s1,168(sp)
    80005a12:	790a                	ld	s2,160(sp)
    80005a14:	69ea                	ld	s3,152(sp)
    80005a16:	6129                	addi	sp,sp,192
    80005a18:	8082                	ret
      end_op();
    80005a1a:	fffff097          	auipc	ra,0xfffff
    80005a1e:	970080e7          	jalr	-1680(ra) # 8000438a <end_op>
      return -1;
    80005a22:	b7e5                	j	80005a0a <sys_open+0xe4>
    if((ip = namei(path)) == 0){
    80005a24:	f5040513          	addi	a0,s0,-176
    80005a28:	ffffe097          	auipc	ra,0xffffe
    80005a2c:	6d6080e7          	jalr	1750(ra) # 800040fe <namei>
    80005a30:	892a                	mv	s2,a0
    80005a32:	c905                	beqz	a0,80005a62 <sys_open+0x13c>
    ilock(ip);
    80005a34:	ffffe097          	auipc	ra,0xffffe
    80005a38:	f1a080e7          	jalr	-230(ra) # 8000394e <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80005a3c:	04491703          	lh	a4,68(s2)
    80005a40:	4785                	li	a5,1
    80005a42:	f4f712e3          	bne	a4,a5,80005986 <sys_open+0x60>
    80005a46:	f4c42783          	lw	a5,-180(s0)
    80005a4a:	dba1                	beqz	a5,8000599a <sys_open+0x74>
      iunlockput(ip);
    80005a4c:	854a                	mv	a0,s2
    80005a4e:	ffffe097          	auipc	ra,0xffffe
    80005a52:	162080e7          	jalr	354(ra) # 80003bb0 <iunlockput>
      end_op();
    80005a56:	fffff097          	auipc	ra,0xfffff
    80005a5a:	934080e7          	jalr	-1740(ra) # 8000438a <end_op>
      return -1;
    80005a5e:	54fd                	li	s1,-1
    80005a60:	b76d                	j	80005a0a <sys_open+0xe4>
      end_op();
    80005a62:	fffff097          	auipc	ra,0xfffff
    80005a66:	928080e7          	jalr	-1752(ra) # 8000438a <end_op>
      return -1;
    80005a6a:	54fd                	li	s1,-1
    80005a6c:	bf79                	j	80005a0a <sys_open+0xe4>
    iunlockput(ip);
    80005a6e:	854a                	mv	a0,s2
    80005a70:	ffffe097          	auipc	ra,0xffffe
    80005a74:	140080e7          	jalr	320(ra) # 80003bb0 <iunlockput>
    end_op();
    80005a78:	fffff097          	auipc	ra,0xfffff
    80005a7c:	912080e7          	jalr	-1774(ra) # 8000438a <end_op>
    return -1;
    80005a80:	54fd                	li	s1,-1
    80005a82:	b761                	j	80005a0a <sys_open+0xe4>
    f->type = FD_DEVICE;
    80005a84:	00f9a023          	sw	a5,0(s3)
    f->major = ip->major;
    80005a88:	04691783          	lh	a5,70(s2)
    80005a8c:	02f99223          	sh	a5,36(s3)
    80005a90:	bf2d                	j	800059ca <sys_open+0xa4>
    itrunc(ip);
    80005a92:	854a                	mv	a0,s2
    80005a94:	ffffe097          	auipc	ra,0xffffe
    80005a98:	fc8080e7          	jalr	-56(ra) # 80003a5c <itrunc>
    80005a9c:	bfb1                	j	800059f8 <sys_open+0xd2>
      fileclose(f);
    80005a9e:	854e                	mv	a0,s3
    80005aa0:	fffff097          	auipc	ra,0xfffff
    80005aa4:	d3c080e7          	jalr	-708(ra) # 800047dc <fileclose>
    iunlockput(ip);
    80005aa8:	854a                	mv	a0,s2
    80005aaa:	ffffe097          	auipc	ra,0xffffe
    80005aae:	106080e7          	jalr	262(ra) # 80003bb0 <iunlockput>
    end_op();
    80005ab2:	fffff097          	auipc	ra,0xfffff
    80005ab6:	8d8080e7          	jalr	-1832(ra) # 8000438a <end_op>
    return -1;
    80005aba:	54fd                	li	s1,-1
    80005abc:	b7b9                	j	80005a0a <sys_open+0xe4>

0000000080005abe <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005abe:	7175                	addi	sp,sp,-144
    80005ac0:	e506                	sd	ra,136(sp)
    80005ac2:	e122                	sd	s0,128(sp)
    80005ac4:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80005ac6:	fffff097          	auipc	ra,0xfffff
    80005aca:	844080e7          	jalr	-1980(ra) # 8000430a <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80005ace:	08000613          	li	a2,128
    80005ad2:	f7040593          	addi	a1,s0,-144
    80005ad6:	4501                	li	a0,0
    80005ad8:	ffffd097          	auipc	ra,0xffffd
    80005adc:	348080e7          	jalr	840(ra) # 80002e20 <argstr>
    80005ae0:	02054963          	bltz	a0,80005b12 <sys_mkdir+0x54>
    80005ae4:	4681                	li	a3,0
    80005ae6:	4601                	li	a2,0
    80005ae8:	4585                	li	a1,1
    80005aea:	f7040513          	addi	a0,s0,-144
    80005aee:	fffff097          	auipc	ra,0xfffff
    80005af2:	7fe080e7          	jalr	2046(ra) # 800052ec <create>
    80005af6:	cd11                	beqz	a0,80005b12 <sys_mkdir+0x54>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005af8:	ffffe097          	auipc	ra,0xffffe
    80005afc:	0b8080e7          	jalr	184(ra) # 80003bb0 <iunlockput>
  end_op();
    80005b00:	fffff097          	auipc	ra,0xfffff
    80005b04:	88a080e7          	jalr	-1910(ra) # 8000438a <end_op>
  return 0;
    80005b08:	4501                	li	a0,0
}
    80005b0a:	60aa                	ld	ra,136(sp)
    80005b0c:	640a                	ld	s0,128(sp)
    80005b0e:	6149                	addi	sp,sp,144
    80005b10:	8082                	ret
    end_op();
    80005b12:	fffff097          	auipc	ra,0xfffff
    80005b16:	878080e7          	jalr	-1928(ra) # 8000438a <end_op>
    return -1;
    80005b1a:	557d                	li	a0,-1
    80005b1c:	b7fd                	j	80005b0a <sys_mkdir+0x4c>

0000000080005b1e <sys_mknod>:

uint64
sys_mknod(void)
{
    80005b1e:	7135                	addi	sp,sp,-160
    80005b20:	ed06                	sd	ra,152(sp)
    80005b22:	e922                	sd	s0,144(sp)
    80005b24:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005b26:	ffffe097          	auipc	ra,0xffffe
    80005b2a:	7e4080e7          	jalr	2020(ra) # 8000430a <begin_op>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80005b2e:	08000613          	li	a2,128
    80005b32:	f7040593          	addi	a1,s0,-144
    80005b36:	4501                	li	a0,0
    80005b38:	ffffd097          	auipc	ra,0xffffd
    80005b3c:	2e8080e7          	jalr	744(ra) # 80002e20 <argstr>
    80005b40:	04054a63          	bltz	a0,80005b94 <sys_mknod+0x76>
     argint(1, &major) < 0 ||
    80005b44:	f6c40593          	addi	a1,s0,-148
    80005b48:	4505                	li	a0,1
    80005b4a:	ffffd097          	auipc	ra,0xffffd
    80005b4e:	292080e7          	jalr	658(ra) # 80002ddc <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80005b52:	04054163          	bltz	a0,80005b94 <sys_mknod+0x76>
     argint(2, &minor) < 0 ||
    80005b56:	f6840593          	addi	a1,s0,-152
    80005b5a:	4509                	li	a0,2
    80005b5c:	ffffd097          	auipc	ra,0xffffd
    80005b60:	280080e7          	jalr	640(ra) # 80002ddc <argint>
     argint(1, &major) < 0 ||
    80005b64:	02054863          	bltz	a0,80005b94 <sys_mknod+0x76>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    80005b68:	f6841683          	lh	a3,-152(s0)
    80005b6c:	f6c41603          	lh	a2,-148(s0)
    80005b70:	458d                	li	a1,3
    80005b72:	f7040513          	addi	a0,s0,-144
    80005b76:	fffff097          	auipc	ra,0xfffff
    80005b7a:	776080e7          	jalr	1910(ra) # 800052ec <create>
     argint(2, &minor) < 0 ||
    80005b7e:	c919                	beqz	a0,80005b94 <sys_mknod+0x76>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005b80:	ffffe097          	auipc	ra,0xffffe
    80005b84:	030080e7          	jalr	48(ra) # 80003bb0 <iunlockput>
  end_op();
    80005b88:	fffff097          	auipc	ra,0xfffff
    80005b8c:	802080e7          	jalr	-2046(ra) # 8000438a <end_op>
  return 0;
    80005b90:	4501                	li	a0,0
    80005b92:	a031                	j	80005b9e <sys_mknod+0x80>
    end_op();
    80005b94:	ffffe097          	auipc	ra,0xffffe
    80005b98:	7f6080e7          	jalr	2038(ra) # 8000438a <end_op>
    return -1;
    80005b9c:	557d                	li	a0,-1
}
    80005b9e:	60ea                	ld	ra,152(sp)
    80005ba0:	644a                	ld	s0,144(sp)
    80005ba2:	610d                	addi	sp,sp,160
    80005ba4:	8082                	ret

0000000080005ba6 <sys_chdir>:

uint64
sys_chdir(void)
{
    80005ba6:	7135                	addi	sp,sp,-160
    80005ba8:	ed06                	sd	ra,152(sp)
    80005baa:	e922                	sd	s0,144(sp)
    80005bac:	e526                	sd	s1,136(sp)
    80005bae:	e14a                	sd	s2,128(sp)
    80005bb0:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005bb2:	ffffc097          	auipc	ra,0xffffc
    80005bb6:	fe8080e7          	jalr	-24(ra) # 80001b9a <myproc>
    80005bba:	892a                	mv	s2,a0
  
  begin_op();
    80005bbc:	ffffe097          	auipc	ra,0xffffe
    80005bc0:	74e080e7          	jalr	1870(ra) # 8000430a <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    80005bc4:	08000613          	li	a2,128
    80005bc8:	f6040593          	addi	a1,s0,-160
    80005bcc:	4501                	li	a0,0
    80005bce:	ffffd097          	auipc	ra,0xffffd
    80005bd2:	252080e7          	jalr	594(ra) # 80002e20 <argstr>
    80005bd6:	04054b63          	bltz	a0,80005c2c <sys_chdir+0x86>
    80005bda:	f6040513          	addi	a0,s0,-160
    80005bde:	ffffe097          	auipc	ra,0xffffe
    80005be2:	520080e7          	jalr	1312(ra) # 800040fe <namei>
    80005be6:	84aa                	mv	s1,a0
    80005be8:	c131                	beqz	a0,80005c2c <sys_chdir+0x86>
    end_op();
    return -1;
  }
  ilock(ip);
    80005bea:	ffffe097          	auipc	ra,0xffffe
    80005bee:	d64080e7          	jalr	-668(ra) # 8000394e <ilock>
  if(ip->type != T_DIR){
    80005bf2:	04449703          	lh	a4,68(s1)
    80005bf6:	4785                	li	a5,1
    80005bf8:	04f71063          	bne	a4,a5,80005c38 <sys_chdir+0x92>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005bfc:	8526                	mv	a0,s1
    80005bfe:	ffffe097          	auipc	ra,0xffffe
    80005c02:	e12080e7          	jalr	-494(ra) # 80003a10 <iunlock>
  iput(p->cwd);
    80005c06:	15893503          	ld	a0,344(s2)
    80005c0a:	ffffe097          	auipc	ra,0xffffe
    80005c0e:	efe080e7          	jalr	-258(ra) # 80003b08 <iput>
  end_op();
    80005c12:	ffffe097          	auipc	ra,0xffffe
    80005c16:	778080e7          	jalr	1912(ra) # 8000438a <end_op>
  p->cwd = ip;
    80005c1a:	14993c23          	sd	s1,344(s2)
  return 0;
    80005c1e:	4501                	li	a0,0
}
    80005c20:	60ea                	ld	ra,152(sp)
    80005c22:	644a                	ld	s0,144(sp)
    80005c24:	64aa                	ld	s1,136(sp)
    80005c26:	690a                	ld	s2,128(sp)
    80005c28:	610d                	addi	sp,sp,160
    80005c2a:	8082                	ret
    end_op();
    80005c2c:	ffffe097          	auipc	ra,0xffffe
    80005c30:	75e080e7          	jalr	1886(ra) # 8000438a <end_op>
    return -1;
    80005c34:	557d                	li	a0,-1
    80005c36:	b7ed                	j	80005c20 <sys_chdir+0x7a>
    iunlockput(ip);
    80005c38:	8526                	mv	a0,s1
    80005c3a:	ffffe097          	auipc	ra,0xffffe
    80005c3e:	f76080e7          	jalr	-138(ra) # 80003bb0 <iunlockput>
    end_op();
    80005c42:	ffffe097          	auipc	ra,0xffffe
    80005c46:	748080e7          	jalr	1864(ra) # 8000438a <end_op>
    return -1;
    80005c4a:	557d                	li	a0,-1
    80005c4c:	bfd1                	j	80005c20 <sys_chdir+0x7a>

0000000080005c4e <sys_exec>:

uint64
sys_exec(void)
{
    80005c4e:	7145                	addi	sp,sp,-464
    80005c50:	e786                	sd	ra,456(sp)
    80005c52:	e3a2                	sd	s0,448(sp)
    80005c54:	ff26                	sd	s1,440(sp)
    80005c56:	fb4a                	sd	s2,432(sp)
    80005c58:	f74e                	sd	s3,424(sp)
    80005c5a:	f352                	sd	s4,416(sp)
    80005c5c:	ef56                	sd	s5,408(sp)
    80005c5e:	0b80                	addi	s0,sp,464
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  if(argstr(0, path, MAXPATH) < 0 || argaddr(1, &uargv) < 0){
    80005c60:	08000613          	li	a2,128
    80005c64:	f4040593          	addi	a1,s0,-192
    80005c68:	4501                	li	a0,0
    80005c6a:	ffffd097          	auipc	ra,0xffffd
    80005c6e:	1b6080e7          	jalr	438(ra) # 80002e20 <argstr>
    return -1;
    80005c72:	597d                	li	s2,-1
  if(argstr(0, path, MAXPATH) < 0 || argaddr(1, &uargv) < 0){
    80005c74:	0c054a63          	bltz	a0,80005d48 <sys_exec+0xfa>
    80005c78:	e3840593          	addi	a1,s0,-456
    80005c7c:	4505                	li	a0,1
    80005c7e:	ffffd097          	auipc	ra,0xffffd
    80005c82:	180080e7          	jalr	384(ra) # 80002dfe <argaddr>
    80005c86:	0c054163          	bltz	a0,80005d48 <sys_exec+0xfa>
  }
  memset(argv, 0, sizeof(argv));
    80005c8a:	10000613          	li	a2,256
    80005c8e:	4581                	li	a1,0
    80005c90:	e4040513          	addi	a0,s0,-448
    80005c94:	ffffb097          	auipc	ra,0xffffb
    80005c98:	078080e7          	jalr	120(ra) # 80000d0c <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80005c9c:	e4040493          	addi	s1,s0,-448
  memset(argv, 0, sizeof(argv));
    80005ca0:	89a6                	mv	s3,s1
    80005ca2:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    80005ca4:	02000a13          	li	s4,32
    80005ca8:	00090a9b          	sext.w	s5,s2
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80005cac:	00391513          	slli	a0,s2,0x3
    80005cb0:	e3040593          	addi	a1,s0,-464
    80005cb4:	e3843783          	ld	a5,-456(s0)
    80005cb8:	953e                	add	a0,a0,a5
    80005cba:	ffffd097          	auipc	ra,0xffffd
    80005cbe:	088080e7          	jalr	136(ra) # 80002d42 <fetchaddr>
    80005cc2:	02054a63          	bltz	a0,80005cf6 <sys_exec+0xa8>
      goto bad;
    }
    if(uarg == 0){
    80005cc6:	e3043783          	ld	a5,-464(s0)
    80005cca:	c3b9                	beqz	a5,80005d10 <sys_exec+0xc2>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80005ccc:	ffffb097          	auipc	ra,0xffffb
    80005cd0:	e54080e7          	jalr	-428(ra) # 80000b20 <kalloc>
    80005cd4:	85aa                	mv	a1,a0
    80005cd6:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80005cda:	cd11                	beqz	a0,80005cf6 <sys_exec+0xa8>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005cdc:	6605                	lui	a2,0x1
    80005cde:	e3043503          	ld	a0,-464(s0)
    80005ce2:	ffffd097          	auipc	ra,0xffffd
    80005ce6:	0b2080e7          	jalr	178(ra) # 80002d94 <fetchstr>
    80005cea:	00054663          	bltz	a0,80005cf6 <sys_exec+0xa8>
    if(i >= NELEM(argv)){
    80005cee:	0905                	addi	s2,s2,1
    80005cf0:	09a1                	addi	s3,s3,8
    80005cf2:	fb491be3          	bne	s2,s4,80005ca8 <sys_exec+0x5a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005cf6:	10048913          	addi	s2,s1,256
    80005cfa:	6088                	ld	a0,0(s1)
    80005cfc:	c529                	beqz	a0,80005d46 <sys_exec+0xf8>
    kfree(argv[i]);
    80005cfe:	ffffb097          	auipc	ra,0xffffb
    80005d02:	d26080e7          	jalr	-730(ra) # 80000a24 <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005d06:	04a1                	addi	s1,s1,8
    80005d08:	ff2499e3          	bne	s1,s2,80005cfa <sys_exec+0xac>
  return -1;
    80005d0c:	597d                	li	s2,-1
    80005d0e:	a82d                	j	80005d48 <sys_exec+0xfa>
      argv[i] = 0;
    80005d10:	0a8e                	slli	s5,s5,0x3
    80005d12:	fc040793          	addi	a5,s0,-64
    80005d16:	9abe                	add	s5,s5,a5
    80005d18:	e80ab023          	sd	zero,-384(s5)
  int ret = exec(path, argv);
    80005d1c:	e4040593          	addi	a1,s0,-448
    80005d20:	f4040513          	addi	a0,s0,-192
    80005d24:	fffff097          	auipc	ra,0xfffff
    80005d28:	168080e7          	jalr	360(ra) # 80004e8c <exec>
    80005d2c:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005d2e:	10048993          	addi	s3,s1,256
    80005d32:	6088                	ld	a0,0(s1)
    80005d34:	c911                	beqz	a0,80005d48 <sys_exec+0xfa>
    kfree(argv[i]);
    80005d36:	ffffb097          	auipc	ra,0xffffb
    80005d3a:	cee080e7          	jalr	-786(ra) # 80000a24 <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005d3e:	04a1                	addi	s1,s1,8
    80005d40:	ff3499e3          	bne	s1,s3,80005d32 <sys_exec+0xe4>
    80005d44:	a011                	j	80005d48 <sys_exec+0xfa>
  return -1;
    80005d46:	597d                	li	s2,-1
}
    80005d48:	854a                	mv	a0,s2
    80005d4a:	60be                	ld	ra,456(sp)
    80005d4c:	641e                	ld	s0,448(sp)
    80005d4e:	74fa                	ld	s1,440(sp)
    80005d50:	795a                	ld	s2,432(sp)
    80005d52:	79ba                	ld	s3,424(sp)
    80005d54:	7a1a                	ld	s4,416(sp)
    80005d56:	6afa                	ld	s5,408(sp)
    80005d58:	6179                	addi	sp,sp,464
    80005d5a:	8082                	ret

0000000080005d5c <sys_pipe>:

uint64
sys_pipe(void)
{
    80005d5c:	7139                	addi	sp,sp,-64
    80005d5e:	fc06                	sd	ra,56(sp)
    80005d60:	f822                	sd	s0,48(sp)
    80005d62:	f426                	sd	s1,40(sp)
    80005d64:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005d66:	ffffc097          	auipc	ra,0xffffc
    80005d6a:	e34080e7          	jalr	-460(ra) # 80001b9a <myproc>
    80005d6e:	84aa                	mv	s1,a0

  if(argaddr(0, &fdarray) < 0)
    80005d70:	fd840593          	addi	a1,s0,-40
    80005d74:	4501                	li	a0,0
    80005d76:	ffffd097          	auipc	ra,0xffffd
    80005d7a:	088080e7          	jalr	136(ra) # 80002dfe <argaddr>
    return -1;
    80005d7e:	57fd                	li	a5,-1
  if(argaddr(0, &fdarray) < 0)
    80005d80:	0e054063          	bltz	a0,80005e60 <sys_pipe+0x104>
  if(pipealloc(&rf, &wf) < 0)
    80005d84:	fc840593          	addi	a1,s0,-56
    80005d88:	fd040513          	addi	a0,s0,-48
    80005d8c:	fffff097          	auipc	ra,0xfffff
    80005d90:	da6080e7          	jalr	-602(ra) # 80004b32 <pipealloc>
    return -1;
    80005d94:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80005d96:	0c054563          	bltz	a0,80005e60 <sys_pipe+0x104>
  fd0 = -1;
    80005d9a:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80005d9e:	fd043503          	ld	a0,-48(s0)
    80005da2:	fffff097          	auipc	ra,0xfffff
    80005da6:	508080e7          	jalr	1288(ra) # 800052aa <fdalloc>
    80005daa:	fca42223          	sw	a0,-60(s0)
    80005dae:	08054c63          	bltz	a0,80005e46 <sys_pipe+0xea>
    80005db2:	fc843503          	ld	a0,-56(s0)
    80005db6:	fffff097          	auipc	ra,0xfffff
    80005dba:	4f4080e7          	jalr	1268(ra) # 800052aa <fdalloc>
    80005dbe:	fca42023          	sw	a0,-64(s0)
    80005dc2:	06054863          	bltz	a0,80005e32 <sys_pipe+0xd6>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005dc6:	4691                	li	a3,4
    80005dc8:	fc440613          	addi	a2,s0,-60
    80005dcc:	fd843583          	ld	a1,-40(s0)
    80005dd0:	68a8                	ld	a0,80(s1)
    80005dd2:	ffffc097          	auipc	ra,0xffffc
    80005dd6:	910080e7          	jalr	-1776(ra) # 800016e2 <copyout>
    80005dda:	02054063          	bltz	a0,80005dfa <sys_pipe+0x9e>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    80005dde:	4691                	li	a3,4
    80005de0:	fc040613          	addi	a2,s0,-64
    80005de4:	fd843583          	ld	a1,-40(s0)
    80005de8:	0591                	addi	a1,a1,4
    80005dea:	68a8                	ld	a0,80(s1)
    80005dec:	ffffc097          	auipc	ra,0xffffc
    80005df0:	8f6080e7          	jalr	-1802(ra) # 800016e2 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005df4:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005df6:	06055563          	bgez	a0,80005e60 <sys_pipe+0x104>
    p->ofile[fd0] = 0;
    80005dfa:	fc442783          	lw	a5,-60(s0)
    80005dfe:	07e9                	addi	a5,a5,26
    80005e00:	078e                	slli	a5,a5,0x3
    80005e02:	97a6                	add	a5,a5,s1
    80005e04:	0007b423          	sd	zero,8(a5)
    p->ofile[fd1] = 0;
    80005e08:	fc042503          	lw	a0,-64(s0)
    80005e0c:	0569                	addi	a0,a0,26
    80005e0e:	050e                	slli	a0,a0,0x3
    80005e10:	9526                	add	a0,a0,s1
    80005e12:	00053423          	sd	zero,8(a0)
    fileclose(rf);
    80005e16:	fd043503          	ld	a0,-48(s0)
    80005e1a:	fffff097          	auipc	ra,0xfffff
    80005e1e:	9c2080e7          	jalr	-1598(ra) # 800047dc <fileclose>
    fileclose(wf);
    80005e22:	fc843503          	ld	a0,-56(s0)
    80005e26:	fffff097          	auipc	ra,0xfffff
    80005e2a:	9b6080e7          	jalr	-1610(ra) # 800047dc <fileclose>
    return -1;
    80005e2e:	57fd                	li	a5,-1
    80005e30:	a805                	j	80005e60 <sys_pipe+0x104>
    if(fd0 >= 0)
    80005e32:	fc442783          	lw	a5,-60(s0)
    80005e36:	0007c863          	bltz	a5,80005e46 <sys_pipe+0xea>
      p->ofile[fd0] = 0;
    80005e3a:	01a78513          	addi	a0,a5,26
    80005e3e:	050e                	slli	a0,a0,0x3
    80005e40:	9526                	add	a0,a0,s1
    80005e42:	00053423          	sd	zero,8(a0)
    fileclose(rf);
    80005e46:	fd043503          	ld	a0,-48(s0)
    80005e4a:	fffff097          	auipc	ra,0xfffff
    80005e4e:	992080e7          	jalr	-1646(ra) # 800047dc <fileclose>
    fileclose(wf);
    80005e52:	fc843503          	ld	a0,-56(s0)
    80005e56:	fffff097          	auipc	ra,0xfffff
    80005e5a:	986080e7          	jalr	-1658(ra) # 800047dc <fileclose>
    return -1;
    80005e5e:	57fd                	li	a5,-1
}
    80005e60:	853e                	mv	a0,a5
    80005e62:	70e2                	ld	ra,56(sp)
    80005e64:	7442                	ld	s0,48(sp)
    80005e66:	74a2                	ld	s1,40(sp)
    80005e68:	6121                	addi	sp,sp,64
    80005e6a:	8082                	ret
    80005e6c:	0000                	unimp
	...

0000000080005e70 <kernelvec>:
    80005e70:	7111                	addi	sp,sp,-256
    80005e72:	e006                	sd	ra,0(sp)
    80005e74:	e40a                	sd	sp,8(sp)
    80005e76:	e80e                	sd	gp,16(sp)
    80005e78:	ec12                	sd	tp,24(sp)
    80005e7a:	f016                	sd	t0,32(sp)
    80005e7c:	f41a                	sd	t1,40(sp)
    80005e7e:	f81e                	sd	t2,48(sp)
    80005e80:	fc22                	sd	s0,56(sp)
    80005e82:	e0a6                	sd	s1,64(sp)
    80005e84:	e4aa                	sd	a0,72(sp)
    80005e86:	e8ae                	sd	a1,80(sp)
    80005e88:	ecb2                	sd	a2,88(sp)
    80005e8a:	f0b6                	sd	a3,96(sp)
    80005e8c:	f4ba                	sd	a4,104(sp)
    80005e8e:	f8be                	sd	a5,112(sp)
    80005e90:	fcc2                	sd	a6,120(sp)
    80005e92:	e146                	sd	a7,128(sp)
    80005e94:	e54a                	sd	s2,136(sp)
    80005e96:	e94e                	sd	s3,144(sp)
    80005e98:	ed52                	sd	s4,152(sp)
    80005e9a:	f156                	sd	s5,160(sp)
    80005e9c:	f55a                	sd	s6,168(sp)
    80005e9e:	f95e                	sd	s7,176(sp)
    80005ea0:	fd62                	sd	s8,184(sp)
    80005ea2:	e1e6                	sd	s9,192(sp)
    80005ea4:	e5ea                	sd	s10,200(sp)
    80005ea6:	e9ee                	sd	s11,208(sp)
    80005ea8:	edf2                	sd	t3,216(sp)
    80005eaa:	f1f6                	sd	t4,224(sp)
    80005eac:	f5fa                	sd	t5,232(sp)
    80005eae:	f9fe                	sd	t6,240(sp)
    80005eb0:	d5ffc0ef          	jal	ra,80002c0e <kerneltrap>
    80005eb4:	6082                	ld	ra,0(sp)
    80005eb6:	6122                	ld	sp,8(sp)
    80005eb8:	61c2                	ld	gp,16(sp)
    80005eba:	7282                	ld	t0,32(sp)
    80005ebc:	7322                	ld	t1,40(sp)
    80005ebe:	73c2                	ld	t2,48(sp)
    80005ec0:	7462                	ld	s0,56(sp)
    80005ec2:	6486                	ld	s1,64(sp)
    80005ec4:	6526                	ld	a0,72(sp)
    80005ec6:	65c6                	ld	a1,80(sp)
    80005ec8:	6666                	ld	a2,88(sp)
    80005eca:	7686                	ld	a3,96(sp)
    80005ecc:	7726                	ld	a4,104(sp)
    80005ece:	77c6                	ld	a5,112(sp)
    80005ed0:	7866                	ld	a6,120(sp)
    80005ed2:	688a                	ld	a7,128(sp)
    80005ed4:	692a                	ld	s2,136(sp)
    80005ed6:	69ca                	ld	s3,144(sp)
    80005ed8:	6a6a                	ld	s4,152(sp)
    80005eda:	7a8a                	ld	s5,160(sp)
    80005edc:	7b2a                	ld	s6,168(sp)
    80005ede:	7bca                	ld	s7,176(sp)
    80005ee0:	7c6a                	ld	s8,184(sp)
    80005ee2:	6c8e                	ld	s9,192(sp)
    80005ee4:	6d2e                	ld	s10,200(sp)
    80005ee6:	6dce                	ld	s11,208(sp)
    80005ee8:	6e6e                	ld	t3,216(sp)
    80005eea:	7e8e                	ld	t4,224(sp)
    80005eec:	7f2e                	ld	t5,232(sp)
    80005eee:	7fce                	ld	t6,240(sp)
    80005ef0:	6111                	addi	sp,sp,256
    80005ef2:	10200073          	sret
    80005ef6:	00000013          	nop
    80005efa:	00000013          	nop
    80005efe:	0001                	nop

0000000080005f00 <timervec>:
    80005f00:	34051573          	csrrw	a0,mscratch,a0
    80005f04:	e10c                	sd	a1,0(a0)
    80005f06:	e510                	sd	a2,8(a0)
    80005f08:	e914                	sd	a3,16(a0)
    80005f0a:	710c                	ld	a1,32(a0)
    80005f0c:	7510                	ld	a2,40(a0)
    80005f0e:	6194                	ld	a3,0(a1)
    80005f10:	96b2                	add	a3,a3,a2
    80005f12:	e194                	sd	a3,0(a1)
    80005f14:	4589                	li	a1,2
    80005f16:	14459073          	csrw	sip,a1
    80005f1a:	6914                	ld	a3,16(a0)
    80005f1c:	6510                	ld	a2,8(a0)
    80005f1e:	610c                	ld	a1,0(a0)
    80005f20:	34051573          	csrrw	a0,mscratch,a0
    80005f24:	30200073          	mret
	...

0000000080005f2a <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80005f2a:	1141                	addi	sp,sp,-16
    80005f2c:	e422                	sd	s0,8(sp)
    80005f2e:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80005f30:	0c0007b7          	lui	a5,0xc000
    80005f34:	4705                	li	a4,1
    80005f36:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    80005f38:	c3d8                	sw	a4,4(a5)
}
    80005f3a:	6422                	ld	s0,8(sp)
    80005f3c:	0141                	addi	sp,sp,16
    80005f3e:	8082                	ret

0000000080005f40 <plicinithart>:

void
plicinithart(void)
{
    80005f40:	1141                	addi	sp,sp,-16
    80005f42:	e406                	sd	ra,8(sp)
    80005f44:	e022                	sd	s0,0(sp)
    80005f46:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005f48:	ffffc097          	auipc	ra,0xffffc
    80005f4c:	c26080e7          	jalr	-986(ra) # 80001b6e <cpuid>
  
  // set uart's enable bit for this hart's S-mode. 
  *(uint32*)PLIC_SENABLE(hart)= (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80005f50:	0085171b          	slliw	a4,a0,0x8
    80005f54:	0c0027b7          	lui	a5,0xc002
    80005f58:	97ba                	add	a5,a5,a4
    80005f5a:	40200713          	li	a4,1026
    80005f5e:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80005f62:	00d5151b          	slliw	a0,a0,0xd
    80005f66:	0c2017b7          	lui	a5,0xc201
    80005f6a:	953e                	add	a0,a0,a5
    80005f6c:	00052023          	sw	zero,0(a0)
}
    80005f70:	60a2                	ld	ra,8(sp)
    80005f72:	6402                	ld	s0,0(sp)
    80005f74:	0141                	addi	sp,sp,16
    80005f76:	8082                	ret

0000000080005f78 <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005f78:	1141                	addi	sp,sp,-16
    80005f7a:	e406                	sd	ra,8(sp)
    80005f7c:	e022                	sd	s0,0(sp)
    80005f7e:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005f80:	ffffc097          	auipc	ra,0xffffc
    80005f84:	bee080e7          	jalr	-1042(ra) # 80001b6e <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80005f88:	00d5179b          	slliw	a5,a0,0xd
    80005f8c:	0c201537          	lui	a0,0xc201
    80005f90:	953e                	add	a0,a0,a5
  return irq;
}
    80005f92:	4148                	lw	a0,4(a0)
    80005f94:	60a2                	ld	ra,8(sp)
    80005f96:	6402                	ld	s0,0(sp)
    80005f98:	0141                	addi	sp,sp,16
    80005f9a:	8082                	ret

0000000080005f9c <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005f9c:	1101                	addi	sp,sp,-32
    80005f9e:	ec06                	sd	ra,24(sp)
    80005fa0:	e822                	sd	s0,16(sp)
    80005fa2:	e426                	sd	s1,8(sp)
    80005fa4:	1000                	addi	s0,sp,32
    80005fa6:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005fa8:	ffffc097          	auipc	ra,0xffffc
    80005fac:	bc6080e7          	jalr	-1082(ra) # 80001b6e <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    80005fb0:	00d5151b          	slliw	a0,a0,0xd
    80005fb4:	0c2017b7          	lui	a5,0xc201
    80005fb8:	97aa                	add	a5,a5,a0
    80005fba:	c3c4                	sw	s1,4(a5)
}
    80005fbc:	60e2                	ld	ra,24(sp)
    80005fbe:	6442                	ld	s0,16(sp)
    80005fc0:	64a2                	ld	s1,8(sp)
    80005fc2:	6105                	addi	sp,sp,32
    80005fc4:	8082                	ret

0000000080005fc6 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005fc6:	1141                	addi	sp,sp,-16
    80005fc8:	e406                	sd	ra,8(sp)
    80005fca:	e022                	sd	s0,0(sp)
    80005fcc:	0800                	addi	s0,sp,16
  if(i >= NUM)
    80005fce:	479d                	li	a5,7
    80005fd0:	04a7cc63          	blt	a5,a0,80006028 <free_desc+0x62>
    panic("virtio_disk_intr 1");
  if(disk.free[i])
    80005fd4:	0001d797          	auipc	a5,0x1d
    80005fd8:	02c78793          	addi	a5,a5,44 # 80023000 <disk>
    80005fdc:	00a78733          	add	a4,a5,a0
    80005fe0:	6789                	lui	a5,0x2
    80005fe2:	97ba                	add	a5,a5,a4
    80005fe4:	0187c783          	lbu	a5,24(a5) # 2018 <_entry-0x7fffdfe8>
    80005fe8:	eba1                	bnez	a5,80006038 <free_desc+0x72>
    panic("virtio_disk_intr 2");
  disk.desc[i].addr = 0;
    80005fea:	00451713          	slli	a4,a0,0x4
    80005fee:	0001f797          	auipc	a5,0x1f
    80005ff2:	0127b783          	ld	a5,18(a5) # 80025000 <disk+0x2000>
    80005ff6:	97ba                	add	a5,a5,a4
    80005ff8:	0007b023          	sd	zero,0(a5)
  disk.free[i] = 1;
    80005ffc:	0001d797          	auipc	a5,0x1d
    80006000:	00478793          	addi	a5,a5,4 # 80023000 <disk>
    80006004:	97aa                	add	a5,a5,a0
    80006006:	6509                	lui	a0,0x2
    80006008:	953e                	add	a0,a0,a5
    8000600a:	4785                	li	a5,1
    8000600c:	00f50c23          	sb	a5,24(a0) # 2018 <_entry-0x7fffdfe8>
  wakeup(&disk.free[0]);
    80006010:	0001f517          	auipc	a0,0x1f
    80006014:	00850513          	addi	a0,a0,8 # 80025018 <disk+0x2018>
    80006018:	ffffc097          	auipc	ra,0xffffc
    8000601c:	1c6080e7          	jalr	454(ra) # 800021de <wakeup>
}
    80006020:	60a2                	ld	ra,8(sp)
    80006022:	6402                	ld	s0,0(sp)
    80006024:	0141                	addi	sp,sp,16
    80006026:	8082                	ret
    panic("virtio_disk_intr 1");
    80006028:	00002517          	auipc	a0,0x2
    8000602c:	7b050513          	addi	a0,a0,1968 # 800087d8 <syscalls+0x328>
    80006030:	ffffa097          	auipc	ra,0xffffa
    80006034:	518080e7          	jalr	1304(ra) # 80000548 <panic>
    panic("virtio_disk_intr 2");
    80006038:	00002517          	auipc	a0,0x2
    8000603c:	7b850513          	addi	a0,a0,1976 # 800087f0 <syscalls+0x340>
    80006040:	ffffa097          	auipc	ra,0xffffa
    80006044:	508080e7          	jalr	1288(ra) # 80000548 <panic>

0000000080006048 <virtio_disk_init>:
{
    80006048:	1101                	addi	sp,sp,-32
    8000604a:	ec06                	sd	ra,24(sp)
    8000604c:	e822                	sd	s0,16(sp)
    8000604e:	e426                	sd	s1,8(sp)
    80006050:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80006052:	00002597          	auipc	a1,0x2
    80006056:	7b658593          	addi	a1,a1,1974 # 80008808 <syscalls+0x358>
    8000605a:	0001f517          	auipc	a0,0x1f
    8000605e:	04e50513          	addi	a0,a0,78 # 800250a8 <disk+0x20a8>
    80006062:	ffffb097          	auipc	ra,0xffffb
    80006066:	b1e080e7          	jalr	-1250(ra) # 80000b80 <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    8000606a:	100017b7          	lui	a5,0x10001
    8000606e:	4398                	lw	a4,0(a5)
    80006070:	2701                	sext.w	a4,a4
    80006072:	747277b7          	lui	a5,0x74727
    80006076:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    8000607a:	0ef71163          	bne	a4,a5,8000615c <virtio_disk_init+0x114>
     *R(VIRTIO_MMIO_VERSION) != 1 ||
    8000607e:	100017b7          	lui	a5,0x10001
    80006082:	43dc                	lw	a5,4(a5)
    80006084:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80006086:	4705                	li	a4,1
    80006088:	0ce79a63          	bne	a5,a4,8000615c <virtio_disk_init+0x114>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000608c:	100017b7          	lui	a5,0x10001
    80006090:	479c                	lw	a5,8(a5)
    80006092:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 1 ||
    80006094:	4709                	li	a4,2
    80006096:	0ce79363          	bne	a5,a4,8000615c <virtio_disk_init+0x114>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    8000609a:	100017b7          	lui	a5,0x10001
    8000609e:	47d8                	lw	a4,12(a5)
    800060a0:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800060a2:	554d47b7          	lui	a5,0x554d4
    800060a6:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    800060aa:	0af71963          	bne	a4,a5,8000615c <virtio_disk_init+0x114>
  *R(VIRTIO_MMIO_STATUS) = status;
    800060ae:	100017b7          	lui	a5,0x10001
    800060b2:	4705                	li	a4,1
    800060b4:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800060b6:	470d                	li	a4,3
    800060b8:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    800060ba:	4b94                	lw	a3,16(a5)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    800060bc:	c7ffe737          	lui	a4,0xc7ffe
    800060c0:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47fd773f>
    800060c4:	8f75                	and	a4,a4,a3
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    800060c6:	2701                	sext.w	a4,a4
    800060c8:	d398                	sw	a4,32(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800060ca:	472d                	li	a4,11
    800060cc:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800060ce:	473d                	li	a4,15
    800060d0:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_GUEST_PAGE_SIZE) = PGSIZE;
    800060d2:	6705                	lui	a4,0x1
    800060d4:	d798                	sw	a4,40(a5)
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    800060d6:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    800060da:	5bdc                	lw	a5,52(a5)
    800060dc:	2781                	sext.w	a5,a5
  if(max == 0)
    800060de:	c7d9                	beqz	a5,8000616c <virtio_disk_init+0x124>
  if(max < NUM)
    800060e0:	471d                	li	a4,7
    800060e2:	08f77d63          	bgeu	a4,a5,8000617c <virtio_disk_init+0x134>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    800060e6:	100014b7          	lui	s1,0x10001
    800060ea:	47a1                	li	a5,8
    800060ec:	dc9c                	sw	a5,56(s1)
  memset(disk.pages, 0, sizeof(disk.pages));
    800060ee:	6609                	lui	a2,0x2
    800060f0:	4581                	li	a1,0
    800060f2:	0001d517          	auipc	a0,0x1d
    800060f6:	f0e50513          	addi	a0,a0,-242 # 80023000 <disk>
    800060fa:	ffffb097          	auipc	ra,0xffffb
    800060fe:	c12080e7          	jalr	-1006(ra) # 80000d0c <memset>
  *R(VIRTIO_MMIO_QUEUE_PFN) = ((uint64)disk.pages) >> PGSHIFT;
    80006102:	0001d717          	auipc	a4,0x1d
    80006106:	efe70713          	addi	a4,a4,-258 # 80023000 <disk>
    8000610a:	00c75793          	srli	a5,a4,0xc
    8000610e:	2781                	sext.w	a5,a5
    80006110:	c0bc                	sw	a5,64(s1)
  disk.desc = (struct VRingDesc *) disk.pages;
    80006112:	0001f797          	auipc	a5,0x1f
    80006116:	eee78793          	addi	a5,a5,-274 # 80025000 <disk+0x2000>
    8000611a:	e398                	sd	a4,0(a5)
  disk.avail = (uint16*)(((char*)disk.desc) + NUM*sizeof(struct VRingDesc));
    8000611c:	0001d717          	auipc	a4,0x1d
    80006120:	f6470713          	addi	a4,a4,-156 # 80023080 <disk+0x80>
    80006124:	e798                	sd	a4,8(a5)
  disk.used = (struct UsedArea *) (disk.pages + PGSIZE);
    80006126:	0001e717          	auipc	a4,0x1e
    8000612a:	eda70713          	addi	a4,a4,-294 # 80024000 <disk+0x1000>
    8000612e:	eb98                	sd	a4,16(a5)
    disk.free[i] = 1;
    80006130:	4705                	li	a4,1
    80006132:	00e78c23          	sb	a4,24(a5)
    80006136:	00e78ca3          	sb	a4,25(a5)
    8000613a:	00e78d23          	sb	a4,26(a5)
    8000613e:	00e78da3          	sb	a4,27(a5)
    80006142:	00e78e23          	sb	a4,28(a5)
    80006146:	00e78ea3          	sb	a4,29(a5)
    8000614a:	00e78f23          	sb	a4,30(a5)
    8000614e:	00e78fa3          	sb	a4,31(a5)
}
    80006152:	60e2                	ld	ra,24(sp)
    80006154:	6442                	ld	s0,16(sp)
    80006156:	64a2                	ld	s1,8(sp)
    80006158:	6105                	addi	sp,sp,32
    8000615a:	8082                	ret
    panic("could not find virtio disk");
    8000615c:	00002517          	auipc	a0,0x2
    80006160:	6bc50513          	addi	a0,a0,1724 # 80008818 <syscalls+0x368>
    80006164:	ffffa097          	auipc	ra,0xffffa
    80006168:	3e4080e7          	jalr	996(ra) # 80000548 <panic>
    panic("virtio disk has no queue 0");
    8000616c:	00002517          	auipc	a0,0x2
    80006170:	6cc50513          	addi	a0,a0,1740 # 80008838 <syscalls+0x388>
    80006174:	ffffa097          	auipc	ra,0xffffa
    80006178:	3d4080e7          	jalr	980(ra) # 80000548 <panic>
    panic("virtio disk max queue too short");
    8000617c:	00002517          	auipc	a0,0x2
    80006180:	6dc50513          	addi	a0,a0,1756 # 80008858 <syscalls+0x3a8>
    80006184:	ffffa097          	auipc	ra,0xffffa
    80006188:	3c4080e7          	jalr	964(ra) # 80000548 <panic>

000000008000618c <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    8000618c:	7119                	addi	sp,sp,-128
    8000618e:	fc86                	sd	ra,120(sp)
    80006190:	f8a2                	sd	s0,112(sp)
    80006192:	f4a6                	sd	s1,104(sp)
    80006194:	f0ca                	sd	s2,96(sp)
    80006196:	ecce                	sd	s3,88(sp)
    80006198:	e8d2                	sd	s4,80(sp)
    8000619a:	e4d6                	sd	s5,72(sp)
    8000619c:	e0da                	sd	s6,64(sp)
    8000619e:	fc5e                	sd	s7,56(sp)
    800061a0:	f862                	sd	s8,48(sp)
    800061a2:	f466                	sd	s9,40(sp)
    800061a4:	f06a                	sd	s10,32(sp)
    800061a6:	0100                	addi	s0,sp,128
    800061a8:	892a                	mv	s2,a0
    800061aa:	8d2e                	mv	s10,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800061ac:	00c52c83          	lw	s9,12(a0)
    800061b0:	001c9c9b          	slliw	s9,s9,0x1
    800061b4:	1c82                	slli	s9,s9,0x20
    800061b6:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    800061ba:	0001f517          	auipc	a0,0x1f
    800061be:	eee50513          	addi	a0,a0,-274 # 800250a8 <disk+0x20a8>
    800061c2:	ffffb097          	auipc	ra,0xffffb
    800061c6:	a4e080e7          	jalr	-1458(ra) # 80000c10 <acquire>
  for(int i = 0; i < 3; i++){
    800061ca:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    800061cc:	4c21                	li	s8,8
      disk.free[i] = 0;
    800061ce:	0001db97          	auipc	s7,0x1d
    800061d2:	e32b8b93          	addi	s7,s7,-462 # 80023000 <disk>
    800061d6:	6b09                	lui	s6,0x2
  for(int i = 0; i < 3; i++){
    800061d8:	4a8d                	li	s5,3
  for(int i = 0; i < NUM; i++){
    800061da:	8a4e                	mv	s4,s3
    800061dc:	a051                	j	80006260 <virtio_disk_rw+0xd4>
      disk.free[i] = 0;
    800061de:	00fb86b3          	add	a3,s7,a5
    800061e2:	96da                	add	a3,a3,s6
    800061e4:	00068c23          	sb	zero,24(a3)
    idx[i] = alloc_desc();
    800061e8:	c21c                	sw	a5,0(a2)
    if(idx[i] < 0){
    800061ea:	0207c563          	bltz	a5,80006214 <virtio_disk_rw+0x88>
  for(int i = 0; i < 3; i++){
    800061ee:	2485                	addiw	s1,s1,1
    800061f0:	0711                	addi	a4,a4,4
    800061f2:	23548d63          	beq	s1,s5,8000642c <virtio_disk_rw+0x2a0>
    idx[i] = alloc_desc();
    800061f6:	863a                	mv	a2,a4
  for(int i = 0; i < NUM; i++){
    800061f8:	0001f697          	auipc	a3,0x1f
    800061fc:	e2068693          	addi	a3,a3,-480 # 80025018 <disk+0x2018>
    80006200:	87d2                	mv	a5,s4
    if(disk.free[i]){
    80006202:	0006c583          	lbu	a1,0(a3)
    80006206:	fde1                	bnez	a1,800061de <virtio_disk_rw+0x52>
  for(int i = 0; i < NUM; i++){
    80006208:	2785                	addiw	a5,a5,1
    8000620a:	0685                	addi	a3,a3,1
    8000620c:	ff879be3          	bne	a5,s8,80006202 <virtio_disk_rw+0x76>
    idx[i] = alloc_desc();
    80006210:	57fd                	li	a5,-1
    80006212:	c21c                	sw	a5,0(a2)
      for(int j = 0; j < i; j++)
    80006214:	02905a63          	blez	s1,80006248 <virtio_disk_rw+0xbc>
        free_desc(idx[j]);
    80006218:	f9042503          	lw	a0,-112(s0)
    8000621c:	00000097          	auipc	ra,0x0
    80006220:	daa080e7          	jalr	-598(ra) # 80005fc6 <free_desc>
      for(int j = 0; j < i; j++)
    80006224:	4785                	li	a5,1
    80006226:	0297d163          	bge	a5,s1,80006248 <virtio_disk_rw+0xbc>
        free_desc(idx[j]);
    8000622a:	f9442503          	lw	a0,-108(s0)
    8000622e:	00000097          	auipc	ra,0x0
    80006232:	d98080e7          	jalr	-616(ra) # 80005fc6 <free_desc>
      for(int j = 0; j < i; j++)
    80006236:	4789                	li	a5,2
    80006238:	0097d863          	bge	a5,s1,80006248 <virtio_disk_rw+0xbc>
        free_desc(idx[j]);
    8000623c:	f9842503          	lw	a0,-104(s0)
    80006240:	00000097          	auipc	ra,0x0
    80006244:	d86080e7          	jalr	-634(ra) # 80005fc6 <free_desc>
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80006248:	0001f597          	auipc	a1,0x1f
    8000624c:	e6058593          	addi	a1,a1,-416 # 800250a8 <disk+0x20a8>
    80006250:	0001f517          	auipc	a0,0x1f
    80006254:	dc850513          	addi	a0,a0,-568 # 80025018 <disk+0x2018>
    80006258:	ffffc097          	auipc	ra,0xffffc
    8000625c:	f08080e7          	jalr	-248(ra) # 80002160 <sleep>
  for(int i = 0; i < 3; i++){
    80006260:	f9040713          	addi	a4,s0,-112
    80006264:	84ce                	mv	s1,s3
    80006266:	bf41                	j	800061f6 <virtio_disk_rw+0x6a>
    uint32 reserved;
    uint64 sector;
  } buf0;

  if(write)
    buf0.type = VIRTIO_BLK_T_OUT; // write the disk
    80006268:	4785                	li	a5,1
    8000626a:	f8f42023          	sw	a5,-128(s0)
  else
    buf0.type = VIRTIO_BLK_T_IN; // read the disk
  buf0.reserved = 0;
    8000626e:	f8042223          	sw	zero,-124(s0)
  buf0.sector = sector;
    80006272:	f9943423          	sd	s9,-120(s0)

  // buf0 is on a kernel stack, which is not direct mapped,
  // thus the call to kvmpa().
  disk.desc[idx[0]].addr = (uint64) kvmpa((uint64) &buf0);
    80006276:	f9042983          	lw	s3,-112(s0)
    8000627a:	00499493          	slli	s1,s3,0x4
    8000627e:	0001fa17          	auipc	s4,0x1f
    80006282:	d82a0a13          	addi	s4,s4,-638 # 80025000 <disk+0x2000>
    80006286:	000a3a83          	ld	s5,0(s4)
    8000628a:	9aa6                	add	s5,s5,s1
    8000628c:	f8040513          	addi	a0,s0,-128
    80006290:	ffffb097          	auipc	ra,0xffffb
    80006294:	e58080e7          	jalr	-424(ra) # 800010e8 <kvmpa>
    80006298:	00aab023          	sd	a0,0(s5)
  disk.desc[idx[0]].len = sizeof(buf0);
    8000629c:	000a3783          	ld	a5,0(s4)
    800062a0:	97a6                	add	a5,a5,s1
    800062a2:	4741                	li	a4,16
    800062a4:	c798                	sw	a4,8(a5)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800062a6:	000a3783          	ld	a5,0(s4)
    800062aa:	97a6                	add	a5,a5,s1
    800062ac:	4705                	li	a4,1
    800062ae:	00e79623          	sh	a4,12(a5)
  disk.desc[idx[0]].next = idx[1];
    800062b2:	f9442703          	lw	a4,-108(s0)
    800062b6:	000a3783          	ld	a5,0(s4)
    800062ba:	97a6                	add	a5,a5,s1
    800062bc:	00e79723          	sh	a4,14(a5)

  disk.desc[idx[1]].addr = (uint64) b->data;
    800062c0:	0712                	slli	a4,a4,0x4
    800062c2:	000a3783          	ld	a5,0(s4)
    800062c6:	97ba                	add	a5,a5,a4
    800062c8:	05890693          	addi	a3,s2,88
    800062cc:	e394                	sd	a3,0(a5)
  disk.desc[idx[1]].len = BSIZE;
    800062ce:	000a3783          	ld	a5,0(s4)
    800062d2:	97ba                	add	a5,a5,a4
    800062d4:	40000693          	li	a3,1024
    800062d8:	c794                	sw	a3,8(a5)
  if(write)
    800062da:	100d0a63          	beqz	s10,800063ee <virtio_disk_rw+0x262>
    disk.desc[idx[1]].flags = 0; // device reads b->data
    800062de:	0001f797          	auipc	a5,0x1f
    800062e2:	d227b783          	ld	a5,-734(a5) # 80025000 <disk+0x2000>
    800062e6:	97ba                	add	a5,a5,a4
    800062e8:	00079623          	sh	zero,12(a5)
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    800062ec:	0001d517          	auipc	a0,0x1d
    800062f0:	d1450513          	addi	a0,a0,-748 # 80023000 <disk>
    800062f4:	0001f797          	auipc	a5,0x1f
    800062f8:	d0c78793          	addi	a5,a5,-756 # 80025000 <disk+0x2000>
    800062fc:	6394                	ld	a3,0(a5)
    800062fe:	96ba                	add	a3,a3,a4
    80006300:	00c6d603          	lhu	a2,12(a3)
    80006304:	00166613          	ori	a2,a2,1
    80006308:	00c69623          	sh	a2,12(a3)
  disk.desc[idx[1]].next = idx[2];
    8000630c:	f9842683          	lw	a3,-104(s0)
    80006310:	6390                	ld	a2,0(a5)
    80006312:	9732                	add	a4,a4,a2
    80006314:	00d71723          	sh	a3,14(a4)

  disk.info[idx[0]].status = 0;
    80006318:	20098613          	addi	a2,s3,512
    8000631c:	0612                	slli	a2,a2,0x4
    8000631e:	962a                	add	a2,a2,a0
    80006320:	02060823          	sb	zero,48(a2) # 2030 <_entry-0x7fffdfd0>
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80006324:	00469713          	slli	a4,a3,0x4
    80006328:	6394                	ld	a3,0(a5)
    8000632a:	96ba                	add	a3,a3,a4
    8000632c:	6589                	lui	a1,0x2
    8000632e:	03058593          	addi	a1,a1,48 # 2030 <_entry-0x7fffdfd0>
    80006332:	94ae                	add	s1,s1,a1
    80006334:	94aa                	add	s1,s1,a0
    80006336:	e284                	sd	s1,0(a3)
  disk.desc[idx[2]].len = 1;
    80006338:	6394                	ld	a3,0(a5)
    8000633a:	96ba                	add	a3,a3,a4
    8000633c:	4585                	li	a1,1
    8000633e:	c68c                	sw	a1,8(a3)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80006340:	6394                	ld	a3,0(a5)
    80006342:	96ba                	add	a3,a3,a4
    80006344:	4509                	li	a0,2
    80006346:	00a69623          	sh	a0,12(a3)
  disk.desc[idx[2]].next = 0;
    8000634a:	6394                	ld	a3,0(a5)
    8000634c:	9736                	add	a4,a4,a3
    8000634e:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80006352:	00b92223          	sw	a1,4(s2)
  disk.info[idx[0]].b = b;
    80006356:	03263423          	sd	s2,40(a2)

  // avail[0] is flags
  // avail[1] tells the device how far to look in avail[2...].
  // avail[2...] are desc[] indices the device should process.
  // we only tell device the first index in our chain of descriptors.
  disk.avail[2 + (disk.avail[1] % NUM)] = idx[0];
    8000635a:	6794                	ld	a3,8(a5)
    8000635c:	0026d703          	lhu	a4,2(a3)
    80006360:	8b1d                	andi	a4,a4,7
    80006362:	2709                	addiw	a4,a4,2
    80006364:	0706                	slli	a4,a4,0x1
    80006366:	9736                	add	a4,a4,a3
    80006368:	01371023          	sh	s3,0(a4)
  __sync_synchronize();
    8000636c:	0ff0000f          	fence
  disk.avail[1] = disk.avail[1] + 1;
    80006370:	6798                	ld	a4,8(a5)
    80006372:	00275783          	lhu	a5,2(a4)
    80006376:	2785                	addiw	a5,a5,1
    80006378:	00f71123          	sh	a5,2(a4)

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    8000637c:	100017b7          	lui	a5,0x10001
    80006380:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    80006384:	00492703          	lw	a4,4(s2)
    80006388:	4785                	li	a5,1
    8000638a:	02f71163          	bne	a4,a5,800063ac <virtio_disk_rw+0x220>
    sleep(b, &disk.vdisk_lock);
    8000638e:	0001f997          	auipc	s3,0x1f
    80006392:	d1a98993          	addi	s3,s3,-742 # 800250a8 <disk+0x20a8>
  while(b->disk == 1) {
    80006396:	4485                	li	s1,1
    sleep(b, &disk.vdisk_lock);
    80006398:	85ce                	mv	a1,s3
    8000639a:	854a                	mv	a0,s2
    8000639c:	ffffc097          	auipc	ra,0xffffc
    800063a0:	dc4080e7          	jalr	-572(ra) # 80002160 <sleep>
  while(b->disk == 1) {
    800063a4:	00492783          	lw	a5,4(s2)
    800063a8:	fe9788e3          	beq	a5,s1,80006398 <virtio_disk_rw+0x20c>
  }

  disk.info[idx[0]].b = 0;
    800063ac:	f9042483          	lw	s1,-112(s0)
    800063b0:	20048793          	addi	a5,s1,512 # 10001200 <_entry-0x6fffee00>
    800063b4:	00479713          	slli	a4,a5,0x4
    800063b8:	0001d797          	auipc	a5,0x1d
    800063bc:	c4878793          	addi	a5,a5,-952 # 80023000 <disk>
    800063c0:	97ba                	add	a5,a5,a4
    800063c2:	0207b423          	sd	zero,40(a5)
    if(disk.desc[i].flags & VRING_DESC_F_NEXT)
    800063c6:	0001f917          	auipc	s2,0x1f
    800063ca:	c3a90913          	addi	s2,s2,-966 # 80025000 <disk+0x2000>
    free_desc(i);
    800063ce:	8526                	mv	a0,s1
    800063d0:	00000097          	auipc	ra,0x0
    800063d4:	bf6080e7          	jalr	-1034(ra) # 80005fc6 <free_desc>
    if(disk.desc[i].flags & VRING_DESC_F_NEXT)
    800063d8:	0492                	slli	s1,s1,0x4
    800063da:	00093783          	ld	a5,0(s2)
    800063de:	94be                	add	s1,s1,a5
    800063e0:	00c4d783          	lhu	a5,12(s1)
    800063e4:	8b85                	andi	a5,a5,1
    800063e6:	cf89                	beqz	a5,80006400 <virtio_disk_rw+0x274>
      i = disk.desc[i].next;
    800063e8:	00e4d483          	lhu	s1,14(s1)
    free_desc(i);
    800063ec:	b7cd                	j	800063ce <virtio_disk_rw+0x242>
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
    800063ee:	0001f797          	auipc	a5,0x1f
    800063f2:	c127b783          	ld	a5,-1006(a5) # 80025000 <disk+0x2000>
    800063f6:	97ba                	add	a5,a5,a4
    800063f8:	4689                	li	a3,2
    800063fa:	00d79623          	sh	a3,12(a5)
    800063fe:	b5fd                	j	800062ec <virtio_disk_rw+0x160>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80006400:	0001f517          	auipc	a0,0x1f
    80006404:	ca850513          	addi	a0,a0,-856 # 800250a8 <disk+0x20a8>
    80006408:	ffffb097          	auipc	ra,0xffffb
    8000640c:	8bc080e7          	jalr	-1860(ra) # 80000cc4 <release>
}
    80006410:	70e6                	ld	ra,120(sp)
    80006412:	7446                	ld	s0,112(sp)
    80006414:	74a6                	ld	s1,104(sp)
    80006416:	7906                	ld	s2,96(sp)
    80006418:	69e6                	ld	s3,88(sp)
    8000641a:	6a46                	ld	s4,80(sp)
    8000641c:	6aa6                	ld	s5,72(sp)
    8000641e:	6b06                	ld	s6,64(sp)
    80006420:	7be2                	ld	s7,56(sp)
    80006422:	7c42                	ld	s8,48(sp)
    80006424:	7ca2                	ld	s9,40(sp)
    80006426:	7d02                	ld	s10,32(sp)
    80006428:	6109                	addi	sp,sp,128
    8000642a:	8082                	ret
  if(write)
    8000642c:	e20d1ee3          	bnez	s10,80006268 <virtio_disk_rw+0xdc>
    buf0.type = VIRTIO_BLK_T_IN; // read the disk
    80006430:	f8042023          	sw	zero,-128(s0)
    80006434:	bd2d                	j	8000626e <virtio_disk_rw+0xe2>

0000000080006436 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80006436:	1101                	addi	sp,sp,-32
    80006438:	ec06                	sd	ra,24(sp)
    8000643a:	e822                	sd	s0,16(sp)
    8000643c:	e426                	sd	s1,8(sp)
    8000643e:	e04a                	sd	s2,0(sp)
    80006440:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80006442:	0001f517          	auipc	a0,0x1f
    80006446:	c6650513          	addi	a0,a0,-922 # 800250a8 <disk+0x20a8>
    8000644a:	ffffa097          	auipc	ra,0xffffa
    8000644e:	7c6080e7          	jalr	1990(ra) # 80000c10 <acquire>

  while((disk.used_idx % NUM) != (disk.used->id % NUM)){
    80006452:	0001f717          	auipc	a4,0x1f
    80006456:	bae70713          	addi	a4,a4,-1106 # 80025000 <disk+0x2000>
    8000645a:	02075783          	lhu	a5,32(a4)
    8000645e:	6b18                	ld	a4,16(a4)
    80006460:	00275683          	lhu	a3,2(a4)
    80006464:	8ebd                	xor	a3,a3,a5
    80006466:	8a9d                	andi	a3,a3,7
    80006468:	cab9                	beqz	a3,800064be <virtio_disk_intr+0x88>
    int id = disk.used->elems[disk.used_idx].id;

    if(disk.info[id].status != 0)
    8000646a:	0001d917          	auipc	s2,0x1d
    8000646e:	b9690913          	addi	s2,s2,-1130 # 80023000 <disk>
      panic("virtio_disk_intr status");
    
    disk.info[id].b->disk = 0;   // disk is done with buf
    wakeup(disk.info[id].b);

    disk.used_idx = (disk.used_idx + 1) % NUM;
    80006472:	0001f497          	auipc	s1,0x1f
    80006476:	b8e48493          	addi	s1,s1,-1138 # 80025000 <disk+0x2000>
    int id = disk.used->elems[disk.used_idx].id;
    8000647a:	078e                	slli	a5,a5,0x3
    8000647c:	97ba                	add	a5,a5,a4
    8000647e:	43dc                	lw	a5,4(a5)
    if(disk.info[id].status != 0)
    80006480:	20078713          	addi	a4,a5,512
    80006484:	0712                	slli	a4,a4,0x4
    80006486:	974a                	add	a4,a4,s2
    80006488:	03074703          	lbu	a4,48(a4)
    8000648c:	ef21                	bnez	a4,800064e4 <virtio_disk_intr+0xae>
    disk.info[id].b->disk = 0;   // disk is done with buf
    8000648e:	20078793          	addi	a5,a5,512
    80006492:	0792                	slli	a5,a5,0x4
    80006494:	97ca                	add	a5,a5,s2
    80006496:	7798                	ld	a4,40(a5)
    80006498:	00072223          	sw	zero,4(a4)
    wakeup(disk.info[id].b);
    8000649c:	7788                	ld	a0,40(a5)
    8000649e:	ffffc097          	auipc	ra,0xffffc
    800064a2:	d40080e7          	jalr	-704(ra) # 800021de <wakeup>
    disk.used_idx = (disk.used_idx + 1) % NUM;
    800064a6:	0204d783          	lhu	a5,32(s1)
    800064aa:	2785                	addiw	a5,a5,1
    800064ac:	8b9d                	andi	a5,a5,7
    800064ae:	02f49023          	sh	a5,32(s1)
  while((disk.used_idx % NUM) != (disk.used->id % NUM)){
    800064b2:	6898                	ld	a4,16(s1)
    800064b4:	00275683          	lhu	a3,2(a4)
    800064b8:	8a9d                	andi	a3,a3,7
    800064ba:	fcf690e3          	bne	a3,a5,8000647a <virtio_disk_intr+0x44>
  }
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    800064be:	10001737          	lui	a4,0x10001
    800064c2:	533c                	lw	a5,96(a4)
    800064c4:	8b8d                	andi	a5,a5,3
    800064c6:	d37c                	sw	a5,100(a4)

  release(&disk.vdisk_lock);
    800064c8:	0001f517          	auipc	a0,0x1f
    800064cc:	be050513          	addi	a0,a0,-1056 # 800250a8 <disk+0x20a8>
    800064d0:	ffffa097          	auipc	ra,0xffffa
    800064d4:	7f4080e7          	jalr	2036(ra) # 80000cc4 <release>
}
    800064d8:	60e2                	ld	ra,24(sp)
    800064da:	6442                	ld	s0,16(sp)
    800064dc:	64a2                	ld	s1,8(sp)
    800064de:	6902                	ld	s2,0(sp)
    800064e0:	6105                	addi	sp,sp,32
    800064e2:	8082                	ret
      panic("virtio_disk_intr status");
    800064e4:	00002517          	auipc	a0,0x2
    800064e8:	39450513          	addi	a0,a0,916 # 80008878 <syscalls+0x3c8>
    800064ec:	ffffa097          	auipc	ra,0xffffa
    800064f0:	05c080e7          	jalr	92(ra) # 80000548 <panic>

00000000800064f4 <statscopyin>:
  int ncopyin;
  int ncopyinstr;
} stats;

int
statscopyin(char *buf, int sz) {
    800064f4:	7179                	addi	sp,sp,-48
    800064f6:	f406                	sd	ra,40(sp)
    800064f8:	f022                	sd	s0,32(sp)
    800064fa:	ec26                	sd	s1,24(sp)
    800064fc:	e84a                	sd	s2,16(sp)
    800064fe:	e44e                	sd	s3,8(sp)
    80006500:	e052                	sd	s4,0(sp)
    80006502:	1800                	addi	s0,sp,48
    80006504:	892a                	mv	s2,a0
    80006506:	89ae                	mv	s3,a1
  int n;
  n = snprintf(buf, sz, "copyin: %d\n", stats.ncopyin);
    80006508:	00003a17          	auipc	s4,0x3
    8000650c:	b20a0a13          	addi	s4,s4,-1248 # 80009028 <stats>
    80006510:	000a2683          	lw	a3,0(s4)
    80006514:	00002617          	auipc	a2,0x2
    80006518:	37c60613          	addi	a2,a2,892 # 80008890 <syscalls+0x3e0>
    8000651c:	00000097          	auipc	ra,0x0
    80006520:	2c2080e7          	jalr	706(ra) # 800067de <snprintf>
    80006524:	84aa                	mv	s1,a0
  n += snprintf(buf+n, sz, "copyinstr: %d\n", stats.ncopyinstr);
    80006526:	004a2683          	lw	a3,4(s4)
    8000652a:	00002617          	auipc	a2,0x2
    8000652e:	37660613          	addi	a2,a2,886 # 800088a0 <syscalls+0x3f0>
    80006532:	85ce                	mv	a1,s3
    80006534:	954a                	add	a0,a0,s2
    80006536:	00000097          	auipc	ra,0x0
    8000653a:	2a8080e7          	jalr	680(ra) # 800067de <snprintf>
  return n;
}
    8000653e:	9d25                	addw	a0,a0,s1
    80006540:	70a2                	ld	ra,40(sp)
    80006542:	7402                	ld	s0,32(sp)
    80006544:	64e2                	ld	s1,24(sp)
    80006546:	6942                	ld	s2,16(sp)
    80006548:	69a2                	ld	s3,8(sp)
    8000654a:	6a02                	ld	s4,0(sp)
    8000654c:	6145                	addi	sp,sp,48
    8000654e:	8082                	ret

0000000080006550 <copyin_new>:
// Copy from user to kernel.
// Copy len bytes to dst from virtual address srcva in a given page table.
// Return 0 on success, -1 on error.
int
copyin_new(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
    80006550:	7179                	addi	sp,sp,-48
    80006552:	f406                	sd	ra,40(sp)
    80006554:	f022                	sd	s0,32(sp)
    80006556:	ec26                	sd	s1,24(sp)
    80006558:	e84a                	sd	s2,16(sp)
    8000655a:	e44e                	sd	s3,8(sp)
    8000655c:	1800                	addi	s0,sp,48
    8000655e:	89ae                	mv	s3,a1
    80006560:	84b2                	mv	s1,a2
    80006562:	8936                	mv	s2,a3
  struct proc *p = myproc();
    80006564:	ffffb097          	auipc	ra,0xffffb
    80006568:	636080e7          	jalr	1590(ra) # 80001b9a <myproc>

  if (srcva >= p->sz || srcva+len >= p->sz || srcva+len < srcva)
    8000656c:	653c                	ld	a5,72(a0)
    8000656e:	02f4ff63          	bgeu	s1,a5,800065ac <copyin_new+0x5c>
    80006572:	01248733          	add	a4,s1,s2
    80006576:	02f77d63          	bgeu	a4,a5,800065b0 <copyin_new+0x60>
    8000657a:	02976d63          	bltu	a4,s1,800065b4 <copyin_new+0x64>
    return -1;
  memmove((void *) dst, (void *)srcva, len);
    8000657e:	0009061b          	sext.w	a2,s2
    80006582:	85a6                	mv	a1,s1
    80006584:	854e                	mv	a0,s3
    80006586:	ffffa097          	auipc	ra,0xffffa
    8000658a:	7e6080e7          	jalr	2022(ra) # 80000d6c <memmove>
  stats.ncopyin++;   // XXX lock
    8000658e:	00003717          	auipc	a4,0x3
    80006592:	a9a70713          	addi	a4,a4,-1382 # 80009028 <stats>
    80006596:	431c                	lw	a5,0(a4)
    80006598:	2785                	addiw	a5,a5,1
    8000659a:	c31c                	sw	a5,0(a4)
  return 0;
    8000659c:	4501                	li	a0,0
}
    8000659e:	70a2                	ld	ra,40(sp)
    800065a0:	7402                	ld	s0,32(sp)
    800065a2:	64e2                	ld	s1,24(sp)
    800065a4:	6942                	ld	s2,16(sp)
    800065a6:	69a2                	ld	s3,8(sp)
    800065a8:	6145                	addi	sp,sp,48
    800065aa:	8082                	ret
    return -1;
    800065ac:	557d                	li	a0,-1
    800065ae:	bfc5                	j	8000659e <copyin_new+0x4e>
    800065b0:	557d                	li	a0,-1
    800065b2:	b7f5                	j	8000659e <copyin_new+0x4e>
    800065b4:	557d                	li	a0,-1
    800065b6:	b7e5                	j	8000659e <copyin_new+0x4e>

00000000800065b8 <copyinstr_new>:
// Copy bytes to dst from virtual address srcva in a given page table,
// until a '\0', or max.
// Return 0 on success, -1 on error.
int
copyinstr_new(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
    800065b8:	7179                	addi	sp,sp,-48
    800065ba:	f406                	sd	ra,40(sp)
    800065bc:	f022                	sd	s0,32(sp)
    800065be:	ec26                	sd	s1,24(sp)
    800065c0:	e84a                	sd	s2,16(sp)
    800065c2:	e44e                	sd	s3,8(sp)
    800065c4:	1800                	addi	s0,sp,48
    800065c6:	89ae                	mv	s3,a1
    800065c8:	8932                	mv	s2,a2
    800065ca:	84b6                	mv	s1,a3
  struct proc *p = myproc();
    800065cc:	ffffb097          	auipc	ra,0xffffb
    800065d0:	5ce080e7          	jalr	1486(ra) # 80001b9a <myproc>
  char *s = (char *) srcva;
  
  stats.ncopyinstr++;   // XXX lock
    800065d4:	00003717          	auipc	a4,0x3
    800065d8:	a5470713          	addi	a4,a4,-1452 # 80009028 <stats>
    800065dc:	435c                	lw	a5,4(a4)
    800065de:	2785                	addiw	a5,a5,1
    800065e0:	c35c                	sw	a5,4(a4)
  for(int i = 0; i < max && srcva + i < p->sz; i++){
    800065e2:	cc85                	beqz	s1,8000661a <copyinstr_new+0x62>
    800065e4:	00990833          	add	a6,s2,s1
    800065e8:	87ca                	mv	a5,s2
    800065ea:	6538                	ld	a4,72(a0)
    800065ec:	00e7ff63          	bgeu	a5,a4,8000660a <copyinstr_new+0x52>
    dst[i] = s[i];
    800065f0:	0007c683          	lbu	a3,0(a5)
    800065f4:	41278733          	sub	a4,a5,s2
    800065f8:	974e                	add	a4,a4,s3
    800065fa:	00d70023          	sb	a3,0(a4)
    if(s[i] == '\0')
    800065fe:	c285                	beqz	a3,8000661e <copyinstr_new+0x66>
  for(int i = 0; i < max && srcva + i < p->sz; i++){
    80006600:	0785                	addi	a5,a5,1
    80006602:	ff0794e3          	bne	a5,a6,800065ea <copyinstr_new+0x32>
      return 0;
  }
  return -1;
    80006606:	557d                	li	a0,-1
    80006608:	a011                	j	8000660c <copyinstr_new+0x54>
    8000660a:	557d                	li	a0,-1
}
    8000660c:	70a2                	ld	ra,40(sp)
    8000660e:	7402                	ld	s0,32(sp)
    80006610:	64e2                	ld	s1,24(sp)
    80006612:	6942                	ld	s2,16(sp)
    80006614:	69a2                	ld	s3,8(sp)
    80006616:	6145                	addi	sp,sp,48
    80006618:	8082                	ret
  return -1;
    8000661a:	557d                	li	a0,-1
    8000661c:	bfc5                	j	8000660c <copyinstr_new+0x54>
      return 0;
    8000661e:	4501                	li	a0,0
    80006620:	b7f5                	j	8000660c <copyinstr_new+0x54>

0000000080006622 <statswrite>:
int statscopyin(char*, int);
int statslock(char*, int);
  
int
statswrite(int user_src, uint64 src, int n)
{
    80006622:	1141                	addi	sp,sp,-16
    80006624:	e422                	sd	s0,8(sp)
    80006626:	0800                	addi	s0,sp,16
  return -1;
}
    80006628:	557d                	li	a0,-1
    8000662a:	6422                	ld	s0,8(sp)
    8000662c:	0141                	addi	sp,sp,16
    8000662e:	8082                	ret

0000000080006630 <statsread>:

int
statsread(int user_dst, uint64 dst, int n)
{
    80006630:	7179                	addi	sp,sp,-48
    80006632:	f406                	sd	ra,40(sp)
    80006634:	f022                	sd	s0,32(sp)
    80006636:	ec26                	sd	s1,24(sp)
    80006638:	e84a                	sd	s2,16(sp)
    8000663a:	e44e                	sd	s3,8(sp)
    8000663c:	e052                	sd	s4,0(sp)
    8000663e:	1800                	addi	s0,sp,48
    80006640:	892a                	mv	s2,a0
    80006642:	89ae                	mv	s3,a1
    80006644:	84b2                	mv	s1,a2
  int m;

  acquire(&stats.lock);
    80006646:	00020517          	auipc	a0,0x20
    8000664a:	9ba50513          	addi	a0,a0,-1606 # 80026000 <stats>
    8000664e:	ffffa097          	auipc	ra,0xffffa
    80006652:	5c2080e7          	jalr	1474(ra) # 80000c10 <acquire>

  if(stats.sz == 0) {
    80006656:	00021797          	auipc	a5,0x21
    8000665a:	9c27a783          	lw	a5,-1598(a5) # 80027018 <stats+0x1018>
    8000665e:	cbb5                	beqz	a5,800066d2 <statsread+0xa2>
#endif
#ifdef LAB_LOCK
    stats.sz = statslock(stats.buf, BUFSZ);
#endif
  }
  m = stats.sz - stats.off;
    80006660:	00021797          	auipc	a5,0x21
    80006664:	9a078793          	addi	a5,a5,-1632 # 80027000 <stats+0x1000>
    80006668:	4fd8                	lw	a4,28(a5)
    8000666a:	4f9c                	lw	a5,24(a5)
    8000666c:	9f99                	subw	a5,a5,a4
    8000666e:	0007869b          	sext.w	a3,a5

  if (m > 0) {
    80006672:	06d05e63          	blez	a3,800066ee <statsread+0xbe>
    if(m > n)
    80006676:	8a3e                	mv	s4,a5
    80006678:	00d4d363          	bge	s1,a3,8000667e <statsread+0x4e>
    8000667c:	8a26                	mv	s4,s1
    8000667e:	000a049b          	sext.w	s1,s4
      m  = n;
    if(either_copyout(user_dst, dst, stats.buf+stats.off, m) != -1) {
    80006682:	86a6                	mv	a3,s1
    80006684:	00020617          	auipc	a2,0x20
    80006688:	99460613          	addi	a2,a2,-1644 # 80026018 <stats+0x18>
    8000668c:	963a                	add	a2,a2,a4
    8000668e:	85ce                	mv	a1,s3
    80006690:	854a                	mv	a0,s2
    80006692:	ffffc097          	auipc	ra,0xffffc
    80006696:	c28080e7          	jalr	-984(ra) # 800022ba <either_copyout>
    8000669a:	57fd                	li	a5,-1
    8000669c:	00f50a63          	beq	a0,a5,800066b0 <statsread+0x80>
      stats.off += m;
    800066a0:	00021717          	auipc	a4,0x21
    800066a4:	96070713          	addi	a4,a4,-1696 # 80027000 <stats+0x1000>
    800066a8:	4f5c                	lw	a5,28(a4)
    800066aa:	014787bb          	addw	a5,a5,s4
    800066ae:	cf5c                	sw	a5,28(a4)
  } else {
    m = -1;
    stats.sz = 0;
    stats.off = 0;
  }
  release(&stats.lock);
    800066b0:	00020517          	auipc	a0,0x20
    800066b4:	95050513          	addi	a0,a0,-1712 # 80026000 <stats>
    800066b8:	ffffa097          	auipc	ra,0xffffa
    800066bc:	60c080e7          	jalr	1548(ra) # 80000cc4 <release>
  return m;
}
    800066c0:	8526                	mv	a0,s1
    800066c2:	70a2                	ld	ra,40(sp)
    800066c4:	7402                	ld	s0,32(sp)
    800066c6:	64e2                	ld	s1,24(sp)
    800066c8:	6942                	ld	s2,16(sp)
    800066ca:	69a2                	ld	s3,8(sp)
    800066cc:	6a02                	ld	s4,0(sp)
    800066ce:	6145                	addi	sp,sp,48
    800066d0:	8082                	ret
    stats.sz = statscopyin(stats.buf, BUFSZ);
    800066d2:	6585                	lui	a1,0x1
    800066d4:	00020517          	auipc	a0,0x20
    800066d8:	94450513          	addi	a0,a0,-1724 # 80026018 <stats+0x18>
    800066dc:	00000097          	auipc	ra,0x0
    800066e0:	e18080e7          	jalr	-488(ra) # 800064f4 <statscopyin>
    800066e4:	00021797          	auipc	a5,0x21
    800066e8:	92a7aa23          	sw	a0,-1740(a5) # 80027018 <stats+0x1018>
    800066ec:	bf95                	j	80006660 <statsread+0x30>
    stats.sz = 0;
    800066ee:	00021797          	auipc	a5,0x21
    800066f2:	91278793          	addi	a5,a5,-1774 # 80027000 <stats+0x1000>
    800066f6:	0007ac23          	sw	zero,24(a5)
    stats.off = 0;
    800066fa:	0007ae23          	sw	zero,28(a5)
    m = -1;
    800066fe:	54fd                	li	s1,-1
    80006700:	bf45                	j	800066b0 <statsread+0x80>

0000000080006702 <statsinit>:

void
statsinit(void)
{
    80006702:	1141                	addi	sp,sp,-16
    80006704:	e406                	sd	ra,8(sp)
    80006706:	e022                	sd	s0,0(sp)
    80006708:	0800                	addi	s0,sp,16
  initlock(&stats.lock, "stats");
    8000670a:	00002597          	auipc	a1,0x2
    8000670e:	1a658593          	addi	a1,a1,422 # 800088b0 <syscalls+0x400>
    80006712:	00020517          	auipc	a0,0x20
    80006716:	8ee50513          	addi	a0,a0,-1810 # 80026000 <stats>
    8000671a:	ffffa097          	auipc	ra,0xffffa
    8000671e:	466080e7          	jalr	1126(ra) # 80000b80 <initlock>

  devsw[STATS].read = statsread;
    80006722:	0001b797          	auipc	a5,0x1b
    80006726:	48e78793          	addi	a5,a5,1166 # 80021bb0 <devsw>
    8000672a:	00000717          	auipc	a4,0x0
    8000672e:	f0670713          	addi	a4,a4,-250 # 80006630 <statsread>
    80006732:	f398                	sd	a4,32(a5)
  devsw[STATS].write = statswrite;
    80006734:	00000717          	auipc	a4,0x0
    80006738:	eee70713          	addi	a4,a4,-274 # 80006622 <statswrite>
    8000673c:	f798                	sd	a4,40(a5)
}
    8000673e:	60a2                	ld	ra,8(sp)
    80006740:	6402                	ld	s0,0(sp)
    80006742:	0141                	addi	sp,sp,16
    80006744:	8082                	ret

0000000080006746 <sprintint>:
  return 1;
}

static int
sprintint(char *s, int xx, int base, int sign)
{
    80006746:	1101                	addi	sp,sp,-32
    80006748:	ec22                	sd	s0,24(sp)
    8000674a:	1000                	addi	s0,sp,32
    8000674c:	882a                	mv	a6,a0
  char buf[16];
  int i, n;
  uint x;

  if(sign && (sign = xx < 0))
    8000674e:	c299                	beqz	a3,80006754 <sprintint+0xe>
    80006750:	0805c163          	bltz	a1,800067d2 <sprintint+0x8c>
    x = -xx;
  else
    x = xx;
    80006754:	2581                	sext.w	a1,a1
    80006756:	4301                	li	t1,0

  i = 0;
    80006758:	fe040713          	addi	a4,s0,-32
    8000675c:	4501                	li	a0,0
  do {
    buf[i++] = digits[x % base];
    8000675e:	2601                	sext.w	a2,a2
    80006760:	00002697          	auipc	a3,0x2
    80006764:	15868693          	addi	a3,a3,344 # 800088b8 <digits>
    80006768:	88aa                	mv	a7,a0
    8000676a:	2505                	addiw	a0,a0,1
    8000676c:	02c5f7bb          	remuw	a5,a1,a2
    80006770:	1782                	slli	a5,a5,0x20
    80006772:	9381                	srli	a5,a5,0x20
    80006774:	97b6                	add	a5,a5,a3
    80006776:	0007c783          	lbu	a5,0(a5)
    8000677a:	00f70023          	sb	a5,0(a4)
  } while((x /= base) != 0);
    8000677e:	0005879b          	sext.w	a5,a1
    80006782:	02c5d5bb          	divuw	a1,a1,a2
    80006786:	0705                	addi	a4,a4,1
    80006788:	fec7f0e3          	bgeu	a5,a2,80006768 <sprintint+0x22>

  if(sign)
    8000678c:	00030b63          	beqz	t1,800067a2 <sprintint+0x5c>
    buf[i++] = '-';
    80006790:	ff040793          	addi	a5,s0,-16
    80006794:	97aa                	add	a5,a5,a0
    80006796:	02d00713          	li	a4,45
    8000679a:	fee78823          	sb	a4,-16(a5)
    8000679e:	0028851b          	addiw	a0,a7,2

  n = 0;
  while(--i >= 0)
    800067a2:	02a05c63          	blez	a0,800067da <sprintint+0x94>
    800067a6:	fe040793          	addi	a5,s0,-32
    800067aa:	00a78733          	add	a4,a5,a0
    800067ae:	87c2                	mv	a5,a6
    800067b0:	0805                	addi	a6,a6,1
    800067b2:	fff5061b          	addiw	a2,a0,-1
    800067b6:	1602                	slli	a2,a2,0x20
    800067b8:	9201                	srli	a2,a2,0x20
    800067ba:	9642                	add	a2,a2,a6
  *s = c;
    800067bc:	fff74683          	lbu	a3,-1(a4)
    800067c0:	00d78023          	sb	a3,0(a5)
  while(--i >= 0)
    800067c4:	177d                	addi	a4,a4,-1
    800067c6:	0785                	addi	a5,a5,1
    800067c8:	fec79ae3          	bne	a5,a2,800067bc <sprintint+0x76>
    n += sputc(s+n, buf[i]);
  return n;
}
    800067cc:	6462                	ld	s0,24(sp)
    800067ce:	6105                	addi	sp,sp,32
    800067d0:	8082                	ret
    x = -xx;
    800067d2:	40b005bb          	negw	a1,a1
  if(sign && (sign = xx < 0))
    800067d6:	4305                	li	t1,1
    x = -xx;
    800067d8:	b741                	j	80006758 <sprintint+0x12>
  while(--i >= 0)
    800067da:	4501                	li	a0,0
    800067dc:	bfc5                	j	800067cc <sprintint+0x86>

00000000800067de <snprintf>:

int
snprintf(char *buf, int sz, char *fmt, ...)
{
    800067de:	7171                	addi	sp,sp,-176
    800067e0:	fc86                	sd	ra,120(sp)
    800067e2:	f8a2                	sd	s0,112(sp)
    800067e4:	f4a6                	sd	s1,104(sp)
    800067e6:	f0ca                	sd	s2,96(sp)
    800067e8:	ecce                	sd	s3,88(sp)
    800067ea:	e8d2                	sd	s4,80(sp)
    800067ec:	e4d6                	sd	s5,72(sp)
    800067ee:	e0da                	sd	s6,64(sp)
    800067f0:	fc5e                	sd	s7,56(sp)
    800067f2:	f862                	sd	s8,48(sp)
    800067f4:	f466                	sd	s9,40(sp)
    800067f6:	f06a                	sd	s10,32(sp)
    800067f8:	ec6e                	sd	s11,24(sp)
    800067fa:	0100                	addi	s0,sp,128
    800067fc:	e414                	sd	a3,8(s0)
    800067fe:	e818                	sd	a4,16(s0)
    80006800:	ec1c                	sd	a5,24(s0)
    80006802:	03043023          	sd	a6,32(s0)
    80006806:	03143423          	sd	a7,40(s0)
  va_list ap;
  int i, c;
  int off = 0;
  char *s;

  if (fmt == 0)
    8000680a:	ca0d                	beqz	a2,8000683c <snprintf+0x5e>
    8000680c:	8baa                	mv	s7,a0
    8000680e:	89ae                	mv	s3,a1
    80006810:	8a32                	mv	s4,a2
    panic("null fmt");

  va_start(ap, fmt);
    80006812:	00840793          	addi	a5,s0,8
    80006816:	f8f43423          	sd	a5,-120(s0)
  int off = 0;
    8000681a:	4481                	li	s1,0
  for(i = 0; off < sz && (c = fmt[i] & 0xff) != 0; i++){
    8000681c:	4901                	li	s2,0
    8000681e:	02b05763          	blez	a1,8000684c <snprintf+0x6e>
    if(c != '%'){
    80006822:	02500a93          	li	s5,37
      continue;
    }
    c = fmt[++i] & 0xff;
    if(c == 0)
      break;
    switch(c){
    80006826:	07300b13          	li	s6,115
      off += sprintint(buf+off, va_arg(ap, int), 16, 1);
      break;
    case 's':
      if((s = va_arg(ap, char*)) == 0)
        s = "(null)";
      for(; *s && off < sz; s++)
    8000682a:	02800d93          	li	s11,40
  *s = c;
    8000682e:	02500d13          	li	s10,37
    switch(c){
    80006832:	07800c93          	li	s9,120
    80006836:	06400c13          	li	s8,100
    8000683a:	a01d                	j	80006860 <snprintf+0x82>
    panic("null fmt");
    8000683c:	00001517          	auipc	a0,0x1
    80006840:	7ec50513          	addi	a0,a0,2028 # 80008028 <etext+0x28>
    80006844:	ffffa097          	auipc	ra,0xffffa
    80006848:	d04080e7          	jalr	-764(ra) # 80000548 <panic>
  int off = 0;
    8000684c:	4481                	li	s1,0
    8000684e:	a86d                	j	80006908 <snprintf+0x12a>
  *s = c;
    80006850:	009b8733          	add	a4,s7,s1
    80006854:	00f70023          	sb	a5,0(a4)
      off += sputc(buf+off, c);
    80006858:	2485                	addiw	s1,s1,1
  for(i = 0; off < sz && (c = fmt[i] & 0xff) != 0; i++){
    8000685a:	2905                	addiw	s2,s2,1
    8000685c:	0b34d663          	bge	s1,s3,80006908 <snprintf+0x12a>
    80006860:	012a07b3          	add	a5,s4,s2
    80006864:	0007c783          	lbu	a5,0(a5)
    80006868:	0007871b          	sext.w	a4,a5
    8000686c:	cfd1                	beqz	a5,80006908 <snprintf+0x12a>
    if(c != '%'){
    8000686e:	ff5711e3          	bne	a4,s5,80006850 <snprintf+0x72>
    c = fmt[++i] & 0xff;
    80006872:	2905                	addiw	s2,s2,1
    80006874:	012a07b3          	add	a5,s4,s2
    80006878:	0007c783          	lbu	a5,0(a5)
    if(c == 0)
    8000687c:	c7d1                	beqz	a5,80006908 <snprintf+0x12a>
    switch(c){
    8000687e:	05678c63          	beq	a5,s6,800068d6 <snprintf+0xf8>
    80006882:	02fb6763          	bltu	s6,a5,800068b0 <snprintf+0xd2>
    80006886:	0b578763          	beq	a5,s5,80006934 <snprintf+0x156>
    8000688a:	0b879b63          	bne	a5,s8,80006940 <snprintf+0x162>
      off += sprintint(buf+off, va_arg(ap, int), 10, 1);
    8000688e:	f8843783          	ld	a5,-120(s0)
    80006892:	00878713          	addi	a4,a5,8
    80006896:	f8e43423          	sd	a4,-120(s0)
    8000689a:	4685                	li	a3,1
    8000689c:	4629                	li	a2,10
    8000689e:	438c                	lw	a1,0(a5)
    800068a0:	009b8533          	add	a0,s7,s1
    800068a4:	00000097          	auipc	ra,0x0
    800068a8:	ea2080e7          	jalr	-350(ra) # 80006746 <sprintint>
    800068ac:	9ca9                	addw	s1,s1,a0
      break;
    800068ae:	b775                	j	8000685a <snprintf+0x7c>
    switch(c){
    800068b0:	09979863          	bne	a5,s9,80006940 <snprintf+0x162>
      off += sprintint(buf+off, va_arg(ap, int), 16, 1);
    800068b4:	f8843783          	ld	a5,-120(s0)
    800068b8:	00878713          	addi	a4,a5,8
    800068bc:	f8e43423          	sd	a4,-120(s0)
    800068c0:	4685                	li	a3,1
    800068c2:	4641                	li	a2,16
    800068c4:	438c                	lw	a1,0(a5)
    800068c6:	009b8533          	add	a0,s7,s1
    800068ca:	00000097          	auipc	ra,0x0
    800068ce:	e7c080e7          	jalr	-388(ra) # 80006746 <sprintint>
    800068d2:	9ca9                	addw	s1,s1,a0
      break;
    800068d4:	b759                	j	8000685a <snprintf+0x7c>
      if((s = va_arg(ap, char*)) == 0)
    800068d6:	f8843783          	ld	a5,-120(s0)
    800068da:	00878713          	addi	a4,a5,8
    800068de:	f8e43423          	sd	a4,-120(s0)
    800068e2:	639c                	ld	a5,0(a5)
    800068e4:	c3b1                	beqz	a5,80006928 <snprintf+0x14a>
      for(; *s && off < sz; s++)
    800068e6:	0007c703          	lbu	a4,0(a5)
    800068ea:	db25                	beqz	a4,8000685a <snprintf+0x7c>
    800068ec:	0134de63          	bge	s1,s3,80006908 <snprintf+0x12a>
    800068f0:	009b86b3          	add	a3,s7,s1
  *s = c;
    800068f4:	00e68023          	sb	a4,0(a3)
        off += sputc(buf+off, *s);
    800068f8:	2485                	addiw	s1,s1,1
      for(; *s && off < sz; s++)
    800068fa:	0785                	addi	a5,a5,1
    800068fc:	0007c703          	lbu	a4,0(a5)
    80006900:	df29                	beqz	a4,8000685a <snprintf+0x7c>
    80006902:	0685                	addi	a3,a3,1
    80006904:	fe9998e3          	bne	s3,s1,800068f4 <snprintf+0x116>
      off += sputc(buf+off, c);
      break;
    }
  }
  return off;
}
    80006908:	8526                	mv	a0,s1
    8000690a:	70e6                	ld	ra,120(sp)
    8000690c:	7446                	ld	s0,112(sp)
    8000690e:	74a6                	ld	s1,104(sp)
    80006910:	7906                	ld	s2,96(sp)
    80006912:	69e6                	ld	s3,88(sp)
    80006914:	6a46                	ld	s4,80(sp)
    80006916:	6aa6                	ld	s5,72(sp)
    80006918:	6b06                	ld	s6,64(sp)
    8000691a:	7be2                	ld	s7,56(sp)
    8000691c:	7c42                	ld	s8,48(sp)
    8000691e:	7ca2                	ld	s9,40(sp)
    80006920:	7d02                	ld	s10,32(sp)
    80006922:	6de2                	ld	s11,24(sp)
    80006924:	614d                	addi	sp,sp,176
    80006926:	8082                	ret
        s = "(null)";
    80006928:	00001797          	auipc	a5,0x1
    8000692c:	6f878793          	addi	a5,a5,1784 # 80008020 <etext+0x20>
      for(; *s && off < sz; s++)
    80006930:	876e                	mv	a4,s11
    80006932:	bf6d                	j	800068ec <snprintf+0x10e>
  *s = c;
    80006934:	009b87b3          	add	a5,s7,s1
    80006938:	01a78023          	sb	s10,0(a5)
      off += sputc(buf+off, '%');
    8000693c:	2485                	addiw	s1,s1,1
      break;
    8000693e:	bf31                	j	8000685a <snprintf+0x7c>
  *s = c;
    80006940:	009b8733          	add	a4,s7,s1
    80006944:	01a70023          	sb	s10,0(a4)
      off += sputc(buf+off, c);
    80006948:	0014871b          	addiw	a4,s1,1
  *s = c;
    8000694c:	975e                	add	a4,a4,s7
    8000694e:	00f70023          	sb	a5,0(a4)
      off += sputc(buf+off, c);
    80006952:	2489                	addiw	s1,s1,2
      break;
    80006954:	b719                	j	8000685a <snprintf+0x7c>
	...

0000000080007000 <_trampoline>:
    80007000:	14051573          	csrrw	a0,sscratch,a0
    80007004:	02153423          	sd	ra,40(a0)
    80007008:	02253823          	sd	sp,48(a0)
    8000700c:	02353c23          	sd	gp,56(a0)
    80007010:	04453023          	sd	tp,64(a0)
    80007014:	04553423          	sd	t0,72(a0)
    80007018:	04653823          	sd	t1,80(a0)
    8000701c:	04753c23          	sd	t2,88(a0)
    80007020:	f120                	sd	s0,96(a0)
    80007022:	f524                	sd	s1,104(a0)
    80007024:	fd2c                	sd	a1,120(a0)
    80007026:	e150                	sd	a2,128(a0)
    80007028:	e554                	sd	a3,136(a0)
    8000702a:	e958                	sd	a4,144(a0)
    8000702c:	ed5c                	sd	a5,152(a0)
    8000702e:	0b053023          	sd	a6,160(a0)
    80007032:	0b153423          	sd	a7,168(a0)
    80007036:	0b253823          	sd	s2,176(a0)
    8000703a:	0b353c23          	sd	s3,184(a0)
    8000703e:	0d453023          	sd	s4,192(a0)
    80007042:	0d553423          	sd	s5,200(a0)
    80007046:	0d653823          	sd	s6,208(a0)
    8000704a:	0d753c23          	sd	s7,216(a0)
    8000704e:	0f853023          	sd	s8,224(a0)
    80007052:	0f953423          	sd	s9,232(a0)
    80007056:	0fa53823          	sd	s10,240(a0)
    8000705a:	0fb53c23          	sd	s11,248(a0)
    8000705e:	11c53023          	sd	t3,256(a0)
    80007062:	11d53423          	sd	t4,264(a0)
    80007066:	11e53823          	sd	t5,272(a0)
    8000706a:	11f53c23          	sd	t6,280(a0)
    8000706e:	140022f3          	csrr	t0,sscratch
    80007072:	06553823          	sd	t0,112(a0)
    80007076:	00853103          	ld	sp,8(a0)
    8000707a:	02053203          	ld	tp,32(a0)
    8000707e:	01053283          	ld	t0,16(a0)
    80007082:	00053303          	ld	t1,0(a0)
    80007086:	18031073          	csrw	satp,t1
    8000708a:	12000073          	sfence.vma
    8000708e:	8282                	jr	t0

0000000080007090 <userret>:
    80007090:	18059073          	csrw	satp,a1
    80007094:	12000073          	sfence.vma
    80007098:	07053283          	ld	t0,112(a0)
    8000709c:	14029073          	csrw	sscratch,t0
    800070a0:	02853083          	ld	ra,40(a0)
    800070a4:	03053103          	ld	sp,48(a0)
    800070a8:	03853183          	ld	gp,56(a0)
    800070ac:	04053203          	ld	tp,64(a0)
    800070b0:	04853283          	ld	t0,72(a0)
    800070b4:	05053303          	ld	t1,80(a0)
    800070b8:	05853383          	ld	t2,88(a0)
    800070bc:	7120                	ld	s0,96(a0)
    800070be:	7524                	ld	s1,104(a0)
    800070c0:	7d2c                	ld	a1,120(a0)
    800070c2:	6150                	ld	a2,128(a0)
    800070c4:	6554                	ld	a3,136(a0)
    800070c6:	6958                	ld	a4,144(a0)
    800070c8:	6d5c                	ld	a5,152(a0)
    800070ca:	0a053803          	ld	a6,160(a0)
    800070ce:	0a853883          	ld	a7,168(a0)
    800070d2:	0b053903          	ld	s2,176(a0)
    800070d6:	0b853983          	ld	s3,184(a0)
    800070da:	0c053a03          	ld	s4,192(a0)
    800070de:	0c853a83          	ld	s5,200(a0)
    800070e2:	0d053b03          	ld	s6,208(a0)
    800070e6:	0d853b83          	ld	s7,216(a0)
    800070ea:	0e053c03          	ld	s8,224(a0)
    800070ee:	0e853c83          	ld	s9,232(a0)
    800070f2:	0f053d03          	ld	s10,240(a0)
    800070f6:	0f853d83          	ld	s11,248(a0)
    800070fa:	10053e03          	ld	t3,256(a0)
    800070fe:	10853e83          	ld	t4,264(a0)
    80007102:	11053f03          	ld	t5,272(a0)
    80007106:	11853f83          	ld	t6,280(a0)
    8000710a:	14051573          	csrrw	a0,sscratch,a0
    8000710e:	10200073          	sret
	...

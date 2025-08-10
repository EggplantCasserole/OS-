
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
    80000060:	df478793          	addi	a5,a5,-524 # 80005e50 <timervec>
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
    80000094:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7fdb87ff>
    80000098:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    8000009a:	6705                	lui	a4,0x1
    8000009c:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    800000a0:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    800000a2:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    800000a6:	00001797          	auipc	a5,0x1
    800000aa:	f7878793          	addi	a5,a5,-136 # 8000101e <main>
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
    80000110:	c64080e7          	jalr	-924(ra) # 80000d70 <acquire>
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
    8000012a:	5c2080e7          	jalr	1474(ra) # 800026e8 <either_copyin>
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
    80000152:	cd6080e7          	jalr	-810(ra) # 80000e24 <release>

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
    800001a2:	bd2080e7          	jalr	-1070(ra) # 80000d70 <acquire>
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
    800001d2:	a52080e7          	jalr	-1454(ra) # 80001c20 <myproc>
    800001d6:	591c                	lw	a5,48(a0)
    800001d8:	e7b5                	bnez	a5,80000244 <consoleread+0xd6>
      sleep(&cons.r, &cons.lock);
    800001da:	85ce                	mv	a1,s3
    800001dc:	854a                	mv	a0,s2
    800001de:	00002097          	auipc	ra,0x2
    800001e2:	252080e7          	jalr	594(ra) # 80002430 <sleep>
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
    8000021e:	478080e7          	jalr	1144(ra) # 80002692 <either_copyout>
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
    8000023a:	bee080e7          	jalr	-1042(ra) # 80000e24 <release>

  return target - n;
    8000023e:	414b853b          	subw	a0,s7,s4
    80000242:	a811                	j	80000256 <consoleread+0xe8>
        release(&cons.lock);
    80000244:	00011517          	auipc	a0,0x11
    80000248:	5ec50513          	addi	a0,a0,1516 # 80011830 <cons>
    8000024c:	00001097          	auipc	ra,0x1
    80000250:	bd8080e7          	jalr	-1064(ra) # 80000e24 <release>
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
    800002e2:	a92080e7          	jalr	-1390(ra) # 80000d70 <acquire>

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
    80000300:	442080e7          	jalr	1090(ra) # 8000273e <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    80000304:	00011517          	auipc	a0,0x11
    80000308:	52c50513          	addi	a0,a0,1324 # 80011830 <cons>
    8000030c:	00001097          	auipc	ra,0x1
    80000310:	b18080e7          	jalr	-1256(ra) # 80000e24 <release>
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
    80000454:	166080e7          	jalr	358(ra) # 800025b6 <wakeup>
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
    80000472:	00001097          	auipc	ra,0x1
    80000476:	86e080e7          	jalr	-1938(ra) # 80000ce0 <initlock>

  uartinit();
    8000047a:	00000097          	auipc	ra,0x0
    8000047e:	330080e7          	jalr	816(ra) # 800007aa <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000482:	00241797          	auipc	a5,0x241
    80000486:	54678793          	addi	a5,a5,1350 # 802419c8 <devsw>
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
    8000057a:	b5a50513          	addi	a0,a0,-1190 # 800080d0 <digits+0x90>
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
    8000060e:	766080e7          	jalr	1894(ra) # 80000d70 <acquire>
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
    80000772:	6b6080e7          	jalr	1718(ra) # 80000e24 <release>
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
    80000798:	54c080e7          	jalr	1356(ra) # 80000ce0 <initlock>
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
    800007ee:	4f6080e7          	jalr	1270(ra) # 80000ce0 <initlock>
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
    8000080a:	51e080e7          	jalr	1310(ra) # 80000d24 <push_off>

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
    8000083c:	58c080e7          	jalr	1420(ra) # 80000dc4 <pop_off>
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
    800008ba:	d00080e7          	jalr	-768(ra) # 800025b6 <wakeup>
    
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
    800008fe:	476080e7          	jalr	1142(ra) # 80000d70 <acquire>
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
    80000954:	ae0080e7          	jalr	-1312(ra) # 80002430 <sleep>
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
    80000998:	490080e7          	jalr	1168(ra) # 80000e24 <release>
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
    80000a04:	370080e7          	jalr	880(ra) # 80000d70 <acquire>
  uartstart();
    80000a08:	00000097          	auipc	ra,0x0
    80000a0c:	e42080e7          	jalr	-446(ra) # 8000084a <uartstart>
  release(&uart_tx_lock);
    80000a10:	8526                	mv	a0,s1
    80000a12:	00000097          	auipc	ra,0x0
    80000a16:	412080e7          	jalr	1042(ra) # 80000e24 <release>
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
    80000a34:	e3b5                	bnez	a5,80000a98 <kfree+0x74>
    80000a36:	84aa                	mv	s1,a0
    80000a38:	00245797          	auipc	a5,0x245
    80000a3c:	5c878793          	addi	a5,a5,1480 # 80246000 <end>
    80000a40:	04f56c63          	bltu	a0,a5,80000a98 <kfree+0x74>
    80000a44:	47c5                	li	a5,17
    80000a46:	07ee                	slli	a5,a5,0x1b
    80000a48:	04f57863          	bgeu	a0,a5,80000a98 <kfree+0x74>
    panic("kfree");

  acquire(&pageRef.lock); // acquire the lock for pageRef
    80000a4c:	00011517          	auipc	a0,0x11
    80000a50:	f0450513          	addi	a0,a0,-252 # 80011950 <pageRef>
    80000a54:	00000097          	auipc	ra,0x0
    80000a58:	31c080e7          	jalr	796(ra) # 80000d70 <acquire>

  // not referred now
  if(--pageRef.refCnt[PA2IDX(pa)] <= 0) {
    80000a5c:	00c4d793          	srli	a5,s1,0xc
    80000a60:	0791                	addi	a5,a5,4
    80000a62:	078a                	slli	a5,a5,0x2
    80000a64:	00011717          	auipc	a4,0x11
    80000a68:	eec70713          	addi	a4,a4,-276 # 80011950 <pageRef>
    80000a6c:	97ba                	add	a5,a5,a4
    80000a6e:	4798                	lw	a4,8(a5)
    80000a70:	377d                	addiw	a4,a4,-1
    80000a72:	0007069b          	sext.w	a3,a4
    80000a76:	c798                	sw	a4,8(a5)
    80000a78:	02d05863          	blez	a3,80000aa8 <kfree+0x84>
    acquire(&kmem.lock);
    r->next = kmem.freelist;
    kmem.freelist = r;
    release(&kmem.lock);    
  }
  release(&pageRef.lock);
    80000a7c:	00011517          	auipc	a0,0x11
    80000a80:	ed450513          	addi	a0,a0,-300 # 80011950 <pageRef>
    80000a84:	00000097          	auipc	ra,0x0
    80000a88:	3a0080e7          	jalr	928(ra) # 80000e24 <release>
}
    80000a8c:	60e2                	ld	ra,24(sp)
    80000a8e:	6442                	ld	s0,16(sp)
    80000a90:	64a2                	ld	s1,8(sp)
    80000a92:	6902                	ld	s2,0(sp)
    80000a94:	6105                	addi	sp,sp,32
    80000a96:	8082                	ret
    panic("kfree");
    80000a98:	00007517          	auipc	a0,0x7
    80000a9c:	5c850513          	addi	a0,a0,1480 # 80008060 <digits+0x20>
    80000aa0:	00000097          	auipc	ra,0x0
    80000aa4:	aa8080e7          	jalr	-1368(ra) # 80000548 <panic>
    memset(pa, 1, PGSIZE);    // fill with junk
    80000aa8:	6605                	lui	a2,0x1
    80000aaa:	4585                	li	a1,1
    80000aac:	8526                	mv	a0,s1
    80000aae:	00000097          	auipc	ra,0x0
    80000ab2:	3be080e7          	jalr	958(ra) # 80000e6c <memset>
    acquire(&kmem.lock);
    80000ab6:	00011917          	auipc	s2,0x11
    80000aba:	e7a90913          	addi	s2,s2,-390 # 80011930 <kmem>
    80000abe:	854a                	mv	a0,s2
    80000ac0:	00000097          	auipc	ra,0x0
    80000ac4:	2b0080e7          	jalr	688(ra) # 80000d70 <acquire>
    r->next = kmem.freelist;
    80000ac8:	01893783          	ld	a5,24(s2)
    80000acc:	e09c                	sd	a5,0(s1)
    kmem.freelist = r;
    80000ace:	00993c23          	sd	s1,24(s2)
    release(&kmem.lock);    
    80000ad2:	854a                	mv	a0,s2
    80000ad4:	00000097          	auipc	ra,0x0
    80000ad8:	350080e7          	jalr	848(ra) # 80000e24 <release>
    80000adc:	b745                	j	80000a7c <kfree+0x58>

0000000080000ade <freerange>:
{
    80000ade:	7179                	addi	sp,sp,-48
    80000ae0:	f406                	sd	ra,40(sp)
    80000ae2:	f022                	sd	s0,32(sp)
    80000ae4:	ec26                	sd	s1,24(sp)
    80000ae6:	e84a                	sd	s2,16(sp)
    80000ae8:	e44e                	sd	s3,8(sp)
    80000aea:	e052                	sd	s4,0(sp)
    80000aec:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000aee:	6785                	lui	a5,0x1
    80000af0:	fff78493          	addi	s1,a5,-1 # fff <_entry-0x7ffff001>
    80000af4:	94aa                	add	s1,s1,a0
    80000af6:	757d                	lui	a0,0xfffff
    80000af8:	8ce9                	and	s1,s1,a0
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000afa:	94be                	add	s1,s1,a5
    80000afc:	0095ee63          	bltu	a1,s1,80000b18 <freerange+0x3a>
    80000b00:	892e                	mv	s2,a1
    kfree(p);
    80000b02:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000b04:	6985                	lui	s3,0x1
    kfree(p);
    80000b06:	01448533          	add	a0,s1,s4
    80000b0a:	00000097          	auipc	ra,0x0
    80000b0e:	f1a080e7          	jalr	-230(ra) # 80000a24 <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000b12:	94ce                	add	s1,s1,s3
    80000b14:	fe9979e3          	bgeu	s2,s1,80000b06 <freerange+0x28>
}
    80000b18:	70a2                	ld	ra,40(sp)
    80000b1a:	7402                	ld	s0,32(sp)
    80000b1c:	64e2                	ld	s1,24(sp)
    80000b1e:	6942                	ld	s2,16(sp)
    80000b20:	69a2                	ld	s3,8(sp)
    80000b22:	6a02                	ld	s4,0(sp)
    80000b24:	6145                	addi	sp,sp,48
    80000b26:	8082                	ret

0000000080000b28 <kinit>:
{
    80000b28:	1141                	addi	sp,sp,-16
    80000b2a:	e406                	sd	ra,8(sp)
    80000b2c:	e022                	sd	s0,0(sp)
    80000b2e:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000b30:	00007597          	auipc	a1,0x7
    80000b34:	53858593          	addi	a1,a1,1336 # 80008068 <digits+0x28>
    80000b38:	00011517          	auipc	a0,0x11
    80000b3c:	df850513          	addi	a0,a0,-520 # 80011930 <kmem>
    80000b40:	00000097          	auipc	ra,0x0
    80000b44:	1a0080e7          	jalr	416(ra) # 80000ce0 <initlock>
  initlock(&pageRef.lock, "pageRef"); // initialize the lock for pageRef
    80000b48:	00007597          	auipc	a1,0x7
    80000b4c:	52858593          	addi	a1,a1,1320 # 80008070 <digits+0x30>
    80000b50:	00011517          	auipc	a0,0x11
    80000b54:	e0050513          	addi	a0,a0,-512 # 80011950 <pageRef>
    80000b58:	00000097          	auipc	ra,0x0
    80000b5c:	188080e7          	jalr	392(ra) # 80000ce0 <initlock>
  freerange(end, (void*)PHYSTOP);
    80000b60:	45c5                	li	a1,17
    80000b62:	05ee                	slli	a1,a1,0x1b
    80000b64:	00245517          	auipc	a0,0x245
    80000b68:	49c50513          	addi	a0,a0,1180 # 80246000 <end>
    80000b6c:	00000097          	auipc	ra,0x0
    80000b70:	f72080e7          	jalr	-142(ra) # 80000ade <freerange>
}
    80000b74:	60a2                	ld	ra,8(sp)
    80000b76:	6402                	ld	s0,0(sp)
    80000b78:	0141                	addi	sp,sp,16
    80000b7a:	8082                	ret

0000000080000b7c <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b7c:	1101                	addi	sp,sp,-32
    80000b7e:	ec06                	sd	ra,24(sp)
    80000b80:	e822                	sd	s0,16(sp)
    80000b82:	e426                	sd	s1,8(sp)
    80000b84:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b86:	00011497          	auipc	s1,0x11
    80000b8a:	daa48493          	addi	s1,s1,-598 # 80011930 <kmem>
    80000b8e:	8526                	mv	a0,s1
    80000b90:	00000097          	auipc	ra,0x0
    80000b94:	1e0080e7          	jalr	480(ra) # 80000d70 <acquire>
  r = kmem.freelist;
    80000b98:	6c84                	ld	s1,24(s1)
  if(r)
    80000b9a:	c0b9                	beqz	s1,80000be0 <kalloc+0x64>
    kmem.freelist = r->next;
    80000b9c:	609c                	ld	a5,0(s1)
    80000b9e:	00011517          	auipc	a0,0x11
    80000ba2:	d9250513          	addi	a0,a0,-622 # 80011930 <kmem>
    80000ba6:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000ba8:	00000097          	auipc	ra,0x0
    80000bac:	27c080e7          	jalr	636(ra) # 80000e24 <release>

  if(r){
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000bb0:	6605                	lui	a2,0x1
    80000bb2:	4595                	li	a1,5
    80000bb4:	8526                	mv	a0,s1
    80000bb6:	00000097          	auipc	ra,0x0
    80000bba:	2b6080e7          	jalr	694(ra) # 80000e6c <memset>
    pageRef.refCnt[PA2IDX(r)] = 1;
    80000bbe:	00c4d793          	srli	a5,s1,0xc
    80000bc2:	0791                	addi	a5,a5,4
    80000bc4:	078a                	slli	a5,a5,0x2
    80000bc6:	00011717          	auipc	a4,0x11
    80000bca:	d8a70713          	addi	a4,a4,-630 # 80011950 <pageRef>
    80000bce:	97ba                	add	a5,a5,a4
    80000bd0:	4705                	li	a4,1
    80000bd2:	c798                	sw	a4,8(a5)
    }
  return (void*)r;
}
    80000bd4:	8526                	mv	a0,s1
    80000bd6:	60e2                	ld	ra,24(sp)
    80000bd8:	6442                	ld	s0,16(sp)
    80000bda:	64a2                	ld	s1,8(sp)
    80000bdc:	6105                	addi	sp,sp,32
    80000bde:	8082                	ret
  release(&kmem.lock);
    80000be0:	00011517          	auipc	a0,0x11
    80000be4:	d5050513          	addi	a0,a0,-688 # 80011930 <kmem>
    80000be8:	00000097          	auipc	ra,0x0
    80000bec:	23c080e7          	jalr	572(ra) # 80000e24 <release>
  if(r){
    80000bf0:	b7d5                	j	80000bd4 <kalloc+0x58>

0000000080000bf2 <kTry_pgclone>:
// if clone is needed
void *kTry_pgclone(void *pa) {
    80000bf2:	7179                	addi	sp,sp,-48
    80000bf4:	f406                	sd	ra,40(sp)
    80000bf6:	f022                	sd	s0,32(sp)
    80000bf8:	ec26                	sd	s1,24(sp)
    80000bfa:	e84a                	sd	s2,16(sp)
    80000bfc:	e44e                	sd	s3,8(sp)
    80000bfe:	1800                	addi	s0,sp,48
    80000c00:	892a                	mv	s2,a0
    acquire(&pageRef.lock);
    80000c02:	00011517          	auipc	a0,0x11
    80000c06:	d4e50513          	addi	a0,a0,-690 # 80011950 <pageRef>
    80000c0a:	00000097          	auipc	ra,0x0
    80000c0e:	166080e7          	jalr	358(ra) # 80000d70 <acquire>

    // if it only belongs to me
    if(pageRef.refCnt[PA2IDX(pa)] <= 1) {
    80000c12:	00c95493          	srli	s1,s2,0xc
    80000c16:	00448793          	addi	a5,s1,4
    80000c1a:	00279713          	slli	a4,a5,0x2
    80000c1e:	00011797          	auipc	a5,0x11
    80000c22:	d3278793          	addi	a5,a5,-718 # 80011950 <pageRef>
    80000c26:	97ba                	add	a5,a5,a4
    80000c28:	4798                	lw	a4,8(a5)
    80000c2a:	4785                	li	a5,1
    80000c2c:	04e7d463          	bge	a5,a4,80000c74 <kTry_pgclone+0x82>
        release(&pageRef.lock);
        return pa;
    }

    // apply for a new page
    uint64 newpa = (uint64)kalloc();
    80000c30:	00000097          	auipc	ra,0x0
    80000c34:	f4c080e7          	jalr	-180(ra) # 80000b7c <kalloc>
    80000c38:	89aa                	mv	s3,a0

    if(newpa == 0) {
    80000c3a:	c539                	beqz	a0,80000c88 <kTry_pgclone+0x96>
        release(&pageRef.lock);
        return 0;
    }

    // copy old data to new one
    memmove((void*)newpa, (void*)pa, PGSIZE);
    80000c3c:	6605                	lui	a2,0x1
    80000c3e:	85ca                	mv	a1,s2
    80000c40:	00000097          	auipc	ra,0x0
    80000c44:	28c080e7          	jalr	652(ra) # 80000ecc <memmove>

    // refCnt of old page dec
    pageRef.refCnt[PA2IDX(pa)]--;
    80000c48:	00011517          	auipc	a0,0x11
    80000c4c:	d0850513          	addi	a0,a0,-760 # 80011950 <pageRef>
    80000c50:	0491                	addi	s1,s1,4
    80000c52:	048a                	slli	s1,s1,0x2
    80000c54:	94aa                	add	s1,s1,a0
    80000c56:	449c                	lw	a5,8(s1)
    80000c58:	37fd                	addiw	a5,a5,-1
    80000c5a:	c49c                	sw	a5,8(s1)

    release(&pageRef.lock);
    80000c5c:	00000097          	auipc	ra,0x0
    80000c60:	1c8080e7          	jalr	456(ra) # 80000e24 <release>
    return (void*)newpa;
}
    80000c64:	854e                	mv	a0,s3
    80000c66:	70a2                	ld	ra,40(sp)
    80000c68:	7402                	ld	s0,32(sp)
    80000c6a:	64e2                	ld	s1,24(sp)
    80000c6c:	6942                	ld	s2,16(sp)
    80000c6e:	69a2                	ld	s3,8(sp)
    80000c70:	6145                	addi	sp,sp,48
    80000c72:	8082                	ret
        release(&pageRef.lock);
    80000c74:	00011517          	auipc	a0,0x11
    80000c78:	cdc50513          	addi	a0,a0,-804 # 80011950 <pageRef>
    80000c7c:	00000097          	auipc	ra,0x0
    80000c80:	1a8080e7          	jalr	424(ra) # 80000e24 <release>
        return pa;
    80000c84:	89ca                	mv	s3,s2
    80000c86:	bff9                	j	80000c64 <kTry_pgclone+0x72>
        release(&pageRef.lock);
    80000c88:	00011517          	auipc	a0,0x11
    80000c8c:	cc850513          	addi	a0,a0,-824 # 80011950 <pageRef>
    80000c90:	00000097          	auipc	ra,0x0
    80000c94:	194080e7          	jalr	404(ra) # 80000e24 <release>
        return 0;
    80000c98:	b7f1                	j	80000c64 <kTry_pgclone+0x72>

0000000080000c9a <kparef_inc>:

// inc the refCnt
void kparef_inc(void *pa) {
    80000c9a:	1101                	addi	sp,sp,-32
    80000c9c:	ec06                	sd	ra,24(sp)
    80000c9e:	e822                	sd	s0,16(sp)
    80000ca0:	e426                	sd	s1,8(sp)
    80000ca2:	1000                	addi	s0,sp,32
    80000ca4:	84aa                	mv	s1,a0
    acquire(&pageRef.lock);
    80000ca6:	00011517          	auipc	a0,0x11
    80000caa:	caa50513          	addi	a0,a0,-854 # 80011950 <pageRef>
    80000cae:	00000097          	auipc	ra,0x0
    80000cb2:	0c2080e7          	jalr	194(ra) # 80000d70 <acquire>
    pageRef.refCnt[PA2IDX(pa)]++;
    80000cb6:	00c4d793          	srli	a5,s1,0xc
    80000cba:	00011517          	auipc	a0,0x11
    80000cbe:	c9650513          	addi	a0,a0,-874 # 80011950 <pageRef>
    80000cc2:	0791                	addi	a5,a5,4
    80000cc4:	078a                	slli	a5,a5,0x2
    80000cc6:	97aa                	add	a5,a5,a0
    80000cc8:	4798                	lw	a4,8(a5)
    80000cca:	2705                	addiw	a4,a4,1
    80000ccc:	c798                	sw	a4,8(a5)
    release(&pageRef.lock);
    80000cce:	00000097          	auipc	ra,0x0
    80000cd2:	156080e7          	jalr	342(ra) # 80000e24 <release>
}
    80000cd6:	60e2                	ld	ra,24(sp)
    80000cd8:	6442                	ld	s0,16(sp)
    80000cda:	64a2                	ld	s1,8(sp)
    80000cdc:	6105                	addi	sp,sp,32
    80000cde:	8082                	ret

0000000080000ce0 <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000ce0:	1141                	addi	sp,sp,-16
    80000ce2:	e422                	sd	s0,8(sp)
    80000ce4:	0800                	addi	s0,sp,16
  lk->name = name;
    80000ce6:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000ce8:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000cec:	00053823          	sd	zero,16(a0)
}
    80000cf0:	6422                	ld	s0,8(sp)
    80000cf2:	0141                	addi	sp,sp,16
    80000cf4:	8082                	ret

0000000080000cf6 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000cf6:	411c                	lw	a5,0(a0)
    80000cf8:	e399                	bnez	a5,80000cfe <holding+0x8>
    80000cfa:	4501                	li	a0,0
  return r;
}
    80000cfc:	8082                	ret
{
    80000cfe:	1101                	addi	sp,sp,-32
    80000d00:	ec06                	sd	ra,24(sp)
    80000d02:	e822                	sd	s0,16(sp)
    80000d04:	e426                	sd	s1,8(sp)
    80000d06:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000d08:	6904                	ld	s1,16(a0)
    80000d0a:	00001097          	auipc	ra,0x1
    80000d0e:	efa080e7          	jalr	-262(ra) # 80001c04 <mycpu>
    80000d12:	40a48533          	sub	a0,s1,a0
    80000d16:	00153513          	seqz	a0,a0
}
    80000d1a:	60e2                	ld	ra,24(sp)
    80000d1c:	6442                	ld	s0,16(sp)
    80000d1e:	64a2                	ld	s1,8(sp)
    80000d20:	6105                	addi	sp,sp,32
    80000d22:	8082                	ret

0000000080000d24 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000d24:	1101                	addi	sp,sp,-32
    80000d26:	ec06                	sd	ra,24(sp)
    80000d28:	e822                	sd	s0,16(sp)
    80000d2a:	e426                	sd	s1,8(sp)
    80000d2c:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000d2e:	100024f3          	csrr	s1,sstatus
    80000d32:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000d36:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000d38:	10079073          	csrw	sstatus,a5
  int old = intr_get();

  intr_off();
  if(mycpu()->noff == 0)
    80000d3c:	00001097          	auipc	ra,0x1
    80000d40:	ec8080e7          	jalr	-312(ra) # 80001c04 <mycpu>
    80000d44:	5d3c                	lw	a5,120(a0)
    80000d46:	cf89                	beqz	a5,80000d60 <push_off+0x3c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000d48:	00001097          	auipc	ra,0x1
    80000d4c:	ebc080e7          	jalr	-324(ra) # 80001c04 <mycpu>
    80000d50:	5d3c                	lw	a5,120(a0)
    80000d52:	2785                	addiw	a5,a5,1
    80000d54:	dd3c                	sw	a5,120(a0)
}
    80000d56:	60e2                	ld	ra,24(sp)
    80000d58:	6442                	ld	s0,16(sp)
    80000d5a:	64a2                	ld	s1,8(sp)
    80000d5c:	6105                	addi	sp,sp,32
    80000d5e:	8082                	ret
    mycpu()->intena = old;
    80000d60:	00001097          	auipc	ra,0x1
    80000d64:	ea4080e7          	jalr	-348(ra) # 80001c04 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000d68:	8085                	srli	s1,s1,0x1
    80000d6a:	8885                	andi	s1,s1,1
    80000d6c:	dd64                	sw	s1,124(a0)
    80000d6e:	bfe9                	j	80000d48 <push_off+0x24>

0000000080000d70 <acquire>:
{
    80000d70:	1101                	addi	sp,sp,-32
    80000d72:	ec06                	sd	ra,24(sp)
    80000d74:	e822                	sd	s0,16(sp)
    80000d76:	e426                	sd	s1,8(sp)
    80000d78:	1000                	addi	s0,sp,32
    80000d7a:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000d7c:	00000097          	auipc	ra,0x0
    80000d80:	fa8080e7          	jalr	-88(ra) # 80000d24 <push_off>
  if(holding(lk))
    80000d84:	8526                	mv	a0,s1
    80000d86:	00000097          	auipc	ra,0x0
    80000d8a:	f70080e7          	jalr	-144(ra) # 80000cf6 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000d8e:	4705                	li	a4,1
  if(holding(lk))
    80000d90:	e115                	bnez	a0,80000db4 <acquire+0x44>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000d92:	87ba                	mv	a5,a4
    80000d94:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000d98:	2781                	sext.w	a5,a5
    80000d9a:	ffe5                	bnez	a5,80000d92 <acquire+0x22>
  __sync_synchronize();
    80000d9c:	0ff0000f          	fence
  lk->cpu = mycpu();
    80000da0:	00001097          	auipc	ra,0x1
    80000da4:	e64080e7          	jalr	-412(ra) # 80001c04 <mycpu>
    80000da8:	e888                	sd	a0,16(s1)
}
    80000daa:	60e2                	ld	ra,24(sp)
    80000dac:	6442                	ld	s0,16(sp)
    80000dae:	64a2                	ld	s1,8(sp)
    80000db0:	6105                	addi	sp,sp,32
    80000db2:	8082                	ret
    panic("acquire");
    80000db4:	00007517          	auipc	a0,0x7
    80000db8:	2c450513          	addi	a0,a0,708 # 80008078 <digits+0x38>
    80000dbc:	fffff097          	auipc	ra,0xfffff
    80000dc0:	78c080e7          	jalr	1932(ra) # 80000548 <panic>

0000000080000dc4 <pop_off>:

void
pop_off(void)
{
    80000dc4:	1141                	addi	sp,sp,-16
    80000dc6:	e406                	sd	ra,8(sp)
    80000dc8:	e022                	sd	s0,0(sp)
    80000dca:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000dcc:	00001097          	auipc	ra,0x1
    80000dd0:	e38080e7          	jalr	-456(ra) # 80001c04 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000dd4:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000dd8:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000dda:	e78d                	bnez	a5,80000e04 <pop_off+0x40>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000ddc:	5d3c                	lw	a5,120(a0)
    80000dde:	02f05b63          	blez	a5,80000e14 <pop_off+0x50>
    panic("pop_off");
  c->noff -= 1;
    80000de2:	37fd                	addiw	a5,a5,-1
    80000de4:	0007871b          	sext.w	a4,a5
    80000de8:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000dea:	eb09                	bnez	a4,80000dfc <pop_off+0x38>
    80000dec:	5d7c                	lw	a5,124(a0)
    80000dee:	c799                	beqz	a5,80000dfc <pop_off+0x38>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000df0:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000df4:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000df8:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000dfc:	60a2                	ld	ra,8(sp)
    80000dfe:	6402                	ld	s0,0(sp)
    80000e00:	0141                	addi	sp,sp,16
    80000e02:	8082                	ret
    panic("pop_off - interruptible");
    80000e04:	00007517          	auipc	a0,0x7
    80000e08:	27c50513          	addi	a0,a0,636 # 80008080 <digits+0x40>
    80000e0c:	fffff097          	auipc	ra,0xfffff
    80000e10:	73c080e7          	jalr	1852(ra) # 80000548 <panic>
    panic("pop_off");
    80000e14:	00007517          	auipc	a0,0x7
    80000e18:	28450513          	addi	a0,a0,644 # 80008098 <digits+0x58>
    80000e1c:	fffff097          	auipc	ra,0xfffff
    80000e20:	72c080e7          	jalr	1836(ra) # 80000548 <panic>

0000000080000e24 <release>:
{
    80000e24:	1101                	addi	sp,sp,-32
    80000e26:	ec06                	sd	ra,24(sp)
    80000e28:	e822                	sd	s0,16(sp)
    80000e2a:	e426                	sd	s1,8(sp)
    80000e2c:	1000                	addi	s0,sp,32
    80000e2e:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000e30:	00000097          	auipc	ra,0x0
    80000e34:	ec6080e7          	jalr	-314(ra) # 80000cf6 <holding>
    80000e38:	c115                	beqz	a0,80000e5c <release+0x38>
  lk->cpu = 0;
    80000e3a:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000e3e:	0ff0000f          	fence
  __sync_lock_release(&lk->locked);
    80000e42:	0f50000f          	fence	iorw,ow
    80000e46:	0804a02f          	amoswap.w	zero,zero,(s1)
  pop_off();
    80000e4a:	00000097          	auipc	ra,0x0
    80000e4e:	f7a080e7          	jalr	-134(ra) # 80000dc4 <pop_off>
}
    80000e52:	60e2                	ld	ra,24(sp)
    80000e54:	6442                	ld	s0,16(sp)
    80000e56:	64a2                	ld	s1,8(sp)
    80000e58:	6105                	addi	sp,sp,32
    80000e5a:	8082                	ret
    panic("release");
    80000e5c:	00007517          	auipc	a0,0x7
    80000e60:	24450513          	addi	a0,a0,580 # 800080a0 <digits+0x60>
    80000e64:	fffff097          	auipc	ra,0xfffff
    80000e68:	6e4080e7          	jalr	1764(ra) # 80000548 <panic>

0000000080000e6c <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000e6c:	1141                	addi	sp,sp,-16
    80000e6e:	e422                	sd	s0,8(sp)
    80000e70:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000e72:	ce09                	beqz	a2,80000e8c <memset+0x20>
    80000e74:	87aa                	mv	a5,a0
    80000e76:	fff6071b          	addiw	a4,a2,-1
    80000e7a:	1702                	slli	a4,a4,0x20
    80000e7c:	9301                	srli	a4,a4,0x20
    80000e7e:	0705                	addi	a4,a4,1
    80000e80:	972a                	add	a4,a4,a0
    cdst[i] = c;
    80000e82:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000e86:	0785                	addi	a5,a5,1
    80000e88:	fee79de3          	bne	a5,a4,80000e82 <memset+0x16>
  }
  return dst;
}
    80000e8c:	6422                	ld	s0,8(sp)
    80000e8e:	0141                	addi	sp,sp,16
    80000e90:	8082                	ret

0000000080000e92 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000e92:	1141                	addi	sp,sp,-16
    80000e94:	e422                	sd	s0,8(sp)
    80000e96:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000e98:	ca05                	beqz	a2,80000ec8 <memcmp+0x36>
    80000e9a:	fff6069b          	addiw	a3,a2,-1
    80000e9e:	1682                	slli	a3,a3,0x20
    80000ea0:	9281                	srli	a3,a3,0x20
    80000ea2:	0685                	addi	a3,a3,1
    80000ea4:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000ea6:	00054783          	lbu	a5,0(a0)
    80000eaa:	0005c703          	lbu	a4,0(a1)
    80000eae:	00e79863          	bne	a5,a4,80000ebe <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000eb2:	0505                	addi	a0,a0,1
    80000eb4:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000eb6:	fed518e3          	bne	a0,a3,80000ea6 <memcmp+0x14>
  }

  return 0;
    80000eba:	4501                	li	a0,0
    80000ebc:	a019                	j	80000ec2 <memcmp+0x30>
      return *s1 - *s2;
    80000ebe:	40e7853b          	subw	a0,a5,a4
}
    80000ec2:	6422                	ld	s0,8(sp)
    80000ec4:	0141                	addi	sp,sp,16
    80000ec6:	8082                	ret
  return 0;
    80000ec8:	4501                	li	a0,0
    80000eca:	bfe5                	j	80000ec2 <memcmp+0x30>

0000000080000ecc <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000ecc:	1141                	addi	sp,sp,-16
    80000ece:	e422                	sd	s0,8(sp)
    80000ed0:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000ed2:	00a5f963          	bgeu	a1,a0,80000ee4 <memmove+0x18>
    80000ed6:	02061713          	slli	a4,a2,0x20
    80000eda:	9301                	srli	a4,a4,0x20
    80000edc:	00e587b3          	add	a5,a1,a4
    80000ee0:	02f56563          	bltu	a0,a5,80000f0a <memmove+0x3e>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000ee4:	fff6069b          	addiw	a3,a2,-1
    80000ee8:	ce11                	beqz	a2,80000f04 <memmove+0x38>
    80000eea:	1682                	slli	a3,a3,0x20
    80000eec:	9281                	srli	a3,a3,0x20
    80000eee:	0685                	addi	a3,a3,1
    80000ef0:	96ae                	add	a3,a3,a1
    80000ef2:	87aa                	mv	a5,a0
      *d++ = *s++;
    80000ef4:	0585                	addi	a1,a1,1
    80000ef6:	0785                	addi	a5,a5,1
    80000ef8:	fff5c703          	lbu	a4,-1(a1)
    80000efc:	fee78fa3          	sb	a4,-1(a5)
    while(n-- > 0)
    80000f00:	fed59ae3          	bne	a1,a3,80000ef4 <memmove+0x28>

  return dst;
}
    80000f04:	6422                	ld	s0,8(sp)
    80000f06:	0141                	addi	sp,sp,16
    80000f08:	8082                	ret
    d += n;
    80000f0a:	972a                	add	a4,a4,a0
    while(n-- > 0)
    80000f0c:	fff6069b          	addiw	a3,a2,-1
    80000f10:	da75                	beqz	a2,80000f04 <memmove+0x38>
    80000f12:	02069613          	slli	a2,a3,0x20
    80000f16:	9201                	srli	a2,a2,0x20
    80000f18:	fff64613          	not	a2,a2
    80000f1c:	963e                	add	a2,a2,a5
      *--d = *--s;
    80000f1e:	17fd                	addi	a5,a5,-1
    80000f20:	177d                	addi	a4,a4,-1
    80000f22:	0007c683          	lbu	a3,0(a5)
    80000f26:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
    80000f2a:	fec79ae3          	bne	a5,a2,80000f1e <memmove+0x52>
    80000f2e:	bfd9                	j	80000f04 <memmove+0x38>

0000000080000f30 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000f30:	1141                	addi	sp,sp,-16
    80000f32:	e406                	sd	ra,8(sp)
    80000f34:	e022                	sd	s0,0(sp)
    80000f36:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000f38:	00000097          	auipc	ra,0x0
    80000f3c:	f94080e7          	jalr	-108(ra) # 80000ecc <memmove>
}
    80000f40:	60a2                	ld	ra,8(sp)
    80000f42:	6402                	ld	s0,0(sp)
    80000f44:	0141                	addi	sp,sp,16
    80000f46:	8082                	ret

0000000080000f48 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000f48:	1141                	addi	sp,sp,-16
    80000f4a:	e422                	sd	s0,8(sp)
    80000f4c:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000f4e:	ce11                	beqz	a2,80000f6a <strncmp+0x22>
    80000f50:	00054783          	lbu	a5,0(a0)
    80000f54:	cf89                	beqz	a5,80000f6e <strncmp+0x26>
    80000f56:	0005c703          	lbu	a4,0(a1)
    80000f5a:	00f71a63          	bne	a4,a5,80000f6e <strncmp+0x26>
    n--, p++, q++;
    80000f5e:	367d                	addiw	a2,a2,-1
    80000f60:	0505                	addi	a0,a0,1
    80000f62:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000f64:	f675                	bnez	a2,80000f50 <strncmp+0x8>
  if(n == 0)
    return 0;
    80000f66:	4501                	li	a0,0
    80000f68:	a809                	j	80000f7a <strncmp+0x32>
    80000f6a:	4501                	li	a0,0
    80000f6c:	a039                	j	80000f7a <strncmp+0x32>
  if(n == 0)
    80000f6e:	ca09                	beqz	a2,80000f80 <strncmp+0x38>
  return (uchar)*p - (uchar)*q;
    80000f70:	00054503          	lbu	a0,0(a0)
    80000f74:	0005c783          	lbu	a5,0(a1)
    80000f78:	9d1d                	subw	a0,a0,a5
}
    80000f7a:	6422                	ld	s0,8(sp)
    80000f7c:	0141                	addi	sp,sp,16
    80000f7e:	8082                	ret
    return 0;
    80000f80:	4501                	li	a0,0
    80000f82:	bfe5                	j	80000f7a <strncmp+0x32>

0000000080000f84 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000f84:	1141                	addi	sp,sp,-16
    80000f86:	e422                	sd	s0,8(sp)
    80000f88:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000f8a:	872a                	mv	a4,a0
    80000f8c:	8832                	mv	a6,a2
    80000f8e:	367d                	addiw	a2,a2,-1
    80000f90:	01005963          	blez	a6,80000fa2 <strncpy+0x1e>
    80000f94:	0705                	addi	a4,a4,1
    80000f96:	0005c783          	lbu	a5,0(a1)
    80000f9a:	fef70fa3          	sb	a5,-1(a4)
    80000f9e:	0585                	addi	a1,a1,1
    80000fa0:	f7f5                	bnez	a5,80000f8c <strncpy+0x8>
    ;
  while(n-- > 0)
    80000fa2:	00c05d63          	blez	a2,80000fbc <strncpy+0x38>
    80000fa6:	86ba                	mv	a3,a4
    *s++ = 0;
    80000fa8:	0685                	addi	a3,a3,1
    80000faa:	fe068fa3          	sb	zero,-1(a3)
  while(n-- > 0)
    80000fae:	fff6c793          	not	a5,a3
    80000fb2:	9fb9                	addw	a5,a5,a4
    80000fb4:	010787bb          	addw	a5,a5,a6
    80000fb8:	fef048e3          	bgtz	a5,80000fa8 <strncpy+0x24>
  return os;
}
    80000fbc:	6422                	ld	s0,8(sp)
    80000fbe:	0141                	addi	sp,sp,16
    80000fc0:	8082                	ret

0000000080000fc2 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000fc2:	1141                	addi	sp,sp,-16
    80000fc4:	e422                	sd	s0,8(sp)
    80000fc6:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000fc8:	02c05363          	blez	a2,80000fee <safestrcpy+0x2c>
    80000fcc:	fff6069b          	addiw	a3,a2,-1
    80000fd0:	1682                	slli	a3,a3,0x20
    80000fd2:	9281                	srli	a3,a3,0x20
    80000fd4:	96ae                	add	a3,a3,a1
    80000fd6:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000fd8:	00d58963          	beq	a1,a3,80000fea <safestrcpy+0x28>
    80000fdc:	0585                	addi	a1,a1,1
    80000fde:	0785                	addi	a5,a5,1
    80000fe0:	fff5c703          	lbu	a4,-1(a1)
    80000fe4:	fee78fa3          	sb	a4,-1(a5)
    80000fe8:	fb65                	bnez	a4,80000fd8 <safestrcpy+0x16>
    ;
  *s = 0;
    80000fea:	00078023          	sb	zero,0(a5)
  return os;
}
    80000fee:	6422                	ld	s0,8(sp)
    80000ff0:	0141                	addi	sp,sp,16
    80000ff2:	8082                	ret

0000000080000ff4 <strlen>:

int
strlen(const char *s)
{
    80000ff4:	1141                	addi	sp,sp,-16
    80000ff6:	e422                	sd	s0,8(sp)
    80000ff8:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000ffa:	00054783          	lbu	a5,0(a0)
    80000ffe:	cf91                	beqz	a5,8000101a <strlen+0x26>
    80001000:	0505                	addi	a0,a0,1
    80001002:	87aa                	mv	a5,a0
    80001004:	4685                	li	a3,1
    80001006:	9e89                	subw	a3,a3,a0
    80001008:	00f6853b          	addw	a0,a3,a5
    8000100c:	0785                	addi	a5,a5,1
    8000100e:	fff7c703          	lbu	a4,-1(a5)
    80001012:	fb7d                	bnez	a4,80001008 <strlen+0x14>
    ;
  return n;
}
    80001014:	6422                	ld	s0,8(sp)
    80001016:	0141                	addi	sp,sp,16
    80001018:	8082                	ret
  for(n = 0; s[n]; n++)
    8000101a:	4501                	li	a0,0
    8000101c:	bfe5                	j	80001014 <strlen+0x20>

000000008000101e <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    8000101e:	1141                	addi	sp,sp,-16
    80001020:	e406                	sd	ra,8(sp)
    80001022:	e022                	sd	s0,0(sp)
    80001024:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80001026:	00001097          	auipc	ra,0x1
    8000102a:	bce080e7          	jalr	-1074(ra) # 80001bf4 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    8000102e:	00008717          	auipc	a4,0x8
    80001032:	fde70713          	addi	a4,a4,-34 # 8000900c <started>
  if(cpuid() == 0){
    80001036:	c139                	beqz	a0,8000107c <main+0x5e>
    while(started == 0)
    80001038:	431c                	lw	a5,0(a4)
    8000103a:	2781                	sext.w	a5,a5
    8000103c:	dff5                	beqz	a5,80001038 <main+0x1a>
      ;
    __sync_synchronize();
    8000103e:	0ff0000f          	fence
    printf("hart %d starting\n", cpuid());
    80001042:	00001097          	auipc	ra,0x1
    80001046:	bb2080e7          	jalr	-1102(ra) # 80001bf4 <cpuid>
    8000104a:	85aa                	mv	a1,a0
    8000104c:	00007517          	auipc	a0,0x7
    80001050:	07450513          	addi	a0,a0,116 # 800080c0 <digits+0x80>
    80001054:	fffff097          	auipc	ra,0xfffff
    80001058:	53e080e7          	jalr	1342(ra) # 80000592 <printf>
    kvminithart();    // turn on paging
    8000105c:	00000097          	auipc	ra,0x0
    80001060:	0d8080e7          	jalr	216(ra) # 80001134 <kvminithart>
    trapinithart();   // install kernel trap vector
    80001064:	00002097          	auipc	ra,0x2
    80001068:	81a080e7          	jalr	-2022(ra) # 8000287e <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    8000106c:	00005097          	auipc	ra,0x5
    80001070:	e24080e7          	jalr	-476(ra) # 80005e90 <plicinithart>
  }

  scheduler();        
    80001074:	00001097          	auipc	ra,0x1
    80001078:	0dc080e7          	jalr	220(ra) # 80002150 <scheduler>
    consoleinit();
    8000107c:	fffff097          	auipc	ra,0xfffff
    80001080:	3de080e7          	jalr	990(ra) # 8000045a <consoleinit>
    printfinit();
    80001084:	fffff097          	auipc	ra,0xfffff
    80001088:	6f4080e7          	jalr	1780(ra) # 80000778 <printfinit>
    printf("\n");
    8000108c:	00007517          	auipc	a0,0x7
    80001090:	04450513          	addi	a0,a0,68 # 800080d0 <digits+0x90>
    80001094:	fffff097          	auipc	ra,0xfffff
    80001098:	4fe080e7          	jalr	1278(ra) # 80000592 <printf>
    printf("xv6 kernel is booting\n");
    8000109c:	00007517          	auipc	a0,0x7
    800010a0:	00c50513          	addi	a0,a0,12 # 800080a8 <digits+0x68>
    800010a4:	fffff097          	auipc	ra,0xfffff
    800010a8:	4ee080e7          	jalr	1262(ra) # 80000592 <printf>
    printf("\n");
    800010ac:	00007517          	auipc	a0,0x7
    800010b0:	02450513          	addi	a0,a0,36 # 800080d0 <digits+0x90>
    800010b4:	fffff097          	auipc	ra,0xfffff
    800010b8:	4de080e7          	jalr	1246(ra) # 80000592 <printf>
    kinit();         // physical page allocator
    800010bc:	00000097          	auipc	ra,0x0
    800010c0:	a6c080e7          	jalr	-1428(ra) # 80000b28 <kinit>
    kvminit();       // create kernel page table
    800010c4:	00000097          	auipc	ra,0x0
    800010c8:	2a0080e7          	jalr	672(ra) # 80001364 <kvminit>
    kvminithart();   // turn on paging
    800010cc:	00000097          	auipc	ra,0x0
    800010d0:	068080e7          	jalr	104(ra) # 80001134 <kvminithart>
    procinit();      // process table
    800010d4:	00001097          	auipc	ra,0x1
    800010d8:	a50080e7          	jalr	-1456(ra) # 80001b24 <procinit>
    trapinit();      // trap vectors
    800010dc:	00001097          	auipc	ra,0x1
    800010e0:	77a080e7          	jalr	1914(ra) # 80002856 <trapinit>
    trapinithart();  // install kernel trap vector
    800010e4:	00001097          	auipc	ra,0x1
    800010e8:	79a080e7          	jalr	1946(ra) # 8000287e <trapinithart>
    plicinit();      // set up interrupt controller
    800010ec:	00005097          	auipc	ra,0x5
    800010f0:	d8e080e7          	jalr	-626(ra) # 80005e7a <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    800010f4:	00005097          	auipc	ra,0x5
    800010f8:	d9c080e7          	jalr	-612(ra) # 80005e90 <plicinithart>
    binit();         // buffer cache
    800010fc:	00002097          	auipc	ra,0x2
    80001100:	f34080e7          	jalr	-204(ra) # 80003030 <binit>
    iinit();         // inode cache
    80001104:	00002097          	auipc	ra,0x2
    80001108:	5c4080e7          	jalr	1476(ra) # 800036c8 <iinit>
    fileinit();      // file table
    8000110c:	00003097          	auipc	ra,0x3
    80001110:	562080e7          	jalr	1378(ra) # 8000466e <fileinit>
    virtio_disk_init(); // emulated hard disk
    80001114:	00005097          	auipc	ra,0x5
    80001118:	e84080e7          	jalr	-380(ra) # 80005f98 <virtio_disk_init>
    userinit();      // first user process
    8000111c:	00001097          	auipc	ra,0x1
    80001120:	dce080e7          	jalr	-562(ra) # 80001eea <userinit>
    __sync_synchronize();
    80001124:	0ff0000f          	fence
    started = 1;
    80001128:	4785                	li	a5,1
    8000112a:	00008717          	auipc	a4,0x8
    8000112e:	eef72123          	sw	a5,-286(a4) # 8000900c <started>
    80001132:	b789                	j	80001074 <main+0x56>

0000000080001134 <kvminithart>:

// Switch h/w page table register to the kernel's page table,
// and enable paging.
void
kvminithart()
{
    80001134:	1141                	addi	sp,sp,-16
    80001136:	e422                	sd	s0,8(sp)
    80001138:	0800                	addi	s0,sp,16
  w_satp(MAKE_SATP(kernel_pagetable));
    8000113a:	00008797          	auipc	a5,0x8
    8000113e:	ed67b783          	ld	a5,-298(a5) # 80009010 <kernel_pagetable>
    80001142:	83b1                	srli	a5,a5,0xc
    80001144:	577d                	li	a4,-1
    80001146:	177e                	slli	a4,a4,0x3f
    80001148:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    8000114a:	18079073          	csrw	satp,a5
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    8000114e:	12000073          	sfence.vma
  sfence_vma();
}
    80001152:	6422                	ld	s0,8(sp)
    80001154:	0141                	addi	sp,sp,16
    80001156:	8082                	ret

0000000080001158 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80001158:	7139                	addi	sp,sp,-64
    8000115a:	fc06                	sd	ra,56(sp)
    8000115c:	f822                	sd	s0,48(sp)
    8000115e:	f426                	sd	s1,40(sp)
    80001160:	f04a                	sd	s2,32(sp)
    80001162:	ec4e                	sd	s3,24(sp)
    80001164:	e852                	sd	s4,16(sp)
    80001166:	e456                	sd	s5,8(sp)
    80001168:	e05a                	sd	s6,0(sp)
    8000116a:	0080                	addi	s0,sp,64
    8000116c:	84aa                	mv	s1,a0
    8000116e:	89ae                	mv	s3,a1
    80001170:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    80001172:	57fd                	li	a5,-1
    80001174:	83e9                	srli	a5,a5,0x1a
    80001176:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80001178:	4b31                	li	s6,12
  if(va >= MAXVA)
    8000117a:	04b7f263          	bgeu	a5,a1,800011be <walk+0x66>
    panic("walk");
    8000117e:	00007517          	auipc	a0,0x7
    80001182:	f5a50513          	addi	a0,a0,-166 # 800080d8 <digits+0x98>
    80001186:	fffff097          	auipc	ra,0xfffff
    8000118a:	3c2080e7          	jalr	962(ra) # 80000548 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    8000118e:	060a8663          	beqz	s5,800011fa <walk+0xa2>
    80001192:	00000097          	auipc	ra,0x0
    80001196:	9ea080e7          	jalr	-1558(ra) # 80000b7c <kalloc>
    8000119a:	84aa                	mv	s1,a0
    8000119c:	c529                	beqz	a0,800011e6 <walk+0x8e>
        return 0;
      memset(pagetable, 0, PGSIZE);
    8000119e:	6605                	lui	a2,0x1
    800011a0:	4581                	li	a1,0
    800011a2:	00000097          	auipc	ra,0x0
    800011a6:	cca080e7          	jalr	-822(ra) # 80000e6c <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    800011aa:	00c4d793          	srli	a5,s1,0xc
    800011ae:	07aa                	slli	a5,a5,0xa
    800011b0:	0017e793          	ori	a5,a5,1
    800011b4:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    800011b8:	3a5d                	addiw	s4,s4,-9
    800011ba:	036a0063          	beq	s4,s6,800011da <walk+0x82>
    pte_t *pte = &pagetable[PX(level, va)];
    800011be:	0149d933          	srl	s2,s3,s4
    800011c2:	1ff97913          	andi	s2,s2,511
    800011c6:	090e                	slli	s2,s2,0x3
    800011c8:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    800011ca:	00093483          	ld	s1,0(s2)
    800011ce:	0014f793          	andi	a5,s1,1
    800011d2:	dfd5                	beqz	a5,8000118e <walk+0x36>
      pagetable = (pagetable_t)PTE2PA(*pte);
    800011d4:	80a9                	srli	s1,s1,0xa
    800011d6:	04b2                	slli	s1,s1,0xc
    800011d8:	b7c5                	j	800011b8 <walk+0x60>
    }
  }
  return &pagetable[PX(0, va)];
    800011da:	00c9d513          	srli	a0,s3,0xc
    800011de:	1ff57513          	andi	a0,a0,511
    800011e2:	050e                	slli	a0,a0,0x3
    800011e4:	9526                	add	a0,a0,s1
}
    800011e6:	70e2                	ld	ra,56(sp)
    800011e8:	7442                	ld	s0,48(sp)
    800011ea:	74a2                	ld	s1,40(sp)
    800011ec:	7902                	ld	s2,32(sp)
    800011ee:	69e2                	ld	s3,24(sp)
    800011f0:	6a42                	ld	s4,16(sp)
    800011f2:	6aa2                	ld	s5,8(sp)
    800011f4:	6b02                	ld	s6,0(sp)
    800011f6:	6121                	addi	sp,sp,64
    800011f8:	8082                	ret
        return 0;
    800011fa:	4501                	li	a0,0
    800011fc:	b7ed                	j	800011e6 <walk+0x8e>

00000000800011fe <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    800011fe:	57fd                	li	a5,-1
    80001200:	83e9                	srli	a5,a5,0x1a
    80001202:	00b7f463          	bgeu	a5,a1,8000120a <walkaddr+0xc>
    return 0;
    80001206:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80001208:	8082                	ret
{
    8000120a:	1141                	addi	sp,sp,-16
    8000120c:	e406                	sd	ra,8(sp)
    8000120e:	e022                	sd	s0,0(sp)
    80001210:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80001212:	4601                	li	a2,0
    80001214:	00000097          	auipc	ra,0x0
    80001218:	f44080e7          	jalr	-188(ra) # 80001158 <walk>
  if(pte == 0)
    8000121c:	c105                	beqz	a0,8000123c <walkaddr+0x3e>
  if((*pte & PTE_V) == 0)
    8000121e:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    80001220:	0117f693          	andi	a3,a5,17
    80001224:	4745                	li	a4,17
    return 0;
    80001226:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    80001228:	00e68663          	beq	a3,a4,80001234 <walkaddr+0x36>
}
    8000122c:	60a2                	ld	ra,8(sp)
    8000122e:	6402                	ld	s0,0(sp)
    80001230:	0141                	addi	sp,sp,16
    80001232:	8082                	ret
  pa = PTE2PA(*pte);
    80001234:	00a7d513          	srli	a0,a5,0xa
    80001238:	0532                	slli	a0,a0,0xc
  return pa;
    8000123a:	bfcd                	j	8000122c <walkaddr+0x2e>
    return 0;
    8000123c:	4501                	li	a0,0
    8000123e:	b7fd                	j	8000122c <walkaddr+0x2e>

0000000080001240 <kvmpa>:
// a physical address. only needed for
// addresses on the stack.
// assumes va is page aligned.
uint64
kvmpa(uint64 va)
{
    80001240:	1101                	addi	sp,sp,-32
    80001242:	ec06                	sd	ra,24(sp)
    80001244:	e822                	sd	s0,16(sp)
    80001246:	e426                	sd	s1,8(sp)
    80001248:	1000                	addi	s0,sp,32
    8000124a:	85aa                	mv	a1,a0
  uint64 off = va % PGSIZE;
    8000124c:	1552                	slli	a0,a0,0x34
    8000124e:	03455493          	srli	s1,a0,0x34
  pte_t *pte;
  uint64 pa;
  
  pte = walk(kernel_pagetable, va, 0);
    80001252:	4601                	li	a2,0
    80001254:	00008517          	auipc	a0,0x8
    80001258:	dbc53503          	ld	a0,-580(a0) # 80009010 <kernel_pagetable>
    8000125c:	00000097          	auipc	ra,0x0
    80001260:	efc080e7          	jalr	-260(ra) # 80001158 <walk>
  if(pte == 0)
    80001264:	cd09                	beqz	a0,8000127e <kvmpa+0x3e>
    panic("kvmpa");
  if((*pte & PTE_V) == 0)
    80001266:	6108                	ld	a0,0(a0)
    80001268:	00157793          	andi	a5,a0,1
    8000126c:	c38d                	beqz	a5,8000128e <kvmpa+0x4e>
    panic("kvmpa");
  pa = PTE2PA(*pte);
    8000126e:	8129                	srli	a0,a0,0xa
    80001270:	0532                	slli	a0,a0,0xc
  return pa+off;
}
    80001272:	9526                	add	a0,a0,s1
    80001274:	60e2                	ld	ra,24(sp)
    80001276:	6442                	ld	s0,16(sp)
    80001278:	64a2                	ld	s1,8(sp)
    8000127a:	6105                	addi	sp,sp,32
    8000127c:	8082                	ret
    panic("kvmpa");
    8000127e:	00007517          	auipc	a0,0x7
    80001282:	e6250513          	addi	a0,a0,-414 # 800080e0 <digits+0xa0>
    80001286:	fffff097          	auipc	ra,0xfffff
    8000128a:	2c2080e7          	jalr	706(ra) # 80000548 <panic>
    panic("kvmpa");
    8000128e:	00007517          	auipc	a0,0x7
    80001292:	e5250513          	addi	a0,a0,-430 # 800080e0 <digits+0xa0>
    80001296:	fffff097          	auipc	ra,0xfffff
    8000129a:	2b2080e7          	jalr	690(ra) # 80000548 <panic>

000000008000129e <mappages>:
// physical addresses starting at pa. va and size might not
// be page-aligned. Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    8000129e:	715d                	addi	sp,sp,-80
    800012a0:	e486                	sd	ra,72(sp)
    800012a2:	e0a2                	sd	s0,64(sp)
    800012a4:	fc26                	sd	s1,56(sp)
    800012a6:	f84a                	sd	s2,48(sp)
    800012a8:	f44e                	sd	s3,40(sp)
    800012aa:	f052                	sd	s4,32(sp)
    800012ac:	ec56                	sd	s5,24(sp)
    800012ae:	e85a                	sd	s6,16(sp)
    800012b0:	e45e                	sd	s7,8(sp)
    800012b2:	0880                	addi	s0,sp,80
    800012b4:	8aaa                	mv	s5,a0
    800012b6:	8b3a                	mv	s6,a4
  uint64 a, last;
  pte_t *pte;

  a = PGROUNDDOWN(va);
    800012b8:	777d                	lui	a4,0xfffff
    800012ba:	00e5f7b3          	and	a5,a1,a4
  last = PGROUNDDOWN(va + size - 1);
    800012be:	167d                	addi	a2,a2,-1
    800012c0:	00b609b3          	add	s3,a2,a1
    800012c4:	00e9f9b3          	and	s3,s3,a4
  a = PGROUNDDOWN(va);
    800012c8:	893e                	mv	s2,a5
    800012ca:	40f68a33          	sub	s4,a3,a5
    if(*pte & PTE_V)
      panic("remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    800012ce:	6b85                	lui	s7,0x1
    800012d0:	012a04b3          	add	s1,s4,s2
    if((pte = walk(pagetable, a, 1)) == 0)
    800012d4:	4605                	li	a2,1
    800012d6:	85ca                	mv	a1,s2
    800012d8:	8556                	mv	a0,s5
    800012da:	00000097          	auipc	ra,0x0
    800012de:	e7e080e7          	jalr	-386(ra) # 80001158 <walk>
    800012e2:	c51d                	beqz	a0,80001310 <mappages+0x72>
    if(*pte & PTE_V)
    800012e4:	611c                	ld	a5,0(a0)
    800012e6:	8b85                	andi	a5,a5,1
    800012e8:	ef81                	bnez	a5,80001300 <mappages+0x62>
    *pte = PA2PTE(pa) | perm | PTE_V;
    800012ea:	80b1                	srli	s1,s1,0xc
    800012ec:	04aa                	slli	s1,s1,0xa
    800012ee:	0164e4b3          	or	s1,s1,s6
    800012f2:	0014e493          	ori	s1,s1,1
    800012f6:	e104                	sd	s1,0(a0)
    if(a == last)
    800012f8:	03390863          	beq	s2,s3,80001328 <mappages+0x8a>
    a += PGSIZE;
    800012fc:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    800012fe:	bfc9                	j	800012d0 <mappages+0x32>
      panic("remap");
    80001300:	00007517          	auipc	a0,0x7
    80001304:	de850513          	addi	a0,a0,-536 # 800080e8 <digits+0xa8>
    80001308:	fffff097          	auipc	ra,0xfffff
    8000130c:	240080e7          	jalr	576(ra) # 80000548 <panic>
      return -1;
    80001310:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80001312:	60a6                	ld	ra,72(sp)
    80001314:	6406                	ld	s0,64(sp)
    80001316:	74e2                	ld	s1,56(sp)
    80001318:	7942                	ld	s2,48(sp)
    8000131a:	79a2                	ld	s3,40(sp)
    8000131c:	7a02                	ld	s4,32(sp)
    8000131e:	6ae2                	ld	s5,24(sp)
    80001320:	6b42                	ld	s6,16(sp)
    80001322:	6ba2                	ld	s7,8(sp)
    80001324:	6161                	addi	sp,sp,80
    80001326:	8082                	ret
  return 0;
    80001328:	4501                	li	a0,0
    8000132a:	b7e5                	j	80001312 <mappages+0x74>

000000008000132c <kvmmap>:
{
    8000132c:	1141                	addi	sp,sp,-16
    8000132e:	e406                	sd	ra,8(sp)
    80001330:	e022                	sd	s0,0(sp)
    80001332:	0800                	addi	s0,sp,16
    80001334:	8736                	mv	a4,a3
  if(mappages(kernel_pagetable, va, sz, pa, perm) != 0)
    80001336:	86ae                	mv	a3,a1
    80001338:	85aa                	mv	a1,a0
    8000133a:	00008517          	auipc	a0,0x8
    8000133e:	cd653503          	ld	a0,-810(a0) # 80009010 <kernel_pagetable>
    80001342:	00000097          	auipc	ra,0x0
    80001346:	f5c080e7          	jalr	-164(ra) # 8000129e <mappages>
    8000134a:	e509                	bnez	a0,80001354 <kvmmap+0x28>
}
    8000134c:	60a2                	ld	ra,8(sp)
    8000134e:	6402                	ld	s0,0(sp)
    80001350:	0141                	addi	sp,sp,16
    80001352:	8082                	ret
    panic("kvmmap");
    80001354:	00007517          	auipc	a0,0x7
    80001358:	d9c50513          	addi	a0,a0,-612 # 800080f0 <digits+0xb0>
    8000135c:	fffff097          	auipc	ra,0xfffff
    80001360:	1ec080e7          	jalr	492(ra) # 80000548 <panic>

0000000080001364 <kvminit>:
{
    80001364:	1101                	addi	sp,sp,-32
    80001366:	ec06                	sd	ra,24(sp)
    80001368:	e822                	sd	s0,16(sp)
    8000136a:	e426                	sd	s1,8(sp)
    8000136c:	1000                	addi	s0,sp,32
  kernel_pagetable = (pagetable_t) kalloc();
    8000136e:	00000097          	auipc	ra,0x0
    80001372:	80e080e7          	jalr	-2034(ra) # 80000b7c <kalloc>
    80001376:	00008797          	auipc	a5,0x8
    8000137a:	c8a7bd23          	sd	a0,-870(a5) # 80009010 <kernel_pagetable>
  memset(kernel_pagetable, 0, PGSIZE);
    8000137e:	6605                	lui	a2,0x1
    80001380:	4581                	li	a1,0
    80001382:	00000097          	auipc	ra,0x0
    80001386:	aea080e7          	jalr	-1302(ra) # 80000e6c <memset>
  kvmmap(UART0, UART0, PGSIZE, PTE_R | PTE_W);
    8000138a:	4699                	li	a3,6
    8000138c:	6605                	lui	a2,0x1
    8000138e:	100005b7          	lui	a1,0x10000
    80001392:	10000537          	lui	a0,0x10000
    80001396:	00000097          	auipc	ra,0x0
    8000139a:	f96080e7          	jalr	-106(ra) # 8000132c <kvmmap>
  kvmmap(VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    8000139e:	4699                	li	a3,6
    800013a0:	6605                	lui	a2,0x1
    800013a2:	100015b7          	lui	a1,0x10001
    800013a6:	10001537          	lui	a0,0x10001
    800013aa:	00000097          	auipc	ra,0x0
    800013ae:	f82080e7          	jalr	-126(ra) # 8000132c <kvmmap>
  kvmmap(CLINT, CLINT, 0x10000, PTE_R | PTE_W);
    800013b2:	4699                	li	a3,6
    800013b4:	6641                	lui	a2,0x10
    800013b6:	020005b7          	lui	a1,0x2000
    800013ba:	02000537          	lui	a0,0x2000
    800013be:	00000097          	auipc	ra,0x0
    800013c2:	f6e080e7          	jalr	-146(ra) # 8000132c <kvmmap>
  kvmmap(PLIC, PLIC, 0x400000, PTE_R | PTE_W);
    800013c6:	4699                	li	a3,6
    800013c8:	00400637          	lui	a2,0x400
    800013cc:	0c0005b7          	lui	a1,0xc000
    800013d0:	0c000537          	lui	a0,0xc000
    800013d4:	00000097          	auipc	ra,0x0
    800013d8:	f58080e7          	jalr	-168(ra) # 8000132c <kvmmap>
  kvmmap(KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    800013dc:	00007497          	auipc	s1,0x7
    800013e0:	c2448493          	addi	s1,s1,-988 # 80008000 <etext>
    800013e4:	46a9                	li	a3,10
    800013e6:	80007617          	auipc	a2,0x80007
    800013ea:	c1a60613          	addi	a2,a2,-998 # 8000 <_entry-0x7fff8000>
    800013ee:	4585                	li	a1,1
    800013f0:	05fe                	slli	a1,a1,0x1f
    800013f2:	852e                	mv	a0,a1
    800013f4:	00000097          	auipc	ra,0x0
    800013f8:	f38080e7          	jalr	-200(ra) # 8000132c <kvmmap>
  kvmmap((uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    800013fc:	4699                	li	a3,6
    800013fe:	4645                	li	a2,17
    80001400:	066e                	slli	a2,a2,0x1b
    80001402:	8e05                	sub	a2,a2,s1
    80001404:	85a6                	mv	a1,s1
    80001406:	8526                	mv	a0,s1
    80001408:	00000097          	auipc	ra,0x0
    8000140c:	f24080e7          	jalr	-220(ra) # 8000132c <kvmmap>
  kvmmap(TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    80001410:	46a9                	li	a3,10
    80001412:	6605                	lui	a2,0x1
    80001414:	00006597          	auipc	a1,0x6
    80001418:	bec58593          	addi	a1,a1,-1044 # 80007000 <_trampoline>
    8000141c:	04000537          	lui	a0,0x4000
    80001420:	157d                	addi	a0,a0,-1
    80001422:	0532                	slli	a0,a0,0xc
    80001424:	00000097          	auipc	ra,0x0
    80001428:	f08080e7          	jalr	-248(ra) # 8000132c <kvmmap>
}
    8000142c:	60e2                	ld	ra,24(sp)
    8000142e:	6442                	ld	s0,16(sp)
    80001430:	64a2                	ld	s1,8(sp)
    80001432:	6105                	addi	sp,sp,32
    80001434:	8082                	ret

0000000080001436 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. The mappings must exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80001436:	715d                	addi	sp,sp,-80
    80001438:	e486                	sd	ra,72(sp)
    8000143a:	e0a2                	sd	s0,64(sp)
    8000143c:	fc26                	sd	s1,56(sp)
    8000143e:	f84a                	sd	s2,48(sp)
    80001440:	f44e                	sd	s3,40(sp)
    80001442:	f052                	sd	s4,32(sp)
    80001444:	ec56                	sd	s5,24(sp)
    80001446:	e85a                	sd	s6,16(sp)
    80001448:	e45e                	sd	s7,8(sp)
    8000144a:	0880                	addi	s0,sp,80
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    8000144c:	03459793          	slli	a5,a1,0x34
    80001450:	e795                	bnez	a5,8000147c <uvmunmap+0x46>
    80001452:	8a2a                	mv	s4,a0
    80001454:	892e                	mv	s2,a1
    80001456:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001458:	0632                	slli	a2,a2,0xc
    8000145a:	00b609b3          	add	s3,a2,a1
    if((pte = walk(pagetable, a, 0)) == 0)
      panic("uvmunmap: walk");
    if((*pte & PTE_V) == 0)
      panic("uvmunmap: not mapped");
    if(PTE_FLAGS(*pte) == PTE_V)
    8000145e:	4b85                	li	s7,1
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001460:	6b05                	lui	s6,0x1
    80001462:	0735e863          	bltu	a1,s3,800014d2 <uvmunmap+0x9c>
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
  }
}
    80001466:	60a6                	ld	ra,72(sp)
    80001468:	6406                	ld	s0,64(sp)
    8000146a:	74e2                	ld	s1,56(sp)
    8000146c:	7942                	ld	s2,48(sp)
    8000146e:	79a2                	ld	s3,40(sp)
    80001470:	7a02                	ld	s4,32(sp)
    80001472:	6ae2                	ld	s5,24(sp)
    80001474:	6b42                	ld	s6,16(sp)
    80001476:	6ba2                	ld	s7,8(sp)
    80001478:	6161                	addi	sp,sp,80
    8000147a:	8082                	ret
    panic("uvmunmap: not aligned");
    8000147c:	00007517          	auipc	a0,0x7
    80001480:	c7c50513          	addi	a0,a0,-900 # 800080f8 <digits+0xb8>
    80001484:	fffff097          	auipc	ra,0xfffff
    80001488:	0c4080e7          	jalr	196(ra) # 80000548 <panic>
      panic("uvmunmap: walk");
    8000148c:	00007517          	auipc	a0,0x7
    80001490:	c8450513          	addi	a0,a0,-892 # 80008110 <digits+0xd0>
    80001494:	fffff097          	auipc	ra,0xfffff
    80001498:	0b4080e7          	jalr	180(ra) # 80000548 <panic>
      panic("uvmunmap: not mapped");
    8000149c:	00007517          	auipc	a0,0x7
    800014a0:	c8450513          	addi	a0,a0,-892 # 80008120 <digits+0xe0>
    800014a4:	fffff097          	auipc	ra,0xfffff
    800014a8:	0a4080e7          	jalr	164(ra) # 80000548 <panic>
      panic("uvmunmap: not a leaf");
    800014ac:	00007517          	auipc	a0,0x7
    800014b0:	c8c50513          	addi	a0,a0,-884 # 80008138 <digits+0xf8>
    800014b4:	fffff097          	auipc	ra,0xfffff
    800014b8:	094080e7          	jalr	148(ra) # 80000548 <panic>
      uint64 pa = PTE2PA(*pte);
    800014bc:	8129                	srli	a0,a0,0xa
      kfree((void*)pa);
    800014be:	0532                	slli	a0,a0,0xc
    800014c0:	fffff097          	auipc	ra,0xfffff
    800014c4:	564080e7          	jalr	1380(ra) # 80000a24 <kfree>
    *pte = 0;
    800014c8:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800014cc:	995a                	add	s2,s2,s6
    800014ce:	f9397ce3          	bgeu	s2,s3,80001466 <uvmunmap+0x30>
    if((pte = walk(pagetable, a, 0)) == 0)
    800014d2:	4601                	li	a2,0
    800014d4:	85ca                	mv	a1,s2
    800014d6:	8552                	mv	a0,s4
    800014d8:	00000097          	auipc	ra,0x0
    800014dc:	c80080e7          	jalr	-896(ra) # 80001158 <walk>
    800014e0:	84aa                	mv	s1,a0
    800014e2:	d54d                	beqz	a0,8000148c <uvmunmap+0x56>
    if((*pte & PTE_V) == 0)
    800014e4:	6108                	ld	a0,0(a0)
    800014e6:	00157793          	andi	a5,a0,1
    800014ea:	dbcd                	beqz	a5,8000149c <uvmunmap+0x66>
    if(PTE_FLAGS(*pte) == PTE_V)
    800014ec:	3ff57793          	andi	a5,a0,1023
    800014f0:	fb778ee3          	beq	a5,s7,800014ac <uvmunmap+0x76>
    if(do_free){
    800014f4:	fc0a8ae3          	beqz	s5,800014c8 <uvmunmap+0x92>
    800014f8:	b7d1                	j	800014bc <uvmunmap+0x86>

00000000800014fa <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    800014fa:	1101                	addi	sp,sp,-32
    800014fc:	ec06                	sd	ra,24(sp)
    800014fe:	e822                	sd	s0,16(sp)
    80001500:	e426                	sd	s1,8(sp)
    80001502:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    80001504:	fffff097          	auipc	ra,0xfffff
    80001508:	678080e7          	jalr	1656(ra) # 80000b7c <kalloc>
    8000150c:	84aa                	mv	s1,a0
  if(pagetable == 0)
    8000150e:	c519                	beqz	a0,8000151c <uvmcreate+0x22>
    return 0;
  memset(pagetable, 0, PGSIZE);
    80001510:	6605                	lui	a2,0x1
    80001512:	4581                	li	a1,0
    80001514:	00000097          	auipc	ra,0x0
    80001518:	958080e7          	jalr	-1704(ra) # 80000e6c <memset>
  return pagetable;
}
    8000151c:	8526                	mv	a0,s1
    8000151e:	60e2                	ld	ra,24(sp)
    80001520:	6442                	ld	s0,16(sp)
    80001522:	64a2                	ld	s1,8(sp)
    80001524:	6105                	addi	sp,sp,32
    80001526:	8082                	ret

0000000080001528 <uvminit>:
// Load the user initcode into address 0 of pagetable,
// for the very first process.
// sz must be less than a page.
void
uvminit(pagetable_t pagetable, uchar *src, uint sz)
{
    80001528:	7179                	addi	sp,sp,-48
    8000152a:	f406                	sd	ra,40(sp)
    8000152c:	f022                	sd	s0,32(sp)
    8000152e:	ec26                	sd	s1,24(sp)
    80001530:	e84a                	sd	s2,16(sp)
    80001532:	e44e                	sd	s3,8(sp)
    80001534:	e052                	sd	s4,0(sp)
    80001536:	1800                	addi	s0,sp,48
  char *mem;

  if(sz >= PGSIZE)
    80001538:	6785                	lui	a5,0x1
    8000153a:	04f67863          	bgeu	a2,a5,8000158a <uvminit+0x62>
    8000153e:	8a2a                	mv	s4,a0
    80001540:	89ae                	mv	s3,a1
    80001542:	84b2                	mv	s1,a2
    panic("inituvm: more than a page");
  mem = kalloc();
    80001544:	fffff097          	auipc	ra,0xfffff
    80001548:	638080e7          	jalr	1592(ra) # 80000b7c <kalloc>
    8000154c:	892a                	mv	s2,a0
  memset(mem, 0, PGSIZE);
    8000154e:	6605                	lui	a2,0x1
    80001550:	4581                	li	a1,0
    80001552:	00000097          	auipc	ra,0x0
    80001556:	91a080e7          	jalr	-1766(ra) # 80000e6c <memset>
  mappages(pagetable, 0, PGSIZE, (uint64)mem, PTE_W|PTE_R|PTE_X|PTE_U);
    8000155a:	4779                	li	a4,30
    8000155c:	86ca                	mv	a3,s2
    8000155e:	6605                	lui	a2,0x1
    80001560:	4581                	li	a1,0
    80001562:	8552                	mv	a0,s4
    80001564:	00000097          	auipc	ra,0x0
    80001568:	d3a080e7          	jalr	-710(ra) # 8000129e <mappages>
  memmove(mem, src, sz);
    8000156c:	8626                	mv	a2,s1
    8000156e:	85ce                	mv	a1,s3
    80001570:	854a                	mv	a0,s2
    80001572:	00000097          	auipc	ra,0x0
    80001576:	95a080e7          	jalr	-1702(ra) # 80000ecc <memmove>
}
    8000157a:	70a2                	ld	ra,40(sp)
    8000157c:	7402                	ld	s0,32(sp)
    8000157e:	64e2                	ld	s1,24(sp)
    80001580:	6942                	ld	s2,16(sp)
    80001582:	69a2                	ld	s3,8(sp)
    80001584:	6a02                	ld	s4,0(sp)
    80001586:	6145                	addi	sp,sp,48
    80001588:	8082                	ret
    panic("inituvm: more than a page");
    8000158a:	00007517          	auipc	a0,0x7
    8000158e:	bc650513          	addi	a0,a0,-1082 # 80008150 <digits+0x110>
    80001592:	fffff097          	auipc	ra,0xfffff
    80001596:	fb6080e7          	jalr	-74(ra) # 80000548 <panic>

000000008000159a <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    8000159a:	1101                	addi	sp,sp,-32
    8000159c:	ec06                	sd	ra,24(sp)
    8000159e:	e822                	sd	s0,16(sp)
    800015a0:	e426                	sd	s1,8(sp)
    800015a2:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    800015a4:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    800015a6:	00b67d63          	bgeu	a2,a1,800015c0 <uvmdealloc+0x26>
    800015aa:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    800015ac:	6785                	lui	a5,0x1
    800015ae:	17fd                	addi	a5,a5,-1
    800015b0:	00f60733          	add	a4,a2,a5
    800015b4:	767d                	lui	a2,0xfffff
    800015b6:	8f71                	and	a4,a4,a2
    800015b8:	97ae                	add	a5,a5,a1
    800015ba:	8ff1                	and	a5,a5,a2
    800015bc:	00f76863          	bltu	a4,a5,800015cc <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800015c0:	8526                	mv	a0,s1
    800015c2:	60e2                	ld	ra,24(sp)
    800015c4:	6442                	ld	s0,16(sp)
    800015c6:	64a2                	ld	s1,8(sp)
    800015c8:	6105                	addi	sp,sp,32
    800015ca:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    800015cc:	8f99                	sub	a5,a5,a4
    800015ce:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    800015d0:	4685                	li	a3,1
    800015d2:	0007861b          	sext.w	a2,a5
    800015d6:	85ba                	mv	a1,a4
    800015d8:	00000097          	auipc	ra,0x0
    800015dc:	e5e080e7          	jalr	-418(ra) # 80001436 <uvmunmap>
    800015e0:	b7c5                	j	800015c0 <uvmdealloc+0x26>

00000000800015e2 <uvmalloc>:
  if(newsz < oldsz)
    800015e2:	0ab66163          	bltu	a2,a1,80001684 <uvmalloc+0xa2>
{
    800015e6:	7139                	addi	sp,sp,-64
    800015e8:	fc06                	sd	ra,56(sp)
    800015ea:	f822                	sd	s0,48(sp)
    800015ec:	f426                	sd	s1,40(sp)
    800015ee:	f04a                	sd	s2,32(sp)
    800015f0:	ec4e                	sd	s3,24(sp)
    800015f2:	e852                	sd	s4,16(sp)
    800015f4:	e456                	sd	s5,8(sp)
    800015f6:	0080                	addi	s0,sp,64
    800015f8:	8aaa                	mv	s5,a0
    800015fa:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    800015fc:	6985                	lui	s3,0x1
    800015fe:	19fd                	addi	s3,s3,-1
    80001600:	95ce                	add	a1,a1,s3
    80001602:	79fd                	lui	s3,0xfffff
    80001604:	0135f9b3          	and	s3,a1,s3
  for(a = oldsz; a < newsz; a += PGSIZE){
    80001608:	08c9f063          	bgeu	s3,a2,80001688 <uvmalloc+0xa6>
    8000160c:	894e                	mv	s2,s3
    mem = kalloc();
    8000160e:	fffff097          	auipc	ra,0xfffff
    80001612:	56e080e7          	jalr	1390(ra) # 80000b7c <kalloc>
    80001616:	84aa                	mv	s1,a0
    if(mem == 0){
    80001618:	c51d                	beqz	a0,80001646 <uvmalloc+0x64>
    memset(mem, 0, PGSIZE);
    8000161a:	6605                	lui	a2,0x1
    8000161c:	4581                	li	a1,0
    8000161e:	00000097          	auipc	ra,0x0
    80001622:	84e080e7          	jalr	-1970(ra) # 80000e6c <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_W|PTE_X|PTE_R|PTE_U) != 0){
    80001626:	4779                	li	a4,30
    80001628:	86a6                	mv	a3,s1
    8000162a:	6605                	lui	a2,0x1
    8000162c:	85ca                	mv	a1,s2
    8000162e:	8556                	mv	a0,s5
    80001630:	00000097          	auipc	ra,0x0
    80001634:	c6e080e7          	jalr	-914(ra) # 8000129e <mappages>
    80001638:	e905                	bnez	a0,80001668 <uvmalloc+0x86>
  for(a = oldsz; a < newsz; a += PGSIZE){
    8000163a:	6785                	lui	a5,0x1
    8000163c:	993e                	add	s2,s2,a5
    8000163e:	fd4968e3          	bltu	s2,s4,8000160e <uvmalloc+0x2c>
  return newsz;
    80001642:	8552                	mv	a0,s4
    80001644:	a809                	j	80001656 <uvmalloc+0x74>
      uvmdealloc(pagetable, a, oldsz);
    80001646:	864e                	mv	a2,s3
    80001648:	85ca                	mv	a1,s2
    8000164a:	8556                	mv	a0,s5
    8000164c:	00000097          	auipc	ra,0x0
    80001650:	f4e080e7          	jalr	-178(ra) # 8000159a <uvmdealloc>
      return 0;
    80001654:	4501                	li	a0,0
}
    80001656:	70e2                	ld	ra,56(sp)
    80001658:	7442                	ld	s0,48(sp)
    8000165a:	74a2                	ld	s1,40(sp)
    8000165c:	7902                	ld	s2,32(sp)
    8000165e:	69e2                	ld	s3,24(sp)
    80001660:	6a42                	ld	s4,16(sp)
    80001662:	6aa2                	ld	s5,8(sp)
    80001664:	6121                	addi	sp,sp,64
    80001666:	8082                	ret
      kfree(mem);
    80001668:	8526                	mv	a0,s1
    8000166a:	fffff097          	auipc	ra,0xfffff
    8000166e:	3ba080e7          	jalr	954(ra) # 80000a24 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001672:	864e                	mv	a2,s3
    80001674:	85ca                	mv	a1,s2
    80001676:	8556                	mv	a0,s5
    80001678:	00000097          	auipc	ra,0x0
    8000167c:	f22080e7          	jalr	-222(ra) # 8000159a <uvmdealloc>
      return 0;
    80001680:	4501                	li	a0,0
    80001682:	bfd1                	j	80001656 <uvmalloc+0x74>
    return oldsz;
    80001684:	852e                	mv	a0,a1
}
    80001686:	8082                	ret
  return newsz;
    80001688:	8532                	mv	a0,a2
    8000168a:	b7f1                	j	80001656 <uvmalloc+0x74>

000000008000168c <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    8000168c:	7179                	addi	sp,sp,-48
    8000168e:	f406                	sd	ra,40(sp)
    80001690:	f022                	sd	s0,32(sp)
    80001692:	ec26                	sd	s1,24(sp)
    80001694:	e84a                	sd	s2,16(sp)
    80001696:	e44e                	sd	s3,8(sp)
    80001698:	e052                	sd	s4,0(sp)
    8000169a:	1800                	addi	s0,sp,48
    8000169c:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    8000169e:	84aa                	mv	s1,a0
    800016a0:	6905                	lui	s2,0x1
    800016a2:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800016a4:	4985                	li	s3,1
    800016a6:	a821                	j	800016be <freewalk+0x32>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    800016a8:	8129                	srli	a0,a0,0xa
      freewalk((pagetable_t)child);
    800016aa:	0532                	slli	a0,a0,0xc
    800016ac:	00000097          	auipc	ra,0x0
    800016b0:	fe0080e7          	jalr	-32(ra) # 8000168c <freewalk>
      pagetable[i] = 0;
    800016b4:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    800016b8:	04a1                	addi	s1,s1,8
    800016ba:	03248163          	beq	s1,s2,800016dc <freewalk+0x50>
    pte_t pte = pagetable[i];
    800016be:	6088                	ld	a0,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800016c0:	00f57793          	andi	a5,a0,15
    800016c4:	ff3782e3          	beq	a5,s3,800016a8 <freewalk+0x1c>
    } else if(pte & PTE_V){
    800016c8:	8905                	andi	a0,a0,1
    800016ca:	d57d                	beqz	a0,800016b8 <freewalk+0x2c>
      panic("freewalk: leaf");
    800016cc:	00007517          	auipc	a0,0x7
    800016d0:	aa450513          	addi	a0,a0,-1372 # 80008170 <digits+0x130>
    800016d4:	fffff097          	auipc	ra,0xfffff
    800016d8:	e74080e7          	jalr	-396(ra) # 80000548 <panic>
    }
  }
  kfree((void*)pagetable);
    800016dc:	8552                	mv	a0,s4
    800016de:	fffff097          	auipc	ra,0xfffff
    800016e2:	346080e7          	jalr	838(ra) # 80000a24 <kfree>
}
    800016e6:	70a2                	ld	ra,40(sp)
    800016e8:	7402                	ld	s0,32(sp)
    800016ea:	64e2                	ld	s1,24(sp)
    800016ec:	6942                	ld	s2,16(sp)
    800016ee:	69a2                	ld	s3,8(sp)
    800016f0:	6a02                	ld	s4,0(sp)
    800016f2:	6145                	addi	sp,sp,48
    800016f4:	8082                	ret

00000000800016f6 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    800016f6:	1101                	addi	sp,sp,-32
    800016f8:	ec06                	sd	ra,24(sp)
    800016fa:	e822                	sd	s0,16(sp)
    800016fc:	e426                	sd	s1,8(sp)
    800016fe:	1000                	addi	s0,sp,32
    80001700:	84aa                	mv	s1,a0
  if(sz > 0)
    80001702:	e999                	bnez	a1,80001718 <uvmfree+0x22>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    80001704:	8526                	mv	a0,s1
    80001706:	00000097          	auipc	ra,0x0
    8000170a:	f86080e7          	jalr	-122(ra) # 8000168c <freewalk>
}
    8000170e:	60e2                	ld	ra,24(sp)
    80001710:	6442                	ld	s0,16(sp)
    80001712:	64a2                	ld	s1,8(sp)
    80001714:	6105                	addi	sp,sp,32
    80001716:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    80001718:	6605                	lui	a2,0x1
    8000171a:	167d                	addi	a2,a2,-1
    8000171c:	962e                	add	a2,a2,a1
    8000171e:	4685                	li	a3,1
    80001720:	8231                	srli	a2,a2,0xc
    80001722:	4581                	li	a1,0
    80001724:	00000097          	auipc	ra,0x0
    80001728:	d12080e7          	jalr	-750(ra) # 80001436 <uvmunmap>
    8000172c:	bfe1                	j	80001704 <uvmfree+0xe>

000000008000172e <uvmcopy>:
// physical memory.
// returns 0 on success, -1 on failure.
// frees any allocated pages on failure.
int
uvmcopy(pagetable_t old, pagetable_t new, uint64 sz)
{
    8000172e:	7139                	addi	sp,sp,-64
    80001730:	fc06                	sd	ra,56(sp)
    80001732:	f822                	sd	s0,48(sp)
    80001734:	f426                	sd	s1,40(sp)
    80001736:	f04a                	sd	s2,32(sp)
    80001738:	ec4e                	sd	s3,24(sp)
    8000173a:	e852                	sd	s4,16(sp)
    8000173c:	e456                	sd	s5,8(sp)
    8000173e:	e05a                	sd	s6,0(sp)
    80001740:	0080                	addi	s0,sp,64
  pte_t *pte;
  uint64 pa, i;
  uint flags;

  for(i = 0; i < sz; i += PGSIZE){
    80001742:	ca4d                	beqz	a2,800017f4 <uvmcopy+0xc6>
    80001744:	8b2a                	mv	s6,a0
    80001746:	8aae                	mv	s5,a1
    80001748:	8a32                	mv	s4,a2
    8000174a:	4481                	li	s1,0
    8000174c:	a0b9                	j	8000179a <uvmcopy+0x6c>
    if((pte = walk(old, i, 0)) == 0)
      panic("uvmcopy: pte should exist");
    8000174e:	00007517          	auipc	a0,0x7
    80001752:	a3250513          	addi	a0,a0,-1486 # 80008180 <digits+0x140>
    80001756:	fffff097          	auipc	ra,0xfffff
    8000175a:	df2080e7          	jalr	-526(ra) # 80000548 <panic>
    if((*pte & PTE_V) == 0)
      panic("uvmcopy: page not present");
    8000175e:	00007517          	auipc	a0,0x7
    80001762:	a4250513          	addi	a0,a0,-1470 # 800081a0 <digits+0x160>
    80001766:	fffff097          	auipc	ra,0xfffff
    8000176a:	de2080e7          	jalr	-542(ra) # 80000548 <panic>

    if (*pte & PTE_W) {
        *pte = (*pte & ~PTE_W) | PTE_COW;
    }

    flags = PTE_FLAGS(*pte);
    8000176e:	6118                	ld	a4,0(a0)
    // create pte for son process
    if(mappages(new, i, PGSIZE, (uint64)pa, flags) != 0){
    80001770:	3ff77713          	andi	a4,a4,1023
    80001774:	86ca                	mv	a3,s2
    80001776:	6605                	lui	a2,0x1
    80001778:	85a6                	mv	a1,s1
    8000177a:	8556                	mv	a0,s5
    8000177c:	00000097          	auipc	ra,0x0
    80001780:	b22080e7          	jalr	-1246(ra) # 8000129e <mappages>
    80001784:	89aa                	mv	s3,a0
    80001786:	e131                	bnez	a0,800017ca <uvmcopy+0x9c>
      goto err;
    }
    kparef_inc((void*)pa);
    80001788:	854a                	mv	a0,s2
    8000178a:	fffff097          	auipc	ra,0xfffff
    8000178e:	510080e7          	jalr	1296(ra) # 80000c9a <kparef_inc>
  for(i = 0; i < sz; i += PGSIZE){
    80001792:	6785                	lui	a5,0x1
    80001794:	94be                	add	s1,s1,a5
    80001796:	0544f463          	bgeu	s1,s4,800017de <uvmcopy+0xb0>
    if((pte = walk(old, i, 0)) == 0)
    8000179a:	4601                	li	a2,0
    8000179c:	85a6                	mv	a1,s1
    8000179e:	855a                	mv	a0,s6
    800017a0:	00000097          	auipc	ra,0x0
    800017a4:	9b8080e7          	jalr	-1608(ra) # 80001158 <walk>
    800017a8:	d15d                	beqz	a0,8000174e <uvmcopy+0x20>
    if((*pte & PTE_V) == 0)
    800017aa:	611c                	ld	a5,0(a0)
    800017ac:	0017f713          	andi	a4,a5,1
    800017b0:	d75d                	beqz	a4,8000175e <uvmcopy+0x30>
    pa = PTE2PA(*pte);
    800017b2:	00a7d913          	srli	s2,a5,0xa
    800017b6:	0932                	slli	s2,s2,0xc
    if (*pte & PTE_W) {
    800017b8:	0047f713          	andi	a4,a5,4
    800017bc:	db4d                	beqz	a4,8000176e <uvmcopy+0x40>
        *pte = (*pte & ~PTE_W) | PTE_COW;
    800017be:	efb7f793          	andi	a5,a5,-261
    800017c2:	1007e793          	ori	a5,a5,256
    800017c6:	e11c                	sd	a5,0(a0)
    800017c8:	b75d                	j	8000176e <uvmcopy+0x40>
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    800017ca:	4685                	li	a3,1
    800017cc:	00c4d613          	srli	a2,s1,0xc
    800017d0:	4581                	li	a1,0
    800017d2:	8556                	mv	a0,s5
    800017d4:	00000097          	auipc	ra,0x0
    800017d8:	c62080e7          	jalr	-926(ra) # 80001436 <uvmunmap>
  return -1;
    800017dc:	59fd                	li	s3,-1
}
    800017de:	854e                	mv	a0,s3
    800017e0:	70e2                	ld	ra,56(sp)
    800017e2:	7442                	ld	s0,48(sp)
    800017e4:	74a2                	ld	s1,40(sp)
    800017e6:	7902                	ld	s2,32(sp)
    800017e8:	69e2                	ld	s3,24(sp)
    800017ea:	6a42                	ld	s4,16(sp)
    800017ec:	6aa2                	ld	s5,8(sp)
    800017ee:	6b02                	ld	s6,0(sp)
    800017f0:	6121                	addi	sp,sp,64
    800017f2:	8082                	ret
  return 0;
    800017f4:	4981                	li	s3,0
    800017f6:	b7e5                	j	800017de <uvmcopy+0xb0>

00000000800017f8 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800017f8:	1141                	addi	sp,sp,-16
    800017fa:	e406                	sd	ra,8(sp)
    800017fc:	e022                	sd	s0,0(sp)
    800017fe:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    80001800:	4601                	li	a2,0
    80001802:	00000097          	auipc	ra,0x0
    80001806:	956080e7          	jalr	-1706(ra) # 80001158 <walk>
  if(pte == 0)
    8000180a:	c901                	beqz	a0,8000181a <uvmclear+0x22>
    panic("uvmclear");
  *pte &= ~PTE_U;
    8000180c:	611c                	ld	a5,0(a0)
    8000180e:	9bbd                	andi	a5,a5,-17
    80001810:	e11c                	sd	a5,0(a0)
}
    80001812:	60a2                	ld	ra,8(sp)
    80001814:	6402                	ld	s0,0(sp)
    80001816:	0141                	addi	sp,sp,16
    80001818:	8082                	ret
    panic("uvmclear");
    8000181a:	00007517          	auipc	a0,0x7
    8000181e:	9a650513          	addi	a0,a0,-1626 # 800081c0 <digits+0x180>
    80001822:	fffff097          	auipc	ra,0xfffff
    80001826:	d26080e7          	jalr	-730(ra) # 80000548 <panic>

000000008000182a <copyin>:
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    8000182a:	c6bd                	beqz	a3,80001898 <copyin+0x6e>
{
    8000182c:	715d                	addi	sp,sp,-80
    8000182e:	e486                	sd	ra,72(sp)
    80001830:	e0a2                	sd	s0,64(sp)
    80001832:	fc26                	sd	s1,56(sp)
    80001834:	f84a                	sd	s2,48(sp)
    80001836:	f44e                	sd	s3,40(sp)
    80001838:	f052                	sd	s4,32(sp)
    8000183a:	ec56                	sd	s5,24(sp)
    8000183c:	e85a                	sd	s6,16(sp)
    8000183e:	e45e                	sd	s7,8(sp)
    80001840:	e062                	sd	s8,0(sp)
    80001842:	0880                	addi	s0,sp,80
    80001844:	8b2a                	mv	s6,a0
    80001846:	8a2e                	mv	s4,a1
    80001848:	8c32                	mv	s8,a2
    8000184a:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    8000184c:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    8000184e:	6a85                	lui	s5,0x1
    80001850:	a015                	j	80001874 <copyin+0x4a>
    if(n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001852:	9562                	add	a0,a0,s8
    80001854:	0004861b          	sext.w	a2,s1
    80001858:	412505b3          	sub	a1,a0,s2
    8000185c:	8552                	mv	a0,s4
    8000185e:	fffff097          	auipc	ra,0xfffff
    80001862:	66e080e7          	jalr	1646(ra) # 80000ecc <memmove>

    len -= n;
    80001866:	409989b3          	sub	s3,s3,s1
    dst += n;
    8000186a:	9a26                	add	s4,s4,s1
    srcva = va0 + PGSIZE;
    8000186c:	01590c33          	add	s8,s2,s5
  while(len > 0){
    80001870:	02098263          	beqz	s3,80001894 <copyin+0x6a>
    va0 = PGROUNDDOWN(srcva);
    80001874:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    80001878:	85ca                	mv	a1,s2
    8000187a:	855a                	mv	a0,s6
    8000187c:	00000097          	auipc	ra,0x0
    80001880:	982080e7          	jalr	-1662(ra) # 800011fe <walkaddr>
    if(pa0 == 0)
    80001884:	cd01                	beqz	a0,8000189c <copyin+0x72>
    n = PGSIZE - (srcva - va0);
    80001886:	418904b3          	sub	s1,s2,s8
    8000188a:	94d6                	add	s1,s1,s5
    if(n > len)
    8000188c:	fc99f3e3          	bgeu	s3,s1,80001852 <copyin+0x28>
    80001890:	84ce                	mv	s1,s3
    80001892:	b7c1                	j	80001852 <copyin+0x28>
  }
  return 0;
    80001894:	4501                	li	a0,0
    80001896:	a021                	j	8000189e <copyin+0x74>
    80001898:	4501                	li	a0,0
}
    8000189a:	8082                	ret
      return -1;
    8000189c:	557d                	li	a0,-1
}
    8000189e:	60a6                	ld	ra,72(sp)
    800018a0:	6406                	ld	s0,64(sp)
    800018a2:	74e2                	ld	s1,56(sp)
    800018a4:	7942                	ld	s2,48(sp)
    800018a6:	79a2                	ld	s3,40(sp)
    800018a8:	7a02                	ld	s4,32(sp)
    800018aa:	6ae2                	ld	s5,24(sp)
    800018ac:	6b42                	ld	s6,16(sp)
    800018ae:	6ba2                	ld	s7,8(sp)
    800018b0:	6c02                	ld	s8,0(sp)
    800018b2:	6161                	addi	sp,sp,80
    800018b4:	8082                	ret

00000000800018b6 <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    800018b6:	c6c5                	beqz	a3,8000195e <copyinstr+0xa8>
{
    800018b8:	715d                	addi	sp,sp,-80
    800018ba:	e486                	sd	ra,72(sp)
    800018bc:	e0a2                	sd	s0,64(sp)
    800018be:	fc26                	sd	s1,56(sp)
    800018c0:	f84a                	sd	s2,48(sp)
    800018c2:	f44e                	sd	s3,40(sp)
    800018c4:	f052                	sd	s4,32(sp)
    800018c6:	ec56                	sd	s5,24(sp)
    800018c8:	e85a                	sd	s6,16(sp)
    800018ca:	e45e                	sd	s7,8(sp)
    800018cc:	0880                	addi	s0,sp,80
    800018ce:	8a2a                	mv	s4,a0
    800018d0:	8b2e                	mv	s6,a1
    800018d2:	8bb2                	mv	s7,a2
    800018d4:	84b6                	mv	s1,a3
    va0 = PGROUNDDOWN(srcva);
    800018d6:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    800018d8:	6985                	lui	s3,0x1
    800018da:	a035                	j	80001906 <copyinstr+0x50>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    800018dc:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    800018e0:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    800018e2:	0017b793          	seqz	a5,a5
    800018e6:	40f00533          	neg	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    800018ea:	60a6                	ld	ra,72(sp)
    800018ec:	6406                	ld	s0,64(sp)
    800018ee:	74e2                	ld	s1,56(sp)
    800018f0:	7942                	ld	s2,48(sp)
    800018f2:	79a2                	ld	s3,40(sp)
    800018f4:	7a02                	ld	s4,32(sp)
    800018f6:	6ae2                	ld	s5,24(sp)
    800018f8:	6b42                	ld	s6,16(sp)
    800018fa:	6ba2                	ld	s7,8(sp)
    800018fc:	6161                	addi	sp,sp,80
    800018fe:	8082                	ret
    srcva = va0 + PGSIZE;
    80001900:	01390bb3          	add	s7,s2,s3
  while(got_null == 0 && max > 0){
    80001904:	c8a9                	beqz	s1,80001956 <copyinstr+0xa0>
    va0 = PGROUNDDOWN(srcva);
    80001906:	015bf933          	and	s2,s7,s5
    pa0 = walkaddr(pagetable, va0);
    8000190a:	85ca                	mv	a1,s2
    8000190c:	8552                	mv	a0,s4
    8000190e:	00000097          	auipc	ra,0x0
    80001912:	8f0080e7          	jalr	-1808(ra) # 800011fe <walkaddr>
    if(pa0 == 0)
    80001916:	c131                	beqz	a0,8000195a <copyinstr+0xa4>
    n = PGSIZE - (srcva - va0);
    80001918:	41790833          	sub	a6,s2,s7
    8000191c:	984e                	add	a6,a6,s3
    if(n > max)
    8000191e:	0104f363          	bgeu	s1,a6,80001924 <copyinstr+0x6e>
    80001922:	8826                	mv	a6,s1
    char *p = (char *) (pa0 + (srcva - va0));
    80001924:	955e                	add	a0,a0,s7
    80001926:	41250533          	sub	a0,a0,s2
    while(n > 0){
    8000192a:	fc080be3          	beqz	a6,80001900 <copyinstr+0x4a>
    8000192e:	985a                	add	a6,a6,s6
    80001930:	87da                	mv	a5,s6
      if(*p == '\0'){
    80001932:	41650633          	sub	a2,a0,s6
    80001936:	14fd                	addi	s1,s1,-1
    80001938:	9b26                	add	s6,s6,s1
    8000193a:	00f60733          	add	a4,a2,a5
    8000193e:	00074703          	lbu	a4,0(a4) # fffffffffffff000 <end+0xffffffff7fdb9000>
    80001942:	df49                	beqz	a4,800018dc <copyinstr+0x26>
        *dst = *p;
    80001944:	00e78023          	sb	a4,0(a5)
      --max;
    80001948:	40fb04b3          	sub	s1,s6,a5
      dst++;
    8000194c:	0785                	addi	a5,a5,1
    while(n > 0){
    8000194e:	ff0796e3          	bne	a5,a6,8000193a <copyinstr+0x84>
      dst++;
    80001952:	8b42                	mv	s6,a6
    80001954:	b775                	j	80001900 <copyinstr+0x4a>
    80001956:	4781                	li	a5,0
    80001958:	b769                	j	800018e2 <copyinstr+0x2c>
      return -1;
    8000195a:	557d                	li	a0,-1
    8000195c:	b779                	j	800018ea <copyinstr+0x34>
  int got_null = 0;
    8000195e:	4781                	li	a5,0
  if(got_null){
    80001960:	0017b793          	seqz	a5,a5
    80001964:	40f00533          	neg	a0,a5
}
    80001968:	8082                	ret

000000008000196a <cow_Helper>:

int cow_Helper(pagetable_t pagetable, uint64 va)
{
    8000196a:	7179                	addi	sp,sp,-48
    8000196c:	f406                	sd	ra,40(sp)
    8000196e:	f022                	sd	s0,32(sp)
    80001970:	ec26                	sd	s1,24(sp)
    80001972:	e84a                	sd	s2,16(sp)
    80001974:	e44e                	sd	s3,8(sp)
    80001976:	e052                	sd	s4,0(sp)
    80001978:	1800                	addi	s0,sp,48
    8000197a:	89aa                	mv	s3,a0
    8000197c:	8a2e                	mv	s4,a1
    pte_t *pte;

    // get pte for va
    if((pte = walk(pagetable, va, 0)) == 0)
    8000197e:	4601                	li	a2,0
    80001980:	fffff097          	auipc	ra,0xfffff
    80001984:	7d8080e7          	jalr	2008(ra) # 80001158 <walk>
    80001988:	c125                	beqz	a0,800019e8 <cow_Helper+0x7e>
    8000198a:	84aa                	mv	s1,a0
        panic("uvmcowcopy: walk");

    uint64 pa = PTE2PA(*pte);
    8000198c:	6108                	ld	a0,0(a0)
    8000198e:	8129                	srli	a0,a0,0xa
    uint64 newpa;
    // clone page
    if((newpa = (uint64)kTry_pgclone((void*)pa)) != 0){
    80001990:	0532                	slli	a0,a0,0xc
    80001992:	fffff097          	auipc	ra,0xfffff
    80001996:	260080e7          	jalr	608(ra) # 80000bf2 <kTry_pgclone>
    8000199a:	892a                	mv	s2,a0
    8000199c:	c535                	beqz	a0,80001a08 <cow_Helper+0x9e>
        // set PTE_W and unset PTE_COW
        uint64 flags = (PTE_FLAGS(*pte) | PTE_W) & ~PTE_COW;
    8000199e:	6084                	ld	s1,0(s1)
    800019a0:	2fb4f493          	andi	s1,s1,763
    800019a4:	0044e493          	ori	s1,s1,4
        // unmap but do not free 
        uvmunmap(pagetable, PGROUNDDOWN(va), 1, 0);
    800019a8:	4681                	li	a3,0
    800019aa:	4605                	li	a2,1
    800019ac:	75fd                	lui	a1,0xfffff
    800019ae:	00ba75b3          	and	a1,s4,a1
    800019b2:	854e                	mv	a0,s3
    800019b4:	00000097          	auipc	ra,0x0
    800019b8:	a82080e7          	jalr	-1406(ra) # 80001436 <uvmunmap>
        // map to new pg
        if(mappages(pagetable, va, 1, newpa, flags) == -1) {
    800019bc:	8726                	mv	a4,s1
    800019be:	86ca                	mv	a3,s2
    800019c0:	4605                	li	a2,1
    800019c2:	85d2                	mv	a1,s4
    800019c4:	854e                	mv	a0,s3
    800019c6:	00000097          	auipc	ra,0x0
    800019ca:	8d8080e7          	jalr	-1832(ra) # 8000129e <mappages>
    800019ce:	872a                	mv	a4,a0
    800019d0:	57fd                	li	a5,-1
            panic("uvmcowcopy: mappages");
        }
        return 0;
    800019d2:	4501                	li	a0,0
        if(mappages(pagetable, va, 1, newpa, flags) == -1) {
    800019d4:	02f70263          	beq	a4,a5,800019f8 <cow_Helper+0x8e>
    }
    return -1;
}
    800019d8:	70a2                	ld	ra,40(sp)
    800019da:	7402                	ld	s0,32(sp)
    800019dc:	64e2                	ld	s1,24(sp)
    800019de:	6942                	ld	s2,16(sp)
    800019e0:	69a2                	ld	s3,8(sp)
    800019e2:	6a02                	ld	s4,0(sp)
    800019e4:	6145                	addi	sp,sp,48
    800019e6:	8082                	ret
        panic("uvmcowcopy: walk");
    800019e8:	00006517          	auipc	a0,0x6
    800019ec:	7e850513          	addi	a0,a0,2024 # 800081d0 <digits+0x190>
    800019f0:	fffff097          	auipc	ra,0xfffff
    800019f4:	b58080e7          	jalr	-1192(ra) # 80000548 <panic>
            panic("uvmcowcopy: mappages");
    800019f8:	00006517          	auipc	a0,0x6
    800019fc:	7f050513          	addi	a0,a0,2032 # 800081e8 <digits+0x1a8>
    80001a00:	fffff097          	auipc	ra,0xfffff
    80001a04:	b48080e7          	jalr	-1208(ra) # 80000548 <panic>
    return -1;
    80001a08:	557d                	li	a0,-1
    80001a0a:	b7f9                	j	800019d8 <cow_Helper+0x6e>

0000000080001a0c <copyout>:
{
    80001a0c:	711d                	addi	sp,sp,-96
    80001a0e:	ec86                	sd	ra,88(sp)
    80001a10:	e8a2                	sd	s0,80(sp)
    80001a12:	e4a6                	sd	s1,72(sp)
    80001a14:	e0ca                	sd	s2,64(sp)
    80001a16:	fc4e                	sd	s3,56(sp)
    80001a18:	f852                	sd	s4,48(sp)
    80001a1a:	f456                	sd	s5,40(sp)
    80001a1c:	f05a                	sd	s6,32(sp)
    80001a1e:	ec5e                	sd	s7,24(sp)
    80001a20:	e862                	sd	s8,16(sp)
    80001a22:	e466                	sd	s9,8(sp)
    80001a24:	e06a                	sd	s10,0(sp)
    80001a26:	1080                	addi	s0,sp,96
    80001a28:	8baa                	mv	s7,a0
    80001a2a:	89ae                	mv	s3,a1
    80001a2c:	8ab2                	mv	s5,a2
    80001a2e:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80001a30:	00000097          	auipc	ra,0x0
    80001a34:	1f0080e7          	jalr	496(ra) # 80001c20 <myproc>
  while(len > 0){
    80001a38:	080a0363          	beqz	s4,80001abe <copyout+0xb2>
    80001a3c:	8c2a                	mv	s8,a0
    va0 = PGROUNDDOWN(dstva);
    80001a3e:	7cfd                	lui	s9,0xfffff
    if(va0 < p->sz && (pte = walk(pagetable, va0, 0))!=0 && *pte & PTE_V&& *pte & PTE_COW)
    80001a40:	10100d13          	li	s10,257
    n = PGSIZE - (dstva - va0);
    80001a44:	6b05                	lui	s6,0x1
    80001a46:	a0b1                	j	80001a92 <copyout+0x86>
    if(va0 < p->sz && (pte = walk(pagetable, va0, 0))!=0 && *pte & PTE_V&& *pte & PTE_COW)
    80001a48:	4601                	li	a2,0
    80001a4a:	85ca                	mv	a1,s2
    80001a4c:	855e                	mv	a0,s7
    80001a4e:	fffff097          	auipc	ra,0xfffff
    80001a52:	70a080e7          	jalr	1802(ra) # 80001158 <walk>
    80001a56:	c521                	beqz	a0,80001a9e <copyout+0x92>
    80001a58:	611c                	ld	a5,0(a0)
    80001a5a:	1017f793          	andi	a5,a5,257
    80001a5e:	05a79063          	bne	a5,s10,80001a9e <copyout+0x92>
        cow_Helper(pagetable,va0);
    80001a62:	85ca                	mv	a1,s2
    80001a64:	855e                	mv	a0,s7
    80001a66:	00000097          	auipc	ra,0x0
    80001a6a:	f04080e7          	jalr	-252(ra) # 8000196a <cow_Helper>
    80001a6e:	a805                	j	80001a9e <copyout+0x92>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80001a70:	412989b3          	sub	s3,s3,s2
    80001a74:	0004861b          	sext.w	a2,s1
    80001a78:	85d6                	mv	a1,s5
    80001a7a:	954e                	add	a0,a0,s3
    80001a7c:	fffff097          	auipc	ra,0xfffff
    80001a80:	450080e7          	jalr	1104(ra) # 80000ecc <memmove>
    len -= n;
    80001a84:	409a0a33          	sub	s4,s4,s1
    src += n;
    80001a88:	9aa6                	add	s5,s5,s1
    dstva = va0 + PGSIZE;
    80001a8a:	016909b3          	add	s3,s2,s6
  while(len > 0){
    80001a8e:	020a0663          	beqz	s4,80001aba <copyout+0xae>
    va0 = PGROUNDDOWN(dstva);
    80001a92:	0199f933          	and	s2,s3,s9
    if(va0 < p->sz && (pte = walk(pagetable, va0, 0))!=0 && *pte & PTE_V&& *pte & PTE_COW)
    80001a96:	048c3783          	ld	a5,72(s8)
    80001a9a:	faf967e3          	bltu	s2,a5,80001a48 <copyout+0x3c>
    pa0 = walkaddr(pagetable, va0);
    80001a9e:	85ca                	mv	a1,s2
    80001aa0:	855e                	mv	a0,s7
    80001aa2:	fffff097          	auipc	ra,0xfffff
    80001aa6:	75c080e7          	jalr	1884(ra) # 800011fe <walkaddr>
    if(pa0 == 0)
    80001aaa:	cd01                	beqz	a0,80001ac2 <copyout+0xb6>
    n = PGSIZE - (dstva - va0);
    80001aac:	413904b3          	sub	s1,s2,s3
    80001ab0:	94da                	add	s1,s1,s6
    if(n > len)
    80001ab2:	fa9a7fe3          	bgeu	s4,s1,80001a70 <copyout+0x64>
    80001ab6:	84d2                	mv	s1,s4
    80001ab8:	bf65                	j	80001a70 <copyout+0x64>
  return 0;
    80001aba:	4501                	li	a0,0
    80001abc:	a021                	j	80001ac4 <copyout+0xb8>
    80001abe:	4501                	li	a0,0
    80001ac0:	a011                	j	80001ac4 <copyout+0xb8>
      return -1;
    80001ac2:	557d                	li	a0,-1
}
    80001ac4:	60e6                	ld	ra,88(sp)
    80001ac6:	6446                	ld	s0,80(sp)
    80001ac8:	64a6                	ld	s1,72(sp)
    80001aca:	6906                	ld	s2,64(sp)
    80001acc:	79e2                	ld	s3,56(sp)
    80001ace:	7a42                	ld	s4,48(sp)
    80001ad0:	7aa2                	ld	s5,40(sp)
    80001ad2:	7b02                	ld	s6,32(sp)
    80001ad4:	6be2                	ld	s7,24(sp)
    80001ad6:	6c42                	ld	s8,16(sp)
    80001ad8:	6ca2                	ld	s9,8(sp)
    80001ada:	6d02                	ld	s10,0(sp)
    80001adc:	6125                	addi	sp,sp,96
    80001ade:	8082                	ret

0000000080001ae0 <wakeup1>:

// Wake up p if it is sleeping in wait(); used by exit().
// Caller must hold p->lock.
static void
wakeup1(struct proc *p)
{
    80001ae0:	1101                	addi	sp,sp,-32
    80001ae2:	ec06                	sd	ra,24(sp)
    80001ae4:	e822                	sd	s0,16(sp)
    80001ae6:	e426                	sd	s1,8(sp)
    80001ae8:	1000                	addi	s0,sp,32
    80001aea:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001aec:	fffff097          	auipc	ra,0xfffff
    80001af0:	20a080e7          	jalr	522(ra) # 80000cf6 <holding>
    80001af4:	c909                	beqz	a0,80001b06 <wakeup1+0x26>
    panic("wakeup1");
  if(p->chan == p && p->state == SLEEPING) {
    80001af6:	749c                	ld	a5,40(s1)
    80001af8:	00978f63          	beq	a5,s1,80001b16 <wakeup1+0x36>
    p->state = RUNNABLE;
  }
}
    80001afc:	60e2                	ld	ra,24(sp)
    80001afe:	6442                	ld	s0,16(sp)
    80001b00:	64a2                	ld	s1,8(sp)
    80001b02:	6105                	addi	sp,sp,32
    80001b04:	8082                	ret
    panic("wakeup1");
    80001b06:	00006517          	auipc	a0,0x6
    80001b0a:	6fa50513          	addi	a0,a0,1786 # 80008200 <digits+0x1c0>
    80001b0e:	fffff097          	auipc	ra,0xfffff
    80001b12:	a3a080e7          	jalr	-1478(ra) # 80000548 <panic>
  if(p->chan == p && p->state == SLEEPING) {
    80001b16:	4c98                	lw	a4,24(s1)
    80001b18:	4785                	li	a5,1
    80001b1a:	fef711e3          	bne	a4,a5,80001afc <wakeup1+0x1c>
    p->state = RUNNABLE;
    80001b1e:	4789                	li	a5,2
    80001b20:	cc9c                	sw	a5,24(s1)
}
    80001b22:	bfe9                	j	80001afc <wakeup1+0x1c>

0000000080001b24 <procinit>:
{
    80001b24:	715d                	addi	sp,sp,-80
    80001b26:	e486                	sd	ra,72(sp)
    80001b28:	e0a2                	sd	s0,64(sp)
    80001b2a:	fc26                	sd	s1,56(sp)
    80001b2c:	f84a                	sd	s2,48(sp)
    80001b2e:	f44e                	sd	s3,40(sp)
    80001b30:	f052                	sd	s4,32(sp)
    80001b32:	ec56                	sd	s5,24(sp)
    80001b34:	e85a                	sd	s6,16(sp)
    80001b36:	e45e                	sd	s7,8(sp)
    80001b38:	0880                	addi	s0,sp,80
  initlock(&pid_lock, "nextpid");
    80001b3a:	00006597          	auipc	a1,0x6
    80001b3e:	6ce58593          	addi	a1,a1,1742 # 80008208 <digits+0x1c8>
    80001b42:	00230517          	auipc	a0,0x230
    80001b46:	e2650513          	addi	a0,a0,-474 # 80231968 <pid_lock>
    80001b4a:	fffff097          	auipc	ra,0xfffff
    80001b4e:	196080e7          	jalr	406(ra) # 80000ce0 <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001b52:	00230917          	auipc	s2,0x230
    80001b56:	22e90913          	addi	s2,s2,558 # 80231d80 <proc>
      initlock(&p->lock, "proc");
    80001b5a:	00006b97          	auipc	s7,0x6
    80001b5e:	6b6b8b93          	addi	s7,s7,1718 # 80008210 <digits+0x1d0>
      uint64 va = KSTACK((int) (p - proc));
    80001b62:	8b4a                	mv	s6,s2
    80001b64:	00006a97          	auipc	s5,0x6
    80001b68:	49ca8a93          	addi	s5,s5,1180 # 80008000 <etext>
    80001b6c:	040009b7          	lui	s3,0x4000
    80001b70:	19fd                	addi	s3,s3,-1
    80001b72:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80001b74:	00236a17          	auipc	s4,0x236
    80001b78:	c0ca0a13          	addi	s4,s4,-1012 # 80237780 <tickslock>
      initlock(&p->lock, "proc");
    80001b7c:	85de                	mv	a1,s7
    80001b7e:	854a                	mv	a0,s2
    80001b80:	fffff097          	auipc	ra,0xfffff
    80001b84:	160080e7          	jalr	352(ra) # 80000ce0 <initlock>
      char *pa = kalloc();
    80001b88:	fffff097          	auipc	ra,0xfffff
    80001b8c:	ff4080e7          	jalr	-12(ra) # 80000b7c <kalloc>
    80001b90:	85aa                	mv	a1,a0
      if(pa == 0)
    80001b92:	c929                	beqz	a0,80001be4 <procinit+0xc0>
      uint64 va = KSTACK((int) (p - proc));
    80001b94:	416904b3          	sub	s1,s2,s6
    80001b98:	848d                	srai	s1,s1,0x3
    80001b9a:	000ab783          	ld	a5,0(s5)
    80001b9e:	02f484b3          	mul	s1,s1,a5
    80001ba2:	2485                	addiw	s1,s1,1
    80001ba4:	00d4949b          	slliw	s1,s1,0xd
    80001ba8:	409984b3          	sub	s1,s3,s1
      kvmmap(va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001bac:	4699                	li	a3,6
    80001bae:	6605                	lui	a2,0x1
    80001bb0:	8526                	mv	a0,s1
    80001bb2:	fffff097          	auipc	ra,0xfffff
    80001bb6:	77a080e7          	jalr	1914(ra) # 8000132c <kvmmap>
      p->kstack = va;
    80001bba:	04993023          	sd	s1,64(s2)
  for(p = proc; p < &proc[NPROC]; p++) {
    80001bbe:	16890913          	addi	s2,s2,360
    80001bc2:	fb491de3          	bne	s2,s4,80001b7c <procinit+0x58>
  kvminithart();
    80001bc6:	fffff097          	auipc	ra,0xfffff
    80001bca:	56e080e7          	jalr	1390(ra) # 80001134 <kvminithart>
}
    80001bce:	60a6                	ld	ra,72(sp)
    80001bd0:	6406                	ld	s0,64(sp)
    80001bd2:	74e2                	ld	s1,56(sp)
    80001bd4:	7942                	ld	s2,48(sp)
    80001bd6:	79a2                	ld	s3,40(sp)
    80001bd8:	7a02                	ld	s4,32(sp)
    80001bda:	6ae2                	ld	s5,24(sp)
    80001bdc:	6b42                	ld	s6,16(sp)
    80001bde:	6ba2                	ld	s7,8(sp)
    80001be0:	6161                	addi	sp,sp,80
    80001be2:	8082                	ret
        panic("kalloc");
    80001be4:	00006517          	auipc	a0,0x6
    80001be8:	63450513          	addi	a0,a0,1588 # 80008218 <digits+0x1d8>
    80001bec:	fffff097          	auipc	ra,0xfffff
    80001bf0:	95c080e7          	jalr	-1700(ra) # 80000548 <panic>

0000000080001bf4 <cpuid>:
{
    80001bf4:	1141                	addi	sp,sp,-16
    80001bf6:	e422                	sd	s0,8(sp)
    80001bf8:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80001bfa:	8512                	mv	a0,tp
}
    80001bfc:	2501                	sext.w	a0,a0
    80001bfe:	6422                	ld	s0,8(sp)
    80001c00:	0141                	addi	sp,sp,16
    80001c02:	8082                	ret

0000000080001c04 <mycpu>:
mycpu(void) {
    80001c04:	1141                	addi	sp,sp,-16
    80001c06:	e422                	sd	s0,8(sp)
    80001c08:	0800                	addi	s0,sp,16
    80001c0a:	8792                	mv	a5,tp
  struct cpu *c = &cpus[id];
    80001c0c:	2781                	sext.w	a5,a5
    80001c0e:	079e                	slli	a5,a5,0x7
}
    80001c10:	00230517          	auipc	a0,0x230
    80001c14:	d7050513          	addi	a0,a0,-656 # 80231980 <cpus>
    80001c18:	953e                	add	a0,a0,a5
    80001c1a:	6422                	ld	s0,8(sp)
    80001c1c:	0141                	addi	sp,sp,16
    80001c1e:	8082                	ret

0000000080001c20 <myproc>:
myproc(void) {
    80001c20:	1101                	addi	sp,sp,-32
    80001c22:	ec06                	sd	ra,24(sp)
    80001c24:	e822                	sd	s0,16(sp)
    80001c26:	e426                	sd	s1,8(sp)
    80001c28:	1000                	addi	s0,sp,32
  push_off();
    80001c2a:	fffff097          	auipc	ra,0xfffff
    80001c2e:	0fa080e7          	jalr	250(ra) # 80000d24 <push_off>
    80001c32:	8792                	mv	a5,tp
  struct proc *p = c->proc;
    80001c34:	2781                	sext.w	a5,a5
    80001c36:	079e                	slli	a5,a5,0x7
    80001c38:	00230717          	auipc	a4,0x230
    80001c3c:	d3070713          	addi	a4,a4,-720 # 80231968 <pid_lock>
    80001c40:	97ba                	add	a5,a5,a4
    80001c42:	6f84                	ld	s1,24(a5)
  pop_off();
    80001c44:	fffff097          	auipc	ra,0xfffff
    80001c48:	180080e7          	jalr	384(ra) # 80000dc4 <pop_off>
}
    80001c4c:	8526                	mv	a0,s1
    80001c4e:	60e2                	ld	ra,24(sp)
    80001c50:	6442                	ld	s0,16(sp)
    80001c52:	64a2                	ld	s1,8(sp)
    80001c54:	6105                	addi	sp,sp,32
    80001c56:	8082                	ret

0000000080001c58 <forkret>:
{
    80001c58:	1141                	addi	sp,sp,-16
    80001c5a:	e406                	sd	ra,8(sp)
    80001c5c:	e022                	sd	s0,0(sp)
    80001c5e:	0800                	addi	s0,sp,16
  release(&myproc()->lock);
    80001c60:	00000097          	auipc	ra,0x0
    80001c64:	fc0080e7          	jalr	-64(ra) # 80001c20 <myproc>
    80001c68:	fffff097          	auipc	ra,0xfffff
    80001c6c:	1bc080e7          	jalr	444(ra) # 80000e24 <release>
  if (first) {
    80001c70:	00007797          	auipc	a5,0x7
    80001c74:	be07a783          	lw	a5,-1056(a5) # 80008850 <first.1673>
    80001c78:	eb89                	bnez	a5,80001c8a <forkret+0x32>
  usertrapret();
    80001c7a:	00001097          	auipc	ra,0x1
    80001c7e:	c1c080e7          	jalr	-996(ra) # 80002896 <usertrapret>
}
    80001c82:	60a2                	ld	ra,8(sp)
    80001c84:	6402                	ld	s0,0(sp)
    80001c86:	0141                	addi	sp,sp,16
    80001c88:	8082                	ret
    first = 0;
    80001c8a:	00007797          	auipc	a5,0x7
    80001c8e:	bc07a323          	sw	zero,-1082(a5) # 80008850 <first.1673>
    fsinit(ROOTDEV);
    80001c92:	4505                	li	a0,1
    80001c94:	00002097          	auipc	ra,0x2
    80001c98:	9b4080e7          	jalr	-1612(ra) # 80003648 <fsinit>
    80001c9c:	bff9                	j	80001c7a <forkret+0x22>

0000000080001c9e <allocpid>:
allocpid() {
    80001c9e:	1101                	addi	sp,sp,-32
    80001ca0:	ec06                	sd	ra,24(sp)
    80001ca2:	e822                	sd	s0,16(sp)
    80001ca4:	e426                	sd	s1,8(sp)
    80001ca6:	e04a                	sd	s2,0(sp)
    80001ca8:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001caa:	00230917          	auipc	s2,0x230
    80001cae:	cbe90913          	addi	s2,s2,-834 # 80231968 <pid_lock>
    80001cb2:	854a                	mv	a0,s2
    80001cb4:	fffff097          	auipc	ra,0xfffff
    80001cb8:	0bc080e7          	jalr	188(ra) # 80000d70 <acquire>
  pid = nextpid;
    80001cbc:	00007797          	auipc	a5,0x7
    80001cc0:	b9878793          	addi	a5,a5,-1128 # 80008854 <nextpid>
    80001cc4:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001cc6:	0014871b          	addiw	a4,s1,1
    80001cca:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001ccc:	854a                	mv	a0,s2
    80001cce:	fffff097          	auipc	ra,0xfffff
    80001cd2:	156080e7          	jalr	342(ra) # 80000e24 <release>
}
    80001cd6:	8526                	mv	a0,s1
    80001cd8:	60e2                	ld	ra,24(sp)
    80001cda:	6442                	ld	s0,16(sp)
    80001cdc:	64a2                	ld	s1,8(sp)
    80001cde:	6902                	ld	s2,0(sp)
    80001ce0:	6105                	addi	sp,sp,32
    80001ce2:	8082                	ret

0000000080001ce4 <proc_pagetable>:
{
    80001ce4:	1101                	addi	sp,sp,-32
    80001ce6:	ec06                	sd	ra,24(sp)
    80001ce8:	e822                	sd	s0,16(sp)
    80001cea:	e426                	sd	s1,8(sp)
    80001cec:	e04a                	sd	s2,0(sp)
    80001cee:	1000                	addi	s0,sp,32
    80001cf0:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001cf2:	00000097          	auipc	ra,0x0
    80001cf6:	808080e7          	jalr	-2040(ra) # 800014fa <uvmcreate>
    80001cfa:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001cfc:	c121                	beqz	a0,80001d3c <proc_pagetable+0x58>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001cfe:	4729                	li	a4,10
    80001d00:	00005697          	auipc	a3,0x5
    80001d04:	30068693          	addi	a3,a3,768 # 80007000 <_trampoline>
    80001d08:	6605                	lui	a2,0x1
    80001d0a:	040005b7          	lui	a1,0x4000
    80001d0e:	15fd                	addi	a1,a1,-1
    80001d10:	05b2                	slli	a1,a1,0xc
    80001d12:	fffff097          	auipc	ra,0xfffff
    80001d16:	58c080e7          	jalr	1420(ra) # 8000129e <mappages>
    80001d1a:	02054863          	bltz	a0,80001d4a <proc_pagetable+0x66>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001d1e:	4719                	li	a4,6
    80001d20:	05893683          	ld	a3,88(s2)
    80001d24:	6605                	lui	a2,0x1
    80001d26:	020005b7          	lui	a1,0x2000
    80001d2a:	15fd                	addi	a1,a1,-1
    80001d2c:	05b6                	slli	a1,a1,0xd
    80001d2e:	8526                	mv	a0,s1
    80001d30:	fffff097          	auipc	ra,0xfffff
    80001d34:	56e080e7          	jalr	1390(ra) # 8000129e <mappages>
    80001d38:	02054163          	bltz	a0,80001d5a <proc_pagetable+0x76>
}
    80001d3c:	8526                	mv	a0,s1
    80001d3e:	60e2                	ld	ra,24(sp)
    80001d40:	6442                	ld	s0,16(sp)
    80001d42:	64a2                	ld	s1,8(sp)
    80001d44:	6902                	ld	s2,0(sp)
    80001d46:	6105                	addi	sp,sp,32
    80001d48:	8082                	ret
    uvmfree(pagetable, 0);
    80001d4a:	4581                	li	a1,0
    80001d4c:	8526                	mv	a0,s1
    80001d4e:	00000097          	auipc	ra,0x0
    80001d52:	9a8080e7          	jalr	-1624(ra) # 800016f6 <uvmfree>
    return 0;
    80001d56:	4481                	li	s1,0
    80001d58:	b7d5                	j	80001d3c <proc_pagetable+0x58>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001d5a:	4681                	li	a3,0
    80001d5c:	4605                	li	a2,1
    80001d5e:	040005b7          	lui	a1,0x4000
    80001d62:	15fd                	addi	a1,a1,-1
    80001d64:	05b2                	slli	a1,a1,0xc
    80001d66:	8526                	mv	a0,s1
    80001d68:	fffff097          	auipc	ra,0xfffff
    80001d6c:	6ce080e7          	jalr	1742(ra) # 80001436 <uvmunmap>
    uvmfree(pagetable, 0);
    80001d70:	4581                	li	a1,0
    80001d72:	8526                	mv	a0,s1
    80001d74:	00000097          	auipc	ra,0x0
    80001d78:	982080e7          	jalr	-1662(ra) # 800016f6 <uvmfree>
    return 0;
    80001d7c:	4481                	li	s1,0
    80001d7e:	bf7d                	j	80001d3c <proc_pagetable+0x58>

0000000080001d80 <proc_freepagetable>:
{
    80001d80:	1101                	addi	sp,sp,-32
    80001d82:	ec06                	sd	ra,24(sp)
    80001d84:	e822                	sd	s0,16(sp)
    80001d86:	e426                	sd	s1,8(sp)
    80001d88:	e04a                	sd	s2,0(sp)
    80001d8a:	1000                	addi	s0,sp,32
    80001d8c:	84aa                	mv	s1,a0
    80001d8e:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001d90:	4681                	li	a3,0
    80001d92:	4605                	li	a2,1
    80001d94:	040005b7          	lui	a1,0x4000
    80001d98:	15fd                	addi	a1,a1,-1
    80001d9a:	05b2                	slli	a1,a1,0xc
    80001d9c:	fffff097          	auipc	ra,0xfffff
    80001da0:	69a080e7          	jalr	1690(ra) # 80001436 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001da4:	4681                	li	a3,0
    80001da6:	4605                	li	a2,1
    80001da8:	020005b7          	lui	a1,0x2000
    80001dac:	15fd                	addi	a1,a1,-1
    80001dae:	05b6                	slli	a1,a1,0xd
    80001db0:	8526                	mv	a0,s1
    80001db2:	fffff097          	auipc	ra,0xfffff
    80001db6:	684080e7          	jalr	1668(ra) # 80001436 <uvmunmap>
  uvmfree(pagetable, sz);
    80001dba:	85ca                	mv	a1,s2
    80001dbc:	8526                	mv	a0,s1
    80001dbe:	00000097          	auipc	ra,0x0
    80001dc2:	938080e7          	jalr	-1736(ra) # 800016f6 <uvmfree>
}
    80001dc6:	60e2                	ld	ra,24(sp)
    80001dc8:	6442                	ld	s0,16(sp)
    80001dca:	64a2                	ld	s1,8(sp)
    80001dcc:	6902                	ld	s2,0(sp)
    80001dce:	6105                	addi	sp,sp,32
    80001dd0:	8082                	ret

0000000080001dd2 <freeproc>:
{
    80001dd2:	1101                	addi	sp,sp,-32
    80001dd4:	ec06                	sd	ra,24(sp)
    80001dd6:	e822                	sd	s0,16(sp)
    80001dd8:	e426                	sd	s1,8(sp)
    80001dda:	1000                	addi	s0,sp,32
    80001ddc:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001dde:	6d28                	ld	a0,88(a0)
    80001de0:	c509                	beqz	a0,80001dea <freeproc+0x18>
    kfree((void*)p->trapframe);
    80001de2:	fffff097          	auipc	ra,0xfffff
    80001de6:	c42080e7          	jalr	-958(ra) # 80000a24 <kfree>
  p->trapframe = 0;
    80001dea:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001dee:	68a8                	ld	a0,80(s1)
    80001df0:	c511                	beqz	a0,80001dfc <freeproc+0x2a>
    proc_freepagetable(p->pagetable, p->sz);
    80001df2:	64ac                	ld	a1,72(s1)
    80001df4:	00000097          	auipc	ra,0x0
    80001df8:	f8c080e7          	jalr	-116(ra) # 80001d80 <proc_freepagetable>
  p->pagetable = 0;
    80001dfc:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001e00:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001e04:	0204ac23          	sw	zero,56(s1)
  p->parent = 0;
    80001e08:	0204b023          	sd	zero,32(s1)
  p->name[0] = 0;
    80001e0c:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001e10:	0204b423          	sd	zero,40(s1)
  p->killed = 0;
    80001e14:	0204a823          	sw	zero,48(s1)
  p->xstate = 0;
    80001e18:	0204aa23          	sw	zero,52(s1)
  p->state = UNUSED;
    80001e1c:	0004ac23          	sw	zero,24(s1)
}
    80001e20:	60e2                	ld	ra,24(sp)
    80001e22:	6442                	ld	s0,16(sp)
    80001e24:	64a2                	ld	s1,8(sp)
    80001e26:	6105                	addi	sp,sp,32
    80001e28:	8082                	ret

0000000080001e2a <allocproc>:
{
    80001e2a:	1101                	addi	sp,sp,-32
    80001e2c:	ec06                	sd	ra,24(sp)
    80001e2e:	e822                	sd	s0,16(sp)
    80001e30:	e426                	sd	s1,8(sp)
    80001e32:	e04a                	sd	s2,0(sp)
    80001e34:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001e36:	00230497          	auipc	s1,0x230
    80001e3a:	f4a48493          	addi	s1,s1,-182 # 80231d80 <proc>
    80001e3e:	00236917          	auipc	s2,0x236
    80001e42:	94290913          	addi	s2,s2,-1726 # 80237780 <tickslock>
    acquire(&p->lock);
    80001e46:	8526                	mv	a0,s1
    80001e48:	fffff097          	auipc	ra,0xfffff
    80001e4c:	f28080e7          	jalr	-216(ra) # 80000d70 <acquire>
    if(p->state == UNUSED) {
    80001e50:	4c9c                	lw	a5,24(s1)
    80001e52:	cf81                	beqz	a5,80001e6a <allocproc+0x40>
      release(&p->lock);
    80001e54:	8526                	mv	a0,s1
    80001e56:	fffff097          	auipc	ra,0xfffff
    80001e5a:	fce080e7          	jalr	-50(ra) # 80000e24 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001e5e:	16848493          	addi	s1,s1,360
    80001e62:	ff2492e3          	bne	s1,s2,80001e46 <allocproc+0x1c>
  return 0;
    80001e66:	4481                	li	s1,0
    80001e68:	a0b9                	j	80001eb6 <allocproc+0x8c>
  p->pid = allocpid();
    80001e6a:	00000097          	auipc	ra,0x0
    80001e6e:	e34080e7          	jalr	-460(ra) # 80001c9e <allocpid>
    80001e72:	dc88                	sw	a0,56(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001e74:	fffff097          	auipc	ra,0xfffff
    80001e78:	d08080e7          	jalr	-760(ra) # 80000b7c <kalloc>
    80001e7c:	892a                	mv	s2,a0
    80001e7e:	eca8                	sd	a0,88(s1)
    80001e80:	c131                	beqz	a0,80001ec4 <allocproc+0x9a>
  p->pagetable = proc_pagetable(p);
    80001e82:	8526                	mv	a0,s1
    80001e84:	00000097          	auipc	ra,0x0
    80001e88:	e60080e7          	jalr	-416(ra) # 80001ce4 <proc_pagetable>
    80001e8c:	892a                	mv	s2,a0
    80001e8e:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001e90:	c129                	beqz	a0,80001ed2 <allocproc+0xa8>
  memset(&p->context, 0, sizeof(p->context));
    80001e92:	07000613          	li	a2,112
    80001e96:	4581                	li	a1,0
    80001e98:	06048513          	addi	a0,s1,96
    80001e9c:	fffff097          	auipc	ra,0xfffff
    80001ea0:	fd0080e7          	jalr	-48(ra) # 80000e6c <memset>
  p->context.ra = (uint64)forkret;
    80001ea4:	00000797          	auipc	a5,0x0
    80001ea8:	db478793          	addi	a5,a5,-588 # 80001c58 <forkret>
    80001eac:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001eae:	60bc                	ld	a5,64(s1)
    80001eb0:	6705                	lui	a4,0x1
    80001eb2:	97ba                	add	a5,a5,a4
    80001eb4:	f4bc                	sd	a5,104(s1)
}
    80001eb6:	8526                	mv	a0,s1
    80001eb8:	60e2                	ld	ra,24(sp)
    80001eba:	6442                	ld	s0,16(sp)
    80001ebc:	64a2                	ld	s1,8(sp)
    80001ebe:	6902                	ld	s2,0(sp)
    80001ec0:	6105                	addi	sp,sp,32
    80001ec2:	8082                	ret
    release(&p->lock);
    80001ec4:	8526                	mv	a0,s1
    80001ec6:	fffff097          	auipc	ra,0xfffff
    80001eca:	f5e080e7          	jalr	-162(ra) # 80000e24 <release>
    return 0;
    80001ece:	84ca                	mv	s1,s2
    80001ed0:	b7dd                	j	80001eb6 <allocproc+0x8c>
    freeproc(p);
    80001ed2:	8526                	mv	a0,s1
    80001ed4:	00000097          	auipc	ra,0x0
    80001ed8:	efe080e7          	jalr	-258(ra) # 80001dd2 <freeproc>
    release(&p->lock);
    80001edc:	8526                	mv	a0,s1
    80001ede:	fffff097          	auipc	ra,0xfffff
    80001ee2:	f46080e7          	jalr	-186(ra) # 80000e24 <release>
    return 0;
    80001ee6:	84ca                	mv	s1,s2
    80001ee8:	b7f9                	j	80001eb6 <allocproc+0x8c>

0000000080001eea <userinit>:
{
    80001eea:	1101                	addi	sp,sp,-32
    80001eec:	ec06                	sd	ra,24(sp)
    80001eee:	e822                	sd	s0,16(sp)
    80001ef0:	e426                	sd	s1,8(sp)
    80001ef2:	1000                	addi	s0,sp,32
  p = allocproc();
    80001ef4:	00000097          	auipc	ra,0x0
    80001ef8:	f36080e7          	jalr	-202(ra) # 80001e2a <allocproc>
    80001efc:	84aa                	mv	s1,a0
  initproc = p;
    80001efe:	00007797          	auipc	a5,0x7
    80001f02:	10a7bd23          	sd	a0,282(a5) # 80009018 <initproc>
  uvminit(p->pagetable, initcode, sizeof(initcode));
    80001f06:	03400613          	li	a2,52
    80001f0a:	00007597          	auipc	a1,0x7
    80001f0e:	95658593          	addi	a1,a1,-1706 # 80008860 <initcode>
    80001f12:	6928                	ld	a0,80(a0)
    80001f14:	fffff097          	auipc	ra,0xfffff
    80001f18:	614080e7          	jalr	1556(ra) # 80001528 <uvminit>
  p->sz = PGSIZE;
    80001f1c:	6785                	lui	a5,0x1
    80001f1e:	e4bc                	sd	a5,72(s1)
  p->trapframe->epc = 0;      // user program counter
    80001f20:	6cb8                	ld	a4,88(s1)
    80001f22:	00073c23          	sd	zero,24(a4) # 1018 <_entry-0x7fffefe8>
  p->trapframe->sp = PGSIZE;  // user stack pointer
    80001f26:	6cb8                	ld	a4,88(s1)
    80001f28:	fb1c                	sd	a5,48(a4)
  safestrcpy(p->name, "initcode", sizeof(p->name));
    80001f2a:	4641                	li	a2,16
    80001f2c:	00006597          	auipc	a1,0x6
    80001f30:	2f458593          	addi	a1,a1,756 # 80008220 <digits+0x1e0>
    80001f34:	15848513          	addi	a0,s1,344
    80001f38:	fffff097          	auipc	ra,0xfffff
    80001f3c:	08a080e7          	jalr	138(ra) # 80000fc2 <safestrcpy>
  p->cwd = namei("/");
    80001f40:	00006517          	auipc	a0,0x6
    80001f44:	2f050513          	addi	a0,a0,752 # 80008230 <digits+0x1f0>
    80001f48:	00002097          	auipc	ra,0x2
    80001f4c:	12c080e7          	jalr	300(ra) # 80004074 <namei>
    80001f50:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001f54:	4789                	li	a5,2
    80001f56:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001f58:	8526                	mv	a0,s1
    80001f5a:	fffff097          	auipc	ra,0xfffff
    80001f5e:	eca080e7          	jalr	-310(ra) # 80000e24 <release>
}
    80001f62:	60e2                	ld	ra,24(sp)
    80001f64:	6442                	ld	s0,16(sp)
    80001f66:	64a2                	ld	s1,8(sp)
    80001f68:	6105                	addi	sp,sp,32
    80001f6a:	8082                	ret

0000000080001f6c <growproc>:
{
    80001f6c:	1101                	addi	sp,sp,-32
    80001f6e:	ec06                	sd	ra,24(sp)
    80001f70:	e822                	sd	s0,16(sp)
    80001f72:	e426                	sd	s1,8(sp)
    80001f74:	e04a                	sd	s2,0(sp)
    80001f76:	1000                	addi	s0,sp,32
    80001f78:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001f7a:	00000097          	auipc	ra,0x0
    80001f7e:	ca6080e7          	jalr	-858(ra) # 80001c20 <myproc>
    80001f82:	892a                	mv	s2,a0
  sz = p->sz;
    80001f84:	652c                	ld	a1,72(a0)
    80001f86:	0005861b          	sext.w	a2,a1
  if(n > 0){
    80001f8a:	00904f63          	bgtz	s1,80001fa8 <growproc+0x3c>
  } else if(n < 0){
    80001f8e:	0204cc63          	bltz	s1,80001fc6 <growproc+0x5a>
  p->sz = sz;
    80001f92:	1602                	slli	a2,a2,0x20
    80001f94:	9201                	srli	a2,a2,0x20
    80001f96:	04c93423          	sd	a2,72(s2)
  return 0;
    80001f9a:	4501                	li	a0,0
}
    80001f9c:	60e2                	ld	ra,24(sp)
    80001f9e:	6442                	ld	s0,16(sp)
    80001fa0:	64a2                	ld	s1,8(sp)
    80001fa2:	6902                	ld	s2,0(sp)
    80001fa4:	6105                	addi	sp,sp,32
    80001fa6:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n)) == 0) {
    80001fa8:	9e25                	addw	a2,a2,s1
    80001faa:	1602                	slli	a2,a2,0x20
    80001fac:	9201                	srli	a2,a2,0x20
    80001fae:	1582                	slli	a1,a1,0x20
    80001fb0:	9181                	srli	a1,a1,0x20
    80001fb2:	6928                	ld	a0,80(a0)
    80001fb4:	fffff097          	auipc	ra,0xfffff
    80001fb8:	62e080e7          	jalr	1582(ra) # 800015e2 <uvmalloc>
    80001fbc:	0005061b          	sext.w	a2,a0
    80001fc0:	fa69                	bnez	a2,80001f92 <growproc+0x26>
      return -1;
    80001fc2:	557d                	li	a0,-1
    80001fc4:	bfe1                	j	80001f9c <growproc+0x30>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001fc6:	9e25                	addw	a2,a2,s1
    80001fc8:	1602                	slli	a2,a2,0x20
    80001fca:	9201                	srli	a2,a2,0x20
    80001fcc:	1582                	slli	a1,a1,0x20
    80001fce:	9181                	srli	a1,a1,0x20
    80001fd0:	6928                	ld	a0,80(a0)
    80001fd2:	fffff097          	auipc	ra,0xfffff
    80001fd6:	5c8080e7          	jalr	1480(ra) # 8000159a <uvmdealloc>
    80001fda:	0005061b          	sext.w	a2,a0
    80001fde:	bf55                	j	80001f92 <growproc+0x26>

0000000080001fe0 <fork>:
{
    80001fe0:	7179                	addi	sp,sp,-48
    80001fe2:	f406                	sd	ra,40(sp)
    80001fe4:	f022                	sd	s0,32(sp)
    80001fe6:	ec26                	sd	s1,24(sp)
    80001fe8:	e84a                	sd	s2,16(sp)
    80001fea:	e44e                	sd	s3,8(sp)
    80001fec:	e052                	sd	s4,0(sp)
    80001fee:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001ff0:	00000097          	auipc	ra,0x0
    80001ff4:	c30080e7          	jalr	-976(ra) # 80001c20 <myproc>
    80001ff8:	892a                	mv	s2,a0
  if((np = allocproc()) == 0){
    80001ffa:	00000097          	auipc	ra,0x0
    80001ffe:	e30080e7          	jalr	-464(ra) # 80001e2a <allocproc>
    80002002:	c175                	beqz	a0,800020e6 <fork+0x106>
    80002004:	89aa                	mv	s3,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80002006:	04893603          	ld	a2,72(s2)
    8000200a:	692c                	ld	a1,80(a0)
    8000200c:	05093503          	ld	a0,80(s2)
    80002010:	fffff097          	auipc	ra,0xfffff
    80002014:	71e080e7          	jalr	1822(ra) # 8000172e <uvmcopy>
    80002018:	04054863          	bltz	a0,80002068 <fork+0x88>
  np->sz = p->sz;
    8000201c:	04893783          	ld	a5,72(s2)
    80002020:	04f9b423          	sd	a5,72(s3) # 4000048 <_entry-0x7bffffb8>
  np->parent = p;
    80002024:	0329b023          	sd	s2,32(s3)
  *(np->trapframe) = *(p->trapframe);
    80002028:	05893683          	ld	a3,88(s2)
    8000202c:	87b6                	mv	a5,a3
    8000202e:	0589b703          	ld	a4,88(s3)
    80002032:	12068693          	addi	a3,a3,288
    80002036:	0007b803          	ld	a6,0(a5) # 1000 <_entry-0x7ffff000>
    8000203a:	6788                	ld	a0,8(a5)
    8000203c:	6b8c                	ld	a1,16(a5)
    8000203e:	6f90                	ld	a2,24(a5)
    80002040:	01073023          	sd	a6,0(a4)
    80002044:	e708                	sd	a0,8(a4)
    80002046:	eb0c                	sd	a1,16(a4)
    80002048:	ef10                	sd	a2,24(a4)
    8000204a:	02078793          	addi	a5,a5,32
    8000204e:	02070713          	addi	a4,a4,32
    80002052:	fed792e3          	bne	a5,a3,80002036 <fork+0x56>
  np->trapframe->a0 = 0;
    80002056:	0589b783          	ld	a5,88(s3)
    8000205a:	0607b823          	sd	zero,112(a5)
    8000205e:	0d000493          	li	s1,208
  for(i = 0; i < NOFILE; i++)
    80002062:	15000a13          	li	s4,336
    80002066:	a03d                	j	80002094 <fork+0xb4>
    freeproc(np);
    80002068:	854e                	mv	a0,s3
    8000206a:	00000097          	auipc	ra,0x0
    8000206e:	d68080e7          	jalr	-664(ra) # 80001dd2 <freeproc>
    release(&np->lock);
    80002072:	854e                	mv	a0,s3
    80002074:	fffff097          	auipc	ra,0xfffff
    80002078:	db0080e7          	jalr	-592(ra) # 80000e24 <release>
    return -1;
    8000207c:	54fd                	li	s1,-1
    8000207e:	a899                	j	800020d4 <fork+0xf4>
      np->ofile[i] = filedup(p->ofile[i]);
    80002080:	00002097          	auipc	ra,0x2
    80002084:	680080e7          	jalr	1664(ra) # 80004700 <filedup>
    80002088:	009987b3          	add	a5,s3,s1
    8000208c:	e388                	sd	a0,0(a5)
  for(i = 0; i < NOFILE; i++)
    8000208e:	04a1                	addi	s1,s1,8
    80002090:	01448763          	beq	s1,s4,8000209e <fork+0xbe>
    if(p->ofile[i])
    80002094:	009907b3          	add	a5,s2,s1
    80002098:	6388                	ld	a0,0(a5)
    8000209a:	f17d                	bnez	a0,80002080 <fork+0xa0>
    8000209c:	bfcd                	j	8000208e <fork+0xae>
  np->cwd = idup(p->cwd);
    8000209e:	15093503          	ld	a0,336(s2)
    800020a2:	00001097          	auipc	ra,0x1
    800020a6:	7e0080e7          	jalr	2016(ra) # 80003882 <idup>
    800020aa:	14a9b823          	sd	a0,336(s3)
  safestrcpy(np->name, p->name, sizeof(p->name));
    800020ae:	4641                	li	a2,16
    800020b0:	15890593          	addi	a1,s2,344
    800020b4:	15898513          	addi	a0,s3,344
    800020b8:	fffff097          	auipc	ra,0xfffff
    800020bc:	f0a080e7          	jalr	-246(ra) # 80000fc2 <safestrcpy>
  pid = np->pid;
    800020c0:	0389a483          	lw	s1,56(s3)
  np->state = RUNNABLE;
    800020c4:	4789                	li	a5,2
    800020c6:	00f9ac23          	sw	a5,24(s3)
  release(&np->lock);
    800020ca:	854e                	mv	a0,s3
    800020cc:	fffff097          	auipc	ra,0xfffff
    800020d0:	d58080e7          	jalr	-680(ra) # 80000e24 <release>
}
    800020d4:	8526                	mv	a0,s1
    800020d6:	70a2                	ld	ra,40(sp)
    800020d8:	7402                	ld	s0,32(sp)
    800020da:	64e2                	ld	s1,24(sp)
    800020dc:	6942                	ld	s2,16(sp)
    800020de:	69a2                	ld	s3,8(sp)
    800020e0:	6a02                	ld	s4,0(sp)
    800020e2:	6145                	addi	sp,sp,48
    800020e4:	8082                	ret
    return -1;
    800020e6:	54fd                	li	s1,-1
    800020e8:	b7f5                	j	800020d4 <fork+0xf4>

00000000800020ea <reparent>:
{
    800020ea:	7179                	addi	sp,sp,-48
    800020ec:	f406                	sd	ra,40(sp)
    800020ee:	f022                	sd	s0,32(sp)
    800020f0:	ec26                	sd	s1,24(sp)
    800020f2:	e84a                	sd	s2,16(sp)
    800020f4:	e44e                	sd	s3,8(sp)
    800020f6:	e052                	sd	s4,0(sp)
    800020f8:	1800                	addi	s0,sp,48
    800020fa:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800020fc:	00230497          	auipc	s1,0x230
    80002100:	c8448493          	addi	s1,s1,-892 # 80231d80 <proc>
      pp->parent = initproc;
    80002104:	00007a17          	auipc	s4,0x7
    80002108:	f14a0a13          	addi	s4,s4,-236 # 80009018 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    8000210c:	00235997          	auipc	s3,0x235
    80002110:	67498993          	addi	s3,s3,1652 # 80237780 <tickslock>
    80002114:	a029                	j	8000211e <reparent+0x34>
    80002116:	16848493          	addi	s1,s1,360
    8000211a:	03348363          	beq	s1,s3,80002140 <reparent+0x56>
    if(pp->parent == p){
    8000211e:	709c                	ld	a5,32(s1)
    80002120:	ff279be3          	bne	a5,s2,80002116 <reparent+0x2c>
      acquire(&pp->lock);
    80002124:	8526                	mv	a0,s1
    80002126:	fffff097          	auipc	ra,0xfffff
    8000212a:	c4a080e7          	jalr	-950(ra) # 80000d70 <acquire>
      pp->parent = initproc;
    8000212e:	000a3783          	ld	a5,0(s4)
    80002132:	f09c                	sd	a5,32(s1)
      release(&pp->lock);
    80002134:	8526                	mv	a0,s1
    80002136:	fffff097          	auipc	ra,0xfffff
    8000213a:	cee080e7          	jalr	-786(ra) # 80000e24 <release>
    8000213e:	bfe1                	j	80002116 <reparent+0x2c>
}
    80002140:	70a2                	ld	ra,40(sp)
    80002142:	7402                	ld	s0,32(sp)
    80002144:	64e2                	ld	s1,24(sp)
    80002146:	6942                	ld	s2,16(sp)
    80002148:	69a2                	ld	s3,8(sp)
    8000214a:	6a02                	ld	s4,0(sp)
    8000214c:	6145                	addi	sp,sp,48
    8000214e:	8082                	ret

0000000080002150 <scheduler>:
{
    80002150:	711d                	addi	sp,sp,-96
    80002152:	ec86                	sd	ra,88(sp)
    80002154:	e8a2                	sd	s0,80(sp)
    80002156:	e4a6                	sd	s1,72(sp)
    80002158:	e0ca                	sd	s2,64(sp)
    8000215a:	fc4e                	sd	s3,56(sp)
    8000215c:	f852                	sd	s4,48(sp)
    8000215e:	f456                	sd	s5,40(sp)
    80002160:	f05a                	sd	s6,32(sp)
    80002162:	ec5e                	sd	s7,24(sp)
    80002164:	e862                	sd	s8,16(sp)
    80002166:	e466                	sd	s9,8(sp)
    80002168:	1080                	addi	s0,sp,96
    8000216a:	8792                	mv	a5,tp
  int id = r_tp();
    8000216c:	2781                	sext.w	a5,a5
  c->proc = 0;
    8000216e:	00779c13          	slli	s8,a5,0x7
    80002172:	0022f717          	auipc	a4,0x22f
    80002176:	7f670713          	addi	a4,a4,2038 # 80231968 <pid_lock>
    8000217a:	9762                	add	a4,a4,s8
    8000217c:	00073c23          	sd	zero,24(a4)
        swtch(&c->context, &p->context);
    80002180:	00230717          	auipc	a4,0x230
    80002184:	80870713          	addi	a4,a4,-2040 # 80231988 <cpus+0x8>
    80002188:	9c3a                	add	s8,s8,a4
      if(p->state == RUNNABLE) {
    8000218a:	4a89                	li	s5,2
        c->proc = p;
    8000218c:	079e                	slli	a5,a5,0x7
    8000218e:	0022fb17          	auipc	s6,0x22f
    80002192:	7dab0b13          	addi	s6,s6,2010 # 80231968 <pid_lock>
    80002196:	9b3e                	add	s6,s6,a5
    for(p = proc; p < &proc[NPROC]; p++) {
    80002198:	00235a17          	auipc	s4,0x235
    8000219c:	5e8a0a13          	addi	s4,s4,1512 # 80237780 <tickslock>
    int nproc = 0;
    800021a0:	4c81                	li	s9,0
    800021a2:	a8a1                	j	800021fa <scheduler+0xaa>
        p->state = RUNNING;
    800021a4:	0174ac23          	sw	s7,24(s1)
        c->proc = p;
    800021a8:	009b3c23          	sd	s1,24(s6)
        swtch(&c->context, &p->context);
    800021ac:	06048593          	addi	a1,s1,96
    800021b0:	8562                	mv	a0,s8
    800021b2:	00000097          	auipc	ra,0x0
    800021b6:	63a080e7          	jalr	1594(ra) # 800027ec <swtch>
        c->proc = 0;
    800021ba:	000b3c23          	sd	zero,24(s6)
      release(&p->lock);
    800021be:	8526                	mv	a0,s1
    800021c0:	fffff097          	auipc	ra,0xfffff
    800021c4:	c64080e7          	jalr	-924(ra) # 80000e24 <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    800021c8:	16848493          	addi	s1,s1,360
    800021cc:	01448d63          	beq	s1,s4,800021e6 <scheduler+0x96>
      acquire(&p->lock);
    800021d0:	8526                	mv	a0,s1
    800021d2:	fffff097          	auipc	ra,0xfffff
    800021d6:	b9e080e7          	jalr	-1122(ra) # 80000d70 <acquire>
      if(p->state != UNUSED) {
    800021da:	4c9c                	lw	a5,24(s1)
    800021dc:	d3ed                	beqz	a5,800021be <scheduler+0x6e>
        nproc++;
    800021de:	2985                	addiw	s3,s3,1
      if(p->state == RUNNABLE) {
    800021e0:	fd579fe3          	bne	a5,s5,800021be <scheduler+0x6e>
    800021e4:	b7c1                	j	800021a4 <scheduler+0x54>
    if(nproc <= 2) {   // only init and sh exist
    800021e6:	013aca63          	blt	s5,s3,800021fa <scheduler+0xaa>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800021ea:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    800021ee:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800021f2:	10079073          	csrw	sstatus,a5
      asm volatile("wfi");
    800021f6:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800021fa:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    800021fe:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002202:	10079073          	csrw	sstatus,a5
    int nproc = 0;
    80002206:	89e6                	mv	s3,s9
    for(p = proc; p < &proc[NPROC]; p++) {
    80002208:	00230497          	auipc	s1,0x230
    8000220c:	b7848493          	addi	s1,s1,-1160 # 80231d80 <proc>
        p->state = RUNNING;
    80002210:	4b8d                	li	s7,3
    80002212:	bf7d                	j	800021d0 <scheduler+0x80>

0000000080002214 <sched>:
{
    80002214:	7179                	addi	sp,sp,-48
    80002216:	f406                	sd	ra,40(sp)
    80002218:	f022                	sd	s0,32(sp)
    8000221a:	ec26                	sd	s1,24(sp)
    8000221c:	e84a                	sd	s2,16(sp)
    8000221e:	e44e                	sd	s3,8(sp)
    80002220:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80002222:	00000097          	auipc	ra,0x0
    80002226:	9fe080e7          	jalr	-1538(ra) # 80001c20 <myproc>
    8000222a:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    8000222c:	fffff097          	auipc	ra,0xfffff
    80002230:	aca080e7          	jalr	-1334(ra) # 80000cf6 <holding>
    80002234:	c93d                	beqz	a0,800022aa <sched+0x96>
  asm volatile("mv %0, tp" : "=r" (x) );
    80002236:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80002238:	2781                	sext.w	a5,a5
    8000223a:	079e                	slli	a5,a5,0x7
    8000223c:	0022f717          	auipc	a4,0x22f
    80002240:	72c70713          	addi	a4,a4,1836 # 80231968 <pid_lock>
    80002244:	97ba                	add	a5,a5,a4
    80002246:	0907a703          	lw	a4,144(a5)
    8000224a:	4785                	li	a5,1
    8000224c:	06f71763          	bne	a4,a5,800022ba <sched+0xa6>
  if(p->state == RUNNING)
    80002250:	4c98                	lw	a4,24(s1)
    80002252:	478d                	li	a5,3
    80002254:	06f70b63          	beq	a4,a5,800022ca <sched+0xb6>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002258:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    8000225c:	8b89                	andi	a5,a5,2
  if(intr_get())
    8000225e:	efb5                	bnez	a5,800022da <sched+0xc6>
  asm volatile("mv %0, tp" : "=r" (x) );
    80002260:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80002262:	0022f917          	auipc	s2,0x22f
    80002266:	70690913          	addi	s2,s2,1798 # 80231968 <pid_lock>
    8000226a:	2781                	sext.w	a5,a5
    8000226c:	079e                	slli	a5,a5,0x7
    8000226e:	97ca                	add	a5,a5,s2
    80002270:	0947a983          	lw	s3,148(a5)
    80002274:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80002276:	2781                	sext.w	a5,a5
    80002278:	079e                	slli	a5,a5,0x7
    8000227a:	0022f597          	auipc	a1,0x22f
    8000227e:	70e58593          	addi	a1,a1,1806 # 80231988 <cpus+0x8>
    80002282:	95be                	add	a1,a1,a5
    80002284:	06048513          	addi	a0,s1,96
    80002288:	00000097          	auipc	ra,0x0
    8000228c:	564080e7          	jalr	1380(ra) # 800027ec <swtch>
    80002290:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80002292:	2781                	sext.w	a5,a5
    80002294:	079e                	slli	a5,a5,0x7
    80002296:	97ca                	add	a5,a5,s2
    80002298:	0937aa23          	sw	s3,148(a5)
}
    8000229c:	70a2                	ld	ra,40(sp)
    8000229e:	7402                	ld	s0,32(sp)
    800022a0:	64e2                	ld	s1,24(sp)
    800022a2:	6942                	ld	s2,16(sp)
    800022a4:	69a2                	ld	s3,8(sp)
    800022a6:	6145                	addi	sp,sp,48
    800022a8:	8082                	ret
    panic("sched p->lock");
    800022aa:	00006517          	auipc	a0,0x6
    800022ae:	f8e50513          	addi	a0,a0,-114 # 80008238 <digits+0x1f8>
    800022b2:	ffffe097          	auipc	ra,0xffffe
    800022b6:	296080e7          	jalr	662(ra) # 80000548 <panic>
    panic("sched locks");
    800022ba:	00006517          	auipc	a0,0x6
    800022be:	f8e50513          	addi	a0,a0,-114 # 80008248 <digits+0x208>
    800022c2:	ffffe097          	auipc	ra,0xffffe
    800022c6:	286080e7          	jalr	646(ra) # 80000548 <panic>
    panic("sched running");
    800022ca:	00006517          	auipc	a0,0x6
    800022ce:	f8e50513          	addi	a0,a0,-114 # 80008258 <digits+0x218>
    800022d2:	ffffe097          	auipc	ra,0xffffe
    800022d6:	276080e7          	jalr	630(ra) # 80000548 <panic>
    panic("sched interruptible");
    800022da:	00006517          	auipc	a0,0x6
    800022de:	f8e50513          	addi	a0,a0,-114 # 80008268 <digits+0x228>
    800022e2:	ffffe097          	auipc	ra,0xffffe
    800022e6:	266080e7          	jalr	614(ra) # 80000548 <panic>

00000000800022ea <exit>:
{
    800022ea:	7179                	addi	sp,sp,-48
    800022ec:	f406                	sd	ra,40(sp)
    800022ee:	f022                	sd	s0,32(sp)
    800022f0:	ec26                	sd	s1,24(sp)
    800022f2:	e84a                	sd	s2,16(sp)
    800022f4:	e44e                	sd	s3,8(sp)
    800022f6:	e052                	sd	s4,0(sp)
    800022f8:	1800                	addi	s0,sp,48
    800022fa:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    800022fc:	00000097          	auipc	ra,0x0
    80002300:	924080e7          	jalr	-1756(ra) # 80001c20 <myproc>
    80002304:	89aa                	mv	s3,a0
  if(p == initproc)
    80002306:	00007797          	auipc	a5,0x7
    8000230a:	d127b783          	ld	a5,-750(a5) # 80009018 <initproc>
    8000230e:	0d050493          	addi	s1,a0,208
    80002312:	15050913          	addi	s2,a0,336
    80002316:	02a79363          	bne	a5,a0,8000233c <exit+0x52>
    panic("init exiting");
    8000231a:	00006517          	auipc	a0,0x6
    8000231e:	f6650513          	addi	a0,a0,-154 # 80008280 <digits+0x240>
    80002322:	ffffe097          	auipc	ra,0xffffe
    80002326:	226080e7          	jalr	550(ra) # 80000548 <panic>
      fileclose(f);
    8000232a:	00002097          	auipc	ra,0x2
    8000232e:	428080e7          	jalr	1064(ra) # 80004752 <fileclose>
      p->ofile[fd] = 0;
    80002332:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    80002336:	04a1                	addi	s1,s1,8
    80002338:	01248563          	beq	s1,s2,80002342 <exit+0x58>
    if(p->ofile[fd]){
    8000233c:	6088                	ld	a0,0(s1)
    8000233e:	f575                	bnez	a0,8000232a <exit+0x40>
    80002340:	bfdd                	j	80002336 <exit+0x4c>
  begin_op();
    80002342:	00002097          	auipc	ra,0x2
    80002346:	f3e080e7          	jalr	-194(ra) # 80004280 <begin_op>
  iput(p->cwd);
    8000234a:	1509b503          	ld	a0,336(s3)
    8000234e:	00001097          	auipc	ra,0x1
    80002352:	72c080e7          	jalr	1836(ra) # 80003a7a <iput>
  end_op();
    80002356:	00002097          	auipc	ra,0x2
    8000235a:	faa080e7          	jalr	-86(ra) # 80004300 <end_op>
  p->cwd = 0;
    8000235e:	1409b823          	sd	zero,336(s3)
  acquire(&initproc->lock);
    80002362:	00007497          	auipc	s1,0x7
    80002366:	cb648493          	addi	s1,s1,-842 # 80009018 <initproc>
    8000236a:	6088                	ld	a0,0(s1)
    8000236c:	fffff097          	auipc	ra,0xfffff
    80002370:	a04080e7          	jalr	-1532(ra) # 80000d70 <acquire>
  wakeup1(initproc);
    80002374:	6088                	ld	a0,0(s1)
    80002376:	fffff097          	auipc	ra,0xfffff
    8000237a:	76a080e7          	jalr	1898(ra) # 80001ae0 <wakeup1>
  release(&initproc->lock);
    8000237e:	6088                	ld	a0,0(s1)
    80002380:	fffff097          	auipc	ra,0xfffff
    80002384:	aa4080e7          	jalr	-1372(ra) # 80000e24 <release>
  acquire(&p->lock);
    80002388:	854e                	mv	a0,s3
    8000238a:	fffff097          	auipc	ra,0xfffff
    8000238e:	9e6080e7          	jalr	-1562(ra) # 80000d70 <acquire>
  struct proc *original_parent = p->parent;
    80002392:	0209b483          	ld	s1,32(s3)
  release(&p->lock);
    80002396:	854e                	mv	a0,s3
    80002398:	fffff097          	auipc	ra,0xfffff
    8000239c:	a8c080e7          	jalr	-1396(ra) # 80000e24 <release>
  acquire(&original_parent->lock);
    800023a0:	8526                	mv	a0,s1
    800023a2:	fffff097          	auipc	ra,0xfffff
    800023a6:	9ce080e7          	jalr	-1586(ra) # 80000d70 <acquire>
  acquire(&p->lock);
    800023aa:	854e                	mv	a0,s3
    800023ac:	fffff097          	auipc	ra,0xfffff
    800023b0:	9c4080e7          	jalr	-1596(ra) # 80000d70 <acquire>
  reparent(p);
    800023b4:	854e                	mv	a0,s3
    800023b6:	00000097          	auipc	ra,0x0
    800023ba:	d34080e7          	jalr	-716(ra) # 800020ea <reparent>
  wakeup1(original_parent);
    800023be:	8526                	mv	a0,s1
    800023c0:	fffff097          	auipc	ra,0xfffff
    800023c4:	720080e7          	jalr	1824(ra) # 80001ae0 <wakeup1>
  p->xstate = status;
    800023c8:	0349aa23          	sw	s4,52(s3)
  p->state = ZOMBIE;
    800023cc:	4791                	li	a5,4
    800023ce:	00f9ac23          	sw	a5,24(s3)
  release(&original_parent->lock);
    800023d2:	8526                	mv	a0,s1
    800023d4:	fffff097          	auipc	ra,0xfffff
    800023d8:	a50080e7          	jalr	-1456(ra) # 80000e24 <release>
  sched();
    800023dc:	00000097          	auipc	ra,0x0
    800023e0:	e38080e7          	jalr	-456(ra) # 80002214 <sched>
  panic("zombie exit");
    800023e4:	00006517          	auipc	a0,0x6
    800023e8:	eac50513          	addi	a0,a0,-340 # 80008290 <digits+0x250>
    800023ec:	ffffe097          	auipc	ra,0xffffe
    800023f0:	15c080e7          	jalr	348(ra) # 80000548 <panic>

00000000800023f4 <yield>:
{
    800023f4:	1101                	addi	sp,sp,-32
    800023f6:	ec06                	sd	ra,24(sp)
    800023f8:	e822                	sd	s0,16(sp)
    800023fa:	e426                	sd	s1,8(sp)
    800023fc:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800023fe:	00000097          	auipc	ra,0x0
    80002402:	822080e7          	jalr	-2014(ra) # 80001c20 <myproc>
    80002406:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002408:	fffff097          	auipc	ra,0xfffff
    8000240c:	968080e7          	jalr	-1688(ra) # 80000d70 <acquire>
  p->state = RUNNABLE;
    80002410:	4789                	li	a5,2
    80002412:	cc9c                	sw	a5,24(s1)
  sched();
    80002414:	00000097          	auipc	ra,0x0
    80002418:	e00080e7          	jalr	-512(ra) # 80002214 <sched>
  release(&p->lock);
    8000241c:	8526                	mv	a0,s1
    8000241e:	fffff097          	auipc	ra,0xfffff
    80002422:	a06080e7          	jalr	-1530(ra) # 80000e24 <release>
}
    80002426:	60e2                	ld	ra,24(sp)
    80002428:	6442                	ld	s0,16(sp)
    8000242a:	64a2                	ld	s1,8(sp)
    8000242c:	6105                	addi	sp,sp,32
    8000242e:	8082                	ret

0000000080002430 <sleep>:
{
    80002430:	7179                	addi	sp,sp,-48
    80002432:	f406                	sd	ra,40(sp)
    80002434:	f022                	sd	s0,32(sp)
    80002436:	ec26                	sd	s1,24(sp)
    80002438:	e84a                	sd	s2,16(sp)
    8000243a:	e44e                	sd	s3,8(sp)
    8000243c:	1800                	addi	s0,sp,48
    8000243e:	89aa                	mv	s3,a0
    80002440:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002442:	fffff097          	auipc	ra,0xfffff
    80002446:	7de080e7          	jalr	2014(ra) # 80001c20 <myproc>
    8000244a:	84aa                	mv	s1,a0
  if(lk != &p->lock){  //DOC: sleeplock0
    8000244c:	05250663          	beq	a0,s2,80002498 <sleep+0x68>
    acquire(&p->lock);  //DOC: sleeplock1
    80002450:	fffff097          	auipc	ra,0xfffff
    80002454:	920080e7          	jalr	-1760(ra) # 80000d70 <acquire>
    release(lk);
    80002458:	854a                	mv	a0,s2
    8000245a:	fffff097          	auipc	ra,0xfffff
    8000245e:	9ca080e7          	jalr	-1590(ra) # 80000e24 <release>
  p->chan = chan;
    80002462:	0334b423          	sd	s3,40(s1)
  p->state = SLEEPING;
    80002466:	4785                	li	a5,1
    80002468:	cc9c                	sw	a5,24(s1)
  sched();
    8000246a:	00000097          	auipc	ra,0x0
    8000246e:	daa080e7          	jalr	-598(ra) # 80002214 <sched>
  p->chan = 0;
    80002472:	0204b423          	sd	zero,40(s1)
    release(&p->lock);
    80002476:	8526                	mv	a0,s1
    80002478:	fffff097          	auipc	ra,0xfffff
    8000247c:	9ac080e7          	jalr	-1620(ra) # 80000e24 <release>
    acquire(lk);
    80002480:	854a                	mv	a0,s2
    80002482:	fffff097          	auipc	ra,0xfffff
    80002486:	8ee080e7          	jalr	-1810(ra) # 80000d70 <acquire>
}
    8000248a:	70a2                	ld	ra,40(sp)
    8000248c:	7402                	ld	s0,32(sp)
    8000248e:	64e2                	ld	s1,24(sp)
    80002490:	6942                	ld	s2,16(sp)
    80002492:	69a2                	ld	s3,8(sp)
    80002494:	6145                	addi	sp,sp,48
    80002496:	8082                	ret
  p->chan = chan;
    80002498:	03353423          	sd	s3,40(a0)
  p->state = SLEEPING;
    8000249c:	4785                	li	a5,1
    8000249e:	cd1c                	sw	a5,24(a0)
  sched();
    800024a0:	00000097          	auipc	ra,0x0
    800024a4:	d74080e7          	jalr	-652(ra) # 80002214 <sched>
  p->chan = 0;
    800024a8:	0204b423          	sd	zero,40(s1)
  if(lk != &p->lock){
    800024ac:	bff9                	j	8000248a <sleep+0x5a>

00000000800024ae <wait>:
{
    800024ae:	715d                	addi	sp,sp,-80
    800024b0:	e486                	sd	ra,72(sp)
    800024b2:	e0a2                	sd	s0,64(sp)
    800024b4:	fc26                	sd	s1,56(sp)
    800024b6:	f84a                	sd	s2,48(sp)
    800024b8:	f44e                	sd	s3,40(sp)
    800024ba:	f052                	sd	s4,32(sp)
    800024bc:	ec56                	sd	s5,24(sp)
    800024be:	e85a                	sd	s6,16(sp)
    800024c0:	e45e                	sd	s7,8(sp)
    800024c2:	e062                	sd	s8,0(sp)
    800024c4:	0880                	addi	s0,sp,80
    800024c6:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    800024c8:	fffff097          	auipc	ra,0xfffff
    800024cc:	758080e7          	jalr	1880(ra) # 80001c20 <myproc>
    800024d0:	892a                	mv	s2,a0
  acquire(&p->lock);
    800024d2:	8c2a                	mv	s8,a0
    800024d4:	fffff097          	auipc	ra,0xfffff
    800024d8:	89c080e7          	jalr	-1892(ra) # 80000d70 <acquire>
    havekids = 0;
    800024dc:	4b81                	li	s7,0
        if(np->state == ZOMBIE){
    800024de:	4a11                	li	s4,4
    for(np = proc; np < &proc[NPROC]; np++){
    800024e0:	00235997          	auipc	s3,0x235
    800024e4:	2a098993          	addi	s3,s3,672 # 80237780 <tickslock>
        havekids = 1;
    800024e8:	4a85                	li	s5,1
    havekids = 0;
    800024ea:	875e                	mv	a4,s7
    for(np = proc; np < &proc[NPROC]; np++){
    800024ec:	00230497          	auipc	s1,0x230
    800024f0:	89448493          	addi	s1,s1,-1900 # 80231d80 <proc>
    800024f4:	a08d                	j	80002556 <wait+0xa8>
          pid = np->pid;
    800024f6:	0384a983          	lw	s3,56(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&np->xstate,
    800024fa:	000b0e63          	beqz	s6,80002516 <wait+0x68>
    800024fe:	4691                	li	a3,4
    80002500:	03448613          	addi	a2,s1,52
    80002504:	85da                	mv	a1,s6
    80002506:	05093503          	ld	a0,80(s2)
    8000250a:	fffff097          	auipc	ra,0xfffff
    8000250e:	502080e7          	jalr	1282(ra) # 80001a0c <copyout>
    80002512:	02054263          	bltz	a0,80002536 <wait+0x88>
          freeproc(np);
    80002516:	8526                	mv	a0,s1
    80002518:	00000097          	auipc	ra,0x0
    8000251c:	8ba080e7          	jalr	-1862(ra) # 80001dd2 <freeproc>
          release(&np->lock);
    80002520:	8526                	mv	a0,s1
    80002522:	fffff097          	auipc	ra,0xfffff
    80002526:	902080e7          	jalr	-1790(ra) # 80000e24 <release>
          release(&p->lock);
    8000252a:	854a                	mv	a0,s2
    8000252c:	fffff097          	auipc	ra,0xfffff
    80002530:	8f8080e7          	jalr	-1800(ra) # 80000e24 <release>
          return pid;
    80002534:	a8a9                	j	8000258e <wait+0xe0>
            release(&np->lock);
    80002536:	8526                	mv	a0,s1
    80002538:	fffff097          	auipc	ra,0xfffff
    8000253c:	8ec080e7          	jalr	-1812(ra) # 80000e24 <release>
            release(&p->lock);
    80002540:	854a                	mv	a0,s2
    80002542:	fffff097          	auipc	ra,0xfffff
    80002546:	8e2080e7          	jalr	-1822(ra) # 80000e24 <release>
            return -1;
    8000254a:	59fd                	li	s3,-1
    8000254c:	a089                	j	8000258e <wait+0xe0>
    for(np = proc; np < &proc[NPROC]; np++){
    8000254e:	16848493          	addi	s1,s1,360
    80002552:	03348463          	beq	s1,s3,8000257a <wait+0xcc>
      if(np->parent == p){
    80002556:	709c                	ld	a5,32(s1)
    80002558:	ff279be3          	bne	a5,s2,8000254e <wait+0xa0>
        acquire(&np->lock);
    8000255c:	8526                	mv	a0,s1
    8000255e:	fffff097          	auipc	ra,0xfffff
    80002562:	812080e7          	jalr	-2030(ra) # 80000d70 <acquire>
        if(np->state == ZOMBIE){
    80002566:	4c9c                	lw	a5,24(s1)
    80002568:	f94787e3          	beq	a5,s4,800024f6 <wait+0x48>
        release(&np->lock);
    8000256c:	8526                	mv	a0,s1
    8000256e:	fffff097          	auipc	ra,0xfffff
    80002572:	8b6080e7          	jalr	-1866(ra) # 80000e24 <release>
        havekids = 1;
    80002576:	8756                	mv	a4,s5
    80002578:	bfd9                	j	8000254e <wait+0xa0>
    if(!havekids || p->killed){
    8000257a:	c701                	beqz	a4,80002582 <wait+0xd4>
    8000257c:	03092783          	lw	a5,48(s2)
    80002580:	c785                	beqz	a5,800025a8 <wait+0xfa>
      release(&p->lock);
    80002582:	854a                	mv	a0,s2
    80002584:	fffff097          	auipc	ra,0xfffff
    80002588:	8a0080e7          	jalr	-1888(ra) # 80000e24 <release>
      return -1;
    8000258c:	59fd                	li	s3,-1
}
    8000258e:	854e                	mv	a0,s3
    80002590:	60a6                	ld	ra,72(sp)
    80002592:	6406                	ld	s0,64(sp)
    80002594:	74e2                	ld	s1,56(sp)
    80002596:	7942                	ld	s2,48(sp)
    80002598:	79a2                	ld	s3,40(sp)
    8000259a:	7a02                	ld	s4,32(sp)
    8000259c:	6ae2                	ld	s5,24(sp)
    8000259e:	6b42                	ld	s6,16(sp)
    800025a0:	6ba2                	ld	s7,8(sp)
    800025a2:	6c02                	ld	s8,0(sp)
    800025a4:	6161                	addi	sp,sp,80
    800025a6:	8082                	ret
    sleep(p, &p->lock);  //DOC: wait-sleep
    800025a8:	85e2                	mv	a1,s8
    800025aa:	854a                	mv	a0,s2
    800025ac:	00000097          	auipc	ra,0x0
    800025b0:	e84080e7          	jalr	-380(ra) # 80002430 <sleep>
    havekids = 0;
    800025b4:	bf1d                	j	800024ea <wait+0x3c>

00000000800025b6 <wakeup>:
{
    800025b6:	7139                	addi	sp,sp,-64
    800025b8:	fc06                	sd	ra,56(sp)
    800025ba:	f822                	sd	s0,48(sp)
    800025bc:	f426                	sd	s1,40(sp)
    800025be:	f04a                	sd	s2,32(sp)
    800025c0:	ec4e                	sd	s3,24(sp)
    800025c2:	e852                	sd	s4,16(sp)
    800025c4:	e456                	sd	s5,8(sp)
    800025c6:	0080                	addi	s0,sp,64
    800025c8:	8a2a                	mv	s4,a0
  for(p = proc; p < &proc[NPROC]; p++) {
    800025ca:	0022f497          	auipc	s1,0x22f
    800025ce:	7b648493          	addi	s1,s1,1974 # 80231d80 <proc>
    if(p->state == SLEEPING && p->chan == chan) {
    800025d2:	4985                	li	s3,1
      p->state = RUNNABLE;
    800025d4:	4a89                	li	s5,2
  for(p = proc; p < &proc[NPROC]; p++) {
    800025d6:	00235917          	auipc	s2,0x235
    800025da:	1aa90913          	addi	s2,s2,426 # 80237780 <tickslock>
    800025de:	a821                	j	800025f6 <wakeup+0x40>
      p->state = RUNNABLE;
    800025e0:	0154ac23          	sw	s5,24(s1)
    release(&p->lock);
    800025e4:	8526                	mv	a0,s1
    800025e6:	fffff097          	auipc	ra,0xfffff
    800025ea:	83e080e7          	jalr	-1986(ra) # 80000e24 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    800025ee:	16848493          	addi	s1,s1,360
    800025f2:	01248e63          	beq	s1,s2,8000260e <wakeup+0x58>
    acquire(&p->lock);
    800025f6:	8526                	mv	a0,s1
    800025f8:	ffffe097          	auipc	ra,0xffffe
    800025fc:	778080e7          	jalr	1912(ra) # 80000d70 <acquire>
    if(p->state == SLEEPING && p->chan == chan) {
    80002600:	4c9c                	lw	a5,24(s1)
    80002602:	ff3791e3          	bne	a5,s3,800025e4 <wakeup+0x2e>
    80002606:	749c                	ld	a5,40(s1)
    80002608:	fd479ee3          	bne	a5,s4,800025e4 <wakeup+0x2e>
    8000260c:	bfd1                	j	800025e0 <wakeup+0x2a>
}
    8000260e:	70e2                	ld	ra,56(sp)
    80002610:	7442                	ld	s0,48(sp)
    80002612:	74a2                	ld	s1,40(sp)
    80002614:	7902                	ld	s2,32(sp)
    80002616:	69e2                	ld	s3,24(sp)
    80002618:	6a42                	ld	s4,16(sp)
    8000261a:	6aa2                	ld	s5,8(sp)
    8000261c:	6121                	addi	sp,sp,64
    8000261e:	8082                	ret

0000000080002620 <kill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kill(int pid)
{
    80002620:	7179                	addi	sp,sp,-48
    80002622:	f406                	sd	ra,40(sp)
    80002624:	f022                	sd	s0,32(sp)
    80002626:	ec26                	sd	s1,24(sp)
    80002628:	e84a                	sd	s2,16(sp)
    8000262a:	e44e                	sd	s3,8(sp)
    8000262c:	1800                	addi	s0,sp,48
    8000262e:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    80002630:	0022f497          	auipc	s1,0x22f
    80002634:	75048493          	addi	s1,s1,1872 # 80231d80 <proc>
    80002638:	00235997          	auipc	s3,0x235
    8000263c:	14898993          	addi	s3,s3,328 # 80237780 <tickslock>
    acquire(&p->lock);
    80002640:	8526                	mv	a0,s1
    80002642:	ffffe097          	auipc	ra,0xffffe
    80002646:	72e080e7          	jalr	1838(ra) # 80000d70 <acquire>
    if(p->pid == pid){
    8000264a:	5c9c                	lw	a5,56(s1)
    8000264c:	01278d63          	beq	a5,s2,80002666 <kill+0x46>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002650:	8526                	mv	a0,s1
    80002652:	ffffe097          	auipc	ra,0xffffe
    80002656:	7d2080e7          	jalr	2002(ra) # 80000e24 <release>
  for(p = proc; p < &proc[NPROC]; p++){
    8000265a:	16848493          	addi	s1,s1,360
    8000265e:	ff3491e3          	bne	s1,s3,80002640 <kill+0x20>
  }
  return -1;
    80002662:	557d                	li	a0,-1
    80002664:	a829                	j	8000267e <kill+0x5e>
      p->killed = 1;
    80002666:	4785                	li	a5,1
    80002668:	d89c                	sw	a5,48(s1)
      if(p->state == SLEEPING){
    8000266a:	4c98                	lw	a4,24(s1)
    8000266c:	4785                	li	a5,1
    8000266e:	00f70f63          	beq	a4,a5,8000268c <kill+0x6c>
      release(&p->lock);
    80002672:	8526                	mv	a0,s1
    80002674:	ffffe097          	auipc	ra,0xffffe
    80002678:	7b0080e7          	jalr	1968(ra) # 80000e24 <release>
      return 0;
    8000267c:	4501                	li	a0,0
}
    8000267e:	70a2                	ld	ra,40(sp)
    80002680:	7402                	ld	s0,32(sp)
    80002682:	64e2                	ld	s1,24(sp)
    80002684:	6942                	ld	s2,16(sp)
    80002686:	69a2                	ld	s3,8(sp)
    80002688:	6145                	addi	sp,sp,48
    8000268a:	8082                	ret
        p->state = RUNNABLE;
    8000268c:	4789                	li	a5,2
    8000268e:	cc9c                	sw	a5,24(s1)
    80002690:	b7cd                	j	80002672 <kill+0x52>

0000000080002692 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002692:	7179                	addi	sp,sp,-48
    80002694:	f406                	sd	ra,40(sp)
    80002696:	f022                	sd	s0,32(sp)
    80002698:	ec26                	sd	s1,24(sp)
    8000269a:	e84a                	sd	s2,16(sp)
    8000269c:	e44e                	sd	s3,8(sp)
    8000269e:	e052                	sd	s4,0(sp)
    800026a0:	1800                	addi	s0,sp,48
    800026a2:	84aa                	mv	s1,a0
    800026a4:	892e                	mv	s2,a1
    800026a6:	89b2                	mv	s3,a2
    800026a8:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800026aa:	fffff097          	auipc	ra,0xfffff
    800026ae:	576080e7          	jalr	1398(ra) # 80001c20 <myproc>
  if(user_dst){
    800026b2:	c08d                	beqz	s1,800026d4 <either_copyout+0x42>
    return copyout(p->pagetable, dst, src, len);
    800026b4:	86d2                	mv	a3,s4
    800026b6:	864e                	mv	a2,s3
    800026b8:	85ca                	mv	a1,s2
    800026ba:	6928                	ld	a0,80(a0)
    800026bc:	fffff097          	auipc	ra,0xfffff
    800026c0:	350080e7          	jalr	848(ra) # 80001a0c <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    800026c4:	70a2                	ld	ra,40(sp)
    800026c6:	7402                	ld	s0,32(sp)
    800026c8:	64e2                	ld	s1,24(sp)
    800026ca:	6942                	ld	s2,16(sp)
    800026cc:	69a2                	ld	s3,8(sp)
    800026ce:	6a02                	ld	s4,0(sp)
    800026d0:	6145                	addi	sp,sp,48
    800026d2:	8082                	ret
    memmove((char *)dst, src, len);
    800026d4:	000a061b          	sext.w	a2,s4
    800026d8:	85ce                	mv	a1,s3
    800026da:	854a                	mv	a0,s2
    800026dc:	ffffe097          	auipc	ra,0xffffe
    800026e0:	7f0080e7          	jalr	2032(ra) # 80000ecc <memmove>
    return 0;
    800026e4:	8526                	mv	a0,s1
    800026e6:	bff9                	j	800026c4 <either_copyout+0x32>

00000000800026e8 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800026e8:	7179                	addi	sp,sp,-48
    800026ea:	f406                	sd	ra,40(sp)
    800026ec:	f022                	sd	s0,32(sp)
    800026ee:	ec26                	sd	s1,24(sp)
    800026f0:	e84a                	sd	s2,16(sp)
    800026f2:	e44e                	sd	s3,8(sp)
    800026f4:	e052                	sd	s4,0(sp)
    800026f6:	1800                	addi	s0,sp,48
    800026f8:	892a                	mv	s2,a0
    800026fa:	84ae                	mv	s1,a1
    800026fc:	89b2                	mv	s3,a2
    800026fe:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80002700:	fffff097          	auipc	ra,0xfffff
    80002704:	520080e7          	jalr	1312(ra) # 80001c20 <myproc>
  if(user_src){
    80002708:	c08d                	beqz	s1,8000272a <either_copyin+0x42>
    return copyin(p->pagetable, dst, src, len);
    8000270a:	86d2                	mv	a3,s4
    8000270c:	864e                	mv	a2,s3
    8000270e:	85ca                	mv	a1,s2
    80002710:	6928                	ld	a0,80(a0)
    80002712:	fffff097          	auipc	ra,0xfffff
    80002716:	118080e7          	jalr	280(ra) # 8000182a <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    8000271a:	70a2                	ld	ra,40(sp)
    8000271c:	7402                	ld	s0,32(sp)
    8000271e:	64e2                	ld	s1,24(sp)
    80002720:	6942                	ld	s2,16(sp)
    80002722:	69a2                	ld	s3,8(sp)
    80002724:	6a02                	ld	s4,0(sp)
    80002726:	6145                	addi	sp,sp,48
    80002728:	8082                	ret
    memmove(dst, (char*)src, len);
    8000272a:	000a061b          	sext.w	a2,s4
    8000272e:	85ce                	mv	a1,s3
    80002730:	854a                	mv	a0,s2
    80002732:	ffffe097          	auipc	ra,0xffffe
    80002736:	79a080e7          	jalr	1946(ra) # 80000ecc <memmove>
    return 0;
    8000273a:	8526                	mv	a0,s1
    8000273c:	bff9                	j	8000271a <either_copyin+0x32>

000000008000273e <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    8000273e:	715d                	addi	sp,sp,-80
    80002740:	e486                	sd	ra,72(sp)
    80002742:	e0a2                	sd	s0,64(sp)
    80002744:	fc26                	sd	s1,56(sp)
    80002746:	f84a                	sd	s2,48(sp)
    80002748:	f44e                	sd	s3,40(sp)
    8000274a:	f052                	sd	s4,32(sp)
    8000274c:	ec56                	sd	s5,24(sp)
    8000274e:	e85a                	sd	s6,16(sp)
    80002750:	e45e                	sd	s7,8(sp)
    80002752:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    80002754:	00006517          	auipc	a0,0x6
    80002758:	97c50513          	addi	a0,a0,-1668 # 800080d0 <digits+0x90>
    8000275c:	ffffe097          	auipc	ra,0xffffe
    80002760:	e36080e7          	jalr	-458(ra) # 80000592 <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002764:	0022f497          	auipc	s1,0x22f
    80002768:	77448493          	addi	s1,s1,1908 # 80231ed8 <proc+0x158>
    8000276c:	00235917          	auipc	s2,0x235
    80002770:	16c90913          	addi	s2,s2,364 # 802378d8 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002774:	4b11                	li	s6,4
      state = states[p->state];
    else
      state = "???";
    80002776:	00006997          	auipc	s3,0x6
    8000277a:	b2a98993          	addi	s3,s3,-1238 # 800082a0 <digits+0x260>
    printf("%d %s %s", p->pid, state, p->name);
    8000277e:	00006a97          	auipc	s5,0x6
    80002782:	b2aa8a93          	addi	s5,s5,-1238 # 800082a8 <digits+0x268>
    printf("\n");
    80002786:	00006a17          	auipc	s4,0x6
    8000278a:	94aa0a13          	addi	s4,s4,-1718 # 800080d0 <digits+0x90>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000278e:	00006b97          	auipc	s7,0x6
    80002792:	b52b8b93          	addi	s7,s7,-1198 # 800082e0 <states.1713>
    80002796:	a00d                	j	800027b8 <procdump+0x7a>
    printf("%d %s %s", p->pid, state, p->name);
    80002798:	ee06a583          	lw	a1,-288(a3)
    8000279c:	8556                	mv	a0,s5
    8000279e:	ffffe097          	auipc	ra,0xffffe
    800027a2:	df4080e7          	jalr	-524(ra) # 80000592 <printf>
    printf("\n");
    800027a6:	8552                	mv	a0,s4
    800027a8:	ffffe097          	auipc	ra,0xffffe
    800027ac:	dea080e7          	jalr	-534(ra) # 80000592 <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    800027b0:	16848493          	addi	s1,s1,360
    800027b4:	03248163          	beq	s1,s2,800027d6 <procdump+0x98>
    if(p->state == UNUSED)
    800027b8:	86a6                	mv	a3,s1
    800027ba:	ec04a783          	lw	a5,-320(s1)
    800027be:	dbed                	beqz	a5,800027b0 <procdump+0x72>
      state = "???";
    800027c0:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800027c2:	fcfb6be3          	bltu	s6,a5,80002798 <procdump+0x5a>
    800027c6:	1782                	slli	a5,a5,0x20
    800027c8:	9381                	srli	a5,a5,0x20
    800027ca:	078e                	slli	a5,a5,0x3
    800027cc:	97de                	add	a5,a5,s7
    800027ce:	6390                	ld	a2,0(a5)
    800027d0:	f661                	bnez	a2,80002798 <procdump+0x5a>
      state = "???";
    800027d2:	864e                	mv	a2,s3
    800027d4:	b7d1                	j	80002798 <procdump+0x5a>
  }
}
    800027d6:	60a6                	ld	ra,72(sp)
    800027d8:	6406                	ld	s0,64(sp)
    800027da:	74e2                	ld	s1,56(sp)
    800027dc:	7942                	ld	s2,48(sp)
    800027de:	79a2                	ld	s3,40(sp)
    800027e0:	7a02                	ld	s4,32(sp)
    800027e2:	6ae2                	ld	s5,24(sp)
    800027e4:	6b42                	ld	s6,16(sp)
    800027e6:	6ba2                	ld	s7,8(sp)
    800027e8:	6161                	addi	sp,sp,80
    800027ea:	8082                	ret

00000000800027ec <swtch>:
    800027ec:	00153023          	sd	ra,0(a0)
    800027f0:	00253423          	sd	sp,8(a0)
    800027f4:	e900                	sd	s0,16(a0)
    800027f6:	ed04                	sd	s1,24(a0)
    800027f8:	03253023          	sd	s2,32(a0)
    800027fc:	03353423          	sd	s3,40(a0)
    80002800:	03453823          	sd	s4,48(a0)
    80002804:	03553c23          	sd	s5,56(a0)
    80002808:	05653023          	sd	s6,64(a0)
    8000280c:	05753423          	sd	s7,72(a0)
    80002810:	05853823          	sd	s8,80(a0)
    80002814:	05953c23          	sd	s9,88(a0)
    80002818:	07a53023          	sd	s10,96(a0)
    8000281c:	07b53423          	sd	s11,104(a0)
    80002820:	0005b083          	ld	ra,0(a1)
    80002824:	0085b103          	ld	sp,8(a1)
    80002828:	6980                	ld	s0,16(a1)
    8000282a:	6d84                	ld	s1,24(a1)
    8000282c:	0205b903          	ld	s2,32(a1)
    80002830:	0285b983          	ld	s3,40(a1)
    80002834:	0305ba03          	ld	s4,48(a1)
    80002838:	0385ba83          	ld	s5,56(a1)
    8000283c:	0405bb03          	ld	s6,64(a1)
    80002840:	0485bb83          	ld	s7,72(a1)
    80002844:	0505bc03          	ld	s8,80(a1)
    80002848:	0585bc83          	ld	s9,88(a1)
    8000284c:	0605bd03          	ld	s10,96(a1)
    80002850:	0685bd83          	ld	s11,104(a1)
    80002854:	8082                	ret

0000000080002856 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80002856:	1141                	addi	sp,sp,-16
    80002858:	e406                	sd	ra,8(sp)
    8000285a:	e022                	sd	s0,0(sp)
    8000285c:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    8000285e:	00006597          	auipc	a1,0x6
    80002862:	aaa58593          	addi	a1,a1,-1366 # 80008308 <states.1713+0x28>
    80002866:	00235517          	auipc	a0,0x235
    8000286a:	f1a50513          	addi	a0,a0,-230 # 80237780 <tickslock>
    8000286e:	ffffe097          	auipc	ra,0xffffe
    80002872:	472080e7          	jalr	1138(ra) # 80000ce0 <initlock>
}
    80002876:	60a2                	ld	ra,8(sp)
    80002878:	6402                	ld	s0,0(sp)
    8000287a:	0141                	addi	sp,sp,16
    8000287c:	8082                	ret

000000008000287e <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    8000287e:	1141                	addi	sp,sp,-16
    80002880:	e422                	sd	s0,8(sp)
    80002882:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002884:	00003797          	auipc	a5,0x3
    80002888:	53c78793          	addi	a5,a5,1340 # 80005dc0 <kernelvec>
    8000288c:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002890:	6422                	ld	s0,8(sp)
    80002892:	0141                	addi	sp,sp,16
    80002894:	8082                	ret

0000000080002896 <usertrapret>:
//
// return to user space
//
void
usertrapret(void)
{
    80002896:	1141                	addi	sp,sp,-16
    80002898:	e406                	sd	ra,8(sp)
    8000289a:	e022                	sd	s0,0(sp)
    8000289c:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    8000289e:	fffff097          	auipc	ra,0xfffff
    800028a2:	382080e7          	jalr	898(ra) # 80001c20 <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800028a6:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    800028aa:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800028ac:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(), so turn off interrupts until
  // we're back in user space, where usertrap() is correct.
  intr_off();

  // send syscalls, interrupts, and exceptions to trampoline.S
  w_stvec(TRAMPOLINE + (uservec - trampoline));
    800028b0:	00004617          	auipc	a2,0x4
    800028b4:	75060613          	addi	a2,a2,1872 # 80007000 <_trampoline>
    800028b8:	00004697          	auipc	a3,0x4
    800028bc:	74868693          	addi	a3,a3,1864 # 80007000 <_trampoline>
    800028c0:	8e91                	sub	a3,a3,a2
    800028c2:	040007b7          	lui	a5,0x4000
    800028c6:	17fd                	addi	a5,a5,-1
    800028c8:	07b2                	slli	a5,a5,0xc
    800028ca:	96be                	add	a3,a3,a5
  asm volatile("csrw stvec, %0" : : "r" (x));
    800028cc:	10569073          	csrw	stvec,a3

  // set up trapframe values that uservec will need when
  // the process next re-enters the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    800028d0:	6d38                	ld	a4,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    800028d2:	180026f3          	csrr	a3,satp
    800028d6:	e314                	sd	a3,0(a4)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    800028d8:	6d38                	ld	a4,88(a0)
    800028da:	6134                	ld	a3,64(a0)
    800028dc:	6585                	lui	a1,0x1
    800028de:	96ae                	add	a3,a3,a1
    800028e0:	e714                	sd	a3,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    800028e2:	6d38                	ld	a4,88(a0)
    800028e4:	00000697          	auipc	a3,0x0
    800028e8:	13868693          	addi	a3,a3,312 # 80002a1c <usertrap>
    800028ec:	eb14                	sd	a3,16(a4)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    800028ee:	6d38                	ld	a4,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    800028f0:	8692                	mv	a3,tp
    800028f2:	f314                	sd	a3,32(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800028f4:	100026f3          	csrr	a3,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    800028f8:	eff6f693          	andi	a3,a3,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    800028fc:	0206e693          	ori	a3,a3,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002900:	10069073          	csrw	sstatus,a3
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002904:	6d38                	ld	a4,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002906:	6f18                	ld	a4,24(a4)
    80002908:	14171073          	csrw	sepc,a4

  // tell trampoline.S the user page table to switch to.
  uint64 satp = MAKE_SATP(p->pagetable);
    8000290c:	692c                	ld	a1,80(a0)
    8000290e:	81b1                	srli	a1,a1,0xc

  // jump to trampoline.S at the top of memory, which 
  // switches to the user page table, restores user registers,
  // and switches to user mode with sret.
  uint64 fn = TRAMPOLINE + (userret - trampoline);
    80002910:	00004717          	auipc	a4,0x4
    80002914:	78070713          	addi	a4,a4,1920 # 80007090 <userret>
    80002918:	8f11                	sub	a4,a4,a2
    8000291a:	97ba                	add	a5,a5,a4
  ((void (*)(uint64,uint64))fn)(TRAPFRAME, satp);
    8000291c:	577d                	li	a4,-1
    8000291e:	177e                	slli	a4,a4,0x3f
    80002920:	8dd9                	or	a1,a1,a4
    80002922:	02000537          	lui	a0,0x2000
    80002926:	157d                	addi	a0,a0,-1
    80002928:	0536                	slli	a0,a0,0xd
    8000292a:	9782                	jalr	a5
}
    8000292c:	60a2                	ld	ra,8(sp)
    8000292e:	6402                	ld	s0,0(sp)
    80002930:	0141                	addi	sp,sp,16
    80002932:	8082                	ret

0000000080002934 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002934:	1101                	addi	sp,sp,-32
    80002936:	ec06                	sd	ra,24(sp)
    80002938:	e822                	sd	s0,16(sp)
    8000293a:	e426                	sd	s1,8(sp)
    8000293c:	1000                	addi	s0,sp,32
  acquire(&tickslock);
    8000293e:	00235497          	auipc	s1,0x235
    80002942:	e4248493          	addi	s1,s1,-446 # 80237780 <tickslock>
    80002946:	8526                	mv	a0,s1
    80002948:	ffffe097          	auipc	ra,0xffffe
    8000294c:	428080e7          	jalr	1064(ra) # 80000d70 <acquire>
  ticks++;
    80002950:	00006517          	auipc	a0,0x6
    80002954:	6d050513          	addi	a0,a0,1744 # 80009020 <ticks>
    80002958:	411c                	lw	a5,0(a0)
    8000295a:	2785                	addiw	a5,a5,1
    8000295c:	c11c                	sw	a5,0(a0)
  wakeup(&ticks);
    8000295e:	00000097          	auipc	ra,0x0
    80002962:	c58080e7          	jalr	-936(ra) # 800025b6 <wakeup>
  release(&tickslock);
    80002966:	8526                	mv	a0,s1
    80002968:	ffffe097          	auipc	ra,0xffffe
    8000296c:	4bc080e7          	jalr	1212(ra) # 80000e24 <release>
}
    80002970:	60e2                	ld	ra,24(sp)
    80002972:	6442                	ld	s0,16(sp)
    80002974:	64a2                	ld	s1,8(sp)
    80002976:	6105                	addi	sp,sp,32
    80002978:	8082                	ret

000000008000297a <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    8000297a:	1101                	addi	sp,sp,-32
    8000297c:	ec06                	sd	ra,24(sp)
    8000297e:	e822                	sd	s0,16(sp)
    80002980:	e426                	sd	s1,8(sp)
    80002982:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002984:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if((scause & 0x8000000000000000L) &&
    80002988:	00074d63          	bltz	a4,800029a2 <devintr+0x28>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000001L){
    8000298c:	57fd                	li	a5,-1
    8000298e:	17fe                	slli	a5,a5,0x3f
    80002990:	0785                	addi	a5,a5,1
    // the SSIP bit in sip.
    w_sip(r_sip() & ~2);

    return 2;
  } else {
    return 0;
    80002992:	4501                	li	a0,0
  } else if(scause == 0x8000000000000001L){
    80002994:	06f70363          	beq	a4,a5,800029fa <devintr+0x80>
  }
}
    80002998:	60e2                	ld	ra,24(sp)
    8000299a:	6442                	ld	s0,16(sp)
    8000299c:	64a2                	ld	s1,8(sp)
    8000299e:	6105                	addi	sp,sp,32
    800029a0:	8082                	ret
     (scause & 0xff) == 9){
    800029a2:	0ff77793          	andi	a5,a4,255
  if((scause & 0x8000000000000000L) &&
    800029a6:	46a5                	li	a3,9
    800029a8:	fed792e3          	bne	a5,a3,8000298c <devintr+0x12>
    int irq = plic_claim();
    800029ac:	00003097          	auipc	ra,0x3
    800029b0:	51c080e7          	jalr	1308(ra) # 80005ec8 <plic_claim>
    800029b4:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    800029b6:	47a9                	li	a5,10
    800029b8:	02f50763          	beq	a0,a5,800029e6 <devintr+0x6c>
    } else if(irq == VIRTIO0_IRQ){
    800029bc:	4785                	li	a5,1
    800029be:	02f50963          	beq	a0,a5,800029f0 <devintr+0x76>
    return 1;
    800029c2:	4505                	li	a0,1
    } else if(irq){
    800029c4:	d8f1                	beqz	s1,80002998 <devintr+0x1e>
      printf("unexpected interrupt irq=%d\n", irq);
    800029c6:	85a6                	mv	a1,s1
    800029c8:	00006517          	auipc	a0,0x6
    800029cc:	94850513          	addi	a0,a0,-1720 # 80008310 <states.1713+0x30>
    800029d0:	ffffe097          	auipc	ra,0xffffe
    800029d4:	bc2080e7          	jalr	-1086(ra) # 80000592 <printf>
      plic_complete(irq);
    800029d8:	8526                	mv	a0,s1
    800029da:	00003097          	auipc	ra,0x3
    800029de:	512080e7          	jalr	1298(ra) # 80005eec <plic_complete>
    return 1;
    800029e2:	4505                	li	a0,1
    800029e4:	bf55                	j	80002998 <devintr+0x1e>
      uartintr();
    800029e6:	ffffe097          	auipc	ra,0xffffe
    800029ea:	fee080e7          	jalr	-18(ra) # 800009d4 <uartintr>
    800029ee:	b7ed                	j	800029d8 <devintr+0x5e>
      virtio_disk_intr();
    800029f0:	00004097          	auipc	ra,0x4
    800029f4:	996080e7          	jalr	-1642(ra) # 80006386 <virtio_disk_intr>
    800029f8:	b7c5                	j	800029d8 <devintr+0x5e>
    if(cpuid() == 0){
    800029fa:	fffff097          	auipc	ra,0xfffff
    800029fe:	1fa080e7          	jalr	506(ra) # 80001bf4 <cpuid>
    80002a02:	c901                	beqz	a0,80002a12 <devintr+0x98>
  asm volatile("csrr %0, sip" : "=r" (x) );
    80002a04:	144027f3          	csrr	a5,sip
    w_sip(r_sip() & ~2);
    80002a08:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sip, %0" : : "r" (x));
    80002a0a:	14479073          	csrw	sip,a5
    return 2;
    80002a0e:	4509                	li	a0,2
    80002a10:	b761                	j	80002998 <devintr+0x1e>
      clockintr();
    80002a12:	00000097          	auipc	ra,0x0
    80002a16:	f22080e7          	jalr	-222(ra) # 80002934 <clockintr>
    80002a1a:	b7ed                	j	80002a04 <devintr+0x8a>

0000000080002a1c <usertrap>:
{
    80002a1c:	1101                	addi	sp,sp,-32
    80002a1e:	ec06                	sd	ra,24(sp)
    80002a20:	e822                	sd	s0,16(sp)
    80002a22:	e426                	sd	s1,8(sp)
    80002a24:	e04a                	sd	s2,0(sp)
    80002a26:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002a28:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    80002a2c:	1007f793          	andi	a5,a5,256
    80002a30:	e3ad                	bnez	a5,80002a92 <usertrap+0x76>
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002a32:	00003797          	auipc	a5,0x3
    80002a36:	38e78793          	addi	a5,a5,910 # 80005dc0 <kernelvec>
    80002a3a:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80002a3e:	fffff097          	auipc	ra,0xfffff
    80002a42:	1e2080e7          	jalr	482(ra) # 80001c20 <myproc>
    80002a46:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80002a48:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002a4a:	14102773          	csrr	a4,sepc
    80002a4e:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002a50:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    80002a54:	47a1                	li	a5,8
    80002a56:	04f71c63          	bne	a4,a5,80002aae <usertrap+0x92>
    if(p->killed)
    80002a5a:	591c                	lw	a5,48(a0)
    80002a5c:	e3b9                	bnez	a5,80002aa2 <usertrap+0x86>
    p->trapframe->epc += 4;
    80002a5e:	6cb8                	ld	a4,88(s1)
    80002a60:	6f1c                	ld	a5,24(a4)
    80002a62:	0791                	addi	a5,a5,4
    80002a64:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002a66:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002a6a:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002a6e:	10079073          	csrw	sstatus,a5
    syscall();
    80002a72:	00000097          	auipc	ra,0x0
    80002a76:	350080e7          	jalr	848(ra) # 80002dc2 <syscall>
  if(p->killed)
    80002a7a:	589c                	lw	a5,48(s1)
    80002a7c:	e7e5                	bnez	a5,80002b64 <usertrap+0x148>
  usertrapret();
    80002a7e:	00000097          	auipc	ra,0x0
    80002a82:	e18080e7          	jalr	-488(ra) # 80002896 <usertrapret>
}
    80002a86:	60e2                	ld	ra,24(sp)
    80002a88:	6442                	ld	s0,16(sp)
    80002a8a:	64a2                	ld	s1,8(sp)
    80002a8c:	6902                	ld	s2,0(sp)
    80002a8e:	6105                	addi	sp,sp,32
    80002a90:	8082                	ret
    panic("usertrap: not from user mode");
    80002a92:	00006517          	auipc	a0,0x6
    80002a96:	89e50513          	addi	a0,a0,-1890 # 80008330 <states.1713+0x50>
    80002a9a:	ffffe097          	auipc	ra,0xffffe
    80002a9e:	aae080e7          	jalr	-1362(ra) # 80000548 <panic>
      exit(-1);
    80002aa2:	557d                	li	a0,-1
    80002aa4:	00000097          	auipc	ra,0x0
    80002aa8:	846080e7          	jalr	-1978(ra) # 800022ea <exit>
    80002aac:	bf4d                	j	80002a5e <usertrap+0x42>
  } else if((which_dev = devintr()) != 0){
    80002aae:	00000097          	auipc	ra,0x0
    80002ab2:	ecc080e7          	jalr	-308(ra) # 8000297a <devintr>
    80002ab6:	892a                	mv	s2,a0
    80002ab8:	e15d                	bnez	a0,80002b5e <usertrap+0x142>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002aba:	14202773          	csrr	a4,scause
  } else if (r_scause() == 13 || r_scause() == 15){
    80002abe:	47b5                	li	a5,13
    80002ac0:	00f70763          	beq	a4,a5,80002ace <usertrap+0xb2>
    80002ac4:	14202773          	csrr	a4,scause
    80002ac8:	47bd                	li	a5,15
    80002aca:	06f71063          	bne	a4,a5,80002b2a <usertrap+0x10e>
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002ace:	14302973          	csrr	s2,stval
    if (va >= p->sz)
    80002ad2:	64bc                	ld	a5,72(s1)
    80002ad4:	04f97563          	bgeu	s2,a5,80002b1e <usertrap+0x102>
    pte = walk(p->pagetable, va, 0);
    80002ad8:	4601                	li	a2,0
    80002ada:	85ca                	mv	a1,s2
    80002adc:	68a8                	ld	a0,80(s1)
    80002ade:	ffffe097          	auipc	ra,0xffffe
    80002ae2:	67a080e7          	jalr	1658(ra) # 80001158 <walk>
    if (pte == 0 || (*pte & PTE_V) == 0 || (*pte & PTE_COW) == 0)
    80002ae6:	c901                	beqz	a0,80002af6 <usertrap+0xda>
    80002ae8:	611c                	ld	a5,0(a0)
    80002aea:	1017f793          	andi	a5,a5,257
    80002aee:	10100713          	li	a4,257
    80002af2:	00e78763          	beq	a5,a4,80002b00 <usertrap+0xe4>
        exit(-1);
    80002af6:	557d                	li	a0,-1
    80002af8:	fffff097          	auipc	ra,0xfffff
    80002afc:	7f2080e7          	jalr	2034(ra) # 800022ea <exit>
    if (cow_Helper(p->pagetable, va) == -1) {
    80002b00:	85ca                	mv	a1,s2
    80002b02:	68a8                	ld	a0,80(s1)
    80002b04:	fffff097          	auipc	ra,0xfffff
    80002b08:	e66080e7          	jalr	-410(ra) # 8000196a <cow_Helper>
    80002b0c:	57fd                	li	a5,-1
    80002b0e:	f6f516e3          	bne	a0,a5,80002a7a <usertrap+0x5e>
        exit(-1);
    80002b12:	557d                	li	a0,-1
    80002b14:	fffff097          	auipc	ra,0xfffff
    80002b18:	7d6080e7          	jalr	2006(ra) # 800022ea <exit>
    80002b1c:	bfb9                	j	80002a7a <usertrap+0x5e>
        exit(-1);
    80002b1e:	557d                	li	a0,-1
    80002b20:	fffff097          	auipc	ra,0xfffff
    80002b24:	7ca080e7          	jalr	1994(ra) # 800022ea <exit>
    80002b28:	bf45                	j	80002ad8 <usertrap+0xbc>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002b2a:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause %p pid=%d\n", r_scause(), p->pid);
    80002b2e:	5c90                	lw	a2,56(s1)
    80002b30:	00006517          	auipc	a0,0x6
    80002b34:	82050513          	addi	a0,a0,-2016 # 80008350 <states.1713+0x70>
    80002b38:	ffffe097          	auipc	ra,0xffffe
    80002b3c:	a5a080e7          	jalr	-1446(ra) # 80000592 <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002b40:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002b44:	14302673          	csrr	a2,stval
    printf("            sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002b48:	00006517          	auipc	a0,0x6
    80002b4c:	83850513          	addi	a0,a0,-1992 # 80008380 <states.1713+0xa0>
    80002b50:	ffffe097          	auipc	ra,0xffffe
    80002b54:	a42080e7          	jalr	-1470(ra) # 80000592 <printf>
    p->killed = 1;
    80002b58:	4785                	li	a5,1
    80002b5a:	d89c                	sw	a5,48(s1)
  if(p->killed)
    80002b5c:	a029                	j	80002b66 <usertrap+0x14a>
    80002b5e:	589c                	lw	a5,48(s1)
    80002b60:	cb81                	beqz	a5,80002b70 <usertrap+0x154>
    80002b62:	a011                	j	80002b66 <usertrap+0x14a>
    80002b64:	4901                	li	s2,0
    exit(-1);
    80002b66:	557d                	li	a0,-1
    80002b68:	fffff097          	auipc	ra,0xfffff
    80002b6c:	782080e7          	jalr	1922(ra) # 800022ea <exit>
  if(which_dev == 2)
    80002b70:	4789                	li	a5,2
    80002b72:	f0f916e3          	bne	s2,a5,80002a7e <usertrap+0x62>
    yield();
    80002b76:	00000097          	auipc	ra,0x0
    80002b7a:	87e080e7          	jalr	-1922(ra) # 800023f4 <yield>
    80002b7e:	b701                	j	80002a7e <usertrap+0x62>

0000000080002b80 <kerneltrap>:
{
    80002b80:	7179                	addi	sp,sp,-48
    80002b82:	f406                	sd	ra,40(sp)
    80002b84:	f022                	sd	s0,32(sp)
    80002b86:	ec26                	sd	s1,24(sp)
    80002b88:	e84a                	sd	s2,16(sp)
    80002b8a:	e44e                	sd	s3,8(sp)
    80002b8c:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002b8e:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002b92:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002b96:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    80002b9a:	1004f793          	andi	a5,s1,256
    80002b9e:	cb85                	beqz	a5,80002bce <kerneltrap+0x4e>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002ba0:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002ba4:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    80002ba6:	ef85                	bnez	a5,80002bde <kerneltrap+0x5e>
  if((which_dev = devintr()) == 0){
    80002ba8:	00000097          	auipc	ra,0x0
    80002bac:	dd2080e7          	jalr	-558(ra) # 8000297a <devintr>
    80002bb0:	cd1d                	beqz	a0,80002bee <kerneltrap+0x6e>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002bb2:	4789                	li	a5,2
    80002bb4:	06f50a63          	beq	a0,a5,80002c28 <kerneltrap+0xa8>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002bb8:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002bbc:	10049073          	csrw	sstatus,s1
}
    80002bc0:	70a2                	ld	ra,40(sp)
    80002bc2:	7402                	ld	s0,32(sp)
    80002bc4:	64e2                	ld	s1,24(sp)
    80002bc6:	6942                	ld	s2,16(sp)
    80002bc8:	69a2                	ld	s3,8(sp)
    80002bca:	6145                	addi	sp,sp,48
    80002bcc:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002bce:	00005517          	auipc	a0,0x5
    80002bd2:	7d250513          	addi	a0,a0,2002 # 800083a0 <states.1713+0xc0>
    80002bd6:	ffffe097          	auipc	ra,0xffffe
    80002bda:	972080e7          	jalr	-1678(ra) # 80000548 <panic>
    panic("kerneltrap: interrupts enabled");
    80002bde:	00005517          	auipc	a0,0x5
    80002be2:	7ea50513          	addi	a0,a0,2026 # 800083c8 <states.1713+0xe8>
    80002be6:	ffffe097          	auipc	ra,0xffffe
    80002bea:	962080e7          	jalr	-1694(ra) # 80000548 <panic>
    printf("scause %p\n", scause);
    80002bee:	85ce                	mv	a1,s3
    80002bf0:	00005517          	auipc	a0,0x5
    80002bf4:	7f850513          	addi	a0,a0,2040 # 800083e8 <states.1713+0x108>
    80002bf8:	ffffe097          	auipc	ra,0xffffe
    80002bfc:	99a080e7          	jalr	-1638(ra) # 80000592 <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002c00:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002c04:	14302673          	csrr	a2,stval
    printf("sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002c08:	00005517          	auipc	a0,0x5
    80002c0c:	7f050513          	addi	a0,a0,2032 # 800083f8 <states.1713+0x118>
    80002c10:	ffffe097          	auipc	ra,0xffffe
    80002c14:	982080e7          	jalr	-1662(ra) # 80000592 <printf>
    panic("kerneltrap");
    80002c18:	00005517          	auipc	a0,0x5
    80002c1c:	7f850513          	addi	a0,a0,2040 # 80008410 <states.1713+0x130>
    80002c20:	ffffe097          	auipc	ra,0xffffe
    80002c24:	928080e7          	jalr	-1752(ra) # 80000548 <panic>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002c28:	fffff097          	auipc	ra,0xfffff
    80002c2c:	ff8080e7          	jalr	-8(ra) # 80001c20 <myproc>
    80002c30:	d541                	beqz	a0,80002bb8 <kerneltrap+0x38>
    80002c32:	fffff097          	auipc	ra,0xfffff
    80002c36:	fee080e7          	jalr	-18(ra) # 80001c20 <myproc>
    80002c3a:	4d18                	lw	a4,24(a0)
    80002c3c:	478d                	li	a5,3
    80002c3e:	f6f71de3          	bne	a4,a5,80002bb8 <kerneltrap+0x38>
    yield();
    80002c42:	fffff097          	auipc	ra,0xfffff
    80002c46:	7b2080e7          	jalr	1970(ra) # 800023f4 <yield>
    80002c4a:	b7bd                	j	80002bb8 <kerneltrap+0x38>

0000000080002c4c <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002c4c:	1101                	addi	sp,sp,-32
    80002c4e:	ec06                	sd	ra,24(sp)
    80002c50:	e822                	sd	s0,16(sp)
    80002c52:	e426                	sd	s1,8(sp)
    80002c54:	1000                	addi	s0,sp,32
    80002c56:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002c58:	fffff097          	auipc	ra,0xfffff
    80002c5c:	fc8080e7          	jalr	-56(ra) # 80001c20 <myproc>
  switch (n) {
    80002c60:	4795                	li	a5,5
    80002c62:	0497e163          	bltu	a5,s1,80002ca4 <argraw+0x58>
    80002c66:	048a                	slli	s1,s1,0x2
    80002c68:	00005717          	auipc	a4,0x5
    80002c6c:	7e070713          	addi	a4,a4,2016 # 80008448 <states.1713+0x168>
    80002c70:	94ba                	add	s1,s1,a4
    80002c72:	409c                	lw	a5,0(s1)
    80002c74:	97ba                	add	a5,a5,a4
    80002c76:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002c78:	6d3c                	ld	a5,88(a0)
    80002c7a:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002c7c:	60e2                	ld	ra,24(sp)
    80002c7e:	6442                	ld	s0,16(sp)
    80002c80:	64a2                	ld	s1,8(sp)
    80002c82:	6105                	addi	sp,sp,32
    80002c84:	8082                	ret
    return p->trapframe->a1;
    80002c86:	6d3c                	ld	a5,88(a0)
    80002c88:	7fa8                	ld	a0,120(a5)
    80002c8a:	bfcd                	j	80002c7c <argraw+0x30>
    return p->trapframe->a2;
    80002c8c:	6d3c                	ld	a5,88(a0)
    80002c8e:	63c8                	ld	a0,128(a5)
    80002c90:	b7f5                	j	80002c7c <argraw+0x30>
    return p->trapframe->a3;
    80002c92:	6d3c                	ld	a5,88(a0)
    80002c94:	67c8                	ld	a0,136(a5)
    80002c96:	b7dd                	j	80002c7c <argraw+0x30>
    return p->trapframe->a4;
    80002c98:	6d3c                	ld	a5,88(a0)
    80002c9a:	6bc8                	ld	a0,144(a5)
    80002c9c:	b7c5                	j	80002c7c <argraw+0x30>
    return p->trapframe->a5;
    80002c9e:	6d3c                	ld	a5,88(a0)
    80002ca0:	6fc8                	ld	a0,152(a5)
    80002ca2:	bfe9                	j	80002c7c <argraw+0x30>
  panic("argraw");
    80002ca4:	00005517          	auipc	a0,0x5
    80002ca8:	77c50513          	addi	a0,a0,1916 # 80008420 <states.1713+0x140>
    80002cac:	ffffe097          	auipc	ra,0xffffe
    80002cb0:	89c080e7          	jalr	-1892(ra) # 80000548 <panic>

0000000080002cb4 <fetchaddr>:
{
    80002cb4:	1101                	addi	sp,sp,-32
    80002cb6:	ec06                	sd	ra,24(sp)
    80002cb8:	e822                	sd	s0,16(sp)
    80002cba:	e426                	sd	s1,8(sp)
    80002cbc:	e04a                	sd	s2,0(sp)
    80002cbe:	1000                	addi	s0,sp,32
    80002cc0:	84aa                	mv	s1,a0
    80002cc2:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002cc4:	fffff097          	auipc	ra,0xfffff
    80002cc8:	f5c080e7          	jalr	-164(ra) # 80001c20 <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz)
    80002ccc:	653c                	ld	a5,72(a0)
    80002cce:	02f4f863          	bgeu	s1,a5,80002cfe <fetchaddr+0x4a>
    80002cd2:	00848713          	addi	a4,s1,8
    80002cd6:	02e7e663          	bltu	a5,a4,80002d02 <fetchaddr+0x4e>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002cda:	46a1                	li	a3,8
    80002cdc:	8626                	mv	a2,s1
    80002cde:	85ca                	mv	a1,s2
    80002ce0:	6928                	ld	a0,80(a0)
    80002ce2:	fffff097          	auipc	ra,0xfffff
    80002ce6:	b48080e7          	jalr	-1208(ra) # 8000182a <copyin>
    80002cea:	00a03533          	snez	a0,a0
    80002cee:	40a00533          	neg	a0,a0
}
    80002cf2:	60e2                	ld	ra,24(sp)
    80002cf4:	6442                	ld	s0,16(sp)
    80002cf6:	64a2                	ld	s1,8(sp)
    80002cf8:	6902                	ld	s2,0(sp)
    80002cfa:	6105                	addi	sp,sp,32
    80002cfc:	8082                	ret
    return -1;
    80002cfe:	557d                	li	a0,-1
    80002d00:	bfcd                	j	80002cf2 <fetchaddr+0x3e>
    80002d02:	557d                	li	a0,-1
    80002d04:	b7fd                	j	80002cf2 <fetchaddr+0x3e>

0000000080002d06 <fetchstr>:
{
    80002d06:	7179                	addi	sp,sp,-48
    80002d08:	f406                	sd	ra,40(sp)
    80002d0a:	f022                	sd	s0,32(sp)
    80002d0c:	ec26                	sd	s1,24(sp)
    80002d0e:	e84a                	sd	s2,16(sp)
    80002d10:	e44e                	sd	s3,8(sp)
    80002d12:	1800                	addi	s0,sp,48
    80002d14:	892a                	mv	s2,a0
    80002d16:	84ae                	mv	s1,a1
    80002d18:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80002d1a:	fffff097          	auipc	ra,0xfffff
    80002d1e:	f06080e7          	jalr	-250(ra) # 80001c20 <myproc>
  int err = copyinstr(p->pagetable, buf, addr, max);
    80002d22:	86ce                	mv	a3,s3
    80002d24:	864a                	mv	a2,s2
    80002d26:	85a6                	mv	a1,s1
    80002d28:	6928                	ld	a0,80(a0)
    80002d2a:	fffff097          	auipc	ra,0xfffff
    80002d2e:	b8c080e7          	jalr	-1140(ra) # 800018b6 <copyinstr>
  if(err < 0)
    80002d32:	00054763          	bltz	a0,80002d40 <fetchstr+0x3a>
  return strlen(buf);
    80002d36:	8526                	mv	a0,s1
    80002d38:	ffffe097          	auipc	ra,0xffffe
    80002d3c:	2bc080e7          	jalr	700(ra) # 80000ff4 <strlen>
}
    80002d40:	70a2                	ld	ra,40(sp)
    80002d42:	7402                	ld	s0,32(sp)
    80002d44:	64e2                	ld	s1,24(sp)
    80002d46:	6942                	ld	s2,16(sp)
    80002d48:	69a2                	ld	s3,8(sp)
    80002d4a:	6145                	addi	sp,sp,48
    80002d4c:	8082                	ret

0000000080002d4e <argint>:

// Fetch the nth 32-bit system call argument.
int
argint(int n, int *ip)
{
    80002d4e:	1101                	addi	sp,sp,-32
    80002d50:	ec06                	sd	ra,24(sp)
    80002d52:	e822                	sd	s0,16(sp)
    80002d54:	e426                	sd	s1,8(sp)
    80002d56:	1000                	addi	s0,sp,32
    80002d58:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002d5a:	00000097          	auipc	ra,0x0
    80002d5e:	ef2080e7          	jalr	-270(ra) # 80002c4c <argraw>
    80002d62:	c088                	sw	a0,0(s1)
  return 0;
}
    80002d64:	4501                	li	a0,0
    80002d66:	60e2                	ld	ra,24(sp)
    80002d68:	6442                	ld	s0,16(sp)
    80002d6a:	64a2                	ld	s1,8(sp)
    80002d6c:	6105                	addi	sp,sp,32
    80002d6e:	8082                	ret

0000000080002d70 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
int
argaddr(int n, uint64 *ip)
{
    80002d70:	1101                	addi	sp,sp,-32
    80002d72:	ec06                	sd	ra,24(sp)
    80002d74:	e822                	sd	s0,16(sp)
    80002d76:	e426                	sd	s1,8(sp)
    80002d78:	1000                	addi	s0,sp,32
    80002d7a:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002d7c:	00000097          	auipc	ra,0x0
    80002d80:	ed0080e7          	jalr	-304(ra) # 80002c4c <argraw>
    80002d84:	e088                	sd	a0,0(s1)
  return 0;
}
    80002d86:	4501                	li	a0,0
    80002d88:	60e2                	ld	ra,24(sp)
    80002d8a:	6442                	ld	s0,16(sp)
    80002d8c:	64a2                	ld	s1,8(sp)
    80002d8e:	6105                	addi	sp,sp,32
    80002d90:	8082                	ret

0000000080002d92 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002d92:	1101                	addi	sp,sp,-32
    80002d94:	ec06                	sd	ra,24(sp)
    80002d96:	e822                	sd	s0,16(sp)
    80002d98:	e426                	sd	s1,8(sp)
    80002d9a:	e04a                	sd	s2,0(sp)
    80002d9c:	1000                	addi	s0,sp,32
    80002d9e:	84ae                	mv	s1,a1
    80002da0:	8932                	mv	s2,a2
  *ip = argraw(n);
    80002da2:	00000097          	auipc	ra,0x0
    80002da6:	eaa080e7          	jalr	-342(ra) # 80002c4c <argraw>
  uint64 addr;
  if(argaddr(n, &addr) < 0)
    return -1;
  return fetchstr(addr, buf, max);
    80002daa:	864a                	mv	a2,s2
    80002dac:	85a6                	mv	a1,s1
    80002dae:	00000097          	auipc	ra,0x0
    80002db2:	f58080e7          	jalr	-168(ra) # 80002d06 <fetchstr>
}
    80002db6:	60e2                	ld	ra,24(sp)
    80002db8:	6442                	ld	s0,16(sp)
    80002dba:	64a2                	ld	s1,8(sp)
    80002dbc:	6902                	ld	s2,0(sp)
    80002dbe:	6105                	addi	sp,sp,32
    80002dc0:	8082                	ret

0000000080002dc2 <syscall>:
[SYS_close]   sys_close,
};

void
syscall(void)
{
    80002dc2:	1101                	addi	sp,sp,-32
    80002dc4:	ec06                	sd	ra,24(sp)
    80002dc6:	e822                	sd	s0,16(sp)
    80002dc8:	e426                	sd	s1,8(sp)
    80002dca:	e04a                	sd	s2,0(sp)
    80002dcc:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002dce:	fffff097          	auipc	ra,0xfffff
    80002dd2:	e52080e7          	jalr	-430(ra) # 80001c20 <myproc>
    80002dd6:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002dd8:	05853903          	ld	s2,88(a0)
    80002ddc:	0a893783          	ld	a5,168(s2)
    80002de0:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002de4:	37fd                	addiw	a5,a5,-1
    80002de6:	4751                	li	a4,20
    80002de8:	00f76f63          	bltu	a4,a5,80002e06 <syscall+0x44>
    80002dec:	00369713          	slli	a4,a3,0x3
    80002df0:	00005797          	auipc	a5,0x5
    80002df4:	67078793          	addi	a5,a5,1648 # 80008460 <syscalls>
    80002df8:	97ba                	add	a5,a5,a4
    80002dfa:	639c                	ld	a5,0(a5)
    80002dfc:	c789                	beqz	a5,80002e06 <syscall+0x44>
    p->trapframe->a0 = syscalls[num]();
    80002dfe:	9782                	jalr	a5
    80002e00:	06a93823          	sd	a0,112(s2)
    80002e04:	a839                	j	80002e22 <syscall+0x60>
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002e06:	15848613          	addi	a2,s1,344
    80002e0a:	5c8c                	lw	a1,56(s1)
    80002e0c:	00005517          	auipc	a0,0x5
    80002e10:	61c50513          	addi	a0,a0,1564 # 80008428 <states.1713+0x148>
    80002e14:	ffffd097          	auipc	ra,0xffffd
    80002e18:	77e080e7          	jalr	1918(ra) # 80000592 <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002e1c:	6cbc                	ld	a5,88(s1)
    80002e1e:	577d                	li	a4,-1
    80002e20:	fbb8                	sd	a4,112(a5)
  }
}
    80002e22:	60e2                	ld	ra,24(sp)
    80002e24:	6442                	ld	s0,16(sp)
    80002e26:	64a2                	ld	s1,8(sp)
    80002e28:	6902                	ld	s2,0(sp)
    80002e2a:	6105                	addi	sp,sp,32
    80002e2c:	8082                	ret

0000000080002e2e <sys_exit>:
#include "spinlock.h"
#include "proc.h"

uint64
sys_exit(void)
{
    80002e2e:	1101                	addi	sp,sp,-32
    80002e30:	ec06                	sd	ra,24(sp)
    80002e32:	e822                	sd	s0,16(sp)
    80002e34:	1000                	addi	s0,sp,32
  int n;
  if(argint(0, &n) < 0)
    80002e36:	fec40593          	addi	a1,s0,-20
    80002e3a:	4501                	li	a0,0
    80002e3c:	00000097          	auipc	ra,0x0
    80002e40:	f12080e7          	jalr	-238(ra) # 80002d4e <argint>
    return -1;
    80002e44:	57fd                	li	a5,-1
  if(argint(0, &n) < 0)
    80002e46:	00054963          	bltz	a0,80002e58 <sys_exit+0x2a>
  exit(n);
    80002e4a:	fec42503          	lw	a0,-20(s0)
    80002e4e:	fffff097          	auipc	ra,0xfffff
    80002e52:	49c080e7          	jalr	1180(ra) # 800022ea <exit>
  return 0;  // not reached
    80002e56:	4781                	li	a5,0
}
    80002e58:	853e                	mv	a0,a5
    80002e5a:	60e2                	ld	ra,24(sp)
    80002e5c:	6442                	ld	s0,16(sp)
    80002e5e:	6105                	addi	sp,sp,32
    80002e60:	8082                	ret

0000000080002e62 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002e62:	1141                	addi	sp,sp,-16
    80002e64:	e406                	sd	ra,8(sp)
    80002e66:	e022                	sd	s0,0(sp)
    80002e68:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002e6a:	fffff097          	auipc	ra,0xfffff
    80002e6e:	db6080e7          	jalr	-586(ra) # 80001c20 <myproc>
}
    80002e72:	5d08                	lw	a0,56(a0)
    80002e74:	60a2                	ld	ra,8(sp)
    80002e76:	6402                	ld	s0,0(sp)
    80002e78:	0141                	addi	sp,sp,16
    80002e7a:	8082                	ret

0000000080002e7c <sys_fork>:

uint64
sys_fork(void)
{
    80002e7c:	1141                	addi	sp,sp,-16
    80002e7e:	e406                	sd	ra,8(sp)
    80002e80:	e022                	sd	s0,0(sp)
    80002e82:	0800                	addi	s0,sp,16
  return fork();
    80002e84:	fffff097          	auipc	ra,0xfffff
    80002e88:	15c080e7          	jalr	348(ra) # 80001fe0 <fork>
}
    80002e8c:	60a2                	ld	ra,8(sp)
    80002e8e:	6402                	ld	s0,0(sp)
    80002e90:	0141                	addi	sp,sp,16
    80002e92:	8082                	ret

0000000080002e94 <sys_wait>:

uint64
sys_wait(void)
{
    80002e94:	1101                	addi	sp,sp,-32
    80002e96:	ec06                	sd	ra,24(sp)
    80002e98:	e822                	sd	s0,16(sp)
    80002e9a:	1000                	addi	s0,sp,32
  uint64 p;
  if(argaddr(0, &p) < 0)
    80002e9c:	fe840593          	addi	a1,s0,-24
    80002ea0:	4501                	li	a0,0
    80002ea2:	00000097          	auipc	ra,0x0
    80002ea6:	ece080e7          	jalr	-306(ra) # 80002d70 <argaddr>
    80002eaa:	87aa                	mv	a5,a0
    return -1;
    80002eac:	557d                	li	a0,-1
  if(argaddr(0, &p) < 0)
    80002eae:	0007c863          	bltz	a5,80002ebe <sys_wait+0x2a>
  return wait(p);
    80002eb2:	fe843503          	ld	a0,-24(s0)
    80002eb6:	fffff097          	auipc	ra,0xfffff
    80002eba:	5f8080e7          	jalr	1528(ra) # 800024ae <wait>
}
    80002ebe:	60e2                	ld	ra,24(sp)
    80002ec0:	6442                	ld	s0,16(sp)
    80002ec2:	6105                	addi	sp,sp,32
    80002ec4:	8082                	ret

0000000080002ec6 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002ec6:	7179                	addi	sp,sp,-48
    80002ec8:	f406                	sd	ra,40(sp)
    80002eca:	f022                	sd	s0,32(sp)
    80002ecc:	ec26                	sd	s1,24(sp)
    80002ece:	1800                	addi	s0,sp,48
  int addr;
  int n;

  if(argint(0, &n) < 0)
    80002ed0:	fdc40593          	addi	a1,s0,-36
    80002ed4:	4501                	li	a0,0
    80002ed6:	00000097          	auipc	ra,0x0
    80002eda:	e78080e7          	jalr	-392(ra) # 80002d4e <argint>
    80002ede:	87aa                	mv	a5,a0
    return -1;
    80002ee0:	557d                	li	a0,-1
  if(argint(0, &n) < 0)
    80002ee2:	0207c063          	bltz	a5,80002f02 <sys_sbrk+0x3c>
  addr = myproc()->sz;
    80002ee6:	fffff097          	auipc	ra,0xfffff
    80002eea:	d3a080e7          	jalr	-710(ra) # 80001c20 <myproc>
    80002eee:	4524                	lw	s1,72(a0)
  if(growproc(n) < 0)
    80002ef0:	fdc42503          	lw	a0,-36(s0)
    80002ef4:	fffff097          	auipc	ra,0xfffff
    80002ef8:	078080e7          	jalr	120(ra) # 80001f6c <growproc>
    80002efc:	00054863          	bltz	a0,80002f0c <sys_sbrk+0x46>
    return -1;
  return addr;
    80002f00:	8526                	mv	a0,s1
}
    80002f02:	70a2                	ld	ra,40(sp)
    80002f04:	7402                	ld	s0,32(sp)
    80002f06:	64e2                	ld	s1,24(sp)
    80002f08:	6145                	addi	sp,sp,48
    80002f0a:	8082                	ret
    return -1;
    80002f0c:	557d                	li	a0,-1
    80002f0e:	bfd5                	j	80002f02 <sys_sbrk+0x3c>

0000000080002f10 <sys_sleep>:

uint64
sys_sleep(void)
{
    80002f10:	7139                	addi	sp,sp,-64
    80002f12:	fc06                	sd	ra,56(sp)
    80002f14:	f822                	sd	s0,48(sp)
    80002f16:	f426                	sd	s1,40(sp)
    80002f18:	f04a                	sd	s2,32(sp)
    80002f1a:	ec4e                	sd	s3,24(sp)
    80002f1c:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  if(argint(0, &n) < 0)
    80002f1e:	fcc40593          	addi	a1,s0,-52
    80002f22:	4501                	li	a0,0
    80002f24:	00000097          	auipc	ra,0x0
    80002f28:	e2a080e7          	jalr	-470(ra) # 80002d4e <argint>
    return -1;
    80002f2c:	57fd                	li	a5,-1
  if(argint(0, &n) < 0)
    80002f2e:	06054563          	bltz	a0,80002f98 <sys_sleep+0x88>
  acquire(&tickslock);
    80002f32:	00235517          	auipc	a0,0x235
    80002f36:	84e50513          	addi	a0,a0,-1970 # 80237780 <tickslock>
    80002f3a:	ffffe097          	auipc	ra,0xffffe
    80002f3e:	e36080e7          	jalr	-458(ra) # 80000d70 <acquire>
  ticks0 = ticks;
    80002f42:	00006917          	auipc	s2,0x6
    80002f46:	0de92903          	lw	s2,222(s2) # 80009020 <ticks>
  while(ticks - ticks0 < n){
    80002f4a:	fcc42783          	lw	a5,-52(s0)
    80002f4e:	cf85                	beqz	a5,80002f86 <sys_sleep+0x76>
    if(myproc()->killed){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80002f50:	00235997          	auipc	s3,0x235
    80002f54:	83098993          	addi	s3,s3,-2000 # 80237780 <tickslock>
    80002f58:	00006497          	auipc	s1,0x6
    80002f5c:	0c848493          	addi	s1,s1,200 # 80009020 <ticks>
    if(myproc()->killed){
    80002f60:	fffff097          	auipc	ra,0xfffff
    80002f64:	cc0080e7          	jalr	-832(ra) # 80001c20 <myproc>
    80002f68:	591c                	lw	a5,48(a0)
    80002f6a:	ef9d                	bnez	a5,80002fa8 <sys_sleep+0x98>
    sleep(&ticks, &tickslock);
    80002f6c:	85ce                	mv	a1,s3
    80002f6e:	8526                	mv	a0,s1
    80002f70:	fffff097          	auipc	ra,0xfffff
    80002f74:	4c0080e7          	jalr	1216(ra) # 80002430 <sleep>
  while(ticks - ticks0 < n){
    80002f78:	409c                	lw	a5,0(s1)
    80002f7a:	412787bb          	subw	a5,a5,s2
    80002f7e:	fcc42703          	lw	a4,-52(s0)
    80002f82:	fce7efe3          	bltu	a5,a4,80002f60 <sys_sleep+0x50>
  }
  release(&tickslock);
    80002f86:	00234517          	auipc	a0,0x234
    80002f8a:	7fa50513          	addi	a0,a0,2042 # 80237780 <tickslock>
    80002f8e:	ffffe097          	auipc	ra,0xffffe
    80002f92:	e96080e7          	jalr	-362(ra) # 80000e24 <release>
  return 0;
    80002f96:	4781                	li	a5,0
}
    80002f98:	853e                	mv	a0,a5
    80002f9a:	70e2                	ld	ra,56(sp)
    80002f9c:	7442                	ld	s0,48(sp)
    80002f9e:	74a2                	ld	s1,40(sp)
    80002fa0:	7902                	ld	s2,32(sp)
    80002fa2:	69e2                	ld	s3,24(sp)
    80002fa4:	6121                	addi	sp,sp,64
    80002fa6:	8082                	ret
      release(&tickslock);
    80002fa8:	00234517          	auipc	a0,0x234
    80002fac:	7d850513          	addi	a0,a0,2008 # 80237780 <tickslock>
    80002fb0:	ffffe097          	auipc	ra,0xffffe
    80002fb4:	e74080e7          	jalr	-396(ra) # 80000e24 <release>
      return -1;
    80002fb8:	57fd                	li	a5,-1
    80002fba:	bff9                	j	80002f98 <sys_sleep+0x88>

0000000080002fbc <sys_kill>:

uint64
sys_kill(void)
{
    80002fbc:	1101                	addi	sp,sp,-32
    80002fbe:	ec06                	sd	ra,24(sp)
    80002fc0:	e822                	sd	s0,16(sp)
    80002fc2:	1000                	addi	s0,sp,32
  int pid;

  if(argint(0, &pid) < 0)
    80002fc4:	fec40593          	addi	a1,s0,-20
    80002fc8:	4501                	li	a0,0
    80002fca:	00000097          	auipc	ra,0x0
    80002fce:	d84080e7          	jalr	-636(ra) # 80002d4e <argint>
    80002fd2:	87aa                	mv	a5,a0
    return -1;
    80002fd4:	557d                	li	a0,-1
  if(argint(0, &pid) < 0)
    80002fd6:	0007c863          	bltz	a5,80002fe6 <sys_kill+0x2a>
  return kill(pid);
    80002fda:	fec42503          	lw	a0,-20(s0)
    80002fde:	fffff097          	auipc	ra,0xfffff
    80002fe2:	642080e7          	jalr	1602(ra) # 80002620 <kill>
}
    80002fe6:	60e2                	ld	ra,24(sp)
    80002fe8:	6442                	ld	s0,16(sp)
    80002fea:	6105                	addi	sp,sp,32
    80002fec:	8082                	ret

0000000080002fee <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002fee:	1101                	addi	sp,sp,-32
    80002ff0:	ec06                	sd	ra,24(sp)
    80002ff2:	e822                	sd	s0,16(sp)
    80002ff4:	e426                	sd	s1,8(sp)
    80002ff6:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002ff8:	00234517          	auipc	a0,0x234
    80002ffc:	78850513          	addi	a0,a0,1928 # 80237780 <tickslock>
    80003000:	ffffe097          	auipc	ra,0xffffe
    80003004:	d70080e7          	jalr	-656(ra) # 80000d70 <acquire>
  xticks = ticks;
    80003008:	00006497          	auipc	s1,0x6
    8000300c:	0184a483          	lw	s1,24(s1) # 80009020 <ticks>
  release(&tickslock);
    80003010:	00234517          	auipc	a0,0x234
    80003014:	77050513          	addi	a0,a0,1904 # 80237780 <tickslock>
    80003018:	ffffe097          	auipc	ra,0xffffe
    8000301c:	e0c080e7          	jalr	-500(ra) # 80000e24 <release>
  return xticks;
}
    80003020:	02049513          	slli	a0,s1,0x20
    80003024:	9101                	srli	a0,a0,0x20
    80003026:	60e2                	ld	ra,24(sp)
    80003028:	6442                	ld	s0,16(sp)
    8000302a:	64a2                	ld	s1,8(sp)
    8000302c:	6105                	addi	sp,sp,32
    8000302e:	8082                	ret

0000000080003030 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80003030:	7179                	addi	sp,sp,-48
    80003032:	f406                	sd	ra,40(sp)
    80003034:	f022                	sd	s0,32(sp)
    80003036:	ec26                	sd	s1,24(sp)
    80003038:	e84a                	sd	s2,16(sp)
    8000303a:	e44e                	sd	s3,8(sp)
    8000303c:	e052                	sd	s4,0(sp)
    8000303e:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80003040:	00005597          	auipc	a1,0x5
    80003044:	4d058593          	addi	a1,a1,1232 # 80008510 <syscalls+0xb0>
    80003048:	00234517          	auipc	a0,0x234
    8000304c:	75050513          	addi	a0,a0,1872 # 80237798 <bcache>
    80003050:	ffffe097          	auipc	ra,0xffffe
    80003054:	c90080e7          	jalr	-880(ra) # 80000ce0 <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80003058:	0023c797          	auipc	a5,0x23c
    8000305c:	74078793          	addi	a5,a5,1856 # 8023f798 <bcache+0x8000>
    80003060:	0023d717          	auipc	a4,0x23d
    80003064:	9a070713          	addi	a4,a4,-1632 # 8023fa00 <bcache+0x8268>
    80003068:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    8000306c:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80003070:	00234497          	auipc	s1,0x234
    80003074:	74048493          	addi	s1,s1,1856 # 802377b0 <bcache+0x18>
    b->next = bcache.head.next;
    80003078:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    8000307a:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    8000307c:	00005a17          	auipc	s4,0x5
    80003080:	49ca0a13          	addi	s4,s4,1180 # 80008518 <syscalls+0xb8>
    b->next = bcache.head.next;
    80003084:	2b893783          	ld	a5,696(s2)
    80003088:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    8000308a:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    8000308e:	85d2                	mv	a1,s4
    80003090:	01048513          	addi	a0,s1,16
    80003094:	00001097          	auipc	ra,0x1
    80003098:	4b0080e7          	jalr	1200(ra) # 80004544 <initsleeplock>
    bcache.head.next->prev = b;
    8000309c:	2b893783          	ld	a5,696(s2)
    800030a0:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    800030a2:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    800030a6:	45848493          	addi	s1,s1,1112
    800030aa:	fd349de3          	bne	s1,s3,80003084 <binit+0x54>
  }
}
    800030ae:	70a2                	ld	ra,40(sp)
    800030b0:	7402                	ld	s0,32(sp)
    800030b2:	64e2                	ld	s1,24(sp)
    800030b4:	6942                	ld	s2,16(sp)
    800030b6:	69a2                	ld	s3,8(sp)
    800030b8:	6a02                	ld	s4,0(sp)
    800030ba:	6145                	addi	sp,sp,48
    800030bc:	8082                	ret

00000000800030be <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    800030be:	7179                	addi	sp,sp,-48
    800030c0:	f406                	sd	ra,40(sp)
    800030c2:	f022                	sd	s0,32(sp)
    800030c4:	ec26                	sd	s1,24(sp)
    800030c6:	e84a                	sd	s2,16(sp)
    800030c8:	e44e                	sd	s3,8(sp)
    800030ca:	1800                	addi	s0,sp,48
    800030cc:	89aa                	mv	s3,a0
    800030ce:	892e                	mv	s2,a1
  acquire(&bcache.lock);
    800030d0:	00234517          	auipc	a0,0x234
    800030d4:	6c850513          	addi	a0,a0,1736 # 80237798 <bcache>
    800030d8:	ffffe097          	auipc	ra,0xffffe
    800030dc:	c98080e7          	jalr	-872(ra) # 80000d70 <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    800030e0:	0023d497          	auipc	s1,0x23d
    800030e4:	9704b483          	ld	s1,-1680(s1) # 8023fa50 <bcache+0x82b8>
    800030e8:	0023d797          	auipc	a5,0x23d
    800030ec:	91878793          	addi	a5,a5,-1768 # 8023fa00 <bcache+0x8268>
    800030f0:	02f48f63          	beq	s1,a5,8000312e <bread+0x70>
    800030f4:	873e                	mv	a4,a5
    800030f6:	a021                	j	800030fe <bread+0x40>
    800030f8:	68a4                	ld	s1,80(s1)
    800030fa:	02e48a63          	beq	s1,a4,8000312e <bread+0x70>
    if(b->dev == dev && b->blockno == blockno){
    800030fe:	449c                	lw	a5,8(s1)
    80003100:	ff379ce3          	bne	a5,s3,800030f8 <bread+0x3a>
    80003104:	44dc                	lw	a5,12(s1)
    80003106:	ff2799e3          	bne	a5,s2,800030f8 <bread+0x3a>
      b->refcnt++;
    8000310a:	40bc                	lw	a5,64(s1)
    8000310c:	2785                	addiw	a5,a5,1
    8000310e:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80003110:	00234517          	auipc	a0,0x234
    80003114:	68850513          	addi	a0,a0,1672 # 80237798 <bcache>
    80003118:	ffffe097          	auipc	ra,0xffffe
    8000311c:	d0c080e7          	jalr	-756(ra) # 80000e24 <release>
      acquiresleep(&b->lock);
    80003120:	01048513          	addi	a0,s1,16
    80003124:	00001097          	auipc	ra,0x1
    80003128:	45a080e7          	jalr	1114(ra) # 8000457e <acquiresleep>
      return b;
    8000312c:	a8b9                	j	8000318a <bread+0xcc>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    8000312e:	0023d497          	auipc	s1,0x23d
    80003132:	91a4b483          	ld	s1,-1766(s1) # 8023fa48 <bcache+0x82b0>
    80003136:	0023d797          	auipc	a5,0x23d
    8000313a:	8ca78793          	addi	a5,a5,-1846 # 8023fa00 <bcache+0x8268>
    8000313e:	00f48863          	beq	s1,a5,8000314e <bread+0x90>
    80003142:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80003144:	40bc                	lw	a5,64(s1)
    80003146:	cf81                	beqz	a5,8000315e <bread+0xa0>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80003148:	64a4                	ld	s1,72(s1)
    8000314a:	fee49de3          	bne	s1,a4,80003144 <bread+0x86>
  panic("bget: no buffers");
    8000314e:	00005517          	auipc	a0,0x5
    80003152:	3d250513          	addi	a0,a0,978 # 80008520 <syscalls+0xc0>
    80003156:	ffffd097          	auipc	ra,0xffffd
    8000315a:	3f2080e7          	jalr	1010(ra) # 80000548 <panic>
      b->dev = dev;
    8000315e:	0134a423          	sw	s3,8(s1)
      b->blockno = blockno;
    80003162:	0124a623          	sw	s2,12(s1)
      b->valid = 0;
    80003166:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    8000316a:	4785                	li	a5,1
    8000316c:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    8000316e:	00234517          	auipc	a0,0x234
    80003172:	62a50513          	addi	a0,a0,1578 # 80237798 <bcache>
    80003176:	ffffe097          	auipc	ra,0xffffe
    8000317a:	cae080e7          	jalr	-850(ra) # 80000e24 <release>
      acquiresleep(&b->lock);
    8000317e:	01048513          	addi	a0,s1,16
    80003182:	00001097          	auipc	ra,0x1
    80003186:	3fc080e7          	jalr	1020(ra) # 8000457e <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    8000318a:	409c                	lw	a5,0(s1)
    8000318c:	cb89                	beqz	a5,8000319e <bread+0xe0>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    8000318e:	8526                	mv	a0,s1
    80003190:	70a2                	ld	ra,40(sp)
    80003192:	7402                	ld	s0,32(sp)
    80003194:	64e2                	ld	s1,24(sp)
    80003196:	6942                	ld	s2,16(sp)
    80003198:	69a2                	ld	s3,8(sp)
    8000319a:	6145                	addi	sp,sp,48
    8000319c:	8082                	ret
    virtio_disk_rw(b, 0);
    8000319e:	4581                	li	a1,0
    800031a0:	8526                	mv	a0,s1
    800031a2:	00003097          	auipc	ra,0x3
    800031a6:	f3a080e7          	jalr	-198(ra) # 800060dc <virtio_disk_rw>
    b->valid = 1;
    800031aa:	4785                	li	a5,1
    800031ac:	c09c                	sw	a5,0(s1)
  return b;
    800031ae:	b7c5                	j	8000318e <bread+0xd0>

00000000800031b0 <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    800031b0:	1101                	addi	sp,sp,-32
    800031b2:	ec06                	sd	ra,24(sp)
    800031b4:	e822                	sd	s0,16(sp)
    800031b6:	e426                	sd	s1,8(sp)
    800031b8:	1000                	addi	s0,sp,32
    800031ba:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    800031bc:	0541                	addi	a0,a0,16
    800031be:	00001097          	auipc	ra,0x1
    800031c2:	45a080e7          	jalr	1114(ra) # 80004618 <holdingsleep>
    800031c6:	cd01                	beqz	a0,800031de <bwrite+0x2e>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    800031c8:	4585                	li	a1,1
    800031ca:	8526                	mv	a0,s1
    800031cc:	00003097          	auipc	ra,0x3
    800031d0:	f10080e7          	jalr	-240(ra) # 800060dc <virtio_disk_rw>
}
    800031d4:	60e2                	ld	ra,24(sp)
    800031d6:	6442                	ld	s0,16(sp)
    800031d8:	64a2                	ld	s1,8(sp)
    800031da:	6105                	addi	sp,sp,32
    800031dc:	8082                	ret
    panic("bwrite");
    800031de:	00005517          	auipc	a0,0x5
    800031e2:	35a50513          	addi	a0,a0,858 # 80008538 <syscalls+0xd8>
    800031e6:	ffffd097          	auipc	ra,0xffffd
    800031ea:	362080e7          	jalr	866(ra) # 80000548 <panic>

00000000800031ee <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    800031ee:	1101                	addi	sp,sp,-32
    800031f0:	ec06                	sd	ra,24(sp)
    800031f2:	e822                	sd	s0,16(sp)
    800031f4:	e426                	sd	s1,8(sp)
    800031f6:	e04a                	sd	s2,0(sp)
    800031f8:	1000                	addi	s0,sp,32
    800031fa:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    800031fc:	01050913          	addi	s2,a0,16
    80003200:	854a                	mv	a0,s2
    80003202:	00001097          	auipc	ra,0x1
    80003206:	416080e7          	jalr	1046(ra) # 80004618 <holdingsleep>
    8000320a:	c92d                	beqz	a0,8000327c <brelse+0x8e>
    panic("brelse");

  releasesleep(&b->lock);
    8000320c:	854a                	mv	a0,s2
    8000320e:	00001097          	auipc	ra,0x1
    80003212:	3c6080e7          	jalr	966(ra) # 800045d4 <releasesleep>

  acquire(&bcache.lock);
    80003216:	00234517          	auipc	a0,0x234
    8000321a:	58250513          	addi	a0,a0,1410 # 80237798 <bcache>
    8000321e:	ffffe097          	auipc	ra,0xffffe
    80003222:	b52080e7          	jalr	-1198(ra) # 80000d70 <acquire>
  b->refcnt--;
    80003226:	40bc                	lw	a5,64(s1)
    80003228:	37fd                	addiw	a5,a5,-1
    8000322a:	0007871b          	sext.w	a4,a5
    8000322e:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80003230:	eb05                	bnez	a4,80003260 <brelse+0x72>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80003232:	68bc                	ld	a5,80(s1)
    80003234:	64b8                	ld	a4,72(s1)
    80003236:	e7b8                	sd	a4,72(a5)
    b->prev->next = b->next;
    80003238:	64bc                	ld	a5,72(s1)
    8000323a:	68b8                	ld	a4,80(s1)
    8000323c:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    8000323e:	0023c797          	auipc	a5,0x23c
    80003242:	55a78793          	addi	a5,a5,1370 # 8023f798 <bcache+0x8000>
    80003246:	2b87b703          	ld	a4,696(a5)
    8000324a:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    8000324c:	0023c717          	auipc	a4,0x23c
    80003250:	7b470713          	addi	a4,a4,1972 # 8023fa00 <bcache+0x8268>
    80003254:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80003256:	2b87b703          	ld	a4,696(a5)
    8000325a:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    8000325c:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80003260:	00234517          	auipc	a0,0x234
    80003264:	53850513          	addi	a0,a0,1336 # 80237798 <bcache>
    80003268:	ffffe097          	auipc	ra,0xffffe
    8000326c:	bbc080e7          	jalr	-1092(ra) # 80000e24 <release>
}
    80003270:	60e2                	ld	ra,24(sp)
    80003272:	6442                	ld	s0,16(sp)
    80003274:	64a2                	ld	s1,8(sp)
    80003276:	6902                	ld	s2,0(sp)
    80003278:	6105                	addi	sp,sp,32
    8000327a:	8082                	ret
    panic("brelse");
    8000327c:	00005517          	auipc	a0,0x5
    80003280:	2c450513          	addi	a0,a0,708 # 80008540 <syscalls+0xe0>
    80003284:	ffffd097          	auipc	ra,0xffffd
    80003288:	2c4080e7          	jalr	708(ra) # 80000548 <panic>

000000008000328c <bpin>:

void
bpin(struct buf *b) {
    8000328c:	1101                	addi	sp,sp,-32
    8000328e:	ec06                	sd	ra,24(sp)
    80003290:	e822                	sd	s0,16(sp)
    80003292:	e426                	sd	s1,8(sp)
    80003294:	1000                	addi	s0,sp,32
    80003296:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003298:	00234517          	auipc	a0,0x234
    8000329c:	50050513          	addi	a0,a0,1280 # 80237798 <bcache>
    800032a0:	ffffe097          	auipc	ra,0xffffe
    800032a4:	ad0080e7          	jalr	-1328(ra) # 80000d70 <acquire>
  b->refcnt++;
    800032a8:	40bc                	lw	a5,64(s1)
    800032aa:	2785                	addiw	a5,a5,1
    800032ac:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800032ae:	00234517          	auipc	a0,0x234
    800032b2:	4ea50513          	addi	a0,a0,1258 # 80237798 <bcache>
    800032b6:	ffffe097          	auipc	ra,0xffffe
    800032ba:	b6e080e7          	jalr	-1170(ra) # 80000e24 <release>
}
    800032be:	60e2                	ld	ra,24(sp)
    800032c0:	6442                	ld	s0,16(sp)
    800032c2:	64a2                	ld	s1,8(sp)
    800032c4:	6105                	addi	sp,sp,32
    800032c6:	8082                	ret

00000000800032c8 <bunpin>:

void
bunpin(struct buf *b) {
    800032c8:	1101                	addi	sp,sp,-32
    800032ca:	ec06                	sd	ra,24(sp)
    800032cc:	e822                	sd	s0,16(sp)
    800032ce:	e426                	sd	s1,8(sp)
    800032d0:	1000                	addi	s0,sp,32
    800032d2:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800032d4:	00234517          	auipc	a0,0x234
    800032d8:	4c450513          	addi	a0,a0,1220 # 80237798 <bcache>
    800032dc:	ffffe097          	auipc	ra,0xffffe
    800032e0:	a94080e7          	jalr	-1388(ra) # 80000d70 <acquire>
  b->refcnt--;
    800032e4:	40bc                	lw	a5,64(s1)
    800032e6:	37fd                	addiw	a5,a5,-1
    800032e8:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800032ea:	00234517          	auipc	a0,0x234
    800032ee:	4ae50513          	addi	a0,a0,1198 # 80237798 <bcache>
    800032f2:	ffffe097          	auipc	ra,0xffffe
    800032f6:	b32080e7          	jalr	-1230(ra) # 80000e24 <release>
}
    800032fa:	60e2                	ld	ra,24(sp)
    800032fc:	6442                	ld	s0,16(sp)
    800032fe:	64a2                	ld	s1,8(sp)
    80003300:	6105                	addi	sp,sp,32
    80003302:	8082                	ret

0000000080003304 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80003304:	1101                	addi	sp,sp,-32
    80003306:	ec06                	sd	ra,24(sp)
    80003308:	e822                	sd	s0,16(sp)
    8000330a:	e426                	sd	s1,8(sp)
    8000330c:	e04a                	sd	s2,0(sp)
    8000330e:	1000                	addi	s0,sp,32
    80003310:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80003312:	00d5d59b          	srliw	a1,a1,0xd
    80003316:	0023d797          	auipc	a5,0x23d
    8000331a:	b5e7a783          	lw	a5,-1186(a5) # 8023fe74 <sb+0x1c>
    8000331e:	9dbd                	addw	a1,a1,a5
    80003320:	00000097          	auipc	ra,0x0
    80003324:	d9e080e7          	jalr	-610(ra) # 800030be <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80003328:	0074f713          	andi	a4,s1,7
    8000332c:	4785                	li	a5,1
    8000332e:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    80003332:	14ce                	slli	s1,s1,0x33
    80003334:	90d9                	srli	s1,s1,0x36
    80003336:	00950733          	add	a4,a0,s1
    8000333a:	05874703          	lbu	a4,88(a4)
    8000333e:	00e7f6b3          	and	a3,a5,a4
    80003342:	c69d                	beqz	a3,80003370 <bfree+0x6c>
    80003344:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80003346:	94aa                	add	s1,s1,a0
    80003348:	fff7c793          	not	a5,a5
    8000334c:	8ff9                	and	a5,a5,a4
    8000334e:	04f48c23          	sb	a5,88(s1)
  log_write(bp);
    80003352:	00001097          	auipc	ra,0x1
    80003356:	104080e7          	jalr	260(ra) # 80004456 <log_write>
  brelse(bp);
    8000335a:	854a                	mv	a0,s2
    8000335c:	00000097          	auipc	ra,0x0
    80003360:	e92080e7          	jalr	-366(ra) # 800031ee <brelse>
}
    80003364:	60e2                	ld	ra,24(sp)
    80003366:	6442                	ld	s0,16(sp)
    80003368:	64a2                	ld	s1,8(sp)
    8000336a:	6902                	ld	s2,0(sp)
    8000336c:	6105                	addi	sp,sp,32
    8000336e:	8082                	ret
    panic("freeing free block");
    80003370:	00005517          	auipc	a0,0x5
    80003374:	1d850513          	addi	a0,a0,472 # 80008548 <syscalls+0xe8>
    80003378:	ffffd097          	auipc	ra,0xffffd
    8000337c:	1d0080e7          	jalr	464(ra) # 80000548 <panic>

0000000080003380 <balloc>:
{
    80003380:	711d                	addi	sp,sp,-96
    80003382:	ec86                	sd	ra,88(sp)
    80003384:	e8a2                	sd	s0,80(sp)
    80003386:	e4a6                	sd	s1,72(sp)
    80003388:	e0ca                	sd	s2,64(sp)
    8000338a:	fc4e                	sd	s3,56(sp)
    8000338c:	f852                	sd	s4,48(sp)
    8000338e:	f456                	sd	s5,40(sp)
    80003390:	f05a                	sd	s6,32(sp)
    80003392:	ec5e                	sd	s7,24(sp)
    80003394:	e862                	sd	s8,16(sp)
    80003396:	e466                	sd	s9,8(sp)
    80003398:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    8000339a:	0023d797          	auipc	a5,0x23d
    8000339e:	ac27a783          	lw	a5,-1342(a5) # 8023fe5c <sb+0x4>
    800033a2:	cbd1                	beqz	a5,80003436 <balloc+0xb6>
    800033a4:	8baa                	mv	s7,a0
    800033a6:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    800033a8:	0023db17          	auipc	s6,0x23d
    800033ac:	ab0b0b13          	addi	s6,s6,-1360 # 8023fe58 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800033b0:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    800033b2:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800033b4:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    800033b6:	6c89                	lui	s9,0x2
    800033b8:	a831                	j	800033d4 <balloc+0x54>
    brelse(bp);
    800033ba:	854a                	mv	a0,s2
    800033bc:	00000097          	auipc	ra,0x0
    800033c0:	e32080e7          	jalr	-462(ra) # 800031ee <brelse>
  for(b = 0; b < sb.size; b += BPB){
    800033c4:	015c87bb          	addw	a5,s9,s5
    800033c8:	00078a9b          	sext.w	s5,a5
    800033cc:	004b2703          	lw	a4,4(s6)
    800033d0:	06eaf363          	bgeu	s5,a4,80003436 <balloc+0xb6>
    bp = bread(dev, BBLOCK(b, sb));
    800033d4:	41fad79b          	sraiw	a5,s5,0x1f
    800033d8:	0137d79b          	srliw	a5,a5,0x13
    800033dc:	015787bb          	addw	a5,a5,s5
    800033e0:	40d7d79b          	sraiw	a5,a5,0xd
    800033e4:	01cb2583          	lw	a1,28(s6)
    800033e8:	9dbd                	addw	a1,a1,a5
    800033ea:	855e                	mv	a0,s7
    800033ec:	00000097          	auipc	ra,0x0
    800033f0:	cd2080e7          	jalr	-814(ra) # 800030be <bread>
    800033f4:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800033f6:	004b2503          	lw	a0,4(s6)
    800033fa:	000a849b          	sext.w	s1,s5
    800033fe:	8662                	mv	a2,s8
    80003400:	faa4fde3          	bgeu	s1,a0,800033ba <balloc+0x3a>
      m = 1 << (bi % 8);
    80003404:	41f6579b          	sraiw	a5,a2,0x1f
    80003408:	01d7d69b          	srliw	a3,a5,0x1d
    8000340c:	00c6873b          	addw	a4,a3,a2
    80003410:	00777793          	andi	a5,a4,7
    80003414:	9f95                	subw	a5,a5,a3
    80003416:	00f997bb          	sllw	a5,s3,a5
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    8000341a:	4037571b          	sraiw	a4,a4,0x3
    8000341e:	00e906b3          	add	a3,s2,a4
    80003422:	0586c683          	lbu	a3,88(a3)
    80003426:	00d7f5b3          	and	a1,a5,a3
    8000342a:	cd91                	beqz	a1,80003446 <balloc+0xc6>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000342c:	2605                	addiw	a2,a2,1
    8000342e:	2485                	addiw	s1,s1,1
    80003430:	fd4618e3          	bne	a2,s4,80003400 <balloc+0x80>
    80003434:	b759                	j	800033ba <balloc+0x3a>
  panic("balloc: out of blocks");
    80003436:	00005517          	auipc	a0,0x5
    8000343a:	12a50513          	addi	a0,a0,298 # 80008560 <syscalls+0x100>
    8000343e:	ffffd097          	auipc	ra,0xffffd
    80003442:	10a080e7          	jalr	266(ra) # 80000548 <panic>
        bp->data[bi/8] |= m;  // Mark block in use.
    80003446:	974a                	add	a4,a4,s2
    80003448:	8fd5                	or	a5,a5,a3
    8000344a:	04f70c23          	sb	a5,88(a4)
        log_write(bp);
    8000344e:	854a                	mv	a0,s2
    80003450:	00001097          	auipc	ra,0x1
    80003454:	006080e7          	jalr	6(ra) # 80004456 <log_write>
        brelse(bp);
    80003458:	854a                	mv	a0,s2
    8000345a:	00000097          	auipc	ra,0x0
    8000345e:	d94080e7          	jalr	-620(ra) # 800031ee <brelse>
  bp = bread(dev, bno);
    80003462:	85a6                	mv	a1,s1
    80003464:	855e                	mv	a0,s7
    80003466:	00000097          	auipc	ra,0x0
    8000346a:	c58080e7          	jalr	-936(ra) # 800030be <bread>
    8000346e:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80003470:	40000613          	li	a2,1024
    80003474:	4581                	li	a1,0
    80003476:	05850513          	addi	a0,a0,88
    8000347a:	ffffe097          	auipc	ra,0xffffe
    8000347e:	9f2080e7          	jalr	-1550(ra) # 80000e6c <memset>
  log_write(bp);
    80003482:	854a                	mv	a0,s2
    80003484:	00001097          	auipc	ra,0x1
    80003488:	fd2080e7          	jalr	-46(ra) # 80004456 <log_write>
  brelse(bp);
    8000348c:	854a                	mv	a0,s2
    8000348e:	00000097          	auipc	ra,0x0
    80003492:	d60080e7          	jalr	-672(ra) # 800031ee <brelse>
}
    80003496:	8526                	mv	a0,s1
    80003498:	60e6                	ld	ra,88(sp)
    8000349a:	6446                	ld	s0,80(sp)
    8000349c:	64a6                	ld	s1,72(sp)
    8000349e:	6906                	ld	s2,64(sp)
    800034a0:	79e2                	ld	s3,56(sp)
    800034a2:	7a42                	ld	s4,48(sp)
    800034a4:	7aa2                	ld	s5,40(sp)
    800034a6:	7b02                	ld	s6,32(sp)
    800034a8:	6be2                	ld	s7,24(sp)
    800034aa:	6c42                	ld	s8,16(sp)
    800034ac:	6ca2                	ld	s9,8(sp)
    800034ae:	6125                	addi	sp,sp,96
    800034b0:	8082                	ret

00000000800034b2 <bmap>:

// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
static uint
bmap(struct inode *ip, uint bn)
{
    800034b2:	7179                	addi	sp,sp,-48
    800034b4:	f406                	sd	ra,40(sp)
    800034b6:	f022                	sd	s0,32(sp)
    800034b8:	ec26                	sd	s1,24(sp)
    800034ba:	e84a                	sd	s2,16(sp)
    800034bc:	e44e                	sd	s3,8(sp)
    800034be:	e052                	sd	s4,0(sp)
    800034c0:	1800                	addi	s0,sp,48
    800034c2:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    800034c4:	47ad                	li	a5,11
    800034c6:	04b7fe63          	bgeu	a5,a1,80003522 <bmap+0x70>
    if((addr = ip->addrs[bn]) == 0)
      ip->addrs[bn] = addr = balloc(ip->dev);
    return addr;
  }
  bn -= NDIRECT;
    800034ca:	ff45849b          	addiw	s1,a1,-12
    800034ce:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    800034d2:	0ff00793          	li	a5,255
    800034d6:	0ae7e363          	bltu	a5,a4,8000357c <bmap+0xca>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0)
    800034da:	08052583          	lw	a1,128(a0)
    800034de:	c5ad                	beqz	a1,80003548 <bmap+0x96>
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
    bp = bread(ip->dev, addr);
    800034e0:	00092503          	lw	a0,0(s2)
    800034e4:	00000097          	auipc	ra,0x0
    800034e8:	bda080e7          	jalr	-1062(ra) # 800030be <bread>
    800034ec:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    800034ee:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    800034f2:	02049593          	slli	a1,s1,0x20
    800034f6:	9181                	srli	a1,a1,0x20
    800034f8:	058a                	slli	a1,a1,0x2
    800034fa:	00b784b3          	add	s1,a5,a1
    800034fe:	0004a983          	lw	s3,0(s1)
    80003502:	04098d63          	beqz	s3,8000355c <bmap+0xaa>
      a[bn] = addr = balloc(ip->dev);
      log_write(bp);
    }
    brelse(bp);
    80003506:	8552                	mv	a0,s4
    80003508:	00000097          	auipc	ra,0x0
    8000350c:	ce6080e7          	jalr	-794(ra) # 800031ee <brelse>
    return addr;
  }

  panic("bmap: out of range");
}
    80003510:	854e                	mv	a0,s3
    80003512:	70a2                	ld	ra,40(sp)
    80003514:	7402                	ld	s0,32(sp)
    80003516:	64e2                	ld	s1,24(sp)
    80003518:	6942                	ld	s2,16(sp)
    8000351a:	69a2                	ld	s3,8(sp)
    8000351c:	6a02                	ld	s4,0(sp)
    8000351e:	6145                	addi	sp,sp,48
    80003520:	8082                	ret
    if((addr = ip->addrs[bn]) == 0)
    80003522:	02059493          	slli	s1,a1,0x20
    80003526:	9081                	srli	s1,s1,0x20
    80003528:	048a                	slli	s1,s1,0x2
    8000352a:	94aa                	add	s1,s1,a0
    8000352c:	0504a983          	lw	s3,80(s1)
    80003530:	fe0990e3          	bnez	s3,80003510 <bmap+0x5e>
      ip->addrs[bn] = addr = balloc(ip->dev);
    80003534:	4108                	lw	a0,0(a0)
    80003536:	00000097          	auipc	ra,0x0
    8000353a:	e4a080e7          	jalr	-438(ra) # 80003380 <balloc>
    8000353e:	0005099b          	sext.w	s3,a0
    80003542:	0534a823          	sw	s3,80(s1)
    80003546:	b7e9                	j	80003510 <bmap+0x5e>
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
    80003548:	4108                	lw	a0,0(a0)
    8000354a:	00000097          	auipc	ra,0x0
    8000354e:	e36080e7          	jalr	-458(ra) # 80003380 <balloc>
    80003552:	0005059b          	sext.w	a1,a0
    80003556:	08b92023          	sw	a1,128(s2)
    8000355a:	b759                	j	800034e0 <bmap+0x2e>
      a[bn] = addr = balloc(ip->dev);
    8000355c:	00092503          	lw	a0,0(s2)
    80003560:	00000097          	auipc	ra,0x0
    80003564:	e20080e7          	jalr	-480(ra) # 80003380 <balloc>
    80003568:	0005099b          	sext.w	s3,a0
    8000356c:	0134a023          	sw	s3,0(s1)
      log_write(bp);
    80003570:	8552                	mv	a0,s4
    80003572:	00001097          	auipc	ra,0x1
    80003576:	ee4080e7          	jalr	-284(ra) # 80004456 <log_write>
    8000357a:	b771                	j	80003506 <bmap+0x54>
  panic("bmap: out of range");
    8000357c:	00005517          	auipc	a0,0x5
    80003580:	ffc50513          	addi	a0,a0,-4 # 80008578 <syscalls+0x118>
    80003584:	ffffd097          	auipc	ra,0xffffd
    80003588:	fc4080e7          	jalr	-60(ra) # 80000548 <panic>

000000008000358c <iget>:
{
    8000358c:	7179                	addi	sp,sp,-48
    8000358e:	f406                	sd	ra,40(sp)
    80003590:	f022                	sd	s0,32(sp)
    80003592:	ec26                	sd	s1,24(sp)
    80003594:	e84a                	sd	s2,16(sp)
    80003596:	e44e                	sd	s3,8(sp)
    80003598:	e052                	sd	s4,0(sp)
    8000359a:	1800                	addi	s0,sp,48
    8000359c:	89aa                	mv	s3,a0
    8000359e:	8a2e                	mv	s4,a1
  acquire(&icache.lock);
    800035a0:	0023d517          	auipc	a0,0x23d
    800035a4:	8d850513          	addi	a0,a0,-1832 # 8023fe78 <icache>
    800035a8:	ffffd097          	auipc	ra,0xffffd
    800035ac:	7c8080e7          	jalr	1992(ra) # 80000d70 <acquire>
  empty = 0;
    800035b0:	4901                	li	s2,0
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
    800035b2:	0023d497          	auipc	s1,0x23d
    800035b6:	8de48493          	addi	s1,s1,-1826 # 8023fe90 <icache+0x18>
    800035ba:	0023e697          	auipc	a3,0x23e
    800035be:	36668693          	addi	a3,a3,870 # 80241920 <log>
    800035c2:	a039                	j	800035d0 <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800035c4:	02090b63          	beqz	s2,800035fa <iget+0x6e>
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
    800035c8:	08848493          	addi	s1,s1,136
    800035cc:	02d48a63          	beq	s1,a3,80003600 <iget+0x74>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    800035d0:	449c                	lw	a5,8(s1)
    800035d2:	fef059e3          	blez	a5,800035c4 <iget+0x38>
    800035d6:	4098                	lw	a4,0(s1)
    800035d8:	ff3716e3          	bne	a4,s3,800035c4 <iget+0x38>
    800035dc:	40d8                	lw	a4,4(s1)
    800035de:	ff4713e3          	bne	a4,s4,800035c4 <iget+0x38>
      ip->ref++;
    800035e2:	2785                	addiw	a5,a5,1
    800035e4:	c49c                	sw	a5,8(s1)
      release(&icache.lock);
    800035e6:	0023d517          	auipc	a0,0x23d
    800035ea:	89250513          	addi	a0,a0,-1902 # 8023fe78 <icache>
    800035ee:	ffffe097          	auipc	ra,0xffffe
    800035f2:	836080e7          	jalr	-1994(ra) # 80000e24 <release>
      return ip;
    800035f6:	8926                	mv	s2,s1
    800035f8:	a03d                	j	80003626 <iget+0x9a>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800035fa:	f7f9                	bnez	a5,800035c8 <iget+0x3c>
    800035fc:	8926                	mv	s2,s1
    800035fe:	b7e9                	j	800035c8 <iget+0x3c>
  if(empty == 0)
    80003600:	02090c63          	beqz	s2,80003638 <iget+0xac>
  ip->dev = dev;
    80003604:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80003608:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    8000360c:	4785                	li	a5,1
    8000360e:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    80003612:	04092023          	sw	zero,64(s2)
  release(&icache.lock);
    80003616:	0023d517          	auipc	a0,0x23d
    8000361a:	86250513          	addi	a0,a0,-1950 # 8023fe78 <icache>
    8000361e:	ffffe097          	auipc	ra,0xffffe
    80003622:	806080e7          	jalr	-2042(ra) # 80000e24 <release>
}
    80003626:	854a                	mv	a0,s2
    80003628:	70a2                	ld	ra,40(sp)
    8000362a:	7402                	ld	s0,32(sp)
    8000362c:	64e2                	ld	s1,24(sp)
    8000362e:	6942                	ld	s2,16(sp)
    80003630:	69a2                	ld	s3,8(sp)
    80003632:	6a02                	ld	s4,0(sp)
    80003634:	6145                	addi	sp,sp,48
    80003636:	8082                	ret
    panic("iget: no inodes");
    80003638:	00005517          	auipc	a0,0x5
    8000363c:	f5850513          	addi	a0,a0,-168 # 80008590 <syscalls+0x130>
    80003640:	ffffd097          	auipc	ra,0xffffd
    80003644:	f08080e7          	jalr	-248(ra) # 80000548 <panic>

0000000080003648 <fsinit>:
fsinit(int dev) {
    80003648:	7179                	addi	sp,sp,-48
    8000364a:	f406                	sd	ra,40(sp)
    8000364c:	f022                	sd	s0,32(sp)
    8000364e:	ec26                	sd	s1,24(sp)
    80003650:	e84a                	sd	s2,16(sp)
    80003652:	e44e                	sd	s3,8(sp)
    80003654:	1800                	addi	s0,sp,48
    80003656:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80003658:	4585                	li	a1,1
    8000365a:	00000097          	auipc	ra,0x0
    8000365e:	a64080e7          	jalr	-1436(ra) # 800030be <bread>
    80003662:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80003664:	0023c997          	auipc	s3,0x23c
    80003668:	7f498993          	addi	s3,s3,2036 # 8023fe58 <sb>
    8000366c:	02000613          	li	a2,32
    80003670:	05850593          	addi	a1,a0,88
    80003674:	854e                	mv	a0,s3
    80003676:	ffffe097          	auipc	ra,0xffffe
    8000367a:	856080e7          	jalr	-1962(ra) # 80000ecc <memmove>
  brelse(bp);
    8000367e:	8526                	mv	a0,s1
    80003680:	00000097          	auipc	ra,0x0
    80003684:	b6e080e7          	jalr	-1170(ra) # 800031ee <brelse>
  if(sb.magic != FSMAGIC)
    80003688:	0009a703          	lw	a4,0(s3)
    8000368c:	102037b7          	lui	a5,0x10203
    80003690:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003694:	02f71263          	bne	a4,a5,800036b8 <fsinit+0x70>
  initlog(dev, &sb);
    80003698:	0023c597          	auipc	a1,0x23c
    8000369c:	7c058593          	addi	a1,a1,1984 # 8023fe58 <sb>
    800036a0:	854a                	mv	a0,s2
    800036a2:	00001097          	auipc	ra,0x1
    800036a6:	b3c080e7          	jalr	-1220(ra) # 800041de <initlog>
}
    800036aa:	70a2                	ld	ra,40(sp)
    800036ac:	7402                	ld	s0,32(sp)
    800036ae:	64e2                	ld	s1,24(sp)
    800036b0:	6942                	ld	s2,16(sp)
    800036b2:	69a2                	ld	s3,8(sp)
    800036b4:	6145                	addi	sp,sp,48
    800036b6:	8082                	ret
    panic("invalid file system");
    800036b8:	00005517          	auipc	a0,0x5
    800036bc:	ee850513          	addi	a0,a0,-280 # 800085a0 <syscalls+0x140>
    800036c0:	ffffd097          	auipc	ra,0xffffd
    800036c4:	e88080e7          	jalr	-376(ra) # 80000548 <panic>

00000000800036c8 <iinit>:
{
    800036c8:	7179                	addi	sp,sp,-48
    800036ca:	f406                	sd	ra,40(sp)
    800036cc:	f022                	sd	s0,32(sp)
    800036ce:	ec26                	sd	s1,24(sp)
    800036d0:	e84a                	sd	s2,16(sp)
    800036d2:	e44e                	sd	s3,8(sp)
    800036d4:	1800                	addi	s0,sp,48
  initlock(&icache.lock, "icache");
    800036d6:	00005597          	auipc	a1,0x5
    800036da:	ee258593          	addi	a1,a1,-286 # 800085b8 <syscalls+0x158>
    800036de:	0023c517          	auipc	a0,0x23c
    800036e2:	79a50513          	addi	a0,a0,1946 # 8023fe78 <icache>
    800036e6:	ffffd097          	auipc	ra,0xffffd
    800036ea:	5fa080e7          	jalr	1530(ra) # 80000ce0 <initlock>
  for(i = 0; i < NINODE; i++) {
    800036ee:	0023c497          	auipc	s1,0x23c
    800036f2:	7b248493          	addi	s1,s1,1970 # 8023fea0 <icache+0x28>
    800036f6:	0023e997          	auipc	s3,0x23e
    800036fa:	23a98993          	addi	s3,s3,570 # 80241930 <log+0x10>
    initsleeplock(&icache.inode[i].lock, "inode");
    800036fe:	00005917          	auipc	s2,0x5
    80003702:	ec290913          	addi	s2,s2,-318 # 800085c0 <syscalls+0x160>
    80003706:	85ca                	mv	a1,s2
    80003708:	8526                	mv	a0,s1
    8000370a:	00001097          	auipc	ra,0x1
    8000370e:	e3a080e7          	jalr	-454(ra) # 80004544 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    80003712:	08848493          	addi	s1,s1,136
    80003716:	ff3498e3          	bne	s1,s3,80003706 <iinit+0x3e>
}
    8000371a:	70a2                	ld	ra,40(sp)
    8000371c:	7402                	ld	s0,32(sp)
    8000371e:	64e2                	ld	s1,24(sp)
    80003720:	6942                	ld	s2,16(sp)
    80003722:	69a2                	ld	s3,8(sp)
    80003724:	6145                	addi	sp,sp,48
    80003726:	8082                	ret

0000000080003728 <ialloc>:
{
    80003728:	715d                	addi	sp,sp,-80
    8000372a:	e486                	sd	ra,72(sp)
    8000372c:	e0a2                	sd	s0,64(sp)
    8000372e:	fc26                	sd	s1,56(sp)
    80003730:	f84a                	sd	s2,48(sp)
    80003732:	f44e                	sd	s3,40(sp)
    80003734:	f052                	sd	s4,32(sp)
    80003736:	ec56                	sd	s5,24(sp)
    80003738:	e85a                	sd	s6,16(sp)
    8000373a:	e45e                	sd	s7,8(sp)
    8000373c:	0880                	addi	s0,sp,80
  for(inum = 1; inum < sb.ninodes; inum++){
    8000373e:	0023c717          	auipc	a4,0x23c
    80003742:	72672703          	lw	a4,1830(a4) # 8023fe64 <sb+0xc>
    80003746:	4785                	li	a5,1
    80003748:	04e7fa63          	bgeu	a5,a4,8000379c <ialloc+0x74>
    8000374c:	8aaa                	mv	s5,a0
    8000374e:	8bae                	mv	s7,a1
    80003750:	4485                	li	s1,1
    bp = bread(dev, IBLOCK(inum, sb));
    80003752:	0023ca17          	auipc	s4,0x23c
    80003756:	706a0a13          	addi	s4,s4,1798 # 8023fe58 <sb>
    8000375a:	00048b1b          	sext.w	s6,s1
    8000375e:	0044d593          	srli	a1,s1,0x4
    80003762:	018a2783          	lw	a5,24(s4)
    80003766:	9dbd                	addw	a1,a1,a5
    80003768:	8556                	mv	a0,s5
    8000376a:	00000097          	auipc	ra,0x0
    8000376e:	954080e7          	jalr	-1708(ra) # 800030be <bread>
    80003772:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    80003774:	05850993          	addi	s3,a0,88
    80003778:	00f4f793          	andi	a5,s1,15
    8000377c:	079a                	slli	a5,a5,0x6
    8000377e:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    80003780:	00099783          	lh	a5,0(s3)
    80003784:	c785                	beqz	a5,800037ac <ialloc+0x84>
    brelse(bp);
    80003786:	00000097          	auipc	ra,0x0
    8000378a:	a68080e7          	jalr	-1432(ra) # 800031ee <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    8000378e:	0485                	addi	s1,s1,1
    80003790:	00ca2703          	lw	a4,12(s4)
    80003794:	0004879b          	sext.w	a5,s1
    80003798:	fce7e1e3          	bltu	a5,a4,8000375a <ialloc+0x32>
  panic("ialloc: no inodes");
    8000379c:	00005517          	auipc	a0,0x5
    800037a0:	e2c50513          	addi	a0,a0,-468 # 800085c8 <syscalls+0x168>
    800037a4:	ffffd097          	auipc	ra,0xffffd
    800037a8:	da4080e7          	jalr	-604(ra) # 80000548 <panic>
      memset(dip, 0, sizeof(*dip));
    800037ac:	04000613          	li	a2,64
    800037b0:	4581                	li	a1,0
    800037b2:	854e                	mv	a0,s3
    800037b4:	ffffd097          	auipc	ra,0xffffd
    800037b8:	6b8080e7          	jalr	1720(ra) # 80000e6c <memset>
      dip->type = type;
    800037bc:	01799023          	sh	s7,0(s3)
      log_write(bp);   // mark it allocated on the disk
    800037c0:	854a                	mv	a0,s2
    800037c2:	00001097          	auipc	ra,0x1
    800037c6:	c94080e7          	jalr	-876(ra) # 80004456 <log_write>
      brelse(bp);
    800037ca:	854a                	mv	a0,s2
    800037cc:	00000097          	auipc	ra,0x0
    800037d0:	a22080e7          	jalr	-1502(ra) # 800031ee <brelse>
      return iget(dev, inum);
    800037d4:	85da                	mv	a1,s6
    800037d6:	8556                	mv	a0,s5
    800037d8:	00000097          	auipc	ra,0x0
    800037dc:	db4080e7          	jalr	-588(ra) # 8000358c <iget>
}
    800037e0:	60a6                	ld	ra,72(sp)
    800037e2:	6406                	ld	s0,64(sp)
    800037e4:	74e2                	ld	s1,56(sp)
    800037e6:	7942                	ld	s2,48(sp)
    800037e8:	79a2                	ld	s3,40(sp)
    800037ea:	7a02                	ld	s4,32(sp)
    800037ec:	6ae2                	ld	s5,24(sp)
    800037ee:	6b42                	ld	s6,16(sp)
    800037f0:	6ba2                	ld	s7,8(sp)
    800037f2:	6161                	addi	sp,sp,80
    800037f4:	8082                	ret

00000000800037f6 <iupdate>:
{
    800037f6:	1101                	addi	sp,sp,-32
    800037f8:	ec06                	sd	ra,24(sp)
    800037fa:	e822                	sd	s0,16(sp)
    800037fc:	e426                	sd	s1,8(sp)
    800037fe:	e04a                	sd	s2,0(sp)
    80003800:	1000                	addi	s0,sp,32
    80003802:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003804:	415c                	lw	a5,4(a0)
    80003806:	0047d79b          	srliw	a5,a5,0x4
    8000380a:	0023c597          	auipc	a1,0x23c
    8000380e:	6665a583          	lw	a1,1638(a1) # 8023fe70 <sb+0x18>
    80003812:	9dbd                	addw	a1,a1,a5
    80003814:	4108                	lw	a0,0(a0)
    80003816:	00000097          	auipc	ra,0x0
    8000381a:	8a8080e7          	jalr	-1880(ra) # 800030be <bread>
    8000381e:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003820:	05850793          	addi	a5,a0,88
    80003824:	40c8                	lw	a0,4(s1)
    80003826:	893d                	andi	a0,a0,15
    80003828:	051a                	slli	a0,a0,0x6
    8000382a:	953e                	add	a0,a0,a5
  dip->type = ip->type;
    8000382c:	04449703          	lh	a4,68(s1)
    80003830:	00e51023          	sh	a4,0(a0)
  dip->major = ip->major;
    80003834:	04649703          	lh	a4,70(s1)
    80003838:	00e51123          	sh	a4,2(a0)
  dip->minor = ip->minor;
    8000383c:	04849703          	lh	a4,72(s1)
    80003840:	00e51223          	sh	a4,4(a0)
  dip->nlink = ip->nlink;
    80003844:	04a49703          	lh	a4,74(s1)
    80003848:	00e51323          	sh	a4,6(a0)
  dip->size = ip->size;
    8000384c:	44f8                	lw	a4,76(s1)
    8000384e:	c518                	sw	a4,8(a0)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003850:	03400613          	li	a2,52
    80003854:	05048593          	addi	a1,s1,80
    80003858:	0531                	addi	a0,a0,12
    8000385a:	ffffd097          	auipc	ra,0xffffd
    8000385e:	672080e7          	jalr	1650(ra) # 80000ecc <memmove>
  log_write(bp);
    80003862:	854a                	mv	a0,s2
    80003864:	00001097          	auipc	ra,0x1
    80003868:	bf2080e7          	jalr	-1038(ra) # 80004456 <log_write>
  brelse(bp);
    8000386c:	854a                	mv	a0,s2
    8000386e:	00000097          	auipc	ra,0x0
    80003872:	980080e7          	jalr	-1664(ra) # 800031ee <brelse>
}
    80003876:	60e2                	ld	ra,24(sp)
    80003878:	6442                	ld	s0,16(sp)
    8000387a:	64a2                	ld	s1,8(sp)
    8000387c:	6902                	ld	s2,0(sp)
    8000387e:	6105                	addi	sp,sp,32
    80003880:	8082                	ret

0000000080003882 <idup>:
{
    80003882:	1101                	addi	sp,sp,-32
    80003884:	ec06                	sd	ra,24(sp)
    80003886:	e822                	sd	s0,16(sp)
    80003888:	e426                	sd	s1,8(sp)
    8000388a:	1000                	addi	s0,sp,32
    8000388c:	84aa                	mv	s1,a0
  acquire(&icache.lock);
    8000388e:	0023c517          	auipc	a0,0x23c
    80003892:	5ea50513          	addi	a0,a0,1514 # 8023fe78 <icache>
    80003896:	ffffd097          	auipc	ra,0xffffd
    8000389a:	4da080e7          	jalr	1242(ra) # 80000d70 <acquire>
  ip->ref++;
    8000389e:	449c                	lw	a5,8(s1)
    800038a0:	2785                	addiw	a5,a5,1
    800038a2:	c49c                	sw	a5,8(s1)
  release(&icache.lock);
    800038a4:	0023c517          	auipc	a0,0x23c
    800038a8:	5d450513          	addi	a0,a0,1492 # 8023fe78 <icache>
    800038ac:	ffffd097          	auipc	ra,0xffffd
    800038b0:	578080e7          	jalr	1400(ra) # 80000e24 <release>
}
    800038b4:	8526                	mv	a0,s1
    800038b6:	60e2                	ld	ra,24(sp)
    800038b8:	6442                	ld	s0,16(sp)
    800038ba:	64a2                	ld	s1,8(sp)
    800038bc:	6105                	addi	sp,sp,32
    800038be:	8082                	ret

00000000800038c0 <ilock>:
{
    800038c0:	1101                	addi	sp,sp,-32
    800038c2:	ec06                	sd	ra,24(sp)
    800038c4:	e822                	sd	s0,16(sp)
    800038c6:	e426                	sd	s1,8(sp)
    800038c8:	e04a                	sd	s2,0(sp)
    800038ca:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    800038cc:	c115                	beqz	a0,800038f0 <ilock+0x30>
    800038ce:	84aa                	mv	s1,a0
    800038d0:	451c                	lw	a5,8(a0)
    800038d2:	00f05f63          	blez	a5,800038f0 <ilock+0x30>
  acquiresleep(&ip->lock);
    800038d6:	0541                	addi	a0,a0,16
    800038d8:	00001097          	auipc	ra,0x1
    800038dc:	ca6080e7          	jalr	-858(ra) # 8000457e <acquiresleep>
  if(ip->valid == 0){
    800038e0:	40bc                	lw	a5,64(s1)
    800038e2:	cf99                	beqz	a5,80003900 <ilock+0x40>
}
    800038e4:	60e2                	ld	ra,24(sp)
    800038e6:	6442                	ld	s0,16(sp)
    800038e8:	64a2                	ld	s1,8(sp)
    800038ea:	6902                	ld	s2,0(sp)
    800038ec:	6105                	addi	sp,sp,32
    800038ee:	8082                	ret
    panic("ilock");
    800038f0:	00005517          	auipc	a0,0x5
    800038f4:	cf050513          	addi	a0,a0,-784 # 800085e0 <syscalls+0x180>
    800038f8:	ffffd097          	auipc	ra,0xffffd
    800038fc:	c50080e7          	jalr	-944(ra) # 80000548 <panic>
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003900:	40dc                	lw	a5,4(s1)
    80003902:	0047d79b          	srliw	a5,a5,0x4
    80003906:	0023c597          	auipc	a1,0x23c
    8000390a:	56a5a583          	lw	a1,1386(a1) # 8023fe70 <sb+0x18>
    8000390e:	9dbd                	addw	a1,a1,a5
    80003910:	4088                	lw	a0,0(s1)
    80003912:	fffff097          	auipc	ra,0xfffff
    80003916:	7ac080e7          	jalr	1964(ra) # 800030be <bread>
    8000391a:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    8000391c:	05850593          	addi	a1,a0,88
    80003920:	40dc                	lw	a5,4(s1)
    80003922:	8bbd                	andi	a5,a5,15
    80003924:	079a                	slli	a5,a5,0x6
    80003926:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003928:	00059783          	lh	a5,0(a1)
    8000392c:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003930:	00259783          	lh	a5,2(a1)
    80003934:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80003938:	00459783          	lh	a5,4(a1)
    8000393c:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003940:	00659783          	lh	a5,6(a1)
    80003944:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80003948:	459c                	lw	a5,8(a1)
    8000394a:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    8000394c:	03400613          	li	a2,52
    80003950:	05b1                	addi	a1,a1,12
    80003952:	05048513          	addi	a0,s1,80
    80003956:	ffffd097          	auipc	ra,0xffffd
    8000395a:	576080e7          	jalr	1398(ra) # 80000ecc <memmove>
    brelse(bp);
    8000395e:	854a                	mv	a0,s2
    80003960:	00000097          	auipc	ra,0x0
    80003964:	88e080e7          	jalr	-1906(ra) # 800031ee <brelse>
    ip->valid = 1;
    80003968:	4785                	li	a5,1
    8000396a:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    8000396c:	04449783          	lh	a5,68(s1)
    80003970:	fbb5                	bnez	a5,800038e4 <ilock+0x24>
      panic("ilock: no type");
    80003972:	00005517          	auipc	a0,0x5
    80003976:	c7650513          	addi	a0,a0,-906 # 800085e8 <syscalls+0x188>
    8000397a:	ffffd097          	auipc	ra,0xffffd
    8000397e:	bce080e7          	jalr	-1074(ra) # 80000548 <panic>

0000000080003982 <iunlock>:
{
    80003982:	1101                	addi	sp,sp,-32
    80003984:	ec06                	sd	ra,24(sp)
    80003986:	e822                	sd	s0,16(sp)
    80003988:	e426                	sd	s1,8(sp)
    8000398a:	e04a                	sd	s2,0(sp)
    8000398c:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    8000398e:	c905                	beqz	a0,800039be <iunlock+0x3c>
    80003990:	84aa                	mv	s1,a0
    80003992:	01050913          	addi	s2,a0,16
    80003996:	854a                	mv	a0,s2
    80003998:	00001097          	auipc	ra,0x1
    8000399c:	c80080e7          	jalr	-896(ra) # 80004618 <holdingsleep>
    800039a0:	cd19                	beqz	a0,800039be <iunlock+0x3c>
    800039a2:	449c                	lw	a5,8(s1)
    800039a4:	00f05d63          	blez	a5,800039be <iunlock+0x3c>
  releasesleep(&ip->lock);
    800039a8:	854a                	mv	a0,s2
    800039aa:	00001097          	auipc	ra,0x1
    800039ae:	c2a080e7          	jalr	-982(ra) # 800045d4 <releasesleep>
}
    800039b2:	60e2                	ld	ra,24(sp)
    800039b4:	6442                	ld	s0,16(sp)
    800039b6:	64a2                	ld	s1,8(sp)
    800039b8:	6902                	ld	s2,0(sp)
    800039ba:	6105                	addi	sp,sp,32
    800039bc:	8082                	ret
    panic("iunlock");
    800039be:	00005517          	auipc	a0,0x5
    800039c2:	c3a50513          	addi	a0,a0,-966 # 800085f8 <syscalls+0x198>
    800039c6:	ffffd097          	auipc	ra,0xffffd
    800039ca:	b82080e7          	jalr	-1150(ra) # 80000548 <panic>

00000000800039ce <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800039ce:	7179                	addi	sp,sp,-48
    800039d0:	f406                	sd	ra,40(sp)
    800039d2:	f022                	sd	s0,32(sp)
    800039d4:	ec26                	sd	s1,24(sp)
    800039d6:	e84a                	sd	s2,16(sp)
    800039d8:	e44e                	sd	s3,8(sp)
    800039da:	e052                	sd	s4,0(sp)
    800039dc:	1800                	addi	s0,sp,48
    800039de:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    800039e0:	05050493          	addi	s1,a0,80
    800039e4:	08050913          	addi	s2,a0,128
    800039e8:	a021                	j	800039f0 <itrunc+0x22>
    800039ea:	0491                	addi	s1,s1,4
    800039ec:	01248d63          	beq	s1,s2,80003a06 <itrunc+0x38>
    if(ip->addrs[i]){
    800039f0:	408c                	lw	a1,0(s1)
    800039f2:	dde5                	beqz	a1,800039ea <itrunc+0x1c>
      bfree(ip->dev, ip->addrs[i]);
    800039f4:	0009a503          	lw	a0,0(s3)
    800039f8:	00000097          	auipc	ra,0x0
    800039fc:	90c080e7          	jalr	-1780(ra) # 80003304 <bfree>
      ip->addrs[i] = 0;
    80003a00:	0004a023          	sw	zero,0(s1)
    80003a04:	b7dd                	j	800039ea <itrunc+0x1c>
    }
  }

  if(ip->addrs[NDIRECT]){
    80003a06:	0809a583          	lw	a1,128(s3)
    80003a0a:	e185                	bnez	a1,80003a2a <itrunc+0x5c>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003a0c:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003a10:	854e                	mv	a0,s3
    80003a12:	00000097          	auipc	ra,0x0
    80003a16:	de4080e7          	jalr	-540(ra) # 800037f6 <iupdate>
}
    80003a1a:	70a2                	ld	ra,40(sp)
    80003a1c:	7402                	ld	s0,32(sp)
    80003a1e:	64e2                	ld	s1,24(sp)
    80003a20:	6942                	ld	s2,16(sp)
    80003a22:	69a2                	ld	s3,8(sp)
    80003a24:	6a02                	ld	s4,0(sp)
    80003a26:	6145                	addi	sp,sp,48
    80003a28:	8082                	ret
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003a2a:	0009a503          	lw	a0,0(s3)
    80003a2e:	fffff097          	auipc	ra,0xfffff
    80003a32:	690080e7          	jalr	1680(ra) # 800030be <bread>
    80003a36:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80003a38:	05850493          	addi	s1,a0,88
    80003a3c:	45850913          	addi	s2,a0,1112
    80003a40:	a811                	j	80003a54 <itrunc+0x86>
        bfree(ip->dev, a[j]);
    80003a42:	0009a503          	lw	a0,0(s3)
    80003a46:	00000097          	auipc	ra,0x0
    80003a4a:	8be080e7          	jalr	-1858(ra) # 80003304 <bfree>
    for(j = 0; j < NINDIRECT; j++){
    80003a4e:	0491                	addi	s1,s1,4
    80003a50:	01248563          	beq	s1,s2,80003a5a <itrunc+0x8c>
      if(a[j])
    80003a54:	408c                	lw	a1,0(s1)
    80003a56:	dde5                	beqz	a1,80003a4e <itrunc+0x80>
    80003a58:	b7ed                	j	80003a42 <itrunc+0x74>
    brelse(bp);
    80003a5a:	8552                	mv	a0,s4
    80003a5c:	fffff097          	auipc	ra,0xfffff
    80003a60:	792080e7          	jalr	1938(ra) # 800031ee <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003a64:	0809a583          	lw	a1,128(s3)
    80003a68:	0009a503          	lw	a0,0(s3)
    80003a6c:	00000097          	auipc	ra,0x0
    80003a70:	898080e7          	jalr	-1896(ra) # 80003304 <bfree>
    ip->addrs[NDIRECT] = 0;
    80003a74:	0809a023          	sw	zero,128(s3)
    80003a78:	bf51                	j	80003a0c <itrunc+0x3e>

0000000080003a7a <iput>:
{
    80003a7a:	1101                	addi	sp,sp,-32
    80003a7c:	ec06                	sd	ra,24(sp)
    80003a7e:	e822                	sd	s0,16(sp)
    80003a80:	e426                	sd	s1,8(sp)
    80003a82:	e04a                	sd	s2,0(sp)
    80003a84:	1000                	addi	s0,sp,32
    80003a86:	84aa                	mv	s1,a0
  acquire(&icache.lock);
    80003a88:	0023c517          	auipc	a0,0x23c
    80003a8c:	3f050513          	addi	a0,a0,1008 # 8023fe78 <icache>
    80003a90:	ffffd097          	auipc	ra,0xffffd
    80003a94:	2e0080e7          	jalr	736(ra) # 80000d70 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003a98:	4498                	lw	a4,8(s1)
    80003a9a:	4785                	li	a5,1
    80003a9c:	02f70363          	beq	a4,a5,80003ac2 <iput+0x48>
  ip->ref--;
    80003aa0:	449c                	lw	a5,8(s1)
    80003aa2:	37fd                	addiw	a5,a5,-1
    80003aa4:	c49c                	sw	a5,8(s1)
  release(&icache.lock);
    80003aa6:	0023c517          	auipc	a0,0x23c
    80003aaa:	3d250513          	addi	a0,a0,978 # 8023fe78 <icache>
    80003aae:	ffffd097          	auipc	ra,0xffffd
    80003ab2:	376080e7          	jalr	886(ra) # 80000e24 <release>
}
    80003ab6:	60e2                	ld	ra,24(sp)
    80003ab8:	6442                	ld	s0,16(sp)
    80003aba:	64a2                	ld	s1,8(sp)
    80003abc:	6902                	ld	s2,0(sp)
    80003abe:	6105                	addi	sp,sp,32
    80003ac0:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003ac2:	40bc                	lw	a5,64(s1)
    80003ac4:	dff1                	beqz	a5,80003aa0 <iput+0x26>
    80003ac6:	04a49783          	lh	a5,74(s1)
    80003aca:	fbf9                	bnez	a5,80003aa0 <iput+0x26>
    acquiresleep(&ip->lock);
    80003acc:	01048913          	addi	s2,s1,16
    80003ad0:	854a                	mv	a0,s2
    80003ad2:	00001097          	auipc	ra,0x1
    80003ad6:	aac080e7          	jalr	-1364(ra) # 8000457e <acquiresleep>
    release(&icache.lock);
    80003ada:	0023c517          	auipc	a0,0x23c
    80003ade:	39e50513          	addi	a0,a0,926 # 8023fe78 <icache>
    80003ae2:	ffffd097          	auipc	ra,0xffffd
    80003ae6:	342080e7          	jalr	834(ra) # 80000e24 <release>
    itrunc(ip);
    80003aea:	8526                	mv	a0,s1
    80003aec:	00000097          	auipc	ra,0x0
    80003af0:	ee2080e7          	jalr	-286(ra) # 800039ce <itrunc>
    ip->type = 0;
    80003af4:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    80003af8:	8526                	mv	a0,s1
    80003afa:	00000097          	auipc	ra,0x0
    80003afe:	cfc080e7          	jalr	-772(ra) # 800037f6 <iupdate>
    ip->valid = 0;
    80003b02:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80003b06:	854a                	mv	a0,s2
    80003b08:	00001097          	auipc	ra,0x1
    80003b0c:	acc080e7          	jalr	-1332(ra) # 800045d4 <releasesleep>
    acquire(&icache.lock);
    80003b10:	0023c517          	auipc	a0,0x23c
    80003b14:	36850513          	addi	a0,a0,872 # 8023fe78 <icache>
    80003b18:	ffffd097          	auipc	ra,0xffffd
    80003b1c:	258080e7          	jalr	600(ra) # 80000d70 <acquire>
    80003b20:	b741                	j	80003aa0 <iput+0x26>

0000000080003b22 <iunlockput>:
{
    80003b22:	1101                	addi	sp,sp,-32
    80003b24:	ec06                	sd	ra,24(sp)
    80003b26:	e822                	sd	s0,16(sp)
    80003b28:	e426                	sd	s1,8(sp)
    80003b2a:	1000                	addi	s0,sp,32
    80003b2c:	84aa                	mv	s1,a0
  iunlock(ip);
    80003b2e:	00000097          	auipc	ra,0x0
    80003b32:	e54080e7          	jalr	-428(ra) # 80003982 <iunlock>
  iput(ip);
    80003b36:	8526                	mv	a0,s1
    80003b38:	00000097          	auipc	ra,0x0
    80003b3c:	f42080e7          	jalr	-190(ra) # 80003a7a <iput>
}
    80003b40:	60e2                	ld	ra,24(sp)
    80003b42:	6442                	ld	s0,16(sp)
    80003b44:	64a2                	ld	s1,8(sp)
    80003b46:	6105                	addi	sp,sp,32
    80003b48:	8082                	ret

0000000080003b4a <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003b4a:	1141                	addi	sp,sp,-16
    80003b4c:	e422                	sd	s0,8(sp)
    80003b4e:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003b50:	411c                	lw	a5,0(a0)
    80003b52:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003b54:	415c                	lw	a5,4(a0)
    80003b56:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003b58:	04451783          	lh	a5,68(a0)
    80003b5c:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003b60:	04a51783          	lh	a5,74(a0)
    80003b64:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003b68:	04c56783          	lwu	a5,76(a0)
    80003b6c:	e99c                	sd	a5,16(a1)
}
    80003b6e:	6422                	ld	s0,8(sp)
    80003b70:	0141                	addi	sp,sp,16
    80003b72:	8082                	ret

0000000080003b74 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003b74:	457c                	lw	a5,76(a0)
    80003b76:	0ed7e963          	bltu	a5,a3,80003c68 <readi+0xf4>
{
    80003b7a:	7159                	addi	sp,sp,-112
    80003b7c:	f486                	sd	ra,104(sp)
    80003b7e:	f0a2                	sd	s0,96(sp)
    80003b80:	eca6                	sd	s1,88(sp)
    80003b82:	e8ca                	sd	s2,80(sp)
    80003b84:	e4ce                	sd	s3,72(sp)
    80003b86:	e0d2                	sd	s4,64(sp)
    80003b88:	fc56                	sd	s5,56(sp)
    80003b8a:	f85a                	sd	s6,48(sp)
    80003b8c:	f45e                	sd	s7,40(sp)
    80003b8e:	f062                	sd	s8,32(sp)
    80003b90:	ec66                	sd	s9,24(sp)
    80003b92:	e86a                	sd	s10,16(sp)
    80003b94:	e46e                	sd	s11,8(sp)
    80003b96:	1880                	addi	s0,sp,112
    80003b98:	8baa                	mv	s7,a0
    80003b9a:	8c2e                	mv	s8,a1
    80003b9c:	8ab2                	mv	s5,a2
    80003b9e:	84b6                	mv	s1,a3
    80003ba0:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003ba2:	9f35                	addw	a4,a4,a3
    return 0;
    80003ba4:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80003ba6:	0ad76063          	bltu	a4,a3,80003c46 <readi+0xd2>
  if(off + n > ip->size)
    80003baa:	00e7f463          	bgeu	a5,a4,80003bb2 <readi+0x3e>
    n = ip->size - off;
    80003bae:	40d78b3b          	subw	s6,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003bb2:	0a0b0963          	beqz	s6,80003c64 <readi+0xf0>
    80003bb6:	4981                	li	s3,0
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    m = min(n - tot, BSIZE - off%BSIZE);
    80003bb8:	40000d13          	li	s10,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003bbc:	5cfd                	li	s9,-1
    80003bbe:	a82d                	j	80003bf8 <readi+0x84>
    80003bc0:	020a1d93          	slli	s11,s4,0x20
    80003bc4:	020ddd93          	srli	s11,s11,0x20
    80003bc8:	05890613          	addi	a2,s2,88
    80003bcc:	86ee                	mv	a3,s11
    80003bce:	963a                	add	a2,a2,a4
    80003bd0:	85d6                	mv	a1,s5
    80003bd2:	8562                	mv	a0,s8
    80003bd4:	fffff097          	auipc	ra,0xfffff
    80003bd8:	abe080e7          	jalr	-1346(ra) # 80002692 <either_copyout>
    80003bdc:	05950d63          	beq	a0,s9,80003c36 <readi+0xc2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003be0:	854a                	mv	a0,s2
    80003be2:	fffff097          	auipc	ra,0xfffff
    80003be6:	60c080e7          	jalr	1548(ra) # 800031ee <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003bea:	013a09bb          	addw	s3,s4,s3
    80003bee:	009a04bb          	addw	s1,s4,s1
    80003bf2:	9aee                	add	s5,s5,s11
    80003bf4:	0569f763          	bgeu	s3,s6,80003c42 <readi+0xce>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    80003bf8:	000ba903          	lw	s2,0(s7)
    80003bfc:	00a4d59b          	srliw	a1,s1,0xa
    80003c00:	855e                	mv	a0,s7
    80003c02:	00000097          	auipc	ra,0x0
    80003c06:	8b0080e7          	jalr	-1872(ra) # 800034b2 <bmap>
    80003c0a:	0005059b          	sext.w	a1,a0
    80003c0e:	854a                	mv	a0,s2
    80003c10:	fffff097          	auipc	ra,0xfffff
    80003c14:	4ae080e7          	jalr	1198(ra) # 800030be <bread>
    80003c18:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003c1a:	3ff4f713          	andi	a4,s1,1023
    80003c1e:	40ed07bb          	subw	a5,s10,a4
    80003c22:	413b06bb          	subw	a3,s6,s3
    80003c26:	8a3e                	mv	s4,a5
    80003c28:	2781                	sext.w	a5,a5
    80003c2a:	0006861b          	sext.w	a2,a3
    80003c2e:	f8f679e3          	bgeu	a2,a5,80003bc0 <readi+0x4c>
    80003c32:	8a36                	mv	s4,a3
    80003c34:	b771                	j	80003bc0 <readi+0x4c>
      brelse(bp);
    80003c36:	854a                	mv	a0,s2
    80003c38:	fffff097          	auipc	ra,0xfffff
    80003c3c:	5b6080e7          	jalr	1462(ra) # 800031ee <brelse>
      tot = -1;
    80003c40:	59fd                	li	s3,-1
  }
  return tot;
    80003c42:	0009851b          	sext.w	a0,s3
}
    80003c46:	70a6                	ld	ra,104(sp)
    80003c48:	7406                	ld	s0,96(sp)
    80003c4a:	64e6                	ld	s1,88(sp)
    80003c4c:	6946                	ld	s2,80(sp)
    80003c4e:	69a6                	ld	s3,72(sp)
    80003c50:	6a06                	ld	s4,64(sp)
    80003c52:	7ae2                	ld	s5,56(sp)
    80003c54:	7b42                	ld	s6,48(sp)
    80003c56:	7ba2                	ld	s7,40(sp)
    80003c58:	7c02                	ld	s8,32(sp)
    80003c5a:	6ce2                	ld	s9,24(sp)
    80003c5c:	6d42                	ld	s10,16(sp)
    80003c5e:	6da2                	ld	s11,8(sp)
    80003c60:	6165                	addi	sp,sp,112
    80003c62:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003c64:	89da                	mv	s3,s6
    80003c66:	bff1                	j	80003c42 <readi+0xce>
    return 0;
    80003c68:	4501                	li	a0,0
}
    80003c6a:	8082                	ret

0000000080003c6c <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003c6c:	457c                	lw	a5,76(a0)
    80003c6e:	10d7e763          	bltu	a5,a3,80003d7c <writei+0x110>
{
    80003c72:	7159                	addi	sp,sp,-112
    80003c74:	f486                	sd	ra,104(sp)
    80003c76:	f0a2                	sd	s0,96(sp)
    80003c78:	eca6                	sd	s1,88(sp)
    80003c7a:	e8ca                	sd	s2,80(sp)
    80003c7c:	e4ce                	sd	s3,72(sp)
    80003c7e:	e0d2                	sd	s4,64(sp)
    80003c80:	fc56                	sd	s5,56(sp)
    80003c82:	f85a                	sd	s6,48(sp)
    80003c84:	f45e                	sd	s7,40(sp)
    80003c86:	f062                	sd	s8,32(sp)
    80003c88:	ec66                	sd	s9,24(sp)
    80003c8a:	e86a                	sd	s10,16(sp)
    80003c8c:	e46e                	sd	s11,8(sp)
    80003c8e:	1880                	addi	s0,sp,112
    80003c90:	8baa                	mv	s7,a0
    80003c92:	8c2e                	mv	s8,a1
    80003c94:	8ab2                	mv	s5,a2
    80003c96:	8936                	mv	s2,a3
    80003c98:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003c9a:	00e687bb          	addw	a5,a3,a4
    80003c9e:	0ed7e163          	bltu	a5,a3,80003d80 <writei+0x114>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80003ca2:	00043737          	lui	a4,0x43
    80003ca6:	0cf76f63          	bltu	a4,a5,80003d84 <writei+0x118>
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003caa:	0a0b0863          	beqz	s6,80003d5a <writei+0xee>
    80003cae:	4a01                	li	s4,0
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    m = min(n - tot, BSIZE - off%BSIZE);
    80003cb0:	40000d13          	li	s10,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003cb4:	5cfd                	li	s9,-1
    80003cb6:	a091                	j	80003cfa <writei+0x8e>
    80003cb8:	02099d93          	slli	s11,s3,0x20
    80003cbc:	020ddd93          	srli	s11,s11,0x20
    80003cc0:	05848513          	addi	a0,s1,88
    80003cc4:	86ee                	mv	a3,s11
    80003cc6:	8656                	mv	a2,s5
    80003cc8:	85e2                	mv	a1,s8
    80003cca:	953a                	add	a0,a0,a4
    80003ccc:	fffff097          	auipc	ra,0xfffff
    80003cd0:	a1c080e7          	jalr	-1508(ra) # 800026e8 <either_copyin>
    80003cd4:	07950263          	beq	a0,s9,80003d38 <writei+0xcc>
      brelse(bp);
      n = -1;
      break;
    }
    log_write(bp);
    80003cd8:	8526                	mv	a0,s1
    80003cda:	00000097          	auipc	ra,0x0
    80003cde:	77c080e7          	jalr	1916(ra) # 80004456 <log_write>
    brelse(bp);
    80003ce2:	8526                	mv	a0,s1
    80003ce4:	fffff097          	auipc	ra,0xfffff
    80003ce8:	50a080e7          	jalr	1290(ra) # 800031ee <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003cec:	01498a3b          	addw	s4,s3,s4
    80003cf0:	0129893b          	addw	s2,s3,s2
    80003cf4:	9aee                	add	s5,s5,s11
    80003cf6:	056a7763          	bgeu	s4,s6,80003d44 <writei+0xd8>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    80003cfa:	000ba483          	lw	s1,0(s7)
    80003cfe:	00a9559b          	srliw	a1,s2,0xa
    80003d02:	855e                	mv	a0,s7
    80003d04:	fffff097          	auipc	ra,0xfffff
    80003d08:	7ae080e7          	jalr	1966(ra) # 800034b2 <bmap>
    80003d0c:	0005059b          	sext.w	a1,a0
    80003d10:	8526                	mv	a0,s1
    80003d12:	fffff097          	auipc	ra,0xfffff
    80003d16:	3ac080e7          	jalr	940(ra) # 800030be <bread>
    80003d1a:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003d1c:	3ff97713          	andi	a4,s2,1023
    80003d20:	40ed07bb          	subw	a5,s10,a4
    80003d24:	414b06bb          	subw	a3,s6,s4
    80003d28:	89be                	mv	s3,a5
    80003d2a:	2781                	sext.w	a5,a5
    80003d2c:	0006861b          	sext.w	a2,a3
    80003d30:	f8f674e3          	bgeu	a2,a5,80003cb8 <writei+0x4c>
    80003d34:	89b6                	mv	s3,a3
    80003d36:	b749                	j	80003cb8 <writei+0x4c>
      brelse(bp);
    80003d38:	8526                	mv	a0,s1
    80003d3a:	fffff097          	auipc	ra,0xfffff
    80003d3e:	4b4080e7          	jalr	1204(ra) # 800031ee <brelse>
      n = -1;
    80003d42:	5b7d                	li	s6,-1
  }

  if(n > 0){
    if(off > ip->size)
    80003d44:	04cba783          	lw	a5,76(s7)
    80003d48:	0127f463          	bgeu	a5,s2,80003d50 <writei+0xe4>
      ip->size = off;
    80003d4c:	052ba623          	sw	s2,76(s7)
    // write the i-node back to disk even if the size didn't change
    // because the loop above might have called bmap() and added a new
    // block to ip->addrs[].
    iupdate(ip);
    80003d50:	855e                	mv	a0,s7
    80003d52:	00000097          	auipc	ra,0x0
    80003d56:	aa4080e7          	jalr	-1372(ra) # 800037f6 <iupdate>
  }

  return n;
    80003d5a:	000b051b          	sext.w	a0,s6
}
    80003d5e:	70a6                	ld	ra,104(sp)
    80003d60:	7406                	ld	s0,96(sp)
    80003d62:	64e6                	ld	s1,88(sp)
    80003d64:	6946                	ld	s2,80(sp)
    80003d66:	69a6                	ld	s3,72(sp)
    80003d68:	6a06                	ld	s4,64(sp)
    80003d6a:	7ae2                	ld	s5,56(sp)
    80003d6c:	7b42                	ld	s6,48(sp)
    80003d6e:	7ba2                	ld	s7,40(sp)
    80003d70:	7c02                	ld	s8,32(sp)
    80003d72:	6ce2                	ld	s9,24(sp)
    80003d74:	6d42                	ld	s10,16(sp)
    80003d76:	6da2                	ld	s11,8(sp)
    80003d78:	6165                	addi	sp,sp,112
    80003d7a:	8082                	ret
    return -1;
    80003d7c:	557d                	li	a0,-1
}
    80003d7e:	8082                	ret
    return -1;
    80003d80:	557d                	li	a0,-1
    80003d82:	bff1                	j	80003d5e <writei+0xf2>
    return -1;
    80003d84:	557d                	li	a0,-1
    80003d86:	bfe1                	j	80003d5e <writei+0xf2>

0000000080003d88 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003d88:	1141                	addi	sp,sp,-16
    80003d8a:	e406                	sd	ra,8(sp)
    80003d8c:	e022                	sd	s0,0(sp)
    80003d8e:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003d90:	4639                	li	a2,14
    80003d92:	ffffd097          	auipc	ra,0xffffd
    80003d96:	1b6080e7          	jalr	438(ra) # 80000f48 <strncmp>
}
    80003d9a:	60a2                	ld	ra,8(sp)
    80003d9c:	6402                	ld	s0,0(sp)
    80003d9e:	0141                	addi	sp,sp,16
    80003da0:	8082                	ret

0000000080003da2 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003da2:	7139                	addi	sp,sp,-64
    80003da4:	fc06                	sd	ra,56(sp)
    80003da6:	f822                	sd	s0,48(sp)
    80003da8:	f426                	sd	s1,40(sp)
    80003daa:	f04a                	sd	s2,32(sp)
    80003dac:	ec4e                	sd	s3,24(sp)
    80003dae:	e852                	sd	s4,16(sp)
    80003db0:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80003db2:	04451703          	lh	a4,68(a0)
    80003db6:	4785                	li	a5,1
    80003db8:	00f71a63          	bne	a4,a5,80003dcc <dirlookup+0x2a>
    80003dbc:	892a                	mv	s2,a0
    80003dbe:	89ae                	mv	s3,a1
    80003dc0:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    80003dc2:	457c                	lw	a5,76(a0)
    80003dc4:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003dc6:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003dc8:	e79d                	bnez	a5,80003df6 <dirlookup+0x54>
    80003dca:	a8a5                	j	80003e42 <dirlookup+0xa0>
    panic("dirlookup not DIR");
    80003dcc:	00005517          	auipc	a0,0x5
    80003dd0:	83450513          	addi	a0,a0,-1996 # 80008600 <syscalls+0x1a0>
    80003dd4:	ffffc097          	auipc	ra,0xffffc
    80003dd8:	774080e7          	jalr	1908(ra) # 80000548 <panic>
      panic("dirlookup read");
    80003ddc:	00005517          	auipc	a0,0x5
    80003de0:	83c50513          	addi	a0,a0,-1988 # 80008618 <syscalls+0x1b8>
    80003de4:	ffffc097          	auipc	ra,0xffffc
    80003de8:	764080e7          	jalr	1892(ra) # 80000548 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003dec:	24c1                	addiw	s1,s1,16
    80003dee:	04c92783          	lw	a5,76(s2)
    80003df2:	04f4f763          	bgeu	s1,a5,80003e40 <dirlookup+0x9e>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003df6:	4741                	li	a4,16
    80003df8:	86a6                	mv	a3,s1
    80003dfa:	fc040613          	addi	a2,s0,-64
    80003dfe:	4581                	li	a1,0
    80003e00:	854a                	mv	a0,s2
    80003e02:	00000097          	auipc	ra,0x0
    80003e06:	d72080e7          	jalr	-654(ra) # 80003b74 <readi>
    80003e0a:	47c1                	li	a5,16
    80003e0c:	fcf518e3          	bne	a0,a5,80003ddc <dirlookup+0x3a>
    if(de.inum == 0)
    80003e10:	fc045783          	lhu	a5,-64(s0)
    80003e14:	dfe1                	beqz	a5,80003dec <dirlookup+0x4a>
    if(namecmp(name, de.name) == 0){
    80003e16:	fc240593          	addi	a1,s0,-62
    80003e1a:	854e                	mv	a0,s3
    80003e1c:	00000097          	auipc	ra,0x0
    80003e20:	f6c080e7          	jalr	-148(ra) # 80003d88 <namecmp>
    80003e24:	f561                	bnez	a0,80003dec <dirlookup+0x4a>
      if(poff)
    80003e26:	000a0463          	beqz	s4,80003e2e <dirlookup+0x8c>
        *poff = off;
    80003e2a:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    80003e2e:	fc045583          	lhu	a1,-64(s0)
    80003e32:	00092503          	lw	a0,0(s2)
    80003e36:	fffff097          	auipc	ra,0xfffff
    80003e3a:	756080e7          	jalr	1878(ra) # 8000358c <iget>
    80003e3e:	a011                	j	80003e42 <dirlookup+0xa0>
  return 0;
    80003e40:	4501                	li	a0,0
}
    80003e42:	70e2                	ld	ra,56(sp)
    80003e44:	7442                	ld	s0,48(sp)
    80003e46:	74a2                	ld	s1,40(sp)
    80003e48:	7902                	ld	s2,32(sp)
    80003e4a:	69e2                	ld	s3,24(sp)
    80003e4c:	6a42                	ld	s4,16(sp)
    80003e4e:	6121                	addi	sp,sp,64
    80003e50:	8082                	ret

0000000080003e52 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80003e52:	711d                	addi	sp,sp,-96
    80003e54:	ec86                	sd	ra,88(sp)
    80003e56:	e8a2                	sd	s0,80(sp)
    80003e58:	e4a6                	sd	s1,72(sp)
    80003e5a:	e0ca                	sd	s2,64(sp)
    80003e5c:	fc4e                	sd	s3,56(sp)
    80003e5e:	f852                	sd	s4,48(sp)
    80003e60:	f456                	sd	s5,40(sp)
    80003e62:	f05a                	sd	s6,32(sp)
    80003e64:	ec5e                	sd	s7,24(sp)
    80003e66:	e862                	sd	s8,16(sp)
    80003e68:	e466                	sd	s9,8(sp)
    80003e6a:	1080                	addi	s0,sp,96
    80003e6c:	84aa                	mv	s1,a0
    80003e6e:	8b2e                	mv	s6,a1
    80003e70:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003e72:	00054703          	lbu	a4,0(a0)
    80003e76:	02f00793          	li	a5,47
    80003e7a:	02f70363          	beq	a4,a5,80003ea0 <namex+0x4e>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003e7e:	ffffe097          	auipc	ra,0xffffe
    80003e82:	da2080e7          	jalr	-606(ra) # 80001c20 <myproc>
    80003e86:	15053503          	ld	a0,336(a0)
    80003e8a:	00000097          	auipc	ra,0x0
    80003e8e:	9f8080e7          	jalr	-1544(ra) # 80003882 <idup>
    80003e92:	89aa                	mv	s3,a0
  while(*path == '/')
    80003e94:	02f00913          	li	s2,47
  len = path - s;
    80003e98:	4b81                	li	s7,0
  if(len >= DIRSIZ)
    80003e9a:	4cb5                	li	s9,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003e9c:	4c05                	li	s8,1
    80003e9e:	a865                	j	80003f56 <namex+0x104>
    ip = iget(ROOTDEV, ROOTINO);
    80003ea0:	4585                	li	a1,1
    80003ea2:	4505                	li	a0,1
    80003ea4:	fffff097          	auipc	ra,0xfffff
    80003ea8:	6e8080e7          	jalr	1768(ra) # 8000358c <iget>
    80003eac:	89aa                	mv	s3,a0
    80003eae:	b7dd                	j	80003e94 <namex+0x42>
      iunlockput(ip);
    80003eb0:	854e                	mv	a0,s3
    80003eb2:	00000097          	auipc	ra,0x0
    80003eb6:	c70080e7          	jalr	-912(ra) # 80003b22 <iunlockput>
      return 0;
    80003eba:	4981                	li	s3,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003ebc:	854e                	mv	a0,s3
    80003ebe:	60e6                	ld	ra,88(sp)
    80003ec0:	6446                	ld	s0,80(sp)
    80003ec2:	64a6                	ld	s1,72(sp)
    80003ec4:	6906                	ld	s2,64(sp)
    80003ec6:	79e2                	ld	s3,56(sp)
    80003ec8:	7a42                	ld	s4,48(sp)
    80003eca:	7aa2                	ld	s5,40(sp)
    80003ecc:	7b02                	ld	s6,32(sp)
    80003ece:	6be2                	ld	s7,24(sp)
    80003ed0:	6c42                	ld	s8,16(sp)
    80003ed2:	6ca2                	ld	s9,8(sp)
    80003ed4:	6125                	addi	sp,sp,96
    80003ed6:	8082                	ret
      iunlock(ip);
    80003ed8:	854e                	mv	a0,s3
    80003eda:	00000097          	auipc	ra,0x0
    80003ede:	aa8080e7          	jalr	-1368(ra) # 80003982 <iunlock>
      return ip;
    80003ee2:	bfe9                	j	80003ebc <namex+0x6a>
      iunlockput(ip);
    80003ee4:	854e                	mv	a0,s3
    80003ee6:	00000097          	auipc	ra,0x0
    80003eea:	c3c080e7          	jalr	-964(ra) # 80003b22 <iunlockput>
      return 0;
    80003eee:	89d2                	mv	s3,s4
    80003ef0:	b7f1                	j	80003ebc <namex+0x6a>
  len = path - s;
    80003ef2:	40b48633          	sub	a2,s1,a1
    80003ef6:	00060a1b          	sext.w	s4,a2
  if(len >= DIRSIZ)
    80003efa:	094cd463          	bge	s9,s4,80003f82 <namex+0x130>
    memmove(name, s, DIRSIZ);
    80003efe:	4639                	li	a2,14
    80003f00:	8556                	mv	a0,s5
    80003f02:	ffffd097          	auipc	ra,0xffffd
    80003f06:	fca080e7          	jalr	-54(ra) # 80000ecc <memmove>
  while(*path == '/')
    80003f0a:	0004c783          	lbu	a5,0(s1)
    80003f0e:	01279763          	bne	a5,s2,80003f1c <namex+0xca>
    path++;
    80003f12:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003f14:	0004c783          	lbu	a5,0(s1)
    80003f18:	ff278de3          	beq	a5,s2,80003f12 <namex+0xc0>
    ilock(ip);
    80003f1c:	854e                	mv	a0,s3
    80003f1e:	00000097          	auipc	ra,0x0
    80003f22:	9a2080e7          	jalr	-1630(ra) # 800038c0 <ilock>
    if(ip->type != T_DIR){
    80003f26:	04499783          	lh	a5,68(s3)
    80003f2a:	f98793e3          	bne	a5,s8,80003eb0 <namex+0x5e>
    if(nameiparent && *path == '\0'){
    80003f2e:	000b0563          	beqz	s6,80003f38 <namex+0xe6>
    80003f32:	0004c783          	lbu	a5,0(s1)
    80003f36:	d3cd                	beqz	a5,80003ed8 <namex+0x86>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003f38:	865e                	mv	a2,s7
    80003f3a:	85d6                	mv	a1,s5
    80003f3c:	854e                	mv	a0,s3
    80003f3e:	00000097          	auipc	ra,0x0
    80003f42:	e64080e7          	jalr	-412(ra) # 80003da2 <dirlookup>
    80003f46:	8a2a                	mv	s4,a0
    80003f48:	dd51                	beqz	a0,80003ee4 <namex+0x92>
    iunlockput(ip);
    80003f4a:	854e                	mv	a0,s3
    80003f4c:	00000097          	auipc	ra,0x0
    80003f50:	bd6080e7          	jalr	-1066(ra) # 80003b22 <iunlockput>
    ip = next;
    80003f54:	89d2                	mv	s3,s4
  while(*path == '/')
    80003f56:	0004c783          	lbu	a5,0(s1)
    80003f5a:	05279763          	bne	a5,s2,80003fa8 <namex+0x156>
    path++;
    80003f5e:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003f60:	0004c783          	lbu	a5,0(s1)
    80003f64:	ff278de3          	beq	a5,s2,80003f5e <namex+0x10c>
  if(*path == 0)
    80003f68:	c79d                	beqz	a5,80003f96 <namex+0x144>
    path++;
    80003f6a:	85a6                	mv	a1,s1
  len = path - s;
    80003f6c:	8a5e                	mv	s4,s7
    80003f6e:	865e                	mv	a2,s7
  while(*path != '/' && *path != 0)
    80003f70:	01278963          	beq	a5,s2,80003f82 <namex+0x130>
    80003f74:	dfbd                	beqz	a5,80003ef2 <namex+0xa0>
    path++;
    80003f76:	0485                	addi	s1,s1,1
  while(*path != '/' && *path != 0)
    80003f78:	0004c783          	lbu	a5,0(s1)
    80003f7c:	ff279ce3          	bne	a5,s2,80003f74 <namex+0x122>
    80003f80:	bf8d                	j	80003ef2 <namex+0xa0>
    memmove(name, s, len);
    80003f82:	2601                	sext.w	a2,a2
    80003f84:	8556                	mv	a0,s5
    80003f86:	ffffd097          	auipc	ra,0xffffd
    80003f8a:	f46080e7          	jalr	-186(ra) # 80000ecc <memmove>
    name[len] = 0;
    80003f8e:	9a56                	add	s4,s4,s5
    80003f90:	000a0023          	sb	zero,0(s4)
    80003f94:	bf9d                	j	80003f0a <namex+0xb8>
  if(nameiparent){
    80003f96:	f20b03e3          	beqz	s6,80003ebc <namex+0x6a>
    iput(ip);
    80003f9a:	854e                	mv	a0,s3
    80003f9c:	00000097          	auipc	ra,0x0
    80003fa0:	ade080e7          	jalr	-1314(ra) # 80003a7a <iput>
    return 0;
    80003fa4:	4981                	li	s3,0
    80003fa6:	bf19                	j	80003ebc <namex+0x6a>
  if(*path == 0)
    80003fa8:	d7fd                	beqz	a5,80003f96 <namex+0x144>
  while(*path != '/' && *path != 0)
    80003faa:	0004c783          	lbu	a5,0(s1)
    80003fae:	85a6                	mv	a1,s1
    80003fb0:	b7d1                	j	80003f74 <namex+0x122>

0000000080003fb2 <dirlink>:
{
    80003fb2:	7139                	addi	sp,sp,-64
    80003fb4:	fc06                	sd	ra,56(sp)
    80003fb6:	f822                	sd	s0,48(sp)
    80003fb8:	f426                	sd	s1,40(sp)
    80003fba:	f04a                	sd	s2,32(sp)
    80003fbc:	ec4e                	sd	s3,24(sp)
    80003fbe:	e852                	sd	s4,16(sp)
    80003fc0:	0080                	addi	s0,sp,64
    80003fc2:	892a                	mv	s2,a0
    80003fc4:	8a2e                	mv	s4,a1
    80003fc6:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80003fc8:	4601                	li	a2,0
    80003fca:	00000097          	auipc	ra,0x0
    80003fce:	dd8080e7          	jalr	-552(ra) # 80003da2 <dirlookup>
    80003fd2:	e93d                	bnez	a0,80004048 <dirlink+0x96>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003fd4:	04c92483          	lw	s1,76(s2)
    80003fd8:	c49d                	beqz	s1,80004006 <dirlink+0x54>
    80003fda:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003fdc:	4741                	li	a4,16
    80003fde:	86a6                	mv	a3,s1
    80003fe0:	fc040613          	addi	a2,s0,-64
    80003fe4:	4581                	li	a1,0
    80003fe6:	854a                	mv	a0,s2
    80003fe8:	00000097          	auipc	ra,0x0
    80003fec:	b8c080e7          	jalr	-1140(ra) # 80003b74 <readi>
    80003ff0:	47c1                	li	a5,16
    80003ff2:	06f51163          	bne	a0,a5,80004054 <dirlink+0xa2>
    if(de.inum == 0)
    80003ff6:	fc045783          	lhu	a5,-64(s0)
    80003ffa:	c791                	beqz	a5,80004006 <dirlink+0x54>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003ffc:	24c1                	addiw	s1,s1,16
    80003ffe:	04c92783          	lw	a5,76(s2)
    80004002:	fcf4ede3          	bltu	s1,a5,80003fdc <dirlink+0x2a>
  strncpy(de.name, name, DIRSIZ);
    80004006:	4639                	li	a2,14
    80004008:	85d2                	mv	a1,s4
    8000400a:	fc240513          	addi	a0,s0,-62
    8000400e:	ffffd097          	auipc	ra,0xffffd
    80004012:	f76080e7          	jalr	-138(ra) # 80000f84 <strncpy>
  de.inum = inum;
    80004016:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000401a:	4741                	li	a4,16
    8000401c:	86a6                	mv	a3,s1
    8000401e:	fc040613          	addi	a2,s0,-64
    80004022:	4581                	li	a1,0
    80004024:	854a                	mv	a0,s2
    80004026:	00000097          	auipc	ra,0x0
    8000402a:	c46080e7          	jalr	-954(ra) # 80003c6c <writei>
    8000402e:	872a                	mv	a4,a0
    80004030:	47c1                	li	a5,16
  return 0;
    80004032:	4501                	li	a0,0
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004034:	02f71863          	bne	a4,a5,80004064 <dirlink+0xb2>
}
    80004038:	70e2                	ld	ra,56(sp)
    8000403a:	7442                	ld	s0,48(sp)
    8000403c:	74a2                	ld	s1,40(sp)
    8000403e:	7902                	ld	s2,32(sp)
    80004040:	69e2                	ld	s3,24(sp)
    80004042:	6a42                	ld	s4,16(sp)
    80004044:	6121                	addi	sp,sp,64
    80004046:	8082                	ret
    iput(ip);
    80004048:	00000097          	auipc	ra,0x0
    8000404c:	a32080e7          	jalr	-1486(ra) # 80003a7a <iput>
    return -1;
    80004050:	557d                	li	a0,-1
    80004052:	b7dd                	j	80004038 <dirlink+0x86>
      panic("dirlink read");
    80004054:	00004517          	auipc	a0,0x4
    80004058:	5d450513          	addi	a0,a0,1492 # 80008628 <syscalls+0x1c8>
    8000405c:	ffffc097          	auipc	ra,0xffffc
    80004060:	4ec080e7          	jalr	1260(ra) # 80000548 <panic>
    panic("dirlink");
    80004064:	00004517          	auipc	a0,0x4
    80004068:	6e450513          	addi	a0,a0,1764 # 80008748 <syscalls+0x2e8>
    8000406c:	ffffc097          	auipc	ra,0xffffc
    80004070:	4dc080e7          	jalr	1244(ra) # 80000548 <panic>

0000000080004074 <namei>:

struct inode*
namei(char *path)
{
    80004074:	1101                	addi	sp,sp,-32
    80004076:	ec06                	sd	ra,24(sp)
    80004078:	e822                	sd	s0,16(sp)
    8000407a:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    8000407c:	fe040613          	addi	a2,s0,-32
    80004080:	4581                	li	a1,0
    80004082:	00000097          	auipc	ra,0x0
    80004086:	dd0080e7          	jalr	-560(ra) # 80003e52 <namex>
}
    8000408a:	60e2                	ld	ra,24(sp)
    8000408c:	6442                	ld	s0,16(sp)
    8000408e:	6105                	addi	sp,sp,32
    80004090:	8082                	ret

0000000080004092 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80004092:	1141                	addi	sp,sp,-16
    80004094:	e406                	sd	ra,8(sp)
    80004096:	e022                	sd	s0,0(sp)
    80004098:	0800                	addi	s0,sp,16
    8000409a:	862e                	mv	a2,a1
  return namex(path, 1, name);
    8000409c:	4585                	li	a1,1
    8000409e:	00000097          	auipc	ra,0x0
    800040a2:	db4080e7          	jalr	-588(ra) # 80003e52 <namex>
}
    800040a6:	60a2                	ld	ra,8(sp)
    800040a8:	6402                	ld	s0,0(sp)
    800040aa:	0141                	addi	sp,sp,16
    800040ac:	8082                	ret

00000000800040ae <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    800040ae:	1101                	addi	sp,sp,-32
    800040b0:	ec06                	sd	ra,24(sp)
    800040b2:	e822                	sd	s0,16(sp)
    800040b4:	e426                	sd	s1,8(sp)
    800040b6:	e04a                	sd	s2,0(sp)
    800040b8:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    800040ba:	0023e917          	auipc	s2,0x23e
    800040be:	86690913          	addi	s2,s2,-1946 # 80241920 <log>
    800040c2:	01892583          	lw	a1,24(s2)
    800040c6:	02892503          	lw	a0,40(s2)
    800040ca:	fffff097          	auipc	ra,0xfffff
    800040ce:	ff4080e7          	jalr	-12(ra) # 800030be <bread>
    800040d2:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    800040d4:	02c92683          	lw	a3,44(s2)
    800040d8:	cd34                	sw	a3,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    800040da:	02d05763          	blez	a3,80004108 <write_head+0x5a>
    800040de:	0023e797          	auipc	a5,0x23e
    800040e2:	87278793          	addi	a5,a5,-1934 # 80241950 <log+0x30>
    800040e6:	05c50713          	addi	a4,a0,92
    800040ea:	36fd                	addiw	a3,a3,-1
    800040ec:	1682                	slli	a3,a3,0x20
    800040ee:	9281                	srli	a3,a3,0x20
    800040f0:	068a                	slli	a3,a3,0x2
    800040f2:	0023e617          	auipc	a2,0x23e
    800040f6:	86260613          	addi	a2,a2,-1950 # 80241954 <log+0x34>
    800040fa:	96b2                	add	a3,a3,a2
    hb->block[i] = log.lh.block[i];
    800040fc:	4390                	lw	a2,0(a5)
    800040fe:	c310                	sw	a2,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80004100:	0791                	addi	a5,a5,4
    80004102:	0711                	addi	a4,a4,4
    80004104:	fed79ce3          	bne	a5,a3,800040fc <write_head+0x4e>
  }
  bwrite(buf);
    80004108:	8526                	mv	a0,s1
    8000410a:	fffff097          	auipc	ra,0xfffff
    8000410e:	0a6080e7          	jalr	166(ra) # 800031b0 <bwrite>
  brelse(buf);
    80004112:	8526                	mv	a0,s1
    80004114:	fffff097          	auipc	ra,0xfffff
    80004118:	0da080e7          	jalr	218(ra) # 800031ee <brelse>
}
    8000411c:	60e2                	ld	ra,24(sp)
    8000411e:	6442                	ld	s0,16(sp)
    80004120:	64a2                	ld	s1,8(sp)
    80004122:	6902                	ld	s2,0(sp)
    80004124:	6105                	addi	sp,sp,32
    80004126:	8082                	ret

0000000080004128 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80004128:	0023e797          	auipc	a5,0x23e
    8000412c:	8247a783          	lw	a5,-2012(a5) # 8024194c <log+0x2c>
    80004130:	0af05663          	blez	a5,800041dc <install_trans+0xb4>
{
    80004134:	7139                	addi	sp,sp,-64
    80004136:	fc06                	sd	ra,56(sp)
    80004138:	f822                	sd	s0,48(sp)
    8000413a:	f426                	sd	s1,40(sp)
    8000413c:	f04a                	sd	s2,32(sp)
    8000413e:	ec4e                	sd	s3,24(sp)
    80004140:	e852                	sd	s4,16(sp)
    80004142:	e456                	sd	s5,8(sp)
    80004144:	0080                	addi	s0,sp,64
    80004146:	0023ea97          	auipc	s5,0x23e
    8000414a:	80aa8a93          	addi	s5,s5,-2038 # 80241950 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000414e:	4a01                	li	s4,0
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80004150:	0023d997          	auipc	s3,0x23d
    80004154:	7d098993          	addi	s3,s3,2000 # 80241920 <log>
    80004158:	0189a583          	lw	a1,24(s3)
    8000415c:	014585bb          	addw	a1,a1,s4
    80004160:	2585                	addiw	a1,a1,1
    80004162:	0289a503          	lw	a0,40(s3)
    80004166:	fffff097          	auipc	ra,0xfffff
    8000416a:	f58080e7          	jalr	-168(ra) # 800030be <bread>
    8000416e:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80004170:	000aa583          	lw	a1,0(s5)
    80004174:	0289a503          	lw	a0,40(s3)
    80004178:	fffff097          	auipc	ra,0xfffff
    8000417c:	f46080e7          	jalr	-186(ra) # 800030be <bread>
    80004180:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80004182:	40000613          	li	a2,1024
    80004186:	05890593          	addi	a1,s2,88
    8000418a:	05850513          	addi	a0,a0,88
    8000418e:	ffffd097          	auipc	ra,0xffffd
    80004192:	d3e080e7          	jalr	-706(ra) # 80000ecc <memmove>
    bwrite(dbuf);  // write dst to disk
    80004196:	8526                	mv	a0,s1
    80004198:	fffff097          	auipc	ra,0xfffff
    8000419c:	018080e7          	jalr	24(ra) # 800031b0 <bwrite>
    bunpin(dbuf);
    800041a0:	8526                	mv	a0,s1
    800041a2:	fffff097          	auipc	ra,0xfffff
    800041a6:	126080e7          	jalr	294(ra) # 800032c8 <bunpin>
    brelse(lbuf);
    800041aa:	854a                	mv	a0,s2
    800041ac:	fffff097          	auipc	ra,0xfffff
    800041b0:	042080e7          	jalr	66(ra) # 800031ee <brelse>
    brelse(dbuf);
    800041b4:	8526                	mv	a0,s1
    800041b6:	fffff097          	auipc	ra,0xfffff
    800041ba:	038080e7          	jalr	56(ra) # 800031ee <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800041be:	2a05                	addiw	s4,s4,1
    800041c0:	0a91                	addi	s5,s5,4
    800041c2:	02c9a783          	lw	a5,44(s3)
    800041c6:	f8fa49e3          	blt	s4,a5,80004158 <install_trans+0x30>
}
    800041ca:	70e2                	ld	ra,56(sp)
    800041cc:	7442                	ld	s0,48(sp)
    800041ce:	74a2                	ld	s1,40(sp)
    800041d0:	7902                	ld	s2,32(sp)
    800041d2:	69e2                	ld	s3,24(sp)
    800041d4:	6a42                	ld	s4,16(sp)
    800041d6:	6aa2                	ld	s5,8(sp)
    800041d8:	6121                	addi	sp,sp,64
    800041da:	8082                	ret
    800041dc:	8082                	ret

00000000800041de <initlog>:
{
    800041de:	7179                	addi	sp,sp,-48
    800041e0:	f406                	sd	ra,40(sp)
    800041e2:	f022                	sd	s0,32(sp)
    800041e4:	ec26                	sd	s1,24(sp)
    800041e6:	e84a                	sd	s2,16(sp)
    800041e8:	e44e                	sd	s3,8(sp)
    800041ea:	1800                	addi	s0,sp,48
    800041ec:	892a                	mv	s2,a0
    800041ee:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    800041f0:	0023d497          	auipc	s1,0x23d
    800041f4:	73048493          	addi	s1,s1,1840 # 80241920 <log>
    800041f8:	00004597          	auipc	a1,0x4
    800041fc:	44058593          	addi	a1,a1,1088 # 80008638 <syscalls+0x1d8>
    80004200:	8526                	mv	a0,s1
    80004202:	ffffd097          	auipc	ra,0xffffd
    80004206:	ade080e7          	jalr	-1314(ra) # 80000ce0 <initlock>
  log.start = sb->logstart;
    8000420a:	0149a583          	lw	a1,20(s3)
    8000420e:	cc8c                	sw	a1,24(s1)
  log.size = sb->nlog;
    80004210:	0109a783          	lw	a5,16(s3)
    80004214:	ccdc                	sw	a5,28(s1)
  log.dev = dev;
    80004216:	0324a423          	sw	s2,40(s1)
  struct buf *buf = bread(log.dev, log.start);
    8000421a:	854a                	mv	a0,s2
    8000421c:	fffff097          	auipc	ra,0xfffff
    80004220:	ea2080e7          	jalr	-350(ra) # 800030be <bread>
  log.lh.n = lh->n;
    80004224:	4d3c                	lw	a5,88(a0)
    80004226:	d4dc                	sw	a5,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    80004228:	02f05563          	blez	a5,80004252 <initlog+0x74>
    8000422c:	05c50713          	addi	a4,a0,92
    80004230:	0023d697          	auipc	a3,0x23d
    80004234:	72068693          	addi	a3,a3,1824 # 80241950 <log+0x30>
    80004238:	37fd                	addiw	a5,a5,-1
    8000423a:	1782                	slli	a5,a5,0x20
    8000423c:	9381                	srli	a5,a5,0x20
    8000423e:	078a                	slli	a5,a5,0x2
    80004240:	06050613          	addi	a2,a0,96
    80004244:	97b2                	add	a5,a5,a2
    log.lh.block[i] = lh->block[i];
    80004246:	4310                	lw	a2,0(a4)
    80004248:	c290                	sw	a2,0(a3)
  for (i = 0; i < log.lh.n; i++) {
    8000424a:	0711                	addi	a4,a4,4
    8000424c:	0691                	addi	a3,a3,4
    8000424e:	fef71ce3          	bne	a4,a5,80004246 <initlog+0x68>
  brelse(buf);
    80004252:	fffff097          	auipc	ra,0xfffff
    80004256:	f9c080e7          	jalr	-100(ra) # 800031ee <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(); // if committed, copy from log to disk
    8000425a:	00000097          	auipc	ra,0x0
    8000425e:	ece080e7          	jalr	-306(ra) # 80004128 <install_trans>
  log.lh.n = 0;
    80004262:	0023d797          	auipc	a5,0x23d
    80004266:	6e07a523          	sw	zero,1770(a5) # 8024194c <log+0x2c>
  write_head(); // clear the log
    8000426a:	00000097          	auipc	ra,0x0
    8000426e:	e44080e7          	jalr	-444(ra) # 800040ae <write_head>
}
    80004272:	70a2                	ld	ra,40(sp)
    80004274:	7402                	ld	s0,32(sp)
    80004276:	64e2                	ld	s1,24(sp)
    80004278:	6942                	ld	s2,16(sp)
    8000427a:	69a2                	ld	s3,8(sp)
    8000427c:	6145                	addi	sp,sp,48
    8000427e:	8082                	ret

0000000080004280 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80004280:	1101                	addi	sp,sp,-32
    80004282:	ec06                	sd	ra,24(sp)
    80004284:	e822                	sd	s0,16(sp)
    80004286:	e426                	sd	s1,8(sp)
    80004288:	e04a                	sd	s2,0(sp)
    8000428a:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    8000428c:	0023d517          	auipc	a0,0x23d
    80004290:	69450513          	addi	a0,a0,1684 # 80241920 <log>
    80004294:	ffffd097          	auipc	ra,0xffffd
    80004298:	adc080e7          	jalr	-1316(ra) # 80000d70 <acquire>
  while(1){
    if(log.committing){
    8000429c:	0023d497          	auipc	s1,0x23d
    800042a0:	68448493          	addi	s1,s1,1668 # 80241920 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    800042a4:	4979                	li	s2,30
    800042a6:	a039                	j	800042b4 <begin_op+0x34>
      sleep(&log, &log.lock);
    800042a8:	85a6                	mv	a1,s1
    800042aa:	8526                	mv	a0,s1
    800042ac:	ffffe097          	auipc	ra,0xffffe
    800042b0:	184080e7          	jalr	388(ra) # 80002430 <sleep>
    if(log.committing){
    800042b4:	50dc                	lw	a5,36(s1)
    800042b6:	fbed                	bnez	a5,800042a8 <begin_op+0x28>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    800042b8:	509c                	lw	a5,32(s1)
    800042ba:	0017871b          	addiw	a4,a5,1
    800042be:	0007069b          	sext.w	a3,a4
    800042c2:	0027179b          	slliw	a5,a4,0x2
    800042c6:	9fb9                	addw	a5,a5,a4
    800042c8:	0017979b          	slliw	a5,a5,0x1
    800042cc:	54d8                	lw	a4,44(s1)
    800042ce:	9fb9                	addw	a5,a5,a4
    800042d0:	00f95963          	bge	s2,a5,800042e2 <begin_op+0x62>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    800042d4:	85a6                	mv	a1,s1
    800042d6:	8526                	mv	a0,s1
    800042d8:	ffffe097          	auipc	ra,0xffffe
    800042dc:	158080e7          	jalr	344(ra) # 80002430 <sleep>
    800042e0:	bfd1                	j	800042b4 <begin_op+0x34>
    } else {
      log.outstanding += 1;
    800042e2:	0023d517          	auipc	a0,0x23d
    800042e6:	63e50513          	addi	a0,a0,1598 # 80241920 <log>
    800042ea:	d114                	sw	a3,32(a0)
      release(&log.lock);
    800042ec:	ffffd097          	auipc	ra,0xffffd
    800042f0:	b38080e7          	jalr	-1224(ra) # 80000e24 <release>
      break;
    }
  }
}
    800042f4:	60e2                	ld	ra,24(sp)
    800042f6:	6442                	ld	s0,16(sp)
    800042f8:	64a2                	ld	s1,8(sp)
    800042fa:	6902                	ld	s2,0(sp)
    800042fc:	6105                	addi	sp,sp,32
    800042fe:	8082                	ret

0000000080004300 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80004300:	7139                	addi	sp,sp,-64
    80004302:	fc06                	sd	ra,56(sp)
    80004304:	f822                	sd	s0,48(sp)
    80004306:	f426                	sd	s1,40(sp)
    80004308:	f04a                	sd	s2,32(sp)
    8000430a:	ec4e                	sd	s3,24(sp)
    8000430c:	e852                	sd	s4,16(sp)
    8000430e:	e456                	sd	s5,8(sp)
    80004310:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80004312:	0023d497          	auipc	s1,0x23d
    80004316:	60e48493          	addi	s1,s1,1550 # 80241920 <log>
    8000431a:	8526                	mv	a0,s1
    8000431c:	ffffd097          	auipc	ra,0xffffd
    80004320:	a54080e7          	jalr	-1452(ra) # 80000d70 <acquire>
  log.outstanding -= 1;
    80004324:	509c                	lw	a5,32(s1)
    80004326:	37fd                	addiw	a5,a5,-1
    80004328:	0007891b          	sext.w	s2,a5
    8000432c:	d09c                	sw	a5,32(s1)
  if(log.committing)
    8000432e:	50dc                	lw	a5,36(s1)
    80004330:	efb9                	bnez	a5,8000438e <end_op+0x8e>
    panic("log.committing");
  if(log.outstanding == 0){
    80004332:	06091663          	bnez	s2,8000439e <end_op+0x9e>
    do_commit = 1;
    log.committing = 1;
    80004336:	0023d497          	auipc	s1,0x23d
    8000433a:	5ea48493          	addi	s1,s1,1514 # 80241920 <log>
    8000433e:	4785                	li	a5,1
    80004340:	d0dc                	sw	a5,36(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80004342:	8526                	mv	a0,s1
    80004344:	ffffd097          	auipc	ra,0xffffd
    80004348:	ae0080e7          	jalr	-1312(ra) # 80000e24 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    8000434c:	54dc                	lw	a5,44(s1)
    8000434e:	06f04763          	bgtz	a5,800043bc <end_op+0xbc>
    acquire(&log.lock);
    80004352:	0023d497          	auipc	s1,0x23d
    80004356:	5ce48493          	addi	s1,s1,1486 # 80241920 <log>
    8000435a:	8526                	mv	a0,s1
    8000435c:	ffffd097          	auipc	ra,0xffffd
    80004360:	a14080e7          	jalr	-1516(ra) # 80000d70 <acquire>
    log.committing = 0;
    80004364:	0204a223          	sw	zero,36(s1)
    wakeup(&log);
    80004368:	8526                	mv	a0,s1
    8000436a:	ffffe097          	auipc	ra,0xffffe
    8000436e:	24c080e7          	jalr	588(ra) # 800025b6 <wakeup>
    release(&log.lock);
    80004372:	8526                	mv	a0,s1
    80004374:	ffffd097          	auipc	ra,0xffffd
    80004378:	ab0080e7          	jalr	-1360(ra) # 80000e24 <release>
}
    8000437c:	70e2                	ld	ra,56(sp)
    8000437e:	7442                	ld	s0,48(sp)
    80004380:	74a2                	ld	s1,40(sp)
    80004382:	7902                	ld	s2,32(sp)
    80004384:	69e2                	ld	s3,24(sp)
    80004386:	6a42                	ld	s4,16(sp)
    80004388:	6aa2                	ld	s5,8(sp)
    8000438a:	6121                	addi	sp,sp,64
    8000438c:	8082                	ret
    panic("log.committing");
    8000438e:	00004517          	auipc	a0,0x4
    80004392:	2b250513          	addi	a0,a0,690 # 80008640 <syscalls+0x1e0>
    80004396:	ffffc097          	auipc	ra,0xffffc
    8000439a:	1b2080e7          	jalr	434(ra) # 80000548 <panic>
    wakeup(&log);
    8000439e:	0023d497          	auipc	s1,0x23d
    800043a2:	58248493          	addi	s1,s1,1410 # 80241920 <log>
    800043a6:	8526                	mv	a0,s1
    800043a8:	ffffe097          	auipc	ra,0xffffe
    800043ac:	20e080e7          	jalr	526(ra) # 800025b6 <wakeup>
  release(&log.lock);
    800043b0:	8526                	mv	a0,s1
    800043b2:	ffffd097          	auipc	ra,0xffffd
    800043b6:	a72080e7          	jalr	-1422(ra) # 80000e24 <release>
  if(do_commit){
    800043ba:	b7c9                	j	8000437c <end_op+0x7c>
  for (tail = 0; tail < log.lh.n; tail++) {
    800043bc:	0023da97          	auipc	s5,0x23d
    800043c0:	594a8a93          	addi	s5,s5,1428 # 80241950 <log+0x30>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    800043c4:	0023da17          	auipc	s4,0x23d
    800043c8:	55ca0a13          	addi	s4,s4,1372 # 80241920 <log>
    800043cc:	018a2583          	lw	a1,24(s4)
    800043d0:	012585bb          	addw	a1,a1,s2
    800043d4:	2585                	addiw	a1,a1,1
    800043d6:	028a2503          	lw	a0,40(s4)
    800043da:	fffff097          	auipc	ra,0xfffff
    800043de:	ce4080e7          	jalr	-796(ra) # 800030be <bread>
    800043e2:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    800043e4:	000aa583          	lw	a1,0(s5)
    800043e8:	028a2503          	lw	a0,40(s4)
    800043ec:	fffff097          	auipc	ra,0xfffff
    800043f0:	cd2080e7          	jalr	-814(ra) # 800030be <bread>
    800043f4:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    800043f6:	40000613          	li	a2,1024
    800043fa:	05850593          	addi	a1,a0,88
    800043fe:	05848513          	addi	a0,s1,88
    80004402:	ffffd097          	auipc	ra,0xffffd
    80004406:	aca080e7          	jalr	-1334(ra) # 80000ecc <memmove>
    bwrite(to);  // write the log
    8000440a:	8526                	mv	a0,s1
    8000440c:	fffff097          	auipc	ra,0xfffff
    80004410:	da4080e7          	jalr	-604(ra) # 800031b0 <bwrite>
    brelse(from);
    80004414:	854e                	mv	a0,s3
    80004416:	fffff097          	auipc	ra,0xfffff
    8000441a:	dd8080e7          	jalr	-552(ra) # 800031ee <brelse>
    brelse(to);
    8000441e:	8526                	mv	a0,s1
    80004420:	fffff097          	auipc	ra,0xfffff
    80004424:	dce080e7          	jalr	-562(ra) # 800031ee <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004428:	2905                	addiw	s2,s2,1
    8000442a:	0a91                	addi	s5,s5,4
    8000442c:	02ca2783          	lw	a5,44(s4)
    80004430:	f8f94ee3          	blt	s2,a5,800043cc <end_op+0xcc>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    80004434:	00000097          	auipc	ra,0x0
    80004438:	c7a080e7          	jalr	-902(ra) # 800040ae <write_head>
    install_trans(); // Now install writes to home locations
    8000443c:	00000097          	auipc	ra,0x0
    80004440:	cec080e7          	jalr	-788(ra) # 80004128 <install_trans>
    log.lh.n = 0;
    80004444:	0023d797          	auipc	a5,0x23d
    80004448:	5007a423          	sw	zero,1288(a5) # 8024194c <log+0x2c>
    write_head();    // Erase the transaction from the log
    8000444c:	00000097          	auipc	ra,0x0
    80004450:	c62080e7          	jalr	-926(ra) # 800040ae <write_head>
    80004454:	bdfd                	j	80004352 <end_op+0x52>

0000000080004456 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004456:	1101                	addi	sp,sp,-32
    80004458:	ec06                	sd	ra,24(sp)
    8000445a:	e822                	sd	s0,16(sp)
    8000445c:	e426                	sd	s1,8(sp)
    8000445e:	e04a                	sd	s2,0(sp)
    80004460:	1000                	addi	s0,sp,32
  int i;

  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
    80004462:	0023d717          	auipc	a4,0x23d
    80004466:	4ea72703          	lw	a4,1258(a4) # 8024194c <log+0x2c>
    8000446a:	47f5                	li	a5,29
    8000446c:	08e7c063          	blt	a5,a4,800044ec <log_write+0x96>
    80004470:	84aa                	mv	s1,a0
    80004472:	0023d797          	auipc	a5,0x23d
    80004476:	4ca7a783          	lw	a5,1226(a5) # 8024193c <log+0x1c>
    8000447a:	37fd                	addiw	a5,a5,-1
    8000447c:	06f75863          	bge	a4,a5,800044ec <log_write+0x96>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80004480:	0023d797          	auipc	a5,0x23d
    80004484:	4c07a783          	lw	a5,1216(a5) # 80241940 <log+0x20>
    80004488:	06f05a63          	blez	a5,800044fc <log_write+0xa6>
    panic("log_write outside of trans");

  acquire(&log.lock);
    8000448c:	0023d917          	auipc	s2,0x23d
    80004490:	49490913          	addi	s2,s2,1172 # 80241920 <log>
    80004494:	854a                	mv	a0,s2
    80004496:	ffffd097          	auipc	ra,0xffffd
    8000449a:	8da080e7          	jalr	-1830(ra) # 80000d70 <acquire>
  for (i = 0; i < log.lh.n; i++) {
    8000449e:	02c92603          	lw	a2,44(s2)
    800044a2:	06c05563          	blez	a2,8000450c <log_write+0xb6>
    if (log.lh.block[i] == b->blockno)   // log absorbtion
    800044a6:	44cc                	lw	a1,12(s1)
    800044a8:	0023d717          	auipc	a4,0x23d
    800044ac:	4a870713          	addi	a4,a4,1192 # 80241950 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    800044b0:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorbtion
    800044b2:	4314                	lw	a3,0(a4)
    800044b4:	04b68d63          	beq	a3,a1,8000450e <log_write+0xb8>
  for (i = 0; i < log.lh.n; i++) {
    800044b8:	2785                	addiw	a5,a5,1
    800044ba:	0711                	addi	a4,a4,4
    800044bc:	fec79be3          	bne	a5,a2,800044b2 <log_write+0x5c>
      break;
  }
  log.lh.block[i] = b->blockno;
    800044c0:	0621                	addi	a2,a2,8
    800044c2:	060a                	slli	a2,a2,0x2
    800044c4:	0023d797          	auipc	a5,0x23d
    800044c8:	45c78793          	addi	a5,a5,1116 # 80241920 <log>
    800044cc:	963e                	add	a2,a2,a5
    800044ce:	44dc                	lw	a5,12(s1)
    800044d0:	ca1c                	sw	a5,16(a2)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    800044d2:	8526                	mv	a0,s1
    800044d4:	fffff097          	auipc	ra,0xfffff
    800044d8:	db8080e7          	jalr	-584(ra) # 8000328c <bpin>
    log.lh.n++;
    800044dc:	0023d717          	auipc	a4,0x23d
    800044e0:	44470713          	addi	a4,a4,1092 # 80241920 <log>
    800044e4:	575c                	lw	a5,44(a4)
    800044e6:	2785                	addiw	a5,a5,1
    800044e8:	d75c                	sw	a5,44(a4)
    800044ea:	a83d                	j	80004528 <log_write+0xd2>
    panic("too big a transaction");
    800044ec:	00004517          	auipc	a0,0x4
    800044f0:	16450513          	addi	a0,a0,356 # 80008650 <syscalls+0x1f0>
    800044f4:	ffffc097          	auipc	ra,0xffffc
    800044f8:	054080e7          	jalr	84(ra) # 80000548 <panic>
    panic("log_write outside of trans");
    800044fc:	00004517          	auipc	a0,0x4
    80004500:	16c50513          	addi	a0,a0,364 # 80008668 <syscalls+0x208>
    80004504:	ffffc097          	auipc	ra,0xffffc
    80004508:	044080e7          	jalr	68(ra) # 80000548 <panic>
  for (i = 0; i < log.lh.n; i++) {
    8000450c:	4781                	li	a5,0
  log.lh.block[i] = b->blockno;
    8000450e:	00878713          	addi	a4,a5,8
    80004512:	00271693          	slli	a3,a4,0x2
    80004516:	0023d717          	auipc	a4,0x23d
    8000451a:	40a70713          	addi	a4,a4,1034 # 80241920 <log>
    8000451e:	9736                	add	a4,a4,a3
    80004520:	44d4                	lw	a3,12(s1)
    80004522:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80004524:	faf607e3          	beq	a2,a5,800044d2 <log_write+0x7c>
  }
  release(&log.lock);
    80004528:	0023d517          	auipc	a0,0x23d
    8000452c:	3f850513          	addi	a0,a0,1016 # 80241920 <log>
    80004530:	ffffd097          	auipc	ra,0xffffd
    80004534:	8f4080e7          	jalr	-1804(ra) # 80000e24 <release>
}
    80004538:	60e2                	ld	ra,24(sp)
    8000453a:	6442                	ld	s0,16(sp)
    8000453c:	64a2                	ld	s1,8(sp)
    8000453e:	6902                	ld	s2,0(sp)
    80004540:	6105                	addi	sp,sp,32
    80004542:	8082                	ret

0000000080004544 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80004544:	1101                	addi	sp,sp,-32
    80004546:	ec06                	sd	ra,24(sp)
    80004548:	e822                	sd	s0,16(sp)
    8000454a:	e426                	sd	s1,8(sp)
    8000454c:	e04a                	sd	s2,0(sp)
    8000454e:	1000                	addi	s0,sp,32
    80004550:	84aa                	mv	s1,a0
    80004552:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80004554:	00004597          	auipc	a1,0x4
    80004558:	13458593          	addi	a1,a1,308 # 80008688 <syscalls+0x228>
    8000455c:	0521                	addi	a0,a0,8
    8000455e:	ffffc097          	auipc	ra,0xffffc
    80004562:	782080e7          	jalr	1922(ra) # 80000ce0 <initlock>
  lk->name = name;
    80004566:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    8000456a:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000456e:	0204a423          	sw	zero,40(s1)
}
    80004572:	60e2                	ld	ra,24(sp)
    80004574:	6442                	ld	s0,16(sp)
    80004576:	64a2                	ld	s1,8(sp)
    80004578:	6902                	ld	s2,0(sp)
    8000457a:	6105                	addi	sp,sp,32
    8000457c:	8082                	ret

000000008000457e <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    8000457e:	1101                	addi	sp,sp,-32
    80004580:	ec06                	sd	ra,24(sp)
    80004582:	e822                	sd	s0,16(sp)
    80004584:	e426                	sd	s1,8(sp)
    80004586:	e04a                	sd	s2,0(sp)
    80004588:	1000                	addi	s0,sp,32
    8000458a:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000458c:	00850913          	addi	s2,a0,8
    80004590:	854a                	mv	a0,s2
    80004592:	ffffc097          	auipc	ra,0xffffc
    80004596:	7de080e7          	jalr	2014(ra) # 80000d70 <acquire>
  while (lk->locked) {
    8000459a:	409c                	lw	a5,0(s1)
    8000459c:	cb89                	beqz	a5,800045ae <acquiresleep+0x30>
    sleep(lk, &lk->lk);
    8000459e:	85ca                	mv	a1,s2
    800045a0:	8526                	mv	a0,s1
    800045a2:	ffffe097          	auipc	ra,0xffffe
    800045a6:	e8e080e7          	jalr	-370(ra) # 80002430 <sleep>
  while (lk->locked) {
    800045aa:	409c                	lw	a5,0(s1)
    800045ac:	fbed                	bnez	a5,8000459e <acquiresleep+0x20>
  }
  lk->locked = 1;
    800045ae:	4785                	li	a5,1
    800045b0:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800045b2:	ffffd097          	auipc	ra,0xffffd
    800045b6:	66e080e7          	jalr	1646(ra) # 80001c20 <myproc>
    800045ba:	5d1c                	lw	a5,56(a0)
    800045bc:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    800045be:	854a                	mv	a0,s2
    800045c0:	ffffd097          	auipc	ra,0xffffd
    800045c4:	864080e7          	jalr	-1948(ra) # 80000e24 <release>
}
    800045c8:	60e2                	ld	ra,24(sp)
    800045ca:	6442                	ld	s0,16(sp)
    800045cc:	64a2                	ld	s1,8(sp)
    800045ce:	6902                	ld	s2,0(sp)
    800045d0:	6105                	addi	sp,sp,32
    800045d2:	8082                	ret

00000000800045d4 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800045d4:	1101                	addi	sp,sp,-32
    800045d6:	ec06                	sd	ra,24(sp)
    800045d8:	e822                	sd	s0,16(sp)
    800045da:	e426                	sd	s1,8(sp)
    800045dc:	e04a                	sd	s2,0(sp)
    800045de:	1000                	addi	s0,sp,32
    800045e0:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800045e2:	00850913          	addi	s2,a0,8
    800045e6:	854a                	mv	a0,s2
    800045e8:	ffffc097          	auipc	ra,0xffffc
    800045ec:	788080e7          	jalr	1928(ra) # 80000d70 <acquire>
  lk->locked = 0;
    800045f0:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800045f4:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    800045f8:	8526                	mv	a0,s1
    800045fa:	ffffe097          	auipc	ra,0xffffe
    800045fe:	fbc080e7          	jalr	-68(ra) # 800025b6 <wakeup>
  release(&lk->lk);
    80004602:	854a                	mv	a0,s2
    80004604:	ffffd097          	auipc	ra,0xffffd
    80004608:	820080e7          	jalr	-2016(ra) # 80000e24 <release>
}
    8000460c:	60e2                	ld	ra,24(sp)
    8000460e:	6442                	ld	s0,16(sp)
    80004610:	64a2                	ld	s1,8(sp)
    80004612:	6902                	ld	s2,0(sp)
    80004614:	6105                	addi	sp,sp,32
    80004616:	8082                	ret

0000000080004618 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80004618:	7179                	addi	sp,sp,-48
    8000461a:	f406                	sd	ra,40(sp)
    8000461c:	f022                	sd	s0,32(sp)
    8000461e:	ec26                	sd	s1,24(sp)
    80004620:	e84a                	sd	s2,16(sp)
    80004622:	e44e                	sd	s3,8(sp)
    80004624:	1800                	addi	s0,sp,48
    80004626:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    80004628:	00850913          	addi	s2,a0,8
    8000462c:	854a                	mv	a0,s2
    8000462e:	ffffc097          	auipc	ra,0xffffc
    80004632:	742080e7          	jalr	1858(ra) # 80000d70 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004636:	409c                	lw	a5,0(s1)
    80004638:	ef99                	bnez	a5,80004656 <holdingsleep+0x3e>
    8000463a:	4481                	li	s1,0
  release(&lk->lk);
    8000463c:	854a                	mv	a0,s2
    8000463e:	ffffc097          	auipc	ra,0xffffc
    80004642:	7e6080e7          	jalr	2022(ra) # 80000e24 <release>
  return r;
}
    80004646:	8526                	mv	a0,s1
    80004648:	70a2                	ld	ra,40(sp)
    8000464a:	7402                	ld	s0,32(sp)
    8000464c:	64e2                	ld	s1,24(sp)
    8000464e:	6942                	ld	s2,16(sp)
    80004650:	69a2                	ld	s3,8(sp)
    80004652:	6145                	addi	sp,sp,48
    80004654:	8082                	ret
  r = lk->locked && (lk->pid == myproc()->pid);
    80004656:	0284a983          	lw	s3,40(s1)
    8000465a:	ffffd097          	auipc	ra,0xffffd
    8000465e:	5c6080e7          	jalr	1478(ra) # 80001c20 <myproc>
    80004662:	5d04                	lw	s1,56(a0)
    80004664:	413484b3          	sub	s1,s1,s3
    80004668:	0014b493          	seqz	s1,s1
    8000466c:	bfc1                	j	8000463c <holdingsleep+0x24>

000000008000466e <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    8000466e:	1141                	addi	sp,sp,-16
    80004670:	e406                	sd	ra,8(sp)
    80004672:	e022                	sd	s0,0(sp)
    80004674:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80004676:	00004597          	auipc	a1,0x4
    8000467a:	02258593          	addi	a1,a1,34 # 80008698 <syscalls+0x238>
    8000467e:	0023d517          	auipc	a0,0x23d
    80004682:	3ea50513          	addi	a0,a0,1002 # 80241a68 <ftable>
    80004686:	ffffc097          	auipc	ra,0xffffc
    8000468a:	65a080e7          	jalr	1626(ra) # 80000ce0 <initlock>
}
    8000468e:	60a2                	ld	ra,8(sp)
    80004690:	6402                	ld	s0,0(sp)
    80004692:	0141                	addi	sp,sp,16
    80004694:	8082                	ret

0000000080004696 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80004696:	1101                	addi	sp,sp,-32
    80004698:	ec06                	sd	ra,24(sp)
    8000469a:	e822                	sd	s0,16(sp)
    8000469c:	e426                	sd	s1,8(sp)
    8000469e:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    800046a0:	0023d517          	auipc	a0,0x23d
    800046a4:	3c850513          	addi	a0,a0,968 # 80241a68 <ftable>
    800046a8:	ffffc097          	auipc	ra,0xffffc
    800046ac:	6c8080e7          	jalr	1736(ra) # 80000d70 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800046b0:	0023d497          	auipc	s1,0x23d
    800046b4:	3d048493          	addi	s1,s1,976 # 80241a80 <ftable+0x18>
    800046b8:	0023e717          	auipc	a4,0x23e
    800046bc:	36870713          	addi	a4,a4,872 # 80242a20 <ftable+0xfb8>
    if(f->ref == 0){
    800046c0:	40dc                	lw	a5,4(s1)
    800046c2:	cf99                	beqz	a5,800046e0 <filealloc+0x4a>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800046c4:	02848493          	addi	s1,s1,40
    800046c8:	fee49ce3          	bne	s1,a4,800046c0 <filealloc+0x2a>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    800046cc:	0023d517          	auipc	a0,0x23d
    800046d0:	39c50513          	addi	a0,a0,924 # 80241a68 <ftable>
    800046d4:	ffffc097          	auipc	ra,0xffffc
    800046d8:	750080e7          	jalr	1872(ra) # 80000e24 <release>
  return 0;
    800046dc:	4481                	li	s1,0
    800046de:	a819                	j	800046f4 <filealloc+0x5e>
      f->ref = 1;
    800046e0:	4785                	li	a5,1
    800046e2:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800046e4:	0023d517          	auipc	a0,0x23d
    800046e8:	38450513          	addi	a0,a0,900 # 80241a68 <ftable>
    800046ec:	ffffc097          	auipc	ra,0xffffc
    800046f0:	738080e7          	jalr	1848(ra) # 80000e24 <release>
}
    800046f4:	8526                	mv	a0,s1
    800046f6:	60e2                	ld	ra,24(sp)
    800046f8:	6442                	ld	s0,16(sp)
    800046fa:	64a2                	ld	s1,8(sp)
    800046fc:	6105                	addi	sp,sp,32
    800046fe:	8082                	ret

0000000080004700 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    80004700:	1101                	addi	sp,sp,-32
    80004702:	ec06                	sd	ra,24(sp)
    80004704:	e822                	sd	s0,16(sp)
    80004706:	e426                	sd	s1,8(sp)
    80004708:	1000                	addi	s0,sp,32
    8000470a:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    8000470c:	0023d517          	auipc	a0,0x23d
    80004710:	35c50513          	addi	a0,a0,860 # 80241a68 <ftable>
    80004714:	ffffc097          	auipc	ra,0xffffc
    80004718:	65c080e7          	jalr	1628(ra) # 80000d70 <acquire>
  if(f->ref < 1)
    8000471c:	40dc                	lw	a5,4(s1)
    8000471e:	02f05263          	blez	a5,80004742 <filedup+0x42>
    panic("filedup");
  f->ref++;
    80004722:	2785                	addiw	a5,a5,1
    80004724:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80004726:	0023d517          	auipc	a0,0x23d
    8000472a:	34250513          	addi	a0,a0,834 # 80241a68 <ftable>
    8000472e:	ffffc097          	auipc	ra,0xffffc
    80004732:	6f6080e7          	jalr	1782(ra) # 80000e24 <release>
  return f;
}
    80004736:	8526                	mv	a0,s1
    80004738:	60e2                	ld	ra,24(sp)
    8000473a:	6442                	ld	s0,16(sp)
    8000473c:	64a2                	ld	s1,8(sp)
    8000473e:	6105                	addi	sp,sp,32
    80004740:	8082                	ret
    panic("filedup");
    80004742:	00004517          	auipc	a0,0x4
    80004746:	f5e50513          	addi	a0,a0,-162 # 800086a0 <syscalls+0x240>
    8000474a:	ffffc097          	auipc	ra,0xffffc
    8000474e:	dfe080e7          	jalr	-514(ra) # 80000548 <panic>

0000000080004752 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80004752:	7139                	addi	sp,sp,-64
    80004754:	fc06                	sd	ra,56(sp)
    80004756:	f822                	sd	s0,48(sp)
    80004758:	f426                	sd	s1,40(sp)
    8000475a:	f04a                	sd	s2,32(sp)
    8000475c:	ec4e                	sd	s3,24(sp)
    8000475e:	e852                	sd	s4,16(sp)
    80004760:	e456                	sd	s5,8(sp)
    80004762:	0080                	addi	s0,sp,64
    80004764:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80004766:	0023d517          	auipc	a0,0x23d
    8000476a:	30250513          	addi	a0,a0,770 # 80241a68 <ftable>
    8000476e:	ffffc097          	auipc	ra,0xffffc
    80004772:	602080e7          	jalr	1538(ra) # 80000d70 <acquire>
  if(f->ref < 1)
    80004776:	40dc                	lw	a5,4(s1)
    80004778:	06f05163          	blez	a5,800047da <fileclose+0x88>
    panic("fileclose");
  if(--f->ref > 0){
    8000477c:	37fd                	addiw	a5,a5,-1
    8000477e:	0007871b          	sext.w	a4,a5
    80004782:	c0dc                	sw	a5,4(s1)
    80004784:	06e04363          	bgtz	a4,800047ea <fileclose+0x98>
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004788:	0004a903          	lw	s2,0(s1)
    8000478c:	0094ca83          	lbu	s5,9(s1)
    80004790:	0104ba03          	ld	s4,16(s1)
    80004794:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    80004798:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    8000479c:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    800047a0:	0023d517          	auipc	a0,0x23d
    800047a4:	2c850513          	addi	a0,a0,712 # 80241a68 <ftable>
    800047a8:	ffffc097          	auipc	ra,0xffffc
    800047ac:	67c080e7          	jalr	1660(ra) # 80000e24 <release>

  if(ff.type == FD_PIPE){
    800047b0:	4785                	li	a5,1
    800047b2:	04f90d63          	beq	s2,a5,8000480c <fileclose+0xba>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    800047b6:	3979                	addiw	s2,s2,-2
    800047b8:	4785                	li	a5,1
    800047ba:	0527e063          	bltu	a5,s2,800047fa <fileclose+0xa8>
    begin_op();
    800047be:	00000097          	auipc	ra,0x0
    800047c2:	ac2080e7          	jalr	-1342(ra) # 80004280 <begin_op>
    iput(ff.ip);
    800047c6:	854e                	mv	a0,s3
    800047c8:	fffff097          	auipc	ra,0xfffff
    800047cc:	2b2080e7          	jalr	690(ra) # 80003a7a <iput>
    end_op();
    800047d0:	00000097          	auipc	ra,0x0
    800047d4:	b30080e7          	jalr	-1232(ra) # 80004300 <end_op>
    800047d8:	a00d                	j	800047fa <fileclose+0xa8>
    panic("fileclose");
    800047da:	00004517          	auipc	a0,0x4
    800047de:	ece50513          	addi	a0,a0,-306 # 800086a8 <syscalls+0x248>
    800047e2:	ffffc097          	auipc	ra,0xffffc
    800047e6:	d66080e7          	jalr	-666(ra) # 80000548 <panic>
    release(&ftable.lock);
    800047ea:	0023d517          	auipc	a0,0x23d
    800047ee:	27e50513          	addi	a0,a0,638 # 80241a68 <ftable>
    800047f2:	ffffc097          	auipc	ra,0xffffc
    800047f6:	632080e7          	jalr	1586(ra) # 80000e24 <release>
  }
}
    800047fa:	70e2                	ld	ra,56(sp)
    800047fc:	7442                	ld	s0,48(sp)
    800047fe:	74a2                	ld	s1,40(sp)
    80004800:	7902                	ld	s2,32(sp)
    80004802:	69e2                	ld	s3,24(sp)
    80004804:	6a42                	ld	s4,16(sp)
    80004806:	6aa2                	ld	s5,8(sp)
    80004808:	6121                	addi	sp,sp,64
    8000480a:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    8000480c:	85d6                	mv	a1,s5
    8000480e:	8552                	mv	a0,s4
    80004810:	00000097          	auipc	ra,0x0
    80004814:	372080e7          	jalr	882(ra) # 80004b82 <pipeclose>
    80004818:	b7cd                	j	800047fa <fileclose+0xa8>

000000008000481a <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    8000481a:	715d                	addi	sp,sp,-80
    8000481c:	e486                	sd	ra,72(sp)
    8000481e:	e0a2                	sd	s0,64(sp)
    80004820:	fc26                	sd	s1,56(sp)
    80004822:	f84a                	sd	s2,48(sp)
    80004824:	f44e                	sd	s3,40(sp)
    80004826:	0880                	addi	s0,sp,80
    80004828:	84aa                	mv	s1,a0
    8000482a:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    8000482c:	ffffd097          	auipc	ra,0xffffd
    80004830:	3f4080e7          	jalr	1012(ra) # 80001c20 <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    80004834:	409c                	lw	a5,0(s1)
    80004836:	37f9                	addiw	a5,a5,-2
    80004838:	4705                	li	a4,1
    8000483a:	04f76763          	bltu	a4,a5,80004888 <filestat+0x6e>
    8000483e:	892a                	mv	s2,a0
    ilock(f->ip);
    80004840:	6c88                	ld	a0,24(s1)
    80004842:	fffff097          	auipc	ra,0xfffff
    80004846:	07e080e7          	jalr	126(ra) # 800038c0 <ilock>
    stati(f->ip, &st);
    8000484a:	fb840593          	addi	a1,s0,-72
    8000484e:	6c88                	ld	a0,24(s1)
    80004850:	fffff097          	auipc	ra,0xfffff
    80004854:	2fa080e7          	jalr	762(ra) # 80003b4a <stati>
    iunlock(f->ip);
    80004858:	6c88                	ld	a0,24(s1)
    8000485a:	fffff097          	auipc	ra,0xfffff
    8000485e:	128080e7          	jalr	296(ra) # 80003982 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80004862:	46e1                	li	a3,24
    80004864:	fb840613          	addi	a2,s0,-72
    80004868:	85ce                	mv	a1,s3
    8000486a:	05093503          	ld	a0,80(s2)
    8000486e:	ffffd097          	auipc	ra,0xffffd
    80004872:	19e080e7          	jalr	414(ra) # 80001a0c <copyout>
    80004876:	41f5551b          	sraiw	a0,a0,0x1f
      return -1;
    return 0;
  }
  return -1;
}
    8000487a:	60a6                	ld	ra,72(sp)
    8000487c:	6406                	ld	s0,64(sp)
    8000487e:	74e2                	ld	s1,56(sp)
    80004880:	7942                	ld	s2,48(sp)
    80004882:	79a2                	ld	s3,40(sp)
    80004884:	6161                	addi	sp,sp,80
    80004886:	8082                	ret
  return -1;
    80004888:	557d                	li	a0,-1
    8000488a:	bfc5                	j	8000487a <filestat+0x60>

000000008000488c <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    8000488c:	7179                	addi	sp,sp,-48
    8000488e:	f406                	sd	ra,40(sp)
    80004890:	f022                	sd	s0,32(sp)
    80004892:	ec26                	sd	s1,24(sp)
    80004894:	e84a                	sd	s2,16(sp)
    80004896:	e44e                	sd	s3,8(sp)
    80004898:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    8000489a:	00854783          	lbu	a5,8(a0)
    8000489e:	c3d5                	beqz	a5,80004942 <fileread+0xb6>
    800048a0:	84aa                	mv	s1,a0
    800048a2:	89ae                	mv	s3,a1
    800048a4:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    800048a6:	411c                	lw	a5,0(a0)
    800048a8:	4705                	li	a4,1
    800048aa:	04e78963          	beq	a5,a4,800048fc <fileread+0x70>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800048ae:	470d                	li	a4,3
    800048b0:	04e78d63          	beq	a5,a4,8000490a <fileread+0x7e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    800048b4:	4709                	li	a4,2
    800048b6:	06e79e63          	bne	a5,a4,80004932 <fileread+0xa6>
    ilock(f->ip);
    800048ba:	6d08                	ld	a0,24(a0)
    800048bc:	fffff097          	auipc	ra,0xfffff
    800048c0:	004080e7          	jalr	4(ra) # 800038c0 <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    800048c4:	874a                	mv	a4,s2
    800048c6:	5094                	lw	a3,32(s1)
    800048c8:	864e                	mv	a2,s3
    800048ca:	4585                	li	a1,1
    800048cc:	6c88                	ld	a0,24(s1)
    800048ce:	fffff097          	auipc	ra,0xfffff
    800048d2:	2a6080e7          	jalr	678(ra) # 80003b74 <readi>
    800048d6:	892a                	mv	s2,a0
    800048d8:	00a05563          	blez	a0,800048e2 <fileread+0x56>
      f->off += r;
    800048dc:	509c                	lw	a5,32(s1)
    800048de:	9fa9                	addw	a5,a5,a0
    800048e0:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    800048e2:	6c88                	ld	a0,24(s1)
    800048e4:	fffff097          	auipc	ra,0xfffff
    800048e8:	09e080e7          	jalr	158(ra) # 80003982 <iunlock>
  } else {
    panic("fileread");
  }

  return r;
}
    800048ec:	854a                	mv	a0,s2
    800048ee:	70a2                	ld	ra,40(sp)
    800048f0:	7402                	ld	s0,32(sp)
    800048f2:	64e2                	ld	s1,24(sp)
    800048f4:	6942                	ld	s2,16(sp)
    800048f6:	69a2                	ld	s3,8(sp)
    800048f8:	6145                	addi	sp,sp,48
    800048fa:	8082                	ret
    r = piperead(f->pipe, addr, n);
    800048fc:	6908                	ld	a0,16(a0)
    800048fe:	00000097          	auipc	ra,0x0
    80004902:	418080e7          	jalr	1048(ra) # 80004d16 <piperead>
    80004906:	892a                	mv	s2,a0
    80004908:	b7d5                	j	800048ec <fileread+0x60>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    8000490a:	02451783          	lh	a5,36(a0)
    8000490e:	03079693          	slli	a3,a5,0x30
    80004912:	92c1                	srli	a3,a3,0x30
    80004914:	4725                	li	a4,9
    80004916:	02d76863          	bltu	a4,a3,80004946 <fileread+0xba>
    8000491a:	0792                	slli	a5,a5,0x4
    8000491c:	0023d717          	auipc	a4,0x23d
    80004920:	0ac70713          	addi	a4,a4,172 # 802419c8 <devsw>
    80004924:	97ba                	add	a5,a5,a4
    80004926:	639c                	ld	a5,0(a5)
    80004928:	c38d                	beqz	a5,8000494a <fileread+0xbe>
    r = devsw[f->major].read(1, addr, n);
    8000492a:	4505                	li	a0,1
    8000492c:	9782                	jalr	a5
    8000492e:	892a                	mv	s2,a0
    80004930:	bf75                	j	800048ec <fileread+0x60>
    panic("fileread");
    80004932:	00004517          	auipc	a0,0x4
    80004936:	d8650513          	addi	a0,a0,-634 # 800086b8 <syscalls+0x258>
    8000493a:	ffffc097          	auipc	ra,0xffffc
    8000493e:	c0e080e7          	jalr	-1010(ra) # 80000548 <panic>
    return -1;
    80004942:	597d                	li	s2,-1
    80004944:	b765                	j	800048ec <fileread+0x60>
      return -1;
    80004946:	597d                	li	s2,-1
    80004948:	b755                	j	800048ec <fileread+0x60>
    8000494a:	597d                	li	s2,-1
    8000494c:	b745                	j	800048ec <fileread+0x60>

000000008000494e <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    8000494e:	00954783          	lbu	a5,9(a0)
    80004952:	14078563          	beqz	a5,80004a9c <filewrite+0x14e>
{
    80004956:	715d                	addi	sp,sp,-80
    80004958:	e486                	sd	ra,72(sp)
    8000495a:	e0a2                	sd	s0,64(sp)
    8000495c:	fc26                	sd	s1,56(sp)
    8000495e:	f84a                	sd	s2,48(sp)
    80004960:	f44e                	sd	s3,40(sp)
    80004962:	f052                	sd	s4,32(sp)
    80004964:	ec56                	sd	s5,24(sp)
    80004966:	e85a                	sd	s6,16(sp)
    80004968:	e45e                	sd	s7,8(sp)
    8000496a:	e062                	sd	s8,0(sp)
    8000496c:	0880                	addi	s0,sp,80
    8000496e:	892a                	mv	s2,a0
    80004970:	8aae                	mv	s5,a1
    80004972:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    80004974:	411c                	lw	a5,0(a0)
    80004976:	4705                	li	a4,1
    80004978:	02e78263          	beq	a5,a4,8000499c <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    8000497c:	470d                	li	a4,3
    8000497e:	02e78563          	beq	a5,a4,800049a8 <filewrite+0x5a>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    80004982:	4709                	li	a4,2
    80004984:	10e79463          	bne	a5,a4,80004a8c <filewrite+0x13e>
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    80004988:	0ec05e63          	blez	a2,80004a84 <filewrite+0x136>
    int i = 0;
    8000498c:	4981                	li	s3,0
    8000498e:	6b05                	lui	s6,0x1
    80004990:	c00b0b13          	addi	s6,s6,-1024 # c00 <_entry-0x7ffff400>
    80004994:	6b85                	lui	s7,0x1
    80004996:	c00b8b9b          	addiw	s7,s7,-1024
    8000499a:	a851                	j	80004a2e <filewrite+0xe0>
    ret = pipewrite(f->pipe, addr, n);
    8000499c:	6908                	ld	a0,16(a0)
    8000499e:	00000097          	auipc	ra,0x0
    800049a2:	254080e7          	jalr	596(ra) # 80004bf2 <pipewrite>
    800049a6:	a85d                	j	80004a5c <filewrite+0x10e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    800049a8:	02451783          	lh	a5,36(a0)
    800049ac:	03079693          	slli	a3,a5,0x30
    800049b0:	92c1                	srli	a3,a3,0x30
    800049b2:	4725                	li	a4,9
    800049b4:	0ed76663          	bltu	a4,a3,80004aa0 <filewrite+0x152>
    800049b8:	0792                	slli	a5,a5,0x4
    800049ba:	0023d717          	auipc	a4,0x23d
    800049be:	00e70713          	addi	a4,a4,14 # 802419c8 <devsw>
    800049c2:	97ba                	add	a5,a5,a4
    800049c4:	679c                	ld	a5,8(a5)
    800049c6:	cff9                	beqz	a5,80004aa4 <filewrite+0x156>
    ret = devsw[f->major].write(1, addr, n);
    800049c8:	4505                	li	a0,1
    800049ca:	9782                	jalr	a5
    800049cc:	a841                	j	80004a5c <filewrite+0x10e>
    800049ce:	00048c1b          	sext.w	s8,s1
      int n1 = n - i;
      if(n1 > max)
        n1 = max;

      begin_op();
    800049d2:	00000097          	auipc	ra,0x0
    800049d6:	8ae080e7          	jalr	-1874(ra) # 80004280 <begin_op>
      ilock(f->ip);
    800049da:	01893503          	ld	a0,24(s2)
    800049de:	fffff097          	auipc	ra,0xfffff
    800049e2:	ee2080e7          	jalr	-286(ra) # 800038c0 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800049e6:	8762                	mv	a4,s8
    800049e8:	02092683          	lw	a3,32(s2)
    800049ec:	01598633          	add	a2,s3,s5
    800049f0:	4585                	li	a1,1
    800049f2:	01893503          	ld	a0,24(s2)
    800049f6:	fffff097          	auipc	ra,0xfffff
    800049fa:	276080e7          	jalr	630(ra) # 80003c6c <writei>
    800049fe:	84aa                	mv	s1,a0
    80004a00:	02a05f63          	blez	a0,80004a3e <filewrite+0xf0>
        f->off += r;
    80004a04:	02092783          	lw	a5,32(s2)
    80004a08:	9fa9                	addw	a5,a5,a0
    80004a0a:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004a0e:	01893503          	ld	a0,24(s2)
    80004a12:	fffff097          	auipc	ra,0xfffff
    80004a16:	f70080e7          	jalr	-144(ra) # 80003982 <iunlock>
      end_op();
    80004a1a:	00000097          	auipc	ra,0x0
    80004a1e:	8e6080e7          	jalr	-1818(ra) # 80004300 <end_op>

      if(r < 0)
        break;
      if(r != n1)
    80004a22:	049c1963          	bne	s8,s1,80004a74 <filewrite+0x126>
        panic("short filewrite");
      i += r;
    80004a26:	013489bb          	addw	s3,s1,s3
    while(i < n){
    80004a2a:	0349d663          	bge	s3,s4,80004a56 <filewrite+0x108>
      int n1 = n - i;
    80004a2e:	413a07bb          	subw	a5,s4,s3
      if(n1 > max)
    80004a32:	84be                	mv	s1,a5
    80004a34:	2781                	sext.w	a5,a5
    80004a36:	f8fb5ce3          	bge	s6,a5,800049ce <filewrite+0x80>
    80004a3a:	84de                	mv	s1,s7
    80004a3c:	bf49                	j	800049ce <filewrite+0x80>
      iunlock(f->ip);
    80004a3e:	01893503          	ld	a0,24(s2)
    80004a42:	fffff097          	auipc	ra,0xfffff
    80004a46:	f40080e7          	jalr	-192(ra) # 80003982 <iunlock>
      end_op();
    80004a4a:	00000097          	auipc	ra,0x0
    80004a4e:	8b6080e7          	jalr	-1866(ra) # 80004300 <end_op>
      if(r < 0)
    80004a52:	fc04d8e3          	bgez	s1,80004a22 <filewrite+0xd4>
    }
    ret = (i == n ? n : -1);
    80004a56:	8552                	mv	a0,s4
    80004a58:	033a1863          	bne	s4,s3,80004a88 <filewrite+0x13a>
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004a5c:	60a6                	ld	ra,72(sp)
    80004a5e:	6406                	ld	s0,64(sp)
    80004a60:	74e2                	ld	s1,56(sp)
    80004a62:	7942                	ld	s2,48(sp)
    80004a64:	79a2                	ld	s3,40(sp)
    80004a66:	7a02                	ld	s4,32(sp)
    80004a68:	6ae2                	ld	s5,24(sp)
    80004a6a:	6b42                	ld	s6,16(sp)
    80004a6c:	6ba2                	ld	s7,8(sp)
    80004a6e:	6c02                	ld	s8,0(sp)
    80004a70:	6161                	addi	sp,sp,80
    80004a72:	8082                	ret
        panic("short filewrite");
    80004a74:	00004517          	auipc	a0,0x4
    80004a78:	c5450513          	addi	a0,a0,-940 # 800086c8 <syscalls+0x268>
    80004a7c:	ffffc097          	auipc	ra,0xffffc
    80004a80:	acc080e7          	jalr	-1332(ra) # 80000548 <panic>
    int i = 0;
    80004a84:	4981                	li	s3,0
    80004a86:	bfc1                	j	80004a56 <filewrite+0x108>
    ret = (i == n ? n : -1);
    80004a88:	557d                	li	a0,-1
    80004a8a:	bfc9                	j	80004a5c <filewrite+0x10e>
    panic("filewrite");
    80004a8c:	00004517          	auipc	a0,0x4
    80004a90:	c4c50513          	addi	a0,a0,-948 # 800086d8 <syscalls+0x278>
    80004a94:	ffffc097          	auipc	ra,0xffffc
    80004a98:	ab4080e7          	jalr	-1356(ra) # 80000548 <panic>
    return -1;
    80004a9c:	557d                	li	a0,-1
}
    80004a9e:	8082                	ret
      return -1;
    80004aa0:	557d                	li	a0,-1
    80004aa2:	bf6d                	j	80004a5c <filewrite+0x10e>
    80004aa4:	557d                	li	a0,-1
    80004aa6:	bf5d                	j	80004a5c <filewrite+0x10e>

0000000080004aa8 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004aa8:	7179                	addi	sp,sp,-48
    80004aaa:	f406                	sd	ra,40(sp)
    80004aac:	f022                	sd	s0,32(sp)
    80004aae:	ec26                	sd	s1,24(sp)
    80004ab0:	e84a                	sd	s2,16(sp)
    80004ab2:	e44e                	sd	s3,8(sp)
    80004ab4:	e052                	sd	s4,0(sp)
    80004ab6:	1800                	addi	s0,sp,48
    80004ab8:	84aa                	mv	s1,a0
    80004aba:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004abc:	0005b023          	sd	zero,0(a1)
    80004ac0:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004ac4:	00000097          	auipc	ra,0x0
    80004ac8:	bd2080e7          	jalr	-1070(ra) # 80004696 <filealloc>
    80004acc:	e088                	sd	a0,0(s1)
    80004ace:	c551                	beqz	a0,80004b5a <pipealloc+0xb2>
    80004ad0:	00000097          	auipc	ra,0x0
    80004ad4:	bc6080e7          	jalr	-1082(ra) # 80004696 <filealloc>
    80004ad8:	00aa3023          	sd	a0,0(s4)
    80004adc:	c92d                	beqz	a0,80004b4e <pipealloc+0xa6>
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80004ade:	ffffc097          	auipc	ra,0xffffc
    80004ae2:	09e080e7          	jalr	158(ra) # 80000b7c <kalloc>
    80004ae6:	892a                	mv	s2,a0
    80004ae8:	c125                	beqz	a0,80004b48 <pipealloc+0xa0>
    goto bad;
  pi->readopen = 1;
    80004aea:	4985                	li	s3,1
    80004aec:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004af0:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004af4:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004af8:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004afc:	00004597          	auipc	a1,0x4
    80004b00:	bec58593          	addi	a1,a1,-1044 # 800086e8 <syscalls+0x288>
    80004b04:	ffffc097          	auipc	ra,0xffffc
    80004b08:	1dc080e7          	jalr	476(ra) # 80000ce0 <initlock>
  (*f0)->type = FD_PIPE;
    80004b0c:	609c                	ld	a5,0(s1)
    80004b0e:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004b12:	609c                	ld	a5,0(s1)
    80004b14:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004b18:	609c                	ld	a5,0(s1)
    80004b1a:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004b1e:	609c                	ld	a5,0(s1)
    80004b20:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004b24:	000a3783          	ld	a5,0(s4)
    80004b28:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004b2c:	000a3783          	ld	a5,0(s4)
    80004b30:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004b34:	000a3783          	ld	a5,0(s4)
    80004b38:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004b3c:	000a3783          	ld	a5,0(s4)
    80004b40:	0127b823          	sd	s2,16(a5)
  return 0;
    80004b44:	4501                	li	a0,0
    80004b46:	a025                	j	80004b6e <pipealloc+0xc6>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    80004b48:	6088                	ld	a0,0(s1)
    80004b4a:	e501                	bnez	a0,80004b52 <pipealloc+0xaa>
    80004b4c:	a039                	j	80004b5a <pipealloc+0xb2>
    80004b4e:	6088                	ld	a0,0(s1)
    80004b50:	c51d                	beqz	a0,80004b7e <pipealloc+0xd6>
    fileclose(*f0);
    80004b52:	00000097          	auipc	ra,0x0
    80004b56:	c00080e7          	jalr	-1024(ra) # 80004752 <fileclose>
  if(*f1)
    80004b5a:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004b5e:	557d                	li	a0,-1
  if(*f1)
    80004b60:	c799                	beqz	a5,80004b6e <pipealloc+0xc6>
    fileclose(*f1);
    80004b62:	853e                	mv	a0,a5
    80004b64:	00000097          	auipc	ra,0x0
    80004b68:	bee080e7          	jalr	-1042(ra) # 80004752 <fileclose>
  return -1;
    80004b6c:	557d                	li	a0,-1
}
    80004b6e:	70a2                	ld	ra,40(sp)
    80004b70:	7402                	ld	s0,32(sp)
    80004b72:	64e2                	ld	s1,24(sp)
    80004b74:	6942                	ld	s2,16(sp)
    80004b76:	69a2                	ld	s3,8(sp)
    80004b78:	6a02                	ld	s4,0(sp)
    80004b7a:	6145                	addi	sp,sp,48
    80004b7c:	8082                	ret
  return -1;
    80004b7e:	557d                	li	a0,-1
    80004b80:	b7fd                	j	80004b6e <pipealloc+0xc6>

0000000080004b82 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004b82:	1101                	addi	sp,sp,-32
    80004b84:	ec06                	sd	ra,24(sp)
    80004b86:	e822                	sd	s0,16(sp)
    80004b88:	e426                	sd	s1,8(sp)
    80004b8a:	e04a                	sd	s2,0(sp)
    80004b8c:	1000                	addi	s0,sp,32
    80004b8e:	84aa                	mv	s1,a0
    80004b90:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004b92:	ffffc097          	auipc	ra,0xffffc
    80004b96:	1de080e7          	jalr	478(ra) # 80000d70 <acquire>
  if(writable){
    80004b9a:	02090d63          	beqz	s2,80004bd4 <pipeclose+0x52>
    pi->writeopen = 0;
    80004b9e:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004ba2:	21848513          	addi	a0,s1,536
    80004ba6:	ffffe097          	auipc	ra,0xffffe
    80004baa:	a10080e7          	jalr	-1520(ra) # 800025b6 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    80004bae:	2204b783          	ld	a5,544(s1)
    80004bb2:	eb95                	bnez	a5,80004be6 <pipeclose+0x64>
    release(&pi->lock);
    80004bb4:	8526                	mv	a0,s1
    80004bb6:	ffffc097          	auipc	ra,0xffffc
    80004bba:	26e080e7          	jalr	622(ra) # 80000e24 <release>
    kfree((char*)pi);
    80004bbe:	8526                	mv	a0,s1
    80004bc0:	ffffc097          	auipc	ra,0xffffc
    80004bc4:	e64080e7          	jalr	-412(ra) # 80000a24 <kfree>
  } else
    release(&pi->lock);
}
    80004bc8:	60e2                	ld	ra,24(sp)
    80004bca:	6442                	ld	s0,16(sp)
    80004bcc:	64a2                	ld	s1,8(sp)
    80004bce:	6902                	ld	s2,0(sp)
    80004bd0:	6105                	addi	sp,sp,32
    80004bd2:	8082                	ret
    pi->readopen = 0;
    80004bd4:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004bd8:	21c48513          	addi	a0,s1,540
    80004bdc:	ffffe097          	auipc	ra,0xffffe
    80004be0:	9da080e7          	jalr	-1574(ra) # 800025b6 <wakeup>
    80004be4:	b7e9                	j	80004bae <pipeclose+0x2c>
    release(&pi->lock);
    80004be6:	8526                	mv	a0,s1
    80004be8:	ffffc097          	auipc	ra,0xffffc
    80004bec:	23c080e7          	jalr	572(ra) # 80000e24 <release>
}
    80004bf0:	bfe1                	j	80004bc8 <pipeclose+0x46>

0000000080004bf2 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004bf2:	7119                	addi	sp,sp,-128
    80004bf4:	fc86                	sd	ra,120(sp)
    80004bf6:	f8a2                	sd	s0,112(sp)
    80004bf8:	f4a6                	sd	s1,104(sp)
    80004bfa:	f0ca                	sd	s2,96(sp)
    80004bfc:	ecce                	sd	s3,88(sp)
    80004bfe:	e8d2                	sd	s4,80(sp)
    80004c00:	e4d6                	sd	s5,72(sp)
    80004c02:	e0da                	sd	s6,64(sp)
    80004c04:	fc5e                	sd	s7,56(sp)
    80004c06:	f862                	sd	s8,48(sp)
    80004c08:	f466                	sd	s9,40(sp)
    80004c0a:	f06a                	sd	s10,32(sp)
    80004c0c:	ec6e                	sd	s11,24(sp)
    80004c0e:	0100                	addi	s0,sp,128
    80004c10:	84aa                	mv	s1,a0
    80004c12:	8cae                	mv	s9,a1
    80004c14:	8b32                	mv	s6,a2
  int i;
  char ch;
  struct proc *pr = myproc();
    80004c16:	ffffd097          	auipc	ra,0xffffd
    80004c1a:	00a080e7          	jalr	10(ra) # 80001c20 <myproc>
    80004c1e:	892a                	mv	s2,a0

  acquire(&pi->lock);
    80004c20:	8526                	mv	a0,s1
    80004c22:	ffffc097          	auipc	ra,0xffffc
    80004c26:	14e080e7          	jalr	334(ra) # 80000d70 <acquire>
  for(i = 0; i < n; i++){
    80004c2a:	0d605963          	blez	s6,80004cfc <pipewrite+0x10a>
    80004c2e:	89a6                	mv	s3,s1
    80004c30:	3b7d                	addiw	s6,s6,-1
    80004c32:	1b02                	slli	s6,s6,0x20
    80004c34:	020b5b13          	srli	s6,s6,0x20
    80004c38:	4b81                	li	s7,0
    while(pi->nwrite == pi->nread + PIPESIZE){  //DOC: pipewrite-full
      if(pi->readopen == 0 || pr->killed){
        release(&pi->lock);
        return -1;
      }
      wakeup(&pi->nread);
    80004c3a:	21848a93          	addi	s5,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80004c3e:	21c48a13          	addi	s4,s1,540
    }
    if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004c42:	5dfd                	li	s11,-1
    80004c44:	000b8d1b          	sext.w	s10,s7
    80004c48:	8c6a                	mv	s8,s10
    while(pi->nwrite == pi->nread + PIPESIZE){  //DOC: pipewrite-full
    80004c4a:	2184a783          	lw	a5,536(s1)
    80004c4e:	21c4a703          	lw	a4,540(s1)
    80004c52:	2007879b          	addiw	a5,a5,512
    80004c56:	02f71b63          	bne	a4,a5,80004c8c <pipewrite+0x9a>
      if(pi->readopen == 0 || pr->killed){
    80004c5a:	2204a783          	lw	a5,544(s1)
    80004c5e:	cbad                	beqz	a5,80004cd0 <pipewrite+0xde>
    80004c60:	03092783          	lw	a5,48(s2)
    80004c64:	e7b5                	bnez	a5,80004cd0 <pipewrite+0xde>
      wakeup(&pi->nread);
    80004c66:	8556                	mv	a0,s5
    80004c68:	ffffe097          	auipc	ra,0xffffe
    80004c6c:	94e080e7          	jalr	-1714(ra) # 800025b6 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80004c70:	85ce                	mv	a1,s3
    80004c72:	8552                	mv	a0,s4
    80004c74:	ffffd097          	auipc	ra,0xffffd
    80004c78:	7bc080e7          	jalr	1980(ra) # 80002430 <sleep>
    while(pi->nwrite == pi->nread + PIPESIZE){  //DOC: pipewrite-full
    80004c7c:	2184a783          	lw	a5,536(s1)
    80004c80:	21c4a703          	lw	a4,540(s1)
    80004c84:	2007879b          	addiw	a5,a5,512
    80004c88:	fcf709e3          	beq	a4,a5,80004c5a <pipewrite+0x68>
    if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004c8c:	4685                	li	a3,1
    80004c8e:	019b8633          	add	a2,s7,s9
    80004c92:	f8f40593          	addi	a1,s0,-113
    80004c96:	05093503          	ld	a0,80(s2)
    80004c9a:	ffffd097          	auipc	ra,0xffffd
    80004c9e:	b90080e7          	jalr	-1136(ra) # 8000182a <copyin>
    80004ca2:	05b50e63          	beq	a0,s11,80004cfe <pipewrite+0x10c>
      break;
    pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004ca6:	21c4a783          	lw	a5,540(s1)
    80004caa:	0017871b          	addiw	a4,a5,1
    80004cae:	20e4ae23          	sw	a4,540(s1)
    80004cb2:	1ff7f793          	andi	a5,a5,511
    80004cb6:	97a6                	add	a5,a5,s1
    80004cb8:	f8f44703          	lbu	a4,-113(s0)
    80004cbc:	00e78c23          	sb	a4,24(a5)
  for(i = 0; i < n; i++){
    80004cc0:	001d0c1b          	addiw	s8,s10,1
    80004cc4:	001b8793          	addi	a5,s7,1 # 1001 <_entry-0x7fffefff>
    80004cc8:	036b8b63          	beq	s7,s6,80004cfe <pipewrite+0x10c>
    80004ccc:	8bbe                	mv	s7,a5
    80004cce:	bf9d                	j	80004c44 <pipewrite+0x52>
        release(&pi->lock);
    80004cd0:	8526                	mv	a0,s1
    80004cd2:	ffffc097          	auipc	ra,0xffffc
    80004cd6:	152080e7          	jalr	338(ra) # 80000e24 <release>
        return -1;
    80004cda:	5c7d                	li	s8,-1
  }
  wakeup(&pi->nread);
  release(&pi->lock);
  return i;
}
    80004cdc:	8562                	mv	a0,s8
    80004cde:	70e6                	ld	ra,120(sp)
    80004ce0:	7446                	ld	s0,112(sp)
    80004ce2:	74a6                	ld	s1,104(sp)
    80004ce4:	7906                	ld	s2,96(sp)
    80004ce6:	69e6                	ld	s3,88(sp)
    80004ce8:	6a46                	ld	s4,80(sp)
    80004cea:	6aa6                	ld	s5,72(sp)
    80004cec:	6b06                	ld	s6,64(sp)
    80004cee:	7be2                	ld	s7,56(sp)
    80004cf0:	7c42                	ld	s8,48(sp)
    80004cf2:	7ca2                	ld	s9,40(sp)
    80004cf4:	7d02                	ld	s10,32(sp)
    80004cf6:	6de2                	ld	s11,24(sp)
    80004cf8:	6109                	addi	sp,sp,128
    80004cfa:	8082                	ret
  for(i = 0; i < n; i++){
    80004cfc:	4c01                	li	s8,0
  wakeup(&pi->nread);
    80004cfe:	21848513          	addi	a0,s1,536
    80004d02:	ffffe097          	auipc	ra,0xffffe
    80004d06:	8b4080e7          	jalr	-1868(ra) # 800025b6 <wakeup>
  release(&pi->lock);
    80004d0a:	8526                	mv	a0,s1
    80004d0c:	ffffc097          	auipc	ra,0xffffc
    80004d10:	118080e7          	jalr	280(ra) # 80000e24 <release>
  return i;
    80004d14:	b7e1                	j	80004cdc <pipewrite+0xea>

0000000080004d16 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004d16:	715d                	addi	sp,sp,-80
    80004d18:	e486                	sd	ra,72(sp)
    80004d1a:	e0a2                	sd	s0,64(sp)
    80004d1c:	fc26                	sd	s1,56(sp)
    80004d1e:	f84a                	sd	s2,48(sp)
    80004d20:	f44e                	sd	s3,40(sp)
    80004d22:	f052                	sd	s4,32(sp)
    80004d24:	ec56                	sd	s5,24(sp)
    80004d26:	e85a                	sd	s6,16(sp)
    80004d28:	0880                	addi	s0,sp,80
    80004d2a:	84aa                	mv	s1,a0
    80004d2c:	892e                	mv	s2,a1
    80004d2e:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004d30:	ffffd097          	auipc	ra,0xffffd
    80004d34:	ef0080e7          	jalr	-272(ra) # 80001c20 <myproc>
    80004d38:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    80004d3a:	8b26                	mv	s6,s1
    80004d3c:	8526                	mv	a0,s1
    80004d3e:	ffffc097          	auipc	ra,0xffffc
    80004d42:	032080e7          	jalr	50(ra) # 80000d70 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004d46:	2184a703          	lw	a4,536(s1)
    80004d4a:	21c4a783          	lw	a5,540(s1)
    if(pr->killed){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004d4e:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004d52:	02f71463          	bne	a4,a5,80004d7a <piperead+0x64>
    80004d56:	2244a783          	lw	a5,548(s1)
    80004d5a:	c385                	beqz	a5,80004d7a <piperead+0x64>
    if(pr->killed){
    80004d5c:	030a2783          	lw	a5,48(s4)
    80004d60:	ebc1                	bnez	a5,80004df0 <piperead+0xda>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004d62:	85da                	mv	a1,s6
    80004d64:	854e                	mv	a0,s3
    80004d66:	ffffd097          	auipc	ra,0xffffd
    80004d6a:	6ca080e7          	jalr	1738(ra) # 80002430 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004d6e:	2184a703          	lw	a4,536(s1)
    80004d72:	21c4a783          	lw	a5,540(s1)
    80004d76:	fef700e3          	beq	a4,a5,80004d56 <piperead+0x40>
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004d7a:	09505263          	blez	s5,80004dfe <piperead+0xe8>
    80004d7e:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004d80:	5b7d                	li	s6,-1
    if(pi->nread == pi->nwrite)
    80004d82:	2184a783          	lw	a5,536(s1)
    80004d86:	21c4a703          	lw	a4,540(s1)
    80004d8a:	02f70d63          	beq	a4,a5,80004dc4 <piperead+0xae>
    ch = pi->data[pi->nread++ % PIPESIZE];
    80004d8e:	0017871b          	addiw	a4,a5,1
    80004d92:	20e4ac23          	sw	a4,536(s1)
    80004d96:	1ff7f793          	andi	a5,a5,511
    80004d9a:	97a6                	add	a5,a5,s1
    80004d9c:	0187c783          	lbu	a5,24(a5)
    80004da0:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004da4:	4685                	li	a3,1
    80004da6:	fbf40613          	addi	a2,s0,-65
    80004daa:	85ca                	mv	a1,s2
    80004dac:	050a3503          	ld	a0,80(s4)
    80004db0:	ffffd097          	auipc	ra,0xffffd
    80004db4:	c5c080e7          	jalr	-932(ra) # 80001a0c <copyout>
    80004db8:	01650663          	beq	a0,s6,80004dc4 <piperead+0xae>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004dbc:	2985                	addiw	s3,s3,1
    80004dbe:	0905                	addi	s2,s2,1
    80004dc0:	fd3a91e3          	bne	s5,s3,80004d82 <piperead+0x6c>
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80004dc4:	21c48513          	addi	a0,s1,540
    80004dc8:	ffffd097          	auipc	ra,0xffffd
    80004dcc:	7ee080e7          	jalr	2030(ra) # 800025b6 <wakeup>
  release(&pi->lock);
    80004dd0:	8526                	mv	a0,s1
    80004dd2:	ffffc097          	auipc	ra,0xffffc
    80004dd6:	052080e7          	jalr	82(ra) # 80000e24 <release>
  return i;
}
    80004dda:	854e                	mv	a0,s3
    80004ddc:	60a6                	ld	ra,72(sp)
    80004dde:	6406                	ld	s0,64(sp)
    80004de0:	74e2                	ld	s1,56(sp)
    80004de2:	7942                	ld	s2,48(sp)
    80004de4:	79a2                	ld	s3,40(sp)
    80004de6:	7a02                	ld	s4,32(sp)
    80004de8:	6ae2                	ld	s5,24(sp)
    80004dea:	6b42                	ld	s6,16(sp)
    80004dec:	6161                	addi	sp,sp,80
    80004dee:	8082                	ret
      release(&pi->lock);
    80004df0:	8526                	mv	a0,s1
    80004df2:	ffffc097          	auipc	ra,0xffffc
    80004df6:	032080e7          	jalr	50(ra) # 80000e24 <release>
      return -1;
    80004dfa:	59fd                	li	s3,-1
    80004dfc:	bff9                	j	80004dda <piperead+0xc4>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004dfe:	4981                	li	s3,0
    80004e00:	b7d1                	j	80004dc4 <piperead+0xae>

0000000080004e02 <exec>:

static int loadseg(pde_t *pgdir, uint64 addr, struct inode *ip, uint offset, uint sz);

int
exec(char *path, char **argv)
{
    80004e02:	df010113          	addi	sp,sp,-528
    80004e06:	20113423          	sd	ra,520(sp)
    80004e0a:	20813023          	sd	s0,512(sp)
    80004e0e:	ffa6                	sd	s1,504(sp)
    80004e10:	fbca                	sd	s2,496(sp)
    80004e12:	f7ce                	sd	s3,488(sp)
    80004e14:	f3d2                	sd	s4,480(sp)
    80004e16:	efd6                	sd	s5,472(sp)
    80004e18:	ebda                	sd	s6,464(sp)
    80004e1a:	e7de                	sd	s7,456(sp)
    80004e1c:	e3e2                	sd	s8,448(sp)
    80004e1e:	ff66                	sd	s9,440(sp)
    80004e20:	fb6a                	sd	s10,432(sp)
    80004e22:	f76e                	sd	s11,424(sp)
    80004e24:	0c00                	addi	s0,sp,528
    80004e26:	84aa                	mv	s1,a0
    80004e28:	dea43c23          	sd	a0,-520(s0)
    80004e2c:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG+1], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004e30:	ffffd097          	auipc	ra,0xffffd
    80004e34:	df0080e7          	jalr	-528(ra) # 80001c20 <myproc>
    80004e38:	892a                	mv	s2,a0

  begin_op();
    80004e3a:	fffff097          	auipc	ra,0xfffff
    80004e3e:	446080e7          	jalr	1094(ra) # 80004280 <begin_op>

  if((ip = namei(path)) == 0){
    80004e42:	8526                	mv	a0,s1
    80004e44:	fffff097          	auipc	ra,0xfffff
    80004e48:	230080e7          	jalr	560(ra) # 80004074 <namei>
    80004e4c:	c92d                	beqz	a0,80004ebe <exec+0xbc>
    80004e4e:	84aa                	mv	s1,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004e50:	fffff097          	auipc	ra,0xfffff
    80004e54:	a70080e7          	jalr	-1424(ra) # 800038c0 <ilock>

  // Check ELF header
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004e58:	04000713          	li	a4,64
    80004e5c:	4681                	li	a3,0
    80004e5e:	e4840613          	addi	a2,s0,-440
    80004e62:	4581                	li	a1,0
    80004e64:	8526                	mv	a0,s1
    80004e66:	fffff097          	auipc	ra,0xfffff
    80004e6a:	d0e080e7          	jalr	-754(ra) # 80003b74 <readi>
    80004e6e:	04000793          	li	a5,64
    80004e72:	00f51a63          	bne	a0,a5,80004e86 <exec+0x84>
    goto bad;
  if(elf.magic != ELF_MAGIC)
    80004e76:	e4842703          	lw	a4,-440(s0)
    80004e7a:	464c47b7          	lui	a5,0x464c4
    80004e7e:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004e82:	04f70463          	beq	a4,a5,80004eca <exec+0xc8>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80004e86:	8526                	mv	a0,s1
    80004e88:	fffff097          	auipc	ra,0xfffff
    80004e8c:	c9a080e7          	jalr	-870(ra) # 80003b22 <iunlockput>
    end_op();
    80004e90:	fffff097          	auipc	ra,0xfffff
    80004e94:	470080e7          	jalr	1136(ra) # 80004300 <end_op>
  }
  return -1;
    80004e98:	557d                	li	a0,-1
}
    80004e9a:	20813083          	ld	ra,520(sp)
    80004e9e:	20013403          	ld	s0,512(sp)
    80004ea2:	74fe                	ld	s1,504(sp)
    80004ea4:	795e                	ld	s2,496(sp)
    80004ea6:	79be                	ld	s3,488(sp)
    80004ea8:	7a1e                	ld	s4,480(sp)
    80004eaa:	6afe                	ld	s5,472(sp)
    80004eac:	6b5e                	ld	s6,464(sp)
    80004eae:	6bbe                	ld	s7,456(sp)
    80004eb0:	6c1e                	ld	s8,448(sp)
    80004eb2:	7cfa                	ld	s9,440(sp)
    80004eb4:	7d5a                	ld	s10,432(sp)
    80004eb6:	7dba                	ld	s11,424(sp)
    80004eb8:	21010113          	addi	sp,sp,528
    80004ebc:	8082                	ret
    end_op();
    80004ebe:	fffff097          	auipc	ra,0xfffff
    80004ec2:	442080e7          	jalr	1090(ra) # 80004300 <end_op>
    return -1;
    80004ec6:	557d                	li	a0,-1
    80004ec8:	bfc9                	j	80004e9a <exec+0x98>
  if((pagetable = proc_pagetable(p)) == 0)
    80004eca:	854a                	mv	a0,s2
    80004ecc:	ffffd097          	auipc	ra,0xffffd
    80004ed0:	e18080e7          	jalr	-488(ra) # 80001ce4 <proc_pagetable>
    80004ed4:	8baa                	mv	s7,a0
    80004ed6:	d945                	beqz	a0,80004e86 <exec+0x84>
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004ed8:	e6842983          	lw	s3,-408(s0)
    80004edc:	e8045783          	lhu	a5,-384(s0)
    80004ee0:	c7ad                	beqz	a5,80004f4a <exec+0x148>
  uint64 argc, sz = 0, sp, ustack[MAXARG+1], stackbase;
    80004ee2:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004ee4:	4b01                	li	s6,0
    if(ph.vaddr % PGSIZE != 0)
    80004ee6:	6c85                	lui	s9,0x1
    80004ee8:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004eec:	def43823          	sd	a5,-528(s0)
    80004ef0:	a42d                	j	8000511a <exec+0x318>
    panic("loadseg: va must be page aligned");

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    80004ef2:	00003517          	auipc	a0,0x3
    80004ef6:	7fe50513          	addi	a0,a0,2046 # 800086f0 <syscalls+0x290>
    80004efa:	ffffb097          	auipc	ra,0xffffb
    80004efe:	64e080e7          	jalr	1614(ra) # 80000548 <panic>
    if(sz - i < PGSIZE)
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    80004f02:	8756                	mv	a4,s5
    80004f04:	012d86bb          	addw	a3,s11,s2
    80004f08:	4581                	li	a1,0
    80004f0a:	8526                	mv	a0,s1
    80004f0c:	fffff097          	auipc	ra,0xfffff
    80004f10:	c68080e7          	jalr	-920(ra) # 80003b74 <readi>
    80004f14:	2501                	sext.w	a0,a0
    80004f16:	1aaa9963          	bne	s5,a0,800050c8 <exec+0x2c6>
  for(i = 0; i < sz; i += PGSIZE){
    80004f1a:	6785                	lui	a5,0x1
    80004f1c:	0127893b          	addw	s2,a5,s2
    80004f20:	77fd                	lui	a5,0xfffff
    80004f22:	01478a3b          	addw	s4,a5,s4
    80004f26:	1f897163          	bgeu	s2,s8,80005108 <exec+0x306>
    pa = walkaddr(pagetable, va + i);
    80004f2a:	02091593          	slli	a1,s2,0x20
    80004f2e:	9181                	srli	a1,a1,0x20
    80004f30:	95ea                	add	a1,a1,s10
    80004f32:	855e                	mv	a0,s7
    80004f34:	ffffc097          	auipc	ra,0xffffc
    80004f38:	2ca080e7          	jalr	714(ra) # 800011fe <walkaddr>
    80004f3c:	862a                	mv	a2,a0
    if(pa == 0)
    80004f3e:	d955                	beqz	a0,80004ef2 <exec+0xf0>
      n = PGSIZE;
    80004f40:	8ae6                	mv	s5,s9
    if(sz - i < PGSIZE)
    80004f42:	fd9a70e3          	bgeu	s4,s9,80004f02 <exec+0x100>
      n = sz - i;
    80004f46:	8ad2                	mv	s5,s4
    80004f48:	bf6d                	j	80004f02 <exec+0x100>
  uint64 argc, sz = 0, sp, ustack[MAXARG+1], stackbase;
    80004f4a:	4901                	li	s2,0
  iunlockput(ip);
    80004f4c:	8526                	mv	a0,s1
    80004f4e:	fffff097          	auipc	ra,0xfffff
    80004f52:	bd4080e7          	jalr	-1068(ra) # 80003b22 <iunlockput>
  end_op();
    80004f56:	fffff097          	auipc	ra,0xfffff
    80004f5a:	3aa080e7          	jalr	938(ra) # 80004300 <end_op>
  p = myproc();
    80004f5e:	ffffd097          	auipc	ra,0xffffd
    80004f62:	cc2080e7          	jalr	-830(ra) # 80001c20 <myproc>
    80004f66:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    80004f68:	04853d03          	ld	s10,72(a0)
  sz = PGROUNDUP(sz);
    80004f6c:	6785                	lui	a5,0x1
    80004f6e:	17fd                	addi	a5,a5,-1
    80004f70:	993e                	add	s2,s2,a5
    80004f72:	757d                	lui	a0,0xfffff
    80004f74:	00a977b3          	and	a5,s2,a0
    80004f78:	e0f43423          	sd	a5,-504(s0)
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE)) == 0)
    80004f7c:	6609                	lui	a2,0x2
    80004f7e:	963e                	add	a2,a2,a5
    80004f80:	85be                	mv	a1,a5
    80004f82:	855e                	mv	a0,s7
    80004f84:	ffffc097          	auipc	ra,0xffffc
    80004f88:	65e080e7          	jalr	1630(ra) # 800015e2 <uvmalloc>
    80004f8c:	8b2a                	mv	s6,a0
  ip = 0;
    80004f8e:	4481                	li	s1,0
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE)) == 0)
    80004f90:	12050c63          	beqz	a0,800050c8 <exec+0x2c6>
  uvmclear(pagetable, sz-2*PGSIZE);
    80004f94:	75f9                	lui	a1,0xffffe
    80004f96:	95aa                	add	a1,a1,a0
    80004f98:	855e                	mv	a0,s7
    80004f9a:	ffffd097          	auipc	ra,0xffffd
    80004f9e:	85e080e7          	jalr	-1954(ra) # 800017f8 <uvmclear>
  stackbase = sp - PGSIZE;
    80004fa2:	7c7d                	lui	s8,0xfffff
    80004fa4:	9c5a                	add	s8,s8,s6
  for(argc = 0; argv[argc]; argc++) {
    80004fa6:	e0043783          	ld	a5,-512(s0)
    80004faa:	6388                	ld	a0,0(a5)
    80004fac:	c535                	beqz	a0,80005018 <exec+0x216>
    80004fae:	e8840993          	addi	s3,s0,-376
    80004fb2:	f8840c93          	addi	s9,s0,-120
  sp = sz;
    80004fb6:	895a                	mv	s2,s6
    sp -= strlen(argv[argc]) + 1;
    80004fb8:	ffffc097          	auipc	ra,0xffffc
    80004fbc:	03c080e7          	jalr	60(ra) # 80000ff4 <strlen>
    80004fc0:	2505                	addiw	a0,a0,1
    80004fc2:	40a90933          	sub	s2,s2,a0
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004fc6:	ff097913          	andi	s2,s2,-16
    if(sp < stackbase)
    80004fca:	13896363          	bltu	s2,s8,800050f0 <exec+0x2ee>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004fce:	e0043d83          	ld	s11,-512(s0)
    80004fd2:	000dba03          	ld	s4,0(s11)
    80004fd6:	8552                	mv	a0,s4
    80004fd8:	ffffc097          	auipc	ra,0xffffc
    80004fdc:	01c080e7          	jalr	28(ra) # 80000ff4 <strlen>
    80004fe0:	0015069b          	addiw	a3,a0,1
    80004fe4:	8652                	mv	a2,s4
    80004fe6:	85ca                	mv	a1,s2
    80004fe8:	855e                	mv	a0,s7
    80004fea:	ffffd097          	auipc	ra,0xffffd
    80004fee:	a22080e7          	jalr	-1502(ra) # 80001a0c <copyout>
    80004ff2:	10054363          	bltz	a0,800050f8 <exec+0x2f6>
    ustack[argc] = sp;
    80004ff6:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80004ffa:	0485                	addi	s1,s1,1
    80004ffc:	008d8793          	addi	a5,s11,8
    80005000:	e0f43023          	sd	a5,-512(s0)
    80005004:	008db503          	ld	a0,8(s11)
    80005008:	c911                	beqz	a0,8000501c <exec+0x21a>
    if(argc >= MAXARG)
    8000500a:	09a1                	addi	s3,s3,8
    8000500c:	fb3c96e3          	bne	s9,s3,80004fb8 <exec+0x1b6>
  sz = sz1;
    80005010:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    80005014:	4481                	li	s1,0
    80005016:	a84d                	j	800050c8 <exec+0x2c6>
  sp = sz;
    80005018:	895a                	mv	s2,s6
  for(argc = 0; argv[argc]; argc++) {
    8000501a:	4481                	li	s1,0
  ustack[argc] = 0;
    8000501c:	00349793          	slli	a5,s1,0x3
    80005020:	f9040713          	addi	a4,s0,-112
    80005024:	97ba                	add	a5,a5,a4
    80005026:	ee07bc23          	sd	zero,-264(a5) # ef8 <_entry-0x7ffff108>
  sp -= (argc+1) * sizeof(uint64);
    8000502a:	00148693          	addi	a3,s1,1
    8000502e:	068e                	slli	a3,a3,0x3
    80005030:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80005034:	ff097913          	andi	s2,s2,-16
  if(sp < stackbase)
    80005038:	01897663          	bgeu	s2,s8,80005044 <exec+0x242>
  sz = sz1;
    8000503c:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    80005040:	4481                	li	s1,0
    80005042:	a059                	j	800050c8 <exec+0x2c6>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80005044:	e8840613          	addi	a2,s0,-376
    80005048:	85ca                	mv	a1,s2
    8000504a:	855e                	mv	a0,s7
    8000504c:	ffffd097          	auipc	ra,0xffffd
    80005050:	9c0080e7          	jalr	-1600(ra) # 80001a0c <copyout>
    80005054:	0a054663          	bltz	a0,80005100 <exec+0x2fe>
  p->trapframe->a1 = sp;
    80005058:	058ab783          	ld	a5,88(s5)
    8000505c:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    80005060:	df843783          	ld	a5,-520(s0)
    80005064:	0007c703          	lbu	a4,0(a5)
    80005068:	cf11                	beqz	a4,80005084 <exec+0x282>
    8000506a:	0785                	addi	a5,a5,1
    if(*s == '/')
    8000506c:	02f00693          	li	a3,47
    80005070:	a029                	j	8000507a <exec+0x278>
  for(last=s=path; *s; s++)
    80005072:	0785                	addi	a5,a5,1
    80005074:	fff7c703          	lbu	a4,-1(a5)
    80005078:	c711                	beqz	a4,80005084 <exec+0x282>
    if(*s == '/')
    8000507a:	fed71ce3          	bne	a4,a3,80005072 <exec+0x270>
      last = s+1;
    8000507e:	def43c23          	sd	a5,-520(s0)
    80005082:	bfc5                	j	80005072 <exec+0x270>
  safestrcpy(p->name, last, sizeof(p->name));
    80005084:	4641                	li	a2,16
    80005086:	df843583          	ld	a1,-520(s0)
    8000508a:	158a8513          	addi	a0,s5,344
    8000508e:	ffffc097          	auipc	ra,0xffffc
    80005092:	f34080e7          	jalr	-204(ra) # 80000fc2 <safestrcpy>
  oldpagetable = p->pagetable;
    80005096:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    8000509a:	057ab823          	sd	s7,80(s5)
  p->sz = sz;
    8000509e:	056ab423          	sd	s6,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    800050a2:	058ab783          	ld	a5,88(s5)
    800050a6:	e6043703          	ld	a4,-416(s0)
    800050aa:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    800050ac:	058ab783          	ld	a5,88(s5)
    800050b0:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    800050b4:	85ea                	mv	a1,s10
    800050b6:	ffffd097          	auipc	ra,0xffffd
    800050ba:	cca080e7          	jalr	-822(ra) # 80001d80 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    800050be:	0004851b          	sext.w	a0,s1
    800050c2:	bbe1                	j	80004e9a <exec+0x98>
    800050c4:	e1243423          	sd	s2,-504(s0)
    proc_freepagetable(pagetable, sz);
    800050c8:	e0843583          	ld	a1,-504(s0)
    800050cc:	855e                	mv	a0,s7
    800050ce:	ffffd097          	auipc	ra,0xffffd
    800050d2:	cb2080e7          	jalr	-846(ra) # 80001d80 <proc_freepagetable>
  if(ip){
    800050d6:	da0498e3          	bnez	s1,80004e86 <exec+0x84>
  return -1;
    800050da:	557d                	li	a0,-1
    800050dc:	bb7d                	j	80004e9a <exec+0x98>
    800050de:	e1243423          	sd	s2,-504(s0)
    800050e2:	b7dd                	j	800050c8 <exec+0x2c6>
    800050e4:	e1243423          	sd	s2,-504(s0)
    800050e8:	b7c5                	j	800050c8 <exec+0x2c6>
    800050ea:	e1243423          	sd	s2,-504(s0)
    800050ee:	bfe9                	j	800050c8 <exec+0x2c6>
  sz = sz1;
    800050f0:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    800050f4:	4481                	li	s1,0
    800050f6:	bfc9                	j	800050c8 <exec+0x2c6>
  sz = sz1;
    800050f8:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    800050fc:	4481                	li	s1,0
    800050fe:	b7e9                	j	800050c8 <exec+0x2c6>
  sz = sz1;
    80005100:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    80005104:	4481                	li	s1,0
    80005106:	b7c9                	j	800050c8 <exec+0x2c6>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz)) == 0)
    80005108:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000510c:	2b05                	addiw	s6,s6,1
    8000510e:	0389899b          	addiw	s3,s3,56
    80005112:	e8045783          	lhu	a5,-384(s0)
    80005116:	e2fb5be3          	bge	s6,a5,80004f4c <exec+0x14a>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    8000511a:	2981                	sext.w	s3,s3
    8000511c:	03800713          	li	a4,56
    80005120:	86ce                	mv	a3,s3
    80005122:	e1040613          	addi	a2,s0,-496
    80005126:	4581                	li	a1,0
    80005128:	8526                	mv	a0,s1
    8000512a:	fffff097          	auipc	ra,0xfffff
    8000512e:	a4a080e7          	jalr	-1462(ra) # 80003b74 <readi>
    80005132:	03800793          	li	a5,56
    80005136:	f8f517e3          	bne	a0,a5,800050c4 <exec+0x2c2>
    if(ph.type != ELF_PROG_LOAD)
    8000513a:	e1042783          	lw	a5,-496(s0)
    8000513e:	4705                	li	a4,1
    80005140:	fce796e3          	bne	a5,a4,8000510c <exec+0x30a>
    if(ph.memsz < ph.filesz)
    80005144:	e3843603          	ld	a2,-456(s0)
    80005148:	e3043783          	ld	a5,-464(s0)
    8000514c:	f8f669e3          	bltu	a2,a5,800050de <exec+0x2dc>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80005150:	e2043783          	ld	a5,-480(s0)
    80005154:	963e                	add	a2,a2,a5
    80005156:	f8f667e3          	bltu	a2,a5,800050e4 <exec+0x2e2>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz)) == 0)
    8000515a:	85ca                	mv	a1,s2
    8000515c:	855e                	mv	a0,s7
    8000515e:	ffffc097          	auipc	ra,0xffffc
    80005162:	484080e7          	jalr	1156(ra) # 800015e2 <uvmalloc>
    80005166:	e0a43423          	sd	a0,-504(s0)
    8000516a:	d141                	beqz	a0,800050ea <exec+0x2e8>
    if(ph.vaddr % PGSIZE != 0)
    8000516c:	e2043d03          	ld	s10,-480(s0)
    80005170:	df043783          	ld	a5,-528(s0)
    80005174:	00fd77b3          	and	a5,s10,a5
    80005178:	fba1                	bnez	a5,800050c8 <exec+0x2c6>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    8000517a:	e1842d83          	lw	s11,-488(s0)
    8000517e:	e3042c03          	lw	s8,-464(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80005182:	f80c03e3          	beqz	s8,80005108 <exec+0x306>
    80005186:	8a62                	mv	s4,s8
    80005188:	4901                	li	s2,0
    8000518a:	b345                	j	80004f2a <exec+0x128>

000000008000518c <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    8000518c:	7179                	addi	sp,sp,-48
    8000518e:	f406                	sd	ra,40(sp)
    80005190:	f022                	sd	s0,32(sp)
    80005192:	ec26                	sd	s1,24(sp)
    80005194:	e84a                	sd	s2,16(sp)
    80005196:	1800                	addi	s0,sp,48
    80005198:	892e                	mv	s2,a1
    8000519a:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  if(argint(n, &fd) < 0)
    8000519c:	fdc40593          	addi	a1,s0,-36
    800051a0:	ffffe097          	auipc	ra,0xffffe
    800051a4:	bae080e7          	jalr	-1106(ra) # 80002d4e <argint>
    800051a8:	04054063          	bltz	a0,800051e8 <argfd+0x5c>
    return -1;
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    800051ac:	fdc42703          	lw	a4,-36(s0)
    800051b0:	47bd                	li	a5,15
    800051b2:	02e7ed63          	bltu	a5,a4,800051ec <argfd+0x60>
    800051b6:	ffffd097          	auipc	ra,0xffffd
    800051ba:	a6a080e7          	jalr	-1430(ra) # 80001c20 <myproc>
    800051be:	fdc42703          	lw	a4,-36(s0)
    800051c2:	01a70793          	addi	a5,a4,26
    800051c6:	078e                	slli	a5,a5,0x3
    800051c8:	953e                	add	a0,a0,a5
    800051ca:	611c                	ld	a5,0(a0)
    800051cc:	c395                	beqz	a5,800051f0 <argfd+0x64>
    return -1;
  if(pfd)
    800051ce:	00090463          	beqz	s2,800051d6 <argfd+0x4a>
    *pfd = fd;
    800051d2:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    800051d6:	4501                	li	a0,0
  if(pf)
    800051d8:	c091                	beqz	s1,800051dc <argfd+0x50>
    *pf = f;
    800051da:	e09c                	sd	a5,0(s1)
}
    800051dc:	70a2                	ld	ra,40(sp)
    800051de:	7402                	ld	s0,32(sp)
    800051e0:	64e2                	ld	s1,24(sp)
    800051e2:	6942                	ld	s2,16(sp)
    800051e4:	6145                	addi	sp,sp,48
    800051e6:	8082                	ret
    return -1;
    800051e8:	557d                	li	a0,-1
    800051ea:	bfcd                	j	800051dc <argfd+0x50>
    return -1;
    800051ec:	557d                	li	a0,-1
    800051ee:	b7fd                	j	800051dc <argfd+0x50>
    800051f0:	557d                	li	a0,-1
    800051f2:	b7ed                	j	800051dc <argfd+0x50>

00000000800051f4 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    800051f4:	1101                	addi	sp,sp,-32
    800051f6:	ec06                	sd	ra,24(sp)
    800051f8:	e822                	sd	s0,16(sp)
    800051fa:	e426                	sd	s1,8(sp)
    800051fc:	1000                	addi	s0,sp,32
    800051fe:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80005200:	ffffd097          	auipc	ra,0xffffd
    80005204:	a20080e7          	jalr	-1504(ra) # 80001c20 <myproc>
    80005208:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    8000520a:	0d050793          	addi	a5,a0,208 # fffffffffffff0d0 <end+0xffffffff7fdb90d0>
    8000520e:	4501                	li	a0,0
    80005210:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80005212:	6398                	ld	a4,0(a5)
    80005214:	cb19                	beqz	a4,8000522a <fdalloc+0x36>
  for(fd = 0; fd < NOFILE; fd++){
    80005216:	2505                	addiw	a0,a0,1
    80005218:	07a1                	addi	a5,a5,8
    8000521a:	fed51ce3          	bne	a0,a3,80005212 <fdalloc+0x1e>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    8000521e:	557d                	li	a0,-1
}
    80005220:	60e2                	ld	ra,24(sp)
    80005222:	6442                	ld	s0,16(sp)
    80005224:	64a2                	ld	s1,8(sp)
    80005226:	6105                	addi	sp,sp,32
    80005228:	8082                	ret
      p->ofile[fd] = f;
    8000522a:	01a50793          	addi	a5,a0,26
    8000522e:	078e                	slli	a5,a5,0x3
    80005230:	963e                	add	a2,a2,a5
    80005232:	e204                	sd	s1,0(a2)
      return fd;
    80005234:	b7f5                	j	80005220 <fdalloc+0x2c>

0000000080005236 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80005236:	715d                	addi	sp,sp,-80
    80005238:	e486                	sd	ra,72(sp)
    8000523a:	e0a2                	sd	s0,64(sp)
    8000523c:	fc26                	sd	s1,56(sp)
    8000523e:	f84a                	sd	s2,48(sp)
    80005240:	f44e                	sd	s3,40(sp)
    80005242:	f052                	sd	s4,32(sp)
    80005244:	ec56                	sd	s5,24(sp)
    80005246:	0880                	addi	s0,sp,80
    80005248:	89ae                	mv	s3,a1
    8000524a:	8ab2                	mv	s5,a2
    8000524c:	8a36                	mv	s4,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    8000524e:	fb040593          	addi	a1,s0,-80
    80005252:	fffff097          	auipc	ra,0xfffff
    80005256:	e40080e7          	jalr	-448(ra) # 80004092 <nameiparent>
    8000525a:	892a                	mv	s2,a0
    8000525c:	12050f63          	beqz	a0,8000539a <create+0x164>
    return 0;

  ilock(dp);
    80005260:	ffffe097          	auipc	ra,0xffffe
    80005264:	660080e7          	jalr	1632(ra) # 800038c0 <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80005268:	4601                	li	a2,0
    8000526a:	fb040593          	addi	a1,s0,-80
    8000526e:	854a                	mv	a0,s2
    80005270:	fffff097          	auipc	ra,0xfffff
    80005274:	b32080e7          	jalr	-1230(ra) # 80003da2 <dirlookup>
    80005278:	84aa                	mv	s1,a0
    8000527a:	c921                	beqz	a0,800052ca <create+0x94>
    iunlockput(dp);
    8000527c:	854a                	mv	a0,s2
    8000527e:	fffff097          	auipc	ra,0xfffff
    80005282:	8a4080e7          	jalr	-1884(ra) # 80003b22 <iunlockput>
    ilock(ip);
    80005286:	8526                	mv	a0,s1
    80005288:	ffffe097          	auipc	ra,0xffffe
    8000528c:	638080e7          	jalr	1592(ra) # 800038c0 <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80005290:	2981                	sext.w	s3,s3
    80005292:	4789                	li	a5,2
    80005294:	02f99463          	bne	s3,a5,800052bc <create+0x86>
    80005298:	0444d783          	lhu	a5,68(s1)
    8000529c:	37f9                	addiw	a5,a5,-2
    8000529e:	17c2                	slli	a5,a5,0x30
    800052a0:	93c1                	srli	a5,a5,0x30
    800052a2:	4705                	li	a4,1
    800052a4:	00f76c63          	bltu	a4,a5,800052bc <create+0x86>
    panic("create: dirlink");

  iunlockput(dp);

  return ip;
}
    800052a8:	8526                	mv	a0,s1
    800052aa:	60a6                	ld	ra,72(sp)
    800052ac:	6406                	ld	s0,64(sp)
    800052ae:	74e2                	ld	s1,56(sp)
    800052b0:	7942                	ld	s2,48(sp)
    800052b2:	79a2                	ld	s3,40(sp)
    800052b4:	7a02                	ld	s4,32(sp)
    800052b6:	6ae2                	ld	s5,24(sp)
    800052b8:	6161                	addi	sp,sp,80
    800052ba:	8082                	ret
    iunlockput(ip);
    800052bc:	8526                	mv	a0,s1
    800052be:	fffff097          	auipc	ra,0xfffff
    800052c2:	864080e7          	jalr	-1948(ra) # 80003b22 <iunlockput>
    return 0;
    800052c6:	4481                	li	s1,0
    800052c8:	b7c5                	j	800052a8 <create+0x72>
  if((ip = ialloc(dp->dev, type)) == 0)
    800052ca:	85ce                	mv	a1,s3
    800052cc:	00092503          	lw	a0,0(s2)
    800052d0:	ffffe097          	auipc	ra,0xffffe
    800052d4:	458080e7          	jalr	1112(ra) # 80003728 <ialloc>
    800052d8:	84aa                	mv	s1,a0
    800052da:	c529                	beqz	a0,80005324 <create+0xee>
  ilock(ip);
    800052dc:	ffffe097          	auipc	ra,0xffffe
    800052e0:	5e4080e7          	jalr	1508(ra) # 800038c0 <ilock>
  ip->major = major;
    800052e4:	05549323          	sh	s5,70(s1)
  ip->minor = minor;
    800052e8:	05449423          	sh	s4,72(s1)
  ip->nlink = 1;
    800052ec:	4785                	li	a5,1
    800052ee:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800052f2:	8526                	mv	a0,s1
    800052f4:	ffffe097          	auipc	ra,0xffffe
    800052f8:	502080e7          	jalr	1282(ra) # 800037f6 <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    800052fc:	2981                	sext.w	s3,s3
    800052fe:	4785                	li	a5,1
    80005300:	02f98a63          	beq	s3,a5,80005334 <create+0xfe>
  if(dirlink(dp, name, ip->inum) < 0)
    80005304:	40d0                	lw	a2,4(s1)
    80005306:	fb040593          	addi	a1,s0,-80
    8000530a:	854a                	mv	a0,s2
    8000530c:	fffff097          	auipc	ra,0xfffff
    80005310:	ca6080e7          	jalr	-858(ra) # 80003fb2 <dirlink>
    80005314:	06054b63          	bltz	a0,8000538a <create+0x154>
  iunlockput(dp);
    80005318:	854a                	mv	a0,s2
    8000531a:	fffff097          	auipc	ra,0xfffff
    8000531e:	808080e7          	jalr	-2040(ra) # 80003b22 <iunlockput>
  return ip;
    80005322:	b759                	j	800052a8 <create+0x72>
    panic("create: ialloc");
    80005324:	00003517          	auipc	a0,0x3
    80005328:	3ec50513          	addi	a0,a0,1004 # 80008710 <syscalls+0x2b0>
    8000532c:	ffffb097          	auipc	ra,0xffffb
    80005330:	21c080e7          	jalr	540(ra) # 80000548 <panic>
    dp->nlink++;  // for ".."
    80005334:	04a95783          	lhu	a5,74(s2)
    80005338:	2785                	addiw	a5,a5,1
    8000533a:	04f91523          	sh	a5,74(s2)
    iupdate(dp);
    8000533e:	854a                	mv	a0,s2
    80005340:	ffffe097          	auipc	ra,0xffffe
    80005344:	4b6080e7          	jalr	1206(ra) # 800037f6 <iupdate>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80005348:	40d0                	lw	a2,4(s1)
    8000534a:	00003597          	auipc	a1,0x3
    8000534e:	3d658593          	addi	a1,a1,982 # 80008720 <syscalls+0x2c0>
    80005352:	8526                	mv	a0,s1
    80005354:	fffff097          	auipc	ra,0xfffff
    80005358:	c5e080e7          	jalr	-930(ra) # 80003fb2 <dirlink>
    8000535c:	00054f63          	bltz	a0,8000537a <create+0x144>
    80005360:	00492603          	lw	a2,4(s2)
    80005364:	00003597          	auipc	a1,0x3
    80005368:	3c458593          	addi	a1,a1,964 # 80008728 <syscalls+0x2c8>
    8000536c:	8526                	mv	a0,s1
    8000536e:	fffff097          	auipc	ra,0xfffff
    80005372:	c44080e7          	jalr	-956(ra) # 80003fb2 <dirlink>
    80005376:	f80557e3          	bgez	a0,80005304 <create+0xce>
      panic("create dots");
    8000537a:	00003517          	auipc	a0,0x3
    8000537e:	3b650513          	addi	a0,a0,950 # 80008730 <syscalls+0x2d0>
    80005382:	ffffb097          	auipc	ra,0xffffb
    80005386:	1c6080e7          	jalr	454(ra) # 80000548 <panic>
    panic("create: dirlink");
    8000538a:	00003517          	auipc	a0,0x3
    8000538e:	3b650513          	addi	a0,a0,950 # 80008740 <syscalls+0x2e0>
    80005392:	ffffb097          	auipc	ra,0xffffb
    80005396:	1b6080e7          	jalr	438(ra) # 80000548 <panic>
    return 0;
    8000539a:	84aa                	mv	s1,a0
    8000539c:	b731                	j	800052a8 <create+0x72>

000000008000539e <sys_dup>:
{
    8000539e:	7179                	addi	sp,sp,-48
    800053a0:	f406                	sd	ra,40(sp)
    800053a2:	f022                	sd	s0,32(sp)
    800053a4:	ec26                	sd	s1,24(sp)
    800053a6:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    800053a8:	fd840613          	addi	a2,s0,-40
    800053ac:	4581                	li	a1,0
    800053ae:	4501                	li	a0,0
    800053b0:	00000097          	auipc	ra,0x0
    800053b4:	ddc080e7          	jalr	-548(ra) # 8000518c <argfd>
    return -1;
    800053b8:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    800053ba:	02054363          	bltz	a0,800053e0 <sys_dup+0x42>
  if((fd=fdalloc(f)) < 0)
    800053be:	fd843503          	ld	a0,-40(s0)
    800053c2:	00000097          	auipc	ra,0x0
    800053c6:	e32080e7          	jalr	-462(ra) # 800051f4 <fdalloc>
    800053ca:	84aa                	mv	s1,a0
    return -1;
    800053cc:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    800053ce:	00054963          	bltz	a0,800053e0 <sys_dup+0x42>
  filedup(f);
    800053d2:	fd843503          	ld	a0,-40(s0)
    800053d6:	fffff097          	auipc	ra,0xfffff
    800053da:	32a080e7          	jalr	810(ra) # 80004700 <filedup>
  return fd;
    800053de:	87a6                	mv	a5,s1
}
    800053e0:	853e                	mv	a0,a5
    800053e2:	70a2                	ld	ra,40(sp)
    800053e4:	7402                	ld	s0,32(sp)
    800053e6:	64e2                	ld	s1,24(sp)
    800053e8:	6145                	addi	sp,sp,48
    800053ea:	8082                	ret

00000000800053ec <sys_read>:
{
    800053ec:	7179                	addi	sp,sp,-48
    800053ee:	f406                	sd	ra,40(sp)
    800053f0:	f022                	sd	s0,32(sp)
    800053f2:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800053f4:	fe840613          	addi	a2,s0,-24
    800053f8:	4581                	li	a1,0
    800053fa:	4501                	li	a0,0
    800053fc:	00000097          	auipc	ra,0x0
    80005400:	d90080e7          	jalr	-624(ra) # 8000518c <argfd>
    return -1;
    80005404:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80005406:	04054163          	bltz	a0,80005448 <sys_read+0x5c>
    8000540a:	fe440593          	addi	a1,s0,-28
    8000540e:	4509                	li	a0,2
    80005410:	ffffe097          	auipc	ra,0xffffe
    80005414:	93e080e7          	jalr	-1730(ra) # 80002d4e <argint>
    return -1;
    80005418:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    8000541a:	02054763          	bltz	a0,80005448 <sys_read+0x5c>
    8000541e:	fd840593          	addi	a1,s0,-40
    80005422:	4505                	li	a0,1
    80005424:	ffffe097          	auipc	ra,0xffffe
    80005428:	94c080e7          	jalr	-1716(ra) # 80002d70 <argaddr>
    return -1;
    8000542c:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    8000542e:	00054d63          	bltz	a0,80005448 <sys_read+0x5c>
  return fileread(f, p, n);
    80005432:	fe442603          	lw	a2,-28(s0)
    80005436:	fd843583          	ld	a1,-40(s0)
    8000543a:	fe843503          	ld	a0,-24(s0)
    8000543e:	fffff097          	auipc	ra,0xfffff
    80005442:	44e080e7          	jalr	1102(ra) # 8000488c <fileread>
    80005446:	87aa                	mv	a5,a0
}
    80005448:	853e                	mv	a0,a5
    8000544a:	70a2                	ld	ra,40(sp)
    8000544c:	7402                	ld	s0,32(sp)
    8000544e:	6145                	addi	sp,sp,48
    80005450:	8082                	ret

0000000080005452 <sys_write>:
{
    80005452:	7179                	addi	sp,sp,-48
    80005454:	f406                	sd	ra,40(sp)
    80005456:	f022                	sd	s0,32(sp)
    80005458:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    8000545a:	fe840613          	addi	a2,s0,-24
    8000545e:	4581                	li	a1,0
    80005460:	4501                	li	a0,0
    80005462:	00000097          	auipc	ra,0x0
    80005466:	d2a080e7          	jalr	-726(ra) # 8000518c <argfd>
    return -1;
    8000546a:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    8000546c:	04054163          	bltz	a0,800054ae <sys_write+0x5c>
    80005470:	fe440593          	addi	a1,s0,-28
    80005474:	4509                	li	a0,2
    80005476:	ffffe097          	auipc	ra,0xffffe
    8000547a:	8d8080e7          	jalr	-1832(ra) # 80002d4e <argint>
    return -1;
    8000547e:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80005480:	02054763          	bltz	a0,800054ae <sys_write+0x5c>
    80005484:	fd840593          	addi	a1,s0,-40
    80005488:	4505                	li	a0,1
    8000548a:	ffffe097          	auipc	ra,0xffffe
    8000548e:	8e6080e7          	jalr	-1818(ra) # 80002d70 <argaddr>
    return -1;
    80005492:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80005494:	00054d63          	bltz	a0,800054ae <sys_write+0x5c>
  return filewrite(f, p, n);
    80005498:	fe442603          	lw	a2,-28(s0)
    8000549c:	fd843583          	ld	a1,-40(s0)
    800054a0:	fe843503          	ld	a0,-24(s0)
    800054a4:	fffff097          	auipc	ra,0xfffff
    800054a8:	4aa080e7          	jalr	1194(ra) # 8000494e <filewrite>
    800054ac:	87aa                	mv	a5,a0
}
    800054ae:	853e                	mv	a0,a5
    800054b0:	70a2                	ld	ra,40(sp)
    800054b2:	7402                	ld	s0,32(sp)
    800054b4:	6145                	addi	sp,sp,48
    800054b6:	8082                	ret

00000000800054b8 <sys_close>:
{
    800054b8:	1101                	addi	sp,sp,-32
    800054ba:	ec06                	sd	ra,24(sp)
    800054bc:	e822                	sd	s0,16(sp)
    800054be:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    800054c0:	fe040613          	addi	a2,s0,-32
    800054c4:	fec40593          	addi	a1,s0,-20
    800054c8:	4501                	li	a0,0
    800054ca:	00000097          	auipc	ra,0x0
    800054ce:	cc2080e7          	jalr	-830(ra) # 8000518c <argfd>
    return -1;
    800054d2:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    800054d4:	02054463          	bltz	a0,800054fc <sys_close+0x44>
  myproc()->ofile[fd] = 0;
    800054d8:	ffffc097          	auipc	ra,0xffffc
    800054dc:	748080e7          	jalr	1864(ra) # 80001c20 <myproc>
    800054e0:	fec42783          	lw	a5,-20(s0)
    800054e4:	07e9                	addi	a5,a5,26
    800054e6:	078e                	slli	a5,a5,0x3
    800054e8:	97aa                	add	a5,a5,a0
    800054ea:	0007b023          	sd	zero,0(a5)
  fileclose(f);
    800054ee:	fe043503          	ld	a0,-32(s0)
    800054f2:	fffff097          	auipc	ra,0xfffff
    800054f6:	260080e7          	jalr	608(ra) # 80004752 <fileclose>
  return 0;
    800054fa:	4781                	li	a5,0
}
    800054fc:	853e                	mv	a0,a5
    800054fe:	60e2                	ld	ra,24(sp)
    80005500:	6442                	ld	s0,16(sp)
    80005502:	6105                	addi	sp,sp,32
    80005504:	8082                	ret

0000000080005506 <sys_fstat>:
{
    80005506:	1101                	addi	sp,sp,-32
    80005508:	ec06                	sd	ra,24(sp)
    8000550a:	e822                	sd	s0,16(sp)
    8000550c:	1000                	addi	s0,sp,32
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    8000550e:	fe840613          	addi	a2,s0,-24
    80005512:	4581                	li	a1,0
    80005514:	4501                	li	a0,0
    80005516:	00000097          	auipc	ra,0x0
    8000551a:	c76080e7          	jalr	-906(ra) # 8000518c <argfd>
    return -1;
    8000551e:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    80005520:	02054563          	bltz	a0,8000554a <sys_fstat+0x44>
    80005524:	fe040593          	addi	a1,s0,-32
    80005528:	4505                	li	a0,1
    8000552a:	ffffe097          	auipc	ra,0xffffe
    8000552e:	846080e7          	jalr	-1978(ra) # 80002d70 <argaddr>
    return -1;
    80005532:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    80005534:	00054b63          	bltz	a0,8000554a <sys_fstat+0x44>
  return filestat(f, st);
    80005538:	fe043583          	ld	a1,-32(s0)
    8000553c:	fe843503          	ld	a0,-24(s0)
    80005540:	fffff097          	auipc	ra,0xfffff
    80005544:	2da080e7          	jalr	730(ra) # 8000481a <filestat>
    80005548:	87aa                	mv	a5,a0
}
    8000554a:	853e                	mv	a0,a5
    8000554c:	60e2                	ld	ra,24(sp)
    8000554e:	6442                	ld	s0,16(sp)
    80005550:	6105                	addi	sp,sp,32
    80005552:	8082                	ret

0000000080005554 <sys_link>:
{
    80005554:	7169                	addi	sp,sp,-304
    80005556:	f606                	sd	ra,296(sp)
    80005558:	f222                	sd	s0,288(sp)
    8000555a:	ee26                	sd	s1,280(sp)
    8000555c:	ea4a                	sd	s2,272(sp)
    8000555e:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005560:	08000613          	li	a2,128
    80005564:	ed040593          	addi	a1,s0,-304
    80005568:	4501                	li	a0,0
    8000556a:	ffffe097          	auipc	ra,0xffffe
    8000556e:	828080e7          	jalr	-2008(ra) # 80002d92 <argstr>
    return -1;
    80005572:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005574:	10054e63          	bltz	a0,80005690 <sys_link+0x13c>
    80005578:	08000613          	li	a2,128
    8000557c:	f5040593          	addi	a1,s0,-176
    80005580:	4505                	li	a0,1
    80005582:	ffffe097          	auipc	ra,0xffffe
    80005586:	810080e7          	jalr	-2032(ra) # 80002d92 <argstr>
    return -1;
    8000558a:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000558c:	10054263          	bltz	a0,80005690 <sys_link+0x13c>
  begin_op();
    80005590:	fffff097          	auipc	ra,0xfffff
    80005594:	cf0080e7          	jalr	-784(ra) # 80004280 <begin_op>
  if((ip = namei(old)) == 0){
    80005598:	ed040513          	addi	a0,s0,-304
    8000559c:	fffff097          	auipc	ra,0xfffff
    800055a0:	ad8080e7          	jalr	-1320(ra) # 80004074 <namei>
    800055a4:	84aa                	mv	s1,a0
    800055a6:	c551                	beqz	a0,80005632 <sys_link+0xde>
  ilock(ip);
    800055a8:	ffffe097          	auipc	ra,0xffffe
    800055ac:	318080e7          	jalr	792(ra) # 800038c0 <ilock>
  if(ip->type == T_DIR){
    800055b0:	04449703          	lh	a4,68(s1)
    800055b4:	4785                	li	a5,1
    800055b6:	08f70463          	beq	a4,a5,8000563e <sys_link+0xea>
  ip->nlink++;
    800055ba:	04a4d783          	lhu	a5,74(s1)
    800055be:	2785                	addiw	a5,a5,1
    800055c0:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800055c4:	8526                	mv	a0,s1
    800055c6:	ffffe097          	auipc	ra,0xffffe
    800055ca:	230080e7          	jalr	560(ra) # 800037f6 <iupdate>
  iunlock(ip);
    800055ce:	8526                	mv	a0,s1
    800055d0:	ffffe097          	auipc	ra,0xffffe
    800055d4:	3b2080e7          	jalr	946(ra) # 80003982 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    800055d8:	fd040593          	addi	a1,s0,-48
    800055dc:	f5040513          	addi	a0,s0,-176
    800055e0:	fffff097          	auipc	ra,0xfffff
    800055e4:	ab2080e7          	jalr	-1358(ra) # 80004092 <nameiparent>
    800055e8:	892a                	mv	s2,a0
    800055ea:	c935                	beqz	a0,8000565e <sys_link+0x10a>
  ilock(dp);
    800055ec:	ffffe097          	auipc	ra,0xffffe
    800055f0:	2d4080e7          	jalr	724(ra) # 800038c0 <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    800055f4:	00092703          	lw	a4,0(s2)
    800055f8:	409c                	lw	a5,0(s1)
    800055fa:	04f71d63          	bne	a4,a5,80005654 <sys_link+0x100>
    800055fe:	40d0                	lw	a2,4(s1)
    80005600:	fd040593          	addi	a1,s0,-48
    80005604:	854a                	mv	a0,s2
    80005606:	fffff097          	auipc	ra,0xfffff
    8000560a:	9ac080e7          	jalr	-1620(ra) # 80003fb2 <dirlink>
    8000560e:	04054363          	bltz	a0,80005654 <sys_link+0x100>
  iunlockput(dp);
    80005612:	854a                	mv	a0,s2
    80005614:	ffffe097          	auipc	ra,0xffffe
    80005618:	50e080e7          	jalr	1294(ra) # 80003b22 <iunlockput>
  iput(ip);
    8000561c:	8526                	mv	a0,s1
    8000561e:	ffffe097          	auipc	ra,0xffffe
    80005622:	45c080e7          	jalr	1116(ra) # 80003a7a <iput>
  end_op();
    80005626:	fffff097          	auipc	ra,0xfffff
    8000562a:	cda080e7          	jalr	-806(ra) # 80004300 <end_op>
  return 0;
    8000562e:	4781                	li	a5,0
    80005630:	a085                	j	80005690 <sys_link+0x13c>
    end_op();
    80005632:	fffff097          	auipc	ra,0xfffff
    80005636:	cce080e7          	jalr	-818(ra) # 80004300 <end_op>
    return -1;
    8000563a:	57fd                	li	a5,-1
    8000563c:	a891                	j	80005690 <sys_link+0x13c>
    iunlockput(ip);
    8000563e:	8526                	mv	a0,s1
    80005640:	ffffe097          	auipc	ra,0xffffe
    80005644:	4e2080e7          	jalr	1250(ra) # 80003b22 <iunlockput>
    end_op();
    80005648:	fffff097          	auipc	ra,0xfffff
    8000564c:	cb8080e7          	jalr	-840(ra) # 80004300 <end_op>
    return -1;
    80005650:	57fd                	li	a5,-1
    80005652:	a83d                	j	80005690 <sys_link+0x13c>
    iunlockput(dp);
    80005654:	854a                	mv	a0,s2
    80005656:	ffffe097          	auipc	ra,0xffffe
    8000565a:	4cc080e7          	jalr	1228(ra) # 80003b22 <iunlockput>
  ilock(ip);
    8000565e:	8526                	mv	a0,s1
    80005660:	ffffe097          	auipc	ra,0xffffe
    80005664:	260080e7          	jalr	608(ra) # 800038c0 <ilock>
  ip->nlink--;
    80005668:	04a4d783          	lhu	a5,74(s1)
    8000566c:	37fd                	addiw	a5,a5,-1
    8000566e:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005672:	8526                	mv	a0,s1
    80005674:	ffffe097          	auipc	ra,0xffffe
    80005678:	182080e7          	jalr	386(ra) # 800037f6 <iupdate>
  iunlockput(ip);
    8000567c:	8526                	mv	a0,s1
    8000567e:	ffffe097          	auipc	ra,0xffffe
    80005682:	4a4080e7          	jalr	1188(ra) # 80003b22 <iunlockput>
  end_op();
    80005686:	fffff097          	auipc	ra,0xfffff
    8000568a:	c7a080e7          	jalr	-902(ra) # 80004300 <end_op>
  return -1;
    8000568e:	57fd                	li	a5,-1
}
    80005690:	853e                	mv	a0,a5
    80005692:	70b2                	ld	ra,296(sp)
    80005694:	7412                	ld	s0,288(sp)
    80005696:	64f2                	ld	s1,280(sp)
    80005698:	6952                	ld	s2,272(sp)
    8000569a:	6155                	addi	sp,sp,304
    8000569c:	8082                	ret

000000008000569e <sys_unlink>:
{
    8000569e:	7151                	addi	sp,sp,-240
    800056a0:	f586                	sd	ra,232(sp)
    800056a2:	f1a2                	sd	s0,224(sp)
    800056a4:	eda6                	sd	s1,216(sp)
    800056a6:	e9ca                	sd	s2,208(sp)
    800056a8:	e5ce                	sd	s3,200(sp)
    800056aa:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    800056ac:	08000613          	li	a2,128
    800056b0:	f3040593          	addi	a1,s0,-208
    800056b4:	4501                	li	a0,0
    800056b6:	ffffd097          	auipc	ra,0xffffd
    800056ba:	6dc080e7          	jalr	1756(ra) # 80002d92 <argstr>
    800056be:	18054163          	bltz	a0,80005840 <sys_unlink+0x1a2>
  begin_op();
    800056c2:	fffff097          	auipc	ra,0xfffff
    800056c6:	bbe080e7          	jalr	-1090(ra) # 80004280 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    800056ca:	fb040593          	addi	a1,s0,-80
    800056ce:	f3040513          	addi	a0,s0,-208
    800056d2:	fffff097          	auipc	ra,0xfffff
    800056d6:	9c0080e7          	jalr	-1600(ra) # 80004092 <nameiparent>
    800056da:	84aa                	mv	s1,a0
    800056dc:	c979                	beqz	a0,800057b2 <sys_unlink+0x114>
  ilock(dp);
    800056de:	ffffe097          	auipc	ra,0xffffe
    800056e2:	1e2080e7          	jalr	482(ra) # 800038c0 <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    800056e6:	00003597          	auipc	a1,0x3
    800056ea:	03a58593          	addi	a1,a1,58 # 80008720 <syscalls+0x2c0>
    800056ee:	fb040513          	addi	a0,s0,-80
    800056f2:	ffffe097          	auipc	ra,0xffffe
    800056f6:	696080e7          	jalr	1686(ra) # 80003d88 <namecmp>
    800056fa:	14050a63          	beqz	a0,8000584e <sys_unlink+0x1b0>
    800056fe:	00003597          	auipc	a1,0x3
    80005702:	02a58593          	addi	a1,a1,42 # 80008728 <syscalls+0x2c8>
    80005706:	fb040513          	addi	a0,s0,-80
    8000570a:	ffffe097          	auipc	ra,0xffffe
    8000570e:	67e080e7          	jalr	1662(ra) # 80003d88 <namecmp>
    80005712:	12050e63          	beqz	a0,8000584e <sys_unlink+0x1b0>
  if((ip = dirlookup(dp, name, &off)) == 0)
    80005716:	f2c40613          	addi	a2,s0,-212
    8000571a:	fb040593          	addi	a1,s0,-80
    8000571e:	8526                	mv	a0,s1
    80005720:	ffffe097          	auipc	ra,0xffffe
    80005724:	682080e7          	jalr	1666(ra) # 80003da2 <dirlookup>
    80005728:	892a                	mv	s2,a0
    8000572a:	12050263          	beqz	a0,8000584e <sys_unlink+0x1b0>
  ilock(ip);
    8000572e:	ffffe097          	auipc	ra,0xffffe
    80005732:	192080e7          	jalr	402(ra) # 800038c0 <ilock>
  if(ip->nlink < 1)
    80005736:	04a91783          	lh	a5,74(s2)
    8000573a:	08f05263          	blez	a5,800057be <sys_unlink+0x120>
  if(ip->type == T_DIR && !isdirempty(ip)){
    8000573e:	04491703          	lh	a4,68(s2)
    80005742:	4785                	li	a5,1
    80005744:	08f70563          	beq	a4,a5,800057ce <sys_unlink+0x130>
  memset(&de, 0, sizeof(de));
    80005748:	4641                	li	a2,16
    8000574a:	4581                	li	a1,0
    8000574c:	fc040513          	addi	a0,s0,-64
    80005750:	ffffb097          	auipc	ra,0xffffb
    80005754:	71c080e7          	jalr	1820(ra) # 80000e6c <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005758:	4741                	li	a4,16
    8000575a:	f2c42683          	lw	a3,-212(s0)
    8000575e:	fc040613          	addi	a2,s0,-64
    80005762:	4581                	li	a1,0
    80005764:	8526                	mv	a0,s1
    80005766:	ffffe097          	auipc	ra,0xffffe
    8000576a:	506080e7          	jalr	1286(ra) # 80003c6c <writei>
    8000576e:	47c1                	li	a5,16
    80005770:	0af51563          	bne	a0,a5,8000581a <sys_unlink+0x17c>
  if(ip->type == T_DIR){
    80005774:	04491703          	lh	a4,68(s2)
    80005778:	4785                	li	a5,1
    8000577a:	0af70863          	beq	a4,a5,8000582a <sys_unlink+0x18c>
  iunlockput(dp);
    8000577e:	8526                	mv	a0,s1
    80005780:	ffffe097          	auipc	ra,0xffffe
    80005784:	3a2080e7          	jalr	930(ra) # 80003b22 <iunlockput>
  ip->nlink--;
    80005788:	04a95783          	lhu	a5,74(s2)
    8000578c:	37fd                	addiw	a5,a5,-1
    8000578e:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005792:	854a                	mv	a0,s2
    80005794:	ffffe097          	auipc	ra,0xffffe
    80005798:	062080e7          	jalr	98(ra) # 800037f6 <iupdate>
  iunlockput(ip);
    8000579c:	854a                	mv	a0,s2
    8000579e:	ffffe097          	auipc	ra,0xffffe
    800057a2:	384080e7          	jalr	900(ra) # 80003b22 <iunlockput>
  end_op();
    800057a6:	fffff097          	auipc	ra,0xfffff
    800057aa:	b5a080e7          	jalr	-1190(ra) # 80004300 <end_op>
  return 0;
    800057ae:	4501                	li	a0,0
    800057b0:	a84d                	j	80005862 <sys_unlink+0x1c4>
    end_op();
    800057b2:	fffff097          	auipc	ra,0xfffff
    800057b6:	b4e080e7          	jalr	-1202(ra) # 80004300 <end_op>
    return -1;
    800057ba:	557d                	li	a0,-1
    800057bc:	a05d                	j	80005862 <sys_unlink+0x1c4>
    panic("unlink: nlink < 1");
    800057be:	00003517          	auipc	a0,0x3
    800057c2:	f9250513          	addi	a0,a0,-110 # 80008750 <syscalls+0x2f0>
    800057c6:	ffffb097          	auipc	ra,0xffffb
    800057ca:	d82080e7          	jalr	-638(ra) # 80000548 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    800057ce:	04c92703          	lw	a4,76(s2)
    800057d2:	02000793          	li	a5,32
    800057d6:	f6e7f9e3          	bgeu	a5,a4,80005748 <sys_unlink+0xaa>
    800057da:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800057de:	4741                	li	a4,16
    800057e0:	86ce                	mv	a3,s3
    800057e2:	f1840613          	addi	a2,s0,-232
    800057e6:	4581                	li	a1,0
    800057e8:	854a                	mv	a0,s2
    800057ea:	ffffe097          	auipc	ra,0xffffe
    800057ee:	38a080e7          	jalr	906(ra) # 80003b74 <readi>
    800057f2:	47c1                	li	a5,16
    800057f4:	00f51b63          	bne	a0,a5,8000580a <sys_unlink+0x16c>
    if(de.inum != 0)
    800057f8:	f1845783          	lhu	a5,-232(s0)
    800057fc:	e7a1                	bnez	a5,80005844 <sys_unlink+0x1a6>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    800057fe:	29c1                	addiw	s3,s3,16
    80005800:	04c92783          	lw	a5,76(s2)
    80005804:	fcf9ede3          	bltu	s3,a5,800057de <sys_unlink+0x140>
    80005808:	b781                	j	80005748 <sys_unlink+0xaa>
      panic("isdirempty: readi");
    8000580a:	00003517          	auipc	a0,0x3
    8000580e:	f5e50513          	addi	a0,a0,-162 # 80008768 <syscalls+0x308>
    80005812:	ffffb097          	auipc	ra,0xffffb
    80005816:	d36080e7          	jalr	-714(ra) # 80000548 <panic>
    panic("unlink: writei");
    8000581a:	00003517          	auipc	a0,0x3
    8000581e:	f6650513          	addi	a0,a0,-154 # 80008780 <syscalls+0x320>
    80005822:	ffffb097          	auipc	ra,0xffffb
    80005826:	d26080e7          	jalr	-730(ra) # 80000548 <panic>
    dp->nlink--;
    8000582a:	04a4d783          	lhu	a5,74(s1)
    8000582e:	37fd                	addiw	a5,a5,-1
    80005830:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005834:	8526                	mv	a0,s1
    80005836:	ffffe097          	auipc	ra,0xffffe
    8000583a:	fc0080e7          	jalr	-64(ra) # 800037f6 <iupdate>
    8000583e:	b781                	j	8000577e <sys_unlink+0xe0>
    return -1;
    80005840:	557d                	li	a0,-1
    80005842:	a005                	j	80005862 <sys_unlink+0x1c4>
    iunlockput(ip);
    80005844:	854a                	mv	a0,s2
    80005846:	ffffe097          	auipc	ra,0xffffe
    8000584a:	2dc080e7          	jalr	732(ra) # 80003b22 <iunlockput>
  iunlockput(dp);
    8000584e:	8526                	mv	a0,s1
    80005850:	ffffe097          	auipc	ra,0xffffe
    80005854:	2d2080e7          	jalr	722(ra) # 80003b22 <iunlockput>
  end_op();
    80005858:	fffff097          	auipc	ra,0xfffff
    8000585c:	aa8080e7          	jalr	-1368(ra) # 80004300 <end_op>
  return -1;
    80005860:	557d                	li	a0,-1
}
    80005862:	70ae                	ld	ra,232(sp)
    80005864:	740e                	ld	s0,224(sp)
    80005866:	64ee                	ld	s1,216(sp)
    80005868:	694e                	ld	s2,208(sp)
    8000586a:	69ae                	ld	s3,200(sp)
    8000586c:	616d                	addi	sp,sp,240
    8000586e:	8082                	ret

0000000080005870 <sys_open>:

uint64
sys_open(void)
{
    80005870:	7131                	addi	sp,sp,-192
    80005872:	fd06                	sd	ra,184(sp)
    80005874:	f922                	sd	s0,176(sp)
    80005876:	f526                	sd	s1,168(sp)
    80005878:	f14a                	sd	s2,160(sp)
    8000587a:	ed4e                	sd	s3,152(sp)
    8000587c:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  if((n = argstr(0, path, MAXPATH)) < 0 || argint(1, &omode) < 0)
    8000587e:	08000613          	li	a2,128
    80005882:	f5040593          	addi	a1,s0,-176
    80005886:	4501                	li	a0,0
    80005888:	ffffd097          	auipc	ra,0xffffd
    8000588c:	50a080e7          	jalr	1290(ra) # 80002d92 <argstr>
    return -1;
    80005890:	54fd                	li	s1,-1
  if((n = argstr(0, path, MAXPATH)) < 0 || argint(1, &omode) < 0)
    80005892:	0c054163          	bltz	a0,80005954 <sys_open+0xe4>
    80005896:	f4c40593          	addi	a1,s0,-180
    8000589a:	4505                	li	a0,1
    8000589c:	ffffd097          	auipc	ra,0xffffd
    800058a0:	4b2080e7          	jalr	1202(ra) # 80002d4e <argint>
    800058a4:	0a054863          	bltz	a0,80005954 <sys_open+0xe4>

  begin_op();
    800058a8:	fffff097          	auipc	ra,0xfffff
    800058ac:	9d8080e7          	jalr	-1576(ra) # 80004280 <begin_op>

  if(omode & O_CREATE){
    800058b0:	f4c42783          	lw	a5,-180(s0)
    800058b4:	2007f793          	andi	a5,a5,512
    800058b8:	cbdd                	beqz	a5,8000596e <sys_open+0xfe>
    ip = create(path, T_FILE, 0, 0);
    800058ba:	4681                	li	a3,0
    800058bc:	4601                	li	a2,0
    800058be:	4589                	li	a1,2
    800058c0:	f5040513          	addi	a0,s0,-176
    800058c4:	00000097          	auipc	ra,0x0
    800058c8:	972080e7          	jalr	-1678(ra) # 80005236 <create>
    800058cc:	892a                	mv	s2,a0
    if(ip == 0){
    800058ce:	c959                	beqz	a0,80005964 <sys_open+0xf4>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    800058d0:	04491703          	lh	a4,68(s2)
    800058d4:	478d                	li	a5,3
    800058d6:	00f71763          	bne	a4,a5,800058e4 <sys_open+0x74>
    800058da:	04695703          	lhu	a4,70(s2)
    800058de:	47a5                	li	a5,9
    800058e0:	0ce7ec63          	bltu	a5,a4,800059b8 <sys_open+0x148>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    800058e4:	fffff097          	auipc	ra,0xfffff
    800058e8:	db2080e7          	jalr	-590(ra) # 80004696 <filealloc>
    800058ec:	89aa                	mv	s3,a0
    800058ee:	10050263          	beqz	a0,800059f2 <sys_open+0x182>
    800058f2:	00000097          	auipc	ra,0x0
    800058f6:	902080e7          	jalr	-1790(ra) # 800051f4 <fdalloc>
    800058fa:	84aa                	mv	s1,a0
    800058fc:	0e054663          	bltz	a0,800059e8 <sys_open+0x178>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80005900:	04491703          	lh	a4,68(s2)
    80005904:	478d                	li	a5,3
    80005906:	0cf70463          	beq	a4,a5,800059ce <sys_open+0x15e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000590a:	4789                	li	a5,2
    8000590c:	00f9a023          	sw	a5,0(s3)
    f->off = 0;
    80005910:	0209a023          	sw	zero,32(s3)
  }
  f->ip = ip;
    80005914:	0129bc23          	sd	s2,24(s3)
  f->readable = !(omode & O_WRONLY);
    80005918:	f4c42783          	lw	a5,-180(s0)
    8000591c:	0017c713          	xori	a4,a5,1
    80005920:	8b05                	andi	a4,a4,1
    80005922:	00e98423          	sb	a4,8(s3)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005926:	0037f713          	andi	a4,a5,3
    8000592a:	00e03733          	snez	a4,a4
    8000592e:	00e984a3          	sb	a4,9(s3)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80005932:	4007f793          	andi	a5,a5,1024
    80005936:	c791                	beqz	a5,80005942 <sys_open+0xd2>
    80005938:	04491703          	lh	a4,68(s2)
    8000593c:	4789                	li	a5,2
    8000593e:	08f70f63          	beq	a4,a5,800059dc <sys_open+0x16c>
    itrunc(ip);
  }

  iunlock(ip);
    80005942:	854a                	mv	a0,s2
    80005944:	ffffe097          	auipc	ra,0xffffe
    80005948:	03e080e7          	jalr	62(ra) # 80003982 <iunlock>
  end_op();
    8000594c:	fffff097          	auipc	ra,0xfffff
    80005950:	9b4080e7          	jalr	-1612(ra) # 80004300 <end_op>

  return fd;
}
    80005954:	8526                	mv	a0,s1
    80005956:	70ea                	ld	ra,184(sp)
    80005958:	744a                	ld	s0,176(sp)
    8000595a:	74aa                	ld	s1,168(sp)
    8000595c:	790a                	ld	s2,160(sp)
    8000595e:	69ea                	ld	s3,152(sp)
    80005960:	6129                	addi	sp,sp,192
    80005962:	8082                	ret
      end_op();
    80005964:	fffff097          	auipc	ra,0xfffff
    80005968:	99c080e7          	jalr	-1636(ra) # 80004300 <end_op>
      return -1;
    8000596c:	b7e5                	j	80005954 <sys_open+0xe4>
    if((ip = namei(path)) == 0){
    8000596e:	f5040513          	addi	a0,s0,-176
    80005972:	ffffe097          	auipc	ra,0xffffe
    80005976:	702080e7          	jalr	1794(ra) # 80004074 <namei>
    8000597a:	892a                	mv	s2,a0
    8000597c:	c905                	beqz	a0,800059ac <sys_open+0x13c>
    ilock(ip);
    8000597e:	ffffe097          	auipc	ra,0xffffe
    80005982:	f42080e7          	jalr	-190(ra) # 800038c0 <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80005986:	04491703          	lh	a4,68(s2)
    8000598a:	4785                	li	a5,1
    8000598c:	f4f712e3          	bne	a4,a5,800058d0 <sys_open+0x60>
    80005990:	f4c42783          	lw	a5,-180(s0)
    80005994:	dba1                	beqz	a5,800058e4 <sys_open+0x74>
      iunlockput(ip);
    80005996:	854a                	mv	a0,s2
    80005998:	ffffe097          	auipc	ra,0xffffe
    8000599c:	18a080e7          	jalr	394(ra) # 80003b22 <iunlockput>
      end_op();
    800059a0:	fffff097          	auipc	ra,0xfffff
    800059a4:	960080e7          	jalr	-1696(ra) # 80004300 <end_op>
      return -1;
    800059a8:	54fd                	li	s1,-1
    800059aa:	b76d                	j	80005954 <sys_open+0xe4>
      end_op();
    800059ac:	fffff097          	auipc	ra,0xfffff
    800059b0:	954080e7          	jalr	-1708(ra) # 80004300 <end_op>
      return -1;
    800059b4:	54fd                	li	s1,-1
    800059b6:	bf79                	j	80005954 <sys_open+0xe4>
    iunlockput(ip);
    800059b8:	854a                	mv	a0,s2
    800059ba:	ffffe097          	auipc	ra,0xffffe
    800059be:	168080e7          	jalr	360(ra) # 80003b22 <iunlockput>
    end_op();
    800059c2:	fffff097          	auipc	ra,0xfffff
    800059c6:	93e080e7          	jalr	-1730(ra) # 80004300 <end_op>
    return -1;
    800059ca:	54fd                	li	s1,-1
    800059cc:	b761                	j	80005954 <sys_open+0xe4>
    f->type = FD_DEVICE;
    800059ce:	00f9a023          	sw	a5,0(s3)
    f->major = ip->major;
    800059d2:	04691783          	lh	a5,70(s2)
    800059d6:	02f99223          	sh	a5,36(s3)
    800059da:	bf2d                	j	80005914 <sys_open+0xa4>
    itrunc(ip);
    800059dc:	854a                	mv	a0,s2
    800059de:	ffffe097          	auipc	ra,0xffffe
    800059e2:	ff0080e7          	jalr	-16(ra) # 800039ce <itrunc>
    800059e6:	bfb1                	j	80005942 <sys_open+0xd2>
      fileclose(f);
    800059e8:	854e                	mv	a0,s3
    800059ea:	fffff097          	auipc	ra,0xfffff
    800059ee:	d68080e7          	jalr	-664(ra) # 80004752 <fileclose>
    iunlockput(ip);
    800059f2:	854a                	mv	a0,s2
    800059f4:	ffffe097          	auipc	ra,0xffffe
    800059f8:	12e080e7          	jalr	302(ra) # 80003b22 <iunlockput>
    end_op();
    800059fc:	fffff097          	auipc	ra,0xfffff
    80005a00:	904080e7          	jalr	-1788(ra) # 80004300 <end_op>
    return -1;
    80005a04:	54fd                	li	s1,-1
    80005a06:	b7b9                	j	80005954 <sys_open+0xe4>

0000000080005a08 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005a08:	7175                	addi	sp,sp,-144
    80005a0a:	e506                	sd	ra,136(sp)
    80005a0c:	e122                	sd	s0,128(sp)
    80005a0e:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80005a10:	fffff097          	auipc	ra,0xfffff
    80005a14:	870080e7          	jalr	-1936(ra) # 80004280 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80005a18:	08000613          	li	a2,128
    80005a1c:	f7040593          	addi	a1,s0,-144
    80005a20:	4501                	li	a0,0
    80005a22:	ffffd097          	auipc	ra,0xffffd
    80005a26:	370080e7          	jalr	880(ra) # 80002d92 <argstr>
    80005a2a:	02054963          	bltz	a0,80005a5c <sys_mkdir+0x54>
    80005a2e:	4681                	li	a3,0
    80005a30:	4601                	li	a2,0
    80005a32:	4585                	li	a1,1
    80005a34:	f7040513          	addi	a0,s0,-144
    80005a38:	fffff097          	auipc	ra,0xfffff
    80005a3c:	7fe080e7          	jalr	2046(ra) # 80005236 <create>
    80005a40:	cd11                	beqz	a0,80005a5c <sys_mkdir+0x54>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005a42:	ffffe097          	auipc	ra,0xffffe
    80005a46:	0e0080e7          	jalr	224(ra) # 80003b22 <iunlockput>
  end_op();
    80005a4a:	fffff097          	auipc	ra,0xfffff
    80005a4e:	8b6080e7          	jalr	-1866(ra) # 80004300 <end_op>
  return 0;
    80005a52:	4501                	li	a0,0
}
    80005a54:	60aa                	ld	ra,136(sp)
    80005a56:	640a                	ld	s0,128(sp)
    80005a58:	6149                	addi	sp,sp,144
    80005a5a:	8082                	ret
    end_op();
    80005a5c:	fffff097          	auipc	ra,0xfffff
    80005a60:	8a4080e7          	jalr	-1884(ra) # 80004300 <end_op>
    return -1;
    80005a64:	557d                	li	a0,-1
    80005a66:	b7fd                	j	80005a54 <sys_mkdir+0x4c>

0000000080005a68 <sys_mknod>:

uint64
sys_mknod(void)
{
    80005a68:	7135                	addi	sp,sp,-160
    80005a6a:	ed06                	sd	ra,152(sp)
    80005a6c:	e922                	sd	s0,144(sp)
    80005a6e:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005a70:	fffff097          	auipc	ra,0xfffff
    80005a74:	810080e7          	jalr	-2032(ra) # 80004280 <begin_op>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80005a78:	08000613          	li	a2,128
    80005a7c:	f7040593          	addi	a1,s0,-144
    80005a80:	4501                	li	a0,0
    80005a82:	ffffd097          	auipc	ra,0xffffd
    80005a86:	310080e7          	jalr	784(ra) # 80002d92 <argstr>
    80005a8a:	04054a63          	bltz	a0,80005ade <sys_mknod+0x76>
     argint(1, &major) < 0 ||
    80005a8e:	f6c40593          	addi	a1,s0,-148
    80005a92:	4505                	li	a0,1
    80005a94:	ffffd097          	auipc	ra,0xffffd
    80005a98:	2ba080e7          	jalr	698(ra) # 80002d4e <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80005a9c:	04054163          	bltz	a0,80005ade <sys_mknod+0x76>
     argint(2, &minor) < 0 ||
    80005aa0:	f6840593          	addi	a1,s0,-152
    80005aa4:	4509                	li	a0,2
    80005aa6:	ffffd097          	auipc	ra,0xffffd
    80005aaa:	2a8080e7          	jalr	680(ra) # 80002d4e <argint>
     argint(1, &major) < 0 ||
    80005aae:	02054863          	bltz	a0,80005ade <sys_mknod+0x76>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    80005ab2:	f6841683          	lh	a3,-152(s0)
    80005ab6:	f6c41603          	lh	a2,-148(s0)
    80005aba:	458d                	li	a1,3
    80005abc:	f7040513          	addi	a0,s0,-144
    80005ac0:	fffff097          	auipc	ra,0xfffff
    80005ac4:	776080e7          	jalr	1910(ra) # 80005236 <create>
     argint(2, &minor) < 0 ||
    80005ac8:	c919                	beqz	a0,80005ade <sys_mknod+0x76>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005aca:	ffffe097          	auipc	ra,0xffffe
    80005ace:	058080e7          	jalr	88(ra) # 80003b22 <iunlockput>
  end_op();
    80005ad2:	fffff097          	auipc	ra,0xfffff
    80005ad6:	82e080e7          	jalr	-2002(ra) # 80004300 <end_op>
  return 0;
    80005ada:	4501                	li	a0,0
    80005adc:	a031                	j	80005ae8 <sys_mknod+0x80>
    end_op();
    80005ade:	fffff097          	auipc	ra,0xfffff
    80005ae2:	822080e7          	jalr	-2014(ra) # 80004300 <end_op>
    return -1;
    80005ae6:	557d                	li	a0,-1
}
    80005ae8:	60ea                	ld	ra,152(sp)
    80005aea:	644a                	ld	s0,144(sp)
    80005aec:	610d                	addi	sp,sp,160
    80005aee:	8082                	ret

0000000080005af0 <sys_chdir>:

uint64
sys_chdir(void)
{
    80005af0:	7135                	addi	sp,sp,-160
    80005af2:	ed06                	sd	ra,152(sp)
    80005af4:	e922                	sd	s0,144(sp)
    80005af6:	e526                	sd	s1,136(sp)
    80005af8:	e14a                	sd	s2,128(sp)
    80005afa:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005afc:	ffffc097          	auipc	ra,0xffffc
    80005b00:	124080e7          	jalr	292(ra) # 80001c20 <myproc>
    80005b04:	892a                	mv	s2,a0
  
  begin_op();
    80005b06:	ffffe097          	auipc	ra,0xffffe
    80005b0a:	77a080e7          	jalr	1914(ra) # 80004280 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    80005b0e:	08000613          	li	a2,128
    80005b12:	f6040593          	addi	a1,s0,-160
    80005b16:	4501                	li	a0,0
    80005b18:	ffffd097          	auipc	ra,0xffffd
    80005b1c:	27a080e7          	jalr	634(ra) # 80002d92 <argstr>
    80005b20:	04054b63          	bltz	a0,80005b76 <sys_chdir+0x86>
    80005b24:	f6040513          	addi	a0,s0,-160
    80005b28:	ffffe097          	auipc	ra,0xffffe
    80005b2c:	54c080e7          	jalr	1356(ra) # 80004074 <namei>
    80005b30:	84aa                	mv	s1,a0
    80005b32:	c131                	beqz	a0,80005b76 <sys_chdir+0x86>
    end_op();
    return -1;
  }
  ilock(ip);
    80005b34:	ffffe097          	auipc	ra,0xffffe
    80005b38:	d8c080e7          	jalr	-628(ra) # 800038c0 <ilock>
  if(ip->type != T_DIR){
    80005b3c:	04449703          	lh	a4,68(s1)
    80005b40:	4785                	li	a5,1
    80005b42:	04f71063          	bne	a4,a5,80005b82 <sys_chdir+0x92>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005b46:	8526                	mv	a0,s1
    80005b48:	ffffe097          	auipc	ra,0xffffe
    80005b4c:	e3a080e7          	jalr	-454(ra) # 80003982 <iunlock>
  iput(p->cwd);
    80005b50:	15093503          	ld	a0,336(s2)
    80005b54:	ffffe097          	auipc	ra,0xffffe
    80005b58:	f26080e7          	jalr	-218(ra) # 80003a7a <iput>
  end_op();
    80005b5c:	ffffe097          	auipc	ra,0xffffe
    80005b60:	7a4080e7          	jalr	1956(ra) # 80004300 <end_op>
  p->cwd = ip;
    80005b64:	14993823          	sd	s1,336(s2)
  return 0;
    80005b68:	4501                	li	a0,0
}
    80005b6a:	60ea                	ld	ra,152(sp)
    80005b6c:	644a                	ld	s0,144(sp)
    80005b6e:	64aa                	ld	s1,136(sp)
    80005b70:	690a                	ld	s2,128(sp)
    80005b72:	610d                	addi	sp,sp,160
    80005b74:	8082                	ret
    end_op();
    80005b76:	ffffe097          	auipc	ra,0xffffe
    80005b7a:	78a080e7          	jalr	1930(ra) # 80004300 <end_op>
    return -1;
    80005b7e:	557d                	li	a0,-1
    80005b80:	b7ed                	j	80005b6a <sys_chdir+0x7a>
    iunlockput(ip);
    80005b82:	8526                	mv	a0,s1
    80005b84:	ffffe097          	auipc	ra,0xffffe
    80005b88:	f9e080e7          	jalr	-98(ra) # 80003b22 <iunlockput>
    end_op();
    80005b8c:	ffffe097          	auipc	ra,0xffffe
    80005b90:	774080e7          	jalr	1908(ra) # 80004300 <end_op>
    return -1;
    80005b94:	557d                	li	a0,-1
    80005b96:	bfd1                	j	80005b6a <sys_chdir+0x7a>

0000000080005b98 <sys_exec>:

uint64
sys_exec(void)
{
    80005b98:	7145                	addi	sp,sp,-464
    80005b9a:	e786                	sd	ra,456(sp)
    80005b9c:	e3a2                	sd	s0,448(sp)
    80005b9e:	ff26                	sd	s1,440(sp)
    80005ba0:	fb4a                	sd	s2,432(sp)
    80005ba2:	f74e                	sd	s3,424(sp)
    80005ba4:	f352                	sd	s4,416(sp)
    80005ba6:	ef56                	sd	s5,408(sp)
    80005ba8:	0b80                	addi	s0,sp,464
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  if(argstr(0, path, MAXPATH) < 0 || argaddr(1, &uargv) < 0){
    80005baa:	08000613          	li	a2,128
    80005bae:	f4040593          	addi	a1,s0,-192
    80005bb2:	4501                	li	a0,0
    80005bb4:	ffffd097          	auipc	ra,0xffffd
    80005bb8:	1de080e7          	jalr	478(ra) # 80002d92 <argstr>
    return -1;
    80005bbc:	597d                	li	s2,-1
  if(argstr(0, path, MAXPATH) < 0 || argaddr(1, &uargv) < 0){
    80005bbe:	0c054a63          	bltz	a0,80005c92 <sys_exec+0xfa>
    80005bc2:	e3840593          	addi	a1,s0,-456
    80005bc6:	4505                	li	a0,1
    80005bc8:	ffffd097          	auipc	ra,0xffffd
    80005bcc:	1a8080e7          	jalr	424(ra) # 80002d70 <argaddr>
    80005bd0:	0c054163          	bltz	a0,80005c92 <sys_exec+0xfa>
  }
  memset(argv, 0, sizeof(argv));
    80005bd4:	10000613          	li	a2,256
    80005bd8:	4581                	li	a1,0
    80005bda:	e4040513          	addi	a0,s0,-448
    80005bde:	ffffb097          	auipc	ra,0xffffb
    80005be2:	28e080e7          	jalr	654(ra) # 80000e6c <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80005be6:	e4040493          	addi	s1,s0,-448
  memset(argv, 0, sizeof(argv));
    80005bea:	89a6                	mv	s3,s1
    80005bec:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    80005bee:	02000a13          	li	s4,32
    80005bf2:	00090a9b          	sext.w	s5,s2
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80005bf6:	00391513          	slli	a0,s2,0x3
    80005bfa:	e3040593          	addi	a1,s0,-464
    80005bfe:	e3843783          	ld	a5,-456(s0)
    80005c02:	953e                	add	a0,a0,a5
    80005c04:	ffffd097          	auipc	ra,0xffffd
    80005c08:	0b0080e7          	jalr	176(ra) # 80002cb4 <fetchaddr>
    80005c0c:	02054a63          	bltz	a0,80005c40 <sys_exec+0xa8>
      goto bad;
    }
    if(uarg == 0){
    80005c10:	e3043783          	ld	a5,-464(s0)
    80005c14:	c3b9                	beqz	a5,80005c5a <sys_exec+0xc2>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80005c16:	ffffb097          	auipc	ra,0xffffb
    80005c1a:	f66080e7          	jalr	-154(ra) # 80000b7c <kalloc>
    80005c1e:	85aa                	mv	a1,a0
    80005c20:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80005c24:	cd11                	beqz	a0,80005c40 <sys_exec+0xa8>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005c26:	6605                	lui	a2,0x1
    80005c28:	e3043503          	ld	a0,-464(s0)
    80005c2c:	ffffd097          	auipc	ra,0xffffd
    80005c30:	0da080e7          	jalr	218(ra) # 80002d06 <fetchstr>
    80005c34:	00054663          	bltz	a0,80005c40 <sys_exec+0xa8>
    if(i >= NELEM(argv)){
    80005c38:	0905                	addi	s2,s2,1
    80005c3a:	09a1                	addi	s3,s3,8
    80005c3c:	fb491be3          	bne	s2,s4,80005bf2 <sys_exec+0x5a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005c40:	10048913          	addi	s2,s1,256
    80005c44:	6088                	ld	a0,0(s1)
    80005c46:	c529                	beqz	a0,80005c90 <sys_exec+0xf8>
    kfree(argv[i]);
    80005c48:	ffffb097          	auipc	ra,0xffffb
    80005c4c:	ddc080e7          	jalr	-548(ra) # 80000a24 <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005c50:	04a1                	addi	s1,s1,8
    80005c52:	ff2499e3          	bne	s1,s2,80005c44 <sys_exec+0xac>
  return -1;
    80005c56:	597d                	li	s2,-1
    80005c58:	a82d                	j	80005c92 <sys_exec+0xfa>
      argv[i] = 0;
    80005c5a:	0a8e                	slli	s5,s5,0x3
    80005c5c:	fc040793          	addi	a5,s0,-64
    80005c60:	9abe                	add	s5,s5,a5
    80005c62:	e80ab023          	sd	zero,-384(s5)
  int ret = exec(path, argv);
    80005c66:	e4040593          	addi	a1,s0,-448
    80005c6a:	f4040513          	addi	a0,s0,-192
    80005c6e:	fffff097          	auipc	ra,0xfffff
    80005c72:	194080e7          	jalr	404(ra) # 80004e02 <exec>
    80005c76:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005c78:	10048993          	addi	s3,s1,256
    80005c7c:	6088                	ld	a0,0(s1)
    80005c7e:	c911                	beqz	a0,80005c92 <sys_exec+0xfa>
    kfree(argv[i]);
    80005c80:	ffffb097          	auipc	ra,0xffffb
    80005c84:	da4080e7          	jalr	-604(ra) # 80000a24 <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005c88:	04a1                	addi	s1,s1,8
    80005c8a:	ff3499e3          	bne	s1,s3,80005c7c <sys_exec+0xe4>
    80005c8e:	a011                	j	80005c92 <sys_exec+0xfa>
  return -1;
    80005c90:	597d                	li	s2,-1
}
    80005c92:	854a                	mv	a0,s2
    80005c94:	60be                	ld	ra,456(sp)
    80005c96:	641e                	ld	s0,448(sp)
    80005c98:	74fa                	ld	s1,440(sp)
    80005c9a:	795a                	ld	s2,432(sp)
    80005c9c:	79ba                	ld	s3,424(sp)
    80005c9e:	7a1a                	ld	s4,416(sp)
    80005ca0:	6afa                	ld	s5,408(sp)
    80005ca2:	6179                	addi	sp,sp,464
    80005ca4:	8082                	ret

0000000080005ca6 <sys_pipe>:

uint64
sys_pipe(void)
{
    80005ca6:	7139                	addi	sp,sp,-64
    80005ca8:	fc06                	sd	ra,56(sp)
    80005caa:	f822                	sd	s0,48(sp)
    80005cac:	f426                	sd	s1,40(sp)
    80005cae:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005cb0:	ffffc097          	auipc	ra,0xffffc
    80005cb4:	f70080e7          	jalr	-144(ra) # 80001c20 <myproc>
    80005cb8:	84aa                	mv	s1,a0

  if(argaddr(0, &fdarray) < 0)
    80005cba:	fd840593          	addi	a1,s0,-40
    80005cbe:	4501                	li	a0,0
    80005cc0:	ffffd097          	auipc	ra,0xffffd
    80005cc4:	0b0080e7          	jalr	176(ra) # 80002d70 <argaddr>
    return -1;
    80005cc8:	57fd                	li	a5,-1
  if(argaddr(0, &fdarray) < 0)
    80005cca:	0e054063          	bltz	a0,80005daa <sys_pipe+0x104>
  if(pipealloc(&rf, &wf) < 0)
    80005cce:	fc840593          	addi	a1,s0,-56
    80005cd2:	fd040513          	addi	a0,s0,-48
    80005cd6:	fffff097          	auipc	ra,0xfffff
    80005cda:	dd2080e7          	jalr	-558(ra) # 80004aa8 <pipealloc>
    return -1;
    80005cde:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80005ce0:	0c054563          	bltz	a0,80005daa <sys_pipe+0x104>
  fd0 = -1;
    80005ce4:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80005ce8:	fd043503          	ld	a0,-48(s0)
    80005cec:	fffff097          	auipc	ra,0xfffff
    80005cf0:	508080e7          	jalr	1288(ra) # 800051f4 <fdalloc>
    80005cf4:	fca42223          	sw	a0,-60(s0)
    80005cf8:	08054c63          	bltz	a0,80005d90 <sys_pipe+0xea>
    80005cfc:	fc843503          	ld	a0,-56(s0)
    80005d00:	fffff097          	auipc	ra,0xfffff
    80005d04:	4f4080e7          	jalr	1268(ra) # 800051f4 <fdalloc>
    80005d08:	fca42023          	sw	a0,-64(s0)
    80005d0c:	06054863          	bltz	a0,80005d7c <sys_pipe+0xd6>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005d10:	4691                	li	a3,4
    80005d12:	fc440613          	addi	a2,s0,-60
    80005d16:	fd843583          	ld	a1,-40(s0)
    80005d1a:	68a8                	ld	a0,80(s1)
    80005d1c:	ffffc097          	auipc	ra,0xffffc
    80005d20:	cf0080e7          	jalr	-784(ra) # 80001a0c <copyout>
    80005d24:	02054063          	bltz	a0,80005d44 <sys_pipe+0x9e>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    80005d28:	4691                	li	a3,4
    80005d2a:	fc040613          	addi	a2,s0,-64
    80005d2e:	fd843583          	ld	a1,-40(s0)
    80005d32:	0591                	addi	a1,a1,4
    80005d34:	68a8                	ld	a0,80(s1)
    80005d36:	ffffc097          	auipc	ra,0xffffc
    80005d3a:	cd6080e7          	jalr	-810(ra) # 80001a0c <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005d3e:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005d40:	06055563          	bgez	a0,80005daa <sys_pipe+0x104>
    p->ofile[fd0] = 0;
    80005d44:	fc442783          	lw	a5,-60(s0)
    80005d48:	07e9                	addi	a5,a5,26
    80005d4a:	078e                	slli	a5,a5,0x3
    80005d4c:	97a6                	add	a5,a5,s1
    80005d4e:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005d52:	fc042503          	lw	a0,-64(s0)
    80005d56:	0569                	addi	a0,a0,26
    80005d58:	050e                	slli	a0,a0,0x3
    80005d5a:	9526                	add	a0,a0,s1
    80005d5c:	00053023          	sd	zero,0(a0)
    fileclose(rf);
    80005d60:	fd043503          	ld	a0,-48(s0)
    80005d64:	fffff097          	auipc	ra,0xfffff
    80005d68:	9ee080e7          	jalr	-1554(ra) # 80004752 <fileclose>
    fileclose(wf);
    80005d6c:	fc843503          	ld	a0,-56(s0)
    80005d70:	fffff097          	auipc	ra,0xfffff
    80005d74:	9e2080e7          	jalr	-1566(ra) # 80004752 <fileclose>
    return -1;
    80005d78:	57fd                	li	a5,-1
    80005d7a:	a805                	j	80005daa <sys_pipe+0x104>
    if(fd0 >= 0)
    80005d7c:	fc442783          	lw	a5,-60(s0)
    80005d80:	0007c863          	bltz	a5,80005d90 <sys_pipe+0xea>
      p->ofile[fd0] = 0;
    80005d84:	01a78513          	addi	a0,a5,26
    80005d88:	050e                	slli	a0,a0,0x3
    80005d8a:	9526                	add	a0,a0,s1
    80005d8c:	00053023          	sd	zero,0(a0)
    fileclose(rf);
    80005d90:	fd043503          	ld	a0,-48(s0)
    80005d94:	fffff097          	auipc	ra,0xfffff
    80005d98:	9be080e7          	jalr	-1602(ra) # 80004752 <fileclose>
    fileclose(wf);
    80005d9c:	fc843503          	ld	a0,-56(s0)
    80005da0:	fffff097          	auipc	ra,0xfffff
    80005da4:	9b2080e7          	jalr	-1614(ra) # 80004752 <fileclose>
    return -1;
    80005da8:	57fd                	li	a5,-1
}
    80005daa:	853e                	mv	a0,a5
    80005dac:	70e2                	ld	ra,56(sp)
    80005dae:	7442                	ld	s0,48(sp)
    80005db0:	74a2                	ld	s1,40(sp)
    80005db2:	6121                	addi	sp,sp,64
    80005db4:	8082                	ret
	...

0000000080005dc0 <kernelvec>:
    80005dc0:	7111                	addi	sp,sp,-256
    80005dc2:	e006                	sd	ra,0(sp)
    80005dc4:	e40a                	sd	sp,8(sp)
    80005dc6:	e80e                	sd	gp,16(sp)
    80005dc8:	ec12                	sd	tp,24(sp)
    80005dca:	f016                	sd	t0,32(sp)
    80005dcc:	f41a                	sd	t1,40(sp)
    80005dce:	f81e                	sd	t2,48(sp)
    80005dd0:	fc22                	sd	s0,56(sp)
    80005dd2:	e0a6                	sd	s1,64(sp)
    80005dd4:	e4aa                	sd	a0,72(sp)
    80005dd6:	e8ae                	sd	a1,80(sp)
    80005dd8:	ecb2                	sd	a2,88(sp)
    80005dda:	f0b6                	sd	a3,96(sp)
    80005ddc:	f4ba                	sd	a4,104(sp)
    80005dde:	f8be                	sd	a5,112(sp)
    80005de0:	fcc2                	sd	a6,120(sp)
    80005de2:	e146                	sd	a7,128(sp)
    80005de4:	e54a                	sd	s2,136(sp)
    80005de6:	e94e                	sd	s3,144(sp)
    80005de8:	ed52                	sd	s4,152(sp)
    80005dea:	f156                	sd	s5,160(sp)
    80005dec:	f55a                	sd	s6,168(sp)
    80005dee:	f95e                	sd	s7,176(sp)
    80005df0:	fd62                	sd	s8,184(sp)
    80005df2:	e1e6                	sd	s9,192(sp)
    80005df4:	e5ea                	sd	s10,200(sp)
    80005df6:	e9ee                	sd	s11,208(sp)
    80005df8:	edf2                	sd	t3,216(sp)
    80005dfa:	f1f6                	sd	t4,224(sp)
    80005dfc:	f5fa                	sd	t5,232(sp)
    80005dfe:	f9fe                	sd	t6,240(sp)
    80005e00:	d81fc0ef          	jal	ra,80002b80 <kerneltrap>
    80005e04:	6082                	ld	ra,0(sp)
    80005e06:	6122                	ld	sp,8(sp)
    80005e08:	61c2                	ld	gp,16(sp)
    80005e0a:	7282                	ld	t0,32(sp)
    80005e0c:	7322                	ld	t1,40(sp)
    80005e0e:	73c2                	ld	t2,48(sp)
    80005e10:	7462                	ld	s0,56(sp)
    80005e12:	6486                	ld	s1,64(sp)
    80005e14:	6526                	ld	a0,72(sp)
    80005e16:	65c6                	ld	a1,80(sp)
    80005e18:	6666                	ld	a2,88(sp)
    80005e1a:	7686                	ld	a3,96(sp)
    80005e1c:	7726                	ld	a4,104(sp)
    80005e1e:	77c6                	ld	a5,112(sp)
    80005e20:	7866                	ld	a6,120(sp)
    80005e22:	688a                	ld	a7,128(sp)
    80005e24:	692a                	ld	s2,136(sp)
    80005e26:	69ca                	ld	s3,144(sp)
    80005e28:	6a6a                	ld	s4,152(sp)
    80005e2a:	7a8a                	ld	s5,160(sp)
    80005e2c:	7b2a                	ld	s6,168(sp)
    80005e2e:	7bca                	ld	s7,176(sp)
    80005e30:	7c6a                	ld	s8,184(sp)
    80005e32:	6c8e                	ld	s9,192(sp)
    80005e34:	6d2e                	ld	s10,200(sp)
    80005e36:	6dce                	ld	s11,208(sp)
    80005e38:	6e6e                	ld	t3,216(sp)
    80005e3a:	7e8e                	ld	t4,224(sp)
    80005e3c:	7f2e                	ld	t5,232(sp)
    80005e3e:	7fce                	ld	t6,240(sp)
    80005e40:	6111                	addi	sp,sp,256
    80005e42:	10200073          	sret
    80005e46:	00000013          	nop
    80005e4a:	00000013          	nop
    80005e4e:	0001                	nop

0000000080005e50 <timervec>:
    80005e50:	34051573          	csrrw	a0,mscratch,a0
    80005e54:	e10c                	sd	a1,0(a0)
    80005e56:	e510                	sd	a2,8(a0)
    80005e58:	e914                	sd	a3,16(a0)
    80005e5a:	710c                	ld	a1,32(a0)
    80005e5c:	7510                	ld	a2,40(a0)
    80005e5e:	6194                	ld	a3,0(a1)
    80005e60:	96b2                	add	a3,a3,a2
    80005e62:	e194                	sd	a3,0(a1)
    80005e64:	4589                	li	a1,2
    80005e66:	14459073          	csrw	sip,a1
    80005e6a:	6914                	ld	a3,16(a0)
    80005e6c:	6510                	ld	a2,8(a0)
    80005e6e:	610c                	ld	a1,0(a0)
    80005e70:	34051573          	csrrw	a0,mscratch,a0
    80005e74:	30200073          	mret
	...

0000000080005e7a <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80005e7a:	1141                	addi	sp,sp,-16
    80005e7c:	e422                	sd	s0,8(sp)
    80005e7e:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80005e80:	0c0007b7          	lui	a5,0xc000
    80005e84:	4705                	li	a4,1
    80005e86:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    80005e88:	c3d8                	sw	a4,4(a5)
}
    80005e8a:	6422                	ld	s0,8(sp)
    80005e8c:	0141                	addi	sp,sp,16
    80005e8e:	8082                	ret

0000000080005e90 <plicinithart>:

void
plicinithart(void)
{
    80005e90:	1141                	addi	sp,sp,-16
    80005e92:	e406                	sd	ra,8(sp)
    80005e94:	e022                	sd	s0,0(sp)
    80005e96:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005e98:	ffffc097          	auipc	ra,0xffffc
    80005e9c:	d5c080e7          	jalr	-676(ra) # 80001bf4 <cpuid>
  
  // set uart's enable bit for this hart's S-mode. 
  *(uint32*)PLIC_SENABLE(hart)= (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80005ea0:	0085171b          	slliw	a4,a0,0x8
    80005ea4:	0c0027b7          	lui	a5,0xc002
    80005ea8:	97ba                	add	a5,a5,a4
    80005eaa:	40200713          	li	a4,1026
    80005eae:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80005eb2:	00d5151b          	slliw	a0,a0,0xd
    80005eb6:	0c2017b7          	lui	a5,0xc201
    80005eba:	953e                	add	a0,a0,a5
    80005ebc:	00052023          	sw	zero,0(a0)
}
    80005ec0:	60a2                	ld	ra,8(sp)
    80005ec2:	6402                	ld	s0,0(sp)
    80005ec4:	0141                	addi	sp,sp,16
    80005ec6:	8082                	ret

0000000080005ec8 <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005ec8:	1141                	addi	sp,sp,-16
    80005eca:	e406                	sd	ra,8(sp)
    80005ecc:	e022                	sd	s0,0(sp)
    80005ece:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005ed0:	ffffc097          	auipc	ra,0xffffc
    80005ed4:	d24080e7          	jalr	-732(ra) # 80001bf4 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80005ed8:	00d5179b          	slliw	a5,a0,0xd
    80005edc:	0c201537          	lui	a0,0xc201
    80005ee0:	953e                	add	a0,a0,a5
  return irq;
}
    80005ee2:	4148                	lw	a0,4(a0)
    80005ee4:	60a2                	ld	ra,8(sp)
    80005ee6:	6402                	ld	s0,0(sp)
    80005ee8:	0141                	addi	sp,sp,16
    80005eea:	8082                	ret

0000000080005eec <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005eec:	1101                	addi	sp,sp,-32
    80005eee:	ec06                	sd	ra,24(sp)
    80005ef0:	e822                	sd	s0,16(sp)
    80005ef2:	e426                	sd	s1,8(sp)
    80005ef4:	1000                	addi	s0,sp,32
    80005ef6:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005ef8:	ffffc097          	auipc	ra,0xffffc
    80005efc:	cfc080e7          	jalr	-772(ra) # 80001bf4 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    80005f00:	00d5151b          	slliw	a0,a0,0xd
    80005f04:	0c2017b7          	lui	a5,0xc201
    80005f08:	97aa                	add	a5,a5,a0
    80005f0a:	c3c4                	sw	s1,4(a5)
}
    80005f0c:	60e2                	ld	ra,24(sp)
    80005f0e:	6442                	ld	s0,16(sp)
    80005f10:	64a2                	ld	s1,8(sp)
    80005f12:	6105                	addi	sp,sp,32
    80005f14:	8082                	ret

0000000080005f16 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005f16:	1141                	addi	sp,sp,-16
    80005f18:	e406                	sd	ra,8(sp)
    80005f1a:	e022                	sd	s0,0(sp)
    80005f1c:	0800                	addi	s0,sp,16
  if(i >= NUM)
    80005f1e:	479d                	li	a5,7
    80005f20:	04a7cc63          	blt	a5,a0,80005f78 <free_desc+0x62>
    panic("virtio_disk_intr 1");
  if(disk.free[i])
    80005f24:	0023d797          	auipc	a5,0x23d
    80005f28:	0dc78793          	addi	a5,a5,220 # 80243000 <disk>
    80005f2c:	00a78733          	add	a4,a5,a0
    80005f30:	6789                	lui	a5,0x2
    80005f32:	97ba                	add	a5,a5,a4
    80005f34:	0187c783          	lbu	a5,24(a5) # 2018 <_entry-0x7fffdfe8>
    80005f38:	eba1                	bnez	a5,80005f88 <free_desc+0x72>
    panic("virtio_disk_intr 2");
  disk.desc[i].addr = 0;
    80005f3a:	00451713          	slli	a4,a0,0x4
    80005f3e:	0023f797          	auipc	a5,0x23f
    80005f42:	0c27b783          	ld	a5,194(a5) # 80245000 <disk+0x2000>
    80005f46:	97ba                	add	a5,a5,a4
    80005f48:	0007b023          	sd	zero,0(a5)
  disk.free[i] = 1;
    80005f4c:	0023d797          	auipc	a5,0x23d
    80005f50:	0b478793          	addi	a5,a5,180 # 80243000 <disk>
    80005f54:	97aa                	add	a5,a5,a0
    80005f56:	6509                	lui	a0,0x2
    80005f58:	953e                	add	a0,a0,a5
    80005f5a:	4785                	li	a5,1
    80005f5c:	00f50c23          	sb	a5,24(a0) # 2018 <_entry-0x7fffdfe8>
  wakeup(&disk.free[0]);
    80005f60:	0023f517          	auipc	a0,0x23f
    80005f64:	0b850513          	addi	a0,a0,184 # 80245018 <disk+0x2018>
    80005f68:	ffffc097          	auipc	ra,0xffffc
    80005f6c:	64e080e7          	jalr	1614(ra) # 800025b6 <wakeup>
}
    80005f70:	60a2                	ld	ra,8(sp)
    80005f72:	6402                	ld	s0,0(sp)
    80005f74:	0141                	addi	sp,sp,16
    80005f76:	8082                	ret
    panic("virtio_disk_intr 1");
    80005f78:	00003517          	auipc	a0,0x3
    80005f7c:	81850513          	addi	a0,a0,-2024 # 80008790 <syscalls+0x330>
    80005f80:	ffffa097          	auipc	ra,0xffffa
    80005f84:	5c8080e7          	jalr	1480(ra) # 80000548 <panic>
    panic("virtio_disk_intr 2");
    80005f88:	00003517          	auipc	a0,0x3
    80005f8c:	82050513          	addi	a0,a0,-2016 # 800087a8 <syscalls+0x348>
    80005f90:	ffffa097          	auipc	ra,0xffffa
    80005f94:	5b8080e7          	jalr	1464(ra) # 80000548 <panic>

0000000080005f98 <virtio_disk_init>:
{
    80005f98:	1101                	addi	sp,sp,-32
    80005f9a:	ec06                	sd	ra,24(sp)
    80005f9c:	e822                	sd	s0,16(sp)
    80005f9e:	e426                	sd	s1,8(sp)
    80005fa0:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005fa2:	00003597          	auipc	a1,0x3
    80005fa6:	81e58593          	addi	a1,a1,-2018 # 800087c0 <syscalls+0x360>
    80005faa:	0023f517          	auipc	a0,0x23f
    80005fae:	0fe50513          	addi	a0,a0,254 # 802450a8 <disk+0x20a8>
    80005fb2:	ffffb097          	auipc	ra,0xffffb
    80005fb6:	d2e080e7          	jalr	-722(ra) # 80000ce0 <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005fba:	100017b7          	lui	a5,0x10001
    80005fbe:	4398                	lw	a4,0(a5)
    80005fc0:	2701                	sext.w	a4,a4
    80005fc2:	747277b7          	lui	a5,0x74727
    80005fc6:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005fca:	0ef71163          	bne	a4,a5,800060ac <virtio_disk_init+0x114>
     *R(VIRTIO_MMIO_VERSION) != 1 ||
    80005fce:	100017b7          	lui	a5,0x10001
    80005fd2:	43dc                	lw	a5,4(a5)
    80005fd4:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005fd6:	4705                	li	a4,1
    80005fd8:	0ce79a63          	bne	a5,a4,800060ac <virtio_disk_init+0x114>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005fdc:	100017b7          	lui	a5,0x10001
    80005fe0:	479c                	lw	a5,8(a5)
    80005fe2:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 1 ||
    80005fe4:	4709                	li	a4,2
    80005fe6:	0ce79363          	bne	a5,a4,800060ac <virtio_disk_init+0x114>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    80005fea:	100017b7          	lui	a5,0x10001
    80005fee:	47d8                	lw	a4,12(a5)
    80005ff0:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005ff2:	554d47b7          	lui	a5,0x554d4
    80005ff6:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005ffa:	0af71963          	bne	a4,a5,800060ac <virtio_disk_init+0x114>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005ffe:	100017b7          	lui	a5,0x10001
    80006002:	4705                	li	a4,1
    80006004:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80006006:	470d                	li	a4,3
    80006008:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    8000600a:	4b94                	lw	a3,16(a5)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    8000600c:	c7ffe737          	lui	a4,0xc7ffe
    80006010:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47db875f>
    80006014:	8f75                	and	a4,a4,a3
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80006016:	2701                	sext.w	a4,a4
    80006018:	d398                	sw	a4,32(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000601a:	472d                	li	a4,11
    8000601c:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000601e:	473d                	li	a4,15
    80006020:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_GUEST_PAGE_SIZE) = PGSIZE;
    80006022:	6705                	lui	a4,0x1
    80006024:	d798                	sw	a4,40(a5)
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80006026:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    8000602a:	5bdc                	lw	a5,52(a5)
    8000602c:	2781                	sext.w	a5,a5
  if(max == 0)
    8000602e:	c7d9                	beqz	a5,800060bc <virtio_disk_init+0x124>
  if(max < NUM)
    80006030:	471d                	li	a4,7
    80006032:	08f77d63          	bgeu	a4,a5,800060cc <virtio_disk_init+0x134>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80006036:	100014b7          	lui	s1,0x10001
    8000603a:	47a1                	li	a5,8
    8000603c:	dc9c                	sw	a5,56(s1)
  memset(disk.pages, 0, sizeof(disk.pages));
    8000603e:	6609                	lui	a2,0x2
    80006040:	4581                	li	a1,0
    80006042:	0023d517          	auipc	a0,0x23d
    80006046:	fbe50513          	addi	a0,a0,-66 # 80243000 <disk>
    8000604a:	ffffb097          	auipc	ra,0xffffb
    8000604e:	e22080e7          	jalr	-478(ra) # 80000e6c <memset>
  *R(VIRTIO_MMIO_QUEUE_PFN) = ((uint64)disk.pages) >> PGSHIFT;
    80006052:	0023d717          	auipc	a4,0x23d
    80006056:	fae70713          	addi	a4,a4,-82 # 80243000 <disk>
    8000605a:	00c75793          	srli	a5,a4,0xc
    8000605e:	2781                	sext.w	a5,a5
    80006060:	c0bc                	sw	a5,64(s1)
  disk.desc = (struct VRingDesc *) disk.pages;
    80006062:	0023f797          	auipc	a5,0x23f
    80006066:	f9e78793          	addi	a5,a5,-98 # 80245000 <disk+0x2000>
    8000606a:	e398                	sd	a4,0(a5)
  disk.avail = (uint16*)(((char*)disk.desc) + NUM*sizeof(struct VRingDesc));
    8000606c:	0023d717          	auipc	a4,0x23d
    80006070:	01470713          	addi	a4,a4,20 # 80243080 <disk+0x80>
    80006074:	e798                	sd	a4,8(a5)
  disk.used = (struct UsedArea *) (disk.pages + PGSIZE);
    80006076:	0023e717          	auipc	a4,0x23e
    8000607a:	f8a70713          	addi	a4,a4,-118 # 80244000 <disk+0x1000>
    8000607e:	eb98                	sd	a4,16(a5)
    disk.free[i] = 1;
    80006080:	4705                	li	a4,1
    80006082:	00e78c23          	sb	a4,24(a5)
    80006086:	00e78ca3          	sb	a4,25(a5)
    8000608a:	00e78d23          	sb	a4,26(a5)
    8000608e:	00e78da3          	sb	a4,27(a5)
    80006092:	00e78e23          	sb	a4,28(a5)
    80006096:	00e78ea3          	sb	a4,29(a5)
    8000609a:	00e78f23          	sb	a4,30(a5)
    8000609e:	00e78fa3          	sb	a4,31(a5)
}
    800060a2:	60e2                	ld	ra,24(sp)
    800060a4:	6442                	ld	s0,16(sp)
    800060a6:	64a2                	ld	s1,8(sp)
    800060a8:	6105                	addi	sp,sp,32
    800060aa:	8082                	ret
    panic("could not find virtio disk");
    800060ac:	00002517          	auipc	a0,0x2
    800060b0:	72450513          	addi	a0,a0,1828 # 800087d0 <syscalls+0x370>
    800060b4:	ffffa097          	auipc	ra,0xffffa
    800060b8:	494080e7          	jalr	1172(ra) # 80000548 <panic>
    panic("virtio disk has no queue 0");
    800060bc:	00002517          	auipc	a0,0x2
    800060c0:	73450513          	addi	a0,a0,1844 # 800087f0 <syscalls+0x390>
    800060c4:	ffffa097          	auipc	ra,0xffffa
    800060c8:	484080e7          	jalr	1156(ra) # 80000548 <panic>
    panic("virtio disk max queue too short");
    800060cc:	00002517          	auipc	a0,0x2
    800060d0:	74450513          	addi	a0,a0,1860 # 80008810 <syscalls+0x3b0>
    800060d4:	ffffa097          	auipc	ra,0xffffa
    800060d8:	474080e7          	jalr	1140(ra) # 80000548 <panic>

00000000800060dc <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    800060dc:	7119                	addi	sp,sp,-128
    800060de:	fc86                	sd	ra,120(sp)
    800060e0:	f8a2                	sd	s0,112(sp)
    800060e2:	f4a6                	sd	s1,104(sp)
    800060e4:	f0ca                	sd	s2,96(sp)
    800060e6:	ecce                	sd	s3,88(sp)
    800060e8:	e8d2                	sd	s4,80(sp)
    800060ea:	e4d6                	sd	s5,72(sp)
    800060ec:	e0da                	sd	s6,64(sp)
    800060ee:	fc5e                	sd	s7,56(sp)
    800060f0:	f862                	sd	s8,48(sp)
    800060f2:	f466                	sd	s9,40(sp)
    800060f4:	f06a                	sd	s10,32(sp)
    800060f6:	0100                	addi	s0,sp,128
    800060f8:	892a                	mv	s2,a0
    800060fa:	8d2e                	mv	s10,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800060fc:	00c52c83          	lw	s9,12(a0)
    80006100:	001c9c9b          	slliw	s9,s9,0x1
    80006104:	1c82                	slli	s9,s9,0x20
    80006106:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    8000610a:	0023f517          	auipc	a0,0x23f
    8000610e:	f9e50513          	addi	a0,a0,-98 # 802450a8 <disk+0x20a8>
    80006112:	ffffb097          	auipc	ra,0xffffb
    80006116:	c5e080e7          	jalr	-930(ra) # 80000d70 <acquire>
  for(int i = 0; i < 3; i++){
    8000611a:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    8000611c:	4c21                	li	s8,8
      disk.free[i] = 0;
    8000611e:	0023db97          	auipc	s7,0x23d
    80006122:	ee2b8b93          	addi	s7,s7,-286 # 80243000 <disk>
    80006126:	6b09                	lui	s6,0x2
  for(int i = 0; i < 3; i++){
    80006128:	4a8d                	li	s5,3
  for(int i = 0; i < NUM; i++){
    8000612a:	8a4e                	mv	s4,s3
    8000612c:	a051                	j	800061b0 <virtio_disk_rw+0xd4>
      disk.free[i] = 0;
    8000612e:	00fb86b3          	add	a3,s7,a5
    80006132:	96da                	add	a3,a3,s6
    80006134:	00068c23          	sb	zero,24(a3)
    idx[i] = alloc_desc();
    80006138:	c21c                	sw	a5,0(a2)
    if(idx[i] < 0){
    8000613a:	0207c563          	bltz	a5,80006164 <virtio_disk_rw+0x88>
  for(int i = 0; i < 3; i++){
    8000613e:	2485                	addiw	s1,s1,1
    80006140:	0711                	addi	a4,a4,4
    80006142:	23548d63          	beq	s1,s5,8000637c <virtio_disk_rw+0x2a0>
    idx[i] = alloc_desc();
    80006146:	863a                	mv	a2,a4
  for(int i = 0; i < NUM; i++){
    80006148:	0023f697          	auipc	a3,0x23f
    8000614c:	ed068693          	addi	a3,a3,-304 # 80245018 <disk+0x2018>
    80006150:	87d2                	mv	a5,s4
    if(disk.free[i]){
    80006152:	0006c583          	lbu	a1,0(a3)
    80006156:	fde1                	bnez	a1,8000612e <virtio_disk_rw+0x52>
  for(int i = 0; i < NUM; i++){
    80006158:	2785                	addiw	a5,a5,1
    8000615a:	0685                	addi	a3,a3,1
    8000615c:	ff879be3          	bne	a5,s8,80006152 <virtio_disk_rw+0x76>
    idx[i] = alloc_desc();
    80006160:	57fd                	li	a5,-1
    80006162:	c21c                	sw	a5,0(a2)
      for(int j = 0; j < i; j++)
    80006164:	02905a63          	blez	s1,80006198 <virtio_disk_rw+0xbc>
        free_desc(idx[j]);
    80006168:	f9042503          	lw	a0,-112(s0)
    8000616c:	00000097          	auipc	ra,0x0
    80006170:	daa080e7          	jalr	-598(ra) # 80005f16 <free_desc>
      for(int j = 0; j < i; j++)
    80006174:	4785                	li	a5,1
    80006176:	0297d163          	bge	a5,s1,80006198 <virtio_disk_rw+0xbc>
        free_desc(idx[j]);
    8000617a:	f9442503          	lw	a0,-108(s0)
    8000617e:	00000097          	auipc	ra,0x0
    80006182:	d98080e7          	jalr	-616(ra) # 80005f16 <free_desc>
      for(int j = 0; j < i; j++)
    80006186:	4789                	li	a5,2
    80006188:	0097d863          	bge	a5,s1,80006198 <virtio_disk_rw+0xbc>
        free_desc(idx[j]);
    8000618c:	f9842503          	lw	a0,-104(s0)
    80006190:	00000097          	auipc	ra,0x0
    80006194:	d86080e7          	jalr	-634(ra) # 80005f16 <free_desc>
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80006198:	0023f597          	auipc	a1,0x23f
    8000619c:	f1058593          	addi	a1,a1,-240 # 802450a8 <disk+0x20a8>
    800061a0:	0023f517          	auipc	a0,0x23f
    800061a4:	e7850513          	addi	a0,a0,-392 # 80245018 <disk+0x2018>
    800061a8:	ffffc097          	auipc	ra,0xffffc
    800061ac:	288080e7          	jalr	648(ra) # 80002430 <sleep>
  for(int i = 0; i < 3; i++){
    800061b0:	f9040713          	addi	a4,s0,-112
    800061b4:	84ce                	mv	s1,s3
    800061b6:	bf41                	j	80006146 <virtio_disk_rw+0x6a>
    uint32 reserved;
    uint64 sector;
  } buf0;

  if(write)
    buf0.type = VIRTIO_BLK_T_OUT; // write the disk
    800061b8:	4785                	li	a5,1
    800061ba:	f8f42023          	sw	a5,-128(s0)
  else
    buf0.type = VIRTIO_BLK_T_IN; // read the disk
  buf0.reserved = 0;
    800061be:	f8042223          	sw	zero,-124(s0)
  buf0.sector = sector;
    800061c2:	f9943423          	sd	s9,-120(s0)

  // buf0 is on a kernel stack, which is not direct mapped,
  // thus the call to kvmpa().
  disk.desc[idx[0]].addr = (uint64) kvmpa((uint64) &buf0);
    800061c6:	f9042983          	lw	s3,-112(s0)
    800061ca:	00499493          	slli	s1,s3,0x4
    800061ce:	0023fa17          	auipc	s4,0x23f
    800061d2:	e32a0a13          	addi	s4,s4,-462 # 80245000 <disk+0x2000>
    800061d6:	000a3a83          	ld	s5,0(s4)
    800061da:	9aa6                	add	s5,s5,s1
    800061dc:	f8040513          	addi	a0,s0,-128
    800061e0:	ffffb097          	auipc	ra,0xffffb
    800061e4:	060080e7          	jalr	96(ra) # 80001240 <kvmpa>
    800061e8:	00aab023          	sd	a0,0(s5)
  disk.desc[idx[0]].len = sizeof(buf0);
    800061ec:	000a3783          	ld	a5,0(s4)
    800061f0:	97a6                	add	a5,a5,s1
    800061f2:	4741                	li	a4,16
    800061f4:	c798                	sw	a4,8(a5)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800061f6:	000a3783          	ld	a5,0(s4)
    800061fa:	97a6                	add	a5,a5,s1
    800061fc:	4705                	li	a4,1
    800061fe:	00e79623          	sh	a4,12(a5)
  disk.desc[idx[0]].next = idx[1];
    80006202:	f9442703          	lw	a4,-108(s0)
    80006206:	000a3783          	ld	a5,0(s4)
    8000620a:	97a6                	add	a5,a5,s1
    8000620c:	00e79723          	sh	a4,14(a5)

  disk.desc[idx[1]].addr = (uint64) b->data;
    80006210:	0712                	slli	a4,a4,0x4
    80006212:	000a3783          	ld	a5,0(s4)
    80006216:	97ba                	add	a5,a5,a4
    80006218:	05890693          	addi	a3,s2,88
    8000621c:	e394                	sd	a3,0(a5)
  disk.desc[idx[1]].len = BSIZE;
    8000621e:	000a3783          	ld	a5,0(s4)
    80006222:	97ba                	add	a5,a5,a4
    80006224:	40000693          	li	a3,1024
    80006228:	c794                	sw	a3,8(a5)
  if(write)
    8000622a:	100d0a63          	beqz	s10,8000633e <virtio_disk_rw+0x262>
    disk.desc[idx[1]].flags = 0; // device reads b->data
    8000622e:	0023f797          	auipc	a5,0x23f
    80006232:	dd27b783          	ld	a5,-558(a5) # 80245000 <disk+0x2000>
    80006236:	97ba                	add	a5,a5,a4
    80006238:	00079623          	sh	zero,12(a5)
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    8000623c:	0023d517          	auipc	a0,0x23d
    80006240:	dc450513          	addi	a0,a0,-572 # 80243000 <disk>
    80006244:	0023f797          	auipc	a5,0x23f
    80006248:	dbc78793          	addi	a5,a5,-580 # 80245000 <disk+0x2000>
    8000624c:	6394                	ld	a3,0(a5)
    8000624e:	96ba                	add	a3,a3,a4
    80006250:	00c6d603          	lhu	a2,12(a3)
    80006254:	00166613          	ori	a2,a2,1
    80006258:	00c69623          	sh	a2,12(a3)
  disk.desc[idx[1]].next = idx[2];
    8000625c:	f9842683          	lw	a3,-104(s0)
    80006260:	6390                	ld	a2,0(a5)
    80006262:	9732                	add	a4,a4,a2
    80006264:	00d71723          	sh	a3,14(a4)

  disk.info[idx[0]].status = 0;
    80006268:	20098613          	addi	a2,s3,512
    8000626c:	0612                	slli	a2,a2,0x4
    8000626e:	962a                	add	a2,a2,a0
    80006270:	02060823          	sb	zero,48(a2) # 2030 <_entry-0x7fffdfd0>
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80006274:	00469713          	slli	a4,a3,0x4
    80006278:	6394                	ld	a3,0(a5)
    8000627a:	96ba                	add	a3,a3,a4
    8000627c:	6589                	lui	a1,0x2
    8000627e:	03058593          	addi	a1,a1,48 # 2030 <_entry-0x7fffdfd0>
    80006282:	94ae                	add	s1,s1,a1
    80006284:	94aa                	add	s1,s1,a0
    80006286:	e284                	sd	s1,0(a3)
  disk.desc[idx[2]].len = 1;
    80006288:	6394                	ld	a3,0(a5)
    8000628a:	96ba                	add	a3,a3,a4
    8000628c:	4585                	li	a1,1
    8000628e:	c68c                	sw	a1,8(a3)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80006290:	6394                	ld	a3,0(a5)
    80006292:	96ba                	add	a3,a3,a4
    80006294:	4509                	li	a0,2
    80006296:	00a69623          	sh	a0,12(a3)
  disk.desc[idx[2]].next = 0;
    8000629a:	6394                	ld	a3,0(a5)
    8000629c:	9736                	add	a4,a4,a3
    8000629e:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    800062a2:	00b92223          	sw	a1,4(s2)
  disk.info[idx[0]].b = b;
    800062a6:	03263423          	sd	s2,40(a2)

  // avail[0] is flags
  // avail[1] tells the device how far to look in avail[2...].
  // avail[2...] are desc[] indices the device should process.
  // we only tell device the first index in our chain of descriptors.
  disk.avail[2 + (disk.avail[1] % NUM)] = idx[0];
    800062aa:	6794                	ld	a3,8(a5)
    800062ac:	0026d703          	lhu	a4,2(a3)
    800062b0:	8b1d                	andi	a4,a4,7
    800062b2:	2709                	addiw	a4,a4,2
    800062b4:	0706                	slli	a4,a4,0x1
    800062b6:	9736                	add	a4,a4,a3
    800062b8:	01371023          	sh	s3,0(a4)
  __sync_synchronize();
    800062bc:	0ff0000f          	fence
  disk.avail[1] = disk.avail[1] + 1;
    800062c0:	6798                	ld	a4,8(a5)
    800062c2:	00275783          	lhu	a5,2(a4)
    800062c6:	2785                	addiw	a5,a5,1
    800062c8:	00f71123          	sh	a5,2(a4)

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    800062cc:	100017b7          	lui	a5,0x10001
    800062d0:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    800062d4:	00492703          	lw	a4,4(s2)
    800062d8:	4785                	li	a5,1
    800062da:	02f71163          	bne	a4,a5,800062fc <virtio_disk_rw+0x220>
    sleep(b, &disk.vdisk_lock);
    800062de:	0023f997          	auipc	s3,0x23f
    800062e2:	dca98993          	addi	s3,s3,-566 # 802450a8 <disk+0x20a8>
  while(b->disk == 1) {
    800062e6:	4485                	li	s1,1
    sleep(b, &disk.vdisk_lock);
    800062e8:	85ce                	mv	a1,s3
    800062ea:	854a                	mv	a0,s2
    800062ec:	ffffc097          	auipc	ra,0xffffc
    800062f0:	144080e7          	jalr	324(ra) # 80002430 <sleep>
  while(b->disk == 1) {
    800062f4:	00492783          	lw	a5,4(s2)
    800062f8:	fe9788e3          	beq	a5,s1,800062e8 <virtio_disk_rw+0x20c>
  }

  disk.info[idx[0]].b = 0;
    800062fc:	f9042483          	lw	s1,-112(s0)
    80006300:	20048793          	addi	a5,s1,512 # 10001200 <_entry-0x6fffee00>
    80006304:	00479713          	slli	a4,a5,0x4
    80006308:	0023d797          	auipc	a5,0x23d
    8000630c:	cf878793          	addi	a5,a5,-776 # 80243000 <disk>
    80006310:	97ba                	add	a5,a5,a4
    80006312:	0207b423          	sd	zero,40(a5)
    if(disk.desc[i].flags & VRING_DESC_F_NEXT)
    80006316:	0023f917          	auipc	s2,0x23f
    8000631a:	cea90913          	addi	s2,s2,-790 # 80245000 <disk+0x2000>
    free_desc(i);
    8000631e:	8526                	mv	a0,s1
    80006320:	00000097          	auipc	ra,0x0
    80006324:	bf6080e7          	jalr	-1034(ra) # 80005f16 <free_desc>
    if(disk.desc[i].flags & VRING_DESC_F_NEXT)
    80006328:	0492                	slli	s1,s1,0x4
    8000632a:	00093783          	ld	a5,0(s2)
    8000632e:	94be                	add	s1,s1,a5
    80006330:	00c4d783          	lhu	a5,12(s1)
    80006334:	8b85                	andi	a5,a5,1
    80006336:	cf89                	beqz	a5,80006350 <virtio_disk_rw+0x274>
      i = disk.desc[i].next;
    80006338:	00e4d483          	lhu	s1,14(s1)
    free_desc(i);
    8000633c:	b7cd                	j	8000631e <virtio_disk_rw+0x242>
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
    8000633e:	0023f797          	auipc	a5,0x23f
    80006342:	cc27b783          	ld	a5,-830(a5) # 80245000 <disk+0x2000>
    80006346:	97ba                	add	a5,a5,a4
    80006348:	4689                	li	a3,2
    8000634a:	00d79623          	sh	a3,12(a5)
    8000634e:	b5fd                	j	8000623c <virtio_disk_rw+0x160>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80006350:	0023f517          	auipc	a0,0x23f
    80006354:	d5850513          	addi	a0,a0,-680 # 802450a8 <disk+0x20a8>
    80006358:	ffffb097          	auipc	ra,0xffffb
    8000635c:	acc080e7          	jalr	-1332(ra) # 80000e24 <release>
}
    80006360:	70e6                	ld	ra,120(sp)
    80006362:	7446                	ld	s0,112(sp)
    80006364:	74a6                	ld	s1,104(sp)
    80006366:	7906                	ld	s2,96(sp)
    80006368:	69e6                	ld	s3,88(sp)
    8000636a:	6a46                	ld	s4,80(sp)
    8000636c:	6aa6                	ld	s5,72(sp)
    8000636e:	6b06                	ld	s6,64(sp)
    80006370:	7be2                	ld	s7,56(sp)
    80006372:	7c42                	ld	s8,48(sp)
    80006374:	7ca2                	ld	s9,40(sp)
    80006376:	7d02                	ld	s10,32(sp)
    80006378:	6109                	addi	sp,sp,128
    8000637a:	8082                	ret
  if(write)
    8000637c:	e20d1ee3          	bnez	s10,800061b8 <virtio_disk_rw+0xdc>
    buf0.type = VIRTIO_BLK_T_IN; // read the disk
    80006380:	f8042023          	sw	zero,-128(s0)
    80006384:	bd2d                	j	800061be <virtio_disk_rw+0xe2>

0000000080006386 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80006386:	1101                	addi	sp,sp,-32
    80006388:	ec06                	sd	ra,24(sp)
    8000638a:	e822                	sd	s0,16(sp)
    8000638c:	e426                	sd	s1,8(sp)
    8000638e:	e04a                	sd	s2,0(sp)
    80006390:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80006392:	0023f517          	auipc	a0,0x23f
    80006396:	d1650513          	addi	a0,a0,-746 # 802450a8 <disk+0x20a8>
    8000639a:	ffffb097          	auipc	ra,0xffffb
    8000639e:	9d6080e7          	jalr	-1578(ra) # 80000d70 <acquire>

  while((disk.used_idx % NUM) != (disk.used->id % NUM)){
    800063a2:	0023f717          	auipc	a4,0x23f
    800063a6:	c5e70713          	addi	a4,a4,-930 # 80245000 <disk+0x2000>
    800063aa:	02075783          	lhu	a5,32(a4)
    800063ae:	6b18                	ld	a4,16(a4)
    800063b0:	00275683          	lhu	a3,2(a4)
    800063b4:	8ebd                	xor	a3,a3,a5
    800063b6:	8a9d                	andi	a3,a3,7
    800063b8:	cab9                	beqz	a3,8000640e <virtio_disk_intr+0x88>
    int id = disk.used->elems[disk.used_idx].id;

    if(disk.info[id].status != 0)
    800063ba:	0023d917          	auipc	s2,0x23d
    800063be:	c4690913          	addi	s2,s2,-954 # 80243000 <disk>
      panic("virtio_disk_intr status");
    
    disk.info[id].b->disk = 0;   // disk is done with buf
    wakeup(disk.info[id].b);

    disk.used_idx = (disk.used_idx + 1) % NUM;
    800063c2:	0023f497          	auipc	s1,0x23f
    800063c6:	c3e48493          	addi	s1,s1,-962 # 80245000 <disk+0x2000>
    int id = disk.used->elems[disk.used_idx].id;
    800063ca:	078e                	slli	a5,a5,0x3
    800063cc:	97ba                	add	a5,a5,a4
    800063ce:	43dc                	lw	a5,4(a5)
    if(disk.info[id].status != 0)
    800063d0:	20078713          	addi	a4,a5,512
    800063d4:	0712                	slli	a4,a4,0x4
    800063d6:	974a                	add	a4,a4,s2
    800063d8:	03074703          	lbu	a4,48(a4)
    800063dc:	ef21                	bnez	a4,80006434 <virtio_disk_intr+0xae>
    disk.info[id].b->disk = 0;   // disk is done with buf
    800063de:	20078793          	addi	a5,a5,512
    800063e2:	0792                	slli	a5,a5,0x4
    800063e4:	97ca                	add	a5,a5,s2
    800063e6:	7798                	ld	a4,40(a5)
    800063e8:	00072223          	sw	zero,4(a4)
    wakeup(disk.info[id].b);
    800063ec:	7788                	ld	a0,40(a5)
    800063ee:	ffffc097          	auipc	ra,0xffffc
    800063f2:	1c8080e7          	jalr	456(ra) # 800025b6 <wakeup>
    disk.used_idx = (disk.used_idx + 1) % NUM;
    800063f6:	0204d783          	lhu	a5,32(s1)
    800063fa:	2785                	addiw	a5,a5,1
    800063fc:	8b9d                	andi	a5,a5,7
    800063fe:	02f49023          	sh	a5,32(s1)
  while((disk.used_idx % NUM) != (disk.used->id % NUM)){
    80006402:	6898                	ld	a4,16(s1)
    80006404:	00275683          	lhu	a3,2(a4)
    80006408:	8a9d                	andi	a3,a3,7
    8000640a:	fcf690e3          	bne	a3,a5,800063ca <virtio_disk_intr+0x44>
  }
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    8000640e:	10001737          	lui	a4,0x10001
    80006412:	533c                	lw	a5,96(a4)
    80006414:	8b8d                	andi	a5,a5,3
    80006416:	d37c                	sw	a5,100(a4)

  release(&disk.vdisk_lock);
    80006418:	0023f517          	auipc	a0,0x23f
    8000641c:	c9050513          	addi	a0,a0,-880 # 802450a8 <disk+0x20a8>
    80006420:	ffffb097          	auipc	ra,0xffffb
    80006424:	a04080e7          	jalr	-1532(ra) # 80000e24 <release>
}
    80006428:	60e2                	ld	ra,24(sp)
    8000642a:	6442                	ld	s0,16(sp)
    8000642c:	64a2                	ld	s1,8(sp)
    8000642e:	6902                	ld	s2,0(sp)
    80006430:	6105                	addi	sp,sp,32
    80006432:	8082                	ret
      panic("virtio_disk_intr status");
    80006434:	00002517          	auipc	a0,0x2
    80006438:	3fc50513          	addi	a0,a0,1020 # 80008830 <syscalls+0x3d0>
    8000643c:	ffffa097          	auipc	ra,0xffffa
    80006440:	10c080e7          	jalr	268(ra) # 80000548 <panic>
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

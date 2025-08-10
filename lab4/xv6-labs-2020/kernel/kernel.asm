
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
    80000060:	ce478793          	addi	a5,a5,-796 # 80005d40 <timervec>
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
    80000094:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffd77ff>
    80000098:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    8000009a:	6705                	lui	a4,0x1
    8000009c:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    800000a0:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    800000a2:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    800000a6:	00001797          	auipc	a5,0x1
    800000aa:	e9678793          	addi	a5,a5,-362 # 80000f3c <main>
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
    80000110:	b82080e7          	jalr	-1150(ra) # 80000c8e <acquire>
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
    8000012a:	454080e7          	jalr	1108(ra) # 8000257a <either_copyin>
    8000012e:	01550c63          	beq	a0,s5,80000146 <consolewrite+0x5a>
      break;
    uartputc(c);
    80000132:	fbf44503          	lbu	a0,-65(s0)
    80000136:	00001097          	auipc	ra,0x1
    8000013a:	828080e7          	jalr	-2008(ra) # 8000095e <uartputc>
  for(i = 0; i < n; i++){
    8000013e:	2905                	addiw	s2,s2,1
    80000140:	0485                	addi	s1,s1,1
    80000142:	fd299de3          	bne	s3,s2,8000011c <consolewrite+0x30>
  }
  release(&cons.lock);
    80000146:	00011517          	auipc	a0,0x11
    8000014a:	6ea50513          	addi	a0,a0,1770 # 80011830 <cons>
    8000014e:	00001097          	auipc	ra,0x1
    80000152:	bf4080e7          	jalr	-1036(ra) # 80000d42 <release>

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
    800001a2:	af0080e7          	jalr	-1296(ra) # 80000c8e <acquire>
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
    800001d2:	88e080e7          	jalr	-1906(ra) # 80001a5c <myproc>
    800001d6:	591c                	lw	a5,48(a0)
    800001d8:	e7b5                	bnez	a5,80000244 <consoleread+0xd6>
      sleep(&cons.r, &cons.lock);
    800001da:	85ce                	mv	a1,s3
    800001dc:	854a                	mv	a0,s2
    800001de:	00002097          	auipc	ra,0x2
    800001e2:	0e4080e7          	jalr	228(ra) # 800022c2 <sleep>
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
    8000021e:	30a080e7          	jalr	778(ra) # 80002524 <either_copyout>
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
    8000023a:	b0c080e7          	jalr	-1268(ra) # 80000d42 <release>

  return target - n;
    8000023e:	414b853b          	subw	a0,s7,s4
    80000242:	a811                	j	80000256 <consoleread+0xe8>
        release(&cons.lock);
    80000244:	00011517          	auipc	a0,0x11
    80000248:	5ec50513          	addi	a0,a0,1516 # 80011830 <cons>
    8000024c:	00001097          	auipc	ra,0x1
    80000250:	af6080e7          	jalr	-1290(ra) # 80000d42 <release>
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
    8000029a:	5e2080e7          	jalr	1506(ra) # 80000878 <uartputc_sync>
}
    8000029e:	60a2                	ld	ra,8(sp)
    800002a0:	6402                	ld	s0,0(sp)
    800002a2:	0141                	addi	sp,sp,16
    800002a4:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    800002a6:	4521                	li	a0,8
    800002a8:	00000097          	auipc	ra,0x0
    800002ac:	5d0080e7          	jalr	1488(ra) # 80000878 <uartputc_sync>
    800002b0:	02000513          	li	a0,32
    800002b4:	00000097          	auipc	ra,0x0
    800002b8:	5c4080e7          	jalr	1476(ra) # 80000878 <uartputc_sync>
    800002bc:	4521                	li	a0,8
    800002be:	00000097          	auipc	ra,0x0
    800002c2:	5ba080e7          	jalr	1466(ra) # 80000878 <uartputc_sync>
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
    800002e2:	9b0080e7          	jalr	-1616(ra) # 80000c8e <acquire>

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
    80000300:	2d4080e7          	jalr	724(ra) # 800025d0 <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    80000304:	00011517          	auipc	a0,0x11
    80000308:	52c50513          	addi	a0,a0,1324 # 80011830 <cons>
    8000030c:	00001097          	auipc	ra,0x1
    80000310:	a36080e7          	jalr	-1482(ra) # 80000d42 <release>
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
    80000454:	ff8080e7          	jalr	-8(ra) # 80002448 <wakeup>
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
    80000476:	78c080e7          	jalr	1932(ra) # 80000bfe <initlock>

  uartinit();
    8000047a:	00000097          	auipc	ra,0x0
    8000047e:	3ae080e7          	jalr	942(ra) # 80000828 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000482:	00022797          	auipc	a5,0x22
    80000486:	d2e78793          	addi	a5,a5,-722 # 800221b0 <devsw>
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
    800004c8:	b9460613          	addi	a2,a2,-1132 # 80008058 <digits>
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
    8000057a:	b6a50513          	addi	a0,a0,-1174 # 800080e0 <digits+0x88>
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
    800005f4:	a68b8b93          	addi	s7,s7,-1432 # 80008058 <digits>
    switch(c){
    800005f8:	07300c93          	li	s9,115
    800005fc:	06400c13          	li	s8,100
    80000600:	a82d                	j	8000063a <printf+0xa8>
    acquire(&pr.lock);
    80000602:	00011517          	auipc	a0,0x11
    80000606:	2d650513          	addi	a0,a0,726 # 800118d8 <pr>
    8000060a:	00000097          	auipc	ra,0x0
    8000060e:	684080e7          	jalr	1668(ra) # 80000c8e <acquire>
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
    80000772:	5d4080e7          	jalr	1492(ra) # 80000d42 <release>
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
    80000798:	46a080e7          	jalr	1130(ra) # 80000bfe <initlock>
  pr.locking = 1;
    8000079c:	4785                	li	a5,1
    8000079e:	cc9c                	sw	a5,24(s1)
}
    800007a0:	60e2                	ld	ra,24(sp)
    800007a2:	6442                	ld	s0,16(sp)
    800007a4:	64a2                	ld	s1,8(sp)
    800007a6:	6105                	addi	sp,sp,32
    800007a8:	8082                	ret

00000000800007aa <backtrace>:

void 
backtrace()
{
    800007aa:	7139                	addi	sp,sp,-64
    800007ac:	fc06                	sd	ra,56(sp)
    800007ae:	f822                	sd	s0,48(sp)
    800007b0:	f426                	sd	s1,40(sp)
    800007b2:	f04a                	sd	s2,32(sp)
    800007b4:	ec4e                	sd	s3,24(sp)
    800007b6:	e852                	sd	s4,16(sp)
    800007b8:	e456                	sd	s5,8(sp)
    800007ba:	0080                	addi	s0,sp,64
  printf("backtrace:\n");
    800007bc:	00008517          	auipc	a0,0x8
    800007c0:	88450513          	addi	a0,a0,-1916 # 80008040 <etext+0x40>
    800007c4:	00000097          	auipc	ra,0x0
    800007c8:	dce080e7          	jalr	-562(ra) # 80000592 <printf>
//r_fp()用来读取寄存器s0
static inline uint64
r_fp()
{
  uint64 x;
  asm volatile("mv %0, s0" : "=r" (x) );
    800007cc:	84a2                	mv	s1,s0

  //读取当前帧指针
  uint64 fp = r_fp();
  while(PGROUNDUP(fp) - PGROUNDDOWN(fp) == PGSIZE)
    800007ce:	6685                	lui	a3,0x1
    800007d0:	fff68793          	addi	a5,a3,-1 # fff <_entry-0x7ffff001>
    800007d4:	97a6                	add	a5,a5,s1
    800007d6:	777d                	lui	a4,0xfffff
    800007d8:	8ff9                	and	a5,a5,a4
    800007da:	8f65                	and	a4,a4,s1
    800007dc:	8f99                	sub	a5,a5,a4
    800007de:	02d79c63          	bne	a5,a3,80000816 <backtrace+0x6c>
  {
    //调用的函数的返回地址保存在固定偏移-8的位置
    uint64 ret_addr = *(uint64*)(fp - 8);
    printf("%p\n",ret_addr);
    800007e2:	00008a97          	auipc	s5,0x8
    800007e6:	86ea8a93          	addi	s5,s5,-1938 # 80008050 <etext+0x50>
  while(PGROUNDUP(fp) - PGROUNDDOWN(fp) == PGSIZE)
    800007ea:	6985                	lui	s3,0x1
    800007ec:	fff98a13          	addi	s4,s3,-1 # fff <_entry-0x7ffff001>
    800007f0:	797d                	lui	s2,0xfffff
    printf("%p\n",ret_addr);
    800007f2:	ff84b583          	ld	a1,-8(s1)
    800007f6:	8556                	mv	a0,s5
    800007f8:	00000097          	auipc	ra,0x0
    800007fc:	d9a080e7          	jalr	-614(ra) # 80000592 <printf>
    //前一个帧指针保存在固定偏移-16的位置
    fp = *(uint64*)(fp - 16);
    80000800:	ff04b483          	ld	s1,-16(s1)
  while(PGROUNDUP(fp) - PGROUNDDOWN(fp) == PGSIZE)
    80000804:	014487b3          	add	a5,s1,s4
    80000808:	0127f7b3          	and	a5,a5,s2
    8000080c:	0124f733          	and	a4,s1,s2
    80000810:	8f99                	sub	a5,a5,a4
    80000812:	ff3780e3          	beq	a5,s3,800007f2 <backtrace+0x48>
  }
}
    80000816:	70e2                	ld	ra,56(sp)
    80000818:	7442                	ld	s0,48(sp)
    8000081a:	74a2                	ld	s1,40(sp)
    8000081c:	7902                	ld	s2,32(sp)
    8000081e:	69e2                	ld	s3,24(sp)
    80000820:	6a42                	ld	s4,16(sp)
    80000822:	6aa2                	ld	s5,8(sp)
    80000824:	6121                	addi	sp,sp,64
    80000826:	8082                	ret

0000000080000828 <uartinit>:

void uartstart();

void
uartinit(void)
{
    80000828:	1141                	addi	sp,sp,-16
    8000082a:	e406                	sd	ra,8(sp)
    8000082c:	e022                	sd	s0,0(sp)
    8000082e:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    80000830:	100007b7          	lui	a5,0x10000
    80000834:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80000838:	f8000713          	li	a4,-128
    8000083c:	00e781a3          	sb	a4,3(a5)

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    80000840:	470d                	li	a4,3
    80000842:	00e78023          	sb	a4,0(a5)

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    80000846:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    8000084a:	00e781a3          	sb	a4,3(a5)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    8000084e:	469d                	li	a3,7
    80000850:	00d78123          	sb	a3,2(a5)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    80000854:	00e780a3          	sb	a4,1(a5)

  initlock(&uart_tx_lock, "uart");
    80000858:	00008597          	auipc	a1,0x8
    8000085c:	81858593          	addi	a1,a1,-2024 # 80008070 <digits+0x18>
    80000860:	00011517          	auipc	a0,0x11
    80000864:	09850513          	addi	a0,a0,152 # 800118f8 <uart_tx_lock>
    80000868:	00000097          	auipc	ra,0x0
    8000086c:	396080e7          	jalr	918(ra) # 80000bfe <initlock>
}
    80000870:	60a2                	ld	ra,8(sp)
    80000872:	6402                	ld	s0,0(sp)
    80000874:	0141                	addi	sp,sp,16
    80000876:	8082                	ret

0000000080000878 <uartputc_sync>:
// use interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80000878:	1101                	addi	sp,sp,-32
    8000087a:	ec06                	sd	ra,24(sp)
    8000087c:	e822                	sd	s0,16(sp)
    8000087e:	e426                	sd	s1,8(sp)
    80000880:	1000                	addi	s0,sp,32
    80000882:	84aa                	mv	s1,a0
  push_off();
    80000884:	00000097          	auipc	ra,0x0
    80000888:	3be080e7          	jalr	958(ra) # 80000c42 <push_off>

  if(panicked){
    8000088c:	00008797          	auipc	a5,0x8
    80000890:	7747a783          	lw	a5,1908(a5) # 80009000 <panicked>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    80000894:	10000737          	lui	a4,0x10000
  if(panicked){
    80000898:	c391                	beqz	a5,8000089c <uartputc_sync+0x24>
    for(;;)
    8000089a:	a001                	j	8000089a <uartputc_sync+0x22>
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000089c:	00574783          	lbu	a5,5(a4) # 10000005 <_entry-0x6ffffffb>
    800008a0:	0ff7f793          	andi	a5,a5,255
    800008a4:	0207f793          	andi	a5,a5,32
    800008a8:	dbf5                	beqz	a5,8000089c <uartputc_sync+0x24>
    ;
  WriteReg(THR, c);
    800008aa:	0ff4f793          	andi	a5,s1,255
    800008ae:	10000737          	lui	a4,0x10000
    800008b2:	00f70023          	sb	a5,0(a4) # 10000000 <_entry-0x70000000>

  pop_off();
    800008b6:	00000097          	auipc	ra,0x0
    800008ba:	42c080e7          	jalr	1068(ra) # 80000ce2 <pop_off>
}
    800008be:	60e2                	ld	ra,24(sp)
    800008c0:	6442                	ld	s0,16(sp)
    800008c2:	64a2                	ld	s1,8(sp)
    800008c4:	6105                	addi	sp,sp,32
    800008c6:	8082                	ret

00000000800008c8 <uartstart>:
// called from both the top- and bottom-half.
void
uartstart()
{
  while(1){
    if(uart_tx_w == uart_tx_r){
    800008c8:	00008797          	auipc	a5,0x8
    800008cc:	73c7a783          	lw	a5,1852(a5) # 80009004 <uart_tx_r>
    800008d0:	00008717          	auipc	a4,0x8
    800008d4:	73872703          	lw	a4,1848(a4) # 80009008 <uart_tx_w>
    800008d8:	08f70263          	beq	a4,a5,8000095c <uartstart+0x94>
{
    800008dc:	7139                	addi	sp,sp,-64
    800008de:	fc06                	sd	ra,56(sp)
    800008e0:	f822                	sd	s0,48(sp)
    800008e2:	f426                	sd	s1,40(sp)
    800008e4:	f04a                	sd	s2,32(sp)
    800008e6:	ec4e                	sd	s3,24(sp)
    800008e8:	e852                	sd	s4,16(sp)
    800008ea:	e456                	sd	s5,8(sp)
    800008ec:	0080                	addi	s0,sp,64
      // transmit buffer is empty.
      return;
    }
    
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    800008ee:	10000937          	lui	s2,0x10000
      // so we cannot give it another byte.
      // it will interrupt when it's ready for a new byte.
      return;
    }
    
    int c = uart_tx_buf[uart_tx_r];
    800008f2:	00011a17          	auipc	s4,0x11
    800008f6:	006a0a13          	addi	s4,s4,6 # 800118f8 <uart_tx_lock>
    uart_tx_r = (uart_tx_r + 1) % UART_TX_BUF_SIZE;
    800008fa:	00008497          	auipc	s1,0x8
    800008fe:	70a48493          	addi	s1,s1,1802 # 80009004 <uart_tx_r>
    if(uart_tx_w == uart_tx_r){
    80000902:	00008997          	auipc	s3,0x8
    80000906:	70698993          	addi	s3,s3,1798 # 80009008 <uart_tx_w>
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    8000090a:	00594703          	lbu	a4,5(s2) # 10000005 <_entry-0x6ffffffb>
    8000090e:	0ff77713          	andi	a4,a4,255
    80000912:	02077713          	andi	a4,a4,32
    80000916:	cb15                	beqz	a4,8000094a <uartstart+0x82>
    int c = uart_tx_buf[uart_tx_r];
    80000918:	00fa0733          	add	a4,s4,a5
    8000091c:	01874a83          	lbu	s5,24(a4)
    uart_tx_r = (uart_tx_r + 1) % UART_TX_BUF_SIZE;
    80000920:	2785                	addiw	a5,a5,1
    80000922:	41f7d71b          	sraiw	a4,a5,0x1f
    80000926:	01b7571b          	srliw	a4,a4,0x1b
    8000092a:	9fb9                	addw	a5,a5,a4
    8000092c:	8bfd                	andi	a5,a5,31
    8000092e:	9f99                	subw	a5,a5,a4
    80000930:	c09c                	sw	a5,0(s1)
    
    // maybe uartputc() is waiting for space in the buffer.
    wakeup(&uart_tx_r);
    80000932:	8526                	mv	a0,s1
    80000934:	00002097          	auipc	ra,0x2
    80000938:	b14080e7          	jalr	-1260(ra) # 80002448 <wakeup>
    
    WriteReg(THR, c);
    8000093c:	01590023          	sb	s5,0(s2)
    if(uart_tx_w == uart_tx_r){
    80000940:	409c                	lw	a5,0(s1)
    80000942:	0009a703          	lw	a4,0(s3)
    80000946:	fcf712e3          	bne	a4,a5,8000090a <uartstart+0x42>
  }
}
    8000094a:	70e2                	ld	ra,56(sp)
    8000094c:	7442                	ld	s0,48(sp)
    8000094e:	74a2                	ld	s1,40(sp)
    80000950:	7902                	ld	s2,32(sp)
    80000952:	69e2                	ld	s3,24(sp)
    80000954:	6a42                	ld	s4,16(sp)
    80000956:	6aa2                	ld	s5,8(sp)
    80000958:	6121                	addi	sp,sp,64
    8000095a:	8082                	ret
    8000095c:	8082                	ret

000000008000095e <uartputc>:
{
    8000095e:	7179                	addi	sp,sp,-48
    80000960:	f406                	sd	ra,40(sp)
    80000962:	f022                	sd	s0,32(sp)
    80000964:	ec26                	sd	s1,24(sp)
    80000966:	e84a                	sd	s2,16(sp)
    80000968:	e44e                	sd	s3,8(sp)
    8000096a:	e052                	sd	s4,0(sp)
    8000096c:	1800                	addi	s0,sp,48
    8000096e:	89aa                	mv	s3,a0
  acquire(&uart_tx_lock);
    80000970:	00011517          	auipc	a0,0x11
    80000974:	f8850513          	addi	a0,a0,-120 # 800118f8 <uart_tx_lock>
    80000978:	00000097          	auipc	ra,0x0
    8000097c:	316080e7          	jalr	790(ra) # 80000c8e <acquire>
  if(panicked){
    80000980:	00008797          	auipc	a5,0x8
    80000984:	6807a783          	lw	a5,1664(a5) # 80009000 <panicked>
    80000988:	c391                	beqz	a5,8000098c <uartputc+0x2e>
    for(;;)
    8000098a:	a001                	j	8000098a <uartputc+0x2c>
    if(((uart_tx_w + 1) % UART_TX_BUF_SIZE) == uart_tx_r){
    8000098c:	00008717          	auipc	a4,0x8
    80000990:	67c72703          	lw	a4,1660(a4) # 80009008 <uart_tx_w>
    80000994:	0017079b          	addiw	a5,a4,1
    80000998:	41f7d69b          	sraiw	a3,a5,0x1f
    8000099c:	01b6d69b          	srliw	a3,a3,0x1b
    800009a0:	9fb5                	addw	a5,a5,a3
    800009a2:	8bfd                	andi	a5,a5,31
    800009a4:	9f95                	subw	a5,a5,a3
    800009a6:	00008697          	auipc	a3,0x8
    800009aa:	65e6a683          	lw	a3,1630(a3) # 80009004 <uart_tx_r>
    800009ae:	04f69263          	bne	a3,a5,800009f2 <uartputc+0x94>
      sleep(&uart_tx_r, &uart_tx_lock);
    800009b2:	00011a17          	auipc	s4,0x11
    800009b6:	f46a0a13          	addi	s4,s4,-186 # 800118f8 <uart_tx_lock>
    800009ba:	00008497          	auipc	s1,0x8
    800009be:	64a48493          	addi	s1,s1,1610 # 80009004 <uart_tx_r>
    if(((uart_tx_w + 1) % UART_TX_BUF_SIZE) == uart_tx_r){
    800009c2:	00008917          	auipc	s2,0x8
    800009c6:	64690913          	addi	s2,s2,1606 # 80009008 <uart_tx_w>
      sleep(&uart_tx_r, &uart_tx_lock);
    800009ca:	85d2                	mv	a1,s4
    800009cc:	8526                	mv	a0,s1
    800009ce:	00002097          	auipc	ra,0x2
    800009d2:	8f4080e7          	jalr	-1804(ra) # 800022c2 <sleep>
    if(((uart_tx_w + 1) % UART_TX_BUF_SIZE) == uart_tx_r){
    800009d6:	00092703          	lw	a4,0(s2)
    800009da:	0017079b          	addiw	a5,a4,1
    800009de:	41f7d69b          	sraiw	a3,a5,0x1f
    800009e2:	01b6d69b          	srliw	a3,a3,0x1b
    800009e6:	9fb5                	addw	a5,a5,a3
    800009e8:	8bfd                	andi	a5,a5,31
    800009ea:	9f95                	subw	a5,a5,a3
    800009ec:	4094                	lw	a3,0(s1)
    800009ee:	fcf68ee3          	beq	a3,a5,800009ca <uartputc+0x6c>
      uart_tx_buf[uart_tx_w] = c;
    800009f2:	00011497          	auipc	s1,0x11
    800009f6:	f0648493          	addi	s1,s1,-250 # 800118f8 <uart_tx_lock>
    800009fa:	9726                	add	a4,a4,s1
    800009fc:	01370c23          	sb	s3,24(a4)
      uart_tx_w = (uart_tx_w + 1) % UART_TX_BUF_SIZE;
    80000a00:	00008717          	auipc	a4,0x8
    80000a04:	60f72423          	sw	a5,1544(a4) # 80009008 <uart_tx_w>
      uartstart();
    80000a08:	00000097          	auipc	ra,0x0
    80000a0c:	ec0080e7          	jalr	-320(ra) # 800008c8 <uartstart>
      release(&uart_tx_lock);
    80000a10:	8526                	mv	a0,s1
    80000a12:	00000097          	auipc	ra,0x0
    80000a16:	330080e7          	jalr	816(ra) # 80000d42 <release>
}
    80000a1a:	70a2                	ld	ra,40(sp)
    80000a1c:	7402                	ld	s0,32(sp)
    80000a1e:	64e2                	ld	s1,24(sp)
    80000a20:	6942                	ld	s2,16(sp)
    80000a22:	69a2                	ld	s3,8(sp)
    80000a24:	6a02                	ld	s4,0(sp)
    80000a26:	6145                	addi	sp,sp,48
    80000a28:	8082                	ret

0000000080000a2a <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    80000a2a:	1141                	addi	sp,sp,-16
    80000a2c:	e422                	sd	s0,8(sp)
    80000a2e:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & 0x01){
    80000a30:	100007b7          	lui	a5,0x10000
    80000a34:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    80000a38:	8b85                	andi	a5,a5,1
    80000a3a:	cb91                	beqz	a5,80000a4e <uartgetc+0x24>
    // input data is ready.
    return ReadReg(RHR);
    80000a3c:	100007b7          	lui	a5,0x10000
    80000a40:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
    80000a44:	0ff57513          	andi	a0,a0,255
  } else {
    return -1;
  }
}
    80000a48:	6422                	ld	s0,8(sp)
    80000a4a:	0141                	addi	sp,sp,16
    80000a4c:	8082                	ret
    return -1;
    80000a4e:	557d                	li	a0,-1
    80000a50:	bfe5                	j	80000a48 <uartgetc+0x1e>

0000000080000a52 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from trap.c.
void
uartintr(void)
{
    80000a52:	1101                	addi	sp,sp,-32
    80000a54:	ec06                	sd	ra,24(sp)
    80000a56:	e822                	sd	s0,16(sp)
    80000a58:	e426                	sd	s1,8(sp)
    80000a5a:	1000                	addi	s0,sp,32
  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    80000a5c:	54fd                	li	s1,-1
    int c = uartgetc();
    80000a5e:	00000097          	auipc	ra,0x0
    80000a62:	fcc080e7          	jalr	-52(ra) # 80000a2a <uartgetc>
    if(c == -1)
    80000a66:	00950763          	beq	a0,s1,80000a74 <uartintr+0x22>
      break;
    consoleintr(c);
    80000a6a:	00000097          	auipc	ra,0x0
    80000a6e:	85e080e7          	jalr	-1954(ra) # 800002c8 <consoleintr>
  while(1){
    80000a72:	b7f5                	j	80000a5e <uartintr+0xc>
  }

  // send buffered characters.
  acquire(&uart_tx_lock);
    80000a74:	00011497          	auipc	s1,0x11
    80000a78:	e8448493          	addi	s1,s1,-380 # 800118f8 <uart_tx_lock>
    80000a7c:	8526                	mv	a0,s1
    80000a7e:	00000097          	auipc	ra,0x0
    80000a82:	210080e7          	jalr	528(ra) # 80000c8e <acquire>
  uartstart();
    80000a86:	00000097          	auipc	ra,0x0
    80000a8a:	e42080e7          	jalr	-446(ra) # 800008c8 <uartstart>
  release(&uart_tx_lock);
    80000a8e:	8526                	mv	a0,s1
    80000a90:	00000097          	auipc	ra,0x0
    80000a94:	2b2080e7          	jalr	690(ra) # 80000d42 <release>
}
    80000a98:	60e2                	ld	ra,24(sp)
    80000a9a:	6442                	ld	s0,16(sp)
    80000a9c:	64a2                	ld	s1,8(sp)
    80000a9e:	6105                	addi	sp,sp,32
    80000aa0:	8082                	ret

0000000080000aa2 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000aa2:	1101                	addi	sp,sp,-32
    80000aa4:	ec06                	sd	ra,24(sp)
    80000aa6:	e822                	sd	s0,16(sp)
    80000aa8:	e426                	sd	s1,8(sp)
    80000aaa:	e04a                	sd	s2,0(sp)
    80000aac:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000aae:	03451793          	slli	a5,a0,0x34
    80000ab2:	ebb9                	bnez	a5,80000b08 <kfree+0x66>
    80000ab4:	84aa                	mv	s1,a0
    80000ab6:	00026797          	auipc	a5,0x26
    80000aba:	54a78793          	addi	a5,a5,1354 # 80027000 <end>
    80000abe:	04f56563          	bltu	a0,a5,80000b08 <kfree+0x66>
    80000ac2:	47c5                	li	a5,17
    80000ac4:	07ee                	slli	a5,a5,0x1b
    80000ac6:	04f57163          	bgeu	a0,a5,80000b08 <kfree+0x66>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000aca:	6605                	lui	a2,0x1
    80000acc:	4585                	li	a1,1
    80000ace:	00000097          	auipc	ra,0x0
    80000ad2:	2bc080e7          	jalr	700(ra) # 80000d8a <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000ad6:	00011917          	auipc	s2,0x11
    80000ada:	e5a90913          	addi	s2,s2,-422 # 80011930 <kmem>
    80000ade:	854a                	mv	a0,s2
    80000ae0:	00000097          	auipc	ra,0x0
    80000ae4:	1ae080e7          	jalr	430(ra) # 80000c8e <acquire>
  r->next = kmem.freelist;
    80000ae8:	01893783          	ld	a5,24(s2)
    80000aec:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000aee:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000af2:	854a                	mv	a0,s2
    80000af4:	00000097          	auipc	ra,0x0
    80000af8:	24e080e7          	jalr	590(ra) # 80000d42 <release>
}
    80000afc:	60e2                	ld	ra,24(sp)
    80000afe:	6442                	ld	s0,16(sp)
    80000b00:	64a2                	ld	s1,8(sp)
    80000b02:	6902                	ld	s2,0(sp)
    80000b04:	6105                	addi	sp,sp,32
    80000b06:	8082                	ret
    panic("kfree");
    80000b08:	00007517          	auipc	a0,0x7
    80000b0c:	57050513          	addi	a0,a0,1392 # 80008078 <digits+0x20>
    80000b10:	00000097          	auipc	ra,0x0
    80000b14:	a38080e7          	jalr	-1480(ra) # 80000548 <panic>

0000000080000b18 <freerange>:
{
    80000b18:	7179                	addi	sp,sp,-48
    80000b1a:	f406                	sd	ra,40(sp)
    80000b1c:	f022                	sd	s0,32(sp)
    80000b1e:	ec26                	sd	s1,24(sp)
    80000b20:	e84a                	sd	s2,16(sp)
    80000b22:	e44e                	sd	s3,8(sp)
    80000b24:	e052                	sd	s4,0(sp)
    80000b26:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000b28:	6785                	lui	a5,0x1
    80000b2a:	fff78493          	addi	s1,a5,-1 # fff <_entry-0x7ffff001>
    80000b2e:	94aa                	add	s1,s1,a0
    80000b30:	757d                	lui	a0,0xfffff
    80000b32:	8ce9                	and	s1,s1,a0
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000b34:	94be                	add	s1,s1,a5
    80000b36:	0095ee63          	bltu	a1,s1,80000b52 <freerange+0x3a>
    80000b3a:	892e                	mv	s2,a1
    kfree(p);
    80000b3c:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000b3e:	6985                	lui	s3,0x1
    kfree(p);
    80000b40:	01448533          	add	a0,s1,s4
    80000b44:	00000097          	auipc	ra,0x0
    80000b48:	f5e080e7          	jalr	-162(ra) # 80000aa2 <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000b4c:	94ce                	add	s1,s1,s3
    80000b4e:	fe9979e3          	bgeu	s2,s1,80000b40 <freerange+0x28>
}
    80000b52:	70a2                	ld	ra,40(sp)
    80000b54:	7402                	ld	s0,32(sp)
    80000b56:	64e2                	ld	s1,24(sp)
    80000b58:	6942                	ld	s2,16(sp)
    80000b5a:	69a2                	ld	s3,8(sp)
    80000b5c:	6a02                	ld	s4,0(sp)
    80000b5e:	6145                	addi	sp,sp,48
    80000b60:	8082                	ret

0000000080000b62 <kinit>:
{
    80000b62:	1141                	addi	sp,sp,-16
    80000b64:	e406                	sd	ra,8(sp)
    80000b66:	e022                	sd	s0,0(sp)
    80000b68:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000b6a:	00007597          	auipc	a1,0x7
    80000b6e:	51658593          	addi	a1,a1,1302 # 80008080 <digits+0x28>
    80000b72:	00011517          	auipc	a0,0x11
    80000b76:	dbe50513          	addi	a0,a0,-578 # 80011930 <kmem>
    80000b7a:	00000097          	auipc	ra,0x0
    80000b7e:	084080e7          	jalr	132(ra) # 80000bfe <initlock>
  freerange(end, (void*)PHYSTOP);
    80000b82:	45c5                	li	a1,17
    80000b84:	05ee                	slli	a1,a1,0x1b
    80000b86:	00026517          	auipc	a0,0x26
    80000b8a:	47a50513          	addi	a0,a0,1146 # 80027000 <end>
    80000b8e:	00000097          	auipc	ra,0x0
    80000b92:	f8a080e7          	jalr	-118(ra) # 80000b18 <freerange>
}
    80000b96:	60a2                	ld	ra,8(sp)
    80000b98:	6402                	ld	s0,0(sp)
    80000b9a:	0141                	addi	sp,sp,16
    80000b9c:	8082                	ret

0000000080000b9e <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b9e:	1101                	addi	sp,sp,-32
    80000ba0:	ec06                	sd	ra,24(sp)
    80000ba2:	e822                	sd	s0,16(sp)
    80000ba4:	e426                	sd	s1,8(sp)
    80000ba6:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000ba8:	00011497          	auipc	s1,0x11
    80000bac:	d8848493          	addi	s1,s1,-632 # 80011930 <kmem>
    80000bb0:	8526                	mv	a0,s1
    80000bb2:	00000097          	auipc	ra,0x0
    80000bb6:	0dc080e7          	jalr	220(ra) # 80000c8e <acquire>
  r = kmem.freelist;
    80000bba:	6c84                	ld	s1,24(s1)
  if(r)
    80000bbc:	c885                	beqz	s1,80000bec <kalloc+0x4e>
    kmem.freelist = r->next;
    80000bbe:	609c                	ld	a5,0(s1)
    80000bc0:	00011517          	auipc	a0,0x11
    80000bc4:	d7050513          	addi	a0,a0,-656 # 80011930 <kmem>
    80000bc8:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000bca:	00000097          	auipc	ra,0x0
    80000bce:	178080e7          	jalr	376(ra) # 80000d42 <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000bd2:	6605                	lui	a2,0x1
    80000bd4:	4595                	li	a1,5
    80000bd6:	8526                	mv	a0,s1
    80000bd8:	00000097          	auipc	ra,0x0
    80000bdc:	1b2080e7          	jalr	434(ra) # 80000d8a <memset>
  return (void*)r;
}
    80000be0:	8526                	mv	a0,s1
    80000be2:	60e2                	ld	ra,24(sp)
    80000be4:	6442                	ld	s0,16(sp)
    80000be6:	64a2                	ld	s1,8(sp)
    80000be8:	6105                	addi	sp,sp,32
    80000bea:	8082                	ret
  release(&kmem.lock);
    80000bec:	00011517          	auipc	a0,0x11
    80000bf0:	d4450513          	addi	a0,a0,-700 # 80011930 <kmem>
    80000bf4:	00000097          	auipc	ra,0x0
    80000bf8:	14e080e7          	jalr	334(ra) # 80000d42 <release>
  if(r)
    80000bfc:	b7d5                	j	80000be0 <kalloc+0x42>

0000000080000bfe <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000bfe:	1141                	addi	sp,sp,-16
    80000c00:	e422                	sd	s0,8(sp)
    80000c02:	0800                	addi	s0,sp,16
  lk->name = name;
    80000c04:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000c06:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000c0a:	00053823          	sd	zero,16(a0)
}
    80000c0e:	6422                	ld	s0,8(sp)
    80000c10:	0141                	addi	sp,sp,16
    80000c12:	8082                	ret

0000000080000c14 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000c14:	411c                	lw	a5,0(a0)
    80000c16:	e399                	bnez	a5,80000c1c <holding+0x8>
    80000c18:	4501                	li	a0,0
  return r;
}
    80000c1a:	8082                	ret
{
    80000c1c:	1101                	addi	sp,sp,-32
    80000c1e:	ec06                	sd	ra,24(sp)
    80000c20:	e822                	sd	s0,16(sp)
    80000c22:	e426                	sd	s1,8(sp)
    80000c24:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000c26:	6904                	ld	s1,16(a0)
    80000c28:	00001097          	auipc	ra,0x1
    80000c2c:	e18080e7          	jalr	-488(ra) # 80001a40 <mycpu>
    80000c30:	40a48533          	sub	a0,s1,a0
    80000c34:	00153513          	seqz	a0,a0
}
    80000c38:	60e2                	ld	ra,24(sp)
    80000c3a:	6442                	ld	s0,16(sp)
    80000c3c:	64a2                	ld	s1,8(sp)
    80000c3e:	6105                	addi	sp,sp,32
    80000c40:	8082                	ret

0000000080000c42 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000c42:	1101                	addi	sp,sp,-32
    80000c44:	ec06                	sd	ra,24(sp)
    80000c46:	e822                	sd	s0,16(sp)
    80000c48:	e426                	sd	s1,8(sp)
    80000c4a:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c4c:	100024f3          	csrr	s1,sstatus
    80000c50:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000c54:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c56:	10079073          	csrw	sstatus,a5
  int old = intr_get();

  intr_off();
  if(mycpu()->noff == 0)
    80000c5a:	00001097          	auipc	ra,0x1
    80000c5e:	de6080e7          	jalr	-538(ra) # 80001a40 <mycpu>
    80000c62:	5d3c                	lw	a5,120(a0)
    80000c64:	cf89                	beqz	a5,80000c7e <push_off+0x3c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c66:	00001097          	auipc	ra,0x1
    80000c6a:	dda080e7          	jalr	-550(ra) # 80001a40 <mycpu>
    80000c6e:	5d3c                	lw	a5,120(a0)
    80000c70:	2785                	addiw	a5,a5,1
    80000c72:	dd3c                	sw	a5,120(a0)
}
    80000c74:	60e2                	ld	ra,24(sp)
    80000c76:	6442                	ld	s0,16(sp)
    80000c78:	64a2                	ld	s1,8(sp)
    80000c7a:	6105                	addi	sp,sp,32
    80000c7c:	8082                	ret
    mycpu()->intena = old;
    80000c7e:	00001097          	auipc	ra,0x1
    80000c82:	dc2080e7          	jalr	-574(ra) # 80001a40 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000c86:	8085                	srli	s1,s1,0x1
    80000c88:	8885                	andi	s1,s1,1
    80000c8a:	dd64                	sw	s1,124(a0)
    80000c8c:	bfe9                	j	80000c66 <push_off+0x24>

0000000080000c8e <acquire>:
{
    80000c8e:	1101                	addi	sp,sp,-32
    80000c90:	ec06                	sd	ra,24(sp)
    80000c92:	e822                	sd	s0,16(sp)
    80000c94:	e426                	sd	s1,8(sp)
    80000c96:	1000                	addi	s0,sp,32
    80000c98:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000c9a:	00000097          	auipc	ra,0x0
    80000c9e:	fa8080e7          	jalr	-88(ra) # 80000c42 <push_off>
  if(holding(lk))
    80000ca2:	8526                	mv	a0,s1
    80000ca4:	00000097          	auipc	ra,0x0
    80000ca8:	f70080e7          	jalr	-144(ra) # 80000c14 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000cac:	4705                	li	a4,1
  if(holding(lk))
    80000cae:	e115                	bnez	a0,80000cd2 <acquire+0x44>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000cb0:	87ba                	mv	a5,a4
    80000cb2:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000cb6:	2781                	sext.w	a5,a5
    80000cb8:	ffe5                	bnez	a5,80000cb0 <acquire+0x22>
  __sync_synchronize();
    80000cba:	0ff0000f          	fence
  lk->cpu = mycpu();
    80000cbe:	00001097          	auipc	ra,0x1
    80000cc2:	d82080e7          	jalr	-638(ra) # 80001a40 <mycpu>
    80000cc6:	e888                	sd	a0,16(s1)
}
    80000cc8:	60e2                	ld	ra,24(sp)
    80000cca:	6442                	ld	s0,16(sp)
    80000ccc:	64a2                	ld	s1,8(sp)
    80000cce:	6105                	addi	sp,sp,32
    80000cd0:	8082                	ret
    panic("acquire");
    80000cd2:	00007517          	auipc	a0,0x7
    80000cd6:	3b650513          	addi	a0,a0,950 # 80008088 <digits+0x30>
    80000cda:	00000097          	auipc	ra,0x0
    80000cde:	86e080e7          	jalr	-1938(ra) # 80000548 <panic>

0000000080000ce2 <pop_off>:

void
pop_off(void)
{
    80000ce2:	1141                	addi	sp,sp,-16
    80000ce4:	e406                	sd	ra,8(sp)
    80000ce6:	e022                	sd	s0,0(sp)
    80000ce8:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000cea:	00001097          	auipc	ra,0x1
    80000cee:	d56080e7          	jalr	-682(ra) # 80001a40 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000cf2:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000cf6:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000cf8:	e78d                	bnez	a5,80000d22 <pop_off+0x40>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000cfa:	5d3c                	lw	a5,120(a0)
    80000cfc:	02f05b63          	blez	a5,80000d32 <pop_off+0x50>
    panic("pop_off");
  c->noff -= 1;
    80000d00:	37fd                	addiw	a5,a5,-1
    80000d02:	0007871b          	sext.w	a4,a5
    80000d06:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000d08:	eb09                	bnez	a4,80000d1a <pop_off+0x38>
    80000d0a:	5d7c                	lw	a5,124(a0)
    80000d0c:	c799                	beqz	a5,80000d1a <pop_off+0x38>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000d0e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000d12:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000d16:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000d1a:	60a2                	ld	ra,8(sp)
    80000d1c:	6402                	ld	s0,0(sp)
    80000d1e:	0141                	addi	sp,sp,16
    80000d20:	8082                	ret
    panic("pop_off - interruptible");
    80000d22:	00007517          	auipc	a0,0x7
    80000d26:	36e50513          	addi	a0,a0,878 # 80008090 <digits+0x38>
    80000d2a:	00000097          	auipc	ra,0x0
    80000d2e:	81e080e7          	jalr	-2018(ra) # 80000548 <panic>
    panic("pop_off");
    80000d32:	00007517          	auipc	a0,0x7
    80000d36:	37650513          	addi	a0,a0,886 # 800080a8 <digits+0x50>
    80000d3a:	00000097          	auipc	ra,0x0
    80000d3e:	80e080e7          	jalr	-2034(ra) # 80000548 <panic>

0000000080000d42 <release>:
{
    80000d42:	1101                	addi	sp,sp,-32
    80000d44:	ec06                	sd	ra,24(sp)
    80000d46:	e822                	sd	s0,16(sp)
    80000d48:	e426                	sd	s1,8(sp)
    80000d4a:	1000                	addi	s0,sp,32
    80000d4c:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000d4e:	00000097          	auipc	ra,0x0
    80000d52:	ec6080e7          	jalr	-314(ra) # 80000c14 <holding>
    80000d56:	c115                	beqz	a0,80000d7a <release+0x38>
  lk->cpu = 0;
    80000d58:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000d5c:	0ff0000f          	fence
  __sync_lock_release(&lk->locked);
    80000d60:	0f50000f          	fence	iorw,ow
    80000d64:	0804a02f          	amoswap.w	zero,zero,(s1)
  pop_off();
    80000d68:	00000097          	auipc	ra,0x0
    80000d6c:	f7a080e7          	jalr	-134(ra) # 80000ce2 <pop_off>
}
    80000d70:	60e2                	ld	ra,24(sp)
    80000d72:	6442                	ld	s0,16(sp)
    80000d74:	64a2                	ld	s1,8(sp)
    80000d76:	6105                	addi	sp,sp,32
    80000d78:	8082                	ret
    panic("release");
    80000d7a:	00007517          	auipc	a0,0x7
    80000d7e:	33650513          	addi	a0,a0,822 # 800080b0 <digits+0x58>
    80000d82:	fffff097          	auipc	ra,0xfffff
    80000d86:	7c6080e7          	jalr	1990(ra) # 80000548 <panic>

0000000080000d8a <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000d8a:	1141                	addi	sp,sp,-16
    80000d8c:	e422                	sd	s0,8(sp)
    80000d8e:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000d90:	ce09                	beqz	a2,80000daa <memset+0x20>
    80000d92:	87aa                	mv	a5,a0
    80000d94:	fff6071b          	addiw	a4,a2,-1
    80000d98:	1702                	slli	a4,a4,0x20
    80000d9a:	9301                	srli	a4,a4,0x20
    80000d9c:	0705                	addi	a4,a4,1
    80000d9e:	972a                	add	a4,a4,a0
    cdst[i] = c;
    80000da0:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000da4:	0785                	addi	a5,a5,1
    80000da6:	fee79de3          	bne	a5,a4,80000da0 <memset+0x16>
  }
  return dst;
}
    80000daa:	6422                	ld	s0,8(sp)
    80000dac:	0141                	addi	sp,sp,16
    80000dae:	8082                	ret

0000000080000db0 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000db0:	1141                	addi	sp,sp,-16
    80000db2:	e422                	sd	s0,8(sp)
    80000db4:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000db6:	ca05                	beqz	a2,80000de6 <memcmp+0x36>
    80000db8:	fff6069b          	addiw	a3,a2,-1
    80000dbc:	1682                	slli	a3,a3,0x20
    80000dbe:	9281                	srli	a3,a3,0x20
    80000dc0:	0685                	addi	a3,a3,1
    80000dc2:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000dc4:	00054783          	lbu	a5,0(a0)
    80000dc8:	0005c703          	lbu	a4,0(a1)
    80000dcc:	00e79863          	bne	a5,a4,80000ddc <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000dd0:	0505                	addi	a0,a0,1
    80000dd2:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000dd4:	fed518e3          	bne	a0,a3,80000dc4 <memcmp+0x14>
  }

  return 0;
    80000dd8:	4501                	li	a0,0
    80000dda:	a019                	j	80000de0 <memcmp+0x30>
      return *s1 - *s2;
    80000ddc:	40e7853b          	subw	a0,a5,a4
}
    80000de0:	6422                	ld	s0,8(sp)
    80000de2:	0141                	addi	sp,sp,16
    80000de4:	8082                	ret
  return 0;
    80000de6:	4501                	li	a0,0
    80000de8:	bfe5                	j	80000de0 <memcmp+0x30>

0000000080000dea <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000dea:	1141                	addi	sp,sp,-16
    80000dec:	e422                	sd	s0,8(sp)
    80000dee:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000df0:	00a5f963          	bgeu	a1,a0,80000e02 <memmove+0x18>
    80000df4:	02061713          	slli	a4,a2,0x20
    80000df8:	9301                	srli	a4,a4,0x20
    80000dfa:	00e587b3          	add	a5,a1,a4
    80000dfe:	02f56563          	bltu	a0,a5,80000e28 <memmove+0x3e>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000e02:	fff6069b          	addiw	a3,a2,-1
    80000e06:	ce11                	beqz	a2,80000e22 <memmove+0x38>
    80000e08:	1682                	slli	a3,a3,0x20
    80000e0a:	9281                	srli	a3,a3,0x20
    80000e0c:	0685                	addi	a3,a3,1
    80000e0e:	96ae                	add	a3,a3,a1
    80000e10:	87aa                	mv	a5,a0
      *d++ = *s++;
    80000e12:	0585                	addi	a1,a1,1
    80000e14:	0785                	addi	a5,a5,1
    80000e16:	fff5c703          	lbu	a4,-1(a1)
    80000e1a:	fee78fa3          	sb	a4,-1(a5)
    while(n-- > 0)
    80000e1e:	fed59ae3          	bne	a1,a3,80000e12 <memmove+0x28>

  return dst;
}
    80000e22:	6422                	ld	s0,8(sp)
    80000e24:	0141                	addi	sp,sp,16
    80000e26:	8082                	ret
    d += n;
    80000e28:	972a                	add	a4,a4,a0
    while(n-- > 0)
    80000e2a:	fff6069b          	addiw	a3,a2,-1
    80000e2e:	da75                	beqz	a2,80000e22 <memmove+0x38>
    80000e30:	02069613          	slli	a2,a3,0x20
    80000e34:	9201                	srli	a2,a2,0x20
    80000e36:	fff64613          	not	a2,a2
    80000e3a:	963e                	add	a2,a2,a5
      *--d = *--s;
    80000e3c:	17fd                	addi	a5,a5,-1
    80000e3e:	177d                	addi	a4,a4,-1
    80000e40:	0007c683          	lbu	a3,0(a5)
    80000e44:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
    80000e48:	fec79ae3          	bne	a5,a2,80000e3c <memmove+0x52>
    80000e4c:	bfd9                	j	80000e22 <memmove+0x38>

0000000080000e4e <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000e4e:	1141                	addi	sp,sp,-16
    80000e50:	e406                	sd	ra,8(sp)
    80000e52:	e022                	sd	s0,0(sp)
    80000e54:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000e56:	00000097          	auipc	ra,0x0
    80000e5a:	f94080e7          	jalr	-108(ra) # 80000dea <memmove>
}
    80000e5e:	60a2                	ld	ra,8(sp)
    80000e60:	6402                	ld	s0,0(sp)
    80000e62:	0141                	addi	sp,sp,16
    80000e64:	8082                	ret

0000000080000e66 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000e66:	1141                	addi	sp,sp,-16
    80000e68:	e422                	sd	s0,8(sp)
    80000e6a:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000e6c:	ce11                	beqz	a2,80000e88 <strncmp+0x22>
    80000e6e:	00054783          	lbu	a5,0(a0)
    80000e72:	cf89                	beqz	a5,80000e8c <strncmp+0x26>
    80000e74:	0005c703          	lbu	a4,0(a1)
    80000e78:	00f71a63          	bne	a4,a5,80000e8c <strncmp+0x26>
    n--, p++, q++;
    80000e7c:	367d                	addiw	a2,a2,-1
    80000e7e:	0505                	addi	a0,a0,1
    80000e80:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000e82:	f675                	bnez	a2,80000e6e <strncmp+0x8>
  if(n == 0)
    return 0;
    80000e84:	4501                	li	a0,0
    80000e86:	a809                	j	80000e98 <strncmp+0x32>
    80000e88:	4501                	li	a0,0
    80000e8a:	a039                	j	80000e98 <strncmp+0x32>
  if(n == 0)
    80000e8c:	ca09                	beqz	a2,80000e9e <strncmp+0x38>
  return (uchar)*p - (uchar)*q;
    80000e8e:	00054503          	lbu	a0,0(a0)
    80000e92:	0005c783          	lbu	a5,0(a1)
    80000e96:	9d1d                	subw	a0,a0,a5
}
    80000e98:	6422                	ld	s0,8(sp)
    80000e9a:	0141                	addi	sp,sp,16
    80000e9c:	8082                	ret
    return 0;
    80000e9e:	4501                	li	a0,0
    80000ea0:	bfe5                	j	80000e98 <strncmp+0x32>

0000000080000ea2 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000ea2:	1141                	addi	sp,sp,-16
    80000ea4:	e422                	sd	s0,8(sp)
    80000ea6:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000ea8:	872a                	mv	a4,a0
    80000eaa:	8832                	mv	a6,a2
    80000eac:	367d                	addiw	a2,a2,-1
    80000eae:	01005963          	blez	a6,80000ec0 <strncpy+0x1e>
    80000eb2:	0705                	addi	a4,a4,1
    80000eb4:	0005c783          	lbu	a5,0(a1)
    80000eb8:	fef70fa3          	sb	a5,-1(a4)
    80000ebc:	0585                	addi	a1,a1,1
    80000ebe:	f7f5                	bnez	a5,80000eaa <strncpy+0x8>
    ;
  while(n-- > 0)
    80000ec0:	00c05d63          	blez	a2,80000eda <strncpy+0x38>
    80000ec4:	86ba                	mv	a3,a4
    *s++ = 0;
    80000ec6:	0685                	addi	a3,a3,1
    80000ec8:	fe068fa3          	sb	zero,-1(a3)
  while(n-- > 0)
    80000ecc:	fff6c793          	not	a5,a3
    80000ed0:	9fb9                	addw	a5,a5,a4
    80000ed2:	010787bb          	addw	a5,a5,a6
    80000ed6:	fef048e3          	bgtz	a5,80000ec6 <strncpy+0x24>
  return os;
}
    80000eda:	6422                	ld	s0,8(sp)
    80000edc:	0141                	addi	sp,sp,16
    80000ede:	8082                	ret

0000000080000ee0 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000ee0:	1141                	addi	sp,sp,-16
    80000ee2:	e422                	sd	s0,8(sp)
    80000ee4:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000ee6:	02c05363          	blez	a2,80000f0c <safestrcpy+0x2c>
    80000eea:	fff6069b          	addiw	a3,a2,-1
    80000eee:	1682                	slli	a3,a3,0x20
    80000ef0:	9281                	srli	a3,a3,0x20
    80000ef2:	96ae                	add	a3,a3,a1
    80000ef4:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000ef6:	00d58963          	beq	a1,a3,80000f08 <safestrcpy+0x28>
    80000efa:	0585                	addi	a1,a1,1
    80000efc:	0785                	addi	a5,a5,1
    80000efe:	fff5c703          	lbu	a4,-1(a1)
    80000f02:	fee78fa3          	sb	a4,-1(a5)
    80000f06:	fb65                	bnez	a4,80000ef6 <safestrcpy+0x16>
    ;
  *s = 0;
    80000f08:	00078023          	sb	zero,0(a5)
  return os;
}
    80000f0c:	6422                	ld	s0,8(sp)
    80000f0e:	0141                	addi	sp,sp,16
    80000f10:	8082                	ret

0000000080000f12 <strlen>:

int
strlen(const char *s)
{
    80000f12:	1141                	addi	sp,sp,-16
    80000f14:	e422                	sd	s0,8(sp)
    80000f16:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000f18:	00054783          	lbu	a5,0(a0)
    80000f1c:	cf91                	beqz	a5,80000f38 <strlen+0x26>
    80000f1e:	0505                	addi	a0,a0,1
    80000f20:	87aa                	mv	a5,a0
    80000f22:	4685                	li	a3,1
    80000f24:	9e89                	subw	a3,a3,a0
    80000f26:	00f6853b          	addw	a0,a3,a5
    80000f2a:	0785                	addi	a5,a5,1
    80000f2c:	fff7c703          	lbu	a4,-1(a5)
    80000f30:	fb7d                	bnez	a4,80000f26 <strlen+0x14>
    ;
  return n;
}
    80000f32:	6422                	ld	s0,8(sp)
    80000f34:	0141                	addi	sp,sp,16
    80000f36:	8082                	ret
  for(n = 0; s[n]; n++)
    80000f38:	4501                	li	a0,0
    80000f3a:	bfe5                	j	80000f32 <strlen+0x20>

0000000080000f3c <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000f3c:	1141                	addi	sp,sp,-16
    80000f3e:	e406                	sd	ra,8(sp)
    80000f40:	e022                	sd	s0,0(sp)
    80000f42:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80000f44:	00001097          	auipc	ra,0x1
    80000f48:	aec080e7          	jalr	-1300(ra) # 80001a30 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000f4c:	00008717          	auipc	a4,0x8
    80000f50:	0c070713          	addi	a4,a4,192 # 8000900c <started>
  if(cpuid() == 0){
    80000f54:	c139                	beqz	a0,80000f9a <main+0x5e>
    while(started == 0)
    80000f56:	431c                	lw	a5,0(a4)
    80000f58:	2781                	sext.w	a5,a5
    80000f5a:	dff5                	beqz	a5,80000f56 <main+0x1a>
      ;
    __sync_synchronize();
    80000f5c:	0ff0000f          	fence
    printf("hart %d starting\n", cpuid());
    80000f60:	00001097          	auipc	ra,0x1
    80000f64:	ad0080e7          	jalr	-1328(ra) # 80001a30 <cpuid>
    80000f68:	85aa                	mv	a1,a0
    80000f6a:	00007517          	auipc	a0,0x7
    80000f6e:	16650513          	addi	a0,a0,358 # 800080d0 <digits+0x78>
    80000f72:	fffff097          	auipc	ra,0xfffff
    80000f76:	620080e7          	jalr	1568(ra) # 80000592 <printf>
    kvminithart();    // turn on paging
    80000f7a:	00000097          	auipc	ra,0x0
    80000f7e:	0d8080e7          	jalr	216(ra) # 80001052 <kvminithart>
    trapinithart();   // install kernel trap vector
    80000f82:	00001097          	auipc	ra,0x1
    80000f86:	78e080e7          	jalr	1934(ra) # 80002710 <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000f8a:	00005097          	auipc	ra,0x5
    80000f8e:	df6080e7          	jalr	-522(ra) # 80005d80 <plicinithart>
  }

  scheduler();        
    80000f92:	00001097          	auipc	ra,0x1
    80000f96:	054080e7          	jalr	84(ra) # 80001fe6 <scheduler>
    consoleinit();
    80000f9a:	fffff097          	auipc	ra,0xfffff
    80000f9e:	4c0080e7          	jalr	1216(ra) # 8000045a <consoleinit>
    printfinit();
    80000fa2:	fffff097          	auipc	ra,0xfffff
    80000fa6:	7d6080e7          	jalr	2006(ra) # 80000778 <printfinit>
    printf("\n");
    80000faa:	00007517          	auipc	a0,0x7
    80000fae:	13650513          	addi	a0,a0,310 # 800080e0 <digits+0x88>
    80000fb2:	fffff097          	auipc	ra,0xfffff
    80000fb6:	5e0080e7          	jalr	1504(ra) # 80000592 <printf>
    printf("xv6 kernel is booting\n");
    80000fba:	00007517          	auipc	a0,0x7
    80000fbe:	0fe50513          	addi	a0,a0,254 # 800080b8 <digits+0x60>
    80000fc2:	fffff097          	auipc	ra,0xfffff
    80000fc6:	5d0080e7          	jalr	1488(ra) # 80000592 <printf>
    printf("\n");
    80000fca:	00007517          	auipc	a0,0x7
    80000fce:	11650513          	addi	a0,a0,278 # 800080e0 <digits+0x88>
    80000fd2:	fffff097          	auipc	ra,0xfffff
    80000fd6:	5c0080e7          	jalr	1472(ra) # 80000592 <printf>
    kinit();         // physical page allocator
    80000fda:	00000097          	auipc	ra,0x0
    80000fde:	b88080e7          	jalr	-1144(ra) # 80000b62 <kinit>
    kvminit();       // create kernel page table
    80000fe2:	00000097          	auipc	ra,0x0
    80000fe6:	2a0080e7          	jalr	672(ra) # 80001282 <kvminit>
    kvminithart();   // turn on paging
    80000fea:	00000097          	auipc	ra,0x0
    80000fee:	068080e7          	jalr	104(ra) # 80001052 <kvminithart>
    procinit();      // process table
    80000ff2:	00001097          	auipc	ra,0x1
    80000ff6:	96e080e7          	jalr	-1682(ra) # 80001960 <procinit>
    trapinit();      // trap vectors
    80000ffa:	00001097          	auipc	ra,0x1
    80000ffe:	6ee080e7          	jalr	1774(ra) # 800026e8 <trapinit>
    trapinithart();  // install kernel trap vector
    80001002:	00001097          	auipc	ra,0x1
    80001006:	70e080e7          	jalr	1806(ra) # 80002710 <trapinithart>
    plicinit();      // set up interrupt controller
    8000100a:	00005097          	auipc	ra,0x5
    8000100e:	d60080e7          	jalr	-672(ra) # 80005d6a <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80001012:	00005097          	auipc	ra,0x5
    80001016:	d6e080e7          	jalr	-658(ra) # 80005d80 <plicinithart>
    binit();         // buffer cache
    8000101a:	00002097          	auipc	ra,0x2
    8000101e:	f10080e7          	jalr	-240(ra) # 80002f2a <binit>
    iinit();         // inode cache
    80001022:	00002097          	auipc	ra,0x2
    80001026:	5a0080e7          	jalr	1440(ra) # 800035c2 <iinit>
    fileinit();      // file table
    8000102a:	00003097          	auipc	ra,0x3
    8000102e:	53a080e7          	jalr	1338(ra) # 80004564 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80001032:	00005097          	auipc	ra,0x5
    80001036:	e56080e7          	jalr	-426(ra) # 80005e88 <virtio_disk_init>
    userinit();      // first user process
    8000103a:	00001097          	auipc	ra,0x1
    8000103e:	d46080e7          	jalr	-698(ra) # 80001d80 <userinit>
    __sync_synchronize();
    80001042:	0ff0000f          	fence
    started = 1;
    80001046:	4785                	li	a5,1
    80001048:	00008717          	auipc	a4,0x8
    8000104c:	fcf72223          	sw	a5,-60(a4) # 8000900c <started>
    80001050:	b789                	j	80000f92 <main+0x56>

0000000080001052 <kvminithart>:

// Switch h/w page table register to the kernel's page table,
// and enable paging.
void
kvminithart()
{
    80001052:	1141                	addi	sp,sp,-16
    80001054:	e422                	sd	s0,8(sp)
    80001056:	0800                	addi	s0,sp,16
  w_satp(MAKE_SATP(kernel_pagetable));
    80001058:	00008797          	auipc	a5,0x8
    8000105c:	fb87b783          	ld	a5,-72(a5) # 80009010 <kernel_pagetable>
    80001060:	83b1                	srli	a5,a5,0xc
    80001062:	577d                	li	a4,-1
    80001064:	177e                	slli	a4,a4,0x3f
    80001066:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80001068:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    8000106c:	12000073          	sfence.vma
  sfence_vma();
}
    80001070:	6422                	ld	s0,8(sp)
    80001072:	0141                	addi	sp,sp,16
    80001074:	8082                	ret

0000000080001076 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80001076:	7139                	addi	sp,sp,-64
    80001078:	fc06                	sd	ra,56(sp)
    8000107a:	f822                	sd	s0,48(sp)
    8000107c:	f426                	sd	s1,40(sp)
    8000107e:	f04a                	sd	s2,32(sp)
    80001080:	ec4e                	sd	s3,24(sp)
    80001082:	e852                	sd	s4,16(sp)
    80001084:	e456                	sd	s5,8(sp)
    80001086:	e05a                	sd	s6,0(sp)
    80001088:	0080                	addi	s0,sp,64
    8000108a:	84aa                	mv	s1,a0
    8000108c:	89ae                	mv	s3,a1
    8000108e:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    80001090:	57fd                	li	a5,-1
    80001092:	83e9                	srli	a5,a5,0x1a
    80001094:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80001096:	4b31                	li	s6,12
  if(va >= MAXVA)
    80001098:	04b7f263          	bgeu	a5,a1,800010dc <walk+0x66>
    panic("walk");
    8000109c:	00007517          	auipc	a0,0x7
    800010a0:	04c50513          	addi	a0,a0,76 # 800080e8 <digits+0x90>
    800010a4:	fffff097          	auipc	ra,0xfffff
    800010a8:	4a4080e7          	jalr	1188(ra) # 80000548 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    800010ac:	060a8663          	beqz	s5,80001118 <walk+0xa2>
    800010b0:	00000097          	auipc	ra,0x0
    800010b4:	aee080e7          	jalr	-1298(ra) # 80000b9e <kalloc>
    800010b8:	84aa                	mv	s1,a0
    800010ba:	c529                	beqz	a0,80001104 <walk+0x8e>
        return 0;
      memset(pagetable, 0, PGSIZE);
    800010bc:	6605                	lui	a2,0x1
    800010be:	4581                	li	a1,0
    800010c0:	00000097          	auipc	ra,0x0
    800010c4:	cca080e7          	jalr	-822(ra) # 80000d8a <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    800010c8:	00c4d793          	srli	a5,s1,0xc
    800010cc:	07aa                	slli	a5,a5,0xa
    800010ce:	0017e793          	ori	a5,a5,1
    800010d2:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    800010d6:	3a5d                	addiw	s4,s4,-9
    800010d8:	036a0063          	beq	s4,s6,800010f8 <walk+0x82>
    pte_t *pte = &pagetable[PX(level, va)];
    800010dc:	0149d933          	srl	s2,s3,s4
    800010e0:	1ff97913          	andi	s2,s2,511
    800010e4:	090e                	slli	s2,s2,0x3
    800010e6:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    800010e8:	00093483          	ld	s1,0(s2)
    800010ec:	0014f793          	andi	a5,s1,1
    800010f0:	dfd5                	beqz	a5,800010ac <walk+0x36>
      pagetable = (pagetable_t)PTE2PA(*pte);
    800010f2:	80a9                	srli	s1,s1,0xa
    800010f4:	04b2                	slli	s1,s1,0xc
    800010f6:	b7c5                	j	800010d6 <walk+0x60>
    }
  }
  return &pagetable[PX(0, va)];
    800010f8:	00c9d513          	srli	a0,s3,0xc
    800010fc:	1ff57513          	andi	a0,a0,511
    80001100:	050e                	slli	a0,a0,0x3
    80001102:	9526                	add	a0,a0,s1
}
    80001104:	70e2                	ld	ra,56(sp)
    80001106:	7442                	ld	s0,48(sp)
    80001108:	74a2                	ld	s1,40(sp)
    8000110a:	7902                	ld	s2,32(sp)
    8000110c:	69e2                	ld	s3,24(sp)
    8000110e:	6a42                	ld	s4,16(sp)
    80001110:	6aa2                	ld	s5,8(sp)
    80001112:	6b02                	ld	s6,0(sp)
    80001114:	6121                	addi	sp,sp,64
    80001116:	8082                	ret
        return 0;
    80001118:	4501                	li	a0,0
    8000111a:	b7ed                	j	80001104 <walk+0x8e>

000000008000111c <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    8000111c:	57fd                	li	a5,-1
    8000111e:	83e9                	srli	a5,a5,0x1a
    80001120:	00b7f463          	bgeu	a5,a1,80001128 <walkaddr+0xc>
    return 0;
    80001124:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80001126:	8082                	ret
{
    80001128:	1141                	addi	sp,sp,-16
    8000112a:	e406                	sd	ra,8(sp)
    8000112c:	e022                	sd	s0,0(sp)
    8000112e:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80001130:	4601                	li	a2,0
    80001132:	00000097          	auipc	ra,0x0
    80001136:	f44080e7          	jalr	-188(ra) # 80001076 <walk>
  if(pte == 0)
    8000113a:	c105                	beqz	a0,8000115a <walkaddr+0x3e>
  if((*pte & PTE_V) == 0)
    8000113c:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    8000113e:	0117f693          	andi	a3,a5,17
    80001142:	4745                	li	a4,17
    return 0;
    80001144:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    80001146:	00e68663          	beq	a3,a4,80001152 <walkaddr+0x36>
}
    8000114a:	60a2                	ld	ra,8(sp)
    8000114c:	6402                	ld	s0,0(sp)
    8000114e:	0141                	addi	sp,sp,16
    80001150:	8082                	ret
  pa = PTE2PA(*pte);
    80001152:	00a7d513          	srli	a0,a5,0xa
    80001156:	0532                	slli	a0,a0,0xc
  return pa;
    80001158:	bfcd                	j	8000114a <walkaddr+0x2e>
    return 0;
    8000115a:	4501                	li	a0,0
    8000115c:	b7fd                	j	8000114a <walkaddr+0x2e>

000000008000115e <kvmpa>:
// a physical address. only needed for
// addresses on the stack.
// assumes va is page aligned.
uint64
kvmpa(uint64 va)
{
    8000115e:	1101                	addi	sp,sp,-32
    80001160:	ec06                	sd	ra,24(sp)
    80001162:	e822                	sd	s0,16(sp)
    80001164:	e426                	sd	s1,8(sp)
    80001166:	1000                	addi	s0,sp,32
    80001168:	85aa                	mv	a1,a0
  uint64 off = va % PGSIZE;
    8000116a:	1552                	slli	a0,a0,0x34
    8000116c:	03455493          	srli	s1,a0,0x34
  pte_t *pte;
  uint64 pa;
  
  pte = walk(kernel_pagetable, va, 0);
    80001170:	4601                	li	a2,0
    80001172:	00008517          	auipc	a0,0x8
    80001176:	e9e53503          	ld	a0,-354(a0) # 80009010 <kernel_pagetable>
    8000117a:	00000097          	auipc	ra,0x0
    8000117e:	efc080e7          	jalr	-260(ra) # 80001076 <walk>
  if(pte == 0)
    80001182:	cd09                	beqz	a0,8000119c <kvmpa+0x3e>
    panic("kvmpa");
  if((*pte & PTE_V) == 0)
    80001184:	6108                	ld	a0,0(a0)
    80001186:	00157793          	andi	a5,a0,1
    8000118a:	c38d                	beqz	a5,800011ac <kvmpa+0x4e>
    panic("kvmpa");
  pa = PTE2PA(*pte);
    8000118c:	8129                	srli	a0,a0,0xa
    8000118e:	0532                	slli	a0,a0,0xc
  return pa+off;
}
    80001190:	9526                	add	a0,a0,s1
    80001192:	60e2                	ld	ra,24(sp)
    80001194:	6442                	ld	s0,16(sp)
    80001196:	64a2                	ld	s1,8(sp)
    80001198:	6105                	addi	sp,sp,32
    8000119a:	8082                	ret
    panic("kvmpa");
    8000119c:	00007517          	auipc	a0,0x7
    800011a0:	f5450513          	addi	a0,a0,-172 # 800080f0 <digits+0x98>
    800011a4:	fffff097          	auipc	ra,0xfffff
    800011a8:	3a4080e7          	jalr	932(ra) # 80000548 <panic>
    panic("kvmpa");
    800011ac:	00007517          	auipc	a0,0x7
    800011b0:	f4450513          	addi	a0,a0,-188 # 800080f0 <digits+0x98>
    800011b4:	fffff097          	auipc	ra,0xfffff
    800011b8:	394080e7          	jalr	916(ra) # 80000548 <panic>

00000000800011bc <mappages>:
// physical addresses starting at pa. va and size might not
// be page-aligned. Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    800011bc:	715d                	addi	sp,sp,-80
    800011be:	e486                	sd	ra,72(sp)
    800011c0:	e0a2                	sd	s0,64(sp)
    800011c2:	fc26                	sd	s1,56(sp)
    800011c4:	f84a                	sd	s2,48(sp)
    800011c6:	f44e                	sd	s3,40(sp)
    800011c8:	f052                	sd	s4,32(sp)
    800011ca:	ec56                	sd	s5,24(sp)
    800011cc:	e85a                	sd	s6,16(sp)
    800011ce:	e45e                	sd	s7,8(sp)
    800011d0:	0880                	addi	s0,sp,80
    800011d2:	8aaa                	mv	s5,a0
    800011d4:	8b3a                	mv	s6,a4
  uint64 a, last;
  pte_t *pte;

  a = PGROUNDDOWN(va);
    800011d6:	777d                	lui	a4,0xfffff
    800011d8:	00e5f7b3          	and	a5,a1,a4
  last = PGROUNDDOWN(va + size - 1);
    800011dc:	167d                	addi	a2,a2,-1
    800011de:	00b609b3          	add	s3,a2,a1
    800011e2:	00e9f9b3          	and	s3,s3,a4
  a = PGROUNDDOWN(va);
    800011e6:	893e                	mv	s2,a5
    800011e8:	40f68a33          	sub	s4,a3,a5
    if(*pte & PTE_V)
      panic("remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    800011ec:	6b85                	lui	s7,0x1
    800011ee:	012a04b3          	add	s1,s4,s2
    if((pte = walk(pagetable, a, 1)) == 0)
    800011f2:	4605                	li	a2,1
    800011f4:	85ca                	mv	a1,s2
    800011f6:	8556                	mv	a0,s5
    800011f8:	00000097          	auipc	ra,0x0
    800011fc:	e7e080e7          	jalr	-386(ra) # 80001076 <walk>
    80001200:	c51d                	beqz	a0,8000122e <mappages+0x72>
    if(*pte & PTE_V)
    80001202:	611c                	ld	a5,0(a0)
    80001204:	8b85                	andi	a5,a5,1
    80001206:	ef81                	bnez	a5,8000121e <mappages+0x62>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80001208:	80b1                	srli	s1,s1,0xc
    8000120a:	04aa                	slli	s1,s1,0xa
    8000120c:	0164e4b3          	or	s1,s1,s6
    80001210:	0014e493          	ori	s1,s1,1
    80001214:	e104                	sd	s1,0(a0)
    if(a == last)
    80001216:	03390863          	beq	s2,s3,80001246 <mappages+0x8a>
    a += PGSIZE;
    8000121a:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    8000121c:	bfc9                	j	800011ee <mappages+0x32>
      panic("remap");
    8000121e:	00007517          	auipc	a0,0x7
    80001222:	eda50513          	addi	a0,a0,-294 # 800080f8 <digits+0xa0>
    80001226:	fffff097          	auipc	ra,0xfffff
    8000122a:	322080e7          	jalr	802(ra) # 80000548 <panic>
      return -1;
    8000122e:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80001230:	60a6                	ld	ra,72(sp)
    80001232:	6406                	ld	s0,64(sp)
    80001234:	74e2                	ld	s1,56(sp)
    80001236:	7942                	ld	s2,48(sp)
    80001238:	79a2                	ld	s3,40(sp)
    8000123a:	7a02                	ld	s4,32(sp)
    8000123c:	6ae2                	ld	s5,24(sp)
    8000123e:	6b42                	ld	s6,16(sp)
    80001240:	6ba2                	ld	s7,8(sp)
    80001242:	6161                	addi	sp,sp,80
    80001244:	8082                	ret
  return 0;
    80001246:	4501                	li	a0,0
    80001248:	b7e5                	j	80001230 <mappages+0x74>

000000008000124a <kvmmap>:
{
    8000124a:	1141                	addi	sp,sp,-16
    8000124c:	e406                	sd	ra,8(sp)
    8000124e:	e022                	sd	s0,0(sp)
    80001250:	0800                	addi	s0,sp,16
    80001252:	8736                	mv	a4,a3
  if(mappages(kernel_pagetable, va, sz, pa, perm) != 0)
    80001254:	86ae                	mv	a3,a1
    80001256:	85aa                	mv	a1,a0
    80001258:	00008517          	auipc	a0,0x8
    8000125c:	db853503          	ld	a0,-584(a0) # 80009010 <kernel_pagetable>
    80001260:	00000097          	auipc	ra,0x0
    80001264:	f5c080e7          	jalr	-164(ra) # 800011bc <mappages>
    80001268:	e509                	bnez	a0,80001272 <kvmmap+0x28>
}
    8000126a:	60a2                	ld	ra,8(sp)
    8000126c:	6402                	ld	s0,0(sp)
    8000126e:	0141                	addi	sp,sp,16
    80001270:	8082                	ret
    panic("kvmmap");
    80001272:	00007517          	auipc	a0,0x7
    80001276:	e8e50513          	addi	a0,a0,-370 # 80008100 <digits+0xa8>
    8000127a:	fffff097          	auipc	ra,0xfffff
    8000127e:	2ce080e7          	jalr	718(ra) # 80000548 <panic>

0000000080001282 <kvminit>:
{
    80001282:	1101                	addi	sp,sp,-32
    80001284:	ec06                	sd	ra,24(sp)
    80001286:	e822                	sd	s0,16(sp)
    80001288:	e426                	sd	s1,8(sp)
    8000128a:	1000                	addi	s0,sp,32
  kernel_pagetable = (pagetable_t) kalloc();
    8000128c:	00000097          	auipc	ra,0x0
    80001290:	912080e7          	jalr	-1774(ra) # 80000b9e <kalloc>
    80001294:	00008797          	auipc	a5,0x8
    80001298:	d6a7be23          	sd	a0,-644(a5) # 80009010 <kernel_pagetable>
  memset(kernel_pagetable, 0, PGSIZE);
    8000129c:	6605                	lui	a2,0x1
    8000129e:	4581                	li	a1,0
    800012a0:	00000097          	auipc	ra,0x0
    800012a4:	aea080e7          	jalr	-1302(ra) # 80000d8a <memset>
  kvmmap(UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800012a8:	4699                	li	a3,6
    800012aa:	6605                	lui	a2,0x1
    800012ac:	100005b7          	lui	a1,0x10000
    800012b0:	10000537          	lui	a0,0x10000
    800012b4:	00000097          	auipc	ra,0x0
    800012b8:	f96080e7          	jalr	-106(ra) # 8000124a <kvmmap>
  kvmmap(VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800012bc:	4699                	li	a3,6
    800012be:	6605                	lui	a2,0x1
    800012c0:	100015b7          	lui	a1,0x10001
    800012c4:	10001537          	lui	a0,0x10001
    800012c8:	00000097          	auipc	ra,0x0
    800012cc:	f82080e7          	jalr	-126(ra) # 8000124a <kvmmap>
  kvmmap(CLINT, CLINT, 0x10000, PTE_R | PTE_W);
    800012d0:	4699                	li	a3,6
    800012d2:	6641                	lui	a2,0x10
    800012d4:	020005b7          	lui	a1,0x2000
    800012d8:	02000537          	lui	a0,0x2000
    800012dc:	00000097          	auipc	ra,0x0
    800012e0:	f6e080e7          	jalr	-146(ra) # 8000124a <kvmmap>
  kvmmap(PLIC, PLIC, 0x400000, PTE_R | PTE_W);
    800012e4:	4699                	li	a3,6
    800012e6:	00400637          	lui	a2,0x400
    800012ea:	0c0005b7          	lui	a1,0xc000
    800012ee:	0c000537          	lui	a0,0xc000
    800012f2:	00000097          	auipc	ra,0x0
    800012f6:	f58080e7          	jalr	-168(ra) # 8000124a <kvmmap>
  kvmmap(KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    800012fa:	00007497          	auipc	s1,0x7
    800012fe:	d0648493          	addi	s1,s1,-762 # 80008000 <etext>
    80001302:	46a9                	li	a3,10
    80001304:	80007617          	auipc	a2,0x80007
    80001308:	cfc60613          	addi	a2,a2,-772 # 8000 <_entry-0x7fff8000>
    8000130c:	4585                	li	a1,1
    8000130e:	05fe                	slli	a1,a1,0x1f
    80001310:	852e                	mv	a0,a1
    80001312:	00000097          	auipc	ra,0x0
    80001316:	f38080e7          	jalr	-200(ra) # 8000124a <kvmmap>
  kvmmap((uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    8000131a:	4699                	li	a3,6
    8000131c:	4645                	li	a2,17
    8000131e:	066e                	slli	a2,a2,0x1b
    80001320:	8e05                	sub	a2,a2,s1
    80001322:	85a6                	mv	a1,s1
    80001324:	8526                	mv	a0,s1
    80001326:	00000097          	auipc	ra,0x0
    8000132a:	f24080e7          	jalr	-220(ra) # 8000124a <kvmmap>
  kvmmap(TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    8000132e:	46a9                	li	a3,10
    80001330:	6605                	lui	a2,0x1
    80001332:	00006597          	auipc	a1,0x6
    80001336:	cce58593          	addi	a1,a1,-818 # 80007000 <_trampoline>
    8000133a:	04000537          	lui	a0,0x4000
    8000133e:	157d                	addi	a0,a0,-1
    80001340:	0532                	slli	a0,a0,0xc
    80001342:	00000097          	auipc	ra,0x0
    80001346:	f08080e7          	jalr	-248(ra) # 8000124a <kvmmap>
}
    8000134a:	60e2                	ld	ra,24(sp)
    8000134c:	6442                	ld	s0,16(sp)
    8000134e:	64a2                	ld	s1,8(sp)
    80001350:	6105                	addi	sp,sp,32
    80001352:	8082                	ret

0000000080001354 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. The mappings must exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80001354:	715d                	addi	sp,sp,-80
    80001356:	e486                	sd	ra,72(sp)
    80001358:	e0a2                	sd	s0,64(sp)
    8000135a:	fc26                	sd	s1,56(sp)
    8000135c:	f84a                	sd	s2,48(sp)
    8000135e:	f44e                	sd	s3,40(sp)
    80001360:	f052                	sd	s4,32(sp)
    80001362:	ec56                	sd	s5,24(sp)
    80001364:	e85a                	sd	s6,16(sp)
    80001366:	e45e                	sd	s7,8(sp)
    80001368:	0880                	addi	s0,sp,80
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    8000136a:	03459793          	slli	a5,a1,0x34
    8000136e:	e795                	bnez	a5,8000139a <uvmunmap+0x46>
    80001370:	8a2a                	mv	s4,a0
    80001372:	892e                	mv	s2,a1
    80001374:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001376:	0632                	slli	a2,a2,0xc
    80001378:	00b609b3          	add	s3,a2,a1
    if((pte = walk(pagetable, a, 0)) == 0)
      panic("uvmunmap: walk");
    if((*pte & PTE_V) == 0)
      panic("uvmunmap: not mapped");
    if(PTE_FLAGS(*pte) == PTE_V)
    8000137c:	4b85                	li	s7,1
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    8000137e:	6b05                	lui	s6,0x1
    80001380:	0735e863          	bltu	a1,s3,800013f0 <uvmunmap+0x9c>
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
  }
}
    80001384:	60a6                	ld	ra,72(sp)
    80001386:	6406                	ld	s0,64(sp)
    80001388:	74e2                	ld	s1,56(sp)
    8000138a:	7942                	ld	s2,48(sp)
    8000138c:	79a2                	ld	s3,40(sp)
    8000138e:	7a02                	ld	s4,32(sp)
    80001390:	6ae2                	ld	s5,24(sp)
    80001392:	6b42                	ld	s6,16(sp)
    80001394:	6ba2                	ld	s7,8(sp)
    80001396:	6161                	addi	sp,sp,80
    80001398:	8082                	ret
    panic("uvmunmap: not aligned");
    8000139a:	00007517          	auipc	a0,0x7
    8000139e:	d6e50513          	addi	a0,a0,-658 # 80008108 <digits+0xb0>
    800013a2:	fffff097          	auipc	ra,0xfffff
    800013a6:	1a6080e7          	jalr	422(ra) # 80000548 <panic>
      panic("uvmunmap: walk");
    800013aa:	00007517          	auipc	a0,0x7
    800013ae:	d7650513          	addi	a0,a0,-650 # 80008120 <digits+0xc8>
    800013b2:	fffff097          	auipc	ra,0xfffff
    800013b6:	196080e7          	jalr	406(ra) # 80000548 <panic>
      panic("uvmunmap: not mapped");
    800013ba:	00007517          	auipc	a0,0x7
    800013be:	d7650513          	addi	a0,a0,-650 # 80008130 <digits+0xd8>
    800013c2:	fffff097          	auipc	ra,0xfffff
    800013c6:	186080e7          	jalr	390(ra) # 80000548 <panic>
      panic("uvmunmap: not a leaf");
    800013ca:	00007517          	auipc	a0,0x7
    800013ce:	d7e50513          	addi	a0,a0,-642 # 80008148 <digits+0xf0>
    800013d2:	fffff097          	auipc	ra,0xfffff
    800013d6:	176080e7          	jalr	374(ra) # 80000548 <panic>
      uint64 pa = PTE2PA(*pte);
    800013da:	8129                	srli	a0,a0,0xa
      kfree((void*)pa);
    800013dc:	0532                	slli	a0,a0,0xc
    800013de:	fffff097          	auipc	ra,0xfffff
    800013e2:	6c4080e7          	jalr	1732(ra) # 80000aa2 <kfree>
    *pte = 0;
    800013e6:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800013ea:	995a                	add	s2,s2,s6
    800013ec:	f9397ce3          	bgeu	s2,s3,80001384 <uvmunmap+0x30>
    if((pte = walk(pagetable, a, 0)) == 0)
    800013f0:	4601                	li	a2,0
    800013f2:	85ca                	mv	a1,s2
    800013f4:	8552                	mv	a0,s4
    800013f6:	00000097          	auipc	ra,0x0
    800013fa:	c80080e7          	jalr	-896(ra) # 80001076 <walk>
    800013fe:	84aa                	mv	s1,a0
    80001400:	d54d                	beqz	a0,800013aa <uvmunmap+0x56>
    if((*pte & PTE_V) == 0)
    80001402:	6108                	ld	a0,0(a0)
    80001404:	00157793          	andi	a5,a0,1
    80001408:	dbcd                	beqz	a5,800013ba <uvmunmap+0x66>
    if(PTE_FLAGS(*pte) == PTE_V)
    8000140a:	3ff57793          	andi	a5,a0,1023
    8000140e:	fb778ee3          	beq	a5,s7,800013ca <uvmunmap+0x76>
    if(do_free){
    80001412:	fc0a8ae3          	beqz	s5,800013e6 <uvmunmap+0x92>
    80001416:	b7d1                	j	800013da <uvmunmap+0x86>

0000000080001418 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001418:	1101                	addi	sp,sp,-32
    8000141a:	ec06                	sd	ra,24(sp)
    8000141c:	e822                	sd	s0,16(sp)
    8000141e:	e426                	sd	s1,8(sp)
    80001420:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    80001422:	fffff097          	auipc	ra,0xfffff
    80001426:	77c080e7          	jalr	1916(ra) # 80000b9e <kalloc>
    8000142a:	84aa                	mv	s1,a0
  if(pagetable == 0)
    8000142c:	c519                	beqz	a0,8000143a <uvmcreate+0x22>
    return 0;
  memset(pagetable, 0, PGSIZE);
    8000142e:	6605                	lui	a2,0x1
    80001430:	4581                	li	a1,0
    80001432:	00000097          	auipc	ra,0x0
    80001436:	958080e7          	jalr	-1704(ra) # 80000d8a <memset>
  return pagetable;
}
    8000143a:	8526                	mv	a0,s1
    8000143c:	60e2                	ld	ra,24(sp)
    8000143e:	6442                	ld	s0,16(sp)
    80001440:	64a2                	ld	s1,8(sp)
    80001442:	6105                	addi	sp,sp,32
    80001444:	8082                	ret

0000000080001446 <uvminit>:
// Load the user initcode into address 0 of pagetable,
// for the very first process.
// sz must be less than a page.
void
uvminit(pagetable_t pagetable, uchar *src, uint sz)
{
    80001446:	7179                	addi	sp,sp,-48
    80001448:	f406                	sd	ra,40(sp)
    8000144a:	f022                	sd	s0,32(sp)
    8000144c:	ec26                	sd	s1,24(sp)
    8000144e:	e84a                	sd	s2,16(sp)
    80001450:	e44e                	sd	s3,8(sp)
    80001452:	e052                	sd	s4,0(sp)
    80001454:	1800                	addi	s0,sp,48
  char *mem;

  if(sz >= PGSIZE)
    80001456:	6785                	lui	a5,0x1
    80001458:	04f67863          	bgeu	a2,a5,800014a8 <uvminit+0x62>
    8000145c:	8a2a                	mv	s4,a0
    8000145e:	89ae                	mv	s3,a1
    80001460:	84b2                	mv	s1,a2
    panic("inituvm: more than a page");
  mem = kalloc();
    80001462:	fffff097          	auipc	ra,0xfffff
    80001466:	73c080e7          	jalr	1852(ra) # 80000b9e <kalloc>
    8000146a:	892a                	mv	s2,a0
  memset(mem, 0, PGSIZE);
    8000146c:	6605                	lui	a2,0x1
    8000146e:	4581                	li	a1,0
    80001470:	00000097          	auipc	ra,0x0
    80001474:	91a080e7          	jalr	-1766(ra) # 80000d8a <memset>
  mappages(pagetable, 0, PGSIZE, (uint64)mem, PTE_W|PTE_R|PTE_X|PTE_U);
    80001478:	4779                	li	a4,30
    8000147a:	86ca                	mv	a3,s2
    8000147c:	6605                	lui	a2,0x1
    8000147e:	4581                	li	a1,0
    80001480:	8552                	mv	a0,s4
    80001482:	00000097          	auipc	ra,0x0
    80001486:	d3a080e7          	jalr	-710(ra) # 800011bc <mappages>
  memmove(mem, src, sz);
    8000148a:	8626                	mv	a2,s1
    8000148c:	85ce                	mv	a1,s3
    8000148e:	854a                	mv	a0,s2
    80001490:	00000097          	auipc	ra,0x0
    80001494:	95a080e7          	jalr	-1702(ra) # 80000dea <memmove>
}
    80001498:	70a2                	ld	ra,40(sp)
    8000149a:	7402                	ld	s0,32(sp)
    8000149c:	64e2                	ld	s1,24(sp)
    8000149e:	6942                	ld	s2,16(sp)
    800014a0:	69a2                	ld	s3,8(sp)
    800014a2:	6a02                	ld	s4,0(sp)
    800014a4:	6145                	addi	sp,sp,48
    800014a6:	8082                	ret
    panic("inituvm: more than a page");
    800014a8:	00007517          	auipc	a0,0x7
    800014ac:	cb850513          	addi	a0,a0,-840 # 80008160 <digits+0x108>
    800014b0:	fffff097          	auipc	ra,0xfffff
    800014b4:	098080e7          	jalr	152(ra) # 80000548 <panic>

00000000800014b8 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800014b8:	1101                	addi	sp,sp,-32
    800014ba:	ec06                	sd	ra,24(sp)
    800014bc:	e822                	sd	s0,16(sp)
    800014be:	e426                	sd	s1,8(sp)
    800014c0:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    800014c2:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    800014c4:	00b67d63          	bgeu	a2,a1,800014de <uvmdealloc+0x26>
    800014c8:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    800014ca:	6785                	lui	a5,0x1
    800014cc:	17fd                	addi	a5,a5,-1
    800014ce:	00f60733          	add	a4,a2,a5
    800014d2:	767d                	lui	a2,0xfffff
    800014d4:	8f71                	and	a4,a4,a2
    800014d6:	97ae                	add	a5,a5,a1
    800014d8:	8ff1                	and	a5,a5,a2
    800014da:	00f76863          	bltu	a4,a5,800014ea <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800014de:	8526                	mv	a0,s1
    800014e0:	60e2                	ld	ra,24(sp)
    800014e2:	6442                	ld	s0,16(sp)
    800014e4:	64a2                	ld	s1,8(sp)
    800014e6:	6105                	addi	sp,sp,32
    800014e8:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    800014ea:	8f99                	sub	a5,a5,a4
    800014ec:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    800014ee:	4685                	li	a3,1
    800014f0:	0007861b          	sext.w	a2,a5
    800014f4:	85ba                	mv	a1,a4
    800014f6:	00000097          	auipc	ra,0x0
    800014fa:	e5e080e7          	jalr	-418(ra) # 80001354 <uvmunmap>
    800014fe:	b7c5                	j	800014de <uvmdealloc+0x26>

0000000080001500 <uvmalloc>:
  if(newsz < oldsz)
    80001500:	0ab66163          	bltu	a2,a1,800015a2 <uvmalloc+0xa2>
{
    80001504:	7139                	addi	sp,sp,-64
    80001506:	fc06                	sd	ra,56(sp)
    80001508:	f822                	sd	s0,48(sp)
    8000150a:	f426                	sd	s1,40(sp)
    8000150c:	f04a                	sd	s2,32(sp)
    8000150e:	ec4e                	sd	s3,24(sp)
    80001510:	e852                	sd	s4,16(sp)
    80001512:	e456                	sd	s5,8(sp)
    80001514:	0080                	addi	s0,sp,64
    80001516:	8aaa                	mv	s5,a0
    80001518:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    8000151a:	6985                	lui	s3,0x1
    8000151c:	19fd                	addi	s3,s3,-1
    8000151e:	95ce                	add	a1,a1,s3
    80001520:	79fd                	lui	s3,0xfffff
    80001522:	0135f9b3          	and	s3,a1,s3
  for(a = oldsz; a < newsz; a += PGSIZE){
    80001526:	08c9f063          	bgeu	s3,a2,800015a6 <uvmalloc+0xa6>
    8000152a:	894e                	mv	s2,s3
    mem = kalloc();
    8000152c:	fffff097          	auipc	ra,0xfffff
    80001530:	672080e7          	jalr	1650(ra) # 80000b9e <kalloc>
    80001534:	84aa                	mv	s1,a0
    if(mem == 0){
    80001536:	c51d                	beqz	a0,80001564 <uvmalloc+0x64>
    memset(mem, 0, PGSIZE);
    80001538:	6605                	lui	a2,0x1
    8000153a:	4581                	li	a1,0
    8000153c:	00000097          	auipc	ra,0x0
    80001540:	84e080e7          	jalr	-1970(ra) # 80000d8a <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_W|PTE_X|PTE_R|PTE_U) != 0){
    80001544:	4779                	li	a4,30
    80001546:	86a6                	mv	a3,s1
    80001548:	6605                	lui	a2,0x1
    8000154a:	85ca                	mv	a1,s2
    8000154c:	8556                	mv	a0,s5
    8000154e:	00000097          	auipc	ra,0x0
    80001552:	c6e080e7          	jalr	-914(ra) # 800011bc <mappages>
    80001556:	e905                	bnez	a0,80001586 <uvmalloc+0x86>
  for(a = oldsz; a < newsz; a += PGSIZE){
    80001558:	6785                	lui	a5,0x1
    8000155a:	993e                	add	s2,s2,a5
    8000155c:	fd4968e3          	bltu	s2,s4,8000152c <uvmalloc+0x2c>
  return newsz;
    80001560:	8552                	mv	a0,s4
    80001562:	a809                	j	80001574 <uvmalloc+0x74>
      uvmdealloc(pagetable, a, oldsz);
    80001564:	864e                	mv	a2,s3
    80001566:	85ca                	mv	a1,s2
    80001568:	8556                	mv	a0,s5
    8000156a:	00000097          	auipc	ra,0x0
    8000156e:	f4e080e7          	jalr	-178(ra) # 800014b8 <uvmdealloc>
      return 0;
    80001572:	4501                	li	a0,0
}
    80001574:	70e2                	ld	ra,56(sp)
    80001576:	7442                	ld	s0,48(sp)
    80001578:	74a2                	ld	s1,40(sp)
    8000157a:	7902                	ld	s2,32(sp)
    8000157c:	69e2                	ld	s3,24(sp)
    8000157e:	6a42                	ld	s4,16(sp)
    80001580:	6aa2                	ld	s5,8(sp)
    80001582:	6121                	addi	sp,sp,64
    80001584:	8082                	ret
      kfree(mem);
    80001586:	8526                	mv	a0,s1
    80001588:	fffff097          	auipc	ra,0xfffff
    8000158c:	51a080e7          	jalr	1306(ra) # 80000aa2 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001590:	864e                	mv	a2,s3
    80001592:	85ca                	mv	a1,s2
    80001594:	8556                	mv	a0,s5
    80001596:	00000097          	auipc	ra,0x0
    8000159a:	f22080e7          	jalr	-222(ra) # 800014b8 <uvmdealloc>
      return 0;
    8000159e:	4501                	li	a0,0
    800015a0:	bfd1                	j	80001574 <uvmalloc+0x74>
    return oldsz;
    800015a2:	852e                	mv	a0,a1
}
    800015a4:	8082                	ret
  return newsz;
    800015a6:	8532                	mv	a0,a2
    800015a8:	b7f1                	j	80001574 <uvmalloc+0x74>

00000000800015aa <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    800015aa:	7179                	addi	sp,sp,-48
    800015ac:	f406                	sd	ra,40(sp)
    800015ae:	f022                	sd	s0,32(sp)
    800015b0:	ec26                	sd	s1,24(sp)
    800015b2:	e84a                	sd	s2,16(sp)
    800015b4:	e44e                	sd	s3,8(sp)
    800015b6:	e052                	sd	s4,0(sp)
    800015b8:	1800                	addi	s0,sp,48
    800015ba:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    800015bc:	84aa                	mv	s1,a0
    800015be:	6905                	lui	s2,0x1
    800015c0:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800015c2:	4985                	li	s3,1
    800015c4:	a821                	j	800015dc <freewalk+0x32>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    800015c6:	8129                	srli	a0,a0,0xa
      freewalk((pagetable_t)child);
    800015c8:	0532                	slli	a0,a0,0xc
    800015ca:	00000097          	auipc	ra,0x0
    800015ce:	fe0080e7          	jalr	-32(ra) # 800015aa <freewalk>
      pagetable[i] = 0;
    800015d2:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    800015d6:	04a1                	addi	s1,s1,8
    800015d8:	03248163          	beq	s1,s2,800015fa <freewalk+0x50>
    pte_t pte = pagetable[i];
    800015dc:	6088                	ld	a0,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800015de:	00f57793          	andi	a5,a0,15
    800015e2:	ff3782e3          	beq	a5,s3,800015c6 <freewalk+0x1c>
    } else if(pte & PTE_V){
    800015e6:	8905                	andi	a0,a0,1
    800015e8:	d57d                	beqz	a0,800015d6 <freewalk+0x2c>
      panic("freewalk: leaf");
    800015ea:	00007517          	auipc	a0,0x7
    800015ee:	b9650513          	addi	a0,a0,-1130 # 80008180 <digits+0x128>
    800015f2:	fffff097          	auipc	ra,0xfffff
    800015f6:	f56080e7          	jalr	-170(ra) # 80000548 <panic>
    }
  }
  kfree((void*)pagetable);
    800015fa:	8552                	mv	a0,s4
    800015fc:	fffff097          	auipc	ra,0xfffff
    80001600:	4a6080e7          	jalr	1190(ra) # 80000aa2 <kfree>
}
    80001604:	70a2                	ld	ra,40(sp)
    80001606:	7402                	ld	s0,32(sp)
    80001608:	64e2                	ld	s1,24(sp)
    8000160a:	6942                	ld	s2,16(sp)
    8000160c:	69a2                	ld	s3,8(sp)
    8000160e:	6a02                	ld	s4,0(sp)
    80001610:	6145                	addi	sp,sp,48
    80001612:	8082                	ret

0000000080001614 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    80001614:	1101                	addi	sp,sp,-32
    80001616:	ec06                	sd	ra,24(sp)
    80001618:	e822                	sd	s0,16(sp)
    8000161a:	e426                	sd	s1,8(sp)
    8000161c:	1000                	addi	s0,sp,32
    8000161e:	84aa                	mv	s1,a0
  if(sz > 0)
    80001620:	e999                	bnez	a1,80001636 <uvmfree+0x22>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    80001622:	8526                	mv	a0,s1
    80001624:	00000097          	auipc	ra,0x0
    80001628:	f86080e7          	jalr	-122(ra) # 800015aa <freewalk>
}
    8000162c:	60e2                	ld	ra,24(sp)
    8000162e:	6442                	ld	s0,16(sp)
    80001630:	64a2                	ld	s1,8(sp)
    80001632:	6105                	addi	sp,sp,32
    80001634:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    80001636:	6605                	lui	a2,0x1
    80001638:	167d                	addi	a2,a2,-1
    8000163a:	962e                	add	a2,a2,a1
    8000163c:	4685                	li	a3,1
    8000163e:	8231                	srli	a2,a2,0xc
    80001640:	4581                	li	a1,0
    80001642:	00000097          	auipc	ra,0x0
    80001646:	d12080e7          	jalr	-750(ra) # 80001354 <uvmunmap>
    8000164a:	bfe1                	j	80001622 <uvmfree+0xe>

000000008000164c <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    8000164c:	c679                	beqz	a2,8000171a <uvmcopy+0xce>
{
    8000164e:	715d                	addi	sp,sp,-80
    80001650:	e486                	sd	ra,72(sp)
    80001652:	e0a2                	sd	s0,64(sp)
    80001654:	fc26                	sd	s1,56(sp)
    80001656:	f84a                	sd	s2,48(sp)
    80001658:	f44e                	sd	s3,40(sp)
    8000165a:	f052                	sd	s4,32(sp)
    8000165c:	ec56                	sd	s5,24(sp)
    8000165e:	e85a                	sd	s6,16(sp)
    80001660:	e45e                	sd	s7,8(sp)
    80001662:	0880                	addi	s0,sp,80
    80001664:	8b2a                	mv	s6,a0
    80001666:	8aae                	mv	s5,a1
    80001668:	8a32                	mv	s4,a2
  for(i = 0; i < sz; i += PGSIZE){
    8000166a:	4981                	li	s3,0
    if((pte = walk(old, i, 0)) == 0)
    8000166c:	4601                	li	a2,0
    8000166e:	85ce                	mv	a1,s3
    80001670:	855a                	mv	a0,s6
    80001672:	00000097          	auipc	ra,0x0
    80001676:	a04080e7          	jalr	-1532(ra) # 80001076 <walk>
    8000167a:	c531                	beqz	a0,800016c6 <uvmcopy+0x7a>
      panic("uvmcopy: pte should exist");
    if((*pte & PTE_V) == 0)
    8000167c:	6118                	ld	a4,0(a0)
    8000167e:	00177793          	andi	a5,a4,1
    80001682:	cbb1                	beqz	a5,800016d6 <uvmcopy+0x8a>
      panic("uvmcopy: page not present");
    pa = PTE2PA(*pte);
    80001684:	00a75593          	srli	a1,a4,0xa
    80001688:	00c59b93          	slli	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    8000168c:	3ff77493          	andi	s1,a4,1023
    if((mem = kalloc()) == 0)
    80001690:	fffff097          	auipc	ra,0xfffff
    80001694:	50e080e7          	jalr	1294(ra) # 80000b9e <kalloc>
    80001698:	892a                	mv	s2,a0
    8000169a:	c939                	beqz	a0,800016f0 <uvmcopy+0xa4>
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    8000169c:	6605                	lui	a2,0x1
    8000169e:	85de                	mv	a1,s7
    800016a0:	fffff097          	auipc	ra,0xfffff
    800016a4:	74a080e7          	jalr	1866(ra) # 80000dea <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    800016a8:	8726                	mv	a4,s1
    800016aa:	86ca                	mv	a3,s2
    800016ac:	6605                	lui	a2,0x1
    800016ae:	85ce                	mv	a1,s3
    800016b0:	8556                	mv	a0,s5
    800016b2:	00000097          	auipc	ra,0x0
    800016b6:	b0a080e7          	jalr	-1270(ra) # 800011bc <mappages>
    800016ba:	e515                	bnez	a0,800016e6 <uvmcopy+0x9a>
  for(i = 0; i < sz; i += PGSIZE){
    800016bc:	6785                	lui	a5,0x1
    800016be:	99be                	add	s3,s3,a5
    800016c0:	fb49e6e3          	bltu	s3,s4,8000166c <uvmcopy+0x20>
    800016c4:	a081                	j	80001704 <uvmcopy+0xb8>
      panic("uvmcopy: pte should exist");
    800016c6:	00007517          	auipc	a0,0x7
    800016ca:	aca50513          	addi	a0,a0,-1334 # 80008190 <digits+0x138>
    800016ce:	fffff097          	auipc	ra,0xfffff
    800016d2:	e7a080e7          	jalr	-390(ra) # 80000548 <panic>
      panic("uvmcopy: page not present");
    800016d6:	00007517          	auipc	a0,0x7
    800016da:	ada50513          	addi	a0,a0,-1318 # 800081b0 <digits+0x158>
    800016de:	fffff097          	auipc	ra,0xfffff
    800016e2:	e6a080e7          	jalr	-406(ra) # 80000548 <panic>
      kfree(mem);
    800016e6:	854a                	mv	a0,s2
    800016e8:	fffff097          	auipc	ra,0xfffff
    800016ec:	3ba080e7          	jalr	954(ra) # 80000aa2 <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    800016f0:	4685                	li	a3,1
    800016f2:	00c9d613          	srli	a2,s3,0xc
    800016f6:	4581                	li	a1,0
    800016f8:	8556                	mv	a0,s5
    800016fa:	00000097          	auipc	ra,0x0
    800016fe:	c5a080e7          	jalr	-934(ra) # 80001354 <uvmunmap>
  return -1;
    80001702:	557d                	li	a0,-1
}
    80001704:	60a6                	ld	ra,72(sp)
    80001706:	6406                	ld	s0,64(sp)
    80001708:	74e2                	ld	s1,56(sp)
    8000170a:	7942                	ld	s2,48(sp)
    8000170c:	79a2                	ld	s3,40(sp)
    8000170e:	7a02                	ld	s4,32(sp)
    80001710:	6ae2                	ld	s5,24(sp)
    80001712:	6b42                	ld	s6,16(sp)
    80001714:	6ba2                	ld	s7,8(sp)
    80001716:	6161                	addi	sp,sp,80
    80001718:	8082                	ret
  return 0;
    8000171a:	4501                	li	a0,0
}
    8000171c:	8082                	ret

000000008000171e <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    8000171e:	1141                	addi	sp,sp,-16
    80001720:	e406                	sd	ra,8(sp)
    80001722:	e022                	sd	s0,0(sp)
    80001724:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    80001726:	4601                	li	a2,0
    80001728:	00000097          	auipc	ra,0x0
    8000172c:	94e080e7          	jalr	-1714(ra) # 80001076 <walk>
  if(pte == 0)
    80001730:	c901                	beqz	a0,80001740 <uvmclear+0x22>
    panic("uvmclear");
  *pte &= ~PTE_U;
    80001732:	611c                	ld	a5,0(a0)
    80001734:	9bbd                	andi	a5,a5,-17
    80001736:	e11c                	sd	a5,0(a0)
}
    80001738:	60a2                	ld	ra,8(sp)
    8000173a:	6402                	ld	s0,0(sp)
    8000173c:	0141                	addi	sp,sp,16
    8000173e:	8082                	ret
    panic("uvmclear");
    80001740:	00007517          	auipc	a0,0x7
    80001744:	a9050513          	addi	a0,a0,-1392 # 800081d0 <digits+0x178>
    80001748:	fffff097          	auipc	ra,0xfffff
    8000174c:	e00080e7          	jalr	-512(ra) # 80000548 <panic>

0000000080001750 <copyout>:
int
copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    80001750:	c6bd                	beqz	a3,800017be <copyout+0x6e>
{
    80001752:	715d                	addi	sp,sp,-80
    80001754:	e486                	sd	ra,72(sp)
    80001756:	e0a2                	sd	s0,64(sp)
    80001758:	fc26                	sd	s1,56(sp)
    8000175a:	f84a                	sd	s2,48(sp)
    8000175c:	f44e                	sd	s3,40(sp)
    8000175e:	f052                	sd	s4,32(sp)
    80001760:	ec56                	sd	s5,24(sp)
    80001762:	e85a                	sd	s6,16(sp)
    80001764:	e45e                	sd	s7,8(sp)
    80001766:	e062                	sd	s8,0(sp)
    80001768:	0880                	addi	s0,sp,80
    8000176a:	8b2a                	mv	s6,a0
    8000176c:	8c2e                	mv	s8,a1
    8000176e:	8a32                	mv	s4,a2
    80001770:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(dstva);
    80001772:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (dstva - va0);
    80001774:	6a85                	lui	s5,0x1
    80001776:	a015                	j	8000179a <copyout+0x4a>
    if(n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80001778:	9562                	add	a0,a0,s8
    8000177a:	0004861b          	sext.w	a2,s1
    8000177e:	85d2                	mv	a1,s4
    80001780:	41250533          	sub	a0,a0,s2
    80001784:	fffff097          	auipc	ra,0xfffff
    80001788:	666080e7          	jalr	1638(ra) # 80000dea <memmove>

    len -= n;
    8000178c:	409989b3          	sub	s3,s3,s1
    src += n;
    80001790:	9a26                	add	s4,s4,s1
    dstva = va0 + PGSIZE;
    80001792:	01590c33          	add	s8,s2,s5
  while(len > 0){
    80001796:	02098263          	beqz	s3,800017ba <copyout+0x6a>
    va0 = PGROUNDDOWN(dstva);
    8000179a:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    8000179e:	85ca                	mv	a1,s2
    800017a0:	855a                	mv	a0,s6
    800017a2:	00000097          	auipc	ra,0x0
    800017a6:	97a080e7          	jalr	-1670(ra) # 8000111c <walkaddr>
    if(pa0 == 0)
    800017aa:	cd01                	beqz	a0,800017c2 <copyout+0x72>
    n = PGSIZE - (dstva - va0);
    800017ac:	418904b3          	sub	s1,s2,s8
    800017b0:	94d6                	add	s1,s1,s5
    if(n > len)
    800017b2:	fc99f3e3          	bgeu	s3,s1,80001778 <copyout+0x28>
    800017b6:	84ce                	mv	s1,s3
    800017b8:	b7c1                	j	80001778 <copyout+0x28>
  }
  return 0;
    800017ba:	4501                	li	a0,0
    800017bc:	a021                	j	800017c4 <copyout+0x74>
    800017be:	4501                	li	a0,0
}
    800017c0:	8082                	ret
      return -1;
    800017c2:	557d                	li	a0,-1
}
    800017c4:	60a6                	ld	ra,72(sp)
    800017c6:	6406                	ld	s0,64(sp)
    800017c8:	74e2                	ld	s1,56(sp)
    800017ca:	7942                	ld	s2,48(sp)
    800017cc:	79a2                	ld	s3,40(sp)
    800017ce:	7a02                	ld	s4,32(sp)
    800017d0:	6ae2                	ld	s5,24(sp)
    800017d2:	6b42                	ld	s6,16(sp)
    800017d4:	6ba2                	ld	s7,8(sp)
    800017d6:	6c02                	ld	s8,0(sp)
    800017d8:	6161                	addi	sp,sp,80
    800017da:	8082                	ret

00000000800017dc <copyin>:
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    800017dc:	c6bd                	beqz	a3,8000184a <copyin+0x6e>
{
    800017de:	715d                	addi	sp,sp,-80
    800017e0:	e486                	sd	ra,72(sp)
    800017e2:	e0a2                	sd	s0,64(sp)
    800017e4:	fc26                	sd	s1,56(sp)
    800017e6:	f84a                	sd	s2,48(sp)
    800017e8:	f44e                	sd	s3,40(sp)
    800017ea:	f052                	sd	s4,32(sp)
    800017ec:	ec56                	sd	s5,24(sp)
    800017ee:	e85a                	sd	s6,16(sp)
    800017f0:	e45e                	sd	s7,8(sp)
    800017f2:	e062                	sd	s8,0(sp)
    800017f4:	0880                	addi	s0,sp,80
    800017f6:	8b2a                	mv	s6,a0
    800017f8:	8a2e                	mv	s4,a1
    800017fa:	8c32                	mv	s8,a2
    800017fc:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    800017fe:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    80001800:	6a85                	lui	s5,0x1
    80001802:	a015                	j	80001826 <copyin+0x4a>
    if(n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001804:	9562                	add	a0,a0,s8
    80001806:	0004861b          	sext.w	a2,s1
    8000180a:	412505b3          	sub	a1,a0,s2
    8000180e:	8552                	mv	a0,s4
    80001810:	fffff097          	auipc	ra,0xfffff
    80001814:	5da080e7          	jalr	1498(ra) # 80000dea <memmove>

    len -= n;
    80001818:	409989b3          	sub	s3,s3,s1
    dst += n;
    8000181c:	9a26                	add	s4,s4,s1
    srcva = va0 + PGSIZE;
    8000181e:	01590c33          	add	s8,s2,s5
  while(len > 0){
    80001822:	02098263          	beqz	s3,80001846 <copyin+0x6a>
    va0 = PGROUNDDOWN(srcva);
    80001826:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    8000182a:	85ca                	mv	a1,s2
    8000182c:	855a                	mv	a0,s6
    8000182e:	00000097          	auipc	ra,0x0
    80001832:	8ee080e7          	jalr	-1810(ra) # 8000111c <walkaddr>
    if(pa0 == 0)
    80001836:	cd01                	beqz	a0,8000184e <copyin+0x72>
    n = PGSIZE - (srcva - va0);
    80001838:	418904b3          	sub	s1,s2,s8
    8000183c:	94d6                	add	s1,s1,s5
    if(n > len)
    8000183e:	fc99f3e3          	bgeu	s3,s1,80001804 <copyin+0x28>
    80001842:	84ce                	mv	s1,s3
    80001844:	b7c1                	j	80001804 <copyin+0x28>
  }
  return 0;
    80001846:	4501                	li	a0,0
    80001848:	a021                	j	80001850 <copyin+0x74>
    8000184a:	4501                	li	a0,0
}
    8000184c:	8082                	ret
      return -1;
    8000184e:	557d                	li	a0,-1
}
    80001850:	60a6                	ld	ra,72(sp)
    80001852:	6406                	ld	s0,64(sp)
    80001854:	74e2                	ld	s1,56(sp)
    80001856:	7942                	ld	s2,48(sp)
    80001858:	79a2                	ld	s3,40(sp)
    8000185a:	7a02                	ld	s4,32(sp)
    8000185c:	6ae2                	ld	s5,24(sp)
    8000185e:	6b42                	ld	s6,16(sp)
    80001860:	6ba2                	ld	s7,8(sp)
    80001862:	6c02                	ld	s8,0(sp)
    80001864:	6161                	addi	sp,sp,80
    80001866:	8082                	ret

0000000080001868 <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    80001868:	c6c5                	beqz	a3,80001910 <copyinstr+0xa8>
{
    8000186a:	715d                	addi	sp,sp,-80
    8000186c:	e486                	sd	ra,72(sp)
    8000186e:	e0a2                	sd	s0,64(sp)
    80001870:	fc26                	sd	s1,56(sp)
    80001872:	f84a                	sd	s2,48(sp)
    80001874:	f44e                	sd	s3,40(sp)
    80001876:	f052                	sd	s4,32(sp)
    80001878:	ec56                	sd	s5,24(sp)
    8000187a:	e85a                	sd	s6,16(sp)
    8000187c:	e45e                	sd	s7,8(sp)
    8000187e:	0880                	addi	s0,sp,80
    80001880:	8a2a                	mv	s4,a0
    80001882:	8b2e                	mv	s6,a1
    80001884:	8bb2                	mv	s7,a2
    80001886:	84b6                	mv	s1,a3
    va0 = PGROUNDDOWN(srcva);
    80001888:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    8000188a:	6985                	lui	s3,0x1
    8000188c:	a035                	j	800018b8 <copyinstr+0x50>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    8000188e:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    80001892:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    80001894:	0017b793          	seqz	a5,a5
    80001898:	40f00533          	neg	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    8000189c:	60a6                	ld	ra,72(sp)
    8000189e:	6406                	ld	s0,64(sp)
    800018a0:	74e2                	ld	s1,56(sp)
    800018a2:	7942                	ld	s2,48(sp)
    800018a4:	79a2                	ld	s3,40(sp)
    800018a6:	7a02                	ld	s4,32(sp)
    800018a8:	6ae2                	ld	s5,24(sp)
    800018aa:	6b42                	ld	s6,16(sp)
    800018ac:	6ba2                	ld	s7,8(sp)
    800018ae:	6161                	addi	sp,sp,80
    800018b0:	8082                	ret
    srcva = va0 + PGSIZE;
    800018b2:	01390bb3          	add	s7,s2,s3
  while(got_null == 0 && max > 0){
    800018b6:	c8a9                	beqz	s1,80001908 <copyinstr+0xa0>
    va0 = PGROUNDDOWN(srcva);
    800018b8:	015bf933          	and	s2,s7,s5
    pa0 = walkaddr(pagetable, va0);
    800018bc:	85ca                	mv	a1,s2
    800018be:	8552                	mv	a0,s4
    800018c0:	00000097          	auipc	ra,0x0
    800018c4:	85c080e7          	jalr	-1956(ra) # 8000111c <walkaddr>
    if(pa0 == 0)
    800018c8:	c131                	beqz	a0,8000190c <copyinstr+0xa4>
    n = PGSIZE - (srcva - va0);
    800018ca:	41790833          	sub	a6,s2,s7
    800018ce:	984e                	add	a6,a6,s3
    if(n > max)
    800018d0:	0104f363          	bgeu	s1,a6,800018d6 <copyinstr+0x6e>
    800018d4:	8826                	mv	a6,s1
    char *p = (char *) (pa0 + (srcva - va0));
    800018d6:	955e                	add	a0,a0,s7
    800018d8:	41250533          	sub	a0,a0,s2
    while(n > 0){
    800018dc:	fc080be3          	beqz	a6,800018b2 <copyinstr+0x4a>
    800018e0:	985a                	add	a6,a6,s6
    800018e2:	87da                	mv	a5,s6
      if(*p == '\0'){
    800018e4:	41650633          	sub	a2,a0,s6
    800018e8:	14fd                	addi	s1,s1,-1
    800018ea:	9b26                	add	s6,s6,s1
    800018ec:	00f60733          	add	a4,a2,a5
    800018f0:	00074703          	lbu	a4,0(a4) # fffffffffffff000 <end+0xffffffff7ffd8000>
    800018f4:	df49                	beqz	a4,8000188e <copyinstr+0x26>
        *dst = *p;
    800018f6:	00e78023          	sb	a4,0(a5)
      --max;
    800018fa:	40fb04b3          	sub	s1,s6,a5
      dst++;
    800018fe:	0785                	addi	a5,a5,1
    while(n > 0){
    80001900:	ff0796e3          	bne	a5,a6,800018ec <copyinstr+0x84>
      dst++;
    80001904:	8b42                	mv	s6,a6
    80001906:	b775                	j	800018b2 <copyinstr+0x4a>
    80001908:	4781                	li	a5,0
    8000190a:	b769                	j	80001894 <copyinstr+0x2c>
      return -1;
    8000190c:	557d                	li	a0,-1
    8000190e:	b779                	j	8000189c <copyinstr+0x34>
  int got_null = 0;
    80001910:	4781                	li	a5,0
  if(got_null){
    80001912:	0017b793          	seqz	a5,a5
    80001916:	40f00533          	neg	a0,a5
}
    8000191a:	8082                	ret

000000008000191c <wakeup1>:

// Wake up p if it is sleeping in wait(); used by exit().
// Caller must hold p->lock.
static void
wakeup1(struct proc *p)
{
    8000191c:	1101                	addi	sp,sp,-32
    8000191e:	ec06                	sd	ra,24(sp)
    80001920:	e822                	sd	s0,16(sp)
    80001922:	e426                	sd	s1,8(sp)
    80001924:	1000                	addi	s0,sp,32
    80001926:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001928:	fffff097          	auipc	ra,0xfffff
    8000192c:	2ec080e7          	jalr	748(ra) # 80000c14 <holding>
    80001930:	c909                	beqz	a0,80001942 <wakeup1+0x26>
    panic("wakeup1");
  if(p->chan == p && p->state == SLEEPING) {
    80001932:	749c                	ld	a5,40(s1)
    80001934:	00978f63          	beq	a5,s1,80001952 <wakeup1+0x36>
    p->state = RUNNABLE;
  }
}
    80001938:	60e2                	ld	ra,24(sp)
    8000193a:	6442                	ld	s0,16(sp)
    8000193c:	64a2                	ld	s1,8(sp)
    8000193e:	6105                	addi	sp,sp,32
    80001940:	8082                	ret
    panic("wakeup1");
    80001942:	00007517          	auipc	a0,0x7
    80001946:	89e50513          	addi	a0,a0,-1890 # 800081e0 <digits+0x188>
    8000194a:	fffff097          	auipc	ra,0xfffff
    8000194e:	bfe080e7          	jalr	-1026(ra) # 80000548 <panic>
  if(p->chan == p && p->state == SLEEPING) {
    80001952:	4c98                	lw	a4,24(s1)
    80001954:	4785                	li	a5,1
    80001956:	fef711e3          	bne	a4,a5,80001938 <wakeup1+0x1c>
    p->state = RUNNABLE;
    8000195a:	4789                	li	a5,2
    8000195c:	cc9c                	sw	a5,24(s1)
}
    8000195e:	bfe9                	j	80001938 <wakeup1+0x1c>

0000000080001960 <procinit>:
{
    80001960:	715d                	addi	sp,sp,-80
    80001962:	e486                	sd	ra,72(sp)
    80001964:	e0a2                	sd	s0,64(sp)
    80001966:	fc26                	sd	s1,56(sp)
    80001968:	f84a                	sd	s2,48(sp)
    8000196a:	f44e                	sd	s3,40(sp)
    8000196c:	f052                	sd	s4,32(sp)
    8000196e:	ec56                	sd	s5,24(sp)
    80001970:	e85a                	sd	s6,16(sp)
    80001972:	e45e                	sd	s7,8(sp)
    80001974:	0880                	addi	s0,sp,80
  initlock(&pid_lock, "nextpid");
    80001976:	00007597          	auipc	a1,0x7
    8000197a:	87258593          	addi	a1,a1,-1934 # 800081e8 <digits+0x190>
    8000197e:	00010517          	auipc	a0,0x10
    80001982:	fd250513          	addi	a0,a0,-46 # 80011950 <pid_lock>
    80001986:	fffff097          	auipc	ra,0xfffff
    8000198a:	278080e7          	jalr	632(ra) # 80000bfe <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    8000198e:	00010917          	auipc	s2,0x10
    80001992:	3da90913          	addi	s2,s2,986 # 80011d68 <proc>
      initlock(&p->lock, "proc");
    80001996:	00007b97          	auipc	s7,0x7
    8000199a:	85ab8b93          	addi	s7,s7,-1958 # 800081f0 <digits+0x198>
      uint64 va = KSTACK((int) (p - proc));
    8000199e:	8b4a                	mv	s6,s2
    800019a0:	00006a97          	auipc	s5,0x6
    800019a4:	660a8a93          	addi	s5,s5,1632 # 80008000 <etext>
    800019a8:	040009b7          	lui	s3,0x4000
    800019ac:	19fd                	addi	s3,s3,-1
    800019ae:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    800019b0:	00016a17          	auipc	s4,0x16
    800019b4:	5b8a0a13          	addi	s4,s4,1464 # 80017f68 <tickslock>
      initlock(&p->lock, "proc");
    800019b8:	85de                	mv	a1,s7
    800019ba:	854a                	mv	a0,s2
    800019bc:	fffff097          	auipc	ra,0xfffff
    800019c0:	242080e7          	jalr	578(ra) # 80000bfe <initlock>
      char *pa = kalloc();
    800019c4:	fffff097          	auipc	ra,0xfffff
    800019c8:	1da080e7          	jalr	474(ra) # 80000b9e <kalloc>
    800019cc:	85aa                	mv	a1,a0
      if(pa == 0)
    800019ce:	c929                	beqz	a0,80001a20 <procinit+0xc0>
      uint64 va = KSTACK((int) (p - proc));
    800019d0:	416904b3          	sub	s1,s2,s6
    800019d4:	848d                	srai	s1,s1,0x3
    800019d6:	000ab783          	ld	a5,0(s5)
    800019da:	02f484b3          	mul	s1,s1,a5
    800019de:	2485                	addiw	s1,s1,1
    800019e0:	00d4949b          	slliw	s1,s1,0xd
    800019e4:	409984b3          	sub	s1,s3,s1
      kvmmap(va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    800019e8:	4699                	li	a3,6
    800019ea:	6605                	lui	a2,0x1
    800019ec:	8526                	mv	a0,s1
    800019ee:	00000097          	auipc	ra,0x0
    800019f2:	85c080e7          	jalr	-1956(ra) # 8000124a <kvmmap>
      p->kstack = va;
    800019f6:	04993023          	sd	s1,64(s2)
  for(p = proc; p < &proc[NPROC]; p++) {
    800019fa:	18890913          	addi	s2,s2,392
    800019fe:	fb491de3          	bne	s2,s4,800019b8 <procinit+0x58>
  kvminithart();
    80001a02:	fffff097          	auipc	ra,0xfffff
    80001a06:	650080e7          	jalr	1616(ra) # 80001052 <kvminithart>
}
    80001a0a:	60a6                	ld	ra,72(sp)
    80001a0c:	6406                	ld	s0,64(sp)
    80001a0e:	74e2                	ld	s1,56(sp)
    80001a10:	7942                	ld	s2,48(sp)
    80001a12:	79a2                	ld	s3,40(sp)
    80001a14:	7a02                	ld	s4,32(sp)
    80001a16:	6ae2                	ld	s5,24(sp)
    80001a18:	6b42                	ld	s6,16(sp)
    80001a1a:	6ba2                	ld	s7,8(sp)
    80001a1c:	6161                	addi	sp,sp,80
    80001a1e:	8082                	ret
        panic("kalloc");
    80001a20:	00006517          	auipc	a0,0x6
    80001a24:	7d850513          	addi	a0,a0,2008 # 800081f8 <digits+0x1a0>
    80001a28:	fffff097          	auipc	ra,0xfffff
    80001a2c:	b20080e7          	jalr	-1248(ra) # 80000548 <panic>

0000000080001a30 <cpuid>:
{
    80001a30:	1141                	addi	sp,sp,-16
    80001a32:	e422                	sd	s0,8(sp)
    80001a34:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80001a36:	8512                	mv	a0,tp
}
    80001a38:	2501                	sext.w	a0,a0
    80001a3a:	6422                	ld	s0,8(sp)
    80001a3c:	0141                	addi	sp,sp,16
    80001a3e:	8082                	ret

0000000080001a40 <mycpu>:
mycpu(void) {
    80001a40:	1141                	addi	sp,sp,-16
    80001a42:	e422                	sd	s0,8(sp)
    80001a44:	0800                	addi	s0,sp,16
    80001a46:	8792                	mv	a5,tp
  struct cpu *c = &cpus[id];
    80001a48:	2781                	sext.w	a5,a5
    80001a4a:	079e                	slli	a5,a5,0x7
}
    80001a4c:	00010517          	auipc	a0,0x10
    80001a50:	f1c50513          	addi	a0,a0,-228 # 80011968 <cpus>
    80001a54:	953e                	add	a0,a0,a5
    80001a56:	6422                	ld	s0,8(sp)
    80001a58:	0141                	addi	sp,sp,16
    80001a5a:	8082                	ret

0000000080001a5c <myproc>:
myproc(void) {
    80001a5c:	1101                	addi	sp,sp,-32
    80001a5e:	ec06                	sd	ra,24(sp)
    80001a60:	e822                	sd	s0,16(sp)
    80001a62:	e426                	sd	s1,8(sp)
    80001a64:	1000                	addi	s0,sp,32
  push_off();
    80001a66:	fffff097          	auipc	ra,0xfffff
    80001a6a:	1dc080e7          	jalr	476(ra) # 80000c42 <push_off>
    80001a6e:	8792                	mv	a5,tp
  struct proc *p = c->proc;
    80001a70:	2781                	sext.w	a5,a5
    80001a72:	079e                	slli	a5,a5,0x7
    80001a74:	00010717          	auipc	a4,0x10
    80001a78:	edc70713          	addi	a4,a4,-292 # 80011950 <pid_lock>
    80001a7c:	97ba                	add	a5,a5,a4
    80001a7e:	6f84                	ld	s1,24(a5)
  pop_off();
    80001a80:	fffff097          	auipc	ra,0xfffff
    80001a84:	262080e7          	jalr	610(ra) # 80000ce2 <pop_off>
}
    80001a88:	8526                	mv	a0,s1
    80001a8a:	60e2                	ld	ra,24(sp)
    80001a8c:	6442                	ld	s0,16(sp)
    80001a8e:	64a2                	ld	s1,8(sp)
    80001a90:	6105                	addi	sp,sp,32
    80001a92:	8082                	ret

0000000080001a94 <forkret>:
{
    80001a94:	1141                	addi	sp,sp,-16
    80001a96:	e406                	sd	ra,8(sp)
    80001a98:	e022                	sd	s0,0(sp)
    80001a9a:	0800                	addi	s0,sp,16
  release(&myproc()->lock);
    80001a9c:	00000097          	auipc	ra,0x0
    80001aa0:	fc0080e7          	jalr	-64(ra) # 80001a5c <myproc>
    80001aa4:	fffff097          	auipc	ra,0xfffff
    80001aa8:	29e080e7          	jalr	670(ra) # 80000d42 <release>
  if (first) {
    80001aac:	00007797          	auipc	a5,0x7
    80001ab0:	d947a783          	lw	a5,-620(a5) # 80008840 <first.1671>
    80001ab4:	eb89                	bnez	a5,80001ac6 <forkret+0x32>
  usertrapret();
    80001ab6:	00001097          	auipc	ra,0x1
    80001aba:	c72080e7          	jalr	-910(ra) # 80002728 <usertrapret>
}
    80001abe:	60a2                	ld	ra,8(sp)
    80001ac0:	6402                	ld	s0,0(sp)
    80001ac2:	0141                	addi	sp,sp,16
    80001ac4:	8082                	ret
    first = 0;
    80001ac6:	00007797          	auipc	a5,0x7
    80001aca:	d607ad23          	sw	zero,-646(a5) # 80008840 <first.1671>
    fsinit(ROOTDEV);
    80001ace:	4505                	li	a0,1
    80001ad0:	00002097          	auipc	ra,0x2
    80001ad4:	a72080e7          	jalr	-1422(ra) # 80003542 <fsinit>
    80001ad8:	bff9                	j	80001ab6 <forkret+0x22>

0000000080001ada <allocpid>:
allocpid() {
    80001ada:	1101                	addi	sp,sp,-32
    80001adc:	ec06                	sd	ra,24(sp)
    80001ade:	e822                	sd	s0,16(sp)
    80001ae0:	e426                	sd	s1,8(sp)
    80001ae2:	e04a                	sd	s2,0(sp)
    80001ae4:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001ae6:	00010917          	auipc	s2,0x10
    80001aea:	e6a90913          	addi	s2,s2,-406 # 80011950 <pid_lock>
    80001aee:	854a                	mv	a0,s2
    80001af0:	fffff097          	auipc	ra,0xfffff
    80001af4:	19e080e7          	jalr	414(ra) # 80000c8e <acquire>
  pid = nextpid;
    80001af8:	00007797          	auipc	a5,0x7
    80001afc:	d4c78793          	addi	a5,a5,-692 # 80008844 <nextpid>
    80001b00:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001b02:	0014871b          	addiw	a4,s1,1
    80001b06:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001b08:	854a                	mv	a0,s2
    80001b0a:	fffff097          	auipc	ra,0xfffff
    80001b0e:	238080e7          	jalr	568(ra) # 80000d42 <release>
}
    80001b12:	8526                	mv	a0,s1
    80001b14:	60e2                	ld	ra,24(sp)
    80001b16:	6442                	ld	s0,16(sp)
    80001b18:	64a2                	ld	s1,8(sp)
    80001b1a:	6902                	ld	s2,0(sp)
    80001b1c:	6105                	addi	sp,sp,32
    80001b1e:	8082                	ret

0000000080001b20 <proc_pagetable>:
{
    80001b20:	1101                	addi	sp,sp,-32
    80001b22:	ec06                	sd	ra,24(sp)
    80001b24:	e822                	sd	s0,16(sp)
    80001b26:	e426                	sd	s1,8(sp)
    80001b28:	e04a                	sd	s2,0(sp)
    80001b2a:	1000                	addi	s0,sp,32
    80001b2c:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001b2e:	00000097          	auipc	ra,0x0
    80001b32:	8ea080e7          	jalr	-1814(ra) # 80001418 <uvmcreate>
    80001b36:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001b38:	c121                	beqz	a0,80001b78 <proc_pagetable+0x58>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001b3a:	4729                	li	a4,10
    80001b3c:	00005697          	auipc	a3,0x5
    80001b40:	4c468693          	addi	a3,a3,1220 # 80007000 <_trampoline>
    80001b44:	6605                	lui	a2,0x1
    80001b46:	040005b7          	lui	a1,0x4000
    80001b4a:	15fd                	addi	a1,a1,-1
    80001b4c:	05b2                	slli	a1,a1,0xc
    80001b4e:	fffff097          	auipc	ra,0xfffff
    80001b52:	66e080e7          	jalr	1646(ra) # 800011bc <mappages>
    80001b56:	02054863          	bltz	a0,80001b86 <proc_pagetable+0x66>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001b5a:	4719                	li	a4,6
    80001b5c:	05893683          	ld	a3,88(s2)
    80001b60:	6605                	lui	a2,0x1
    80001b62:	020005b7          	lui	a1,0x2000
    80001b66:	15fd                	addi	a1,a1,-1
    80001b68:	05b6                	slli	a1,a1,0xd
    80001b6a:	8526                	mv	a0,s1
    80001b6c:	fffff097          	auipc	ra,0xfffff
    80001b70:	650080e7          	jalr	1616(ra) # 800011bc <mappages>
    80001b74:	02054163          	bltz	a0,80001b96 <proc_pagetable+0x76>
}
    80001b78:	8526                	mv	a0,s1
    80001b7a:	60e2                	ld	ra,24(sp)
    80001b7c:	6442                	ld	s0,16(sp)
    80001b7e:	64a2                	ld	s1,8(sp)
    80001b80:	6902                	ld	s2,0(sp)
    80001b82:	6105                	addi	sp,sp,32
    80001b84:	8082                	ret
    uvmfree(pagetable, 0);
    80001b86:	4581                	li	a1,0
    80001b88:	8526                	mv	a0,s1
    80001b8a:	00000097          	auipc	ra,0x0
    80001b8e:	a8a080e7          	jalr	-1398(ra) # 80001614 <uvmfree>
    return 0;
    80001b92:	4481                	li	s1,0
    80001b94:	b7d5                	j	80001b78 <proc_pagetable+0x58>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001b96:	4681                	li	a3,0
    80001b98:	4605                	li	a2,1
    80001b9a:	040005b7          	lui	a1,0x4000
    80001b9e:	15fd                	addi	a1,a1,-1
    80001ba0:	05b2                	slli	a1,a1,0xc
    80001ba2:	8526                	mv	a0,s1
    80001ba4:	fffff097          	auipc	ra,0xfffff
    80001ba8:	7b0080e7          	jalr	1968(ra) # 80001354 <uvmunmap>
    uvmfree(pagetable, 0);
    80001bac:	4581                	li	a1,0
    80001bae:	8526                	mv	a0,s1
    80001bb0:	00000097          	auipc	ra,0x0
    80001bb4:	a64080e7          	jalr	-1436(ra) # 80001614 <uvmfree>
    return 0;
    80001bb8:	4481                	li	s1,0
    80001bba:	bf7d                	j	80001b78 <proc_pagetable+0x58>

0000000080001bbc <proc_freepagetable>:
{
    80001bbc:	1101                	addi	sp,sp,-32
    80001bbe:	ec06                	sd	ra,24(sp)
    80001bc0:	e822                	sd	s0,16(sp)
    80001bc2:	e426                	sd	s1,8(sp)
    80001bc4:	e04a                	sd	s2,0(sp)
    80001bc6:	1000                	addi	s0,sp,32
    80001bc8:	84aa                	mv	s1,a0
    80001bca:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001bcc:	4681                	li	a3,0
    80001bce:	4605                	li	a2,1
    80001bd0:	040005b7          	lui	a1,0x4000
    80001bd4:	15fd                	addi	a1,a1,-1
    80001bd6:	05b2                	slli	a1,a1,0xc
    80001bd8:	fffff097          	auipc	ra,0xfffff
    80001bdc:	77c080e7          	jalr	1916(ra) # 80001354 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001be0:	4681                	li	a3,0
    80001be2:	4605                	li	a2,1
    80001be4:	020005b7          	lui	a1,0x2000
    80001be8:	15fd                	addi	a1,a1,-1
    80001bea:	05b6                	slli	a1,a1,0xd
    80001bec:	8526                	mv	a0,s1
    80001bee:	fffff097          	auipc	ra,0xfffff
    80001bf2:	766080e7          	jalr	1894(ra) # 80001354 <uvmunmap>
  uvmfree(pagetable, sz);
    80001bf6:	85ca                	mv	a1,s2
    80001bf8:	8526                	mv	a0,s1
    80001bfa:	00000097          	auipc	ra,0x0
    80001bfe:	a1a080e7          	jalr	-1510(ra) # 80001614 <uvmfree>
}
    80001c02:	60e2                	ld	ra,24(sp)
    80001c04:	6442                	ld	s0,16(sp)
    80001c06:	64a2                	ld	s1,8(sp)
    80001c08:	6902                	ld	s2,0(sp)
    80001c0a:	6105                	addi	sp,sp,32
    80001c0c:	8082                	ret

0000000080001c0e <freeproc>:
{
    80001c0e:	1101                	addi	sp,sp,-32
    80001c10:	ec06                	sd	ra,24(sp)
    80001c12:	e822                	sd	s0,16(sp)
    80001c14:	e426                	sd	s1,8(sp)
    80001c16:	1000                	addi	s0,sp,32
    80001c18:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001c1a:	6d28                	ld	a0,88(a0)
    80001c1c:	c509                	beqz	a0,80001c26 <freeproc+0x18>
    kfree((void*)p->trapframe);
    80001c1e:	fffff097          	auipc	ra,0xfffff
    80001c22:	e84080e7          	jalr	-380(ra) # 80000aa2 <kfree>
  p->trapframe = 0;
    80001c26:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001c2a:	68a8                	ld	a0,80(s1)
    80001c2c:	c511                	beqz	a0,80001c38 <freeproc+0x2a>
    proc_freepagetable(p->pagetable, p->sz);
    80001c2e:	64ac                	ld	a1,72(s1)
    80001c30:	00000097          	auipc	ra,0x0
    80001c34:	f8c080e7          	jalr	-116(ra) # 80001bbc <proc_freepagetable>
  if(p->alarm_trapframe)	//释放备份的警告陷阱帧
    80001c38:	1804b503          	ld	a0,384(s1)
    80001c3c:	c509                	beqz	a0,80001c46 <freeproc+0x38>
    kfree((void*)p->alarm_trapframe);
    80001c3e:	fffff097          	auipc	ra,0xfffff
    80001c42:	e64080e7          	jalr	-412(ra) # 80000aa2 <kfree>
  p->pagetable = 0;
    80001c46:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001c4a:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001c4e:	0204ac23          	sw	zero,56(s1)
  p->parent = 0;
    80001c52:	0204b023          	sd	zero,32(s1)
  p->name[0] = 0;
    80001c56:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001c5a:	0204b423          	sd	zero,40(s1)
  p->killed = 0;
    80001c5e:	0204a823          	sw	zero,48(s1)
  p->xstate = 0;
    80001c62:	0204aa23          	sw	zero,52(s1)
  p->state = UNUSED;
    80001c66:	0004ac23          	sw	zero,24(s1)
  p->is_alarming = 0;
    80001c6a:	1604ae23          	sw	zero,380(s1)
  p->alarm_trapframe = 0;
    80001c6e:	1804b023          	sd	zero,384(s1)
  p->alarm_handler = 0;
    80001c72:	1604b823          	sd	zero,368(s1)
  p->alarm_interval = 0;
    80001c76:	1604a423          	sw	zero,360(s1)
  p->ticks_count = 0;
    80001c7a:	1604ac23          	sw	zero,376(s1)
}
    80001c7e:	60e2                	ld	ra,24(sp)
    80001c80:	6442                	ld	s0,16(sp)
    80001c82:	64a2                	ld	s1,8(sp)
    80001c84:	6105                	addi	sp,sp,32
    80001c86:	8082                	ret

0000000080001c88 <allocproc>:
{
    80001c88:	1101                	addi	sp,sp,-32
    80001c8a:	ec06                	sd	ra,24(sp)
    80001c8c:	e822                	sd	s0,16(sp)
    80001c8e:	e426                	sd	s1,8(sp)
    80001c90:	e04a                	sd	s2,0(sp)
    80001c92:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001c94:	00010497          	auipc	s1,0x10
    80001c98:	0d448493          	addi	s1,s1,212 # 80011d68 <proc>
    80001c9c:	00016917          	auipc	s2,0x16
    80001ca0:	2cc90913          	addi	s2,s2,716 # 80017f68 <tickslock>
    acquire(&p->lock);
    80001ca4:	8526                	mv	a0,s1
    80001ca6:	fffff097          	auipc	ra,0xfffff
    80001caa:	fe8080e7          	jalr	-24(ra) # 80000c8e <acquire>
    if(p->state == UNUSED) {
    80001cae:	4c9c                	lw	a5,24(s1)
    80001cb0:	cf81                	beqz	a5,80001cc8 <allocproc+0x40>
      release(&p->lock);
    80001cb2:	8526                	mv	a0,s1
    80001cb4:	fffff097          	auipc	ra,0xfffff
    80001cb8:	08e080e7          	jalr	142(ra) # 80000d42 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001cbc:	18848493          	addi	s1,s1,392
    80001cc0:	ff2492e3          	bne	s1,s2,80001ca4 <allocproc+0x1c>
  return 0;
    80001cc4:	4481                	li	s1,0
    80001cc6:	a0bd                	j	80001d34 <allocproc+0xac>
  p->pid = allocpid();
    80001cc8:	00000097          	auipc	ra,0x0
    80001ccc:	e12080e7          	jalr	-494(ra) # 80001ada <allocpid>
    80001cd0:	dc88                	sw	a0,56(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001cd2:	fffff097          	auipc	ra,0xfffff
    80001cd6:	ecc080e7          	jalr	-308(ra) # 80000b9e <kalloc>
    80001cda:	892a                	mv	s2,a0
    80001cdc:	eca8                	sd	a0,88(s1)
    80001cde:	c135                	beqz	a0,80001d42 <allocproc+0xba>
  p->pagetable = proc_pagetable(p);
    80001ce0:	8526                	mv	a0,s1
    80001ce2:	00000097          	auipc	ra,0x0
    80001ce6:	e3e080e7          	jalr	-450(ra) # 80001b20 <proc_pagetable>
    80001cea:	892a                	mv	s2,a0
    80001cec:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001cee:	c12d                	beqz	a0,80001d50 <allocproc+0xc8>
  memset(&p->context, 0, sizeof(p->context));
    80001cf0:	07000613          	li	a2,112
    80001cf4:	4581                	li	a1,0
    80001cf6:	06048513          	addi	a0,s1,96
    80001cfa:	fffff097          	auipc	ra,0xfffff
    80001cfe:	090080e7          	jalr	144(ra) # 80000d8a <memset>
  p->context.ra = (uint64)forkret;
    80001d02:	00000797          	auipc	a5,0x0
    80001d06:	d9278793          	addi	a5,a5,-622 # 80001a94 <forkret>
    80001d0a:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001d0c:	60bc                	ld	a5,64(s1)
    80001d0e:	6705                	lui	a4,0x1
    80001d10:	97ba                	add	a5,a5,a4
    80001d12:	f4bc                	sd	a5,104(s1)
  if((p->alarm_trapframe = (struct trapframe*)kalloc()) == 0){
    80001d14:	fffff097          	auipc	ra,0xfffff
    80001d18:	e8a080e7          	jalr	-374(ra) # 80000b9e <kalloc>
    80001d1c:	892a                	mv	s2,a0
    80001d1e:	18a4b023          	sd	a0,384(s1)
    80001d22:	c139                	beqz	a0,80001d68 <allocproc+0xe0>
  p->alarm_handler = 0;
    80001d24:	1604b823          	sd	zero,368(s1)
  p->alarm_interval = 0;
    80001d28:	1604a423          	sw	zero,360(s1)
  p->ticks_count = 0;
    80001d2c:	1604ac23          	sw	zero,376(s1)
  p->is_alarming = 0;
    80001d30:	1604ae23          	sw	zero,380(s1)
}
    80001d34:	8526                	mv	a0,s1
    80001d36:	60e2                	ld	ra,24(sp)
    80001d38:	6442                	ld	s0,16(sp)
    80001d3a:	64a2                	ld	s1,8(sp)
    80001d3c:	6902                	ld	s2,0(sp)
    80001d3e:	6105                	addi	sp,sp,32
    80001d40:	8082                	ret
    release(&p->lock);
    80001d42:	8526                	mv	a0,s1
    80001d44:	fffff097          	auipc	ra,0xfffff
    80001d48:	ffe080e7          	jalr	-2(ra) # 80000d42 <release>
    return 0;
    80001d4c:	84ca                	mv	s1,s2
    80001d4e:	b7dd                	j	80001d34 <allocproc+0xac>
    freeproc(p);
    80001d50:	8526                	mv	a0,s1
    80001d52:	00000097          	auipc	ra,0x0
    80001d56:	ebc080e7          	jalr	-324(ra) # 80001c0e <freeproc>
    release(&p->lock);
    80001d5a:	8526                	mv	a0,s1
    80001d5c:	fffff097          	auipc	ra,0xfffff
    80001d60:	fe6080e7          	jalr	-26(ra) # 80000d42 <release>
    return 0;
    80001d64:	84ca                	mv	s1,s2
    80001d66:	b7f9                	j	80001d34 <allocproc+0xac>
    freeproc(p);
    80001d68:	8526                	mv	a0,s1
    80001d6a:	00000097          	auipc	ra,0x0
    80001d6e:	ea4080e7          	jalr	-348(ra) # 80001c0e <freeproc>
    release(&p->lock);
    80001d72:	8526                	mv	a0,s1
    80001d74:	fffff097          	auipc	ra,0xfffff
    80001d78:	fce080e7          	jalr	-50(ra) # 80000d42 <release>
    return 0;
    80001d7c:	84ca                	mv	s1,s2
    80001d7e:	bf5d                	j	80001d34 <allocproc+0xac>

0000000080001d80 <userinit>:
{
    80001d80:	1101                	addi	sp,sp,-32
    80001d82:	ec06                	sd	ra,24(sp)
    80001d84:	e822                	sd	s0,16(sp)
    80001d86:	e426                	sd	s1,8(sp)
    80001d88:	1000                	addi	s0,sp,32
  p = allocproc();
    80001d8a:	00000097          	auipc	ra,0x0
    80001d8e:	efe080e7          	jalr	-258(ra) # 80001c88 <allocproc>
    80001d92:	84aa                	mv	s1,a0
  initproc = p;
    80001d94:	00007797          	auipc	a5,0x7
    80001d98:	28a7b223          	sd	a0,644(a5) # 80009018 <initproc>
  uvminit(p->pagetable, initcode, sizeof(initcode));
    80001d9c:	03400613          	li	a2,52
    80001da0:	00007597          	auipc	a1,0x7
    80001da4:	ab058593          	addi	a1,a1,-1360 # 80008850 <initcode>
    80001da8:	6928                	ld	a0,80(a0)
    80001daa:	fffff097          	auipc	ra,0xfffff
    80001dae:	69c080e7          	jalr	1692(ra) # 80001446 <uvminit>
  p->sz = PGSIZE;
    80001db2:	6785                	lui	a5,0x1
    80001db4:	e4bc                	sd	a5,72(s1)
  p->trapframe->epc = 0;      // user program counter
    80001db6:	6cb8                	ld	a4,88(s1)
    80001db8:	00073c23          	sd	zero,24(a4) # 1018 <_entry-0x7fffefe8>
  p->trapframe->sp = PGSIZE;  // user stack pointer
    80001dbc:	6cb8                	ld	a4,88(s1)
    80001dbe:	fb1c                	sd	a5,48(a4)
  safestrcpy(p->name, "initcode", sizeof(p->name));
    80001dc0:	4641                	li	a2,16
    80001dc2:	00006597          	auipc	a1,0x6
    80001dc6:	43e58593          	addi	a1,a1,1086 # 80008200 <digits+0x1a8>
    80001dca:	15848513          	addi	a0,s1,344
    80001dce:	fffff097          	auipc	ra,0xfffff
    80001dd2:	112080e7          	jalr	274(ra) # 80000ee0 <safestrcpy>
  p->cwd = namei("/");
    80001dd6:	00006517          	auipc	a0,0x6
    80001dda:	43a50513          	addi	a0,a0,1082 # 80008210 <digits+0x1b8>
    80001dde:	00002097          	auipc	ra,0x2
    80001de2:	18c080e7          	jalr	396(ra) # 80003f6a <namei>
    80001de6:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001dea:	4789                	li	a5,2
    80001dec:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001dee:	8526                	mv	a0,s1
    80001df0:	fffff097          	auipc	ra,0xfffff
    80001df4:	f52080e7          	jalr	-174(ra) # 80000d42 <release>
}
    80001df8:	60e2                	ld	ra,24(sp)
    80001dfa:	6442                	ld	s0,16(sp)
    80001dfc:	64a2                	ld	s1,8(sp)
    80001dfe:	6105                	addi	sp,sp,32
    80001e00:	8082                	ret

0000000080001e02 <growproc>:
{
    80001e02:	1101                	addi	sp,sp,-32
    80001e04:	ec06                	sd	ra,24(sp)
    80001e06:	e822                	sd	s0,16(sp)
    80001e08:	e426                	sd	s1,8(sp)
    80001e0a:	e04a                	sd	s2,0(sp)
    80001e0c:	1000                	addi	s0,sp,32
    80001e0e:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001e10:	00000097          	auipc	ra,0x0
    80001e14:	c4c080e7          	jalr	-948(ra) # 80001a5c <myproc>
    80001e18:	892a                	mv	s2,a0
  sz = p->sz;
    80001e1a:	652c                	ld	a1,72(a0)
    80001e1c:	0005861b          	sext.w	a2,a1
  if(n > 0){
    80001e20:	00904f63          	bgtz	s1,80001e3e <growproc+0x3c>
  } else if(n < 0){
    80001e24:	0204cc63          	bltz	s1,80001e5c <growproc+0x5a>
  p->sz = sz;
    80001e28:	1602                	slli	a2,a2,0x20
    80001e2a:	9201                	srli	a2,a2,0x20
    80001e2c:	04c93423          	sd	a2,72(s2)
  return 0;
    80001e30:	4501                	li	a0,0
}
    80001e32:	60e2                	ld	ra,24(sp)
    80001e34:	6442                	ld	s0,16(sp)
    80001e36:	64a2                	ld	s1,8(sp)
    80001e38:	6902                	ld	s2,0(sp)
    80001e3a:	6105                	addi	sp,sp,32
    80001e3c:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n)) == 0) {
    80001e3e:	9e25                	addw	a2,a2,s1
    80001e40:	1602                	slli	a2,a2,0x20
    80001e42:	9201                	srli	a2,a2,0x20
    80001e44:	1582                	slli	a1,a1,0x20
    80001e46:	9181                	srli	a1,a1,0x20
    80001e48:	6928                	ld	a0,80(a0)
    80001e4a:	fffff097          	auipc	ra,0xfffff
    80001e4e:	6b6080e7          	jalr	1718(ra) # 80001500 <uvmalloc>
    80001e52:	0005061b          	sext.w	a2,a0
    80001e56:	fa69                	bnez	a2,80001e28 <growproc+0x26>
      return -1;
    80001e58:	557d                	li	a0,-1
    80001e5a:	bfe1                	j	80001e32 <growproc+0x30>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001e5c:	9e25                	addw	a2,a2,s1
    80001e5e:	1602                	slli	a2,a2,0x20
    80001e60:	9201                	srli	a2,a2,0x20
    80001e62:	1582                	slli	a1,a1,0x20
    80001e64:	9181                	srli	a1,a1,0x20
    80001e66:	6928                	ld	a0,80(a0)
    80001e68:	fffff097          	auipc	ra,0xfffff
    80001e6c:	650080e7          	jalr	1616(ra) # 800014b8 <uvmdealloc>
    80001e70:	0005061b          	sext.w	a2,a0
    80001e74:	bf55                	j	80001e28 <growproc+0x26>

0000000080001e76 <fork>:
{
    80001e76:	7179                	addi	sp,sp,-48
    80001e78:	f406                	sd	ra,40(sp)
    80001e7a:	f022                	sd	s0,32(sp)
    80001e7c:	ec26                	sd	s1,24(sp)
    80001e7e:	e84a                	sd	s2,16(sp)
    80001e80:	e44e                	sd	s3,8(sp)
    80001e82:	e052                	sd	s4,0(sp)
    80001e84:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001e86:	00000097          	auipc	ra,0x0
    80001e8a:	bd6080e7          	jalr	-1066(ra) # 80001a5c <myproc>
    80001e8e:	892a                	mv	s2,a0
  if((np = allocproc()) == 0){
    80001e90:	00000097          	auipc	ra,0x0
    80001e94:	df8080e7          	jalr	-520(ra) # 80001c88 <allocproc>
    80001e98:	c175                	beqz	a0,80001f7c <fork+0x106>
    80001e9a:	89aa                	mv	s3,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001e9c:	04893603          	ld	a2,72(s2)
    80001ea0:	692c                	ld	a1,80(a0)
    80001ea2:	05093503          	ld	a0,80(s2)
    80001ea6:	fffff097          	auipc	ra,0xfffff
    80001eaa:	7a6080e7          	jalr	1958(ra) # 8000164c <uvmcopy>
    80001eae:	04054863          	bltz	a0,80001efe <fork+0x88>
  np->sz = p->sz;
    80001eb2:	04893783          	ld	a5,72(s2)
    80001eb6:	04f9b423          	sd	a5,72(s3) # 4000048 <_entry-0x7bffffb8>
  np->parent = p;
    80001eba:	0329b023          	sd	s2,32(s3)
  *(np->trapframe) = *(p->trapframe);
    80001ebe:	05893683          	ld	a3,88(s2)
    80001ec2:	87b6                	mv	a5,a3
    80001ec4:	0589b703          	ld	a4,88(s3)
    80001ec8:	12068693          	addi	a3,a3,288
    80001ecc:	0007b803          	ld	a6,0(a5) # 1000 <_entry-0x7ffff000>
    80001ed0:	6788                	ld	a0,8(a5)
    80001ed2:	6b8c                	ld	a1,16(a5)
    80001ed4:	6f90                	ld	a2,24(a5)
    80001ed6:	01073023          	sd	a6,0(a4)
    80001eda:	e708                	sd	a0,8(a4)
    80001edc:	eb0c                	sd	a1,16(a4)
    80001ede:	ef10                	sd	a2,24(a4)
    80001ee0:	02078793          	addi	a5,a5,32
    80001ee4:	02070713          	addi	a4,a4,32
    80001ee8:	fed792e3          	bne	a5,a3,80001ecc <fork+0x56>
  np->trapframe->a0 = 0;
    80001eec:	0589b783          	ld	a5,88(s3)
    80001ef0:	0607b823          	sd	zero,112(a5)
    80001ef4:	0d000493          	li	s1,208
  for(i = 0; i < NOFILE; i++)
    80001ef8:	15000a13          	li	s4,336
    80001efc:	a03d                	j	80001f2a <fork+0xb4>
    freeproc(np);
    80001efe:	854e                	mv	a0,s3
    80001f00:	00000097          	auipc	ra,0x0
    80001f04:	d0e080e7          	jalr	-754(ra) # 80001c0e <freeproc>
    release(&np->lock);
    80001f08:	854e                	mv	a0,s3
    80001f0a:	fffff097          	auipc	ra,0xfffff
    80001f0e:	e38080e7          	jalr	-456(ra) # 80000d42 <release>
    return -1;
    80001f12:	54fd                	li	s1,-1
    80001f14:	a899                	j	80001f6a <fork+0xf4>
      np->ofile[i] = filedup(p->ofile[i]);
    80001f16:	00002097          	auipc	ra,0x2
    80001f1a:	6e0080e7          	jalr	1760(ra) # 800045f6 <filedup>
    80001f1e:	009987b3          	add	a5,s3,s1
    80001f22:	e388                	sd	a0,0(a5)
  for(i = 0; i < NOFILE; i++)
    80001f24:	04a1                	addi	s1,s1,8
    80001f26:	01448763          	beq	s1,s4,80001f34 <fork+0xbe>
    if(p->ofile[i])
    80001f2a:	009907b3          	add	a5,s2,s1
    80001f2e:	6388                	ld	a0,0(a5)
    80001f30:	f17d                	bnez	a0,80001f16 <fork+0xa0>
    80001f32:	bfcd                	j	80001f24 <fork+0xae>
  np->cwd = idup(p->cwd);
    80001f34:	15093503          	ld	a0,336(s2)
    80001f38:	00002097          	auipc	ra,0x2
    80001f3c:	844080e7          	jalr	-1980(ra) # 8000377c <idup>
    80001f40:	14a9b823          	sd	a0,336(s3)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001f44:	4641                	li	a2,16
    80001f46:	15890593          	addi	a1,s2,344
    80001f4a:	15898513          	addi	a0,s3,344
    80001f4e:	fffff097          	auipc	ra,0xfffff
    80001f52:	f92080e7          	jalr	-110(ra) # 80000ee0 <safestrcpy>
  pid = np->pid;
    80001f56:	0389a483          	lw	s1,56(s3)
  np->state = RUNNABLE;
    80001f5a:	4789                	li	a5,2
    80001f5c:	00f9ac23          	sw	a5,24(s3)
  release(&np->lock);
    80001f60:	854e                	mv	a0,s3
    80001f62:	fffff097          	auipc	ra,0xfffff
    80001f66:	de0080e7          	jalr	-544(ra) # 80000d42 <release>
}
    80001f6a:	8526                	mv	a0,s1
    80001f6c:	70a2                	ld	ra,40(sp)
    80001f6e:	7402                	ld	s0,32(sp)
    80001f70:	64e2                	ld	s1,24(sp)
    80001f72:	6942                	ld	s2,16(sp)
    80001f74:	69a2                	ld	s3,8(sp)
    80001f76:	6a02                	ld	s4,0(sp)
    80001f78:	6145                	addi	sp,sp,48
    80001f7a:	8082                	ret
    return -1;
    80001f7c:	54fd                	li	s1,-1
    80001f7e:	b7f5                	j	80001f6a <fork+0xf4>

0000000080001f80 <reparent>:
{
    80001f80:	7179                	addi	sp,sp,-48
    80001f82:	f406                	sd	ra,40(sp)
    80001f84:	f022                	sd	s0,32(sp)
    80001f86:	ec26                	sd	s1,24(sp)
    80001f88:	e84a                	sd	s2,16(sp)
    80001f8a:	e44e                	sd	s3,8(sp)
    80001f8c:	e052                	sd	s4,0(sp)
    80001f8e:	1800                	addi	s0,sp,48
    80001f90:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80001f92:	00010497          	auipc	s1,0x10
    80001f96:	dd648493          	addi	s1,s1,-554 # 80011d68 <proc>
      pp->parent = initproc;
    80001f9a:	00007a17          	auipc	s4,0x7
    80001f9e:	07ea0a13          	addi	s4,s4,126 # 80009018 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80001fa2:	00016997          	auipc	s3,0x16
    80001fa6:	fc698993          	addi	s3,s3,-58 # 80017f68 <tickslock>
    80001faa:	a029                	j	80001fb4 <reparent+0x34>
    80001fac:	18848493          	addi	s1,s1,392
    80001fb0:	03348363          	beq	s1,s3,80001fd6 <reparent+0x56>
    if(pp->parent == p){
    80001fb4:	709c                	ld	a5,32(s1)
    80001fb6:	ff279be3          	bne	a5,s2,80001fac <reparent+0x2c>
      acquire(&pp->lock);
    80001fba:	8526                	mv	a0,s1
    80001fbc:	fffff097          	auipc	ra,0xfffff
    80001fc0:	cd2080e7          	jalr	-814(ra) # 80000c8e <acquire>
      pp->parent = initproc;
    80001fc4:	000a3783          	ld	a5,0(s4)
    80001fc8:	f09c                	sd	a5,32(s1)
      release(&pp->lock);
    80001fca:	8526                	mv	a0,s1
    80001fcc:	fffff097          	auipc	ra,0xfffff
    80001fd0:	d76080e7          	jalr	-650(ra) # 80000d42 <release>
    80001fd4:	bfe1                	j	80001fac <reparent+0x2c>
}
    80001fd6:	70a2                	ld	ra,40(sp)
    80001fd8:	7402                	ld	s0,32(sp)
    80001fda:	64e2                	ld	s1,24(sp)
    80001fdc:	6942                	ld	s2,16(sp)
    80001fde:	69a2                	ld	s3,8(sp)
    80001fe0:	6a02                	ld	s4,0(sp)
    80001fe2:	6145                	addi	sp,sp,48
    80001fe4:	8082                	ret

0000000080001fe6 <scheduler>:
{
    80001fe6:	715d                	addi	sp,sp,-80
    80001fe8:	e486                	sd	ra,72(sp)
    80001fea:	e0a2                	sd	s0,64(sp)
    80001fec:	fc26                	sd	s1,56(sp)
    80001fee:	f84a                	sd	s2,48(sp)
    80001ff0:	f44e                	sd	s3,40(sp)
    80001ff2:	f052                	sd	s4,32(sp)
    80001ff4:	ec56                	sd	s5,24(sp)
    80001ff6:	e85a                	sd	s6,16(sp)
    80001ff8:	e45e                	sd	s7,8(sp)
    80001ffa:	e062                	sd	s8,0(sp)
    80001ffc:	0880                	addi	s0,sp,80
    80001ffe:	8792                	mv	a5,tp
  int id = r_tp();
    80002000:	2781                	sext.w	a5,a5
  c->proc = 0;
    80002002:	00779b13          	slli	s6,a5,0x7
    80002006:	00010717          	auipc	a4,0x10
    8000200a:	94a70713          	addi	a4,a4,-1718 # 80011950 <pid_lock>
    8000200e:	975a                	add	a4,a4,s6
    80002010:	00073c23          	sd	zero,24(a4)
        swtch(&c->context, &p->context);
    80002014:	00010717          	auipc	a4,0x10
    80002018:	95c70713          	addi	a4,a4,-1700 # 80011970 <cpus+0x8>
    8000201c:	9b3a                	add	s6,s6,a4
        p->state = RUNNING;
    8000201e:	4c0d                	li	s8,3
        c->proc = p;
    80002020:	079e                	slli	a5,a5,0x7
    80002022:	00010a17          	auipc	s4,0x10
    80002026:	92ea0a13          	addi	s4,s4,-1746 # 80011950 <pid_lock>
    8000202a:	9a3e                	add	s4,s4,a5
    for(p = proc; p < &proc[NPROC]; p++) {
    8000202c:	00016997          	auipc	s3,0x16
    80002030:	f3c98993          	addi	s3,s3,-196 # 80017f68 <tickslock>
        found = 1;
    80002034:	4b85                	li	s7,1
    80002036:	a899                	j	8000208c <scheduler+0xa6>
        p->state = RUNNING;
    80002038:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    8000203c:	009a3c23          	sd	s1,24(s4)
        swtch(&c->context, &p->context);
    80002040:	06048593          	addi	a1,s1,96
    80002044:	855a                	mv	a0,s6
    80002046:	00000097          	auipc	ra,0x0
    8000204a:	638080e7          	jalr	1592(ra) # 8000267e <swtch>
        c->proc = 0;
    8000204e:	000a3c23          	sd	zero,24(s4)
        found = 1;
    80002052:	8ade                	mv	s5,s7
      release(&p->lock);
    80002054:	8526                	mv	a0,s1
    80002056:	fffff097          	auipc	ra,0xfffff
    8000205a:	cec080e7          	jalr	-788(ra) # 80000d42 <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    8000205e:	18848493          	addi	s1,s1,392
    80002062:	01348b63          	beq	s1,s3,80002078 <scheduler+0x92>
      acquire(&p->lock);
    80002066:	8526                	mv	a0,s1
    80002068:	fffff097          	auipc	ra,0xfffff
    8000206c:	c26080e7          	jalr	-986(ra) # 80000c8e <acquire>
      if(p->state == RUNNABLE) {
    80002070:	4c9c                	lw	a5,24(s1)
    80002072:	ff2791e3          	bne	a5,s2,80002054 <scheduler+0x6e>
    80002076:	b7c9                	j	80002038 <scheduler+0x52>
    if(found == 0) {
    80002078:	000a9a63          	bnez	s5,8000208c <scheduler+0xa6>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000207c:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002080:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002084:	10079073          	csrw	sstatus,a5
      asm volatile("wfi");
    80002088:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000208c:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002090:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002094:	10079073          	csrw	sstatus,a5
    int found = 0;
    80002098:	4a81                	li	s5,0
    for(p = proc; p < &proc[NPROC]; p++) {
    8000209a:	00010497          	auipc	s1,0x10
    8000209e:	cce48493          	addi	s1,s1,-818 # 80011d68 <proc>
      if(p->state == RUNNABLE) {
    800020a2:	4909                	li	s2,2
    800020a4:	b7c9                	j	80002066 <scheduler+0x80>

00000000800020a6 <sched>:
{
    800020a6:	7179                	addi	sp,sp,-48
    800020a8:	f406                	sd	ra,40(sp)
    800020aa:	f022                	sd	s0,32(sp)
    800020ac:	ec26                	sd	s1,24(sp)
    800020ae:	e84a                	sd	s2,16(sp)
    800020b0:	e44e                	sd	s3,8(sp)
    800020b2:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    800020b4:	00000097          	auipc	ra,0x0
    800020b8:	9a8080e7          	jalr	-1624(ra) # 80001a5c <myproc>
    800020bc:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    800020be:	fffff097          	auipc	ra,0xfffff
    800020c2:	b56080e7          	jalr	-1194(ra) # 80000c14 <holding>
    800020c6:	c93d                	beqz	a0,8000213c <sched+0x96>
  asm volatile("mv %0, tp" : "=r" (x) );
    800020c8:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    800020ca:	2781                	sext.w	a5,a5
    800020cc:	079e                	slli	a5,a5,0x7
    800020ce:	00010717          	auipc	a4,0x10
    800020d2:	88270713          	addi	a4,a4,-1918 # 80011950 <pid_lock>
    800020d6:	97ba                	add	a5,a5,a4
    800020d8:	0907a703          	lw	a4,144(a5)
    800020dc:	4785                	li	a5,1
    800020de:	06f71763          	bne	a4,a5,8000214c <sched+0xa6>
  if(p->state == RUNNING)
    800020e2:	4c98                	lw	a4,24(s1)
    800020e4:	478d                	li	a5,3
    800020e6:	06f70b63          	beq	a4,a5,8000215c <sched+0xb6>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800020ea:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800020ee:	8b89                	andi	a5,a5,2
  if(intr_get())
    800020f0:	efb5                	bnez	a5,8000216c <sched+0xc6>
  asm volatile("mv %0, tp" : "=r" (x) );
    800020f2:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    800020f4:	00010917          	auipc	s2,0x10
    800020f8:	85c90913          	addi	s2,s2,-1956 # 80011950 <pid_lock>
    800020fc:	2781                	sext.w	a5,a5
    800020fe:	079e                	slli	a5,a5,0x7
    80002100:	97ca                	add	a5,a5,s2
    80002102:	0947a983          	lw	s3,148(a5)
    80002106:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80002108:	2781                	sext.w	a5,a5
    8000210a:	079e                	slli	a5,a5,0x7
    8000210c:	00010597          	auipc	a1,0x10
    80002110:	86458593          	addi	a1,a1,-1948 # 80011970 <cpus+0x8>
    80002114:	95be                	add	a1,a1,a5
    80002116:	06048513          	addi	a0,s1,96
    8000211a:	00000097          	auipc	ra,0x0
    8000211e:	564080e7          	jalr	1380(ra) # 8000267e <swtch>
    80002122:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80002124:	2781                	sext.w	a5,a5
    80002126:	079e                	slli	a5,a5,0x7
    80002128:	97ca                	add	a5,a5,s2
    8000212a:	0937aa23          	sw	s3,148(a5)
}
    8000212e:	70a2                	ld	ra,40(sp)
    80002130:	7402                	ld	s0,32(sp)
    80002132:	64e2                	ld	s1,24(sp)
    80002134:	6942                	ld	s2,16(sp)
    80002136:	69a2                	ld	s3,8(sp)
    80002138:	6145                	addi	sp,sp,48
    8000213a:	8082                	ret
    panic("sched p->lock");
    8000213c:	00006517          	auipc	a0,0x6
    80002140:	0dc50513          	addi	a0,a0,220 # 80008218 <digits+0x1c0>
    80002144:	ffffe097          	auipc	ra,0xffffe
    80002148:	404080e7          	jalr	1028(ra) # 80000548 <panic>
    panic("sched locks");
    8000214c:	00006517          	auipc	a0,0x6
    80002150:	0dc50513          	addi	a0,a0,220 # 80008228 <digits+0x1d0>
    80002154:	ffffe097          	auipc	ra,0xffffe
    80002158:	3f4080e7          	jalr	1012(ra) # 80000548 <panic>
    panic("sched running");
    8000215c:	00006517          	auipc	a0,0x6
    80002160:	0dc50513          	addi	a0,a0,220 # 80008238 <digits+0x1e0>
    80002164:	ffffe097          	auipc	ra,0xffffe
    80002168:	3e4080e7          	jalr	996(ra) # 80000548 <panic>
    panic("sched interruptible");
    8000216c:	00006517          	auipc	a0,0x6
    80002170:	0dc50513          	addi	a0,a0,220 # 80008248 <digits+0x1f0>
    80002174:	ffffe097          	auipc	ra,0xffffe
    80002178:	3d4080e7          	jalr	980(ra) # 80000548 <panic>

000000008000217c <exit>:
{
    8000217c:	7179                	addi	sp,sp,-48
    8000217e:	f406                	sd	ra,40(sp)
    80002180:	f022                	sd	s0,32(sp)
    80002182:	ec26                	sd	s1,24(sp)
    80002184:	e84a                	sd	s2,16(sp)
    80002186:	e44e                	sd	s3,8(sp)
    80002188:	e052                	sd	s4,0(sp)
    8000218a:	1800                	addi	s0,sp,48
    8000218c:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    8000218e:	00000097          	auipc	ra,0x0
    80002192:	8ce080e7          	jalr	-1842(ra) # 80001a5c <myproc>
    80002196:	89aa                	mv	s3,a0
  if(p == initproc)
    80002198:	00007797          	auipc	a5,0x7
    8000219c:	e807b783          	ld	a5,-384(a5) # 80009018 <initproc>
    800021a0:	0d050493          	addi	s1,a0,208
    800021a4:	15050913          	addi	s2,a0,336
    800021a8:	02a79363          	bne	a5,a0,800021ce <exit+0x52>
    panic("init exiting");
    800021ac:	00006517          	auipc	a0,0x6
    800021b0:	0b450513          	addi	a0,a0,180 # 80008260 <digits+0x208>
    800021b4:	ffffe097          	auipc	ra,0xffffe
    800021b8:	394080e7          	jalr	916(ra) # 80000548 <panic>
      fileclose(f);
    800021bc:	00002097          	auipc	ra,0x2
    800021c0:	48c080e7          	jalr	1164(ra) # 80004648 <fileclose>
      p->ofile[fd] = 0;
    800021c4:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    800021c8:	04a1                	addi	s1,s1,8
    800021ca:	01248563          	beq	s1,s2,800021d4 <exit+0x58>
    if(p->ofile[fd]){
    800021ce:	6088                	ld	a0,0(s1)
    800021d0:	f575                	bnez	a0,800021bc <exit+0x40>
    800021d2:	bfdd                	j	800021c8 <exit+0x4c>
  begin_op();
    800021d4:	00002097          	auipc	ra,0x2
    800021d8:	fa2080e7          	jalr	-94(ra) # 80004176 <begin_op>
  iput(p->cwd);
    800021dc:	1509b503          	ld	a0,336(s3)
    800021e0:	00001097          	auipc	ra,0x1
    800021e4:	794080e7          	jalr	1940(ra) # 80003974 <iput>
  end_op();
    800021e8:	00002097          	auipc	ra,0x2
    800021ec:	00e080e7          	jalr	14(ra) # 800041f6 <end_op>
  p->cwd = 0;
    800021f0:	1409b823          	sd	zero,336(s3)
  acquire(&initproc->lock);
    800021f4:	00007497          	auipc	s1,0x7
    800021f8:	e2448493          	addi	s1,s1,-476 # 80009018 <initproc>
    800021fc:	6088                	ld	a0,0(s1)
    800021fe:	fffff097          	auipc	ra,0xfffff
    80002202:	a90080e7          	jalr	-1392(ra) # 80000c8e <acquire>
  wakeup1(initproc);
    80002206:	6088                	ld	a0,0(s1)
    80002208:	fffff097          	auipc	ra,0xfffff
    8000220c:	714080e7          	jalr	1812(ra) # 8000191c <wakeup1>
  release(&initproc->lock);
    80002210:	6088                	ld	a0,0(s1)
    80002212:	fffff097          	auipc	ra,0xfffff
    80002216:	b30080e7          	jalr	-1232(ra) # 80000d42 <release>
  acquire(&p->lock);
    8000221a:	854e                	mv	a0,s3
    8000221c:	fffff097          	auipc	ra,0xfffff
    80002220:	a72080e7          	jalr	-1422(ra) # 80000c8e <acquire>
  struct proc *original_parent = p->parent;
    80002224:	0209b483          	ld	s1,32(s3)
  release(&p->lock);
    80002228:	854e                	mv	a0,s3
    8000222a:	fffff097          	auipc	ra,0xfffff
    8000222e:	b18080e7          	jalr	-1256(ra) # 80000d42 <release>
  acquire(&original_parent->lock);
    80002232:	8526                	mv	a0,s1
    80002234:	fffff097          	auipc	ra,0xfffff
    80002238:	a5a080e7          	jalr	-1446(ra) # 80000c8e <acquire>
  acquire(&p->lock);
    8000223c:	854e                	mv	a0,s3
    8000223e:	fffff097          	auipc	ra,0xfffff
    80002242:	a50080e7          	jalr	-1456(ra) # 80000c8e <acquire>
  reparent(p);
    80002246:	854e                	mv	a0,s3
    80002248:	00000097          	auipc	ra,0x0
    8000224c:	d38080e7          	jalr	-712(ra) # 80001f80 <reparent>
  wakeup1(original_parent);
    80002250:	8526                	mv	a0,s1
    80002252:	fffff097          	auipc	ra,0xfffff
    80002256:	6ca080e7          	jalr	1738(ra) # 8000191c <wakeup1>
  p->xstate = status;
    8000225a:	0349aa23          	sw	s4,52(s3)
  p->state = ZOMBIE;
    8000225e:	4791                	li	a5,4
    80002260:	00f9ac23          	sw	a5,24(s3)
  release(&original_parent->lock);
    80002264:	8526                	mv	a0,s1
    80002266:	fffff097          	auipc	ra,0xfffff
    8000226a:	adc080e7          	jalr	-1316(ra) # 80000d42 <release>
  sched();
    8000226e:	00000097          	auipc	ra,0x0
    80002272:	e38080e7          	jalr	-456(ra) # 800020a6 <sched>
  panic("zombie exit");
    80002276:	00006517          	auipc	a0,0x6
    8000227a:	ffa50513          	addi	a0,a0,-6 # 80008270 <digits+0x218>
    8000227e:	ffffe097          	auipc	ra,0xffffe
    80002282:	2ca080e7          	jalr	714(ra) # 80000548 <panic>

0000000080002286 <yield>:
{
    80002286:	1101                	addi	sp,sp,-32
    80002288:	ec06                	sd	ra,24(sp)
    8000228a:	e822                	sd	s0,16(sp)
    8000228c:	e426                	sd	s1,8(sp)
    8000228e:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80002290:	fffff097          	auipc	ra,0xfffff
    80002294:	7cc080e7          	jalr	1996(ra) # 80001a5c <myproc>
    80002298:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000229a:	fffff097          	auipc	ra,0xfffff
    8000229e:	9f4080e7          	jalr	-1548(ra) # 80000c8e <acquire>
  p->state = RUNNABLE;
    800022a2:	4789                	li	a5,2
    800022a4:	cc9c                	sw	a5,24(s1)
  sched();
    800022a6:	00000097          	auipc	ra,0x0
    800022aa:	e00080e7          	jalr	-512(ra) # 800020a6 <sched>
  release(&p->lock);
    800022ae:	8526                	mv	a0,s1
    800022b0:	fffff097          	auipc	ra,0xfffff
    800022b4:	a92080e7          	jalr	-1390(ra) # 80000d42 <release>
}
    800022b8:	60e2                	ld	ra,24(sp)
    800022ba:	6442                	ld	s0,16(sp)
    800022bc:	64a2                	ld	s1,8(sp)
    800022be:	6105                	addi	sp,sp,32
    800022c0:	8082                	ret

00000000800022c2 <sleep>:
{
    800022c2:	7179                	addi	sp,sp,-48
    800022c4:	f406                	sd	ra,40(sp)
    800022c6:	f022                	sd	s0,32(sp)
    800022c8:	ec26                	sd	s1,24(sp)
    800022ca:	e84a                	sd	s2,16(sp)
    800022cc:	e44e                	sd	s3,8(sp)
    800022ce:	1800                	addi	s0,sp,48
    800022d0:	89aa                	mv	s3,a0
    800022d2:	892e                	mv	s2,a1
  struct proc *p = myproc();
    800022d4:	fffff097          	auipc	ra,0xfffff
    800022d8:	788080e7          	jalr	1928(ra) # 80001a5c <myproc>
    800022dc:	84aa                	mv	s1,a0
  if(lk != &p->lock){  //DOC: sleeplock0
    800022de:	05250663          	beq	a0,s2,8000232a <sleep+0x68>
    acquire(&p->lock);  //DOC: sleeplock1
    800022e2:	fffff097          	auipc	ra,0xfffff
    800022e6:	9ac080e7          	jalr	-1620(ra) # 80000c8e <acquire>
    release(lk);
    800022ea:	854a                	mv	a0,s2
    800022ec:	fffff097          	auipc	ra,0xfffff
    800022f0:	a56080e7          	jalr	-1450(ra) # 80000d42 <release>
  p->chan = chan;
    800022f4:	0334b423          	sd	s3,40(s1)
  p->state = SLEEPING;
    800022f8:	4785                	li	a5,1
    800022fa:	cc9c                	sw	a5,24(s1)
  sched();
    800022fc:	00000097          	auipc	ra,0x0
    80002300:	daa080e7          	jalr	-598(ra) # 800020a6 <sched>
  p->chan = 0;
    80002304:	0204b423          	sd	zero,40(s1)
    release(&p->lock);
    80002308:	8526                	mv	a0,s1
    8000230a:	fffff097          	auipc	ra,0xfffff
    8000230e:	a38080e7          	jalr	-1480(ra) # 80000d42 <release>
    acquire(lk);
    80002312:	854a                	mv	a0,s2
    80002314:	fffff097          	auipc	ra,0xfffff
    80002318:	97a080e7          	jalr	-1670(ra) # 80000c8e <acquire>
}
    8000231c:	70a2                	ld	ra,40(sp)
    8000231e:	7402                	ld	s0,32(sp)
    80002320:	64e2                	ld	s1,24(sp)
    80002322:	6942                	ld	s2,16(sp)
    80002324:	69a2                	ld	s3,8(sp)
    80002326:	6145                	addi	sp,sp,48
    80002328:	8082                	ret
  p->chan = chan;
    8000232a:	03353423          	sd	s3,40(a0)
  p->state = SLEEPING;
    8000232e:	4785                	li	a5,1
    80002330:	cd1c                	sw	a5,24(a0)
  sched();
    80002332:	00000097          	auipc	ra,0x0
    80002336:	d74080e7          	jalr	-652(ra) # 800020a6 <sched>
  p->chan = 0;
    8000233a:	0204b423          	sd	zero,40(s1)
  if(lk != &p->lock){
    8000233e:	bff9                	j	8000231c <sleep+0x5a>

0000000080002340 <wait>:
{
    80002340:	715d                	addi	sp,sp,-80
    80002342:	e486                	sd	ra,72(sp)
    80002344:	e0a2                	sd	s0,64(sp)
    80002346:	fc26                	sd	s1,56(sp)
    80002348:	f84a                	sd	s2,48(sp)
    8000234a:	f44e                	sd	s3,40(sp)
    8000234c:	f052                	sd	s4,32(sp)
    8000234e:	ec56                	sd	s5,24(sp)
    80002350:	e85a                	sd	s6,16(sp)
    80002352:	e45e                	sd	s7,8(sp)
    80002354:	e062                	sd	s8,0(sp)
    80002356:	0880                	addi	s0,sp,80
    80002358:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    8000235a:	fffff097          	auipc	ra,0xfffff
    8000235e:	702080e7          	jalr	1794(ra) # 80001a5c <myproc>
    80002362:	892a                	mv	s2,a0
  acquire(&p->lock);
    80002364:	8c2a                	mv	s8,a0
    80002366:	fffff097          	auipc	ra,0xfffff
    8000236a:	928080e7          	jalr	-1752(ra) # 80000c8e <acquire>
    havekids = 0;
    8000236e:	4b81                	li	s7,0
        if(np->state == ZOMBIE){
    80002370:	4a11                	li	s4,4
    for(np = proc; np < &proc[NPROC]; np++){
    80002372:	00016997          	auipc	s3,0x16
    80002376:	bf698993          	addi	s3,s3,-1034 # 80017f68 <tickslock>
        havekids = 1;
    8000237a:	4a85                	li	s5,1
    havekids = 0;
    8000237c:	875e                	mv	a4,s7
    for(np = proc; np < &proc[NPROC]; np++){
    8000237e:	00010497          	auipc	s1,0x10
    80002382:	9ea48493          	addi	s1,s1,-1558 # 80011d68 <proc>
    80002386:	a08d                	j	800023e8 <wait+0xa8>
          pid = np->pid;
    80002388:	0384a983          	lw	s3,56(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&np->xstate,
    8000238c:	000b0e63          	beqz	s6,800023a8 <wait+0x68>
    80002390:	4691                	li	a3,4
    80002392:	03448613          	addi	a2,s1,52
    80002396:	85da                	mv	a1,s6
    80002398:	05093503          	ld	a0,80(s2)
    8000239c:	fffff097          	auipc	ra,0xfffff
    800023a0:	3b4080e7          	jalr	948(ra) # 80001750 <copyout>
    800023a4:	02054263          	bltz	a0,800023c8 <wait+0x88>
          freeproc(np);
    800023a8:	8526                	mv	a0,s1
    800023aa:	00000097          	auipc	ra,0x0
    800023ae:	864080e7          	jalr	-1948(ra) # 80001c0e <freeproc>
          release(&np->lock);
    800023b2:	8526                	mv	a0,s1
    800023b4:	fffff097          	auipc	ra,0xfffff
    800023b8:	98e080e7          	jalr	-1650(ra) # 80000d42 <release>
          release(&p->lock);
    800023bc:	854a                	mv	a0,s2
    800023be:	fffff097          	auipc	ra,0xfffff
    800023c2:	984080e7          	jalr	-1660(ra) # 80000d42 <release>
          return pid;
    800023c6:	a8a9                	j	80002420 <wait+0xe0>
            release(&np->lock);
    800023c8:	8526                	mv	a0,s1
    800023ca:	fffff097          	auipc	ra,0xfffff
    800023ce:	978080e7          	jalr	-1672(ra) # 80000d42 <release>
            release(&p->lock);
    800023d2:	854a                	mv	a0,s2
    800023d4:	fffff097          	auipc	ra,0xfffff
    800023d8:	96e080e7          	jalr	-1682(ra) # 80000d42 <release>
            return -1;
    800023dc:	59fd                	li	s3,-1
    800023de:	a089                	j	80002420 <wait+0xe0>
    for(np = proc; np < &proc[NPROC]; np++){
    800023e0:	18848493          	addi	s1,s1,392
    800023e4:	03348463          	beq	s1,s3,8000240c <wait+0xcc>
      if(np->parent == p){
    800023e8:	709c                	ld	a5,32(s1)
    800023ea:	ff279be3          	bne	a5,s2,800023e0 <wait+0xa0>
        acquire(&np->lock);
    800023ee:	8526                	mv	a0,s1
    800023f0:	fffff097          	auipc	ra,0xfffff
    800023f4:	89e080e7          	jalr	-1890(ra) # 80000c8e <acquire>
        if(np->state == ZOMBIE){
    800023f8:	4c9c                	lw	a5,24(s1)
    800023fa:	f94787e3          	beq	a5,s4,80002388 <wait+0x48>
        release(&np->lock);
    800023fe:	8526                	mv	a0,s1
    80002400:	fffff097          	auipc	ra,0xfffff
    80002404:	942080e7          	jalr	-1726(ra) # 80000d42 <release>
        havekids = 1;
    80002408:	8756                	mv	a4,s5
    8000240a:	bfd9                	j	800023e0 <wait+0xa0>
    if(!havekids || p->killed){
    8000240c:	c701                	beqz	a4,80002414 <wait+0xd4>
    8000240e:	03092783          	lw	a5,48(s2)
    80002412:	c785                	beqz	a5,8000243a <wait+0xfa>
      release(&p->lock);
    80002414:	854a                	mv	a0,s2
    80002416:	fffff097          	auipc	ra,0xfffff
    8000241a:	92c080e7          	jalr	-1748(ra) # 80000d42 <release>
      return -1;
    8000241e:	59fd                	li	s3,-1
}
    80002420:	854e                	mv	a0,s3
    80002422:	60a6                	ld	ra,72(sp)
    80002424:	6406                	ld	s0,64(sp)
    80002426:	74e2                	ld	s1,56(sp)
    80002428:	7942                	ld	s2,48(sp)
    8000242a:	79a2                	ld	s3,40(sp)
    8000242c:	7a02                	ld	s4,32(sp)
    8000242e:	6ae2                	ld	s5,24(sp)
    80002430:	6b42                	ld	s6,16(sp)
    80002432:	6ba2                	ld	s7,8(sp)
    80002434:	6c02                	ld	s8,0(sp)
    80002436:	6161                	addi	sp,sp,80
    80002438:	8082                	ret
    sleep(p, &p->lock);  //DOC: wait-sleep
    8000243a:	85e2                	mv	a1,s8
    8000243c:	854a                	mv	a0,s2
    8000243e:	00000097          	auipc	ra,0x0
    80002442:	e84080e7          	jalr	-380(ra) # 800022c2 <sleep>
    havekids = 0;
    80002446:	bf1d                	j	8000237c <wait+0x3c>

0000000080002448 <wakeup>:
{
    80002448:	7139                	addi	sp,sp,-64
    8000244a:	fc06                	sd	ra,56(sp)
    8000244c:	f822                	sd	s0,48(sp)
    8000244e:	f426                	sd	s1,40(sp)
    80002450:	f04a                	sd	s2,32(sp)
    80002452:	ec4e                	sd	s3,24(sp)
    80002454:	e852                	sd	s4,16(sp)
    80002456:	e456                	sd	s5,8(sp)
    80002458:	0080                	addi	s0,sp,64
    8000245a:	8a2a                	mv	s4,a0
  for(p = proc; p < &proc[NPROC]; p++) {
    8000245c:	00010497          	auipc	s1,0x10
    80002460:	90c48493          	addi	s1,s1,-1780 # 80011d68 <proc>
    if(p->state == SLEEPING && p->chan == chan) {
    80002464:	4985                	li	s3,1
      p->state = RUNNABLE;
    80002466:	4a89                	li	s5,2
  for(p = proc; p < &proc[NPROC]; p++) {
    80002468:	00016917          	auipc	s2,0x16
    8000246c:	b0090913          	addi	s2,s2,-1280 # 80017f68 <tickslock>
    80002470:	a821                	j	80002488 <wakeup+0x40>
      p->state = RUNNABLE;
    80002472:	0154ac23          	sw	s5,24(s1)
    release(&p->lock);
    80002476:	8526                	mv	a0,s1
    80002478:	fffff097          	auipc	ra,0xfffff
    8000247c:	8ca080e7          	jalr	-1846(ra) # 80000d42 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80002480:	18848493          	addi	s1,s1,392
    80002484:	01248e63          	beq	s1,s2,800024a0 <wakeup+0x58>
    acquire(&p->lock);
    80002488:	8526                	mv	a0,s1
    8000248a:	fffff097          	auipc	ra,0xfffff
    8000248e:	804080e7          	jalr	-2044(ra) # 80000c8e <acquire>
    if(p->state == SLEEPING && p->chan == chan) {
    80002492:	4c9c                	lw	a5,24(s1)
    80002494:	ff3791e3          	bne	a5,s3,80002476 <wakeup+0x2e>
    80002498:	749c                	ld	a5,40(s1)
    8000249a:	fd479ee3          	bne	a5,s4,80002476 <wakeup+0x2e>
    8000249e:	bfd1                	j	80002472 <wakeup+0x2a>
}
    800024a0:	70e2                	ld	ra,56(sp)
    800024a2:	7442                	ld	s0,48(sp)
    800024a4:	74a2                	ld	s1,40(sp)
    800024a6:	7902                	ld	s2,32(sp)
    800024a8:	69e2                	ld	s3,24(sp)
    800024aa:	6a42                	ld	s4,16(sp)
    800024ac:	6aa2                	ld	s5,8(sp)
    800024ae:	6121                	addi	sp,sp,64
    800024b0:	8082                	ret

00000000800024b2 <kill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kill(int pid)
{
    800024b2:	7179                	addi	sp,sp,-48
    800024b4:	f406                	sd	ra,40(sp)
    800024b6:	f022                	sd	s0,32(sp)
    800024b8:	ec26                	sd	s1,24(sp)
    800024ba:	e84a                	sd	s2,16(sp)
    800024bc:	e44e                	sd	s3,8(sp)
    800024be:	1800                	addi	s0,sp,48
    800024c0:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    800024c2:	00010497          	auipc	s1,0x10
    800024c6:	8a648493          	addi	s1,s1,-1882 # 80011d68 <proc>
    800024ca:	00016997          	auipc	s3,0x16
    800024ce:	a9e98993          	addi	s3,s3,-1378 # 80017f68 <tickslock>
    acquire(&p->lock);
    800024d2:	8526                	mv	a0,s1
    800024d4:	ffffe097          	auipc	ra,0xffffe
    800024d8:	7ba080e7          	jalr	1978(ra) # 80000c8e <acquire>
    if(p->pid == pid){
    800024dc:	5c9c                	lw	a5,56(s1)
    800024de:	01278d63          	beq	a5,s2,800024f8 <kill+0x46>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800024e2:	8526                	mv	a0,s1
    800024e4:	fffff097          	auipc	ra,0xfffff
    800024e8:	85e080e7          	jalr	-1954(ra) # 80000d42 <release>
  for(p = proc; p < &proc[NPROC]; p++){
    800024ec:	18848493          	addi	s1,s1,392
    800024f0:	ff3491e3          	bne	s1,s3,800024d2 <kill+0x20>
  }
  return -1;
    800024f4:	557d                	li	a0,-1
    800024f6:	a829                	j	80002510 <kill+0x5e>
      p->killed = 1;
    800024f8:	4785                	li	a5,1
    800024fa:	d89c                	sw	a5,48(s1)
      if(p->state == SLEEPING){
    800024fc:	4c98                	lw	a4,24(s1)
    800024fe:	4785                	li	a5,1
    80002500:	00f70f63          	beq	a4,a5,8000251e <kill+0x6c>
      release(&p->lock);
    80002504:	8526                	mv	a0,s1
    80002506:	fffff097          	auipc	ra,0xfffff
    8000250a:	83c080e7          	jalr	-1988(ra) # 80000d42 <release>
      return 0;
    8000250e:	4501                	li	a0,0
}
    80002510:	70a2                	ld	ra,40(sp)
    80002512:	7402                	ld	s0,32(sp)
    80002514:	64e2                	ld	s1,24(sp)
    80002516:	6942                	ld	s2,16(sp)
    80002518:	69a2                	ld	s3,8(sp)
    8000251a:	6145                	addi	sp,sp,48
    8000251c:	8082                	ret
        p->state = RUNNABLE;
    8000251e:	4789                	li	a5,2
    80002520:	cc9c                	sw	a5,24(s1)
    80002522:	b7cd                	j	80002504 <kill+0x52>

0000000080002524 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002524:	7179                	addi	sp,sp,-48
    80002526:	f406                	sd	ra,40(sp)
    80002528:	f022                	sd	s0,32(sp)
    8000252a:	ec26                	sd	s1,24(sp)
    8000252c:	e84a                	sd	s2,16(sp)
    8000252e:	e44e                	sd	s3,8(sp)
    80002530:	e052                	sd	s4,0(sp)
    80002532:	1800                	addi	s0,sp,48
    80002534:	84aa                	mv	s1,a0
    80002536:	892e                	mv	s2,a1
    80002538:	89b2                	mv	s3,a2
    8000253a:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    8000253c:	fffff097          	auipc	ra,0xfffff
    80002540:	520080e7          	jalr	1312(ra) # 80001a5c <myproc>
  if(user_dst){
    80002544:	c08d                	beqz	s1,80002566 <either_copyout+0x42>
    return copyout(p->pagetable, dst, src, len);
    80002546:	86d2                	mv	a3,s4
    80002548:	864e                	mv	a2,s3
    8000254a:	85ca                	mv	a1,s2
    8000254c:	6928                	ld	a0,80(a0)
    8000254e:	fffff097          	auipc	ra,0xfffff
    80002552:	202080e7          	jalr	514(ra) # 80001750 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80002556:	70a2                	ld	ra,40(sp)
    80002558:	7402                	ld	s0,32(sp)
    8000255a:	64e2                	ld	s1,24(sp)
    8000255c:	6942                	ld	s2,16(sp)
    8000255e:	69a2                	ld	s3,8(sp)
    80002560:	6a02                	ld	s4,0(sp)
    80002562:	6145                	addi	sp,sp,48
    80002564:	8082                	ret
    memmove((char *)dst, src, len);
    80002566:	000a061b          	sext.w	a2,s4
    8000256a:	85ce                	mv	a1,s3
    8000256c:	854a                	mv	a0,s2
    8000256e:	fffff097          	auipc	ra,0xfffff
    80002572:	87c080e7          	jalr	-1924(ra) # 80000dea <memmove>
    return 0;
    80002576:	8526                	mv	a0,s1
    80002578:	bff9                	j	80002556 <either_copyout+0x32>

000000008000257a <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    8000257a:	7179                	addi	sp,sp,-48
    8000257c:	f406                	sd	ra,40(sp)
    8000257e:	f022                	sd	s0,32(sp)
    80002580:	ec26                	sd	s1,24(sp)
    80002582:	e84a                	sd	s2,16(sp)
    80002584:	e44e                	sd	s3,8(sp)
    80002586:	e052                	sd	s4,0(sp)
    80002588:	1800                	addi	s0,sp,48
    8000258a:	892a                	mv	s2,a0
    8000258c:	84ae                	mv	s1,a1
    8000258e:	89b2                	mv	s3,a2
    80002590:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80002592:	fffff097          	auipc	ra,0xfffff
    80002596:	4ca080e7          	jalr	1226(ra) # 80001a5c <myproc>
  if(user_src){
    8000259a:	c08d                	beqz	s1,800025bc <either_copyin+0x42>
    return copyin(p->pagetable, dst, src, len);
    8000259c:	86d2                	mv	a3,s4
    8000259e:	864e                	mv	a2,s3
    800025a0:	85ca                	mv	a1,s2
    800025a2:	6928                	ld	a0,80(a0)
    800025a4:	fffff097          	auipc	ra,0xfffff
    800025a8:	238080e7          	jalr	568(ra) # 800017dc <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    800025ac:	70a2                	ld	ra,40(sp)
    800025ae:	7402                	ld	s0,32(sp)
    800025b0:	64e2                	ld	s1,24(sp)
    800025b2:	6942                	ld	s2,16(sp)
    800025b4:	69a2                	ld	s3,8(sp)
    800025b6:	6a02                	ld	s4,0(sp)
    800025b8:	6145                	addi	sp,sp,48
    800025ba:	8082                	ret
    memmove(dst, (char*)src, len);
    800025bc:	000a061b          	sext.w	a2,s4
    800025c0:	85ce                	mv	a1,s3
    800025c2:	854a                	mv	a0,s2
    800025c4:	fffff097          	auipc	ra,0xfffff
    800025c8:	826080e7          	jalr	-2010(ra) # 80000dea <memmove>
    return 0;
    800025cc:	8526                	mv	a0,s1
    800025ce:	bff9                	j	800025ac <either_copyin+0x32>

00000000800025d0 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    800025d0:	715d                	addi	sp,sp,-80
    800025d2:	e486                	sd	ra,72(sp)
    800025d4:	e0a2                	sd	s0,64(sp)
    800025d6:	fc26                	sd	s1,56(sp)
    800025d8:	f84a                	sd	s2,48(sp)
    800025da:	f44e                	sd	s3,40(sp)
    800025dc:	f052                	sd	s4,32(sp)
    800025de:	ec56                	sd	s5,24(sp)
    800025e0:	e85a                	sd	s6,16(sp)
    800025e2:	e45e                	sd	s7,8(sp)
    800025e4:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    800025e6:	00006517          	auipc	a0,0x6
    800025ea:	afa50513          	addi	a0,a0,-1286 # 800080e0 <digits+0x88>
    800025ee:	ffffe097          	auipc	ra,0xffffe
    800025f2:	fa4080e7          	jalr	-92(ra) # 80000592 <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    800025f6:	00010497          	auipc	s1,0x10
    800025fa:	8ca48493          	addi	s1,s1,-1846 # 80011ec0 <proc+0x158>
    800025fe:	00016917          	auipc	s2,0x16
    80002602:	ac290913          	addi	s2,s2,-1342 # 800180c0 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002606:	4b11                	li	s6,4
      state = states[p->state];
    else
      state = "???";
    80002608:	00006997          	auipc	s3,0x6
    8000260c:	c7898993          	addi	s3,s3,-904 # 80008280 <digits+0x228>
    printf("%d %s %s", p->pid, state, p->name);
    80002610:	00006a97          	auipc	s5,0x6
    80002614:	c78a8a93          	addi	s5,s5,-904 # 80008288 <digits+0x230>
    printf("\n");
    80002618:	00006a17          	auipc	s4,0x6
    8000261c:	ac8a0a13          	addi	s4,s4,-1336 # 800080e0 <digits+0x88>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002620:	00006b97          	auipc	s7,0x6
    80002624:	ca0b8b93          	addi	s7,s7,-864 # 800082c0 <states.1711>
    80002628:	a00d                	j	8000264a <procdump+0x7a>
    printf("%d %s %s", p->pid, state, p->name);
    8000262a:	ee06a583          	lw	a1,-288(a3)
    8000262e:	8556                	mv	a0,s5
    80002630:	ffffe097          	auipc	ra,0xffffe
    80002634:	f62080e7          	jalr	-158(ra) # 80000592 <printf>
    printf("\n");
    80002638:	8552                	mv	a0,s4
    8000263a:	ffffe097          	auipc	ra,0xffffe
    8000263e:	f58080e7          	jalr	-168(ra) # 80000592 <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002642:	18848493          	addi	s1,s1,392
    80002646:	03248163          	beq	s1,s2,80002668 <procdump+0x98>
    if(p->state == UNUSED)
    8000264a:	86a6                	mv	a3,s1
    8000264c:	ec04a783          	lw	a5,-320(s1)
    80002650:	dbed                	beqz	a5,80002642 <procdump+0x72>
      state = "???";
    80002652:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002654:	fcfb6be3          	bltu	s6,a5,8000262a <procdump+0x5a>
    80002658:	1782                	slli	a5,a5,0x20
    8000265a:	9381                	srli	a5,a5,0x20
    8000265c:	078e                	slli	a5,a5,0x3
    8000265e:	97de                	add	a5,a5,s7
    80002660:	6390                	ld	a2,0(a5)
    80002662:	f661                	bnez	a2,8000262a <procdump+0x5a>
      state = "???";
    80002664:	864e                	mv	a2,s3
    80002666:	b7d1                	j	8000262a <procdump+0x5a>
  }
}
    80002668:	60a6                	ld	ra,72(sp)
    8000266a:	6406                	ld	s0,64(sp)
    8000266c:	74e2                	ld	s1,56(sp)
    8000266e:	7942                	ld	s2,48(sp)
    80002670:	79a2                	ld	s3,40(sp)
    80002672:	7a02                	ld	s4,32(sp)
    80002674:	6ae2                	ld	s5,24(sp)
    80002676:	6b42                	ld	s6,16(sp)
    80002678:	6ba2                	ld	s7,8(sp)
    8000267a:	6161                	addi	sp,sp,80
    8000267c:	8082                	ret

000000008000267e <swtch>:
    8000267e:	00153023          	sd	ra,0(a0)
    80002682:	00253423          	sd	sp,8(a0)
    80002686:	e900                	sd	s0,16(a0)
    80002688:	ed04                	sd	s1,24(a0)
    8000268a:	03253023          	sd	s2,32(a0)
    8000268e:	03353423          	sd	s3,40(a0)
    80002692:	03453823          	sd	s4,48(a0)
    80002696:	03553c23          	sd	s5,56(a0)
    8000269a:	05653023          	sd	s6,64(a0)
    8000269e:	05753423          	sd	s7,72(a0)
    800026a2:	05853823          	sd	s8,80(a0)
    800026a6:	05953c23          	sd	s9,88(a0)
    800026aa:	07a53023          	sd	s10,96(a0)
    800026ae:	07b53423          	sd	s11,104(a0)
    800026b2:	0005b083          	ld	ra,0(a1)
    800026b6:	0085b103          	ld	sp,8(a1)
    800026ba:	6980                	ld	s0,16(a1)
    800026bc:	6d84                	ld	s1,24(a1)
    800026be:	0205b903          	ld	s2,32(a1)
    800026c2:	0285b983          	ld	s3,40(a1)
    800026c6:	0305ba03          	ld	s4,48(a1)
    800026ca:	0385ba83          	ld	s5,56(a1)
    800026ce:	0405bb03          	ld	s6,64(a1)
    800026d2:	0485bb83          	ld	s7,72(a1)
    800026d6:	0505bc03          	ld	s8,80(a1)
    800026da:	0585bc83          	ld	s9,88(a1)
    800026de:	0605bd03          	ld	s10,96(a1)
    800026e2:	0685bd83          	ld	s11,104(a1)
    800026e6:	8082                	ret

00000000800026e8 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800026e8:	1141                	addi	sp,sp,-16
    800026ea:	e406                	sd	ra,8(sp)
    800026ec:	e022                	sd	s0,0(sp)
    800026ee:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800026f0:	00006597          	auipc	a1,0x6
    800026f4:	bf858593          	addi	a1,a1,-1032 # 800082e8 <states.1711+0x28>
    800026f8:	00016517          	auipc	a0,0x16
    800026fc:	87050513          	addi	a0,a0,-1936 # 80017f68 <tickslock>
    80002700:	ffffe097          	auipc	ra,0xffffe
    80002704:	4fe080e7          	jalr	1278(ra) # 80000bfe <initlock>
}
    80002708:	60a2                	ld	ra,8(sp)
    8000270a:	6402                	ld	s0,0(sp)
    8000270c:	0141                	addi	sp,sp,16
    8000270e:	8082                	ret

0000000080002710 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80002710:	1141                	addi	sp,sp,-16
    80002712:	e422                	sd	s0,8(sp)
    80002714:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002716:	00003797          	auipc	a5,0x3
    8000271a:	59a78793          	addi	a5,a5,1434 # 80005cb0 <kernelvec>
    8000271e:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002722:	6422                	ld	s0,8(sp)
    80002724:	0141                	addi	sp,sp,16
    80002726:	8082                	ret

0000000080002728 <usertrapret>:
//
// return to user space
//
void
usertrapret(void)
{
    80002728:	1141                	addi	sp,sp,-16
    8000272a:	e406                	sd	ra,8(sp)
    8000272c:	e022                	sd	s0,0(sp)
    8000272e:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80002730:	fffff097          	auipc	ra,0xfffff
    80002734:	32c080e7          	jalr	812(ra) # 80001a5c <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002738:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    8000273c:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000273e:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(), so turn off interrupts until
  // we're back in user space, where usertrap() is correct.
  intr_off();

  // send syscalls, interrupts, and exceptions to trampoline.S
  w_stvec(TRAMPOLINE + (uservec - trampoline));
    80002742:	00005617          	auipc	a2,0x5
    80002746:	8be60613          	addi	a2,a2,-1858 # 80007000 <_trampoline>
    8000274a:	00005697          	auipc	a3,0x5
    8000274e:	8b668693          	addi	a3,a3,-1866 # 80007000 <_trampoline>
    80002752:	8e91                	sub	a3,a3,a2
    80002754:	040007b7          	lui	a5,0x4000
    80002758:	17fd                	addi	a5,a5,-1
    8000275a:	07b2                	slli	a5,a5,0xc
    8000275c:	96be                	add	a3,a3,a5
  asm volatile("csrw stvec, %0" : : "r" (x));
    8000275e:	10569073          	csrw	stvec,a3

  // set up trapframe values that uservec will need when
  // the process next re-enters the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002762:	6d38                	ld	a4,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    80002764:	180026f3          	csrr	a3,satp
    80002768:	e314                	sd	a3,0(a4)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    8000276a:	6d38                	ld	a4,88(a0)
    8000276c:	6134                	ld	a3,64(a0)
    8000276e:	6585                	lui	a1,0x1
    80002770:	96ae                	add	a3,a3,a1
    80002772:	e714                	sd	a3,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80002774:	6d38                	ld	a4,88(a0)
    80002776:	00000697          	auipc	a3,0x0
    8000277a:	13868693          	addi	a3,a3,312 # 800028ae <usertrap>
    8000277e:	eb14                	sd	a3,16(a4)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    80002780:	6d38                	ld	a4,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    80002782:	8692                	mv	a3,tp
    80002784:	f314                	sd	a3,32(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002786:	100026f3          	csrr	a3,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    8000278a:	eff6f693          	andi	a3,a3,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    8000278e:	0206e693          	ori	a3,a3,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002792:	10069073          	csrw	sstatus,a3
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002796:	6d38                	ld	a4,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002798:	6f18                	ld	a4,24(a4)
    8000279a:	14171073          	csrw	sepc,a4

  // tell trampoline.S the user page table to switch to.
  uint64 satp = MAKE_SATP(p->pagetable);
    8000279e:	692c                	ld	a1,80(a0)
    800027a0:	81b1                	srli	a1,a1,0xc

  // jump to trampoline.S at the top of memory, which 
  // switches to the user page table, restores user registers,
  // and switches to user mode with sret.
  uint64 fn = TRAMPOLINE + (userret - trampoline);
    800027a2:	00005717          	auipc	a4,0x5
    800027a6:	8ee70713          	addi	a4,a4,-1810 # 80007090 <userret>
    800027aa:	8f11                	sub	a4,a4,a2
    800027ac:	97ba                	add	a5,a5,a4
  ((void (*)(uint64,uint64))fn)(TRAPFRAME, satp);
    800027ae:	577d                	li	a4,-1
    800027b0:	177e                	slli	a4,a4,0x3f
    800027b2:	8dd9                	or	a1,a1,a4
    800027b4:	02000537          	lui	a0,0x2000
    800027b8:	157d                	addi	a0,a0,-1
    800027ba:	0536                	slli	a0,a0,0xd
    800027bc:	9782                	jalr	a5
}
    800027be:	60a2                	ld	ra,8(sp)
    800027c0:	6402                	ld	s0,0(sp)
    800027c2:	0141                	addi	sp,sp,16
    800027c4:	8082                	ret

00000000800027c6 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800027c6:	1101                	addi	sp,sp,-32
    800027c8:	ec06                	sd	ra,24(sp)
    800027ca:	e822                	sd	s0,16(sp)
    800027cc:	e426                	sd	s1,8(sp)
    800027ce:	1000                	addi	s0,sp,32
  acquire(&tickslock);
    800027d0:	00015497          	auipc	s1,0x15
    800027d4:	79848493          	addi	s1,s1,1944 # 80017f68 <tickslock>
    800027d8:	8526                	mv	a0,s1
    800027da:	ffffe097          	auipc	ra,0xffffe
    800027de:	4b4080e7          	jalr	1204(ra) # 80000c8e <acquire>
  ticks++;
    800027e2:	00007517          	auipc	a0,0x7
    800027e6:	83e50513          	addi	a0,a0,-1986 # 80009020 <ticks>
    800027ea:	411c                	lw	a5,0(a0)
    800027ec:	2785                	addiw	a5,a5,1
    800027ee:	c11c                	sw	a5,0(a0)
  wakeup(&ticks);
    800027f0:	00000097          	auipc	ra,0x0
    800027f4:	c58080e7          	jalr	-936(ra) # 80002448 <wakeup>
  release(&tickslock);
    800027f8:	8526                	mv	a0,s1
    800027fa:	ffffe097          	auipc	ra,0xffffe
    800027fe:	548080e7          	jalr	1352(ra) # 80000d42 <release>
}
    80002802:	60e2                	ld	ra,24(sp)
    80002804:	6442                	ld	s0,16(sp)
    80002806:	64a2                	ld	s1,8(sp)
    80002808:	6105                	addi	sp,sp,32
    8000280a:	8082                	ret

000000008000280c <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    8000280c:	1101                	addi	sp,sp,-32
    8000280e:	ec06                	sd	ra,24(sp)
    80002810:	e822                	sd	s0,16(sp)
    80002812:	e426                	sd	s1,8(sp)
    80002814:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002816:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if((scause & 0x8000000000000000L) &&
    8000281a:	00074d63          	bltz	a4,80002834 <devintr+0x28>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000001L){
    8000281e:	57fd                	li	a5,-1
    80002820:	17fe                	slli	a5,a5,0x3f
    80002822:	0785                	addi	a5,a5,1
    // the SSIP bit in sip.
    w_sip(r_sip() & ~2);

    return 2;
  } else {
    return 0;
    80002824:	4501                	li	a0,0
  } else if(scause == 0x8000000000000001L){
    80002826:	06f70363          	beq	a4,a5,8000288c <devintr+0x80>
  }
}
    8000282a:	60e2                	ld	ra,24(sp)
    8000282c:	6442                	ld	s0,16(sp)
    8000282e:	64a2                	ld	s1,8(sp)
    80002830:	6105                	addi	sp,sp,32
    80002832:	8082                	ret
     (scause & 0xff) == 9){
    80002834:	0ff77793          	andi	a5,a4,255
  if((scause & 0x8000000000000000L) &&
    80002838:	46a5                	li	a3,9
    8000283a:	fed792e3          	bne	a5,a3,8000281e <devintr+0x12>
    int irq = plic_claim();
    8000283e:	00003097          	auipc	ra,0x3
    80002842:	57a080e7          	jalr	1402(ra) # 80005db8 <plic_claim>
    80002846:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    80002848:	47a9                	li	a5,10
    8000284a:	02f50763          	beq	a0,a5,80002878 <devintr+0x6c>
    } else if(irq == VIRTIO0_IRQ){
    8000284e:	4785                	li	a5,1
    80002850:	02f50963          	beq	a0,a5,80002882 <devintr+0x76>
    return 1;
    80002854:	4505                	li	a0,1
    } else if(irq){
    80002856:	d8f1                	beqz	s1,8000282a <devintr+0x1e>
      printf("unexpected interrupt irq=%d\n", irq);
    80002858:	85a6                	mv	a1,s1
    8000285a:	00006517          	auipc	a0,0x6
    8000285e:	a9650513          	addi	a0,a0,-1386 # 800082f0 <states.1711+0x30>
    80002862:	ffffe097          	auipc	ra,0xffffe
    80002866:	d30080e7          	jalr	-720(ra) # 80000592 <printf>
      plic_complete(irq);
    8000286a:	8526                	mv	a0,s1
    8000286c:	00003097          	auipc	ra,0x3
    80002870:	570080e7          	jalr	1392(ra) # 80005ddc <plic_complete>
    return 1;
    80002874:	4505                	li	a0,1
    80002876:	bf55                	j	8000282a <devintr+0x1e>
      uartintr();
    80002878:	ffffe097          	auipc	ra,0xffffe
    8000287c:	1da080e7          	jalr	474(ra) # 80000a52 <uartintr>
    80002880:	b7ed                	j	8000286a <devintr+0x5e>
      virtio_disk_intr();
    80002882:	00004097          	auipc	ra,0x4
    80002886:	9f4080e7          	jalr	-1548(ra) # 80006276 <virtio_disk_intr>
    8000288a:	b7c5                	j	8000286a <devintr+0x5e>
    if(cpuid() == 0){
    8000288c:	fffff097          	auipc	ra,0xfffff
    80002890:	1a4080e7          	jalr	420(ra) # 80001a30 <cpuid>
    80002894:	c901                	beqz	a0,800028a4 <devintr+0x98>
  asm volatile("csrr %0, sip" : "=r" (x) );
    80002896:	144027f3          	csrr	a5,sip
    w_sip(r_sip() & ~2);
    8000289a:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sip, %0" : : "r" (x));
    8000289c:	14479073          	csrw	sip,a5
    return 2;
    800028a0:	4509                	li	a0,2
    800028a2:	b761                	j	8000282a <devintr+0x1e>
      clockintr();
    800028a4:	00000097          	auipc	ra,0x0
    800028a8:	f22080e7          	jalr	-222(ra) # 800027c6 <clockintr>
    800028ac:	b7ed                	j	80002896 <devintr+0x8a>

00000000800028ae <usertrap>:
{
    800028ae:	1101                	addi	sp,sp,-32
    800028b0:	ec06                	sd	ra,24(sp)
    800028b2:	e822                	sd	s0,16(sp)
    800028b4:	e426                	sd	s1,8(sp)
    800028b6:	e04a                	sd	s2,0(sp)
    800028b8:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800028ba:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    800028be:	1007f793          	andi	a5,a5,256
    800028c2:	e3ad                	bnez	a5,80002924 <usertrap+0x76>
  asm volatile("csrw stvec, %0" : : "r" (x));
    800028c4:	00003797          	auipc	a5,0x3
    800028c8:	3ec78793          	addi	a5,a5,1004 # 80005cb0 <kernelvec>
    800028cc:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    800028d0:	fffff097          	auipc	ra,0xfffff
    800028d4:	18c080e7          	jalr	396(ra) # 80001a5c <myproc>
    800028d8:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    800028da:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800028dc:	14102773          	csrr	a4,sepc
    800028e0:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    800028e2:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    800028e6:	47a1                	li	a5,8
    800028e8:	04f71c63          	bne	a4,a5,80002940 <usertrap+0x92>
    if(p->killed)
    800028ec:	591c                	lw	a5,48(a0)
    800028ee:	e3b9                	bnez	a5,80002934 <usertrap+0x86>
    p->trapframe->epc += 4;
    800028f0:	6cb8                	ld	a4,88(s1)
    800028f2:	6f1c                	ld	a5,24(a4)
    800028f4:	0791                	addi	a5,a5,4
    800028f6:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800028f8:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    800028fc:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002900:	10079073          	csrw	sstatus,a5
    syscall();
    80002904:	00000097          	auipc	ra,0x0
    80002908:	324080e7          	jalr	804(ra) # 80002c28 <syscall>
  if(p->killed)
    8000290c:	589c                	lw	a5,48(s1)
    8000290e:	e3dd                	bnez	a5,800029b4 <usertrap+0x106>
  usertrapret();
    80002910:	00000097          	auipc	ra,0x0
    80002914:	e18080e7          	jalr	-488(ra) # 80002728 <usertrapret>
}
    80002918:	60e2                	ld	ra,24(sp)
    8000291a:	6442                	ld	s0,16(sp)
    8000291c:	64a2                	ld	s1,8(sp)
    8000291e:	6902                	ld	s2,0(sp)
    80002920:	6105                	addi	sp,sp,32
    80002922:	8082                	ret
    panic("usertrap: not from user mode");
    80002924:	00006517          	auipc	a0,0x6
    80002928:	9ec50513          	addi	a0,a0,-1556 # 80008310 <states.1711+0x50>
    8000292c:	ffffe097          	auipc	ra,0xffffe
    80002930:	c1c080e7          	jalr	-996(ra) # 80000548 <panic>
      exit(-1);
    80002934:	557d                	li	a0,-1
    80002936:	00000097          	auipc	ra,0x0
    8000293a:	846080e7          	jalr	-1978(ra) # 8000217c <exit>
    8000293e:	bf4d                	j	800028f0 <usertrap+0x42>
  } else if((which_dev = devintr()) != 0){
    80002940:	00000097          	auipc	ra,0x0
    80002944:	ecc080e7          	jalr	-308(ra) # 8000280c <devintr>
    80002948:	892a                	mv	s2,a0
    8000294a:	c501                	beqz	a0,80002952 <usertrap+0xa4>
  if(p->killed)
    8000294c:	589c                	lw	a5,48(s1)
    8000294e:	c3a1                	beqz	a5,8000298e <usertrap+0xe0>
    80002950:	a815                	j	80002984 <usertrap+0xd6>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002952:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause %p pid=%d\n", r_scause(), p->pid);
    80002956:	5c90                	lw	a2,56(s1)
    80002958:	00006517          	auipc	a0,0x6
    8000295c:	9d850513          	addi	a0,a0,-1576 # 80008330 <states.1711+0x70>
    80002960:	ffffe097          	auipc	ra,0xffffe
    80002964:	c32080e7          	jalr	-974(ra) # 80000592 <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002968:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    8000296c:	14302673          	csrr	a2,stval
    printf("            sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002970:	00006517          	auipc	a0,0x6
    80002974:	9f050513          	addi	a0,a0,-1552 # 80008360 <states.1711+0xa0>
    80002978:	ffffe097          	auipc	ra,0xffffe
    8000297c:	c1a080e7          	jalr	-998(ra) # 80000592 <printf>
    p->killed = 1;
    80002980:	4785                	li	a5,1
    80002982:	d89c                	sw	a5,48(s1)
    exit(-1);
    80002984:	557d                	li	a0,-1
    80002986:	fffff097          	auipc	ra,0xfffff
    8000298a:	7f6080e7          	jalr	2038(ra) # 8000217c <exit>
  if(which_dev == 2){
    8000298e:	4789                	li	a5,2
    80002990:	f8f910e3          	bne	s2,a5,80002910 <usertrap+0x62>
    if(++p->ticks_count == p->alarm_interval && p->alarm_interval != 0 && p->is_alarming == 0){    
    80002994:	1784a783          	lw	a5,376(s1)
    80002998:	2785                	addiw	a5,a5,1
    8000299a:	0007871b          	sext.w	a4,a5
    8000299e:	16f4ac23          	sw	a5,376(s1)
    800029a2:	1684a783          	lw	a5,360(s1)
    800029a6:	00f70963          	beq	a4,a5,800029b8 <usertrap+0x10a>
    yield();    
    800029aa:	00000097          	auipc	ra,0x0
    800029ae:	8dc080e7          	jalr	-1828(ra) # 80002286 <yield>
    800029b2:	bfb9                	j	80002910 <usertrap+0x62>
  int which_dev = 0;
    800029b4:	4901                	li	s2,0
    800029b6:	b7f9                	j	80002984 <usertrap+0xd6>
    if(++p->ticks_count == p->alarm_interval && p->alarm_interval != 0 && p->is_alarming == 0){    
    800029b8:	dbed                	beqz	a5,800029aa <usertrap+0xfc>
    800029ba:	17c4a783          	lw	a5,380(s1)
    800029be:	f7f5                	bnez	a5,800029aa <usertrap+0xfc>
      memmove(p->alarm_trapframe, p->trapframe, sizeof(struct trapframe));
    800029c0:	12000613          	li	a2,288
    800029c4:	6cac                	ld	a1,88(s1)
    800029c6:	1804b503          	ld	a0,384(s1)
    800029ca:	ffffe097          	auipc	ra,0xffffe
    800029ce:	420080e7          	jalr	1056(ra) # 80000dea <memmove>
      p->ticks_count = 0;
    800029d2:	1604ac23          	sw	zero,376(s1)
      p->trapframe->epc = (uint64)p->alarm_handler;
    800029d6:	6cbc                	ld	a5,88(s1)
    800029d8:	1704b703          	ld	a4,368(s1)
    800029dc:	ef98                	sd	a4,24(a5)
      p->is_alarming = 1;   //标记正在执行handler函数
    800029de:	4785                	li	a5,1
    800029e0:	16f4ae23          	sw	a5,380(s1)
    800029e4:	b7d9                	j	800029aa <usertrap+0xfc>

00000000800029e6 <kerneltrap>:
{
    800029e6:	7179                	addi	sp,sp,-48
    800029e8:	f406                	sd	ra,40(sp)
    800029ea:	f022                	sd	s0,32(sp)
    800029ec:	ec26                	sd	s1,24(sp)
    800029ee:	e84a                	sd	s2,16(sp)
    800029f0:	e44e                	sd	s3,8(sp)
    800029f2:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800029f4:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800029f8:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    800029fc:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    80002a00:	1004f793          	andi	a5,s1,256
    80002a04:	cb85                	beqz	a5,80002a34 <kerneltrap+0x4e>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002a06:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002a0a:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    80002a0c:	ef85                	bnez	a5,80002a44 <kerneltrap+0x5e>
  if((which_dev = devintr()) == 0){
    80002a0e:	00000097          	auipc	ra,0x0
    80002a12:	dfe080e7          	jalr	-514(ra) # 8000280c <devintr>
    80002a16:	cd1d                	beqz	a0,80002a54 <kerneltrap+0x6e>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002a18:	4789                	li	a5,2
    80002a1a:	06f50a63          	beq	a0,a5,80002a8e <kerneltrap+0xa8>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002a1e:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002a22:	10049073          	csrw	sstatus,s1
}
    80002a26:	70a2                	ld	ra,40(sp)
    80002a28:	7402                	ld	s0,32(sp)
    80002a2a:	64e2                	ld	s1,24(sp)
    80002a2c:	6942                	ld	s2,16(sp)
    80002a2e:	69a2                	ld	s3,8(sp)
    80002a30:	6145                	addi	sp,sp,48
    80002a32:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002a34:	00006517          	auipc	a0,0x6
    80002a38:	94c50513          	addi	a0,a0,-1716 # 80008380 <states.1711+0xc0>
    80002a3c:	ffffe097          	auipc	ra,0xffffe
    80002a40:	b0c080e7          	jalr	-1268(ra) # 80000548 <panic>
    panic("kerneltrap: interrupts enabled");
    80002a44:	00006517          	auipc	a0,0x6
    80002a48:	96450513          	addi	a0,a0,-1692 # 800083a8 <states.1711+0xe8>
    80002a4c:	ffffe097          	auipc	ra,0xffffe
    80002a50:	afc080e7          	jalr	-1284(ra) # 80000548 <panic>
    printf("scause %p\n", scause);
    80002a54:	85ce                	mv	a1,s3
    80002a56:	00006517          	auipc	a0,0x6
    80002a5a:	97250513          	addi	a0,a0,-1678 # 800083c8 <states.1711+0x108>
    80002a5e:	ffffe097          	auipc	ra,0xffffe
    80002a62:	b34080e7          	jalr	-1228(ra) # 80000592 <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002a66:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002a6a:	14302673          	csrr	a2,stval
    printf("sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002a6e:	00006517          	auipc	a0,0x6
    80002a72:	96a50513          	addi	a0,a0,-1686 # 800083d8 <states.1711+0x118>
    80002a76:	ffffe097          	auipc	ra,0xffffe
    80002a7a:	b1c080e7          	jalr	-1252(ra) # 80000592 <printf>
    panic("kerneltrap");
    80002a7e:	00006517          	auipc	a0,0x6
    80002a82:	97250513          	addi	a0,a0,-1678 # 800083f0 <states.1711+0x130>
    80002a86:	ffffe097          	auipc	ra,0xffffe
    80002a8a:	ac2080e7          	jalr	-1342(ra) # 80000548 <panic>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002a8e:	fffff097          	auipc	ra,0xfffff
    80002a92:	fce080e7          	jalr	-50(ra) # 80001a5c <myproc>
    80002a96:	d541                	beqz	a0,80002a1e <kerneltrap+0x38>
    80002a98:	fffff097          	auipc	ra,0xfffff
    80002a9c:	fc4080e7          	jalr	-60(ra) # 80001a5c <myproc>
    80002aa0:	4d18                	lw	a4,24(a0)
    80002aa2:	478d                	li	a5,3
    80002aa4:	f6f71de3          	bne	a4,a5,80002a1e <kerneltrap+0x38>
    yield();
    80002aa8:	fffff097          	auipc	ra,0xfffff
    80002aac:	7de080e7          	jalr	2014(ra) # 80002286 <yield>
    80002ab0:	b7bd                	j	80002a1e <kerneltrap+0x38>

0000000080002ab2 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002ab2:	1101                	addi	sp,sp,-32
    80002ab4:	ec06                	sd	ra,24(sp)
    80002ab6:	e822                	sd	s0,16(sp)
    80002ab8:	e426                	sd	s1,8(sp)
    80002aba:	1000                	addi	s0,sp,32
    80002abc:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002abe:	fffff097          	auipc	ra,0xfffff
    80002ac2:	f9e080e7          	jalr	-98(ra) # 80001a5c <myproc>
  switch (n) {
    80002ac6:	4795                	li	a5,5
    80002ac8:	0497e163          	bltu	a5,s1,80002b0a <argraw+0x58>
    80002acc:	048a                	slli	s1,s1,0x2
    80002ace:	00006717          	auipc	a4,0x6
    80002ad2:	95a70713          	addi	a4,a4,-1702 # 80008428 <states.1711+0x168>
    80002ad6:	94ba                	add	s1,s1,a4
    80002ad8:	409c                	lw	a5,0(s1)
    80002ada:	97ba                	add	a5,a5,a4
    80002adc:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002ade:	6d3c                	ld	a5,88(a0)
    80002ae0:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002ae2:	60e2                	ld	ra,24(sp)
    80002ae4:	6442                	ld	s0,16(sp)
    80002ae6:	64a2                	ld	s1,8(sp)
    80002ae8:	6105                	addi	sp,sp,32
    80002aea:	8082                	ret
    return p->trapframe->a1;
    80002aec:	6d3c                	ld	a5,88(a0)
    80002aee:	7fa8                	ld	a0,120(a5)
    80002af0:	bfcd                	j	80002ae2 <argraw+0x30>
    return p->trapframe->a2;
    80002af2:	6d3c                	ld	a5,88(a0)
    80002af4:	63c8                	ld	a0,128(a5)
    80002af6:	b7f5                	j	80002ae2 <argraw+0x30>
    return p->trapframe->a3;
    80002af8:	6d3c                	ld	a5,88(a0)
    80002afa:	67c8                	ld	a0,136(a5)
    80002afc:	b7dd                	j	80002ae2 <argraw+0x30>
    return p->trapframe->a4;
    80002afe:	6d3c                	ld	a5,88(a0)
    80002b00:	6bc8                	ld	a0,144(a5)
    80002b02:	b7c5                	j	80002ae2 <argraw+0x30>
    return p->trapframe->a5;
    80002b04:	6d3c                	ld	a5,88(a0)
    80002b06:	6fc8                	ld	a0,152(a5)
    80002b08:	bfe9                	j	80002ae2 <argraw+0x30>
  panic("argraw");
    80002b0a:	00006517          	auipc	a0,0x6
    80002b0e:	8f650513          	addi	a0,a0,-1802 # 80008400 <states.1711+0x140>
    80002b12:	ffffe097          	auipc	ra,0xffffe
    80002b16:	a36080e7          	jalr	-1482(ra) # 80000548 <panic>

0000000080002b1a <fetchaddr>:
{
    80002b1a:	1101                	addi	sp,sp,-32
    80002b1c:	ec06                	sd	ra,24(sp)
    80002b1e:	e822                	sd	s0,16(sp)
    80002b20:	e426                	sd	s1,8(sp)
    80002b22:	e04a                	sd	s2,0(sp)
    80002b24:	1000                	addi	s0,sp,32
    80002b26:	84aa                	mv	s1,a0
    80002b28:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002b2a:	fffff097          	auipc	ra,0xfffff
    80002b2e:	f32080e7          	jalr	-206(ra) # 80001a5c <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz)
    80002b32:	653c                	ld	a5,72(a0)
    80002b34:	02f4f863          	bgeu	s1,a5,80002b64 <fetchaddr+0x4a>
    80002b38:	00848713          	addi	a4,s1,8
    80002b3c:	02e7e663          	bltu	a5,a4,80002b68 <fetchaddr+0x4e>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002b40:	46a1                	li	a3,8
    80002b42:	8626                	mv	a2,s1
    80002b44:	85ca                	mv	a1,s2
    80002b46:	6928                	ld	a0,80(a0)
    80002b48:	fffff097          	auipc	ra,0xfffff
    80002b4c:	c94080e7          	jalr	-876(ra) # 800017dc <copyin>
    80002b50:	00a03533          	snez	a0,a0
    80002b54:	40a00533          	neg	a0,a0
}
    80002b58:	60e2                	ld	ra,24(sp)
    80002b5a:	6442                	ld	s0,16(sp)
    80002b5c:	64a2                	ld	s1,8(sp)
    80002b5e:	6902                	ld	s2,0(sp)
    80002b60:	6105                	addi	sp,sp,32
    80002b62:	8082                	ret
    return -1;
    80002b64:	557d                	li	a0,-1
    80002b66:	bfcd                	j	80002b58 <fetchaddr+0x3e>
    80002b68:	557d                	li	a0,-1
    80002b6a:	b7fd                	j	80002b58 <fetchaddr+0x3e>

0000000080002b6c <fetchstr>:
{
    80002b6c:	7179                	addi	sp,sp,-48
    80002b6e:	f406                	sd	ra,40(sp)
    80002b70:	f022                	sd	s0,32(sp)
    80002b72:	ec26                	sd	s1,24(sp)
    80002b74:	e84a                	sd	s2,16(sp)
    80002b76:	e44e                	sd	s3,8(sp)
    80002b78:	1800                	addi	s0,sp,48
    80002b7a:	892a                	mv	s2,a0
    80002b7c:	84ae                	mv	s1,a1
    80002b7e:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80002b80:	fffff097          	auipc	ra,0xfffff
    80002b84:	edc080e7          	jalr	-292(ra) # 80001a5c <myproc>
  int err = copyinstr(p->pagetable, buf, addr, max);
    80002b88:	86ce                	mv	a3,s3
    80002b8a:	864a                	mv	a2,s2
    80002b8c:	85a6                	mv	a1,s1
    80002b8e:	6928                	ld	a0,80(a0)
    80002b90:	fffff097          	auipc	ra,0xfffff
    80002b94:	cd8080e7          	jalr	-808(ra) # 80001868 <copyinstr>
  if(err < 0)
    80002b98:	00054763          	bltz	a0,80002ba6 <fetchstr+0x3a>
  return strlen(buf);
    80002b9c:	8526                	mv	a0,s1
    80002b9e:	ffffe097          	auipc	ra,0xffffe
    80002ba2:	374080e7          	jalr	884(ra) # 80000f12 <strlen>
}
    80002ba6:	70a2                	ld	ra,40(sp)
    80002ba8:	7402                	ld	s0,32(sp)
    80002baa:	64e2                	ld	s1,24(sp)
    80002bac:	6942                	ld	s2,16(sp)
    80002bae:	69a2                	ld	s3,8(sp)
    80002bb0:	6145                	addi	sp,sp,48
    80002bb2:	8082                	ret

0000000080002bb4 <argint>:

// Fetch the nth 32-bit system call argument.
int
argint(int n, int *ip)
{
    80002bb4:	1101                	addi	sp,sp,-32
    80002bb6:	ec06                	sd	ra,24(sp)
    80002bb8:	e822                	sd	s0,16(sp)
    80002bba:	e426                	sd	s1,8(sp)
    80002bbc:	1000                	addi	s0,sp,32
    80002bbe:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002bc0:	00000097          	auipc	ra,0x0
    80002bc4:	ef2080e7          	jalr	-270(ra) # 80002ab2 <argraw>
    80002bc8:	c088                	sw	a0,0(s1)
  return 0;
}
    80002bca:	4501                	li	a0,0
    80002bcc:	60e2                	ld	ra,24(sp)
    80002bce:	6442                	ld	s0,16(sp)
    80002bd0:	64a2                	ld	s1,8(sp)
    80002bd2:	6105                	addi	sp,sp,32
    80002bd4:	8082                	ret

0000000080002bd6 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
int
argaddr(int n, uint64 *ip)
{
    80002bd6:	1101                	addi	sp,sp,-32
    80002bd8:	ec06                	sd	ra,24(sp)
    80002bda:	e822                	sd	s0,16(sp)
    80002bdc:	e426                	sd	s1,8(sp)
    80002bde:	1000                	addi	s0,sp,32
    80002be0:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002be2:	00000097          	auipc	ra,0x0
    80002be6:	ed0080e7          	jalr	-304(ra) # 80002ab2 <argraw>
    80002bea:	e088                	sd	a0,0(s1)
  return 0;
}
    80002bec:	4501                	li	a0,0
    80002bee:	60e2                	ld	ra,24(sp)
    80002bf0:	6442                	ld	s0,16(sp)
    80002bf2:	64a2                	ld	s1,8(sp)
    80002bf4:	6105                	addi	sp,sp,32
    80002bf6:	8082                	ret

0000000080002bf8 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002bf8:	1101                	addi	sp,sp,-32
    80002bfa:	ec06                	sd	ra,24(sp)
    80002bfc:	e822                	sd	s0,16(sp)
    80002bfe:	e426                	sd	s1,8(sp)
    80002c00:	e04a                	sd	s2,0(sp)
    80002c02:	1000                	addi	s0,sp,32
    80002c04:	84ae                	mv	s1,a1
    80002c06:	8932                	mv	s2,a2
  *ip = argraw(n);
    80002c08:	00000097          	auipc	ra,0x0
    80002c0c:	eaa080e7          	jalr	-342(ra) # 80002ab2 <argraw>
  uint64 addr;
  if(argaddr(n, &addr) < 0)
    return -1;
  return fetchstr(addr, buf, max);
    80002c10:	864a                	mv	a2,s2
    80002c12:	85a6                	mv	a1,s1
    80002c14:	00000097          	auipc	ra,0x0
    80002c18:	f58080e7          	jalr	-168(ra) # 80002b6c <fetchstr>
}
    80002c1c:	60e2                	ld	ra,24(sp)
    80002c1e:	6442                	ld	s0,16(sp)
    80002c20:	64a2                	ld	s1,8(sp)
    80002c22:	6902                	ld	s2,0(sp)
    80002c24:	6105                	addi	sp,sp,32
    80002c26:	8082                	ret

0000000080002c28 <syscall>:
[SYS_sigreturn] sys_sigreturn,
};

void
syscall(void)
{
    80002c28:	1101                	addi	sp,sp,-32
    80002c2a:	ec06                	sd	ra,24(sp)
    80002c2c:	e822                	sd	s0,16(sp)
    80002c2e:	e426                	sd	s1,8(sp)
    80002c30:	e04a                	sd	s2,0(sp)
    80002c32:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002c34:	fffff097          	auipc	ra,0xfffff
    80002c38:	e28080e7          	jalr	-472(ra) # 80001a5c <myproc>
    80002c3c:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002c3e:	05853903          	ld	s2,88(a0)
    80002c42:	0a893783          	ld	a5,168(s2)
    80002c46:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002c4a:	37fd                	addiw	a5,a5,-1
    80002c4c:	4759                	li	a4,22
    80002c4e:	00f76f63          	bltu	a4,a5,80002c6c <syscall+0x44>
    80002c52:	00369713          	slli	a4,a3,0x3
    80002c56:	00005797          	auipc	a5,0x5
    80002c5a:	7ea78793          	addi	a5,a5,2026 # 80008440 <syscalls>
    80002c5e:	97ba                	add	a5,a5,a4
    80002c60:	639c                	ld	a5,0(a5)
    80002c62:	c789                	beqz	a5,80002c6c <syscall+0x44>
    p->trapframe->a0 = syscalls[num]();
    80002c64:	9782                	jalr	a5
    80002c66:	06a93823          	sd	a0,112(s2)
    80002c6a:	a839                	j	80002c88 <syscall+0x60>
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002c6c:	15848613          	addi	a2,s1,344
    80002c70:	5c8c                	lw	a1,56(s1)
    80002c72:	00005517          	auipc	a0,0x5
    80002c76:	79650513          	addi	a0,a0,1942 # 80008408 <states.1711+0x148>
    80002c7a:	ffffe097          	auipc	ra,0xffffe
    80002c7e:	918080e7          	jalr	-1768(ra) # 80000592 <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002c82:	6cbc                	ld	a5,88(s1)
    80002c84:	577d                	li	a4,-1
    80002c86:	fbb8                	sd	a4,112(a5)
  }
}
    80002c88:	60e2                	ld	ra,24(sp)
    80002c8a:	6442                	ld	s0,16(sp)
    80002c8c:	64a2                	ld	s1,8(sp)
    80002c8e:	6902                	ld	s2,0(sp)
    80002c90:	6105                	addi	sp,sp,32
    80002c92:	8082                	ret

0000000080002c94 <sys_exit>:
#include "spinlock.h"
#include "proc.h"

uint64
sys_exit(void)
{
    80002c94:	1101                	addi	sp,sp,-32
    80002c96:	ec06                	sd	ra,24(sp)
    80002c98:	e822                	sd	s0,16(sp)
    80002c9a:	1000                	addi	s0,sp,32
  int n;
  if(argint(0, &n) < 0)
    80002c9c:	fec40593          	addi	a1,s0,-20
    80002ca0:	4501                	li	a0,0
    80002ca2:	00000097          	auipc	ra,0x0
    80002ca6:	f12080e7          	jalr	-238(ra) # 80002bb4 <argint>
    return -1;
    80002caa:	57fd                	li	a5,-1
  if(argint(0, &n) < 0)
    80002cac:	00054963          	bltz	a0,80002cbe <sys_exit+0x2a>
  exit(n);
    80002cb0:	fec42503          	lw	a0,-20(s0)
    80002cb4:	fffff097          	auipc	ra,0xfffff
    80002cb8:	4c8080e7          	jalr	1224(ra) # 8000217c <exit>
  return 0;  // not reached
    80002cbc:	4781                	li	a5,0
}
    80002cbe:	853e                	mv	a0,a5
    80002cc0:	60e2                	ld	ra,24(sp)
    80002cc2:	6442                	ld	s0,16(sp)
    80002cc4:	6105                	addi	sp,sp,32
    80002cc6:	8082                	ret

0000000080002cc8 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002cc8:	1141                	addi	sp,sp,-16
    80002cca:	e406                	sd	ra,8(sp)
    80002ccc:	e022                	sd	s0,0(sp)
    80002cce:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002cd0:	fffff097          	auipc	ra,0xfffff
    80002cd4:	d8c080e7          	jalr	-628(ra) # 80001a5c <myproc>
}
    80002cd8:	5d08                	lw	a0,56(a0)
    80002cda:	60a2                	ld	ra,8(sp)
    80002cdc:	6402                	ld	s0,0(sp)
    80002cde:	0141                	addi	sp,sp,16
    80002ce0:	8082                	ret

0000000080002ce2 <sys_fork>:

uint64
sys_fork(void)
{
    80002ce2:	1141                	addi	sp,sp,-16
    80002ce4:	e406                	sd	ra,8(sp)
    80002ce6:	e022                	sd	s0,0(sp)
    80002ce8:	0800                	addi	s0,sp,16
  return fork();
    80002cea:	fffff097          	auipc	ra,0xfffff
    80002cee:	18c080e7          	jalr	396(ra) # 80001e76 <fork>
}
    80002cf2:	60a2                	ld	ra,8(sp)
    80002cf4:	6402                	ld	s0,0(sp)
    80002cf6:	0141                	addi	sp,sp,16
    80002cf8:	8082                	ret

0000000080002cfa <sys_wait>:

uint64
sys_wait(void)
{
    80002cfa:	1101                	addi	sp,sp,-32
    80002cfc:	ec06                	sd	ra,24(sp)
    80002cfe:	e822                	sd	s0,16(sp)
    80002d00:	1000                	addi	s0,sp,32
  uint64 p;
  if(argaddr(0, &p) < 0)
    80002d02:	fe840593          	addi	a1,s0,-24
    80002d06:	4501                	li	a0,0
    80002d08:	00000097          	auipc	ra,0x0
    80002d0c:	ece080e7          	jalr	-306(ra) # 80002bd6 <argaddr>
    80002d10:	87aa                	mv	a5,a0
    return -1;
    80002d12:	557d                	li	a0,-1
  if(argaddr(0, &p) < 0)
    80002d14:	0007c863          	bltz	a5,80002d24 <sys_wait+0x2a>
  return wait(p);
    80002d18:	fe843503          	ld	a0,-24(s0)
    80002d1c:	fffff097          	auipc	ra,0xfffff
    80002d20:	624080e7          	jalr	1572(ra) # 80002340 <wait>
}
    80002d24:	60e2                	ld	ra,24(sp)
    80002d26:	6442                	ld	s0,16(sp)
    80002d28:	6105                	addi	sp,sp,32
    80002d2a:	8082                	ret

0000000080002d2c <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002d2c:	7179                	addi	sp,sp,-48
    80002d2e:	f406                	sd	ra,40(sp)
    80002d30:	f022                	sd	s0,32(sp)
    80002d32:	ec26                	sd	s1,24(sp)
    80002d34:	1800                	addi	s0,sp,48
  int addr;
  int n;

  if(argint(0, &n) < 0)
    80002d36:	fdc40593          	addi	a1,s0,-36
    80002d3a:	4501                	li	a0,0
    80002d3c:	00000097          	auipc	ra,0x0
    80002d40:	e78080e7          	jalr	-392(ra) # 80002bb4 <argint>
    80002d44:	87aa                	mv	a5,a0
    return -1;
    80002d46:	557d                	li	a0,-1
  if(argint(0, &n) < 0)
    80002d48:	0207c063          	bltz	a5,80002d68 <sys_sbrk+0x3c>
  addr = myproc()->sz;
    80002d4c:	fffff097          	auipc	ra,0xfffff
    80002d50:	d10080e7          	jalr	-752(ra) # 80001a5c <myproc>
    80002d54:	4524                	lw	s1,72(a0)
  if(growproc(n) < 0)
    80002d56:	fdc42503          	lw	a0,-36(s0)
    80002d5a:	fffff097          	auipc	ra,0xfffff
    80002d5e:	0a8080e7          	jalr	168(ra) # 80001e02 <growproc>
    80002d62:	00054863          	bltz	a0,80002d72 <sys_sbrk+0x46>
    return -1;
  return addr;
    80002d66:	8526                	mv	a0,s1
}
    80002d68:	70a2                	ld	ra,40(sp)
    80002d6a:	7402                	ld	s0,32(sp)
    80002d6c:	64e2                	ld	s1,24(sp)
    80002d6e:	6145                	addi	sp,sp,48
    80002d70:	8082                	ret
    return -1;
    80002d72:	557d                	li	a0,-1
    80002d74:	bfd5                	j	80002d68 <sys_sbrk+0x3c>

0000000080002d76 <sys_sleep>:

uint64
sys_sleep(void)
{
    80002d76:	7139                	addi	sp,sp,-64
    80002d78:	fc06                	sd	ra,56(sp)
    80002d7a:	f822                	sd	s0,48(sp)
    80002d7c:	f426                	sd	s1,40(sp)
    80002d7e:	f04a                	sd	s2,32(sp)
    80002d80:	ec4e                	sd	s3,24(sp)
    80002d82:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  if(argint(0, &n) < 0)
    80002d84:	fcc40593          	addi	a1,s0,-52
    80002d88:	4501                	li	a0,0
    80002d8a:	00000097          	auipc	ra,0x0
    80002d8e:	e2a080e7          	jalr	-470(ra) # 80002bb4 <argint>
    return -1;
    80002d92:	57fd                	li	a5,-1
  if(argint(0, &n) < 0)
    80002d94:	06054963          	bltz	a0,80002e06 <sys_sleep+0x90>
  acquire(&tickslock);
    80002d98:	00015517          	auipc	a0,0x15
    80002d9c:	1d050513          	addi	a0,a0,464 # 80017f68 <tickslock>
    80002da0:	ffffe097          	auipc	ra,0xffffe
    80002da4:	eee080e7          	jalr	-274(ra) # 80000c8e <acquire>
  ticks0 = ticks;
    80002da8:	00006917          	auipc	s2,0x6
    80002dac:	27892903          	lw	s2,632(s2) # 80009020 <ticks>
  while(ticks - ticks0 < n){
    80002db0:	fcc42783          	lw	a5,-52(s0)
    80002db4:	cf85                	beqz	a5,80002dec <sys_sleep+0x76>
    if(myproc()->killed){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80002db6:	00015997          	auipc	s3,0x15
    80002dba:	1b298993          	addi	s3,s3,434 # 80017f68 <tickslock>
    80002dbe:	00006497          	auipc	s1,0x6
    80002dc2:	26248493          	addi	s1,s1,610 # 80009020 <ticks>
    if(myproc()->killed){
    80002dc6:	fffff097          	auipc	ra,0xfffff
    80002dca:	c96080e7          	jalr	-874(ra) # 80001a5c <myproc>
    80002dce:	591c                	lw	a5,48(a0)
    80002dd0:	e3b9                	bnez	a5,80002e16 <sys_sleep+0xa0>
    sleep(&ticks, &tickslock);
    80002dd2:	85ce                	mv	a1,s3
    80002dd4:	8526                	mv	a0,s1
    80002dd6:	fffff097          	auipc	ra,0xfffff
    80002dda:	4ec080e7          	jalr	1260(ra) # 800022c2 <sleep>
  while(ticks - ticks0 < n){
    80002dde:	409c                	lw	a5,0(s1)
    80002de0:	412787bb          	subw	a5,a5,s2
    80002de4:	fcc42703          	lw	a4,-52(s0)
    80002de8:	fce7efe3          	bltu	a5,a4,80002dc6 <sys_sleep+0x50>
  }
  release(&tickslock);
    80002dec:	00015517          	auipc	a0,0x15
    80002df0:	17c50513          	addi	a0,a0,380 # 80017f68 <tickslock>
    80002df4:	ffffe097          	auipc	ra,0xffffe
    80002df8:	f4e080e7          	jalr	-178(ra) # 80000d42 <release>
  backtrace();
    80002dfc:	ffffe097          	auipc	ra,0xffffe
    80002e00:	9ae080e7          	jalr	-1618(ra) # 800007aa <backtrace>
  return 0;
    80002e04:	4781                	li	a5,0
}
    80002e06:	853e                	mv	a0,a5
    80002e08:	70e2                	ld	ra,56(sp)
    80002e0a:	7442                	ld	s0,48(sp)
    80002e0c:	74a2                	ld	s1,40(sp)
    80002e0e:	7902                	ld	s2,32(sp)
    80002e10:	69e2                	ld	s3,24(sp)
    80002e12:	6121                	addi	sp,sp,64
    80002e14:	8082                	ret
      release(&tickslock);
    80002e16:	00015517          	auipc	a0,0x15
    80002e1a:	15250513          	addi	a0,a0,338 # 80017f68 <tickslock>
    80002e1e:	ffffe097          	auipc	ra,0xffffe
    80002e22:	f24080e7          	jalr	-220(ra) # 80000d42 <release>
      return -1;
    80002e26:	57fd                	li	a5,-1
    80002e28:	bff9                	j	80002e06 <sys_sleep+0x90>

0000000080002e2a <sys_kill>:


uint64
sys_kill(void)
{
    80002e2a:	1101                	addi	sp,sp,-32
    80002e2c:	ec06                	sd	ra,24(sp)
    80002e2e:	e822                	sd	s0,16(sp)
    80002e30:	1000                	addi	s0,sp,32
  int pid;

  if(argint(0, &pid) < 0)
    80002e32:	fec40593          	addi	a1,s0,-20
    80002e36:	4501                	li	a0,0
    80002e38:	00000097          	auipc	ra,0x0
    80002e3c:	d7c080e7          	jalr	-644(ra) # 80002bb4 <argint>
    80002e40:	87aa                	mv	a5,a0
    return -1;
    80002e42:	557d                	li	a0,-1
  if(argint(0, &pid) < 0)
    80002e44:	0007c863          	bltz	a5,80002e54 <sys_kill+0x2a>
  return kill(pid);
    80002e48:	fec42503          	lw	a0,-20(s0)
    80002e4c:	fffff097          	auipc	ra,0xfffff
    80002e50:	666080e7          	jalr	1638(ra) # 800024b2 <kill>
}
    80002e54:	60e2                	ld	ra,24(sp)
    80002e56:	6442                	ld	s0,16(sp)
    80002e58:	6105                	addi	sp,sp,32
    80002e5a:	8082                	ret

0000000080002e5c <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002e5c:	1101                	addi	sp,sp,-32
    80002e5e:	ec06                	sd	ra,24(sp)
    80002e60:	e822                	sd	s0,16(sp)
    80002e62:	e426                	sd	s1,8(sp)
    80002e64:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002e66:	00015517          	auipc	a0,0x15
    80002e6a:	10250513          	addi	a0,a0,258 # 80017f68 <tickslock>
    80002e6e:	ffffe097          	auipc	ra,0xffffe
    80002e72:	e20080e7          	jalr	-480(ra) # 80000c8e <acquire>
  xticks = ticks;
    80002e76:	00006497          	auipc	s1,0x6
    80002e7a:	1aa4a483          	lw	s1,426(s1) # 80009020 <ticks>
  release(&tickslock);
    80002e7e:	00015517          	auipc	a0,0x15
    80002e82:	0ea50513          	addi	a0,a0,234 # 80017f68 <tickslock>
    80002e86:	ffffe097          	auipc	ra,0xffffe
    80002e8a:	ebc080e7          	jalr	-324(ra) # 80000d42 <release>
  return xticks;
}
    80002e8e:	02049513          	slli	a0,s1,0x20
    80002e92:	9101                	srli	a0,a0,0x20
    80002e94:	60e2                	ld	ra,24(sp)
    80002e96:	6442                	ld	s0,16(sp)
    80002e98:	64a2                	ld	s1,8(sp)
    80002e9a:	6105                	addi	sp,sp,32
    80002e9c:	8082                	ret

0000000080002e9e <sys_sigalarm>:
// 根据给出的提示
uint64
sys_sigalarm(void)
{
    80002e9e:	1141                	addi	sp,sp,-16
    80002ea0:	e406                	sd	ra,8(sp)
    80002ea2:	e022                	sd	s0,0(sp)
    80002ea4:	0800                	addi	s0,sp,16
    // p->alarm_interval = p->trapframe->a0 
    // (uint64*)p->alarm_handler = p->trapframe->a1
  if(argint(0,&myproc()->alarm_interval) < 0 || argaddr(1,(uint64*)&myproc()->alarm_handler) < 0)
    80002ea6:	fffff097          	auipc	ra,0xfffff
    80002eaa:	bb6080e7          	jalr	-1098(ra) # 80001a5c <myproc>
    80002eae:	16850593          	addi	a1,a0,360
    80002eb2:	4501                	li	a0,0
    80002eb4:	00000097          	auipc	ra,0x0
    80002eb8:	d00080e7          	jalr	-768(ra) # 80002bb4 <argint>
    80002ebc:	87aa                	mv	a5,a0
    return -1;
    80002ebe:	557d                	li	a0,-1
  if(argint(0,&myproc()->alarm_interval) < 0 || argaddr(1,(uint64*)&myproc()->alarm_handler) < 0)
    80002ec0:	0007ce63          	bltz	a5,80002edc <sys_sigalarm+0x3e>
    80002ec4:	fffff097          	auipc	ra,0xfffff
    80002ec8:	b98080e7          	jalr	-1128(ra) # 80001a5c <myproc>
    80002ecc:	17050593          	addi	a1,a0,368
    80002ed0:	4505                	li	a0,1
    80002ed2:	00000097          	auipc	ra,0x0
    80002ed6:	d04080e7          	jalr	-764(ra) # 80002bd6 <argaddr>
    80002eda:	957d                	srai	a0,a0,0x3f

  return 0;
}
    80002edc:	60a2                	ld	ra,8(sp)
    80002ede:	6402                	ld	s0,0(sp)
    80002ee0:	0141                	addi	sp,sp,16
    80002ee2:	8082                	ret

0000000080002ee4 <sys_sigreturn>:

uint64
sys_sigreturn(void)
{
    80002ee4:	1101                	addi	sp,sp,-32
    80002ee6:	ec06                	sd	ra,24(sp)
    80002ee8:	e822                	sd	s0,16(sp)
    80002eea:	e426                	sd	s1,8(sp)
    80002eec:	1000                	addi	s0,sp,32
  // 恢复陷阱帧
  memmove(myproc()->trapframe, myproc()->alarm_trapframe, sizeof(struct trapframe));
    80002eee:	fffff097          	auipc	ra,0xfffff
    80002ef2:	b6e080e7          	jalr	-1170(ra) # 80001a5c <myproc>
    80002ef6:	6d24                	ld	s1,88(a0)
    80002ef8:	fffff097          	auipc	ra,0xfffff
    80002efc:	b64080e7          	jalr	-1180(ra) # 80001a5c <myproc>
    80002f00:	12000613          	li	a2,288
    80002f04:	18053583          	ld	a1,384(a0)
    80002f08:	8526                	mv	a0,s1
    80002f0a:	ffffe097          	auipc	ra,0xffffe
    80002f0e:	ee0080e7          	jalr	-288(ra) # 80000dea <memmove>
  myproc()->is_alarming = 0;
    80002f12:	fffff097          	auipc	ra,0xfffff
    80002f16:	b4a080e7          	jalr	-1206(ra) # 80001a5c <myproc>
    80002f1a:	16052e23          	sw	zero,380(a0)
  return 0;
}
    80002f1e:	4501                	li	a0,0
    80002f20:	60e2                	ld	ra,24(sp)
    80002f22:	6442                	ld	s0,16(sp)
    80002f24:	64a2                	ld	s1,8(sp)
    80002f26:	6105                	addi	sp,sp,32
    80002f28:	8082                	ret

0000000080002f2a <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002f2a:	7179                	addi	sp,sp,-48
    80002f2c:	f406                	sd	ra,40(sp)
    80002f2e:	f022                	sd	s0,32(sp)
    80002f30:	ec26                	sd	s1,24(sp)
    80002f32:	e84a                	sd	s2,16(sp)
    80002f34:	e44e                	sd	s3,8(sp)
    80002f36:	e052                	sd	s4,0(sp)
    80002f38:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002f3a:	00005597          	auipc	a1,0x5
    80002f3e:	5c658593          	addi	a1,a1,1478 # 80008500 <syscalls+0xc0>
    80002f42:	00015517          	auipc	a0,0x15
    80002f46:	03e50513          	addi	a0,a0,62 # 80017f80 <bcache>
    80002f4a:	ffffe097          	auipc	ra,0xffffe
    80002f4e:	cb4080e7          	jalr	-844(ra) # 80000bfe <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002f52:	0001d797          	auipc	a5,0x1d
    80002f56:	02e78793          	addi	a5,a5,46 # 8001ff80 <bcache+0x8000>
    80002f5a:	0001d717          	auipc	a4,0x1d
    80002f5e:	28e70713          	addi	a4,a4,654 # 800201e8 <bcache+0x8268>
    80002f62:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002f66:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002f6a:	00015497          	auipc	s1,0x15
    80002f6e:	02e48493          	addi	s1,s1,46 # 80017f98 <bcache+0x18>
    b->next = bcache.head.next;
    80002f72:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002f74:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002f76:	00005a17          	auipc	s4,0x5
    80002f7a:	592a0a13          	addi	s4,s4,1426 # 80008508 <syscalls+0xc8>
    b->next = bcache.head.next;
    80002f7e:	2b893783          	ld	a5,696(s2)
    80002f82:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002f84:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002f88:	85d2                	mv	a1,s4
    80002f8a:	01048513          	addi	a0,s1,16
    80002f8e:	00001097          	auipc	ra,0x1
    80002f92:	4ac080e7          	jalr	1196(ra) # 8000443a <initsleeplock>
    bcache.head.next->prev = b;
    80002f96:	2b893783          	ld	a5,696(s2)
    80002f9a:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002f9c:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002fa0:	45848493          	addi	s1,s1,1112
    80002fa4:	fd349de3          	bne	s1,s3,80002f7e <binit+0x54>
  }
}
    80002fa8:	70a2                	ld	ra,40(sp)
    80002faa:	7402                	ld	s0,32(sp)
    80002fac:	64e2                	ld	s1,24(sp)
    80002fae:	6942                	ld	s2,16(sp)
    80002fb0:	69a2                	ld	s3,8(sp)
    80002fb2:	6a02                	ld	s4,0(sp)
    80002fb4:	6145                	addi	sp,sp,48
    80002fb6:	8082                	ret

0000000080002fb8 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002fb8:	7179                	addi	sp,sp,-48
    80002fba:	f406                	sd	ra,40(sp)
    80002fbc:	f022                	sd	s0,32(sp)
    80002fbe:	ec26                	sd	s1,24(sp)
    80002fc0:	e84a                	sd	s2,16(sp)
    80002fc2:	e44e                	sd	s3,8(sp)
    80002fc4:	1800                	addi	s0,sp,48
    80002fc6:	89aa                	mv	s3,a0
    80002fc8:	892e                	mv	s2,a1
  acquire(&bcache.lock);
    80002fca:	00015517          	auipc	a0,0x15
    80002fce:	fb650513          	addi	a0,a0,-74 # 80017f80 <bcache>
    80002fd2:	ffffe097          	auipc	ra,0xffffe
    80002fd6:	cbc080e7          	jalr	-836(ra) # 80000c8e <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002fda:	0001d497          	auipc	s1,0x1d
    80002fde:	25e4b483          	ld	s1,606(s1) # 80020238 <bcache+0x82b8>
    80002fe2:	0001d797          	auipc	a5,0x1d
    80002fe6:	20678793          	addi	a5,a5,518 # 800201e8 <bcache+0x8268>
    80002fea:	02f48f63          	beq	s1,a5,80003028 <bread+0x70>
    80002fee:	873e                	mv	a4,a5
    80002ff0:	a021                	j	80002ff8 <bread+0x40>
    80002ff2:	68a4                	ld	s1,80(s1)
    80002ff4:	02e48a63          	beq	s1,a4,80003028 <bread+0x70>
    if(b->dev == dev && b->blockno == blockno){
    80002ff8:	449c                	lw	a5,8(s1)
    80002ffa:	ff379ce3          	bne	a5,s3,80002ff2 <bread+0x3a>
    80002ffe:	44dc                	lw	a5,12(s1)
    80003000:	ff2799e3          	bne	a5,s2,80002ff2 <bread+0x3a>
      b->refcnt++;
    80003004:	40bc                	lw	a5,64(s1)
    80003006:	2785                	addiw	a5,a5,1
    80003008:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    8000300a:	00015517          	auipc	a0,0x15
    8000300e:	f7650513          	addi	a0,a0,-138 # 80017f80 <bcache>
    80003012:	ffffe097          	auipc	ra,0xffffe
    80003016:	d30080e7          	jalr	-720(ra) # 80000d42 <release>
      acquiresleep(&b->lock);
    8000301a:	01048513          	addi	a0,s1,16
    8000301e:	00001097          	auipc	ra,0x1
    80003022:	456080e7          	jalr	1110(ra) # 80004474 <acquiresleep>
      return b;
    80003026:	a8b9                	j	80003084 <bread+0xcc>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80003028:	0001d497          	auipc	s1,0x1d
    8000302c:	2084b483          	ld	s1,520(s1) # 80020230 <bcache+0x82b0>
    80003030:	0001d797          	auipc	a5,0x1d
    80003034:	1b878793          	addi	a5,a5,440 # 800201e8 <bcache+0x8268>
    80003038:	00f48863          	beq	s1,a5,80003048 <bread+0x90>
    8000303c:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    8000303e:	40bc                	lw	a5,64(s1)
    80003040:	cf81                	beqz	a5,80003058 <bread+0xa0>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80003042:	64a4                	ld	s1,72(s1)
    80003044:	fee49de3          	bne	s1,a4,8000303e <bread+0x86>
  panic("bget: no buffers");
    80003048:	00005517          	auipc	a0,0x5
    8000304c:	4c850513          	addi	a0,a0,1224 # 80008510 <syscalls+0xd0>
    80003050:	ffffd097          	auipc	ra,0xffffd
    80003054:	4f8080e7          	jalr	1272(ra) # 80000548 <panic>
      b->dev = dev;
    80003058:	0134a423          	sw	s3,8(s1)
      b->blockno = blockno;
    8000305c:	0124a623          	sw	s2,12(s1)
      b->valid = 0;
    80003060:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80003064:	4785                	li	a5,1
    80003066:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80003068:	00015517          	auipc	a0,0x15
    8000306c:	f1850513          	addi	a0,a0,-232 # 80017f80 <bcache>
    80003070:	ffffe097          	auipc	ra,0xffffe
    80003074:	cd2080e7          	jalr	-814(ra) # 80000d42 <release>
      acquiresleep(&b->lock);
    80003078:	01048513          	addi	a0,s1,16
    8000307c:	00001097          	auipc	ra,0x1
    80003080:	3f8080e7          	jalr	1016(ra) # 80004474 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80003084:	409c                	lw	a5,0(s1)
    80003086:	cb89                	beqz	a5,80003098 <bread+0xe0>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80003088:	8526                	mv	a0,s1
    8000308a:	70a2                	ld	ra,40(sp)
    8000308c:	7402                	ld	s0,32(sp)
    8000308e:	64e2                	ld	s1,24(sp)
    80003090:	6942                	ld	s2,16(sp)
    80003092:	69a2                	ld	s3,8(sp)
    80003094:	6145                	addi	sp,sp,48
    80003096:	8082                	ret
    virtio_disk_rw(b, 0);
    80003098:	4581                	li	a1,0
    8000309a:	8526                	mv	a0,s1
    8000309c:	00003097          	auipc	ra,0x3
    800030a0:	f30080e7          	jalr	-208(ra) # 80005fcc <virtio_disk_rw>
    b->valid = 1;
    800030a4:	4785                	li	a5,1
    800030a6:	c09c                	sw	a5,0(s1)
  return b;
    800030a8:	b7c5                	j	80003088 <bread+0xd0>

00000000800030aa <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    800030aa:	1101                	addi	sp,sp,-32
    800030ac:	ec06                	sd	ra,24(sp)
    800030ae:	e822                	sd	s0,16(sp)
    800030b0:	e426                	sd	s1,8(sp)
    800030b2:	1000                	addi	s0,sp,32
    800030b4:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    800030b6:	0541                	addi	a0,a0,16
    800030b8:	00001097          	auipc	ra,0x1
    800030bc:	456080e7          	jalr	1110(ra) # 8000450e <holdingsleep>
    800030c0:	cd01                	beqz	a0,800030d8 <bwrite+0x2e>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    800030c2:	4585                	li	a1,1
    800030c4:	8526                	mv	a0,s1
    800030c6:	00003097          	auipc	ra,0x3
    800030ca:	f06080e7          	jalr	-250(ra) # 80005fcc <virtio_disk_rw>
}
    800030ce:	60e2                	ld	ra,24(sp)
    800030d0:	6442                	ld	s0,16(sp)
    800030d2:	64a2                	ld	s1,8(sp)
    800030d4:	6105                	addi	sp,sp,32
    800030d6:	8082                	ret
    panic("bwrite");
    800030d8:	00005517          	auipc	a0,0x5
    800030dc:	45050513          	addi	a0,a0,1104 # 80008528 <syscalls+0xe8>
    800030e0:	ffffd097          	auipc	ra,0xffffd
    800030e4:	468080e7          	jalr	1128(ra) # 80000548 <panic>

00000000800030e8 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    800030e8:	1101                	addi	sp,sp,-32
    800030ea:	ec06                	sd	ra,24(sp)
    800030ec:	e822                	sd	s0,16(sp)
    800030ee:	e426                	sd	s1,8(sp)
    800030f0:	e04a                	sd	s2,0(sp)
    800030f2:	1000                	addi	s0,sp,32
    800030f4:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    800030f6:	01050913          	addi	s2,a0,16
    800030fa:	854a                	mv	a0,s2
    800030fc:	00001097          	auipc	ra,0x1
    80003100:	412080e7          	jalr	1042(ra) # 8000450e <holdingsleep>
    80003104:	c92d                	beqz	a0,80003176 <brelse+0x8e>
    panic("brelse");

  releasesleep(&b->lock);
    80003106:	854a                	mv	a0,s2
    80003108:	00001097          	auipc	ra,0x1
    8000310c:	3c2080e7          	jalr	962(ra) # 800044ca <releasesleep>

  acquire(&bcache.lock);
    80003110:	00015517          	auipc	a0,0x15
    80003114:	e7050513          	addi	a0,a0,-400 # 80017f80 <bcache>
    80003118:	ffffe097          	auipc	ra,0xffffe
    8000311c:	b76080e7          	jalr	-1162(ra) # 80000c8e <acquire>
  b->refcnt--;
    80003120:	40bc                	lw	a5,64(s1)
    80003122:	37fd                	addiw	a5,a5,-1
    80003124:	0007871b          	sext.w	a4,a5
    80003128:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    8000312a:	eb05                	bnez	a4,8000315a <brelse+0x72>
    // no one is waiting for it.
    b->next->prev = b->prev;
    8000312c:	68bc                	ld	a5,80(s1)
    8000312e:	64b8                	ld	a4,72(s1)
    80003130:	e7b8                	sd	a4,72(a5)
    b->prev->next = b->next;
    80003132:	64bc                	ld	a5,72(s1)
    80003134:	68b8                	ld	a4,80(s1)
    80003136:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80003138:	0001d797          	auipc	a5,0x1d
    8000313c:	e4878793          	addi	a5,a5,-440 # 8001ff80 <bcache+0x8000>
    80003140:	2b87b703          	ld	a4,696(a5)
    80003144:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80003146:	0001d717          	auipc	a4,0x1d
    8000314a:	0a270713          	addi	a4,a4,162 # 800201e8 <bcache+0x8268>
    8000314e:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80003150:	2b87b703          	ld	a4,696(a5)
    80003154:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80003156:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    8000315a:	00015517          	auipc	a0,0x15
    8000315e:	e2650513          	addi	a0,a0,-474 # 80017f80 <bcache>
    80003162:	ffffe097          	auipc	ra,0xffffe
    80003166:	be0080e7          	jalr	-1056(ra) # 80000d42 <release>
}
    8000316a:	60e2                	ld	ra,24(sp)
    8000316c:	6442                	ld	s0,16(sp)
    8000316e:	64a2                	ld	s1,8(sp)
    80003170:	6902                	ld	s2,0(sp)
    80003172:	6105                	addi	sp,sp,32
    80003174:	8082                	ret
    panic("brelse");
    80003176:	00005517          	auipc	a0,0x5
    8000317a:	3ba50513          	addi	a0,a0,954 # 80008530 <syscalls+0xf0>
    8000317e:	ffffd097          	auipc	ra,0xffffd
    80003182:	3ca080e7          	jalr	970(ra) # 80000548 <panic>

0000000080003186 <bpin>:

void
bpin(struct buf *b) {
    80003186:	1101                	addi	sp,sp,-32
    80003188:	ec06                	sd	ra,24(sp)
    8000318a:	e822                	sd	s0,16(sp)
    8000318c:	e426                	sd	s1,8(sp)
    8000318e:	1000                	addi	s0,sp,32
    80003190:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003192:	00015517          	auipc	a0,0x15
    80003196:	dee50513          	addi	a0,a0,-530 # 80017f80 <bcache>
    8000319a:	ffffe097          	auipc	ra,0xffffe
    8000319e:	af4080e7          	jalr	-1292(ra) # 80000c8e <acquire>
  b->refcnt++;
    800031a2:	40bc                	lw	a5,64(s1)
    800031a4:	2785                	addiw	a5,a5,1
    800031a6:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800031a8:	00015517          	auipc	a0,0x15
    800031ac:	dd850513          	addi	a0,a0,-552 # 80017f80 <bcache>
    800031b0:	ffffe097          	auipc	ra,0xffffe
    800031b4:	b92080e7          	jalr	-1134(ra) # 80000d42 <release>
}
    800031b8:	60e2                	ld	ra,24(sp)
    800031ba:	6442                	ld	s0,16(sp)
    800031bc:	64a2                	ld	s1,8(sp)
    800031be:	6105                	addi	sp,sp,32
    800031c0:	8082                	ret

00000000800031c2 <bunpin>:

void
bunpin(struct buf *b) {
    800031c2:	1101                	addi	sp,sp,-32
    800031c4:	ec06                	sd	ra,24(sp)
    800031c6:	e822                	sd	s0,16(sp)
    800031c8:	e426                	sd	s1,8(sp)
    800031ca:	1000                	addi	s0,sp,32
    800031cc:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800031ce:	00015517          	auipc	a0,0x15
    800031d2:	db250513          	addi	a0,a0,-590 # 80017f80 <bcache>
    800031d6:	ffffe097          	auipc	ra,0xffffe
    800031da:	ab8080e7          	jalr	-1352(ra) # 80000c8e <acquire>
  b->refcnt--;
    800031de:	40bc                	lw	a5,64(s1)
    800031e0:	37fd                	addiw	a5,a5,-1
    800031e2:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800031e4:	00015517          	auipc	a0,0x15
    800031e8:	d9c50513          	addi	a0,a0,-612 # 80017f80 <bcache>
    800031ec:	ffffe097          	auipc	ra,0xffffe
    800031f0:	b56080e7          	jalr	-1194(ra) # 80000d42 <release>
}
    800031f4:	60e2                	ld	ra,24(sp)
    800031f6:	6442                	ld	s0,16(sp)
    800031f8:	64a2                	ld	s1,8(sp)
    800031fa:	6105                	addi	sp,sp,32
    800031fc:	8082                	ret

00000000800031fe <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    800031fe:	1101                	addi	sp,sp,-32
    80003200:	ec06                	sd	ra,24(sp)
    80003202:	e822                	sd	s0,16(sp)
    80003204:	e426                	sd	s1,8(sp)
    80003206:	e04a                	sd	s2,0(sp)
    80003208:	1000                	addi	s0,sp,32
    8000320a:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    8000320c:	00d5d59b          	srliw	a1,a1,0xd
    80003210:	0001d797          	auipc	a5,0x1d
    80003214:	44c7a783          	lw	a5,1100(a5) # 8002065c <sb+0x1c>
    80003218:	9dbd                	addw	a1,a1,a5
    8000321a:	00000097          	auipc	ra,0x0
    8000321e:	d9e080e7          	jalr	-610(ra) # 80002fb8 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80003222:	0074f713          	andi	a4,s1,7
    80003226:	4785                	li	a5,1
    80003228:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    8000322c:	14ce                	slli	s1,s1,0x33
    8000322e:	90d9                	srli	s1,s1,0x36
    80003230:	00950733          	add	a4,a0,s1
    80003234:	05874703          	lbu	a4,88(a4)
    80003238:	00e7f6b3          	and	a3,a5,a4
    8000323c:	c69d                	beqz	a3,8000326a <bfree+0x6c>
    8000323e:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80003240:	94aa                	add	s1,s1,a0
    80003242:	fff7c793          	not	a5,a5
    80003246:	8ff9                	and	a5,a5,a4
    80003248:	04f48c23          	sb	a5,88(s1)
  log_write(bp);
    8000324c:	00001097          	auipc	ra,0x1
    80003250:	100080e7          	jalr	256(ra) # 8000434c <log_write>
  brelse(bp);
    80003254:	854a                	mv	a0,s2
    80003256:	00000097          	auipc	ra,0x0
    8000325a:	e92080e7          	jalr	-366(ra) # 800030e8 <brelse>
}
    8000325e:	60e2                	ld	ra,24(sp)
    80003260:	6442                	ld	s0,16(sp)
    80003262:	64a2                	ld	s1,8(sp)
    80003264:	6902                	ld	s2,0(sp)
    80003266:	6105                	addi	sp,sp,32
    80003268:	8082                	ret
    panic("freeing free block");
    8000326a:	00005517          	auipc	a0,0x5
    8000326e:	2ce50513          	addi	a0,a0,718 # 80008538 <syscalls+0xf8>
    80003272:	ffffd097          	auipc	ra,0xffffd
    80003276:	2d6080e7          	jalr	726(ra) # 80000548 <panic>

000000008000327a <balloc>:
{
    8000327a:	711d                	addi	sp,sp,-96
    8000327c:	ec86                	sd	ra,88(sp)
    8000327e:	e8a2                	sd	s0,80(sp)
    80003280:	e4a6                	sd	s1,72(sp)
    80003282:	e0ca                	sd	s2,64(sp)
    80003284:	fc4e                	sd	s3,56(sp)
    80003286:	f852                	sd	s4,48(sp)
    80003288:	f456                	sd	s5,40(sp)
    8000328a:	f05a                	sd	s6,32(sp)
    8000328c:	ec5e                	sd	s7,24(sp)
    8000328e:	e862                	sd	s8,16(sp)
    80003290:	e466                	sd	s9,8(sp)
    80003292:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80003294:	0001d797          	auipc	a5,0x1d
    80003298:	3b07a783          	lw	a5,944(a5) # 80020644 <sb+0x4>
    8000329c:	cbd1                	beqz	a5,80003330 <balloc+0xb6>
    8000329e:	8baa                	mv	s7,a0
    800032a0:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    800032a2:	0001db17          	auipc	s6,0x1d
    800032a6:	39eb0b13          	addi	s6,s6,926 # 80020640 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800032aa:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    800032ac:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800032ae:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    800032b0:	6c89                	lui	s9,0x2
    800032b2:	a831                	j	800032ce <balloc+0x54>
    brelse(bp);
    800032b4:	854a                	mv	a0,s2
    800032b6:	00000097          	auipc	ra,0x0
    800032ba:	e32080e7          	jalr	-462(ra) # 800030e8 <brelse>
  for(b = 0; b < sb.size; b += BPB){
    800032be:	015c87bb          	addw	a5,s9,s5
    800032c2:	00078a9b          	sext.w	s5,a5
    800032c6:	004b2703          	lw	a4,4(s6)
    800032ca:	06eaf363          	bgeu	s5,a4,80003330 <balloc+0xb6>
    bp = bread(dev, BBLOCK(b, sb));
    800032ce:	41fad79b          	sraiw	a5,s5,0x1f
    800032d2:	0137d79b          	srliw	a5,a5,0x13
    800032d6:	015787bb          	addw	a5,a5,s5
    800032da:	40d7d79b          	sraiw	a5,a5,0xd
    800032de:	01cb2583          	lw	a1,28(s6)
    800032e2:	9dbd                	addw	a1,a1,a5
    800032e4:	855e                	mv	a0,s7
    800032e6:	00000097          	auipc	ra,0x0
    800032ea:	cd2080e7          	jalr	-814(ra) # 80002fb8 <bread>
    800032ee:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800032f0:	004b2503          	lw	a0,4(s6)
    800032f4:	000a849b          	sext.w	s1,s5
    800032f8:	8662                	mv	a2,s8
    800032fa:	faa4fde3          	bgeu	s1,a0,800032b4 <balloc+0x3a>
      m = 1 << (bi % 8);
    800032fe:	41f6579b          	sraiw	a5,a2,0x1f
    80003302:	01d7d69b          	srliw	a3,a5,0x1d
    80003306:	00c6873b          	addw	a4,a3,a2
    8000330a:	00777793          	andi	a5,a4,7
    8000330e:	9f95                	subw	a5,a5,a3
    80003310:	00f997bb          	sllw	a5,s3,a5
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    80003314:	4037571b          	sraiw	a4,a4,0x3
    80003318:	00e906b3          	add	a3,s2,a4
    8000331c:	0586c683          	lbu	a3,88(a3)
    80003320:	00d7f5b3          	and	a1,a5,a3
    80003324:	cd91                	beqz	a1,80003340 <balloc+0xc6>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003326:	2605                	addiw	a2,a2,1
    80003328:	2485                	addiw	s1,s1,1
    8000332a:	fd4618e3          	bne	a2,s4,800032fa <balloc+0x80>
    8000332e:	b759                	j	800032b4 <balloc+0x3a>
  panic("balloc: out of blocks");
    80003330:	00005517          	auipc	a0,0x5
    80003334:	22050513          	addi	a0,a0,544 # 80008550 <syscalls+0x110>
    80003338:	ffffd097          	auipc	ra,0xffffd
    8000333c:	210080e7          	jalr	528(ra) # 80000548 <panic>
        bp->data[bi/8] |= m;  // Mark block in use.
    80003340:	974a                	add	a4,a4,s2
    80003342:	8fd5                	or	a5,a5,a3
    80003344:	04f70c23          	sb	a5,88(a4)
        log_write(bp);
    80003348:	854a                	mv	a0,s2
    8000334a:	00001097          	auipc	ra,0x1
    8000334e:	002080e7          	jalr	2(ra) # 8000434c <log_write>
        brelse(bp);
    80003352:	854a                	mv	a0,s2
    80003354:	00000097          	auipc	ra,0x0
    80003358:	d94080e7          	jalr	-620(ra) # 800030e8 <brelse>
  bp = bread(dev, bno);
    8000335c:	85a6                	mv	a1,s1
    8000335e:	855e                	mv	a0,s7
    80003360:	00000097          	auipc	ra,0x0
    80003364:	c58080e7          	jalr	-936(ra) # 80002fb8 <bread>
    80003368:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    8000336a:	40000613          	li	a2,1024
    8000336e:	4581                	li	a1,0
    80003370:	05850513          	addi	a0,a0,88
    80003374:	ffffe097          	auipc	ra,0xffffe
    80003378:	a16080e7          	jalr	-1514(ra) # 80000d8a <memset>
  log_write(bp);
    8000337c:	854a                	mv	a0,s2
    8000337e:	00001097          	auipc	ra,0x1
    80003382:	fce080e7          	jalr	-50(ra) # 8000434c <log_write>
  brelse(bp);
    80003386:	854a                	mv	a0,s2
    80003388:	00000097          	auipc	ra,0x0
    8000338c:	d60080e7          	jalr	-672(ra) # 800030e8 <brelse>
}
    80003390:	8526                	mv	a0,s1
    80003392:	60e6                	ld	ra,88(sp)
    80003394:	6446                	ld	s0,80(sp)
    80003396:	64a6                	ld	s1,72(sp)
    80003398:	6906                	ld	s2,64(sp)
    8000339a:	79e2                	ld	s3,56(sp)
    8000339c:	7a42                	ld	s4,48(sp)
    8000339e:	7aa2                	ld	s5,40(sp)
    800033a0:	7b02                	ld	s6,32(sp)
    800033a2:	6be2                	ld	s7,24(sp)
    800033a4:	6c42                	ld	s8,16(sp)
    800033a6:	6ca2                	ld	s9,8(sp)
    800033a8:	6125                	addi	sp,sp,96
    800033aa:	8082                	ret

00000000800033ac <bmap>:

// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
static uint
bmap(struct inode *ip, uint bn)
{
    800033ac:	7179                	addi	sp,sp,-48
    800033ae:	f406                	sd	ra,40(sp)
    800033b0:	f022                	sd	s0,32(sp)
    800033b2:	ec26                	sd	s1,24(sp)
    800033b4:	e84a                	sd	s2,16(sp)
    800033b6:	e44e                	sd	s3,8(sp)
    800033b8:	e052                	sd	s4,0(sp)
    800033ba:	1800                	addi	s0,sp,48
    800033bc:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    800033be:	47ad                	li	a5,11
    800033c0:	04b7fe63          	bgeu	a5,a1,8000341c <bmap+0x70>
    if((addr = ip->addrs[bn]) == 0)
      ip->addrs[bn] = addr = balloc(ip->dev);
    return addr;
  }
  bn -= NDIRECT;
    800033c4:	ff45849b          	addiw	s1,a1,-12
    800033c8:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    800033cc:	0ff00793          	li	a5,255
    800033d0:	0ae7e363          	bltu	a5,a4,80003476 <bmap+0xca>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0)
    800033d4:	08052583          	lw	a1,128(a0)
    800033d8:	c5ad                	beqz	a1,80003442 <bmap+0x96>
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
    bp = bread(ip->dev, addr);
    800033da:	00092503          	lw	a0,0(s2)
    800033de:	00000097          	auipc	ra,0x0
    800033e2:	bda080e7          	jalr	-1062(ra) # 80002fb8 <bread>
    800033e6:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    800033e8:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    800033ec:	02049593          	slli	a1,s1,0x20
    800033f0:	9181                	srli	a1,a1,0x20
    800033f2:	058a                	slli	a1,a1,0x2
    800033f4:	00b784b3          	add	s1,a5,a1
    800033f8:	0004a983          	lw	s3,0(s1)
    800033fc:	04098d63          	beqz	s3,80003456 <bmap+0xaa>
      a[bn] = addr = balloc(ip->dev);
      log_write(bp);
    }
    brelse(bp);
    80003400:	8552                	mv	a0,s4
    80003402:	00000097          	auipc	ra,0x0
    80003406:	ce6080e7          	jalr	-794(ra) # 800030e8 <brelse>
    return addr;
  }

  panic("bmap: out of range");
}
    8000340a:	854e                	mv	a0,s3
    8000340c:	70a2                	ld	ra,40(sp)
    8000340e:	7402                	ld	s0,32(sp)
    80003410:	64e2                	ld	s1,24(sp)
    80003412:	6942                	ld	s2,16(sp)
    80003414:	69a2                	ld	s3,8(sp)
    80003416:	6a02                	ld	s4,0(sp)
    80003418:	6145                	addi	sp,sp,48
    8000341a:	8082                	ret
    if((addr = ip->addrs[bn]) == 0)
    8000341c:	02059493          	slli	s1,a1,0x20
    80003420:	9081                	srli	s1,s1,0x20
    80003422:	048a                	slli	s1,s1,0x2
    80003424:	94aa                	add	s1,s1,a0
    80003426:	0504a983          	lw	s3,80(s1)
    8000342a:	fe0990e3          	bnez	s3,8000340a <bmap+0x5e>
      ip->addrs[bn] = addr = balloc(ip->dev);
    8000342e:	4108                	lw	a0,0(a0)
    80003430:	00000097          	auipc	ra,0x0
    80003434:	e4a080e7          	jalr	-438(ra) # 8000327a <balloc>
    80003438:	0005099b          	sext.w	s3,a0
    8000343c:	0534a823          	sw	s3,80(s1)
    80003440:	b7e9                	j	8000340a <bmap+0x5e>
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
    80003442:	4108                	lw	a0,0(a0)
    80003444:	00000097          	auipc	ra,0x0
    80003448:	e36080e7          	jalr	-458(ra) # 8000327a <balloc>
    8000344c:	0005059b          	sext.w	a1,a0
    80003450:	08b92023          	sw	a1,128(s2)
    80003454:	b759                	j	800033da <bmap+0x2e>
      a[bn] = addr = balloc(ip->dev);
    80003456:	00092503          	lw	a0,0(s2)
    8000345a:	00000097          	auipc	ra,0x0
    8000345e:	e20080e7          	jalr	-480(ra) # 8000327a <balloc>
    80003462:	0005099b          	sext.w	s3,a0
    80003466:	0134a023          	sw	s3,0(s1)
      log_write(bp);
    8000346a:	8552                	mv	a0,s4
    8000346c:	00001097          	auipc	ra,0x1
    80003470:	ee0080e7          	jalr	-288(ra) # 8000434c <log_write>
    80003474:	b771                	j	80003400 <bmap+0x54>
  panic("bmap: out of range");
    80003476:	00005517          	auipc	a0,0x5
    8000347a:	0f250513          	addi	a0,a0,242 # 80008568 <syscalls+0x128>
    8000347e:	ffffd097          	auipc	ra,0xffffd
    80003482:	0ca080e7          	jalr	202(ra) # 80000548 <panic>

0000000080003486 <iget>:
{
    80003486:	7179                	addi	sp,sp,-48
    80003488:	f406                	sd	ra,40(sp)
    8000348a:	f022                	sd	s0,32(sp)
    8000348c:	ec26                	sd	s1,24(sp)
    8000348e:	e84a                	sd	s2,16(sp)
    80003490:	e44e                	sd	s3,8(sp)
    80003492:	e052                	sd	s4,0(sp)
    80003494:	1800                	addi	s0,sp,48
    80003496:	89aa                	mv	s3,a0
    80003498:	8a2e                	mv	s4,a1
  acquire(&icache.lock);
    8000349a:	0001d517          	auipc	a0,0x1d
    8000349e:	1c650513          	addi	a0,a0,454 # 80020660 <icache>
    800034a2:	ffffd097          	auipc	ra,0xffffd
    800034a6:	7ec080e7          	jalr	2028(ra) # 80000c8e <acquire>
  empty = 0;
    800034aa:	4901                	li	s2,0
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
    800034ac:	0001d497          	auipc	s1,0x1d
    800034b0:	1cc48493          	addi	s1,s1,460 # 80020678 <icache+0x18>
    800034b4:	0001f697          	auipc	a3,0x1f
    800034b8:	c5468693          	addi	a3,a3,-940 # 80022108 <log>
    800034bc:	a039                	j	800034ca <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800034be:	02090b63          	beqz	s2,800034f4 <iget+0x6e>
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
    800034c2:	08848493          	addi	s1,s1,136
    800034c6:	02d48a63          	beq	s1,a3,800034fa <iget+0x74>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    800034ca:	449c                	lw	a5,8(s1)
    800034cc:	fef059e3          	blez	a5,800034be <iget+0x38>
    800034d0:	4098                	lw	a4,0(s1)
    800034d2:	ff3716e3          	bne	a4,s3,800034be <iget+0x38>
    800034d6:	40d8                	lw	a4,4(s1)
    800034d8:	ff4713e3          	bne	a4,s4,800034be <iget+0x38>
      ip->ref++;
    800034dc:	2785                	addiw	a5,a5,1
    800034de:	c49c                	sw	a5,8(s1)
      release(&icache.lock);
    800034e0:	0001d517          	auipc	a0,0x1d
    800034e4:	18050513          	addi	a0,a0,384 # 80020660 <icache>
    800034e8:	ffffe097          	auipc	ra,0xffffe
    800034ec:	85a080e7          	jalr	-1958(ra) # 80000d42 <release>
      return ip;
    800034f0:	8926                	mv	s2,s1
    800034f2:	a03d                	j	80003520 <iget+0x9a>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800034f4:	f7f9                	bnez	a5,800034c2 <iget+0x3c>
    800034f6:	8926                	mv	s2,s1
    800034f8:	b7e9                	j	800034c2 <iget+0x3c>
  if(empty == 0)
    800034fa:	02090c63          	beqz	s2,80003532 <iget+0xac>
  ip->dev = dev;
    800034fe:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80003502:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    80003506:	4785                	li	a5,1
    80003508:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    8000350c:	04092023          	sw	zero,64(s2)
  release(&icache.lock);
    80003510:	0001d517          	auipc	a0,0x1d
    80003514:	15050513          	addi	a0,a0,336 # 80020660 <icache>
    80003518:	ffffe097          	auipc	ra,0xffffe
    8000351c:	82a080e7          	jalr	-2006(ra) # 80000d42 <release>
}
    80003520:	854a                	mv	a0,s2
    80003522:	70a2                	ld	ra,40(sp)
    80003524:	7402                	ld	s0,32(sp)
    80003526:	64e2                	ld	s1,24(sp)
    80003528:	6942                	ld	s2,16(sp)
    8000352a:	69a2                	ld	s3,8(sp)
    8000352c:	6a02                	ld	s4,0(sp)
    8000352e:	6145                	addi	sp,sp,48
    80003530:	8082                	ret
    panic("iget: no inodes");
    80003532:	00005517          	auipc	a0,0x5
    80003536:	04e50513          	addi	a0,a0,78 # 80008580 <syscalls+0x140>
    8000353a:	ffffd097          	auipc	ra,0xffffd
    8000353e:	00e080e7          	jalr	14(ra) # 80000548 <panic>

0000000080003542 <fsinit>:
fsinit(int dev) {
    80003542:	7179                	addi	sp,sp,-48
    80003544:	f406                	sd	ra,40(sp)
    80003546:	f022                	sd	s0,32(sp)
    80003548:	ec26                	sd	s1,24(sp)
    8000354a:	e84a                	sd	s2,16(sp)
    8000354c:	e44e                	sd	s3,8(sp)
    8000354e:	1800                	addi	s0,sp,48
    80003550:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80003552:	4585                	li	a1,1
    80003554:	00000097          	auipc	ra,0x0
    80003558:	a64080e7          	jalr	-1436(ra) # 80002fb8 <bread>
    8000355c:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    8000355e:	0001d997          	auipc	s3,0x1d
    80003562:	0e298993          	addi	s3,s3,226 # 80020640 <sb>
    80003566:	02000613          	li	a2,32
    8000356a:	05850593          	addi	a1,a0,88
    8000356e:	854e                	mv	a0,s3
    80003570:	ffffe097          	auipc	ra,0xffffe
    80003574:	87a080e7          	jalr	-1926(ra) # 80000dea <memmove>
  brelse(bp);
    80003578:	8526                	mv	a0,s1
    8000357a:	00000097          	auipc	ra,0x0
    8000357e:	b6e080e7          	jalr	-1170(ra) # 800030e8 <brelse>
  if(sb.magic != FSMAGIC)
    80003582:	0009a703          	lw	a4,0(s3)
    80003586:	102037b7          	lui	a5,0x10203
    8000358a:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    8000358e:	02f71263          	bne	a4,a5,800035b2 <fsinit+0x70>
  initlog(dev, &sb);
    80003592:	0001d597          	auipc	a1,0x1d
    80003596:	0ae58593          	addi	a1,a1,174 # 80020640 <sb>
    8000359a:	854a                	mv	a0,s2
    8000359c:	00001097          	auipc	ra,0x1
    800035a0:	b38080e7          	jalr	-1224(ra) # 800040d4 <initlog>
}
    800035a4:	70a2                	ld	ra,40(sp)
    800035a6:	7402                	ld	s0,32(sp)
    800035a8:	64e2                	ld	s1,24(sp)
    800035aa:	6942                	ld	s2,16(sp)
    800035ac:	69a2                	ld	s3,8(sp)
    800035ae:	6145                	addi	sp,sp,48
    800035b0:	8082                	ret
    panic("invalid file system");
    800035b2:	00005517          	auipc	a0,0x5
    800035b6:	fde50513          	addi	a0,a0,-34 # 80008590 <syscalls+0x150>
    800035ba:	ffffd097          	auipc	ra,0xffffd
    800035be:	f8e080e7          	jalr	-114(ra) # 80000548 <panic>

00000000800035c2 <iinit>:
{
    800035c2:	7179                	addi	sp,sp,-48
    800035c4:	f406                	sd	ra,40(sp)
    800035c6:	f022                	sd	s0,32(sp)
    800035c8:	ec26                	sd	s1,24(sp)
    800035ca:	e84a                	sd	s2,16(sp)
    800035cc:	e44e                	sd	s3,8(sp)
    800035ce:	1800                	addi	s0,sp,48
  initlock(&icache.lock, "icache");
    800035d0:	00005597          	auipc	a1,0x5
    800035d4:	fd858593          	addi	a1,a1,-40 # 800085a8 <syscalls+0x168>
    800035d8:	0001d517          	auipc	a0,0x1d
    800035dc:	08850513          	addi	a0,a0,136 # 80020660 <icache>
    800035e0:	ffffd097          	auipc	ra,0xffffd
    800035e4:	61e080e7          	jalr	1566(ra) # 80000bfe <initlock>
  for(i = 0; i < NINODE; i++) {
    800035e8:	0001d497          	auipc	s1,0x1d
    800035ec:	0a048493          	addi	s1,s1,160 # 80020688 <icache+0x28>
    800035f0:	0001f997          	auipc	s3,0x1f
    800035f4:	b2898993          	addi	s3,s3,-1240 # 80022118 <log+0x10>
    initsleeplock(&icache.inode[i].lock, "inode");
    800035f8:	00005917          	auipc	s2,0x5
    800035fc:	fb890913          	addi	s2,s2,-72 # 800085b0 <syscalls+0x170>
    80003600:	85ca                	mv	a1,s2
    80003602:	8526                	mv	a0,s1
    80003604:	00001097          	auipc	ra,0x1
    80003608:	e36080e7          	jalr	-458(ra) # 8000443a <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    8000360c:	08848493          	addi	s1,s1,136
    80003610:	ff3498e3          	bne	s1,s3,80003600 <iinit+0x3e>
}
    80003614:	70a2                	ld	ra,40(sp)
    80003616:	7402                	ld	s0,32(sp)
    80003618:	64e2                	ld	s1,24(sp)
    8000361a:	6942                	ld	s2,16(sp)
    8000361c:	69a2                	ld	s3,8(sp)
    8000361e:	6145                	addi	sp,sp,48
    80003620:	8082                	ret

0000000080003622 <ialloc>:
{
    80003622:	715d                	addi	sp,sp,-80
    80003624:	e486                	sd	ra,72(sp)
    80003626:	e0a2                	sd	s0,64(sp)
    80003628:	fc26                	sd	s1,56(sp)
    8000362a:	f84a                	sd	s2,48(sp)
    8000362c:	f44e                	sd	s3,40(sp)
    8000362e:	f052                	sd	s4,32(sp)
    80003630:	ec56                	sd	s5,24(sp)
    80003632:	e85a                	sd	s6,16(sp)
    80003634:	e45e                	sd	s7,8(sp)
    80003636:	0880                	addi	s0,sp,80
  for(inum = 1; inum < sb.ninodes; inum++){
    80003638:	0001d717          	auipc	a4,0x1d
    8000363c:	01472703          	lw	a4,20(a4) # 8002064c <sb+0xc>
    80003640:	4785                	li	a5,1
    80003642:	04e7fa63          	bgeu	a5,a4,80003696 <ialloc+0x74>
    80003646:	8aaa                	mv	s5,a0
    80003648:	8bae                	mv	s7,a1
    8000364a:	4485                	li	s1,1
    bp = bread(dev, IBLOCK(inum, sb));
    8000364c:	0001da17          	auipc	s4,0x1d
    80003650:	ff4a0a13          	addi	s4,s4,-12 # 80020640 <sb>
    80003654:	00048b1b          	sext.w	s6,s1
    80003658:	0044d593          	srli	a1,s1,0x4
    8000365c:	018a2783          	lw	a5,24(s4)
    80003660:	9dbd                	addw	a1,a1,a5
    80003662:	8556                	mv	a0,s5
    80003664:	00000097          	auipc	ra,0x0
    80003668:	954080e7          	jalr	-1708(ra) # 80002fb8 <bread>
    8000366c:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    8000366e:	05850993          	addi	s3,a0,88
    80003672:	00f4f793          	andi	a5,s1,15
    80003676:	079a                	slli	a5,a5,0x6
    80003678:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    8000367a:	00099783          	lh	a5,0(s3)
    8000367e:	c785                	beqz	a5,800036a6 <ialloc+0x84>
    brelse(bp);
    80003680:	00000097          	auipc	ra,0x0
    80003684:	a68080e7          	jalr	-1432(ra) # 800030e8 <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    80003688:	0485                	addi	s1,s1,1
    8000368a:	00ca2703          	lw	a4,12(s4)
    8000368e:	0004879b          	sext.w	a5,s1
    80003692:	fce7e1e3          	bltu	a5,a4,80003654 <ialloc+0x32>
  panic("ialloc: no inodes");
    80003696:	00005517          	auipc	a0,0x5
    8000369a:	f2250513          	addi	a0,a0,-222 # 800085b8 <syscalls+0x178>
    8000369e:	ffffd097          	auipc	ra,0xffffd
    800036a2:	eaa080e7          	jalr	-342(ra) # 80000548 <panic>
      memset(dip, 0, sizeof(*dip));
    800036a6:	04000613          	li	a2,64
    800036aa:	4581                	li	a1,0
    800036ac:	854e                	mv	a0,s3
    800036ae:	ffffd097          	auipc	ra,0xffffd
    800036b2:	6dc080e7          	jalr	1756(ra) # 80000d8a <memset>
      dip->type = type;
    800036b6:	01799023          	sh	s7,0(s3)
      log_write(bp);   // mark it allocated on the disk
    800036ba:	854a                	mv	a0,s2
    800036bc:	00001097          	auipc	ra,0x1
    800036c0:	c90080e7          	jalr	-880(ra) # 8000434c <log_write>
      brelse(bp);
    800036c4:	854a                	mv	a0,s2
    800036c6:	00000097          	auipc	ra,0x0
    800036ca:	a22080e7          	jalr	-1502(ra) # 800030e8 <brelse>
      return iget(dev, inum);
    800036ce:	85da                	mv	a1,s6
    800036d0:	8556                	mv	a0,s5
    800036d2:	00000097          	auipc	ra,0x0
    800036d6:	db4080e7          	jalr	-588(ra) # 80003486 <iget>
}
    800036da:	60a6                	ld	ra,72(sp)
    800036dc:	6406                	ld	s0,64(sp)
    800036de:	74e2                	ld	s1,56(sp)
    800036e0:	7942                	ld	s2,48(sp)
    800036e2:	79a2                	ld	s3,40(sp)
    800036e4:	7a02                	ld	s4,32(sp)
    800036e6:	6ae2                	ld	s5,24(sp)
    800036e8:	6b42                	ld	s6,16(sp)
    800036ea:	6ba2                	ld	s7,8(sp)
    800036ec:	6161                	addi	sp,sp,80
    800036ee:	8082                	ret

00000000800036f0 <iupdate>:
{
    800036f0:	1101                	addi	sp,sp,-32
    800036f2:	ec06                	sd	ra,24(sp)
    800036f4:	e822                	sd	s0,16(sp)
    800036f6:	e426                	sd	s1,8(sp)
    800036f8:	e04a                	sd	s2,0(sp)
    800036fa:	1000                	addi	s0,sp,32
    800036fc:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800036fe:	415c                	lw	a5,4(a0)
    80003700:	0047d79b          	srliw	a5,a5,0x4
    80003704:	0001d597          	auipc	a1,0x1d
    80003708:	f545a583          	lw	a1,-172(a1) # 80020658 <sb+0x18>
    8000370c:	9dbd                	addw	a1,a1,a5
    8000370e:	4108                	lw	a0,0(a0)
    80003710:	00000097          	auipc	ra,0x0
    80003714:	8a8080e7          	jalr	-1880(ra) # 80002fb8 <bread>
    80003718:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    8000371a:	05850793          	addi	a5,a0,88
    8000371e:	40c8                	lw	a0,4(s1)
    80003720:	893d                	andi	a0,a0,15
    80003722:	051a                	slli	a0,a0,0x6
    80003724:	953e                	add	a0,a0,a5
  dip->type = ip->type;
    80003726:	04449703          	lh	a4,68(s1)
    8000372a:	00e51023          	sh	a4,0(a0)
  dip->major = ip->major;
    8000372e:	04649703          	lh	a4,70(s1)
    80003732:	00e51123          	sh	a4,2(a0)
  dip->minor = ip->minor;
    80003736:	04849703          	lh	a4,72(s1)
    8000373a:	00e51223          	sh	a4,4(a0)
  dip->nlink = ip->nlink;
    8000373e:	04a49703          	lh	a4,74(s1)
    80003742:	00e51323          	sh	a4,6(a0)
  dip->size = ip->size;
    80003746:	44f8                	lw	a4,76(s1)
    80003748:	c518                	sw	a4,8(a0)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    8000374a:	03400613          	li	a2,52
    8000374e:	05048593          	addi	a1,s1,80
    80003752:	0531                	addi	a0,a0,12
    80003754:	ffffd097          	auipc	ra,0xffffd
    80003758:	696080e7          	jalr	1686(ra) # 80000dea <memmove>
  log_write(bp);
    8000375c:	854a                	mv	a0,s2
    8000375e:	00001097          	auipc	ra,0x1
    80003762:	bee080e7          	jalr	-1042(ra) # 8000434c <log_write>
  brelse(bp);
    80003766:	854a                	mv	a0,s2
    80003768:	00000097          	auipc	ra,0x0
    8000376c:	980080e7          	jalr	-1664(ra) # 800030e8 <brelse>
}
    80003770:	60e2                	ld	ra,24(sp)
    80003772:	6442                	ld	s0,16(sp)
    80003774:	64a2                	ld	s1,8(sp)
    80003776:	6902                	ld	s2,0(sp)
    80003778:	6105                	addi	sp,sp,32
    8000377a:	8082                	ret

000000008000377c <idup>:
{
    8000377c:	1101                	addi	sp,sp,-32
    8000377e:	ec06                	sd	ra,24(sp)
    80003780:	e822                	sd	s0,16(sp)
    80003782:	e426                	sd	s1,8(sp)
    80003784:	1000                	addi	s0,sp,32
    80003786:	84aa                	mv	s1,a0
  acquire(&icache.lock);
    80003788:	0001d517          	auipc	a0,0x1d
    8000378c:	ed850513          	addi	a0,a0,-296 # 80020660 <icache>
    80003790:	ffffd097          	auipc	ra,0xffffd
    80003794:	4fe080e7          	jalr	1278(ra) # 80000c8e <acquire>
  ip->ref++;
    80003798:	449c                	lw	a5,8(s1)
    8000379a:	2785                	addiw	a5,a5,1
    8000379c:	c49c                	sw	a5,8(s1)
  release(&icache.lock);
    8000379e:	0001d517          	auipc	a0,0x1d
    800037a2:	ec250513          	addi	a0,a0,-318 # 80020660 <icache>
    800037a6:	ffffd097          	auipc	ra,0xffffd
    800037aa:	59c080e7          	jalr	1436(ra) # 80000d42 <release>
}
    800037ae:	8526                	mv	a0,s1
    800037b0:	60e2                	ld	ra,24(sp)
    800037b2:	6442                	ld	s0,16(sp)
    800037b4:	64a2                	ld	s1,8(sp)
    800037b6:	6105                	addi	sp,sp,32
    800037b8:	8082                	ret

00000000800037ba <ilock>:
{
    800037ba:	1101                	addi	sp,sp,-32
    800037bc:	ec06                	sd	ra,24(sp)
    800037be:	e822                	sd	s0,16(sp)
    800037c0:	e426                	sd	s1,8(sp)
    800037c2:	e04a                	sd	s2,0(sp)
    800037c4:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    800037c6:	c115                	beqz	a0,800037ea <ilock+0x30>
    800037c8:	84aa                	mv	s1,a0
    800037ca:	451c                	lw	a5,8(a0)
    800037cc:	00f05f63          	blez	a5,800037ea <ilock+0x30>
  acquiresleep(&ip->lock);
    800037d0:	0541                	addi	a0,a0,16
    800037d2:	00001097          	auipc	ra,0x1
    800037d6:	ca2080e7          	jalr	-862(ra) # 80004474 <acquiresleep>
  if(ip->valid == 0){
    800037da:	40bc                	lw	a5,64(s1)
    800037dc:	cf99                	beqz	a5,800037fa <ilock+0x40>
}
    800037de:	60e2                	ld	ra,24(sp)
    800037e0:	6442                	ld	s0,16(sp)
    800037e2:	64a2                	ld	s1,8(sp)
    800037e4:	6902                	ld	s2,0(sp)
    800037e6:	6105                	addi	sp,sp,32
    800037e8:	8082                	ret
    panic("ilock");
    800037ea:	00005517          	auipc	a0,0x5
    800037ee:	de650513          	addi	a0,a0,-538 # 800085d0 <syscalls+0x190>
    800037f2:	ffffd097          	auipc	ra,0xffffd
    800037f6:	d56080e7          	jalr	-682(ra) # 80000548 <panic>
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800037fa:	40dc                	lw	a5,4(s1)
    800037fc:	0047d79b          	srliw	a5,a5,0x4
    80003800:	0001d597          	auipc	a1,0x1d
    80003804:	e585a583          	lw	a1,-424(a1) # 80020658 <sb+0x18>
    80003808:	9dbd                	addw	a1,a1,a5
    8000380a:	4088                	lw	a0,0(s1)
    8000380c:	fffff097          	auipc	ra,0xfffff
    80003810:	7ac080e7          	jalr	1964(ra) # 80002fb8 <bread>
    80003814:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003816:	05850593          	addi	a1,a0,88
    8000381a:	40dc                	lw	a5,4(s1)
    8000381c:	8bbd                	andi	a5,a5,15
    8000381e:	079a                	slli	a5,a5,0x6
    80003820:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003822:	00059783          	lh	a5,0(a1)
    80003826:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    8000382a:	00259783          	lh	a5,2(a1)
    8000382e:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80003832:	00459783          	lh	a5,4(a1)
    80003836:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    8000383a:	00659783          	lh	a5,6(a1)
    8000383e:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80003842:	459c                	lw	a5,8(a1)
    80003844:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003846:	03400613          	li	a2,52
    8000384a:	05b1                	addi	a1,a1,12
    8000384c:	05048513          	addi	a0,s1,80
    80003850:	ffffd097          	auipc	ra,0xffffd
    80003854:	59a080e7          	jalr	1434(ra) # 80000dea <memmove>
    brelse(bp);
    80003858:	854a                	mv	a0,s2
    8000385a:	00000097          	auipc	ra,0x0
    8000385e:	88e080e7          	jalr	-1906(ra) # 800030e8 <brelse>
    ip->valid = 1;
    80003862:	4785                	li	a5,1
    80003864:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    80003866:	04449783          	lh	a5,68(s1)
    8000386a:	fbb5                	bnez	a5,800037de <ilock+0x24>
      panic("ilock: no type");
    8000386c:	00005517          	auipc	a0,0x5
    80003870:	d6c50513          	addi	a0,a0,-660 # 800085d8 <syscalls+0x198>
    80003874:	ffffd097          	auipc	ra,0xffffd
    80003878:	cd4080e7          	jalr	-812(ra) # 80000548 <panic>

000000008000387c <iunlock>:
{
    8000387c:	1101                	addi	sp,sp,-32
    8000387e:	ec06                	sd	ra,24(sp)
    80003880:	e822                	sd	s0,16(sp)
    80003882:	e426                	sd	s1,8(sp)
    80003884:	e04a                	sd	s2,0(sp)
    80003886:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80003888:	c905                	beqz	a0,800038b8 <iunlock+0x3c>
    8000388a:	84aa                	mv	s1,a0
    8000388c:	01050913          	addi	s2,a0,16
    80003890:	854a                	mv	a0,s2
    80003892:	00001097          	auipc	ra,0x1
    80003896:	c7c080e7          	jalr	-900(ra) # 8000450e <holdingsleep>
    8000389a:	cd19                	beqz	a0,800038b8 <iunlock+0x3c>
    8000389c:	449c                	lw	a5,8(s1)
    8000389e:	00f05d63          	blez	a5,800038b8 <iunlock+0x3c>
  releasesleep(&ip->lock);
    800038a2:	854a                	mv	a0,s2
    800038a4:	00001097          	auipc	ra,0x1
    800038a8:	c26080e7          	jalr	-986(ra) # 800044ca <releasesleep>
}
    800038ac:	60e2                	ld	ra,24(sp)
    800038ae:	6442                	ld	s0,16(sp)
    800038b0:	64a2                	ld	s1,8(sp)
    800038b2:	6902                	ld	s2,0(sp)
    800038b4:	6105                	addi	sp,sp,32
    800038b6:	8082                	ret
    panic("iunlock");
    800038b8:	00005517          	auipc	a0,0x5
    800038bc:	d3050513          	addi	a0,a0,-720 # 800085e8 <syscalls+0x1a8>
    800038c0:	ffffd097          	auipc	ra,0xffffd
    800038c4:	c88080e7          	jalr	-888(ra) # 80000548 <panic>

00000000800038c8 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800038c8:	7179                	addi	sp,sp,-48
    800038ca:	f406                	sd	ra,40(sp)
    800038cc:	f022                	sd	s0,32(sp)
    800038ce:	ec26                	sd	s1,24(sp)
    800038d0:	e84a                	sd	s2,16(sp)
    800038d2:	e44e                	sd	s3,8(sp)
    800038d4:	e052                	sd	s4,0(sp)
    800038d6:	1800                	addi	s0,sp,48
    800038d8:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    800038da:	05050493          	addi	s1,a0,80
    800038de:	08050913          	addi	s2,a0,128
    800038e2:	a021                	j	800038ea <itrunc+0x22>
    800038e4:	0491                	addi	s1,s1,4
    800038e6:	01248d63          	beq	s1,s2,80003900 <itrunc+0x38>
    if(ip->addrs[i]){
    800038ea:	408c                	lw	a1,0(s1)
    800038ec:	dde5                	beqz	a1,800038e4 <itrunc+0x1c>
      bfree(ip->dev, ip->addrs[i]);
    800038ee:	0009a503          	lw	a0,0(s3)
    800038f2:	00000097          	auipc	ra,0x0
    800038f6:	90c080e7          	jalr	-1780(ra) # 800031fe <bfree>
      ip->addrs[i] = 0;
    800038fa:	0004a023          	sw	zero,0(s1)
    800038fe:	b7dd                	j	800038e4 <itrunc+0x1c>
    }
  }

  if(ip->addrs[NDIRECT]){
    80003900:	0809a583          	lw	a1,128(s3)
    80003904:	e185                	bnez	a1,80003924 <itrunc+0x5c>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003906:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    8000390a:	854e                	mv	a0,s3
    8000390c:	00000097          	auipc	ra,0x0
    80003910:	de4080e7          	jalr	-540(ra) # 800036f0 <iupdate>
}
    80003914:	70a2                	ld	ra,40(sp)
    80003916:	7402                	ld	s0,32(sp)
    80003918:	64e2                	ld	s1,24(sp)
    8000391a:	6942                	ld	s2,16(sp)
    8000391c:	69a2                	ld	s3,8(sp)
    8000391e:	6a02                	ld	s4,0(sp)
    80003920:	6145                	addi	sp,sp,48
    80003922:	8082                	ret
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003924:	0009a503          	lw	a0,0(s3)
    80003928:	fffff097          	auipc	ra,0xfffff
    8000392c:	690080e7          	jalr	1680(ra) # 80002fb8 <bread>
    80003930:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80003932:	05850493          	addi	s1,a0,88
    80003936:	45850913          	addi	s2,a0,1112
    8000393a:	a811                	j	8000394e <itrunc+0x86>
        bfree(ip->dev, a[j]);
    8000393c:	0009a503          	lw	a0,0(s3)
    80003940:	00000097          	auipc	ra,0x0
    80003944:	8be080e7          	jalr	-1858(ra) # 800031fe <bfree>
    for(j = 0; j < NINDIRECT; j++){
    80003948:	0491                	addi	s1,s1,4
    8000394a:	01248563          	beq	s1,s2,80003954 <itrunc+0x8c>
      if(a[j])
    8000394e:	408c                	lw	a1,0(s1)
    80003950:	dde5                	beqz	a1,80003948 <itrunc+0x80>
    80003952:	b7ed                	j	8000393c <itrunc+0x74>
    brelse(bp);
    80003954:	8552                	mv	a0,s4
    80003956:	fffff097          	auipc	ra,0xfffff
    8000395a:	792080e7          	jalr	1938(ra) # 800030e8 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    8000395e:	0809a583          	lw	a1,128(s3)
    80003962:	0009a503          	lw	a0,0(s3)
    80003966:	00000097          	auipc	ra,0x0
    8000396a:	898080e7          	jalr	-1896(ra) # 800031fe <bfree>
    ip->addrs[NDIRECT] = 0;
    8000396e:	0809a023          	sw	zero,128(s3)
    80003972:	bf51                	j	80003906 <itrunc+0x3e>

0000000080003974 <iput>:
{
    80003974:	1101                	addi	sp,sp,-32
    80003976:	ec06                	sd	ra,24(sp)
    80003978:	e822                	sd	s0,16(sp)
    8000397a:	e426                	sd	s1,8(sp)
    8000397c:	e04a                	sd	s2,0(sp)
    8000397e:	1000                	addi	s0,sp,32
    80003980:	84aa                	mv	s1,a0
  acquire(&icache.lock);
    80003982:	0001d517          	auipc	a0,0x1d
    80003986:	cde50513          	addi	a0,a0,-802 # 80020660 <icache>
    8000398a:	ffffd097          	auipc	ra,0xffffd
    8000398e:	304080e7          	jalr	772(ra) # 80000c8e <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003992:	4498                	lw	a4,8(s1)
    80003994:	4785                	li	a5,1
    80003996:	02f70363          	beq	a4,a5,800039bc <iput+0x48>
  ip->ref--;
    8000399a:	449c                	lw	a5,8(s1)
    8000399c:	37fd                	addiw	a5,a5,-1
    8000399e:	c49c                	sw	a5,8(s1)
  release(&icache.lock);
    800039a0:	0001d517          	auipc	a0,0x1d
    800039a4:	cc050513          	addi	a0,a0,-832 # 80020660 <icache>
    800039a8:	ffffd097          	auipc	ra,0xffffd
    800039ac:	39a080e7          	jalr	922(ra) # 80000d42 <release>
}
    800039b0:	60e2                	ld	ra,24(sp)
    800039b2:	6442                	ld	s0,16(sp)
    800039b4:	64a2                	ld	s1,8(sp)
    800039b6:	6902                	ld	s2,0(sp)
    800039b8:	6105                	addi	sp,sp,32
    800039ba:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800039bc:	40bc                	lw	a5,64(s1)
    800039be:	dff1                	beqz	a5,8000399a <iput+0x26>
    800039c0:	04a49783          	lh	a5,74(s1)
    800039c4:	fbf9                	bnez	a5,8000399a <iput+0x26>
    acquiresleep(&ip->lock);
    800039c6:	01048913          	addi	s2,s1,16
    800039ca:	854a                	mv	a0,s2
    800039cc:	00001097          	auipc	ra,0x1
    800039d0:	aa8080e7          	jalr	-1368(ra) # 80004474 <acquiresleep>
    release(&icache.lock);
    800039d4:	0001d517          	auipc	a0,0x1d
    800039d8:	c8c50513          	addi	a0,a0,-884 # 80020660 <icache>
    800039dc:	ffffd097          	auipc	ra,0xffffd
    800039e0:	366080e7          	jalr	870(ra) # 80000d42 <release>
    itrunc(ip);
    800039e4:	8526                	mv	a0,s1
    800039e6:	00000097          	auipc	ra,0x0
    800039ea:	ee2080e7          	jalr	-286(ra) # 800038c8 <itrunc>
    ip->type = 0;
    800039ee:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    800039f2:	8526                	mv	a0,s1
    800039f4:	00000097          	auipc	ra,0x0
    800039f8:	cfc080e7          	jalr	-772(ra) # 800036f0 <iupdate>
    ip->valid = 0;
    800039fc:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80003a00:	854a                	mv	a0,s2
    80003a02:	00001097          	auipc	ra,0x1
    80003a06:	ac8080e7          	jalr	-1336(ra) # 800044ca <releasesleep>
    acquire(&icache.lock);
    80003a0a:	0001d517          	auipc	a0,0x1d
    80003a0e:	c5650513          	addi	a0,a0,-938 # 80020660 <icache>
    80003a12:	ffffd097          	auipc	ra,0xffffd
    80003a16:	27c080e7          	jalr	636(ra) # 80000c8e <acquire>
    80003a1a:	b741                	j	8000399a <iput+0x26>

0000000080003a1c <iunlockput>:
{
    80003a1c:	1101                	addi	sp,sp,-32
    80003a1e:	ec06                	sd	ra,24(sp)
    80003a20:	e822                	sd	s0,16(sp)
    80003a22:	e426                	sd	s1,8(sp)
    80003a24:	1000                	addi	s0,sp,32
    80003a26:	84aa                	mv	s1,a0
  iunlock(ip);
    80003a28:	00000097          	auipc	ra,0x0
    80003a2c:	e54080e7          	jalr	-428(ra) # 8000387c <iunlock>
  iput(ip);
    80003a30:	8526                	mv	a0,s1
    80003a32:	00000097          	auipc	ra,0x0
    80003a36:	f42080e7          	jalr	-190(ra) # 80003974 <iput>
}
    80003a3a:	60e2                	ld	ra,24(sp)
    80003a3c:	6442                	ld	s0,16(sp)
    80003a3e:	64a2                	ld	s1,8(sp)
    80003a40:	6105                	addi	sp,sp,32
    80003a42:	8082                	ret

0000000080003a44 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003a44:	1141                	addi	sp,sp,-16
    80003a46:	e422                	sd	s0,8(sp)
    80003a48:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003a4a:	411c                	lw	a5,0(a0)
    80003a4c:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003a4e:	415c                	lw	a5,4(a0)
    80003a50:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003a52:	04451783          	lh	a5,68(a0)
    80003a56:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003a5a:	04a51783          	lh	a5,74(a0)
    80003a5e:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003a62:	04c56783          	lwu	a5,76(a0)
    80003a66:	e99c                	sd	a5,16(a1)
}
    80003a68:	6422                	ld	s0,8(sp)
    80003a6a:	0141                	addi	sp,sp,16
    80003a6c:	8082                	ret

0000000080003a6e <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003a6e:	457c                	lw	a5,76(a0)
    80003a70:	0ed7e863          	bltu	a5,a3,80003b60 <readi+0xf2>
{
    80003a74:	7159                	addi	sp,sp,-112
    80003a76:	f486                	sd	ra,104(sp)
    80003a78:	f0a2                	sd	s0,96(sp)
    80003a7a:	eca6                	sd	s1,88(sp)
    80003a7c:	e8ca                	sd	s2,80(sp)
    80003a7e:	e4ce                	sd	s3,72(sp)
    80003a80:	e0d2                	sd	s4,64(sp)
    80003a82:	fc56                	sd	s5,56(sp)
    80003a84:	f85a                	sd	s6,48(sp)
    80003a86:	f45e                	sd	s7,40(sp)
    80003a88:	f062                	sd	s8,32(sp)
    80003a8a:	ec66                	sd	s9,24(sp)
    80003a8c:	e86a                	sd	s10,16(sp)
    80003a8e:	e46e                	sd	s11,8(sp)
    80003a90:	1880                	addi	s0,sp,112
    80003a92:	8baa                	mv	s7,a0
    80003a94:	8c2e                	mv	s8,a1
    80003a96:	8ab2                	mv	s5,a2
    80003a98:	84b6                	mv	s1,a3
    80003a9a:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003a9c:	9f35                	addw	a4,a4,a3
    return 0;
    80003a9e:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80003aa0:	08d76f63          	bltu	a4,a3,80003b3e <readi+0xd0>
  if(off + n > ip->size)
    80003aa4:	00e7f463          	bgeu	a5,a4,80003aac <readi+0x3e>
    n = ip->size - off;
    80003aa8:	40d78b3b          	subw	s6,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003aac:	0a0b0863          	beqz	s6,80003b5c <readi+0xee>
    80003ab0:	4981                	li	s3,0
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    m = min(n - tot, BSIZE - off%BSIZE);
    80003ab2:	40000d13          	li	s10,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003ab6:	5cfd                	li	s9,-1
    80003ab8:	a82d                	j	80003af2 <readi+0x84>
    80003aba:	020a1d93          	slli	s11,s4,0x20
    80003abe:	020ddd93          	srli	s11,s11,0x20
    80003ac2:	05890613          	addi	a2,s2,88
    80003ac6:	86ee                	mv	a3,s11
    80003ac8:	963a                	add	a2,a2,a4
    80003aca:	85d6                	mv	a1,s5
    80003acc:	8562                	mv	a0,s8
    80003ace:	fffff097          	auipc	ra,0xfffff
    80003ad2:	a56080e7          	jalr	-1450(ra) # 80002524 <either_copyout>
    80003ad6:	05950d63          	beq	a0,s9,80003b30 <readi+0xc2>
      brelse(bp);
      break;
    }
    brelse(bp);
    80003ada:	854a                	mv	a0,s2
    80003adc:	fffff097          	auipc	ra,0xfffff
    80003ae0:	60c080e7          	jalr	1548(ra) # 800030e8 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003ae4:	013a09bb          	addw	s3,s4,s3
    80003ae8:	009a04bb          	addw	s1,s4,s1
    80003aec:	9aee                	add	s5,s5,s11
    80003aee:	0569f663          	bgeu	s3,s6,80003b3a <readi+0xcc>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    80003af2:	000ba903          	lw	s2,0(s7)
    80003af6:	00a4d59b          	srliw	a1,s1,0xa
    80003afa:	855e                	mv	a0,s7
    80003afc:	00000097          	auipc	ra,0x0
    80003b00:	8b0080e7          	jalr	-1872(ra) # 800033ac <bmap>
    80003b04:	0005059b          	sext.w	a1,a0
    80003b08:	854a                	mv	a0,s2
    80003b0a:	fffff097          	auipc	ra,0xfffff
    80003b0e:	4ae080e7          	jalr	1198(ra) # 80002fb8 <bread>
    80003b12:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003b14:	3ff4f713          	andi	a4,s1,1023
    80003b18:	40ed07bb          	subw	a5,s10,a4
    80003b1c:	413b06bb          	subw	a3,s6,s3
    80003b20:	8a3e                	mv	s4,a5
    80003b22:	2781                	sext.w	a5,a5
    80003b24:	0006861b          	sext.w	a2,a3
    80003b28:	f8f679e3          	bgeu	a2,a5,80003aba <readi+0x4c>
    80003b2c:	8a36                	mv	s4,a3
    80003b2e:	b771                	j	80003aba <readi+0x4c>
      brelse(bp);
    80003b30:	854a                	mv	a0,s2
    80003b32:	fffff097          	auipc	ra,0xfffff
    80003b36:	5b6080e7          	jalr	1462(ra) # 800030e8 <brelse>
  }
  return tot;
    80003b3a:	0009851b          	sext.w	a0,s3
}
    80003b3e:	70a6                	ld	ra,104(sp)
    80003b40:	7406                	ld	s0,96(sp)
    80003b42:	64e6                	ld	s1,88(sp)
    80003b44:	6946                	ld	s2,80(sp)
    80003b46:	69a6                	ld	s3,72(sp)
    80003b48:	6a06                	ld	s4,64(sp)
    80003b4a:	7ae2                	ld	s5,56(sp)
    80003b4c:	7b42                	ld	s6,48(sp)
    80003b4e:	7ba2                	ld	s7,40(sp)
    80003b50:	7c02                	ld	s8,32(sp)
    80003b52:	6ce2                	ld	s9,24(sp)
    80003b54:	6d42                	ld	s10,16(sp)
    80003b56:	6da2                	ld	s11,8(sp)
    80003b58:	6165                	addi	sp,sp,112
    80003b5a:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003b5c:	89da                	mv	s3,s6
    80003b5e:	bff1                	j	80003b3a <readi+0xcc>
    return 0;
    80003b60:	4501                	li	a0,0
}
    80003b62:	8082                	ret

0000000080003b64 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003b64:	457c                	lw	a5,76(a0)
    80003b66:	10d7e663          	bltu	a5,a3,80003c72 <writei+0x10e>
{
    80003b6a:	7159                	addi	sp,sp,-112
    80003b6c:	f486                	sd	ra,104(sp)
    80003b6e:	f0a2                	sd	s0,96(sp)
    80003b70:	eca6                	sd	s1,88(sp)
    80003b72:	e8ca                	sd	s2,80(sp)
    80003b74:	e4ce                	sd	s3,72(sp)
    80003b76:	e0d2                	sd	s4,64(sp)
    80003b78:	fc56                	sd	s5,56(sp)
    80003b7a:	f85a                	sd	s6,48(sp)
    80003b7c:	f45e                	sd	s7,40(sp)
    80003b7e:	f062                	sd	s8,32(sp)
    80003b80:	ec66                	sd	s9,24(sp)
    80003b82:	e86a                	sd	s10,16(sp)
    80003b84:	e46e                	sd	s11,8(sp)
    80003b86:	1880                	addi	s0,sp,112
    80003b88:	8baa                	mv	s7,a0
    80003b8a:	8c2e                	mv	s8,a1
    80003b8c:	8ab2                	mv	s5,a2
    80003b8e:	8936                	mv	s2,a3
    80003b90:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003b92:	00e687bb          	addw	a5,a3,a4
    80003b96:	0ed7e063          	bltu	a5,a3,80003c76 <writei+0x112>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80003b9a:	00043737          	lui	a4,0x43
    80003b9e:	0cf76e63          	bltu	a4,a5,80003c7a <writei+0x116>
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003ba2:	0a0b0763          	beqz	s6,80003c50 <writei+0xec>
    80003ba6:	4a01                	li	s4,0
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    m = min(n - tot, BSIZE - off%BSIZE);
    80003ba8:	40000d13          	li	s10,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003bac:	5cfd                	li	s9,-1
    80003bae:	a091                	j	80003bf2 <writei+0x8e>
    80003bb0:	02099d93          	slli	s11,s3,0x20
    80003bb4:	020ddd93          	srli	s11,s11,0x20
    80003bb8:	05848513          	addi	a0,s1,88
    80003bbc:	86ee                	mv	a3,s11
    80003bbe:	8656                	mv	a2,s5
    80003bc0:	85e2                	mv	a1,s8
    80003bc2:	953a                	add	a0,a0,a4
    80003bc4:	fffff097          	auipc	ra,0xfffff
    80003bc8:	9b6080e7          	jalr	-1610(ra) # 8000257a <either_copyin>
    80003bcc:	07950263          	beq	a0,s9,80003c30 <writei+0xcc>
      brelse(bp);
      break;
    }
    log_write(bp);
    80003bd0:	8526                	mv	a0,s1
    80003bd2:	00000097          	auipc	ra,0x0
    80003bd6:	77a080e7          	jalr	1914(ra) # 8000434c <log_write>
    brelse(bp);
    80003bda:	8526                	mv	a0,s1
    80003bdc:	fffff097          	auipc	ra,0xfffff
    80003be0:	50c080e7          	jalr	1292(ra) # 800030e8 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003be4:	01498a3b          	addw	s4,s3,s4
    80003be8:	0129893b          	addw	s2,s3,s2
    80003bec:	9aee                	add	s5,s5,s11
    80003bee:	056a7663          	bgeu	s4,s6,80003c3a <writei+0xd6>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    80003bf2:	000ba483          	lw	s1,0(s7)
    80003bf6:	00a9559b          	srliw	a1,s2,0xa
    80003bfa:	855e                	mv	a0,s7
    80003bfc:	fffff097          	auipc	ra,0xfffff
    80003c00:	7b0080e7          	jalr	1968(ra) # 800033ac <bmap>
    80003c04:	0005059b          	sext.w	a1,a0
    80003c08:	8526                	mv	a0,s1
    80003c0a:	fffff097          	auipc	ra,0xfffff
    80003c0e:	3ae080e7          	jalr	942(ra) # 80002fb8 <bread>
    80003c12:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003c14:	3ff97713          	andi	a4,s2,1023
    80003c18:	40ed07bb          	subw	a5,s10,a4
    80003c1c:	414b06bb          	subw	a3,s6,s4
    80003c20:	89be                	mv	s3,a5
    80003c22:	2781                	sext.w	a5,a5
    80003c24:	0006861b          	sext.w	a2,a3
    80003c28:	f8f674e3          	bgeu	a2,a5,80003bb0 <writei+0x4c>
    80003c2c:	89b6                	mv	s3,a3
    80003c2e:	b749                	j	80003bb0 <writei+0x4c>
      brelse(bp);
    80003c30:	8526                	mv	a0,s1
    80003c32:	fffff097          	auipc	ra,0xfffff
    80003c36:	4b6080e7          	jalr	1206(ra) # 800030e8 <brelse>
  }

  if(n > 0){
    if(off > ip->size)
    80003c3a:	04cba783          	lw	a5,76(s7)
    80003c3e:	0127f463          	bgeu	a5,s2,80003c46 <writei+0xe2>
      ip->size = off;
    80003c42:	052ba623          	sw	s2,76(s7)
    // write the i-node back to disk even if the size didn't change
    // because the loop above might have called bmap() and added a new
    // block to ip->addrs[].
    iupdate(ip);
    80003c46:	855e                	mv	a0,s7
    80003c48:	00000097          	auipc	ra,0x0
    80003c4c:	aa8080e7          	jalr	-1368(ra) # 800036f0 <iupdate>
  }

  return n;
    80003c50:	000b051b          	sext.w	a0,s6
}
    80003c54:	70a6                	ld	ra,104(sp)
    80003c56:	7406                	ld	s0,96(sp)
    80003c58:	64e6                	ld	s1,88(sp)
    80003c5a:	6946                	ld	s2,80(sp)
    80003c5c:	69a6                	ld	s3,72(sp)
    80003c5e:	6a06                	ld	s4,64(sp)
    80003c60:	7ae2                	ld	s5,56(sp)
    80003c62:	7b42                	ld	s6,48(sp)
    80003c64:	7ba2                	ld	s7,40(sp)
    80003c66:	7c02                	ld	s8,32(sp)
    80003c68:	6ce2                	ld	s9,24(sp)
    80003c6a:	6d42                	ld	s10,16(sp)
    80003c6c:	6da2                	ld	s11,8(sp)
    80003c6e:	6165                	addi	sp,sp,112
    80003c70:	8082                	ret
    return -1;
    80003c72:	557d                	li	a0,-1
}
    80003c74:	8082                	ret
    return -1;
    80003c76:	557d                	li	a0,-1
    80003c78:	bff1                	j	80003c54 <writei+0xf0>
    return -1;
    80003c7a:	557d                	li	a0,-1
    80003c7c:	bfe1                	j	80003c54 <writei+0xf0>

0000000080003c7e <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003c7e:	1141                	addi	sp,sp,-16
    80003c80:	e406                	sd	ra,8(sp)
    80003c82:	e022                	sd	s0,0(sp)
    80003c84:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003c86:	4639                	li	a2,14
    80003c88:	ffffd097          	auipc	ra,0xffffd
    80003c8c:	1de080e7          	jalr	478(ra) # 80000e66 <strncmp>
}
    80003c90:	60a2                	ld	ra,8(sp)
    80003c92:	6402                	ld	s0,0(sp)
    80003c94:	0141                	addi	sp,sp,16
    80003c96:	8082                	ret

0000000080003c98 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003c98:	7139                	addi	sp,sp,-64
    80003c9a:	fc06                	sd	ra,56(sp)
    80003c9c:	f822                	sd	s0,48(sp)
    80003c9e:	f426                	sd	s1,40(sp)
    80003ca0:	f04a                	sd	s2,32(sp)
    80003ca2:	ec4e                	sd	s3,24(sp)
    80003ca4:	e852                	sd	s4,16(sp)
    80003ca6:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80003ca8:	04451703          	lh	a4,68(a0)
    80003cac:	4785                	li	a5,1
    80003cae:	00f71a63          	bne	a4,a5,80003cc2 <dirlookup+0x2a>
    80003cb2:	892a                	mv	s2,a0
    80003cb4:	89ae                	mv	s3,a1
    80003cb6:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    80003cb8:	457c                	lw	a5,76(a0)
    80003cba:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003cbc:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003cbe:	e79d                	bnez	a5,80003cec <dirlookup+0x54>
    80003cc0:	a8a5                	j	80003d38 <dirlookup+0xa0>
    panic("dirlookup not DIR");
    80003cc2:	00005517          	auipc	a0,0x5
    80003cc6:	92e50513          	addi	a0,a0,-1746 # 800085f0 <syscalls+0x1b0>
    80003cca:	ffffd097          	auipc	ra,0xffffd
    80003cce:	87e080e7          	jalr	-1922(ra) # 80000548 <panic>
      panic("dirlookup read");
    80003cd2:	00005517          	auipc	a0,0x5
    80003cd6:	93650513          	addi	a0,a0,-1738 # 80008608 <syscalls+0x1c8>
    80003cda:	ffffd097          	auipc	ra,0xffffd
    80003cde:	86e080e7          	jalr	-1938(ra) # 80000548 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003ce2:	24c1                	addiw	s1,s1,16
    80003ce4:	04c92783          	lw	a5,76(s2)
    80003ce8:	04f4f763          	bgeu	s1,a5,80003d36 <dirlookup+0x9e>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003cec:	4741                	li	a4,16
    80003cee:	86a6                	mv	a3,s1
    80003cf0:	fc040613          	addi	a2,s0,-64
    80003cf4:	4581                	li	a1,0
    80003cf6:	854a                	mv	a0,s2
    80003cf8:	00000097          	auipc	ra,0x0
    80003cfc:	d76080e7          	jalr	-650(ra) # 80003a6e <readi>
    80003d00:	47c1                	li	a5,16
    80003d02:	fcf518e3          	bne	a0,a5,80003cd2 <dirlookup+0x3a>
    if(de.inum == 0)
    80003d06:	fc045783          	lhu	a5,-64(s0)
    80003d0a:	dfe1                	beqz	a5,80003ce2 <dirlookup+0x4a>
    if(namecmp(name, de.name) == 0){
    80003d0c:	fc240593          	addi	a1,s0,-62
    80003d10:	854e                	mv	a0,s3
    80003d12:	00000097          	auipc	ra,0x0
    80003d16:	f6c080e7          	jalr	-148(ra) # 80003c7e <namecmp>
    80003d1a:	f561                	bnez	a0,80003ce2 <dirlookup+0x4a>
      if(poff)
    80003d1c:	000a0463          	beqz	s4,80003d24 <dirlookup+0x8c>
        *poff = off;
    80003d20:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    80003d24:	fc045583          	lhu	a1,-64(s0)
    80003d28:	00092503          	lw	a0,0(s2)
    80003d2c:	fffff097          	auipc	ra,0xfffff
    80003d30:	75a080e7          	jalr	1882(ra) # 80003486 <iget>
    80003d34:	a011                	j	80003d38 <dirlookup+0xa0>
  return 0;
    80003d36:	4501                	li	a0,0
}
    80003d38:	70e2                	ld	ra,56(sp)
    80003d3a:	7442                	ld	s0,48(sp)
    80003d3c:	74a2                	ld	s1,40(sp)
    80003d3e:	7902                	ld	s2,32(sp)
    80003d40:	69e2                	ld	s3,24(sp)
    80003d42:	6a42                	ld	s4,16(sp)
    80003d44:	6121                	addi	sp,sp,64
    80003d46:	8082                	ret

0000000080003d48 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80003d48:	711d                	addi	sp,sp,-96
    80003d4a:	ec86                	sd	ra,88(sp)
    80003d4c:	e8a2                	sd	s0,80(sp)
    80003d4e:	e4a6                	sd	s1,72(sp)
    80003d50:	e0ca                	sd	s2,64(sp)
    80003d52:	fc4e                	sd	s3,56(sp)
    80003d54:	f852                	sd	s4,48(sp)
    80003d56:	f456                	sd	s5,40(sp)
    80003d58:	f05a                	sd	s6,32(sp)
    80003d5a:	ec5e                	sd	s7,24(sp)
    80003d5c:	e862                	sd	s8,16(sp)
    80003d5e:	e466                	sd	s9,8(sp)
    80003d60:	1080                	addi	s0,sp,96
    80003d62:	84aa                	mv	s1,a0
    80003d64:	8b2e                	mv	s6,a1
    80003d66:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003d68:	00054703          	lbu	a4,0(a0)
    80003d6c:	02f00793          	li	a5,47
    80003d70:	02f70363          	beq	a4,a5,80003d96 <namex+0x4e>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003d74:	ffffe097          	auipc	ra,0xffffe
    80003d78:	ce8080e7          	jalr	-792(ra) # 80001a5c <myproc>
    80003d7c:	15053503          	ld	a0,336(a0)
    80003d80:	00000097          	auipc	ra,0x0
    80003d84:	9fc080e7          	jalr	-1540(ra) # 8000377c <idup>
    80003d88:	89aa                	mv	s3,a0
  while(*path == '/')
    80003d8a:	02f00913          	li	s2,47
  len = path - s;
    80003d8e:	4b81                	li	s7,0
  if(len >= DIRSIZ)
    80003d90:	4cb5                	li	s9,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003d92:	4c05                	li	s8,1
    80003d94:	a865                	j	80003e4c <namex+0x104>
    ip = iget(ROOTDEV, ROOTINO);
    80003d96:	4585                	li	a1,1
    80003d98:	4505                	li	a0,1
    80003d9a:	fffff097          	auipc	ra,0xfffff
    80003d9e:	6ec080e7          	jalr	1772(ra) # 80003486 <iget>
    80003da2:	89aa                	mv	s3,a0
    80003da4:	b7dd                	j	80003d8a <namex+0x42>
      iunlockput(ip);
    80003da6:	854e                	mv	a0,s3
    80003da8:	00000097          	auipc	ra,0x0
    80003dac:	c74080e7          	jalr	-908(ra) # 80003a1c <iunlockput>
      return 0;
    80003db0:	4981                	li	s3,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003db2:	854e                	mv	a0,s3
    80003db4:	60e6                	ld	ra,88(sp)
    80003db6:	6446                	ld	s0,80(sp)
    80003db8:	64a6                	ld	s1,72(sp)
    80003dba:	6906                	ld	s2,64(sp)
    80003dbc:	79e2                	ld	s3,56(sp)
    80003dbe:	7a42                	ld	s4,48(sp)
    80003dc0:	7aa2                	ld	s5,40(sp)
    80003dc2:	7b02                	ld	s6,32(sp)
    80003dc4:	6be2                	ld	s7,24(sp)
    80003dc6:	6c42                	ld	s8,16(sp)
    80003dc8:	6ca2                	ld	s9,8(sp)
    80003dca:	6125                	addi	sp,sp,96
    80003dcc:	8082                	ret
      iunlock(ip);
    80003dce:	854e                	mv	a0,s3
    80003dd0:	00000097          	auipc	ra,0x0
    80003dd4:	aac080e7          	jalr	-1364(ra) # 8000387c <iunlock>
      return ip;
    80003dd8:	bfe9                	j	80003db2 <namex+0x6a>
      iunlockput(ip);
    80003dda:	854e                	mv	a0,s3
    80003ddc:	00000097          	auipc	ra,0x0
    80003de0:	c40080e7          	jalr	-960(ra) # 80003a1c <iunlockput>
      return 0;
    80003de4:	89d2                	mv	s3,s4
    80003de6:	b7f1                	j	80003db2 <namex+0x6a>
  len = path - s;
    80003de8:	40b48633          	sub	a2,s1,a1
    80003dec:	00060a1b          	sext.w	s4,a2
  if(len >= DIRSIZ)
    80003df0:	094cd463          	bge	s9,s4,80003e78 <namex+0x130>
    memmove(name, s, DIRSIZ);
    80003df4:	4639                	li	a2,14
    80003df6:	8556                	mv	a0,s5
    80003df8:	ffffd097          	auipc	ra,0xffffd
    80003dfc:	ff2080e7          	jalr	-14(ra) # 80000dea <memmove>
  while(*path == '/')
    80003e00:	0004c783          	lbu	a5,0(s1)
    80003e04:	01279763          	bne	a5,s2,80003e12 <namex+0xca>
    path++;
    80003e08:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003e0a:	0004c783          	lbu	a5,0(s1)
    80003e0e:	ff278de3          	beq	a5,s2,80003e08 <namex+0xc0>
    ilock(ip);
    80003e12:	854e                	mv	a0,s3
    80003e14:	00000097          	auipc	ra,0x0
    80003e18:	9a6080e7          	jalr	-1626(ra) # 800037ba <ilock>
    if(ip->type != T_DIR){
    80003e1c:	04499783          	lh	a5,68(s3)
    80003e20:	f98793e3          	bne	a5,s8,80003da6 <namex+0x5e>
    if(nameiparent && *path == '\0'){
    80003e24:	000b0563          	beqz	s6,80003e2e <namex+0xe6>
    80003e28:	0004c783          	lbu	a5,0(s1)
    80003e2c:	d3cd                	beqz	a5,80003dce <namex+0x86>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003e2e:	865e                	mv	a2,s7
    80003e30:	85d6                	mv	a1,s5
    80003e32:	854e                	mv	a0,s3
    80003e34:	00000097          	auipc	ra,0x0
    80003e38:	e64080e7          	jalr	-412(ra) # 80003c98 <dirlookup>
    80003e3c:	8a2a                	mv	s4,a0
    80003e3e:	dd51                	beqz	a0,80003dda <namex+0x92>
    iunlockput(ip);
    80003e40:	854e                	mv	a0,s3
    80003e42:	00000097          	auipc	ra,0x0
    80003e46:	bda080e7          	jalr	-1062(ra) # 80003a1c <iunlockput>
    ip = next;
    80003e4a:	89d2                	mv	s3,s4
  while(*path == '/')
    80003e4c:	0004c783          	lbu	a5,0(s1)
    80003e50:	05279763          	bne	a5,s2,80003e9e <namex+0x156>
    path++;
    80003e54:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003e56:	0004c783          	lbu	a5,0(s1)
    80003e5a:	ff278de3          	beq	a5,s2,80003e54 <namex+0x10c>
  if(*path == 0)
    80003e5e:	c79d                	beqz	a5,80003e8c <namex+0x144>
    path++;
    80003e60:	85a6                	mv	a1,s1
  len = path - s;
    80003e62:	8a5e                	mv	s4,s7
    80003e64:	865e                	mv	a2,s7
  while(*path != '/' && *path != 0)
    80003e66:	01278963          	beq	a5,s2,80003e78 <namex+0x130>
    80003e6a:	dfbd                	beqz	a5,80003de8 <namex+0xa0>
    path++;
    80003e6c:	0485                	addi	s1,s1,1
  while(*path != '/' && *path != 0)
    80003e6e:	0004c783          	lbu	a5,0(s1)
    80003e72:	ff279ce3          	bne	a5,s2,80003e6a <namex+0x122>
    80003e76:	bf8d                	j	80003de8 <namex+0xa0>
    memmove(name, s, len);
    80003e78:	2601                	sext.w	a2,a2
    80003e7a:	8556                	mv	a0,s5
    80003e7c:	ffffd097          	auipc	ra,0xffffd
    80003e80:	f6e080e7          	jalr	-146(ra) # 80000dea <memmove>
    name[len] = 0;
    80003e84:	9a56                	add	s4,s4,s5
    80003e86:	000a0023          	sb	zero,0(s4)
    80003e8a:	bf9d                	j	80003e00 <namex+0xb8>
  if(nameiparent){
    80003e8c:	f20b03e3          	beqz	s6,80003db2 <namex+0x6a>
    iput(ip);
    80003e90:	854e                	mv	a0,s3
    80003e92:	00000097          	auipc	ra,0x0
    80003e96:	ae2080e7          	jalr	-1310(ra) # 80003974 <iput>
    return 0;
    80003e9a:	4981                	li	s3,0
    80003e9c:	bf19                	j	80003db2 <namex+0x6a>
  if(*path == 0)
    80003e9e:	d7fd                	beqz	a5,80003e8c <namex+0x144>
  while(*path != '/' && *path != 0)
    80003ea0:	0004c783          	lbu	a5,0(s1)
    80003ea4:	85a6                	mv	a1,s1
    80003ea6:	b7d1                	j	80003e6a <namex+0x122>

0000000080003ea8 <dirlink>:
{
    80003ea8:	7139                	addi	sp,sp,-64
    80003eaa:	fc06                	sd	ra,56(sp)
    80003eac:	f822                	sd	s0,48(sp)
    80003eae:	f426                	sd	s1,40(sp)
    80003eb0:	f04a                	sd	s2,32(sp)
    80003eb2:	ec4e                	sd	s3,24(sp)
    80003eb4:	e852                	sd	s4,16(sp)
    80003eb6:	0080                	addi	s0,sp,64
    80003eb8:	892a                	mv	s2,a0
    80003eba:	8a2e                	mv	s4,a1
    80003ebc:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80003ebe:	4601                	li	a2,0
    80003ec0:	00000097          	auipc	ra,0x0
    80003ec4:	dd8080e7          	jalr	-552(ra) # 80003c98 <dirlookup>
    80003ec8:	e93d                	bnez	a0,80003f3e <dirlink+0x96>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003eca:	04c92483          	lw	s1,76(s2)
    80003ece:	c49d                	beqz	s1,80003efc <dirlink+0x54>
    80003ed0:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003ed2:	4741                	li	a4,16
    80003ed4:	86a6                	mv	a3,s1
    80003ed6:	fc040613          	addi	a2,s0,-64
    80003eda:	4581                	li	a1,0
    80003edc:	854a                	mv	a0,s2
    80003ede:	00000097          	auipc	ra,0x0
    80003ee2:	b90080e7          	jalr	-1136(ra) # 80003a6e <readi>
    80003ee6:	47c1                	li	a5,16
    80003ee8:	06f51163          	bne	a0,a5,80003f4a <dirlink+0xa2>
    if(de.inum == 0)
    80003eec:	fc045783          	lhu	a5,-64(s0)
    80003ef0:	c791                	beqz	a5,80003efc <dirlink+0x54>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003ef2:	24c1                	addiw	s1,s1,16
    80003ef4:	04c92783          	lw	a5,76(s2)
    80003ef8:	fcf4ede3          	bltu	s1,a5,80003ed2 <dirlink+0x2a>
  strncpy(de.name, name, DIRSIZ);
    80003efc:	4639                	li	a2,14
    80003efe:	85d2                	mv	a1,s4
    80003f00:	fc240513          	addi	a0,s0,-62
    80003f04:	ffffd097          	auipc	ra,0xffffd
    80003f08:	f9e080e7          	jalr	-98(ra) # 80000ea2 <strncpy>
  de.inum = inum;
    80003f0c:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003f10:	4741                	li	a4,16
    80003f12:	86a6                	mv	a3,s1
    80003f14:	fc040613          	addi	a2,s0,-64
    80003f18:	4581                	li	a1,0
    80003f1a:	854a                	mv	a0,s2
    80003f1c:	00000097          	auipc	ra,0x0
    80003f20:	c48080e7          	jalr	-952(ra) # 80003b64 <writei>
    80003f24:	872a                	mv	a4,a0
    80003f26:	47c1                	li	a5,16
  return 0;
    80003f28:	4501                	li	a0,0
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003f2a:	02f71863          	bne	a4,a5,80003f5a <dirlink+0xb2>
}
    80003f2e:	70e2                	ld	ra,56(sp)
    80003f30:	7442                	ld	s0,48(sp)
    80003f32:	74a2                	ld	s1,40(sp)
    80003f34:	7902                	ld	s2,32(sp)
    80003f36:	69e2                	ld	s3,24(sp)
    80003f38:	6a42                	ld	s4,16(sp)
    80003f3a:	6121                	addi	sp,sp,64
    80003f3c:	8082                	ret
    iput(ip);
    80003f3e:	00000097          	auipc	ra,0x0
    80003f42:	a36080e7          	jalr	-1482(ra) # 80003974 <iput>
    return -1;
    80003f46:	557d                	li	a0,-1
    80003f48:	b7dd                	j	80003f2e <dirlink+0x86>
      panic("dirlink read");
    80003f4a:	00004517          	auipc	a0,0x4
    80003f4e:	6ce50513          	addi	a0,a0,1742 # 80008618 <syscalls+0x1d8>
    80003f52:	ffffc097          	auipc	ra,0xffffc
    80003f56:	5f6080e7          	jalr	1526(ra) # 80000548 <panic>
    panic("dirlink");
    80003f5a:	00004517          	auipc	a0,0x4
    80003f5e:	7de50513          	addi	a0,a0,2014 # 80008738 <syscalls+0x2f8>
    80003f62:	ffffc097          	auipc	ra,0xffffc
    80003f66:	5e6080e7          	jalr	1510(ra) # 80000548 <panic>

0000000080003f6a <namei>:

struct inode*
namei(char *path)
{
    80003f6a:	1101                	addi	sp,sp,-32
    80003f6c:	ec06                	sd	ra,24(sp)
    80003f6e:	e822                	sd	s0,16(sp)
    80003f70:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003f72:	fe040613          	addi	a2,s0,-32
    80003f76:	4581                	li	a1,0
    80003f78:	00000097          	auipc	ra,0x0
    80003f7c:	dd0080e7          	jalr	-560(ra) # 80003d48 <namex>
}
    80003f80:	60e2                	ld	ra,24(sp)
    80003f82:	6442                	ld	s0,16(sp)
    80003f84:	6105                	addi	sp,sp,32
    80003f86:	8082                	ret

0000000080003f88 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003f88:	1141                	addi	sp,sp,-16
    80003f8a:	e406                	sd	ra,8(sp)
    80003f8c:	e022                	sd	s0,0(sp)
    80003f8e:	0800                	addi	s0,sp,16
    80003f90:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003f92:	4585                	li	a1,1
    80003f94:	00000097          	auipc	ra,0x0
    80003f98:	db4080e7          	jalr	-588(ra) # 80003d48 <namex>
}
    80003f9c:	60a2                	ld	ra,8(sp)
    80003f9e:	6402                	ld	s0,0(sp)
    80003fa0:	0141                	addi	sp,sp,16
    80003fa2:	8082                	ret

0000000080003fa4 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003fa4:	1101                	addi	sp,sp,-32
    80003fa6:	ec06                	sd	ra,24(sp)
    80003fa8:	e822                	sd	s0,16(sp)
    80003faa:	e426                	sd	s1,8(sp)
    80003fac:	e04a                	sd	s2,0(sp)
    80003fae:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003fb0:	0001e917          	auipc	s2,0x1e
    80003fb4:	15890913          	addi	s2,s2,344 # 80022108 <log>
    80003fb8:	01892583          	lw	a1,24(s2)
    80003fbc:	02892503          	lw	a0,40(s2)
    80003fc0:	fffff097          	auipc	ra,0xfffff
    80003fc4:	ff8080e7          	jalr	-8(ra) # 80002fb8 <bread>
    80003fc8:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003fca:	02c92683          	lw	a3,44(s2)
    80003fce:	cd34                	sw	a3,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003fd0:	02d05763          	blez	a3,80003ffe <write_head+0x5a>
    80003fd4:	0001e797          	auipc	a5,0x1e
    80003fd8:	16478793          	addi	a5,a5,356 # 80022138 <log+0x30>
    80003fdc:	05c50713          	addi	a4,a0,92
    80003fe0:	36fd                	addiw	a3,a3,-1
    80003fe2:	1682                	slli	a3,a3,0x20
    80003fe4:	9281                	srli	a3,a3,0x20
    80003fe6:	068a                	slli	a3,a3,0x2
    80003fe8:	0001e617          	auipc	a2,0x1e
    80003fec:	15460613          	addi	a2,a2,340 # 8002213c <log+0x34>
    80003ff0:	96b2                	add	a3,a3,a2
    hb->block[i] = log.lh.block[i];
    80003ff2:	4390                	lw	a2,0(a5)
    80003ff4:	c310                	sw	a2,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003ff6:	0791                	addi	a5,a5,4
    80003ff8:	0711                	addi	a4,a4,4
    80003ffa:	fed79ce3          	bne	a5,a3,80003ff2 <write_head+0x4e>
  }
  bwrite(buf);
    80003ffe:	8526                	mv	a0,s1
    80004000:	fffff097          	auipc	ra,0xfffff
    80004004:	0aa080e7          	jalr	170(ra) # 800030aa <bwrite>
  brelse(buf);
    80004008:	8526                	mv	a0,s1
    8000400a:	fffff097          	auipc	ra,0xfffff
    8000400e:	0de080e7          	jalr	222(ra) # 800030e8 <brelse>
}
    80004012:	60e2                	ld	ra,24(sp)
    80004014:	6442                	ld	s0,16(sp)
    80004016:	64a2                	ld	s1,8(sp)
    80004018:	6902                	ld	s2,0(sp)
    8000401a:	6105                	addi	sp,sp,32
    8000401c:	8082                	ret

000000008000401e <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    8000401e:	0001e797          	auipc	a5,0x1e
    80004022:	1167a783          	lw	a5,278(a5) # 80022134 <log+0x2c>
    80004026:	0af05663          	blez	a5,800040d2 <install_trans+0xb4>
{
    8000402a:	7139                	addi	sp,sp,-64
    8000402c:	fc06                	sd	ra,56(sp)
    8000402e:	f822                	sd	s0,48(sp)
    80004030:	f426                	sd	s1,40(sp)
    80004032:	f04a                	sd	s2,32(sp)
    80004034:	ec4e                	sd	s3,24(sp)
    80004036:	e852                	sd	s4,16(sp)
    80004038:	e456                	sd	s5,8(sp)
    8000403a:	0080                	addi	s0,sp,64
    8000403c:	0001ea97          	auipc	s5,0x1e
    80004040:	0fca8a93          	addi	s5,s5,252 # 80022138 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004044:	4a01                	li	s4,0
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80004046:	0001e997          	auipc	s3,0x1e
    8000404a:	0c298993          	addi	s3,s3,194 # 80022108 <log>
    8000404e:	0189a583          	lw	a1,24(s3)
    80004052:	014585bb          	addw	a1,a1,s4
    80004056:	2585                	addiw	a1,a1,1
    80004058:	0289a503          	lw	a0,40(s3)
    8000405c:	fffff097          	auipc	ra,0xfffff
    80004060:	f5c080e7          	jalr	-164(ra) # 80002fb8 <bread>
    80004064:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80004066:	000aa583          	lw	a1,0(s5)
    8000406a:	0289a503          	lw	a0,40(s3)
    8000406e:	fffff097          	auipc	ra,0xfffff
    80004072:	f4a080e7          	jalr	-182(ra) # 80002fb8 <bread>
    80004076:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80004078:	40000613          	li	a2,1024
    8000407c:	05890593          	addi	a1,s2,88
    80004080:	05850513          	addi	a0,a0,88
    80004084:	ffffd097          	auipc	ra,0xffffd
    80004088:	d66080e7          	jalr	-666(ra) # 80000dea <memmove>
    bwrite(dbuf);  // write dst to disk
    8000408c:	8526                	mv	a0,s1
    8000408e:	fffff097          	auipc	ra,0xfffff
    80004092:	01c080e7          	jalr	28(ra) # 800030aa <bwrite>
    bunpin(dbuf);
    80004096:	8526                	mv	a0,s1
    80004098:	fffff097          	auipc	ra,0xfffff
    8000409c:	12a080e7          	jalr	298(ra) # 800031c2 <bunpin>
    brelse(lbuf);
    800040a0:	854a                	mv	a0,s2
    800040a2:	fffff097          	auipc	ra,0xfffff
    800040a6:	046080e7          	jalr	70(ra) # 800030e8 <brelse>
    brelse(dbuf);
    800040aa:	8526                	mv	a0,s1
    800040ac:	fffff097          	auipc	ra,0xfffff
    800040b0:	03c080e7          	jalr	60(ra) # 800030e8 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800040b4:	2a05                	addiw	s4,s4,1
    800040b6:	0a91                	addi	s5,s5,4
    800040b8:	02c9a783          	lw	a5,44(s3)
    800040bc:	f8fa49e3          	blt	s4,a5,8000404e <install_trans+0x30>
}
    800040c0:	70e2                	ld	ra,56(sp)
    800040c2:	7442                	ld	s0,48(sp)
    800040c4:	74a2                	ld	s1,40(sp)
    800040c6:	7902                	ld	s2,32(sp)
    800040c8:	69e2                	ld	s3,24(sp)
    800040ca:	6a42                	ld	s4,16(sp)
    800040cc:	6aa2                	ld	s5,8(sp)
    800040ce:	6121                	addi	sp,sp,64
    800040d0:	8082                	ret
    800040d2:	8082                	ret

00000000800040d4 <initlog>:
{
    800040d4:	7179                	addi	sp,sp,-48
    800040d6:	f406                	sd	ra,40(sp)
    800040d8:	f022                	sd	s0,32(sp)
    800040da:	ec26                	sd	s1,24(sp)
    800040dc:	e84a                	sd	s2,16(sp)
    800040de:	e44e                	sd	s3,8(sp)
    800040e0:	1800                	addi	s0,sp,48
    800040e2:	892a                	mv	s2,a0
    800040e4:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    800040e6:	0001e497          	auipc	s1,0x1e
    800040ea:	02248493          	addi	s1,s1,34 # 80022108 <log>
    800040ee:	00004597          	auipc	a1,0x4
    800040f2:	53a58593          	addi	a1,a1,1338 # 80008628 <syscalls+0x1e8>
    800040f6:	8526                	mv	a0,s1
    800040f8:	ffffd097          	auipc	ra,0xffffd
    800040fc:	b06080e7          	jalr	-1274(ra) # 80000bfe <initlock>
  log.start = sb->logstart;
    80004100:	0149a583          	lw	a1,20(s3)
    80004104:	cc8c                	sw	a1,24(s1)
  log.size = sb->nlog;
    80004106:	0109a783          	lw	a5,16(s3)
    8000410a:	ccdc                	sw	a5,28(s1)
  log.dev = dev;
    8000410c:	0324a423          	sw	s2,40(s1)
  struct buf *buf = bread(log.dev, log.start);
    80004110:	854a                	mv	a0,s2
    80004112:	fffff097          	auipc	ra,0xfffff
    80004116:	ea6080e7          	jalr	-346(ra) # 80002fb8 <bread>
  log.lh.n = lh->n;
    8000411a:	4d3c                	lw	a5,88(a0)
    8000411c:	d4dc                	sw	a5,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    8000411e:	02f05563          	blez	a5,80004148 <initlog+0x74>
    80004122:	05c50713          	addi	a4,a0,92
    80004126:	0001e697          	auipc	a3,0x1e
    8000412a:	01268693          	addi	a3,a3,18 # 80022138 <log+0x30>
    8000412e:	37fd                	addiw	a5,a5,-1
    80004130:	1782                	slli	a5,a5,0x20
    80004132:	9381                	srli	a5,a5,0x20
    80004134:	078a                	slli	a5,a5,0x2
    80004136:	06050613          	addi	a2,a0,96
    8000413a:	97b2                	add	a5,a5,a2
    log.lh.block[i] = lh->block[i];
    8000413c:	4310                	lw	a2,0(a4)
    8000413e:	c290                	sw	a2,0(a3)
  for (i = 0; i < log.lh.n; i++) {
    80004140:	0711                	addi	a4,a4,4
    80004142:	0691                	addi	a3,a3,4
    80004144:	fef71ce3          	bne	a4,a5,8000413c <initlog+0x68>
  brelse(buf);
    80004148:	fffff097          	auipc	ra,0xfffff
    8000414c:	fa0080e7          	jalr	-96(ra) # 800030e8 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(); // if committed, copy from log to disk
    80004150:	00000097          	auipc	ra,0x0
    80004154:	ece080e7          	jalr	-306(ra) # 8000401e <install_trans>
  log.lh.n = 0;
    80004158:	0001e797          	auipc	a5,0x1e
    8000415c:	fc07ae23          	sw	zero,-36(a5) # 80022134 <log+0x2c>
  write_head(); // clear the log
    80004160:	00000097          	auipc	ra,0x0
    80004164:	e44080e7          	jalr	-444(ra) # 80003fa4 <write_head>
}
    80004168:	70a2                	ld	ra,40(sp)
    8000416a:	7402                	ld	s0,32(sp)
    8000416c:	64e2                	ld	s1,24(sp)
    8000416e:	6942                	ld	s2,16(sp)
    80004170:	69a2                	ld	s3,8(sp)
    80004172:	6145                	addi	sp,sp,48
    80004174:	8082                	ret

0000000080004176 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80004176:	1101                	addi	sp,sp,-32
    80004178:	ec06                	sd	ra,24(sp)
    8000417a:	e822                	sd	s0,16(sp)
    8000417c:	e426                	sd	s1,8(sp)
    8000417e:	e04a                	sd	s2,0(sp)
    80004180:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004182:	0001e517          	auipc	a0,0x1e
    80004186:	f8650513          	addi	a0,a0,-122 # 80022108 <log>
    8000418a:	ffffd097          	auipc	ra,0xffffd
    8000418e:	b04080e7          	jalr	-1276(ra) # 80000c8e <acquire>
  while(1){
    if(log.committing){
    80004192:	0001e497          	auipc	s1,0x1e
    80004196:	f7648493          	addi	s1,s1,-138 # 80022108 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    8000419a:	4979                	li	s2,30
    8000419c:	a039                	j	800041aa <begin_op+0x34>
      sleep(&log, &log.lock);
    8000419e:	85a6                	mv	a1,s1
    800041a0:	8526                	mv	a0,s1
    800041a2:	ffffe097          	auipc	ra,0xffffe
    800041a6:	120080e7          	jalr	288(ra) # 800022c2 <sleep>
    if(log.committing){
    800041aa:	50dc                	lw	a5,36(s1)
    800041ac:	fbed                	bnez	a5,8000419e <begin_op+0x28>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    800041ae:	509c                	lw	a5,32(s1)
    800041b0:	0017871b          	addiw	a4,a5,1
    800041b4:	0007069b          	sext.w	a3,a4
    800041b8:	0027179b          	slliw	a5,a4,0x2
    800041bc:	9fb9                	addw	a5,a5,a4
    800041be:	0017979b          	slliw	a5,a5,0x1
    800041c2:	54d8                	lw	a4,44(s1)
    800041c4:	9fb9                	addw	a5,a5,a4
    800041c6:	00f95963          	bge	s2,a5,800041d8 <begin_op+0x62>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    800041ca:	85a6                	mv	a1,s1
    800041cc:	8526                	mv	a0,s1
    800041ce:	ffffe097          	auipc	ra,0xffffe
    800041d2:	0f4080e7          	jalr	244(ra) # 800022c2 <sleep>
    800041d6:	bfd1                	j	800041aa <begin_op+0x34>
    } else {
      log.outstanding += 1;
    800041d8:	0001e517          	auipc	a0,0x1e
    800041dc:	f3050513          	addi	a0,a0,-208 # 80022108 <log>
    800041e0:	d114                	sw	a3,32(a0)
      release(&log.lock);
    800041e2:	ffffd097          	auipc	ra,0xffffd
    800041e6:	b60080e7          	jalr	-1184(ra) # 80000d42 <release>
      break;
    }
  }
}
    800041ea:	60e2                	ld	ra,24(sp)
    800041ec:	6442                	ld	s0,16(sp)
    800041ee:	64a2                	ld	s1,8(sp)
    800041f0:	6902                	ld	s2,0(sp)
    800041f2:	6105                	addi	sp,sp,32
    800041f4:	8082                	ret

00000000800041f6 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    800041f6:	7139                	addi	sp,sp,-64
    800041f8:	fc06                	sd	ra,56(sp)
    800041fa:	f822                	sd	s0,48(sp)
    800041fc:	f426                	sd	s1,40(sp)
    800041fe:	f04a                	sd	s2,32(sp)
    80004200:	ec4e                	sd	s3,24(sp)
    80004202:	e852                	sd	s4,16(sp)
    80004204:	e456                	sd	s5,8(sp)
    80004206:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80004208:	0001e497          	auipc	s1,0x1e
    8000420c:	f0048493          	addi	s1,s1,-256 # 80022108 <log>
    80004210:	8526                	mv	a0,s1
    80004212:	ffffd097          	auipc	ra,0xffffd
    80004216:	a7c080e7          	jalr	-1412(ra) # 80000c8e <acquire>
  log.outstanding -= 1;
    8000421a:	509c                	lw	a5,32(s1)
    8000421c:	37fd                	addiw	a5,a5,-1
    8000421e:	0007891b          	sext.w	s2,a5
    80004222:	d09c                	sw	a5,32(s1)
  if(log.committing)
    80004224:	50dc                	lw	a5,36(s1)
    80004226:	efb9                	bnez	a5,80004284 <end_op+0x8e>
    panic("log.committing");
  if(log.outstanding == 0){
    80004228:	06091663          	bnez	s2,80004294 <end_op+0x9e>
    do_commit = 1;
    log.committing = 1;
    8000422c:	0001e497          	auipc	s1,0x1e
    80004230:	edc48493          	addi	s1,s1,-292 # 80022108 <log>
    80004234:	4785                	li	a5,1
    80004236:	d0dc                	sw	a5,36(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80004238:	8526                	mv	a0,s1
    8000423a:	ffffd097          	auipc	ra,0xffffd
    8000423e:	b08080e7          	jalr	-1272(ra) # 80000d42 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80004242:	54dc                	lw	a5,44(s1)
    80004244:	06f04763          	bgtz	a5,800042b2 <end_op+0xbc>
    acquire(&log.lock);
    80004248:	0001e497          	auipc	s1,0x1e
    8000424c:	ec048493          	addi	s1,s1,-320 # 80022108 <log>
    80004250:	8526                	mv	a0,s1
    80004252:	ffffd097          	auipc	ra,0xffffd
    80004256:	a3c080e7          	jalr	-1476(ra) # 80000c8e <acquire>
    log.committing = 0;
    8000425a:	0204a223          	sw	zero,36(s1)
    wakeup(&log);
    8000425e:	8526                	mv	a0,s1
    80004260:	ffffe097          	auipc	ra,0xffffe
    80004264:	1e8080e7          	jalr	488(ra) # 80002448 <wakeup>
    release(&log.lock);
    80004268:	8526                	mv	a0,s1
    8000426a:	ffffd097          	auipc	ra,0xffffd
    8000426e:	ad8080e7          	jalr	-1320(ra) # 80000d42 <release>
}
    80004272:	70e2                	ld	ra,56(sp)
    80004274:	7442                	ld	s0,48(sp)
    80004276:	74a2                	ld	s1,40(sp)
    80004278:	7902                	ld	s2,32(sp)
    8000427a:	69e2                	ld	s3,24(sp)
    8000427c:	6a42                	ld	s4,16(sp)
    8000427e:	6aa2                	ld	s5,8(sp)
    80004280:	6121                	addi	sp,sp,64
    80004282:	8082                	ret
    panic("log.committing");
    80004284:	00004517          	auipc	a0,0x4
    80004288:	3ac50513          	addi	a0,a0,940 # 80008630 <syscalls+0x1f0>
    8000428c:	ffffc097          	auipc	ra,0xffffc
    80004290:	2bc080e7          	jalr	700(ra) # 80000548 <panic>
    wakeup(&log);
    80004294:	0001e497          	auipc	s1,0x1e
    80004298:	e7448493          	addi	s1,s1,-396 # 80022108 <log>
    8000429c:	8526                	mv	a0,s1
    8000429e:	ffffe097          	auipc	ra,0xffffe
    800042a2:	1aa080e7          	jalr	426(ra) # 80002448 <wakeup>
  release(&log.lock);
    800042a6:	8526                	mv	a0,s1
    800042a8:	ffffd097          	auipc	ra,0xffffd
    800042ac:	a9a080e7          	jalr	-1382(ra) # 80000d42 <release>
  if(do_commit){
    800042b0:	b7c9                	j	80004272 <end_op+0x7c>
  for (tail = 0; tail < log.lh.n; tail++) {
    800042b2:	0001ea97          	auipc	s5,0x1e
    800042b6:	e86a8a93          	addi	s5,s5,-378 # 80022138 <log+0x30>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    800042ba:	0001ea17          	auipc	s4,0x1e
    800042be:	e4ea0a13          	addi	s4,s4,-434 # 80022108 <log>
    800042c2:	018a2583          	lw	a1,24(s4)
    800042c6:	012585bb          	addw	a1,a1,s2
    800042ca:	2585                	addiw	a1,a1,1
    800042cc:	028a2503          	lw	a0,40(s4)
    800042d0:	fffff097          	auipc	ra,0xfffff
    800042d4:	ce8080e7          	jalr	-792(ra) # 80002fb8 <bread>
    800042d8:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    800042da:	000aa583          	lw	a1,0(s5)
    800042de:	028a2503          	lw	a0,40(s4)
    800042e2:	fffff097          	auipc	ra,0xfffff
    800042e6:	cd6080e7          	jalr	-810(ra) # 80002fb8 <bread>
    800042ea:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    800042ec:	40000613          	li	a2,1024
    800042f0:	05850593          	addi	a1,a0,88
    800042f4:	05848513          	addi	a0,s1,88
    800042f8:	ffffd097          	auipc	ra,0xffffd
    800042fc:	af2080e7          	jalr	-1294(ra) # 80000dea <memmove>
    bwrite(to);  // write the log
    80004300:	8526                	mv	a0,s1
    80004302:	fffff097          	auipc	ra,0xfffff
    80004306:	da8080e7          	jalr	-600(ra) # 800030aa <bwrite>
    brelse(from);
    8000430a:	854e                	mv	a0,s3
    8000430c:	fffff097          	auipc	ra,0xfffff
    80004310:	ddc080e7          	jalr	-548(ra) # 800030e8 <brelse>
    brelse(to);
    80004314:	8526                	mv	a0,s1
    80004316:	fffff097          	auipc	ra,0xfffff
    8000431a:	dd2080e7          	jalr	-558(ra) # 800030e8 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000431e:	2905                	addiw	s2,s2,1
    80004320:	0a91                	addi	s5,s5,4
    80004322:	02ca2783          	lw	a5,44(s4)
    80004326:	f8f94ee3          	blt	s2,a5,800042c2 <end_op+0xcc>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    8000432a:	00000097          	auipc	ra,0x0
    8000432e:	c7a080e7          	jalr	-902(ra) # 80003fa4 <write_head>
    install_trans(); // Now install writes to home locations
    80004332:	00000097          	auipc	ra,0x0
    80004336:	cec080e7          	jalr	-788(ra) # 8000401e <install_trans>
    log.lh.n = 0;
    8000433a:	0001e797          	auipc	a5,0x1e
    8000433e:	de07ad23          	sw	zero,-518(a5) # 80022134 <log+0x2c>
    write_head();    // Erase the transaction from the log
    80004342:	00000097          	auipc	ra,0x0
    80004346:	c62080e7          	jalr	-926(ra) # 80003fa4 <write_head>
    8000434a:	bdfd                	j	80004248 <end_op+0x52>

000000008000434c <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    8000434c:	1101                	addi	sp,sp,-32
    8000434e:	ec06                	sd	ra,24(sp)
    80004350:	e822                	sd	s0,16(sp)
    80004352:	e426                	sd	s1,8(sp)
    80004354:	e04a                	sd	s2,0(sp)
    80004356:	1000                	addi	s0,sp,32
  int i;

  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
    80004358:	0001e717          	auipc	a4,0x1e
    8000435c:	ddc72703          	lw	a4,-548(a4) # 80022134 <log+0x2c>
    80004360:	47f5                	li	a5,29
    80004362:	08e7c063          	blt	a5,a4,800043e2 <log_write+0x96>
    80004366:	84aa                	mv	s1,a0
    80004368:	0001e797          	auipc	a5,0x1e
    8000436c:	dbc7a783          	lw	a5,-580(a5) # 80022124 <log+0x1c>
    80004370:	37fd                	addiw	a5,a5,-1
    80004372:	06f75863          	bge	a4,a5,800043e2 <log_write+0x96>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80004376:	0001e797          	auipc	a5,0x1e
    8000437a:	db27a783          	lw	a5,-590(a5) # 80022128 <log+0x20>
    8000437e:	06f05a63          	blez	a5,800043f2 <log_write+0xa6>
    panic("log_write outside of trans");

  acquire(&log.lock);
    80004382:	0001e917          	auipc	s2,0x1e
    80004386:	d8690913          	addi	s2,s2,-634 # 80022108 <log>
    8000438a:	854a                	mv	a0,s2
    8000438c:	ffffd097          	auipc	ra,0xffffd
    80004390:	902080e7          	jalr	-1790(ra) # 80000c8e <acquire>
  for (i = 0; i < log.lh.n; i++) {
    80004394:	02c92603          	lw	a2,44(s2)
    80004398:	06c05563          	blez	a2,80004402 <log_write+0xb6>
    if (log.lh.block[i] == b->blockno)   // log absorbtion
    8000439c:	44cc                	lw	a1,12(s1)
    8000439e:	0001e717          	auipc	a4,0x1e
    800043a2:	d9a70713          	addi	a4,a4,-614 # 80022138 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    800043a6:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorbtion
    800043a8:	4314                	lw	a3,0(a4)
    800043aa:	04b68d63          	beq	a3,a1,80004404 <log_write+0xb8>
  for (i = 0; i < log.lh.n; i++) {
    800043ae:	2785                	addiw	a5,a5,1
    800043b0:	0711                	addi	a4,a4,4
    800043b2:	fec79be3          	bne	a5,a2,800043a8 <log_write+0x5c>
      break;
  }
  log.lh.block[i] = b->blockno;
    800043b6:	0621                	addi	a2,a2,8
    800043b8:	060a                	slli	a2,a2,0x2
    800043ba:	0001e797          	auipc	a5,0x1e
    800043be:	d4e78793          	addi	a5,a5,-690 # 80022108 <log>
    800043c2:	963e                	add	a2,a2,a5
    800043c4:	44dc                	lw	a5,12(s1)
    800043c6:	ca1c                	sw	a5,16(a2)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    800043c8:	8526                	mv	a0,s1
    800043ca:	fffff097          	auipc	ra,0xfffff
    800043ce:	dbc080e7          	jalr	-580(ra) # 80003186 <bpin>
    log.lh.n++;
    800043d2:	0001e717          	auipc	a4,0x1e
    800043d6:	d3670713          	addi	a4,a4,-714 # 80022108 <log>
    800043da:	575c                	lw	a5,44(a4)
    800043dc:	2785                	addiw	a5,a5,1
    800043de:	d75c                	sw	a5,44(a4)
    800043e0:	a83d                	j	8000441e <log_write+0xd2>
    panic("too big a transaction");
    800043e2:	00004517          	auipc	a0,0x4
    800043e6:	25e50513          	addi	a0,a0,606 # 80008640 <syscalls+0x200>
    800043ea:	ffffc097          	auipc	ra,0xffffc
    800043ee:	15e080e7          	jalr	350(ra) # 80000548 <panic>
    panic("log_write outside of trans");
    800043f2:	00004517          	auipc	a0,0x4
    800043f6:	26650513          	addi	a0,a0,614 # 80008658 <syscalls+0x218>
    800043fa:	ffffc097          	auipc	ra,0xffffc
    800043fe:	14e080e7          	jalr	334(ra) # 80000548 <panic>
  for (i = 0; i < log.lh.n; i++) {
    80004402:	4781                	li	a5,0
  log.lh.block[i] = b->blockno;
    80004404:	00878713          	addi	a4,a5,8
    80004408:	00271693          	slli	a3,a4,0x2
    8000440c:	0001e717          	auipc	a4,0x1e
    80004410:	cfc70713          	addi	a4,a4,-772 # 80022108 <log>
    80004414:	9736                	add	a4,a4,a3
    80004416:	44d4                	lw	a3,12(s1)
    80004418:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) {  // Add new block to log?
    8000441a:	faf607e3          	beq	a2,a5,800043c8 <log_write+0x7c>
  }
  release(&log.lock);
    8000441e:	0001e517          	auipc	a0,0x1e
    80004422:	cea50513          	addi	a0,a0,-790 # 80022108 <log>
    80004426:	ffffd097          	auipc	ra,0xffffd
    8000442a:	91c080e7          	jalr	-1764(ra) # 80000d42 <release>
}
    8000442e:	60e2                	ld	ra,24(sp)
    80004430:	6442                	ld	s0,16(sp)
    80004432:	64a2                	ld	s1,8(sp)
    80004434:	6902                	ld	s2,0(sp)
    80004436:	6105                	addi	sp,sp,32
    80004438:	8082                	ret

000000008000443a <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    8000443a:	1101                	addi	sp,sp,-32
    8000443c:	ec06                	sd	ra,24(sp)
    8000443e:	e822                	sd	s0,16(sp)
    80004440:	e426                	sd	s1,8(sp)
    80004442:	e04a                	sd	s2,0(sp)
    80004444:	1000                	addi	s0,sp,32
    80004446:	84aa                	mv	s1,a0
    80004448:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    8000444a:	00004597          	auipc	a1,0x4
    8000444e:	22e58593          	addi	a1,a1,558 # 80008678 <syscalls+0x238>
    80004452:	0521                	addi	a0,a0,8
    80004454:	ffffc097          	auipc	ra,0xffffc
    80004458:	7aa080e7          	jalr	1962(ra) # 80000bfe <initlock>
  lk->name = name;
    8000445c:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80004460:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004464:	0204a423          	sw	zero,40(s1)
}
    80004468:	60e2                	ld	ra,24(sp)
    8000446a:	6442                	ld	s0,16(sp)
    8000446c:	64a2                	ld	s1,8(sp)
    8000446e:	6902                	ld	s2,0(sp)
    80004470:	6105                	addi	sp,sp,32
    80004472:	8082                	ret

0000000080004474 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004474:	1101                	addi	sp,sp,-32
    80004476:	ec06                	sd	ra,24(sp)
    80004478:	e822                	sd	s0,16(sp)
    8000447a:	e426                	sd	s1,8(sp)
    8000447c:	e04a                	sd	s2,0(sp)
    8000447e:	1000                	addi	s0,sp,32
    80004480:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004482:	00850913          	addi	s2,a0,8
    80004486:	854a                	mv	a0,s2
    80004488:	ffffd097          	auipc	ra,0xffffd
    8000448c:	806080e7          	jalr	-2042(ra) # 80000c8e <acquire>
  while (lk->locked) {
    80004490:	409c                	lw	a5,0(s1)
    80004492:	cb89                	beqz	a5,800044a4 <acquiresleep+0x30>
    sleep(lk, &lk->lk);
    80004494:	85ca                	mv	a1,s2
    80004496:	8526                	mv	a0,s1
    80004498:	ffffe097          	auipc	ra,0xffffe
    8000449c:	e2a080e7          	jalr	-470(ra) # 800022c2 <sleep>
  while (lk->locked) {
    800044a0:	409c                	lw	a5,0(s1)
    800044a2:	fbed                	bnez	a5,80004494 <acquiresleep+0x20>
  }
  lk->locked = 1;
    800044a4:	4785                	li	a5,1
    800044a6:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800044a8:	ffffd097          	auipc	ra,0xffffd
    800044ac:	5b4080e7          	jalr	1460(ra) # 80001a5c <myproc>
    800044b0:	5d1c                	lw	a5,56(a0)
    800044b2:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    800044b4:	854a                	mv	a0,s2
    800044b6:	ffffd097          	auipc	ra,0xffffd
    800044ba:	88c080e7          	jalr	-1908(ra) # 80000d42 <release>
}
    800044be:	60e2                	ld	ra,24(sp)
    800044c0:	6442                	ld	s0,16(sp)
    800044c2:	64a2                	ld	s1,8(sp)
    800044c4:	6902                	ld	s2,0(sp)
    800044c6:	6105                	addi	sp,sp,32
    800044c8:	8082                	ret

00000000800044ca <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800044ca:	1101                	addi	sp,sp,-32
    800044cc:	ec06                	sd	ra,24(sp)
    800044ce:	e822                	sd	s0,16(sp)
    800044d0:	e426                	sd	s1,8(sp)
    800044d2:	e04a                	sd	s2,0(sp)
    800044d4:	1000                	addi	s0,sp,32
    800044d6:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800044d8:	00850913          	addi	s2,a0,8
    800044dc:	854a                	mv	a0,s2
    800044de:	ffffc097          	auipc	ra,0xffffc
    800044e2:	7b0080e7          	jalr	1968(ra) # 80000c8e <acquire>
  lk->locked = 0;
    800044e6:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800044ea:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    800044ee:	8526                	mv	a0,s1
    800044f0:	ffffe097          	auipc	ra,0xffffe
    800044f4:	f58080e7          	jalr	-168(ra) # 80002448 <wakeup>
  release(&lk->lk);
    800044f8:	854a                	mv	a0,s2
    800044fa:	ffffd097          	auipc	ra,0xffffd
    800044fe:	848080e7          	jalr	-1976(ra) # 80000d42 <release>
}
    80004502:	60e2                	ld	ra,24(sp)
    80004504:	6442                	ld	s0,16(sp)
    80004506:	64a2                	ld	s1,8(sp)
    80004508:	6902                	ld	s2,0(sp)
    8000450a:	6105                	addi	sp,sp,32
    8000450c:	8082                	ret

000000008000450e <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    8000450e:	7179                	addi	sp,sp,-48
    80004510:	f406                	sd	ra,40(sp)
    80004512:	f022                	sd	s0,32(sp)
    80004514:	ec26                	sd	s1,24(sp)
    80004516:	e84a                	sd	s2,16(sp)
    80004518:	e44e                	sd	s3,8(sp)
    8000451a:	1800                	addi	s0,sp,48
    8000451c:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    8000451e:	00850913          	addi	s2,a0,8
    80004522:	854a                	mv	a0,s2
    80004524:	ffffc097          	auipc	ra,0xffffc
    80004528:	76a080e7          	jalr	1898(ra) # 80000c8e <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    8000452c:	409c                	lw	a5,0(s1)
    8000452e:	ef99                	bnez	a5,8000454c <holdingsleep+0x3e>
    80004530:	4481                	li	s1,0
  release(&lk->lk);
    80004532:	854a                	mv	a0,s2
    80004534:	ffffd097          	auipc	ra,0xffffd
    80004538:	80e080e7          	jalr	-2034(ra) # 80000d42 <release>
  return r;
}
    8000453c:	8526                	mv	a0,s1
    8000453e:	70a2                	ld	ra,40(sp)
    80004540:	7402                	ld	s0,32(sp)
    80004542:	64e2                	ld	s1,24(sp)
    80004544:	6942                	ld	s2,16(sp)
    80004546:	69a2                	ld	s3,8(sp)
    80004548:	6145                	addi	sp,sp,48
    8000454a:	8082                	ret
  r = lk->locked && (lk->pid == myproc()->pid);
    8000454c:	0284a983          	lw	s3,40(s1)
    80004550:	ffffd097          	auipc	ra,0xffffd
    80004554:	50c080e7          	jalr	1292(ra) # 80001a5c <myproc>
    80004558:	5d04                	lw	s1,56(a0)
    8000455a:	413484b3          	sub	s1,s1,s3
    8000455e:	0014b493          	seqz	s1,s1
    80004562:	bfc1                	j	80004532 <holdingsleep+0x24>

0000000080004564 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004564:	1141                	addi	sp,sp,-16
    80004566:	e406                	sd	ra,8(sp)
    80004568:	e022                	sd	s0,0(sp)
    8000456a:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    8000456c:	00004597          	auipc	a1,0x4
    80004570:	11c58593          	addi	a1,a1,284 # 80008688 <syscalls+0x248>
    80004574:	0001e517          	auipc	a0,0x1e
    80004578:	cdc50513          	addi	a0,a0,-804 # 80022250 <ftable>
    8000457c:	ffffc097          	auipc	ra,0xffffc
    80004580:	682080e7          	jalr	1666(ra) # 80000bfe <initlock>
}
    80004584:	60a2                	ld	ra,8(sp)
    80004586:	6402                	ld	s0,0(sp)
    80004588:	0141                	addi	sp,sp,16
    8000458a:	8082                	ret

000000008000458c <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    8000458c:	1101                	addi	sp,sp,-32
    8000458e:	ec06                	sd	ra,24(sp)
    80004590:	e822                	sd	s0,16(sp)
    80004592:	e426                	sd	s1,8(sp)
    80004594:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004596:	0001e517          	auipc	a0,0x1e
    8000459a:	cba50513          	addi	a0,a0,-838 # 80022250 <ftable>
    8000459e:	ffffc097          	auipc	ra,0xffffc
    800045a2:	6f0080e7          	jalr	1776(ra) # 80000c8e <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800045a6:	0001e497          	auipc	s1,0x1e
    800045aa:	cc248493          	addi	s1,s1,-830 # 80022268 <ftable+0x18>
    800045ae:	0001f717          	auipc	a4,0x1f
    800045b2:	c5a70713          	addi	a4,a4,-934 # 80023208 <ftable+0xfb8>
    if(f->ref == 0){
    800045b6:	40dc                	lw	a5,4(s1)
    800045b8:	cf99                	beqz	a5,800045d6 <filealloc+0x4a>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800045ba:	02848493          	addi	s1,s1,40
    800045be:	fee49ce3          	bne	s1,a4,800045b6 <filealloc+0x2a>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    800045c2:	0001e517          	auipc	a0,0x1e
    800045c6:	c8e50513          	addi	a0,a0,-882 # 80022250 <ftable>
    800045ca:	ffffc097          	auipc	ra,0xffffc
    800045ce:	778080e7          	jalr	1912(ra) # 80000d42 <release>
  return 0;
    800045d2:	4481                	li	s1,0
    800045d4:	a819                	j	800045ea <filealloc+0x5e>
      f->ref = 1;
    800045d6:	4785                	li	a5,1
    800045d8:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800045da:	0001e517          	auipc	a0,0x1e
    800045de:	c7650513          	addi	a0,a0,-906 # 80022250 <ftable>
    800045e2:	ffffc097          	auipc	ra,0xffffc
    800045e6:	760080e7          	jalr	1888(ra) # 80000d42 <release>
}
    800045ea:	8526                	mv	a0,s1
    800045ec:	60e2                	ld	ra,24(sp)
    800045ee:	6442                	ld	s0,16(sp)
    800045f0:	64a2                	ld	s1,8(sp)
    800045f2:	6105                	addi	sp,sp,32
    800045f4:	8082                	ret

00000000800045f6 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    800045f6:	1101                	addi	sp,sp,-32
    800045f8:	ec06                	sd	ra,24(sp)
    800045fa:	e822                	sd	s0,16(sp)
    800045fc:	e426                	sd	s1,8(sp)
    800045fe:	1000                	addi	s0,sp,32
    80004600:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004602:	0001e517          	auipc	a0,0x1e
    80004606:	c4e50513          	addi	a0,a0,-946 # 80022250 <ftable>
    8000460a:	ffffc097          	auipc	ra,0xffffc
    8000460e:	684080e7          	jalr	1668(ra) # 80000c8e <acquire>
  if(f->ref < 1)
    80004612:	40dc                	lw	a5,4(s1)
    80004614:	02f05263          	blez	a5,80004638 <filedup+0x42>
    panic("filedup");
  f->ref++;
    80004618:	2785                	addiw	a5,a5,1
    8000461a:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    8000461c:	0001e517          	auipc	a0,0x1e
    80004620:	c3450513          	addi	a0,a0,-972 # 80022250 <ftable>
    80004624:	ffffc097          	auipc	ra,0xffffc
    80004628:	71e080e7          	jalr	1822(ra) # 80000d42 <release>
  return f;
}
    8000462c:	8526                	mv	a0,s1
    8000462e:	60e2                	ld	ra,24(sp)
    80004630:	6442                	ld	s0,16(sp)
    80004632:	64a2                	ld	s1,8(sp)
    80004634:	6105                	addi	sp,sp,32
    80004636:	8082                	ret
    panic("filedup");
    80004638:	00004517          	auipc	a0,0x4
    8000463c:	05850513          	addi	a0,a0,88 # 80008690 <syscalls+0x250>
    80004640:	ffffc097          	auipc	ra,0xffffc
    80004644:	f08080e7          	jalr	-248(ra) # 80000548 <panic>

0000000080004648 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80004648:	7139                	addi	sp,sp,-64
    8000464a:	fc06                	sd	ra,56(sp)
    8000464c:	f822                	sd	s0,48(sp)
    8000464e:	f426                	sd	s1,40(sp)
    80004650:	f04a                	sd	s2,32(sp)
    80004652:	ec4e                	sd	s3,24(sp)
    80004654:	e852                	sd	s4,16(sp)
    80004656:	e456                	sd	s5,8(sp)
    80004658:	0080                	addi	s0,sp,64
    8000465a:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    8000465c:	0001e517          	auipc	a0,0x1e
    80004660:	bf450513          	addi	a0,a0,-1036 # 80022250 <ftable>
    80004664:	ffffc097          	auipc	ra,0xffffc
    80004668:	62a080e7          	jalr	1578(ra) # 80000c8e <acquire>
  if(f->ref < 1)
    8000466c:	40dc                	lw	a5,4(s1)
    8000466e:	06f05163          	blez	a5,800046d0 <fileclose+0x88>
    panic("fileclose");
  if(--f->ref > 0){
    80004672:	37fd                	addiw	a5,a5,-1
    80004674:	0007871b          	sext.w	a4,a5
    80004678:	c0dc                	sw	a5,4(s1)
    8000467a:	06e04363          	bgtz	a4,800046e0 <fileclose+0x98>
    release(&ftable.lock);
    return;
  }
  ff = *f;
    8000467e:	0004a903          	lw	s2,0(s1)
    80004682:	0094ca83          	lbu	s5,9(s1)
    80004686:	0104ba03          	ld	s4,16(s1)
    8000468a:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    8000468e:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80004692:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004696:	0001e517          	auipc	a0,0x1e
    8000469a:	bba50513          	addi	a0,a0,-1094 # 80022250 <ftable>
    8000469e:	ffffc097          	auipc	ra,0xffffc
    800046a2:	6a4080e7          	jalr	1700(ra) # 80000d42 <release>

  if(ff.type == FD_PIPE){
    800046a6:	4785                	li	a5,1
    800046a8:	04f90d63          	beq	s2,a5,80004702 <fileclose+0xba>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    800046ac:	3979                	addiw	s2,s2,-2
    800046ae:	4785                	li	a5,1
    800046b0:	0527e063          	bltu	a5,s2,800046f0 <fileclose+0xa8>
    begin_op();
    800046b4:	00000097          	auipc	ra,0x0
    800046b8:	ac2080e7          	jalr	-1342(ra) # 80004176 <begin_op>
    iput(ff.ip);
    800046bc:	854e                	mv	a0,s3
    800046be:	fffff097          	auipc	ra,0xfffff
    800046c2:	2b6080e7          	jalr	694(ra) # 80003974 <iput>
    end_op();
    800046c6:	00000097          	auipc	ra,0x0
    800046ca:	b30080e7          	jalr	-1232(ra) # 800041f6 <end_op>
    800046ce:	a00d                	j	800046f0 <fileclose+0xa8>
    panic("fileclose");
    800046d0:	00004517          	auipc	a0,0x4
    800046d4:	fc850513          	addi	a0,a0,-56 # 80008698 <syscalls+0x258>
    800046d8:	ffffc097          	auipc	ra,0xffffc
    800046dc:	e70080e7          	jalr	-400(ra) # 80000548 <panic>
    release(&ftable.lock);
    800046e0:	0001e517          	auipc	a0,0x1e
    800046e4:	b7050513          	addi	a0,a0,-1168 # 80022250 <ftable>
    800046e8:	ffffc097          	auipc	ra,0xffffc
    800046ec:	65a080e7          	jalr	1626(ra) # 80000d42 <release>
  }
}
    800046f0:	70e2                	ld	ra,56(sp)
    800046f2:	7442                	ld	s0,48(sp)
    800046f4:	74a2                	ld	s1,40(sp)
    800046f6:	7902                	ld	s2,32(sp)
    800046f8:	69e2                	ld	s3,24(sp)
    800046fa:	6a42                	ld	s4,16(sp)
    800046fc:	6aa2                	ld	s5,8(sp)
    800046fe:	6121                	addi	sp,sp,64
    80004700:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80004702:	85d6                	mv	a1,s5
    80004704:	8552                	mv	a0,s4
    80004706:	00000097          	auipc	ra,0x0
    8000470a:	372080e7          	jalr	882(ra) # 80004a78 <pipeclose>
    8000470e:	b7cd                	j	800046f0 <fileclose+0xa8>

0000000080004710 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80004710:	715d                	addi	sp,sp,-80
    80004712:	e486                	sd	ra,72(sp)
    80004714:	e0a2                	sd	s0,64(sp)
    80004716:	fc26                	sd	s1,56(sp)
    80004718:	f84a                	sd	s2,48(sp)
    8000471a:	f44e                	sd	s3,40(sp)
    8000471c:	0880                	addi	s0,sp,80
    8000471e:	84aa                	mv	s1,a0
    80004720:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    80004722:	ffffd097          	auipc	ra,0xffffd
    80004726:	33a080e7          	jalr	826(ra) # 80001a5c <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    8000472a:	409c                	lw	a5,0(s1)
    8000472c:	37f9                	addiw	a5,a5,-2
    8000472e:	4705                	li	a4,1
    80004730:	04f76763          	bltu	a4,a5,8000477e <filestat+0x6e>
    80004734:	892a                	mv	s2,a0
    ilock(f->ip);
    80004736:	6c88                	ld	a0,24(s1)
    80004738:	fffff097          	auipc	ra,0xfffff
    8000473c:	082080e7          	jalr	130(ra) # 800037ba <ilock>
    stati(f->ip, &st);
    80004740:	fb840593          	addi	a1,s0,-72
    80004744:	6c88                	ld	a0,24(s1)
    80004746:	fffff097          	auipc	ra,0xfffff
    8000474a:	2fe080e7          	jalr	766(ra) # 80003a44 <stati>
    iunlock(f->ip);
    8000474e:	6c88                	ld	a0,24(s1)
    80004750:	fffff097          	auipc	ra,0xfffff
    80004754:	12c080e7          	jalr	300(ra) # 8000387c <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80004758:	46e1                	li	a3,24
    8000475a:	fb840613          	addi	a2,s0,-72
    8000475e:	85ce                	mv	a1,s3
    80004760:	05093503          	ld	a0,80(s2)
    80004764:	ffffd097          	auipc	ra,0xffffd
    80004768:	fec080e7          	jalr	-20(ra) # 80001750 <copyout>
    8000476c:	41f5551b          	sraiw	a0,a0,0x1f
      return -1;
    return 0;
  }
  return -1;
}
    80004770:	60a6                	ld	ra,72(sp)
    80004772:	6406                	ld	s0,64(sp)
    80004774:	74e2                	ld	s1,56(sp)
    80004776:	7942                	ld	s2,48(sp)
    80004778:	79a2                	ld	s3,40(sp)
    8000477a:	6161                	addi	sp,sp,80
    8000477c:	8082                	ret
  return -1;
    8000477e:	557d                	li	a0,-1
    80004780:	bfc5                	j	80004770 <filestat+0x60>

0000000080004782 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004782:	7179                	addi	sp,sp,-48
    80004784:	f406                	sd	ra,40(sp)
    80004786:	f022                	sd	s0,32(sp)
    80004788:	ec26                	sd	s1,24(sp)
    8000478a:	e84a                	sd	s2,16(sp)
    8000478c:	e44e                	sd	s3,8(sp)
    8000478e:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80004790:	00854783          	lbu	a5,8(a0)
    80004794:	c3d5                	beqz	a5,80004838 <fileread+0xb6>
    80004796:	84aa                	mv	s1,a0
    80004798:	89ae                	mv	s3,a1
    8000479a:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    8000479c:	411c                	lw	a5,0(a0)
    8000479e:	4705                	li	a4,1
    800047a0:	04e78963          	beq	a5,a4,800047f2 <fileread+0x70>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800047a4:	470d                	li	a4,3
    800047a6:	04e78d63          	beq	a5,a4,80004800 <fileread+0x7e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    800047aa:	4709                	li	a4,2
    800047ac:	06e79e63          	bne	a5,a4,80004828 <fileread+0xa6>
    ilock(f->ip);
    800047b0:	6d08                	ld	a0,24(a0)
    800047b2:	fffff097          	auipc	ra,0xfffff
    800047b6:	008080e7          	jalr	8(ra) # 800037ba <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    800047ba:	874a                	mv	a4,s2
    800047bc:	5094                	lw	a3,32(s1)
    800047be:	864e                	mv	a2,s3
    800047c0:	4585                	li	a1,1
    800047c2:	6c88                	ld	a0,24(s1)
    800047c4:	fffff097          	auipc	ra,0xfffff
    800047c8:	2aa080e7          	jalr	682(ra) # 80003a6e <readi>
    800047cc:	892a                	mv	s2,a0
    800047ce:	00a05563          	blez	a0,800047d8 <fileread+0x56>
      f->off += r;
    800047d2:	509c                	lw	a5,32(s1)
    800047d4:	9fa9                	addw	a5,a5,a0
    800047d6:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    800047d8:	6c88                	ld	a0,24(s1)
    800047da:	fffff097          	auipc	ra,0xfffff
    800047de:	0a2080e7          	jalr	162(ra) # 8000387c <iunlock>
  } else {
    panic("fileread");
  }

  return r;
}
    800047e2:	854a                	mv	a0,s2
    800047e4:	70a2                	ld	ra,40(sp)
    800047e6:	7402                	ld	s0,32(sp)
    800047e8:	64e2                	ld	s1,24(sp)
    800047ea:	6942                	ld	s2,16(sp)
    800047ec:	69a2                	ld	s3,8(sp)
    800047ee:	6145                	addi	sp,sp,48
    800047f0:	8082                	ret
    r = piperead(f->pipe, addr, n);
    800047f2:	6908                	ld	a0,16(a0)
    800047f4:	00000097          	auipc	ra,0x0
    800047f8:	418080e7          	jalr	1048(ra) # 80004c0c <piperead>
    800047fc:	892a                	mv	s2,a0
    800047fe:	b7d5                	j	800047e2 <fileread+0x60>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004800:	02451783          	lh	a5,36(a0)
    80004804:	03079693          	slli	a3,a5,0x30
    80004808:	92c1                	srli	a3,a3,0x30
    8000480a:	4725                	li	a4,9
    8000480c:	02d76863          	bltu	a4,a3,8000483c <fileread+0xba>
    80004810:	0792                	slli	a5,a5,0x4
    80004812:	0001e717          	auipc	a4,0x1e
    80004816:	99e70713          	addi	a4,a4,-1634 # 800221b0 <devsw>
    8000481a:	97ba                	add	a5,a5,a4
    8000481c:	639c                	ld	a5,0(a5)
    8000481e:	c38d                	beqz	a5,80004840 <fileread+0xbe>
    r = devsw[f->major].read(1, addr, n);
    80004820:	4505                	li	a0,1
    80004822:	9782                	jalr	a5
    80004824:	892a                	mv	s2,a0
    80004826:	bf75                	j	800047e2 <fileread+0x60>
    panic("fileread");
    80004828:	00004517          	auipc	a0,0x4
    8000482c:	e8050513          	addi	a0,a0,-384 # 800086a8 <syscalls+0x268>
    80004830:	ffffc097          	auipc	ra,0xffffc
    80004834:	d18080e7          	jalr	-744(ra) # 80000548 <panic>
    return -1;
    80004838:	597d                	li	s2,-1
    8000483a:	b765                	j	800047e2 <fileread+0x60>
      return -1;
    8000483c:	597d                	li	s2,-1
    8000483e:	b755                	j	800047e2 <fileread+0x60>
    80004840:	597d                	li	s2,-1
    80004842:	b745                	j	800047e2 <fileread+0x60>

0000000080004844 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    80004844:	00954783          	lbu	a5,9(a0)
    80004848:	14078563          	beqz	a5,80004992 <filewrite+0x14e>
{
    8000484c:	715d                	addi	sp,sp,-80
    8000484e:	e486                	sd	ra,72(sp)
    80004850:	e0a2                	sd	s0,64(sp)
    80004852:	fc26                	sd	s1,56(sp)
    80004854:	f84a                	sd	s2,48(sp)
    80004856:	f44e                	sd	s3,40(sp)
    80004858:	f052                	sd	s4,32(sp)
    8000485a:	ec56                	sd	s5,24(sp)
    8000485c:	e85a                	sd	s6,16(sp)
    8000485e:	e45e                	sd	s7,8(sp)
    80004860:	e062                	sd	s8,0(sp)
    80004862:	0880                	addi	s0,sp,80
    80004864:	892a                	mv	s2,a0
    80004866:	8aae                	mv	s5,a1
    80004868:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    8000486a:	411c                	lw	a5,0(a0)
    8000486c:	4705                	li	a4,1
    8000486e:	02e78263          	beq	a5,a4,80004892 <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004872:	470d                	li	a4,3
    80004874:	02e78563          	beq	a5,a4,8000489e <filewrite+0x5a>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    80004878:	4709                	li	a4,2
    8000487a:	10e79463          	bne	a5,a4,80004982 <filewrite+0x13e>
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    8000487e:	0ec05e63          	blez	a2,8000497a <filewrite+0x136>
    int i = 0;
    80004882:	4981                	li	s3,0
    80004884:	6b05                	lui	s6,0x1
    80004886:	c00b0b13          	addi	s6,s6,-1024 # c00 <_entry-0x7ffff400>
    8000488a:	6b85                	lui	s7,0x1
    8000488c:	c00b8b9b          	addiw	s7,s7,-1024
    80004890:	a851                	j	80004924 <filewrite+0xe0>
    ret = pipewrite(f->pipe, addr, n);
    80004892:	6908                	ld	a0,16(a0)
    80004894:	00000097          	auipc	ra,0x0
    80004898:	254080e7          	jalr	596(ra) # 80004ae8 <pipewrite>
    8000489c:	a85d                	j	80004952 <filewrite+0x10e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    8000489e:	02451783          	lh	a5,36(a0)
    800048a2:	03079693          	slli	a3,a5,0x30
    800048a6:	92c1                	srli	a3,a3,0x30
    800048a8:	4725                	li	a4,9
    800048aa:	0ed76663          	bltu	a4,a3,80004996 <filewrite+0x152>
    800048ae:	0792                	slli	a5,a5,0x4
    800048b0:	0001e717          	auipc	a4,0x1e
    800048b4:	90070713          	addi	a4,a4,-1792 # 800221b0 <devsw>
    800048b8:	97ba                	add	a5,a5,a4
    800048ba:	679c                	ld	a5,8(a5)
    800048bc:	cff9                	beqz	a5,8000499a <filewrite+0x156>
    ret = devsw[f->major].write(1, addr, n);
    800048be:	4505                	li	a0,1
    800048c0:	9782                	jalr	a5
    800048c2:	a841                	j	80004952 <filewrite+0x10e>
    800048c4:	00048c1b          	sext.w	s8,s1
      int n1 = n - i;
      if(n1 > max)
        n1 = max;

      begin_op();
    800048c8:	00000097          	auipc	ra,0x0
    800048cc:	8ae080e7          	jalr	-1874(ra) # 80004176 <begin_op>
      ilock(f->ip);
    800048d0:	01893503          	ld	a0,24(s2)
    800048d4:	fffff097          	auipc	ra,0xfffff
    800048d8:	ee6080e7          	jalr	-282(ra) # 800037ba <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800048dc:	8762                	mv	a4,s8
    800048de:	02092683          	lw	a3,32(s2)
    800048e2:	01598633          	add	a2,s3,s5
    800048e6:	4585                	li	a1,1
    800048e8:	01893503          	ld	a0,24(s2)
    800048ec:	fffff097          	auipc	ra,0xfffff
    800048f0:	278080e7          	jalr	632(ra) # 80003b64 <writei>
    800048f4:	84aa                	mv	s1,a0
    800048f6:	02a05f63          	blez	a0,80004934 <filewrite+0xf0>
        f->off += r;
    800048fa:	02092783          	lw	a5,32(s2)
    800048fe:	9fa9                	addw	a5,a5,a0
    80004900:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004904:	01893503          	ld	a0,24(s2)
    80004908:	fffff097          	auipc	ra,0xfffff
    8000490c:	f74080e7          	jalr	-140(ra) # 8000387c <iunlock>
      end_op();
    80004910:	00000097          	auipc	ra,0x0
    80004914:	8e6080e7          	jalr	-1818(ra) # 800041f6 <end_op>

      if(r < 0)
        break;
      if(r != n1)
    80004918:	049c1963          	bne	s8,s1,8000496a <filewrite+0x126>
        panic("short filewrite");
      i += r;
    8000491c:	013489bb          	addw	s3,s1,s3
    while(i < n){
    80004920:	0349d663          	bge	s3,s4,8000494c <filewrite+0x108>
      int n1 = n - i;
    80004924:	413a07bb          	subw	a5,s4,s3
      if(n1 > max)
    80004928:	84be                	mv	s1,a5
    8000492a:	2781                	sext.w	a5,a5
    8000492c:	f8fb5ce3          	bge	s6,a5,800048c4 <filewrite+0x80>
    80004930:	84de                	mv	s1,s7
    80004932:	bf49                	j	800048c4 <filewrite+0x80>
      iunlock(f->ip);
    80004934:	01893503          	ld	a0,24(s2)
    80004938:	fffff097          	auipc	ra,0xfffff
    8000493c:	f44080e7          	jalr	-188(ra) # 8000387c <iunlock>
      end_op();
    80004940:	00000097          	auipc	ra,0x0
    80004944:	8b6080e7          	jalr	-1866(ra) # 800041f6 <end_op>
      if(r < 0)
    80004948:	fc04d8e3          	bgez	s1,80004918 <filewrite+0xd4>
    }
    ret = (i == n ? n : -1);
    8000494c:	8552                	mv	a0,s4
    8000494e:	033a1863          	bne	s4,s3,8000497e <filewrite+0x13a>
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004952:	60a6                	ld	ra,72(sp)
    80004954:	6406                	ld	s0,64(sp)
    80004956:	74e2                	ld	s1,56(sp)
    80004958:	7942                	ld	s2,48(sp)
    8000495a:	79a2                	ld	s3,40(sp)
    8000495c:	7a02                	ld	s4,32(sp)
    8000495e:	6ae2                	ld	s5,24(sp)
    80004960:	6b42                	ld	s6,16(sp)
    80004962:	6ba2                	ld	s7,8(sp)
    80004964:	6c02                	ld	s8,0(sp)
    80004966:	6161                	addi	sp,sp,80
    80004968:	8082                	ret
        panic("short filewrite");
    8000496a:	00004517          	auipc	a0,0x4
    8000496e:	d4e50513          	addi	a0,a0,-690 # 800086b8 <syscalls+0x278>
    80004972:	ffffc097          	auipc	ra,0xffffc
    80004976:	bd6080e7          	jalr	-1066(ra) # 80000548 <panic>
    int i = 0;
    8000497a:	4981                	li	s3,0
    8000497c:	bfc1                	j	8000494c <filewrite+0x108>
    ret = (i == n ? n : -1);
    8000497e:	557d                	li	a0,-1
    80004980:	bfc9                	j	80004952 <filewrite+0x10e>
    panic("filewrite");
    80004982:	00004517          	auipc	a0,0x4
    80004986:	d4650513          	addi	a0,a0,-698 # 800086c8 <syscalls+0x288>
    8000498a:	ffffc097          	auipc	ra,0xffffc
    8000498e:	bbe080e7          	jalr	-1090(ra) # 80000548 <panic>
    return -1;
    80004992:	557d                	li	a0,-1
}
    80004994:	8082                	ret
      return -1;
    80004996:	557d                	li	a0,-1
    80004998:	bf6d                	j	80004952 <filewrite+0x10e>
    8000499a:	557d                	li	a0,-1
    8000499c:	bf5d                	j	80004952 <filewrite+0x10e>

000000008000499e <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    8000499e:	7179                	addi	sp,sp,-48
    800049a0:	f406                	sd	ra,40(sp)
    800049a2:	f022                	sd	s0,32(sp)
    800049a4:	ec26                	sd	s1,24(sp)
    800049a6:	e84a                	sd	s2,16(sp)
    800049a8:	e44e                	sd	s3,8(sp)
    800049aa:	e052                	sd	s4,0(sp)
    800049ac:	1800                	addi	s0,sp,48
    800049ae:	84aa                	mv	s1,a0
    800049b0:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    800049b2:	0005b023          	sd	zero,0(a1)
    800049b6:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    800049ba:	00000097          	auipc	ra,0x0
    800049be:	bd2080e7          	jalr	-1070(ra) # 8000458c <filealloc>
    800049c2:	e088                	sd	a0,0(s1)
    800049c4:	c551                	beqz	a0,80004a50 <pipealloc+0xb2>
    800049c6:	00000097          	auipc	ra,0x0
    800049ca:	bc6080e7          	jalr	-1082(ra) # 8000458c <filealloc>
    800049ce:	00aa3023          	sd	a0,0(s4)
    800049d2:	c92d                	beqz	a0,80004a44 <pipealloc+0xa6>
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    800049d4:	ffffc097          	auipc	ra,0xffffc
    800049d8:	1ca080e7          	jalr	458(ra) # 80000b9e <kalloc>
    800049dc:	892a                	mv	s2,a0
    800049de:	c125                	beqz	a0,80004a3e <pipealloc+0xa0>
    goto bad;
  pi->readopen = 1;
    800049e0:	4985                	li	s3,1
    800049e2:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    800049e6:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    800049ea:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    800049ee:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    800049f2:	00004597          	auipc	a1,0x4
    800049f6:	ce658593          	addi	a1,a1,-794 # 800086d8 <syscalls+0x298>
    800049fa:	ffffc097          	auipc	ra,0xffffc
    800049fe:	204080e7          	jalr	516(ra) # 80000bfe <initlock>
  (*f0)->type = FD_PIPE;
    80004a02:	609c                	ld	a5,0(s1)
    80004a04:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004a08:	609c                	ld	a5,0(s1)
    80004a0a:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004a0e:	609c                	ld	a5,0(s1)
    80004a10:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004a14:	609c                	ld	a5,0(s1)
    80004a16:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004a1a:	000a3783          	ld	a5,0(s4)
    80004a1e:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004a22:	000a3783          	ld	a5,0(s4)
    80004a26:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004a2a:	000a3783          	ld	a5,0(s4)
    80004a2e:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004a32:	000a3783          	ld	a5,0(s4)
    80004a36:	0127b823          	sd	s2,16(a5)
  return 0;
    80004a3a:	4501                	li	a0,0
    80004a3c:	a025                	j	80004a64 <pipealloc+0xc6>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    80004a3e:	6088                	ld	a0,0(s1)
    80004a40:	e501                	bnez	a0,80004a48 <pipealloc+0xaa>
    80004a42:	a039                	j	80004a50 <pipealloc+0xb2>
    80004a44:	6088                	ld	a0,0(s1)
    80004a46:	c51d                	beqz	a0,80004a74 <pipealloc+0xd6>
    fileclose(*f0);
    80004a48:	00000097          	auipc	ra,0x0
    80004a4c:	c00080e7          	jalr	-1024(ra) # 80004648 <fileclose>
  if(*f1)
    80004a50:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004a54:	557d                	li	a0,-1
  if(*f1)
    80004a56:	c799                	beqz	a5,80004a64 <pipealloc+0xc6>
    fileclose(*f1);
    80004a58:	853e                	mv	a0,a5
    80004a5a:	00000097          	auipc	ra,0x0
    80004a5e:	bee080e7          	jalr	-1042(ra) # 80004648 <fileclose>
  return -1;
    80004a62:	557d                	li	a0,-1
}
    80004a64:	70a2                	ld	ra,40(sp)
    80004a66:	7402                	ld	s0,32(sp)
    80004a68:	64e2                	ld	s1,24(sp)
    80004a6a:	6942                	ld	s2,16(sp)
    80004a6c:	69a2                	ld	s3,8(sp)
    80004a6e:	6a02                	ld	s4,0(sp)
    80004a70:	6145                	addi	sp,sp,48
    80004a72:	8082                	ret
  return -1;
    80004a74:	557d                	li	a0,-1
    80004a76:	b7fd                	j	80004a64 <pipealloc+0xc6>

0000000080004a78 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004a78:	1101                	addi	sp,sp,-32
    80004a7a:	ec06                	sd	ra,24(sp)
    80004a7c:	e822                	sd	s0,16(sp)
    80004a7e:	e426                	sd	s1,8(sp)
    80004a80:	e04a                	sd	s2,0(sp)
    80004a82:	1000                	addi	s0,sp,32
    80004a84:	84aa                	mv	s1,a0
    80004a86:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004a88:	ffffc097          	auipc	ra,0xffffc
    80004a8c:	206080e7          	jalr	518(ra) # 80000c8e <acquire>
  if(writable){
    80004a90:	02090d63          	beqz	s2,80004aca <pipeclose+0x52>
    pi->writeopen = 0;
    80004a94:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004a98:	21848513          	addi	a0,s1,536
    80004a9c:	ffffe097          	auipc	ra,0xffffe
    80004aa0:	9ac080e7          	jalr	-1620(ra) # 80002448 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    80004aa4:	2204b783          	ld	a5,544(s1)
    80004aa8:	eb95                	bnez	a5,80004adc <pipeclose+0x64>
    release(&pi->lock);
    80004aaa:	8526                	mv	a0,s1
    80004aac:	ffffc097          	auipc	ra,0xffffc
    80004ab0:	296080e7          	jalr	662(ra) # 80000d42 <release>
    kfree((char*)pi);
    80004ab4:	8526                	mv	a0,s1
    80004ab6:	ffffc097          	auipc	ra,0xffffc
    80004aba:	fec080e7          	jalr	-20(ra) # 80000aa2 <kfree>
  } else
    release(&pi->lock);
}
    80004abe:	60e2                	ld	ra,24(sp)
    80004ac0:	6442                	ld	s0,16(sp)
    80004ac2:	64a2                	ld	s1,8(sp)
    80004ac4:	6902                	ld	s2,0(sp)
    80004ac6:	6105                	addi	sp,sp,32
    80004ac8:	8082                	ret
    pi->readopen = 0;
    80004aca:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004ace:	21c48513          	addi	a0,s1,540
    80004ad2:	ffffe097          	auipc	ra,0xffffe
    80004ad6:	976080e7          	jalr	-1674(ra) # 80002448 <wakeup>
    80004ada:	b7e9                	j	80004aa4 <pipeclose+0x2c>
    release(&pi->lock);
    80004adc:	8526                	mv	a0,s1
    80004ade:	ffffc097          	auipc	ra,0xffffc
    80004ae2:	264080e7          	jalr	612(ra) # 80000d42 <release>
}
    80004ae6:	bfe1                	j	80004abe <pipeclose+0x46>

0000000080004ae8 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004ae8:	7119                	addi	sp,sp,-128
    80004aea:	fc86                	sd	ra,120(sp)
    80004aec:	f8a2                	sd	s0,112(sp)
    80004aee:	f4a6                	sd	s1,104(sp)
    80004af0:	f0ca                	sd	s2,96(sp)
    80004af2:	ecce                	sd	s3,88(sp)
    80004af4:	e8d2                	sd	s4,80(sp)
    80004af6:	e4d6                	sd	s5,72(sp)
    80004af8:	e0da                	sd	s6,64(sp)
    80004afa:	fc5e                	sd	s7,56(sp)
    80004afc:	f862                	sd	s8,48(sp)
    80004afe:	f466                	sd	s9,40(sp)
    80004b00:	f06a                	sd	s10,32(sp)
    80004b02:	ec6e                	sd	s11,24(sp)
    80004b04:	0100                	addi	s0,sp,128
    80004b06:	84aa                	mv	s1,a0
    80004b08:	8cae                	mv	s9,a1
    80004b0a:	8b32                	mv	s6,a2
  int i;
  char ch;
  struct proc *pr = myproc();
    80004b0c:	ffffd097          	auipc	ra,0xffffd
    80004b10:	f50080e7          	jalr	-176(ra) # 80001a5c <myproc>
    80004b14:	892a                	mv	s2,a0

  acquire(&pi->lock);
    80004b16:	8526                	mv	a0,s1
    80004b18:	ffffc097          	auipc	ra,0xffffc
    80004b1c:	176080e7          	jalr	374(ra) # 80000c8e <acquire>
  for(i = 0; i < n; i++){
    80004b20:	0d605963          	blez	s6,80004bf2 <pipewrite+0x10a>
    80004b24:	89a6                	mv	s3,s1
    80004b26:	3b7d                	addiw	s6,s6,-1
    80004b28:	1b02                	slli	s6,s6,0x20
    80004b2a:	020b5b13          	srli	s6,s6,0x20
    80004b2e:	4b81                	li	s7,0
    while(pi->nwrite == pi->nread + PIPESIZE){  //DOC: pipewrite-full
      if(pi->readopen == 0 || pr->killed){
        release(&pi->lock);
        return -1;
      }
      wakeup(&pi->nread);
    80004b30:	21848a93          	addi	s5,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80004b34:	21c48a13          	addi	s4,s1,540
    }
    if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004b38:	5dfd                	li	s11,-1
    80004b3a:	000b8d1b          	sext.w	s10,s7
    80004b3e:	8c6a                	mv	s8,s10
    while(pi->nwrite == pi->nread + PIPESIZE){  //DOC: pipewrite-full
    80004b40:	2184a783          	lw	a5,536(s1)
    80004b44:	21c4a703          	lw	a4,540(s1)
    80004b48:	2007879b          	addiw	a5,a5,512
    80004b4c:	02f71b63          	bne	a4,a5,80004b82 <pipewrite+0x9a>
      if(pi->readopen == 0 || pr->killed){
    80004b50:	2204a783          	lw	a5,544(s1)
    80004b54:	cbad                	beqz	a5,80004bc6 <pipewrite+0xde>
    80004b56:	03092783          	lw	a5,48(s2)
    80004b5a:	e7b5                	bnez	a5,80004bc6 <pipewrite+0xde>
      wakeup(&pi->nread);
    80004b5c:	8556                	mv	a0,s5
    80004b5e:	ffffe097          	auipc	ra,0xffffe
    80004b62:	8ea080e7          	jalr	-1814(ra) # 80002448 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80004b66:	85ce                	mv	a1,s3
    80004b68:	8552                	mv	a0,s4
    80004b6a:	ffffd097          	auipc	ra,0xffffd
    80004b6e:	758080e7          	jalr	1880(ra) # 800022c2 <sleep>
    while(pi->nwrite == pi->nread + PIPESIZE){  //DOC: pipewrite-full
    80004b72:	2184a783          	lw	a5,536(s1)
    80004b76:	21c4a703          	lw	a4,540(s1)
    80004b7a:	2007879b          	addiw	a5,a5,512
    80004b7e:	fcf709e3          	beq	a4,a5,80004b50 <pipewrite+0x68>
    if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004b82:	4685                	li	a3,1
    80004b84:	019b8633          	add	a2,s7,s9
    80004b88:	f8f40593          	addi	a1,s0,-113
    80004b8c:	05093503          	ld	a0,80(s2)
    80004b90:	ffffd097          	auipc	ra,0xffffd
    80004b94:	c4c080e7          	jalr	-948(ra) # 800017dc <copyin>
    80004b98:	05b50e63          	beq	a0,s11,80004bf4 <pipewrite+0x10c>
      break;
    pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004b9c:	21c4a783          	lw	a5,540(s1)
    80004ba0:	0017871b          	addiw	a4,a5,1
    80004ba4:	20e4ae23          	sw	a4,540(s1)
    80004ba8:	1ff7f793          	andi	a5,a5,511
    80004bac:	97a6                	add	a5,a5,s1
    80004bae:	f8f44703          	lbu	a4,-113(s0)
    80004bb2:	00e78c23          	sb	a4,24(a5)
  for(i = 0; i < n; i++){
    80004bb6:	001d0c1b          	addiw	s8,s10,1
    80004bba:	001b8793          	addi	a5,s7,1 # 1001 <_entry-0x7fffefff>
    80004bbe:	036b8b63          	beq	s7,s6,80004bf4 <pipewrite+0x10c>
    80004bc2:	8bbe                	mv	s7,a5
    80004bc4:	bf9d                	j	80004b3a <pipewrite+0x52>
        release(&pi->lock);
    80004bc6:	8526                	mv	a0,s1
    80004bc8:	ffffc097          	auipc	ra,0xffffc
    80004bcc:	17a080e7          	jalr	378(ra) # 80000d42 <release>
        return -1;
    80004bd0:	5c7d                	li	s8,-1
  }
  wakeup(&pi->nread);
  release(&pi->lock);
  return i;
}
    80004bd2:	8562                	mv	a0,s8
    80004bd4:	70e6                	ld	ra,120(sp)
    80004bd6:	7446                	ld	s0,112(sp)
    80004bd8:	74a6                	ld	s1,104(sp)
    80004bda:	7906                	ld	s2,96(sp)
    80004bdc:	69e6                	ld	s3,88(sp)
    80004bde:	6a46                	ld	s4,80(sp)
    80004be0:	6aa6                	ld	s5,72(sp)
    80004be2:	6b06                	ld	s6,64(sp)
    80004be4:	7be2                	ld	s7,56(sp)
    80004be6:	7c42                	ld	s8,48(sp)
    80004be8:	7ca2                	ld	s9,40(sp)
    80004bea:	7d02                	ld	s10,32(sp)
    80004bec:	6de2                	ld	s11,24(sp)
    80004bee:	6109                	addi	sp,sp,128
    80004bf0:	8082                	ret
  for(i = 0; i < n; i++){
    80004bf2:	4c01                	li	s8,0
  wakeup(&pi->nread);
    80004bf4:	21848513          	addi	a0,s1,536
    80004bf8:	ffffe097          	auipc	ra,0xffffe
    80004bfc:	850080e7          	jalr	-1968(ra) # 80002448 <wakeup>
  release(&pi->lock);
    80004c00:	8526                	mv	a0,s1
    80004c02:	ffffc097          	auipc	ra,0xffffc
    80004c06:	140080e7          	jalr	320(ra) # 80000d42 <release>
  return i;
    80004c0a:	b7e1                	j	80004bd2 <pipewrite+0xea>

0000000080004c0c <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004c0c:	715d                	addi	sp,sp,-80
    80004c0e:	e486                	sd	ra,72(sp)
    80004c10:	e0a2                	sd	s0,64(sp)
    80004c12:	fc26                	sd	s1,56(sp)
    80004c14:	f84a                	sd	s2,48(sp)
    80004c16:	f44e                	sd	s3,40(sp)
    80004c18:	f052                	sd	s4,32(sp)
    80004c1a:	ec56                	sd	s5,24(sp)
    80004c1c:	e85a                	sd	s6,16(sp)
    80004c1e:	0880                	addi	s0,sp,80
    80004c20:	84aa                	mv	s1,a0
    80004c22:	892e                	mv	s2,a1
    80004c24:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004c26:	ffffd097          	auipc	ra,0xffffd
    80004c2a:	e36080e7          	jalr	-458(ra) # 80001a5c <myproc>
    80004c2e:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    80004c30:	8b26                	mv	s6,s1
    80004c32:	8526                	mv	a0,s1
    80004c34:	ffffc097          	auipc	ra,0xffffc
    80004c38:	05a080e7          	jalr	90(ra) # 80000c8e <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004c3c:	2184a703          	lw	a4,536(s1)
    80004c40:	21c4a783          	lw	a5,540(s1)
    if(pr->killed){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004c44:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004c48:	02f71463          	bne	a4,a5,80004c70 <piperead+0x64>
    80004c4c:	2244a783          	lw	a5,548(s1)
    80004c50:	c385                	beqz	a5,80004c70 <piperead+0x64>
    if(pr->killed){
    80004c52:	030a2783          	lw	a5,48(s4)
    80004c56:	ebc1                	bnez	a5,80004ce6 <piperead+0xda>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004c58:	85da                	mv	a1,s6
    80004c5a:	854e                	mv	a0,s3
    80004c5c:	ffffd097          	auipc	ra,0xffffd
    80004c60:	666080e7          	jalr	1638(ra) # 800022c2 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004c64:	2184a703          	lw	a4,536(s1)
    80004c68:	21c4a783          	lw	a5,540(s1)
    80004c6c:	fef700e3          	beq	a4,a5,80004c4c <piperead+0x40>
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004c70:	09505263          	blez	s5,80004cf4 <piperead+0xe8>
    80004c74:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004c76:	5b7d                	li	s6,-1
    if(pi->nread == pi->nwrite)
    80004c78:	2184a783          	lw	a5,536(s1)
    80004c7c:	21c4a703          	lw	a4,540(s1)
    80004c80:	02f70d63          	beq	a4,a5,80004cba <piperead+0xae>
    ch = pi->data[pi->nread++ % PIPESIZE];
    80004c84:	0017871b          	addiw	a4,a5,1
    80004c88:	20e4ac23          	sw	a4,536(s1)
    80004c8c:	1ff7f793          	andi	a5,a5,511
    80004c90:	97a6                	add	a5,a5,s1
    80004c92:	0187c783          	lbu	a5,24(a5)
    80004c96:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004c9a:	4685                	li	a3,1
    80004c9c:	fbf40613          	addi	a2,s0,-65
    80004ca0:	85ca                	mv	a1,s2
    80004ca2:	050a3503          	ld	a0,80(s4)
    80004ca6:	ffffd097          	auipc	ra,0xffffd
    80004caa:	aaa080e7          	jalr	-1366(ra) # 80001750 <copyout>
    80004cae:	01650663          	beq	a0,s6,80004cba <piperead+0xae>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004cb2:	2985                	addiw	s3,s3,1
    80004cb4:	0905                	addi	s2,s2,1
    80004cb6:	fd3a91e3          	bne	s5,s3,80004c78 <piperead+0x6c>
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80004cba:	21c48513          	addi	a0,s1,540
    80004cbe:	ffffd097          	auipc	ra,0xffffd
    80004cc2:	78a080e7          	jalr	1930(ra) # 80002448 <wakeup>
  release(&pi->lock);
    80004cc6:	8526                	mv	a0,s1
    80004cc8:	ffffc097          	auipc	ra,0xffffc
    80004ccc:	07a080e7          	jalr	122(ra) # 80000d42 <release>
  return i;
}
    80004cd0:	854e                	mv	a0,s3
    80004cd2:	60a6                	ld	ra,72(sp)
    80004cd4:	6406                	ld	s0,64(sp)
    80004cd6:	74e2                	ld	s1,56(sp)
    80004cd8:	7942                	ld	s2,48(sp)
    80004cda:	79a2                	ld	s3,40(sp)
    80004cdc:	7a02                	ld	s4,32(sp)
    80004cde:	6ae2                	ld	s5,24(sp)
    80004ce0:	6b42                	ld	s6,16(sp)
    80004ce2:	6161                	addi	sp,sp,80
    80004ce4:	8082                	ret
      release(&pi->lock);
    80004ce6:	8526                	mv	a0,s1
    80004ce8:	ffffc097          	auipc	ra,0xffffc
    80004cec:	05a080e7          	jalr	90(ra) # 80000d42 <release>
      return -1;
    80004cf0:	59fd                	li	s3,-1
    80004cf2:	bff9                	j	80004cd0 <piperead+0xc4>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004cf4:	4981                	li	s3,0
    80004cf6:	b7d1                	j	80004cba <piperead+0xae>

0000000080004cf8 <exec>:

static int loadseg(pde_t *pgdir, uint64 addr, struct inode *ip, uint offset, uint sz);

int
exec(char *path, char **argv)
{
    80004cf8:	df010113          	addi	sp,sp,-528
    80004cfc:	20113423          	sd	ra,520(sp)
    80004d00:	20813023          	sd	s0,512(sp)
    80004d04:	ffa6                	sd	s1,504(sp)
    80004d06:	fbca                	sd	s2,496(sp)
    80004d08:	f7ce                	sd	s3,488(sp)
    80004d0a:	f3d2                	sd	s4,480(sp)
    80004d0c:	efd6                	sd	s5,472(sp)
    80004d0e:	ebda                	sd	s6,464(sp)
    80004d10:	e7de                	sd	s7,456(sp)
    80004d12:	e3e2                	sd	s8,448(sp)
    80004d14:	ff66                	sd	s9,440(sp)
    80004d16:	fb6a                	sd	s10,432(sp)
    80004d18:	f76e                	sd	s11,424(sp)
    80004d1a:	0c00                	addi	s0,sp,528
    80004d1c:	84aa                	mv	s1,a0
    80004d1e:	dea43c23          	sd	a0,-520(s0)
    80004d22:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG+1], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004d26:	ffffd097          	auipc	ra,0xffffd
    80004d2a:	d36080e7          	jalr	-714(ra) # 80001a5c <myproc>
    80004d2e:	892a                	mv	s2,a0

  begin_op();
    80004d30:	fffff097          	auipc	ra,0xfffff
    80004d34:	446080e7          	jalr	1094(ra) # 80004176 <begin_op>

  if((ip = namei(path)) == 0){
    80004d38:	8526                	mv	a0,s1
    80004d3a:	fffff097          	auipc	ra,0xfffff
    80004d3e:	230080e7          	jalr	560(ra) # 80003f6a <namei>
    80004d42:	c92d                	beqz	a0,80004db4 <exec+0xbc>
    80004d44:	84aa                	mv	s1,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004d46:	fffff097          	auipc	ra,0xfffff
    80004d4a:	a74080e7          	jalr	-1420(ra) # 800037ba <ilock>

  // Check ELF header
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004d4e:	04000713          	li	a4,64
    80004d52:	4681                	li	a3,0
    80004d54:	e4840613          	addi	a2,s0,-440
    80004d58:	4581                	li	a1,0
    80004d5a:	8526                	mv	a0,s1
    80004d5c:	fffff097          	auipc	ra,0xfffff
    80004d60:	d12080e7          	jalr	-750(ra) # 80003a6e <readi>
    80004d64:	04000793          	li	a5,64
    80004d68:	00f51a63          	bne	a0,a5,80004d7c <exec+0x84>
    goto bad;
  if(elf.magic != ELF_MAGIC)
    80004d6c:	e4842703          	lw	a4,-440(s0)
    80004d70:	464c47b7          	lui	a5,0x464c4
    80004d74:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004d78:	04f70463          	beq	a4,a5,80004dc0 <exec+0xc8>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80004d7c:	8526                	mv	a0,s1
    80004d7e:	fffff097          	auipc	ra,0xfffff
    80004d82:	c9e080e7          	jalr	-866(ra) # 80003a1c <iunlockput>
    end_op();
    80004d86:	fffff097          	auipc	ra,0xfffff
    80004d8a:	470080e7          	jalr	1136(ra) # 800041f6 <end_op>
  }
  return -1;
    80004d8e:	557d                	li	a0,-1
}
    80004d90:	20813083          	ld	ra,520(sp)
    80004d94:	20013403          	ld	s0,512(sp)
    80004d98:	74fe                	ld	s1,504(sp)
    80004d9a:	795e                	ld	s2,496(sp)
    80004d9c:	79be                	ld	s3,488(sp)
    80004d9e:	7a1e                	ld	s4,480(sp)
    80004da0:	6afe                	ld	s5,472(sp)
    80004da2:	6b5e                	ld	s6,464(sp)
    80004da4:	6bbe                	ld	s7,456(sp)
    80004da6:	6c1e                	ld	s8,448(sp)
    80004da8:	7cfa                	ld	s9,440(sp)
    80004daa:	7d5a                	ld	s10,432(sp)
    80004dac:	7dba                	ld	s11,424(sp)
    80004dae:	21010113          	addi	sp,sp,528
    80004db2:	8082                	ret
    end_op();
    80004db4:	fffff097          	auipc	ra,0xfffff
    80004db8:	442080e7          	jalr	1090(ra) # 800041f6 <end_op>
    return -1;
    80004dbc:	557d                	li	a0,-1
    80004dbe:	bfc9                	j	80004d90 <exec+0x98>
  if((pagetable = proc_pagetable(p)) == 0)
    80004dc0:	854a                	mv	a0,s2
    80004dc2:	ffffd097          	auipc	ra,0xffffd
    80004dc6:	d5e080e7          	jalr	-674(ra) # 80001b20 <proc_pagetable>
    80004dca:	8baa                	mv	s7,a0
    80004dcc:	d945                	beqz	a0,80004d7c <exec+0x84>
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004dce:	e6842983          	lw	s3,-408(s0)
    80004dd2:	e8045783          	lhu	a5,-384(s0)
    80004dd6:	c7ad                	beqz	a5,80004e40 <exec+0x148>
  uint64 argc, sz = 0, sp, ustack[MAXARG+1], stackbase;
    80004dd8:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004dda:	4b01                	li	s6,0
    if(ph.vaddr % PGSIZE != 0)
    80004ddc:	6c85                	lui	s9,0x1
    80004dde:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004de2:	def43823          	sd	a5,-528(s0)
    80004de6:	a42d                	j	80005010 <exec+0x318>
    panic("loadseg: va must be page aligned");

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    80004de8:	00004517          	auipc	a0,0x4
    80004dec:	8f850513          	addi	a0,a0,-1800 # 800086e0 <syscalls+0x2a0>
    80004df0:	ffffb097          	auipc	ra,0xffffb
    80004df4:	758080e7          	jalr	1880(ra) # 80000548 <panic>
    if(sz - i < PGSIZE)
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    80004df8:	8756                	mv	a4,s5
    80004dfa:	012d86bb          	addw	a3,s11,s2
    80004dfe:	4581                	li	a1,0
    80004e00:	8526                	mv	a0,s1
    80004e02:	fffff097          	auipc	ra,0xfffff
    80004e06:	c6c080e7          	jalr	-916(ra) # 80003a6e <readi>
    80004e0a:	2501                	sext.w	a0,a0
    80004e0c:	1aaa9963          	bne	s5,a0,80004fbe <exec+0x2c6>
  for(i = 0; i < sz; i += PGSIZE){
    80004e10:	6785                	lui	a5,0x1
    80004e12:	0127893b          	addw	s2,a5,s2
    80004e16:	77fd                	lui	a5,0xfffff
    80004e18:	01478a3b          	addw	s4,a5,s4
    80004e1c:	1f897163          	bgeu	s2,s8,80004ffe <exec+0x306>
    pa = walkaddr(pagetable, va + i);
    80004e20:	02091593          	slli	a1,s2,0x20
    80004e24:	9181                	srli	a1,a1,0x20
    80004e26:	95ea                	add	a1,a1,s10
    80004e28:	855e                	mv	a0,s7
    80004e2a:	ffffc097          	auipc	ra,0xffffc
    80004e2e:	2f2080e7          	jalr	754(ra) # 8000111c <walkaddr>
    80004e32:	862a                	mv	a2,a0
    if(pa == 0)
    80004e34:	d955                	beqz	a0,80004de8 <exec+0xf0>
      n = PGSIZE;
    80004e36:	8ae6                	mv	s5,s9
    if(sz - i < PGSIZE)
    80004e38:	fd9a70e3          	bgeu	s4,s9,80004df8 <exec+0x100>
      n = sz - i;
    80004e3c:	8ad2                	mv	s5,s4
    80004e3e:	bf6d                	j	80004df8 <exec+0x100>
  uint64 argc, sz = 0, sp, ustack[MAXARG+1], stackbase;
    80004e40:	4901                	li	s2,0
  iunlockput(ip);
    80004e42:	8526                	mv	a0,s1
    80004e44:	fffff097          	auipc	ra,0xfffff
    80004e48:	bd8080e7          	jalr	-1064(ra) # 80003a1c <iunlockput>
  end_op();
    80004e4c:	fffff097          	auipc	ra,0xfffff
    80004e50:	3aa080e7          	jalr	938(ra) # 800041f6 <end_op>
  p = myproc();
    80004e54:	ffffd097          	auipc	ra,0xffffd
    80004e58:	c08080e7          	jalr	-1016(ra) # 80001a5c <myproc>
    80004e5c:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    80004e5e:	04853d03          	ld	s10,72(a0)
  sz = PGROUNDUP(sz);
    80004e62:	6785                	lui	a5,0x1
    80004e64:	17fd                	addi	a5,a5,-1
    80004e66:	993e                	add	s2,s2,a5
    80004e68:	757d                	lui	a0,0xfffff
    80004e6a:	00a977b3          	and	a5,s2,a0
    80004e6e:	e0f43423          	sd	a5,-504(s0)
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE)) == 0)
    80004e72:	6609                	lui	a2,0x2
    80004e74:	963e                	add	a2,a2,a5
    80004e76:	85be                	mv	a1,a5
    80004e78:	855e                	mv	a0,s7
    80004e7a:	ffffc097          	auipc	ra,0xffffc
    80004e7e:	686080e7          	jalr	1670(ra) # 80001500 <uvmalloc>
    80004e82:	8b2a                	mv	s6,a0
  ip = 0;
    80004e84:	4481                	li	s1,0
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE)) == 0)
    80004e86:	12050c63          	beqz	a0,80004fbe <exec+0x2c6>
  uvmclear(pagetable, sz-2*PGSIZE);
    80004e8a:	75f9                	lui	a1,0xffffe
    80004e8c:	95aa                	add	a1,a1,a0
    80004e8e:	855e                	mv	a0,s7
    80004e90:	ffffd097          	auipc	ra,0xffffd
    80004e94:	88e080e7          	jalr	-1906(ra) # 8000171e <uvmclear>
  stackbase = sp - PGSIZE;
    80004e98:	7c7d                	lui	s8,0xfffff
    80004e9a:	9c5a                	add	s8,s8,s6
  for(argc = 0; argv[argc]; argc++) {
    80004e9c:	e0043783          	ld	a5,-512(s0)
    80004ea0:	6388                	ld	a0,0(a5)
    80004ea2:	c535                	beqz	a0,80004f0e <exec+0x216>
    80004ea4:	e8840993          	addi	s3,s0,-376
    80004ea8:	f8840c93          	addi	s9,s0,-120
  sp = sz;
    80004eac:	895a                	mv	s2,s6
    sp -= strlen(argv[argc]) + 1;
    80004eae:	ffffc097          	auipc	ra,0xffffc
    80004eb2:	064080e7          	jalr	100(ra) # 80000f12 <strlen>
    80004eb6:	2505                	addiw	a0,a0,1
    80004eb8:	40a90933          	sub	s2,s2,a0
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004ebc:	ff097913          	andi	s2,s2,-16
    if(sp < stackbase)
    80004ec0:	13896363          	bltu	s2,s8,80004fe6 <exec+0x2ee>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004ec4:	e0043d83          	ld	s11,-512(s0)
    80004ec8:	000dba03          	ld	s4,0(s11)
    80004ecc:	8552                	mv	a0,s4
    80004ece:	ffffc097          	auipc	ra,0xffffc
    80004ed2:	044080e7          	jalr	68(ra) # 80000f12 <strlen>
    80004ed6:	0015069b          	addiw	a3,a0,1
    80004eda:	8652                	mv	a2,s4
    80004edc:	85ca                	mv	a1,s2
    80004ede:	855e                	mv	a0,s7
    80004ee0:	ffffd097          	auipc	ra,0xffffd
    80004ee4:	870080e7          	jalr	-1936(ra) # 80001750 <copyout>
    80004ee8:	10054363          	bltz	a0,80004fee <exec+0x2f6>
    ustack[argc] = sp;
    80004eec:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80004ef0:	0485                	addi	s1,s1,1
    80004ef2:	008d8793          	addi	a5,s11,8
    80004ef6:	e0f43023          	sd	a5,-512(s0)
    80004efa:	008db503          	ld	a0,8(s11)
    80004efe:	c911                	beqz	a0,80004f12 <exec+0x21a>
    if(argc >= MAXARG)
    80004f00:	09a1                	addi	s3,s3,8
    80004f02:	fb3c96e3          	bne	s9,s3,80004eae <exec+0x1b6>
  sz = sz1;
    80004f06:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    80004f0a:	4481                	li	s1,0
    80004f0c:	a84d                	j	80004fbe <exec+0x2c6>
  sp = sz;
    80004f0e:	895a                	mv	s2,s6
  for(argc = 0; argv[argc]; argc++) {
    80004f10:	4481                	li	s1,0
  ustack[argc] = 0;
    80004f12:	00349793          	slli	a5,s1,0x3
    80004f16:	f9040713          	addi	a4,s0,-112
    80004f1a:	97ba                	add	a5,a5,a4
    80004f1c:	ee07bc23          	sd	zero,-264(a5) # ef8 <_entry-0x7ffff108>
  sp -= (argc+1) * sizeof(uint64);
    80004f20:	00148693          	addi	a3,s1,1
    80004f24:	068e                	slli	a3,a3,0x3
    80004f26:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80004f2a:	ff097913          	andi	s2,s2,-16
  if(sp < stackbase)
    80004f2e:	01897663          	bgeu	s2,s8,80004f3a <exec+0x242>
  sz = sz1;
    80004f32:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    80004f36:	4481                	li	s1,0
    80004f38:	a059                	j	80004fbe <exec+0x2c6>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80004f3a:	e8840613          	addi	a2,s0,-376
    80004f3e:	85ca                	mv	a1,s2
    80004f40:	855e                	mv	a0,s7
    80004f42:	ffffd097          	auipc	ra,0xffffd
    80004f46:	80e080e7          	jalr	-2034(ra) # 80001750 <copyout>
    80004f4a:	0a054663          	bltz	a0,80004ff6 <exec+0x2fe>
  p->trapframe->a1 = sp;
    80004f4e:	058ab783          	ld	a5,88(s5)
    80004f52:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    80004f56:	df843783          	ld	a5,-520(s0)
    80004f5a:	0007c703          	lbu	a4,0(a5)
    80004f5e:	cf11                	beqz	a4,80004f7a <exec+0x282>
    80004f60:	0785                	addi	a5,a5,1
    if(*s == '/')
    80004f62:	02f00693          	li	a3,47
    80004f66:	a029                	j	80004f70 <exec+0x278>
  for(last=s=path; *s; s++)
    80004f68:	0785                	addi	a5,a5,1
    80004f6a:	fff7c703          	lbu	a4,-1(a5)
    80004f6e:	c711                	beqz	a4,80004f7a <exec+0x282>
    if(*s == '/')
    80004f70:	fed71ce3          	bne	a4,a3,80004f68 <exec+0x270>
      last = s+1;
    80004f74:	def43c23          	sd	a5,-520(s0)
    80004f78:	bfc5                	j	80004f68 <exec+0x270>
  safestrcpy(p->name, last, sizeof(p->name));
    80004f7a:	4641                	li	a2,16
    80004f7c:	df843583          	ld	a1,-520(s0)
    80004f80:	158a8513          	addi	a0,s5,344
    80004f84:	ffffc097          	auipc	ra,0xffffc
    80004f88:	f5c080e7          	jalr	-164(ra) # 80000ee0 <safestrcpy>
  oldpagetable = p->pagetable;
    80004f8c:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    80004f90:	057ab823          	sd	s7,80(s5)
  p->sz = sz;
    80004f94:	056ab423          	sd	s6,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    80004f98:	058ab783          	ld	a5,88(s5)
    80004f9c:	e6043703          	ld	a4,-416(s0)
    80004fa0:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80004fa2:	058ab783          	ld	a5,88(s5)
    80004fa6:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004faa:	85ea                	mv	a1,s10
    80004fac:	ffffd097          	auipc	ra,0xffffd
    80004fb0:	c10080e7          	jalr	-1008(ra) # 80001bbc <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004fb4:	0004851b          	sext.w	a0,s1
    80004fb8:	bbe1                	j	80004d90 <exec+0x98>
    80004fba:	e1243423          	sd	s2,-504(s0)
    proc_freepagetable(pagetable, sz);
    80004fbe:	e0843583          	ld	a1,-504(s0)
    80004fc2:	855e                	mv	a0,s7
    80004fc4:	ffffd097          	auipc	ra,0xffffd
    80004fc8:	bf8080e7          	jalr	-1032(ra) # 80001bbc <proc_freepagetable>
  if(ip){
    80004fcc:	da0498e3          	bnez	s1,80004d7c <exec+0x84>
  return -1;
    80004fd0:	557d                	li	a0,-1
    80004fd2:	bb7d                	j	80004d90 <exec+0x98>
    80004fd4:	e1243423          	sd	s2,-504(s0)
    80004fd8:	b7dd                	j	80004fbe <exec+0x2c6>
    80004fda:	e1243423          	sd	s2,-504(s0)
    80004fde:	b7c5                	j	80004fbe <exec+0x2c6>
    80004fe0:	e1243423          	sd	s2,-504(s0)
    80004fe4:	bfe9                	j	80004fbe <exec+0x2c6>
  sz = sz1;
    80004fe6:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    80004fea:	4481                	li	s1,0
    80004fec:	bfc9                	j	80004fbe <exec+0x2c6>
  sz = sz1;
    80004fee:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    80004ff2:	4481                	li	s1,0
    80004ff4:	b7e9                	j	80004fbe <exec+0x2c6>
  sz = sz1;
    80004ff6:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    80004ffa:	4481                	li	s1,0
    80004ffc:	b7c9                	j	80004fbe <exec+0x2c6>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz)) == 0)
    80004ffe:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80005002:	2b05                	addiw	s6,s6,1
    80005004:	0389899b          	addiw	s3,s3,56
    80005008:	e8045783          	lhu	a5,-384(s0)
    8000500c:	e2fb5be3          	bge	s6,a5,80004e42 <exec+0x14a>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80005010:	2981                	sext.w	s3,s3
    80005012:	03800713          	li	a4,56
    80005016:	86ce                	mv	a3,s3
    80005018:	e1040613          	addi	a2,s0,-496
    8000501c:	4581                	li	a1,0
    8000501e:	8526                	mv	a0,s1
    80005020:	fffff097          	auipc	ra,0xfffff
    80005024:	a4e080e7          	jalr	-1458(ra) # 80003a6e <readi>
    80005028:	03800793          	li	a5,56
    8000502c:	f8f517e3          	bne	a0,a5,80004fba <exec+0x2c2>
    if(ph.type != ELF_PROG_LOAD)
    80005030:	e1042783          	lw	a5,-496(s0)
    80005034:	4705                	li	a4,1
    80005036:	fce796e3          	bne	a5,a4,80005002 <exec+0x30a>
    if(ph.memsz < ph.filesz)
    8000503a:	e3843603          	ld	a2,-456(s0)
    8000503e:	e3043783          	ld	a5,-464(s0)
    80005042:	f8f669e3          	bltu	a2,a5,80004fd4 <exec+0x2dc>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80005046:	e2043783          	ld	a5,-480(s0)
    8000504a:	963e                	add	a2,a2,a5
    8000504c:	f8f667e3          	bltu	a2,a5,80004fda <exec+0x2e2>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz)) == 0)
    80005050:	85ca                	mv	a1,s2
    80005052:	855e                	mv	a0,s7
    80005054:	ffffc097          	auipc	ra,0xffffc
    80005058:	4ac080e7          	jalr	1196(ra) # 80001500 <uvmalloc>
    8000505c:	e0a43423          	sd	a0,-504(s0)
    80005060:	d141                	beqz	a0,80004fe0 <exec+0x2e8>
    if(ph.vaddr % PGSIZE != 0)
    80005062:	e2043d03          	ld	s10,-480(s0)
    80005066:	df043783          	ld	a5,-528(s0)
    8000506a:	00fd77b3          	and	a5,s10,a5
    8000506e:	fba1                	bnez	a5,80004fbe <exec+0x2c6>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80005070:	e1842d83          	lw	s11,-488(s0)
    80005074:	e3042c03          	lw	s8,-464(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80005078:	f80c03e3          	beqz	s8,80004ffe <exec+0x306>
    8000507c:	8a62                	mv	s4,s8
    8000507e:	4901                	li	s2,0
    80005080:	b345                	j	80004e20 <exec+0x128>

0000000080005082 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80005082:	7179                	addi	sp,sp,-48
    80005084:	f406                	sd	ra,40(sp)
    80005086:	f022                	sd	s0,32(sp)
    80005088:	ec26                	sd	s1,24(sp)
    8000508a:	e84a                	sd	s2,16(sp)
    8000508c:	1800                	addi	s0,sp,48
    8000508e:	892e                	mv	s2,a1
    80005090:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  if(argint(n, &fd) < 0)
    80005092:	fdc40593          	addi	a1,s0,-36
    80005096:	ffffe097          	auipc	ra,0xffffe
    8000509a:	b1e080e7          	jalr	-1250(ra) # 80002bb4 <argint>
    8000509e:	04054063          	bltz	a0,800050de <argfd+0x5c>
    return -1;
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    800050a2:	fdc42703          	lw	a4,-36(s0)
    800050a6:	47bd                	li	a5,15
    800050a8:	02e7ed63          	bltu	a5,a4,800050e2 <argfd+0x60>
    800050ac:	ffffd097          	auipc	ra,0xffffd
    800050b0:	9b0080e7          	jalr	-1616(ra) # 80001a5c <myproc>
    800050b4:	fdc42703          	lw	a4,-36(s0)
    800050b8:	01a70793          	addi	a5,a4,26
    800050bc:	078e                	slli	a5,a5,0x3
    800050be:	953e                	add	a0,a0,a5
    800050c0:	611c                	ld	a5,0(a0)
    800050c2:	c395                	beqz	a5,800050e6 <argfd+0x64>
    return -1;
  if(pfd)
    800050c4:	00090463          	beqz	s2,800050cc <argfd+0x4a>
    *pfd = fd;
    800050c8:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    800050cc:	4501                	li	a0,0
  if(pf)
    800050ce:	c091                	beqz	s1,800050d2 <argfd+0x50>
    *pf = f;
    800050d0:	e09c                	sd	a5,0(s1)
}
    800050d2:	70a2                	ld	ra,40(sp)
    800050d4:	7402                	ld	s0,32(sp)
    800050d6:	64e2                	ld	s1,24(sp)
    800050d8:	6942                	ld	s2,16(sp)
    800050da:	6145                	addi	sp,sp,48
    800050dc:	8082                	ret
    return -1;
    800050de:	557d                	li	a0,-1
    800050e0:	bfcd                	j	800050d2 <argfd+0x50>
    return -1;
    800050e2:	557d                	li	a0,-1
    800050e4:	b7fd                	j	800050d2 <argfd+0x50>
    800050e6:	557d                	li	a0,-1
    800050e8:	b7ed                	j	800050d2 <argfd+0x50>

00000000800050ea <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    800050ea:	1101                	addi	sp,sp,-32
    800050ec:	ec06                	sd	ra,24(sp)
    800050ee:	e822                	sd	s0,16(sp)
    800050f0:	e426                	sd	s1,8(sp)
    800050f2:	1000                	addi	s0,sp,32
    800050f4:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    800050f6:	ffffd097          	auipc	ra,0xffffd
    800050fa:	966080e7          	jalr	-1690(ra) # 80001a5c <myproc>
    800050fe:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80005100:	0d050793          	addi	a5,a0,208 # fffffffffffff0d0 <end+0xffffffff7ffd80d0>
    80005104:	4501                	li	a0,0
    80005106:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80005108:	6398                	ld	a4,0(a5)
    8000510a:	cb19                	beqz	a4,80005120 <fdalloc+0x36>
  for(fd = 0; fd < NOFILE; fd++){
    8000510c:	2505                	addiw	a0,a0,1
    8000510e:	07a1                	addi	a5,a5,8
    80005110:	fed51ce3          	bne	a0,a3,80005108 <fdalloc+0x1e>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80005114:	557d                	li	a0,-1
}
    80005116:	60e2                	ld	ra,24(sp)
    80005118:	6442                	ld	s0,16(sp)
    8000511a:	64a2                	ld	s1,8(sp)
    8000511c:	6105                	addi	sp,sp,32
    8000511e:	8082                	ret
      p->ofile[fd] = f;
    80005120:	01a50793          	addi	a5,a0,26
    80005124:	078e                	slli	a5,a5,0x3
    80005126:	963e                	add	a2,a2,a5
    80005128:	e204                	sd	s1,0(a2)
      return fd;
    8000512a:	b7f5                	j	80005116 <fdalloc+0x2c>

000000008000512c <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    8000512c:	715d                	addi	sp,sp,-80
    8000512e:	e486                	sd	ra,72(sp)
    80005130:	e0a2                	sd	s0,64(sp)
    80005132:	fc26                	sd	s1,56(sp)
    80005134:	f84a                	sd	s2,48(sp)
    80005136:	f44e                	sd	s3,40(sp)
    80005138:	f052                	sd	s4,32(sp)
    8000513a:	ec56                	sd	s5,24(sp)
    8000513c:	0880                	addi	s0,sp,80
    8000513e:	89ae                	mv	s3,a1
    80005140:	8ab2                	mv	s5,a2
    80005142:	8a36                	mv	s4,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80005144:	fb040593          	addi	a1,s0,-80
    80005148:	fffff097          	auipc	ra,0xfffff
    8000514c:	e40080e7          	jalr	-448(ra) # 80003f88 <nameiparent>
    80005150:	892a                	mv	s2,a0
    80005152:	12050f63          	beqz	a0,80005290 <create+0x164>
    return 0;

  ilock(dp);
    80005156:	ffffe097          	auipc	ra,0xffffe
    8000515a:	664080e7          	jalr	1636(ra) # 800037ba <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    8000515e:	4601                	li	a2,0
    80005160:	fb040593          	addi	a1,s0,-80
    80005164:	854a                	mv	a0,s2
    80005166:	fffff097          	auipc	ra,0xfffff
    8000516a:	b32080e7          	jalr	-1230(ra) # 80003c98 <dirlookup>
    8000516e:	84aa                	mv	s1,a0
    80005170:	c921                	beqz	a0,800051c0 <create+0x94>
    iunlockput(dp);
    80005172:	854a                	mv	a0,s2
    80005174:	fffff097          	auipc	ra,0xfffff
    80005178:	8a8080e7          	jalr	-1880(ra) # 80003a1c <iunlockput>
    ilock(ip);
    8000517c:	8526                	mv	a0,s1
    8000517e:	ffffe097          	auipc	ra,0xffffe
    80005182:	63c080e7          	jalr	1596(ra) # 800037ba <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80005186:	2981                	sext.w	s3,s3
    80005188:	4789                	li	a5,2
    8000518a:	02f99463          	bne	s3,a5,800051b2 <create+0x86>
    8000518e:	0444d783          	lhu	a5,68(s1)
    80005192:	37f9                	addiw	a5,a5,-2
    80005194:	17c2                	slli	a5,a5,0x30
    80005196:	93c1                	srli	a5,a5,0x30
    80005198:	4705                	li	a4,1
    8000519a:	00f76c63          	bltu	a4,a5,800051b2 <create+0x86>
    panic("create: dirlink");

  iunlockput(dp);

  return ip;
}
    8000519e:	8526                	mv	a0,s1
    800051a0:	60a6                	ld	ra,72(sp)
    800051a2:	6406                	ld	s0,64(sp)
    800051a4:	74e2                	ld	s1,56(sp)
    800051a6:	7942                	ld	s2,48(sp)
    800051a8:	79a2                	ld	s3,40(sp)
    800051aa:	7a02                	ld	s4,32(sp)
    800051ac:	6ae2                	ld	s5,24(sp)
    800051ae:	6161                	addi	sp,sp,80
    800051b0:	8082                	ret
    iunlockput(ip);
    800051b2:	8526                	mv	a0,s1
    800051b4:	fffff097          	auipc	ra,0xfffff
    800051b8:	868080e7          	jalr	-1944(ra) # 80003a1c <iunlockput>
    return 0;
    800051bc:	4481                	li	s1,0
    800051be:	b7c5                	j	8000519e <create+0x72>
  if((ip = ialloc(dp->dev, type)) == 0)
    800051c0:	85ce                	mv	a1,s3
    800051c2:	00092503          	lw	a0,0(s2)
    800051c6:	ffffe097          	auipc	ra,0xffffe
    800051ca:	45c080e7          	jalr	1116(ra) # 80003622 <ialloc>
    800051ce:	84aa                	mv	s1,a0
    800051d0:	c529                	beqz	a0,8000521a <create+0xee>
  ilock(ip);
    800051d2:	ffffe097          	auipc	ra,0xffffe
    800051d6:	5e8080e7          	jalr	1512(ra) # 800037ba <ilock>
  ip->major = major;
    800051da:	05549323          	sh	s5,70(s1)
  ip->minor = minor;
    800051de:	05449423          	sh	s4,72(s1)
  ip->nlink = 1;
    800051e2:	4785                	li	a5,1
    800051e4:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800051e8:	8526                	mv	a0,s1
    800051ea:	ffffe097          	auipc	ra,0xffffe
    800051ee:	506080e7          	jalr	1286(ra) # 800036f0 <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    800051f2:	2981                	sext.w	s3,s3
    800051f4:	4785                	li	a5,1
    800051f6:	02f98a63          	beq	s3,a5,8000522a <create+0xfe>
  if(dirlink(dp, name, ip->inum) < 0)
    800051fa:	40d0                	lw	a2,4(s1)
    800051fc:	fb040593          	addi	a1,s0,-80
    80005200:	854a                	mv	a0,s2
    80005202:	fffff097          	auipc	ra,0xfffff
    80005206:	ca6080e7          	jalr	-858(ra) # 80003ea8 <dirlink>
    8000520a:	06054b63          	bltz	a0,80005280 <create+0x154>
  iunlockput(dp);
    8000520e:	854a                	mv	a0,s2
    80005210:	fffff097          	auipc	ra,0xfffff
    80005214:	80c080e7          	jalr	-2036(ra) # 80003a1c <iunlockput>
  return ip;
    80005218:	b759                	j	8000519e <create+0x72>
    panic("create: ialloc");
    8000521a:	00003517          	auipc	a0,0x3
    8000521e:	4e650513          	addi	a0,a0,1254 # 80008700 <syscalls+0x2c0>
    80005222:	ffffb097          	auipc	ra,0xffffb
    80005226:	326080e7          	jalr	806(ra) # 80000548 <panic>
    dp->nlink++;  // for ".."
    8000522a:	04a95783          	lhu	a5,74(s2)
    8000522e:	2785                	addiw	a5,a5,1
    80005230:	04f91523          	sh	a5,74(s2)
    iupdate(dp);
    80005234:	854a                	mv	a0,s2
    80005236:	ffffe097          	auipc	ra,0xffffe
    8000523a:	4ba080e7          	jalr	1210(ra) # 800036f0 <iupdate>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    8000523e:	40d0                	lw	a2,4(s1)
    80005240:	00003597          	auipc	a1,0x3
    80005244:	4d058593          	addi	a1,a1,1232 # 80008710 <syscalls+0x2d0>
    80005248:	8526                	mv	a0,s1
    8000524a:	fffff097          	auipc	ra,0xfffff
    8000524e:	c5e080e7          	jalr	-930(ra) # 80003ea8 <dirlink>
    80005252:	00054f63          	bltz	a0,80005270 <create+0x144>
    80005256:	00492603          	lw	a2,4(s2)
    8000525a:	00003597          	auipc	a1,0x3
    8000525e:	4be58593          	addi	a1,a1,1214 # 80008718 <syscalls+0x2d8>
    80005262:	8526                	mv	a0,s1
    80005264:	fffff097          	auipc	ra,0xfffff
    80005268:	c44080e7          	jalr	-956(ra) # 80003ea8 <dirlink>
    8000526c:	f80557e3          	bgez	a0,800051fa <create+0xce>
      panic("create dots");
    80005270:	00003517          	auipc	a0,0x3
    80005274:	4b050513          	addi	a0,a0,1200 # 80008720 <syscalls+0x2e0>
    80005278:	ffffb097          	auipc	ra,0xffffb
    8000527c:	2d0080e7          	jalr	720(ra) # 80000548 <panic>
    panic("create: dirlink");
    80005280:	00003517          	auipc	a0,0x3
    80005284:	4b050513          	addi	a0,a0,1200 # 80008730 <syscalls+0x2f0>
    80005288:	ffffb097          	auipc	ra,0xffffb
    8000528c:	2c0080e7          	jalr	704(ra) # 80000548 <panic>
    return 0;
    80005290:	84aa                	mv	s1,a0
    80005292:	b731                	j	8000519e <create+0x72>

0000000080005294 <sys_dup>:
{
    80005294:	7179                	addi	sp,sp,-48
    80005296:	f406                	sd	ra,40(sp)
    80005298:	f022                	sd	s0,32(sp)
    8000529a:	ec26                	sd	s1,24(sp)
    8000529c:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    8000529e:	fd840613          	addi	a2,s0,-40
    800052a2:	4581                	li	a1,0
    800052a4:	4501                	li	a0,0
    800052a6:	00000097          	auipc	ra,0x0
    800052aa:	ddc080e7          	jalr	-548(ra) # 80005082 <argfd>
    return -1;
    800052ae:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    800052b0:	02054363          	bltz	a0,800052d6 <sys_dup+0x42>
  if((fd=fdalloc(f)) < 0)
    800052b4:	fd843503          	ld	a0,-40(s0)
    800052b8:	00000097          	auipc	ra,0x0
    800052bc:	e32080e7          	jalr	-462(ra) # 800050ea <fdalloc>
    800052c0:	84aa                	mv	s1,a0
    return -1;
    800052c2:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    800052c4:	00054963          	bltz	a0,800052d6 <sys_dup+0x42>
  filedup(f);
    800052c8:	fd843503          	ld	a0,-40(s0)
    800052cc:	fffff097          	auipc	ra,0xfffff
    800052d0:	32a080e7          	jalr	810(ra) # 800045f6 <filedup>
  return fd;
    800052d4:	87a6                	mv	a5,s1
}
    800052d6:	853e                	mv	a0,a5
    800052d8:	70a2                	ld	ra,40(sp)
    800052da:	7402                	ld	s0,32(sp)
    800052dc:	64e2                	ld	s1,24(sp)
    800052de:	6145                	addi	sp,sp,48
    800052e0:	8082                	ret

00000000800052e2 <sys_read>:
{
    800052e2:	7179                	addi	sp,sp,-48
    800052e4:	f406                	sd	ra,40(sp)
    800052e6:	f022                	sd	s0,32(sp)
    800052e8:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800052ea:	fe840613          	addi	a2,s0,-24
    800052ee:	4581                	li	a1,0
    800052f0:	4501                	li	a0,0
    800052f2:	00000097          	auipc	ra,0x0
    800052f6:	d90080e7          	jalr	-624(ra) # 80005082 <argfd>
    return -1;
    800052fa:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800052fc:	04054163          	bltz	a0,8000533e <sys_read+0x5c>
    80005300:	fe440593          	addi	a1,s0,-28
    80005304:	4509                	li	a0,2
    80005306:	ffffe097          	auipc	ra,0xffffe
    8000530a:	8ae080e7          	jalr	-1874(ra) # 80002bb4 <argint>
    return -1;
    8000530e:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80005310:	02054763          	bltz	a0,8000533e <sys_read+0x5c>
    80005314:	fd840593          	addi	a1,s0,-40
    80005318:	4505                	li	a0,1
    8000531a:	ffffe097          	auipc	ra,0xffffe
    8000531e:	8bc080e7          	jalr	-1860(ra) # 80002bd6 <argaddr>
    return -1;
    80005322:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80005324:	00054d63          	bltz	a0,8000533e <sys_read+0x5c>
  return fileread(f, p, n);
    80005328:	fe442603          	lw	a2,-28(s0)
    8000532c:	fd843583          	ld	a1,-40(s0)
    80005330:	fe843503          	ld	a0,-24(s0)
    80005334:	fffff097          	auipc	ra,0xfffff
    80005338:	44e080e7          	jalr	1102(ra) # 80004782 <fileread>
    8000533c:	87aa                	mv	a5,a0
}
    8000533e:	853e                	mv	a0,a5
    80005340:	70a2                	ld	ra,40(sp)
    80005342:	7402                	ld	s0,32(sp)
    80005344:	6145                	addi	sp,sp,48
    80005346:	8082                	ret

0000000080005348 <sys_write>:
{
    80005348:	7179                	addi	sp,sp,-48
    8000534a:	f406                	sd	ra,40(sp)
    8000534c:	f022                	sd	s0,32(sp)
    8000534e:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80005350:	fe840613          	addi	a2,s0,-24
    80005354:	4581                	li	a1,0
    80005356:	4501                	li	a0,0
    80005358:	00000097          	auipc	ra,0x0
    8000535c:	d2a080e7          	jalr	-726(ra) # 80005082 <argfd>
    return -1;
    80005360:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80005362:	04054163          	bltz	a0,800053a4 <sys_write+0x5c>
    80005366:	fe440593          	addi	a1,s0,-28
    8000536a:	4509                	li	a0,2
    8000536c:	ffffe097          	auipc	ra,0xffffe
    80005370:	848080e7          	jalr	-1976(ra) # 80002bb4 <argint>
    return -1;
    80005374:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80005376:	02054763          	bltz	a0,800053a4 <sys_write+0x5c>
    8000537a:	fd840593          	addi	a1,s0,-40
    8000537e:	4505                	li	a0,1
    80005380:	ffffe097          	auipc	ra,0xffffe
    80005384:	856080e7          	jalr	-1962(ra) # 80002bd6 <argaddr>
    return -1;
    80005388:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    8000538a:	00054d63          	bltz	a0,800053a4 <sys_write+0x5c>
  return filewrite(f, p, n);
    8000538e:	fe442603          	lw	a2,-28(s0)
    80005392:	fd843583          	ld	a1,-40(s0)
    80005396:	fe843503          	ld	a0,-24(s0)
    8000539a:	fffff097          	auipc	ra,0xfffff
    8000539e:	4aa080e7          	jalr	1194(ra) # 80004844 <filewrite>
    800053a2:	87aa                	mv	a5,a0
}
    800053a4:	853e                	mv	a0,a5
    800053a6:	70a2                	ld	ra,40(sp)
    800053a8:	7402                	ld	s0,32(sp)
    800053aa:	6145                	addi	sp,sp,48
    800053ac:	8082                	ret

00000000800053ae <sys_close>:
{
    800053ae:	1101                	addi	sp,sp,-32
    800053b0:	ec06                	sd	ra,24(sp)
    800053b2:	e822                	sd	s0,16(sp)
    800053b4:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    800053b6:	fe040613          	addi	a2,s0,-32
    800053ba:	fec40593          	addi	a1,s0,-20
    800053be:	4501                	li	a0,0
    800053c0:	00000097          	auipc	ra,0x0
    800053c4:	cc2080e7          	jalr	-830(ra) # 80005082 <argfd>
    return -1;
    800053c8:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    800053ca:	02054463          	bltz	a0,800053f2 <sys_close+0x44>
  myproc()->ofile[fd] = 0;
    800053ce:	ffffc097          	auipc	ra,0xffffc
    800053d2:	68e080e7          	jalr	1678(ra) # 80001a5c <myproc>
    800053d6:	fec42783          	lw	a5,-20(s0)
    800053da:	07e9                	addi	a5,a5,26
    800053dc:	078e                	slli	a5,a5,0x3
    800053de:	97aa                	add	a5,a5,a0
    800053e0:	0007b023          	sd	zero,0(a5)
  fileclose(f);
    800053e4:	fe043503          	ld	a0,-32(s0)
    800053e8:	fffff097          	auipc	ra,0xfffff
    800053ec:	260080e7          	jalr	608(ra) # 80004648 <fileclose>
  return 0;
    800053f0:	4781                	li	a5,0
}
    800053f2:	853e                	mv	a0,a5
    800053f4:	60e2                	ld	ra,24(sp)
    800053f6:	6442                	ld	s0,16(sp)
    800053f8:	6105                	addi	sp,sp,32
    800053fa:	8082                	ret

00000000800053fc <sys_fstat>:
{
    800053fc:	1101                	addi	sp,sp,-32
    800053fe:	ec06                	sd	ra,24(sp)
    80005400:	e822                	sd	s0,16(sp)
    80005402:	1000                	addi	s0,sp,32
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    80005404:	fe840613          	addi	a2,s0,-24
    80005408:	4581                	li	a1,0
    8000540a:	4501                	li	a0,0
    8000540c:	00000097          	auipc	ra,0x0
    80005410:	c76080e7          	jalr	-906(ra) # 80005082 <argfd>
    return -1;
    80005414:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    80005416:	02054563          	bltz	a0,80005440 <sys_fstat+0x44>
    8000541a:	fe040593          	addi	a1,s0,-32
    8000541e:	4505                	li	a0,1
    80005420:	ffffd097          	auipc	ra,0xffffd
    80005424:	7b6080e7          	jalr	1974(ra) # 80002bd6 <argaddr>
    return -1;
    80005428:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    8000542a:	00054b63          	bltz	a0,80005440 <sys_fstat+0x44>
  return filestat(f, st);
    8000542e:	fe043583          	ld	a1,-32(s0)
    80005432:	fe843503          	ld	a0,-24(s0)
    80005436:	fffff097          	auipc	ra,0xfffff
    8000543a:	2da080e7          	jalr	730(ra) # 80004710 <filestat>
    8000543e:	87aa                	mv	a5,a0
}
    80005440:	853e                	mv	a0,a5
    80005442:	60e2                	ld	ra,24(sp)
    80005444:	6442                	ld	s0,16(sp)
    80005446:	6105                	addi	sp,sp,32
    80005448:	8082                	ret

000000008000544a <sys_link>:
{
    8000544a:	7169                	addi	sp,sp,-304
    8000544c:	f606                	sd	ra,296(sp)
    8000544e:	f222                	sd	s0,288(sp)
    80005450:	ee26                	sd	s1,280(sp)
    80005452:	ea4a                	sd	s2,272(sp)
    80005454:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005456:	08000613          	li	a2,128
    8000545a:	ed040593          	addi	a1,s0,-304
    8000545e:	4501                	li	a0,0
    80005460:	ffffd097          	auipc	ra,0xffffd
    80005464:	798080e7          	jalr	1944(ra) # 80002bf8 <argstr>
    return -1;
    80005468:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000546a:	10054e63          	bltz	a0,80005586 <sys_link+0x13c>
    8000546e:	08000613          	li	a2,128
    80005472:	f5040593          	addi	a1,s0,-176
    80005476:	4505                	li	a0,1
    80005478:	ffffd097          	auipc	ra,0xffffd
    8000547c:	780080e7          	jalr	1920(ra) # 80002bf8 <argstr>
    return -1;
    80005480:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005482:	10054263          	bltz	a0,80005586 <sys_link+0x13c>
  begin_op();
    80005486:	fffff097          	auipc	ra,0xfffff
    8000548a:	cf0080e7          	jalr	-784(ra) # 80004176 <begin_op>
  if((ip = namei(old)) == 0){
    8000548e:	ed040513          	addi	a0,s0,-304
    80005492:	fffff097          	auipc	ra,0xfffff
    80005496:	ad8080e7          	jalr	-1320(ra) # 80003f6a <namei>
    8000549a:	84aa                	mv	s1,a0
    8000549c:	c551                	beqz	a0,80005528 <sys_link+0xde>
  ilock(ip);
    8000549e:	ffffe097          	auipc	ra,0xffffe
    800054a2:	31c080e7          	jalr	796(ra) # 800037ba <ilock>
  if(ip->type == T_DIR){
    800054a6:	04449703          	lh	a4,68(s1)
    800054aa:	4785                	li	a5,1
    800054ac:	08f70463          	beq	a4,a5,80005534 <sys_link+0xea>
  ip->nlink++;
    800054b0:	04a4d783          	lhu	a5,74(s1)
    800054b4:	2785                	addiw	a5,a5,1
    800054b6:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800054ba:	8526                	mv	a0,s1
    800054bc:	ffffe097          	auipc	ra,0xffffe
    800054c0:	234080e7          	jalr	564(ra) # 800036f0 <iupdate>
  iunlock(ip);
    800054c4:	8526                	mv	a0,s1
    800054c6:	ffffe097          	auipc	ra,0xffffe
    800054ca:	3b6080e7          	jalr	950(ra) # 8000387c <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    800054ce:	fd040593          	addi	a1,s0,-48
    800054d2:	f5040513          	addi	a0,s0,-176
    800054d6:	fffff097          	auipc	ra,0xfffff
    800054da:	ab2080e7          	jalr	-1358(ra) # 80003f88 <nameiparent>
    800054de:	892a                	mv	s2,a0
    800054e0:	c935                	beqz	a0,80005554 <sys_link+0x10a>
  ilock(dp);
    800054e2:	ffffe097          	auipc	ra,0xffffe
    800054e6:	2d8080e7          	jalr	728(ra) # 800037ba <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    800054ea:	00092703          	lw	a4,0(s2)
    800054ee:	409c                	lw	a5,0(s1)
    800054f0:	04f71d63          	bne	a4,a5,8000554a <sys_link+0x100>
    800054f4:	40d0                	lw	a2,4(s1)
    800054f6:	fd040593          	addi	a1,s0,-48
    800054fa:	854a                	mv	a0,s2
    800054fc:	fffff097          	auipc	ra,0xfffff
    80005500:	9ac080e7          	jalr	-1620(ra) # 80003ea8 <dirlink>
    80005504:	04054363          	bltz	a0,8000554a <sys_link+0x100>
  iunlockput(dp);
    80005508:	854a                	mv	a0,s2
    8000550a:	ffffe097          	auipc	ra,0xffffe
    8000550e:	512080e7          	jalr	1298(ra) # 80003a1c <iunlockput>
  iput(ip);
    80005512:	8526                	mv	a0,s1
    80005514:	ffffe097          	auipc	ra,0xffffe
    80005518:	460080e7          	jalr	1120(ra) # 80003974 <iput>
  end_op();
    8000551c:	fffff097          	auipc	ra,0xfffff
    80005520:	cda080e7          	jalr	-806(ra) # 800041f6 <end_op>
  return 0;
    80005524:	4781                	li	a5,0
    80005526:	a085                	j	80005586 <sys_link+0x13c>
    end_op();
    80005528:	fffff097          	auipc	ra,0xfffff
    8000552c:	cce080e7          	jalr	-818(ra) # 800041f6 <end_op>
    return -1;
    80005530:	57fd                	li	a5,-1
    80005532:	a891                	j	80005586 <sys_link+0x13c>
    iunlockput(ip);
    80005534:	8526                	mv	a0,s1
    80005536:	ffffe097          	auipc	ra,0xffffe
    8000553a:	4e6080e7          	jalr	1254(ra) # 80003a1c <iunlockput>
    end_op();
    8000553e:	fffff097          	auipc	ra,0xfffff
    80005542:	cb8080e7          	jalr	-840(ra) # 800041f6 <end_op>
    return -1;
    80005546:	57fd                	li	a5,-1
    80005548:	a83d                	j	80005586 <sys_link+0x13c>
    iunlockput(dp);
    8000554a:	854a                	mv	a0,s2
    8000554c:	ffffe097          	auipc	ra,0xffffe
    80005550:	4d0080e7          	jalr	1232(ra) # 80003a1c <iunlockput>
  ilock(ip);
    80005554:	8526                	mv	a0,s1
    80005556:	ffffe097          	auipc	ra,0xffffe
    8000555a:	264080e7          	jalr	612(ra) # 800037ba <ilock>
  ip->nlink--;
    8000555e:	04a4d783          	lhu	a5,74(s1)
    80005562:	37fd                	addiw	a5,a5,-1
    80005564:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005568:	8526                	mv	a0,s1
    8000556a:	ffffe097          	auipc	ra,0xffffe
    8000556e:	186080e7          	jalr	390(ra) # 800036f0 <iupdate>
  iunlockput(ip);
    80005572:	8526                	mv	a0,s1
    80005574:	ffffe097          	auipc	ra,0xffffe
    80005578:	4a8080e7          	jalr	1192(ra) # 80003a1c <iunlockput>
  end_op();
    8000557c:	fffff097          	auipc	ra,0xfffff
    80005580:	c7a080e7          	jalr	-902(ra) # 800041f6 <end_op>
  return -1;
    80005584:	57fd                	li	a5,-1
}
    80005586:	853e                	mv	a0,a5
    80005588:	70b2                	ld	ra,296(sp)
    8000558a:	7412                	ld	s0,288(sp)
    8000558c:	64f2                	ld	s1,280(sp)
    8000558e:	6952                	ld	s2,272(sp)
    80005590:	6155                	addi	sp,sp,304
    80005592:	8082                	ret

0000000080005594 <sys_unlink>:
{
    80005594:	7151                	addi	sp,sp,-240
    80005596:	f586                	sd	ra,232(sp)
    80005598:	f1a2                	sd	s0,224(sp)
    8000559a:	eda6                	sd	s1,216(sp)
    8000559c:	e9ca                	sd	s2,208(sp)
    8000559e:	e5ce                	sd	s3,200(sp)
    800055a0:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    800055a2:	08000613          	li	a2,128
    800055a6:	f3040593          	addi	a1,s0,-208
    800055aa:	4501                	li	a0,0
    800055ac:	ffffd097          	auipc	ra,0xffffd
    800055b0:	64c080e7          	jalr	1612(ra) # 80002bf8 <argstr>
    800055b4:	18054163          	bltz	a0,80005736 <sys_unlink+0x1a2>
  begin_op();
    800055b8:	fffff097          	auipc	ra,0xfffff
    800055bc:	bbe080e7          	jalr	-1090(ra) # 80004176 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    800055c0:	fb040593          	addi	a1,s0,-80
    800055c4:	f3040513          	addi	a0,s0,-208
    800055c8:	fffff097          	auipc	ra,0xfffff
    800055cc:	9c0080e7          	jalr	-1600(ra) # 80003f88 <nameiparent>
    800055d0:	84aa                	mv	s1,a0
    800055d2:	c979                	beqz	a0,800056a8 <sys_unlink+0x114>
  ilock(dp);
    800055d4:	ffffe097          	auipc	ra,0xffffe
    800055d8:	1e6080e7          	jalr	486(ra) # 800037ba <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    800055dc:	00003597          	auipc	a1,0x3
    800055e0:	13458593          	addi	a1,a1,308 # 80008710 <syscalls+0x2d0>
    800055e4:	fb040513          	addi	a0,s0,-80
    800055e8:	ffffe097          	auipc	ra,0xffffe
    800055ec:	696080e7          	jalr	1686(ra) # 80003c7e <namecmp>
    800055f0:	14050a63          	beqz	a0,80005744 <sys_unlink+0x1b0>
    800055f4:	00003597          	auipc	a1,0x3
    800055f8:	12458593          	addi	a1,a1,292 # 80008718 <syscalls+0x2d8>
    800055fc:	fb040513          	addi	a0,s0,-80
    80005600:	ffffe097          	auipc	ra,0xffffe
    80005604:	67e080e7          	jalr	1662(ra) # 80003c7e <namecmp>
    80005608:	12050e63          	beqz	a0,80005744 <sys_unlink+0x1b0>
  if((ip = dirlookup(dp, name, &off)) == 0)
    8000560c:	f2c40613          	addi	a2,s0,-212
    80005610:	fb040593          	addi	a1,s0,-80
    80005614:	8526                	mv	a0,s1
    80005616:	ffffe097          	auipc	ra,0xffffe
    8000561a:	682080e7          	jalr	1666(ra) # 80003c98 <dirlookup>
    8000561e:	892a                	mv	s2,a0
    80005620:	12050263          	beqz	a0,80005744 <sys_unlink+0x1b0>
  ilock(ip);
    80005624:	ffffe097          	auipc	ra,0xffffe
    80005628:	196080e7          	jalr	406(ra) # 800037ba <ilock>
  if(ip->nlink < 1)
    8000562c:	04a91783          	lh	a5,74(s2)
    80005630:	08f05263          	blez	a5,800056b4 <sys_unlink+0x120>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80005634:	04491703          	lh	a4,68(s2)
    80005638:	4785                	li	a5,1
    8000563a:	08f70563          	beq	a4,a5,800056c4 <sys_unlink+0x130>
  memset(&de, 0, sizeof(de));
    8000563e:	4641                	li	a2,16
    80005640:	4581                	li	a1,0
    80005642:	fc040513          	addi	a0,s0,-64
    80005646:	ffffb097          	auipc	ra,0xffffb
    8000564a:	744080e7          	jalr	1860(ra) # 80000d8a <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000564e:	4741                	li	a4,16
    80005650:	f2c42683          	lw	a3,-212(s0)
    80005654:	fc040613          	addi	a2,s0,-64
    80005658:	4581                	li	a1,0
    8000565a:	8526                	mv	a0,s1
    8000565c:	ffffe097          	auipc	ra,0xffffe
    80005660:	508080e7          	jalr	1288(ra) # 80003b64 <writei>
    80005664:	47c1                	li	a5,16
    80005666:	0af51563          	bne	a0,a5,80005710 <sys_unlink+0x17c>
  if(ip->type == T_DIR){
    8000566a:	04491703          	lh	a4,68(s2)
    8000566e:	4785                	li	a5,1
    80005670:	0af70863          	beq	a4,a5,80005720 <sys_unlink+0x18c>
  iunlockput(dp);
    80005674:	8526                	mv	a0,s1
    80005676:	ffffe097          	auipc	ra,0xffffe
    8000567a:	3a6080e7          	jalr	934(ra) # 80003a1c <iunlockput>
  ip->nlink--;
    8000567e:	04a95783          	lhu	a5,74(s2)
    80005682:	37fd                	addiw	a5,a5,-1
    80005684:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005688:	854a                	mv	a0,s2
    8000568a:	ffffe097          	auipc	ra,0xffffe
    8000568e:	066080e7          	jalr	102(ra) # 800036f0 <iupdate>
  iunlockput(ip);
    80005692:	854a                	mv	a0,s2
    80005694:	ffffe097          	auipc	ra,0xffffe
    80005698:	388080e7          	jalr	904(ra) # 80003a1c <iunlockput>
  end_op();
    8000569c:	fffff097          	auipc	ra,0xfffff
    800056a0:	b5a080e7          	jalr	-1190(ra) # 800041f6 <end_op>
  return 0;
    800056a4:	4501                	li	a0,0
    800056a6:	a84d                	j	80005758 <sys_unlink+0x1c4>
    end_op();
    800056a8:	fffff097          	auipc	ra,0xfffff
    800056ac:	b4e080e7          	jalr	-1202(ra) # 800041f6 <end_op>
    return -1;
    800056b0:	557d                	li	a0,-1
    800056b2:	a05d                	j	80005758 <sys_unlink+0x1c4>
    panic("unlink: nlink < 1");
    800056b4:	00003517          	auipc	a0,0x3
    800056b8:	08c50513          	addi	a0,a0,140 # 80008740 <syscalls+0x300>
    800056bc:	ffffb097          	auipc	ra,0xffffb
    800056c0:	e8c080e7          	jalr	-372(ra) # 80000548 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    800056c4:	04c92703          	lw	a4,76(s2)
    800056c8:	02000793          	li	a5,32
    800056cc:	f6e7f9e3          	bgeu	a5,a4,8000563e <sys_unlink+0xaa>
    800056d0:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800056d4:	4741                	li	a4,16
    800056d6:	86ce                	mv	a3,s3
    800056d8:	f1840613          	addi	a2,s0,-232
    800056dc:	4581                	li	a1,0
    800056de:	854a                	mv	a0,s2
    800056e0:	ffffe097          	auipc	ra,0xffffe
    800056e4:	38e080e7          	jalr	910(ra) # 80003a6e <readi>
    800056e8:	47c1                	li	a5,16
    800056ea:	00f51b63          	bne	a0,a5,80005700 <sys_unlink+0x16c>
    if(de.inum != 0)
    800056ee:	f1845783          	lhu	a5,-232(s0)
    800056f2:	e7a1                	bnez	a5,8000573a <sys_unlink+0x1a6>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    800056f4:	29c1                	addiw	s3,s3,16
    800056f6:	04c92783          	lw	a5,76(s2)
    800056fa:	fcf9ede3          	bltu	s3,a5,800056d4 <sys_unlink+0x140>
    800056fe:	b781                	j	8000563e <sys_unlink+0xaa>
      panic("isdirempty: readi");
    80005700:	00003517          	auipc	a0,0x3
    80005704:	05850513          	addi	a0,a0,88 # 80008758 <syscalls+0x318>
    80005708:	ffffb097          	auipc	ra,0xffffb
    8000570c:	e40080e7          	jalr	-448(ra) # 80000548 <panic>
    panic("unlink: writei");
    80005710:	00003517          	auipc	a0,0x3
    80005714:	06050513          	addi	a0,a0,96 # 80008770 <syscalls+0x330>
    80005718:	ffffb097          	auipc	ra,0xffffb
    8000571c:	e30080e7          	jalr	-464(ra) # 80000548 <panic>
    dp->nlink--;
    80005720:	04a4d783          	lhu	a5,74(s1)
    80005724:	37fd                	addiw	a5,a5,-1
    80005726:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    8000572a:	8526                	mv	a0,s1
    8000572c:	ffffe097          	auipc	ra,0xffffe
    80005730:	fc4080e7          	jalr	-60(ra) # 800036f0 <iupdate>
    80005734:	b781                	j	80005674 <sys_unlink+0xe0>
    return -1;
    80005736:	557d                	li	a0,-1
    80005738:	a005                	j	80005758 <sys_unlink+0x1c4>
    iunlockput(ip);
    8000573a:	854a                	mv	a0,s2
    8000573c:	ffffe097          	auipc	ra,0xffffe
    80005740:	2e0080e7          	jalr	736(ra) # 80003a1c <iunlockput>
  iunlockput(dp);
    80005744:	8526                	mv	a0,s1
    80005746:	ffffe097          	auipc	ra,0xffffe
    8000574a:	2d6080e7          	jalr	726(ra) # 80003a1c <iunlockput>
  end_op();
    8000574e:	fffff097          	auipc	ra,0xfffff
    80005752:	aa8080e7          	jalr	-1368(ra) # 800041f6 <end_op>
  return -1;
    80005756:	557d                	li	a0,-1
}
    80005758:	70ae                	ld	ra,232(sp)
    8000575a:	740e                	ld	s0,224(sp)
    8000575c:	64ee                	ld	s1,216(sp)
    8000575e:	694e                	ld	s2,208(sp)
    80005760:	69ae                	ld	s3,200(sp)
    80005762:	616d                	addi	sp,sp,240
    80005764:	8082                	ret

0000000080005766 <sys_open>:

uint64
sys_open(void)
{
    80005766:	7131                	addi	sp,sp,-192
    80005768:	fd06                	sd	ra,184(sp)
    8000576a:	f922                	sd	s0,176(sp)
    8000576c:	f526                	sd	s1,168(sp)
    8000576e:	f14a                	sd	s2,160(sp)
    80005770:	ed4e                	sd	s3,152(sp)
    80005772:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  if((n = argstr(0, path, MAXPATH)) < 0 || argint(1, &omode) < 0)
    80005774:	08000613          	li	a2,128
    80005778:	f5040593          	addi	a1,s0,-176
    8000577c:	4501                	li	a0,0
    8000577e:	ffffd097          	auipc	ra,0xffffd
    80005782:	47a080e7          	jalr	1146(ra) # 80002bf8 <argstr>
    return -1;
    80005786:	54fd                	li	s1,-1
  if((n = argstr(0, path, MAXPATH)) < 0 || argint(1, &omode) < 0)
    80005788:	0c054163          	bltz	a0,8000584a <sys_open+0xe4>
    8000578c:	f4c40593          	addi	a1,s0,-180
    80005790:	4505                	li	a0,1
    80005792:	ffffd097          	auipc	ra,0xffffd
    80005796:	422080e7          	jalr	1058(ra) # 80002bb4 <argint>
    8000579a:	0a054863          	bltz	a0,8000584a <sys_open+0xe4>

  begin_op();
    8000579e:	fffff097          	auipc	ra,0xfffff
    800057a2:	9d8080e7          	jalr	-1576(ra) # 80004176 <begin_op>

  if(omode & O_CREATE){
    800057a6:	f4c42783          	lw	a5,-180(s0)
    800057aa:	2007f793          	andi	a5,a5,512
    800057ae:	cbdd                	beqz	a5,80005864 <sys_open+0xfe>
    ip = create(path, T_FILE, 0, 0);
    800057b0:	4681                	li	a3,0
    800057b2:	4601                	li	a2,0
    800057b4:	4589                	li	a1,2
    800057b6:	f5040513          	addi	a0,s0,-176
    800057ba:	00000097          	auipc	ra,0x0
    800057be:	972080e7          	jalr	-1678(ra) # 8000512c <create>
    800057c2:	892a                	mv	s2,a0
    if(ip == 0){
    800057c4:	c959                	beqz	a0,8000585a <sys_open+0xf4>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    800057c6:	04491703          	lh	a4,68(s2)
    800057ca:	478d                	li	a5,3
    800057cc:	00f71763          	bne	a4,a5,800057da <sys_open+0x74>
    800057d0:	04695703          	lhu	a4,70(s2)
    800057d4:	47a5                	li	a5,9
    800057d6:	0ce7ec63          	bltu	a5,a4,800058ae <sys_open+0x148>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    800057da:	fffff097          	auipc	ra,0xfffff
    800057de:	db2080e7          	jalr	-590(ra) # 8000458c <filealloc>
    800057e2:	89aa                	mv	s3,a0
    800057e4:	10050263          	beqz	a0,800058e8 <sys_open+0x182>
    800057e8:	00000097          	auipc	ra,0x0
    800057ec:	902080e7          	jalr	-1790(ra) # 800050ea <fdalloc>
    800057f0:	84aa                	mv	s1,a0
    800057f2:	0e054663          	bltz	a0,800058de <sys_open+0x178>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    800057f6:	04491703          	lh	a4,68(s2)
    800057fa:	478d                	li	a5,3
    800057fc:	0cf70463          	beq	a4,a5,800058c4 <sys_open+0x15e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80005800:	4789                	li	a5,2
    80005802:	00f9a023          	sw	a5,0(s3)
    f->off = 0;
    80005806:	0209a023          	sw	zero,32(s3)
  }
  f->ip = ip;
    8000580a:	0129bc23          	sd	s2,24(s3)
  f->readable = !(omode & O_WRONLY);
    8000580e:	f4c42783          	lw	a5,-180(s0)
    80005812:	0017c713          	xori	a4,a5,1
    80005816:	8b05                	andi	a4,a4,1
    80005818:	00e98423          	sb	a4,8(s3)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    8000581c:	0037f713          	andi	a4,a5,3
    80005820:	00e03733          	snez	a4,a4
    80005824:	00e984a3          	sb	a4,9(s3)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80005828:	4007f793          	andi	a5,a5,1024
    8000582c:	c791                	beqz	a5,80005838 <sys_open+0xd2>
    8000582e:	04491703          	lh	a4,68(s2)
    80005832:	4789                	li	a5,2
    80005834:	08f70f63          	beq	a4,a5,800058d2 <sys_open+0x16c>
    itrunc(ip);
  }

  iunlock(ip);
    80005838:	854a                	mv	a0,s2
    8000583a:	ffffe097          	auipc	ra,0xffffe
    8000583e:	042080e7          	jalr	66(ra) # 8000387c <iunlock>
  end_op();
    80005842:	fffff097          	auipc	ra,0xfffff
    80005846:	9b4080e7          	jalr	-1612(ra) # 800041f6 <end_op>

  return fd;
}
    8000584a:	8526                	mv	a0,s1
    8000584c:	70ea                	ld	ra,184(sp)
    8000584e:	744a                	ld	s0,176(sp)
    80005850:	74aa                	ld	s1,168(sp)
    80005852:	790a                	ld	s2,160(sp)
    80005854:	69ea                	ld	s3,152(sp)
    80005856:	6129                	addi	sp,sp,192
    80005858:	8082                	ret
      end_op();
    8000585a:	fffff097          	auipc	ra,0xfffff
    8000585e:	99c080e7          	jalr	-1636(ra) # 800041f6 <end_op>
      return -1;
    80005862:	b7e5                	j	8000584a <sys_open+0xe4>
    if((ip = namei(path)) == 0){
    80005864:	f5040513          	addi	a0,s0,-176
    80005868:	ffffe097          	auipc	ra,0xffffe
    8000586c:	702080e7          	jalr	1794(ra) # 80003f6a <namei>
    80005870:	892a                	mv	s2,a0
    80005872:	c905                	beqz	a0,800058a2 <sys_open+0x13c>
    ilock(ip);
    80005874:	ffffe097          	auipc	ra,0xffffe
    80005878:	f46080e7          	jalr	-186(ra) # 800037ba <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    8000587c:	04491703          	lh	a4,68(s2)
    80005880:	4785                	li	a5,1
    80005882:	f4f712e3          	bne	a4,a5,800057c6 <sys_open+0x60>
    80005886:	f4c42783          	lw	a5,-180(s0)
    8000588a:	dba1                	beqz	a5,800057da <sys_open+0x74>
      iunlockput(ip);
    8000588c:	854a                	mv	a0,s2
    8000588e:	ffffe097          	auipc	ra,0xffffe
    80005892:	18e080e7          	jalr	398(ra) # 80003a1c <iunlockput>
      end_op();
    80005896:	fffff097          	auipc	ra,0xfffff
    8000589a:	960080e7          	jalr	-1696(ra) # 800041f6 <end_op>
      return -1;
    8000589e:	54fd                	li	s1,-1
    800058a0:	b76d                	j	8000584a <sys_open+0xe4>
      end_op();
    800058a2:	fffff097          	auipc	ra,0xfffff
    800058a6:	954080e7          	jalr	-1708(ra) # 800041f6 <end_op>
      return -1;
    800058aa:	54fd                	li	s1,-1
    800058ac:	bf79                	j	8000584a <sys_open+0xe4>
    iunlockput(ip);
    800058ae:	854a                	mv	a0,s2
    800058b0:	ffffe097          	auipc	ra,0xffffe
    800058b4:	16c080e7          	jalr	364(ra) # 80003a1c <iunlockput>
    end_op();
    800058b8:	fffff097          	auipc	ra,0xfffff
    800058bc:	93e080e7          	jalr	-1730(ra) # 800041f6 <end_op>
    return -1;
    800058c0:	54fd                	li	s1,-1
    800058c2:	b761                	j	8000584a <sys_open+0xe4>
    f->type = FD_DEVICE;
    800058c4:	00f9a023          	sw	a5,0(s3)
    f->major = ip->major;
    800058c8:	04691783          	lh	a5,70(s2)
    800058cc:	02f99223          	sh	a5,36(s3)
    800058d0:	bf2d                	j	8000580a <sys_open+0xa4>
    itrunc(ip);
    800058d2:	854a                	mv	a0,s2
    800058d4:	ffffe097          	auipc	ra,0xffffe
    800058d8:	ff4080e7          	jalr	-12(ra) # 800038c8 <itrunc>
    800058dc:	bfb1                	j	80005838 <sys_open+0xd2>
      fileclose(f);
    800058de:	854e                	mv	a0,s3
    800058e0:	fffff097          	auipc	ra,0xfffff
    800058e4:	d68080e7          	jalr	-664(ra) # 80004648 <fileclose>
    iunlockput(ip);
    800058e8:	854a                	mv	a0,s2
    800058ea:	ffffe097          	auipc	ra,0xffffe
    800058ee:	132080e7          	jalr	306(ra) # 80003a1c <iunlockput>
    end_op();
    800058f2:	fffff097          	auipc	ra,0xfffff
    800058f6:	904080e7          	jalr	-1788(ra) # 800041f6 <end_op>
    return -1;
    800058fa:	54fd                	li	s1,-1
    800058fc:	b7b9                	j	8000584a <sys_open+0xe4>

00000000800058fe <sys_mkdir>:

uint64
sys_mkdir(void)
{
    800058fe:	7175                	addi	sp,sp,-144
    80005900:	e506                	sd	ra,136(sp)
    80005902:	e122                	sd	s0,128(sp)
    80005904:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80005906:	fffff097          	auipc	ra,0xfffff
    8000590a:	870080e7          	jalr	-1936(ra) # 80004176 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    8000590e:	08000613          	li	a2,128
    80005912:	f7040593          	addi	a1,s0,-144
    80005916:	4501                	li	a0,0
    80005918:	ffffd097          	auipc	ra,0xffffd
    8000591c:	2e0080e7          	jalr	736(ra) # 80002bf8 <argstr>
    80005920:	02054963          	bltz	a0,80005952 <sys_mkdir+0x54>
    80005924:	4681                	li	a3,0
    80005926:	4601                	li	a2,0
    80005928:	4585                	li	a1,1
    8000592a:	f7040513          	addi	a0,s0,-144
    8000592e:	fffff097          	auipc	ra,0xfffff
    80005932:	7fe080e7          	jalr	2046(ra) # 8000512c <create>
    80005936:	cd11                	beqz	a0,80005952 <sys_mkdir+0x54>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005938:	ffffe097          	auipc	ra,0xffffe
    8000593c:	0e4080e7          	jalr	228(ra) # 80003a1c <iunlockput>
  end_op();
    80005940:	fffff097          	auipc	ra,0xfffff
    80005944:	8b6080e7          	jalr	-1866(ra) # 800041f6 <end_op>
  return 0;
    80005948:	4501                	li	a0,0
}
    8000594a:	60aa                	ld	ra,136(sp)
    8000594c:	640a                	ld	s0,128(sp)
    8000594e:	6149                	addi	sp,sp,144
    80005950:	8082                	ret
    end_op();
    80005952:	fffff097          	auipc	ra,0xfffff
    80005956:	8a4080e7          	jalr	-1884(ra) # 800041f6 <end_op>
    return -1;
    8000595a:	557d                	li	a0,-1
    8000595c:	b7fd                	j	8000594a <sys_mkdir+0x4c>

000000008000595e <sys_mknod>:

uint64
sys_mknod(void)
{
    8000595e:	7135                	addi	sp,sp,-160
    80005960:	ed06                	sd	ra,152(sp)
    80005962:	e922                	sd	s0,144(sp)
    80005964:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005966:	fffff097          	auipc	ra,0xfffff
    8000596a:	810080e7          	jalr	-2032(ra) # 80004176 <begin_op>
  if((argstr(0, path, MAXPATH)) < 0 ||
    8000596e:	08000613          	li	a2,128
    80005972:	f7040593          	addi	a1,s0,-144
    80005976:	4501                	li	a0,0
    80005978:	ffffd097          	auipc	ra,0xffffd
    8000597c:	280080e7          	jalr	640(ra) # 80002bf8 <argstr>
    80005980:	04054a63          	bltz	a0,800059d4 <sys_mknod+0x76>
     argint(1, &major) < 0 ||
    80005984:	f6c40593          	addi	a1,s0,-148
    80005988:	4505                	li	a0,1
    8000598a:	ffffd097          	auipc	ra,0xffffd
    8000598e:	22a080e7          	jalr	554(ra) # 80002bb4 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80005992:	04054163          	bltz	a0,800059d4 <sys_mknod+0x76>
     argint(2, &minor) < 0 ||
    80005996:	f6840593          	addi	a1,s0,-152
    8000599a:	4509                	li	a0,2
    8000599c:	ffffd097          	auipc	ra,0xffffd
    800059a0:	218080e7          	jalr	536(ra) # 80002bb4 <argint>
     argint(1, &major) < 0 ||
    800059a4:	02054863          	bltz	a0,800059d4 <sys_mknod+0x76>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    800059a8:	f6841683          	lh	a3,-152(s0)
    800059ac:	f6c41603          	lh	a2,-148(s0)
    800059b0:	458d                	li	a1,3
    800059b2:	f7040513          	addi	a0,s0,-144
    800059b6:	fffff097          	auipc	ra,0xfffff
    800059ba:	776080e7          	jalr	1910(ra) # 8000512c <create>
     argint(2, &minor) < 0 ||
    800059be:	c919                	beqz	a0,800059d4 <sys_mknod+0x76>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800059c0:	ffffe097          	auipc	ra,0xffffe
    800059c4:	05c080e7          	jalr	92(ra) # 80003a1c <iunlockput>
  end_op();
    800059c8:	fffff097          	auipc	ra,0xfffff
    800059cc:	82e080e7          	jalr	-2002(ra) # 800041f6 <end_op>
  return 0;
    800059d0:	4501                	li	a0,0
    800059d2:	a031                	j	800059de <sys_mknod+0x80>
    end_op();
    800059d4:	fffff097          	auipc	ra,0xfffff
    800059d8:	822080e7          	jalr	-2014(ra) # 800041f6 <end_op>
    return -1;
    800059dc:	557d                	li	a0,-1
}
    800059de:	60ea                	ld	ra,152(sp)
    800059e0:	644a                	ld	s0,144(sp)
    800059e2:	610d                	addi	sp,sp,160
    800059e4:	8082                	ret

00000000800059e6 <sys_chdir>:

uint64
sys_chdir(void)
{
    800059e6:	7135                	addi	sp,sp,-160
    800059e8:	ed06                	sd	ra,152(sp)
    800059ea:	e922                	sd	s0,144(sp)
    800059ec:	e526                	sd	s1,136(sp)
    800059ee:	e14a                	sd	s2,128(sp)
    800059f0:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    800059f2:	ffffc097          	auipc	ra,0xffffc
    800059f6:	06a080e7          	jalr	106(ra) # 80001a5c <myproc>
    800059fa:	892a                	mv	s2,a0
  
  begin_op();
    800059fc:	ffffe097          	auipc	ra,0xffffe
    80005a00:	77a080e7          	jalr	1914(ra) # 80004176 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    80005a04:	08000613          	li	a2,128
    80005a08:	f6040593          	addi	a1,s0,-160
    80005a0c:	4501                	li	a0,0
    80005a0e:	ffffd097          	auipc	ra,0xffffd
    80005a12:	1ea080e7          	jalr	490(ra) # 80002bf8 <argstr>
    80005a16:	04054b63          	bltz	a0,80005a6c <sys_chdir+0x86>
    80005a1a:	f6040513          	addi	a0,s0,-160
    80005a1e:	ffffe097          	auipc	ra,0xffffe
    80005a22:	54c080e7          	jalr	1356(ra) # 80003f6a <namei>
    80005a26:	84aa                	mv	s1,a0
    80005a28:	c131                	beqz	a0,80005a6c <sys_chdir+0x86>
    end_op();
    return -1;
  }
  ilock(ip);
    80005a2a:	ffffe097          	auipc	ra,0xffffe
    80005a2e:	d90080e7          	jalr	-624(ra) # 800037ba <ilock>
  if(ip->type != T_DIR){
    80005a32:	04449703          	lh	a4,68(s1)
    80005a36:	4785                	li	a5,1
    80005a38:	04f71063          	bne	a4,a5,80005a78 <sys_chdir+0x92>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005a3c:	8526                	mv	a0,s1
    80005a3e:	ffffe097          	auipc	ra,0xffffe
    80005a42:	e3e080e7          	jalr	-450(ra) # 8000387c <iunlock>
  iput(p->cwd);
    80005a46:	15093503          	ld	a0,336(s2)
    80005a4a:	ffffe097          	auipc	ra,0xffffe
    80005a4e:	f2a080e7          	jalr	-214(ra) # 80003974 <iput>
  end_op();
    80005a52:	ffffe097          	auipc	ra,0xffffe
    80005a56:	7a4080e7          	jalr	1956(ra) # 800041f6 <end_op>
  p->cwd = ip;
    80005a5a:	14993823          	sd	s1,336(s2)
  return 0;
    80005a5e:	4501                	li	a0,0
}
    80005a60:	60ea                	ld	ra,152(sp)
    80005a62:	644a                	ld	s0,144(sp)
    80005a64:	64aa                	ld	s1,136(sp)
    80005a66:	690a                	ld	s2,128(sp)
    80005a68:	610d                	addi	sp,sp,160
    80005a6a:	8082                	ret
    end_op();
    80005a6c:	ffffe097          	auipc	ra,0xffffe
    80005a70:	78a080e7          	jalr	1930(ra) # 800041f6 <end_op>
    return -1;
    80005a74:	557d                	li	a0,-1
    80005a76:	b7ed                	j	80005a60 <sys_chdir+0x7a>
    iunlockput(ip);
    80005a78:	8526                	mv	a0,s1
    80005a7a:	ffffe097          	auipc	ra,0xffffe
    80005a7e:	fa2080e7          	jalr	-94(ra) # 80003a1c <iunlockput>
    end_op();
    80005a82:	ffffe097          	auipc	ra,0xffffe
    80005a86:	774080e7          	jalr	1908(ra) # 800041f6 <end_op>
    return -1;
    80005a8a:	557d                	li	a0,-1
    80005a8c:	bfd1                	j	80005a60 <sys_chdir+0x7a>

0000000080005a8e <sys_exec>:

uint64
sys_exec(void)
{
    80005a8e:	7145                	addi	sp,sp,-464
    80005a90:	e786                	sd	ra,456(sp)
    80005a92:	e3a2                	sd	s0,448(sp)
    80005a94:	ff26                	sd	s1,440(sp)
    80005a96:	fb4a                	sd	s2,432(sp)
    80005a98:	f74e                	sd	s3,424(sp)
    80005a9a:	f352                	sd	s4,416(sp)
    80005a9c:	ef56                	sd	s5,408(sp)
    80005a9e:	0b80                	addi	s0,sp,464
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  if(argstr(0, path, MAXPATH) < 0 || argaddr(1, &uargv) < 0){
    80005aa0:	08000613          	li	a2,128
    80005aa4:	f4040593          	addi	a1,s0,-192
    80005aa8:	4501                	li	a0,0
    80005aaa:	ffffd097          	auipc	ra,0xffffd
    80005aae:	14e080e7          	jalr	334(ra) # 80002bf8 <argstr>
    return -1;
    80005ab2:	597d                	li	s2,-1
  if(argstr(0, path, MAXPATH) < 0 || argaddr(1, &uargv) < 0){
    80005ab4:	0c054a63          	bltz	a0,80005b88 <sys_exec+0xfa>
    80005ab8:	e3840593          	addi	a1,s0,-456
    80005abc:	4505                	li	a0,1
    80005abe:	ffffd097          	auipc	ra,0xffffd
    80005ac2:	118080e7          	jalr	280(ra) # 80002bd6 <argaddr>
    80005ac6:	0c054163          	bltz	a0,80005b88 <sys_exec+0xfa>
  }
  memset(argv, 0, sizeof(argv));
    80005aca:	10000613          	li	a2,256
    80005ace:	4581                	li	a1,0
    80005ad0:	e4040513          	addi	a0,s0,-448
    80005ad4:	ffffb097          	auipc	ra,0xffffb
    80005ad8:	2b6080e7          	jalr	694(ra) # 80000d8a <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80005adc:	e4040493          	addi	s1,s0,-448
  memset(argv, 0, sizeof(argv));
    80005ae0:	89a6                	mv	s3,s1
    80005ae2:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    80005ae4:	02000a13          	li	s4,32
    80005ae8:	00090a9b          	sext.w	s5,s2
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80005aec:	00391513          	slli	a0,s2,0x3
    80005af0:	e3040593          	addi	a1,s0,-464
    80005af4:	e3843783          	ld	a5,-456(s0)
    80005af8:	953e                	add	a0,a0,a5
    80005afa:	ffffd097          	auipc	ra,0xffffd
    80005afe:	020080e7          	jalr	32(ra) # 80002b1a <fetchaddr>
    80005b02:	02054a63          	bltz	a0,80005b36 <sys_exec+0xa8>
      goto bad;
    }
    if(uarg == 0){
    80005b06:	e3043783          	ld	a5,-464(s0)
    80005b0a:	c3b9                	beqz	a5,80005b50 <sys_exec+0xc2>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80005b0c:	ffffb097          	auipc	ra,0xffffb
    80005b10:	092080e7          	jalr	146(ra) # 80000b9e <kalloc>
    80005b14:	85aa                	mv	a1,a0
    80005b16:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80005b1a:	cd11                	beqz	a0,80005b36 <sys_exec+0xa8>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005b1c:	6605                	lui	a2,0x1
    80005b1e:	e3043503          	ld	a0,-464(s0)
    80005b22:	ffffd097          	auipc	ra,0xffffd
    80005b26:	04a080e7          	jalr	74(ra) # 80002b6c <fetchstr>
    80005b2a:	00054663          	bltz	a0,80005b36 <sys_exec+0xa8>
    if(i >= NELEM(argv)){
    80005b2e:	0905                	addi	s2,s2,1
    80005b30:	09a1                	addi	s3,s3,8
    80005b32:	fb491be3          	bne	s2,s4,80005ae8 <sys_exec+0x5a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b36:	10048913          	addi	s2,s1,256
    80005b3a:	6088                	ld	a0,0(s1)
    80005b3c:	c529                	beqz	a0,80005b86 <sys_exec+0xf8>
    kfree(argv[i]);
    80005b3e:	ffffb097          	auipc	ra,0xffffb
    80005b42:	f64080e7          	jalr	-156(ra) # 80000aa2 <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b46:	04a1                	addi	s1,s1,8
    80005b48:	ff2499e3          	bne	s1,s2,80005b3a <sys_exec+0xac>
  return -1;
    80005b4c:	597d                	li	s2,-1
    80005b4e:	a82d                	j	80005b88 <sys_exec+0xfa>
      argv[i] = 0;
    80005b50:	0a8e                	slli	s5,s5,0x3
    80005b52:	fc040793          	addi	a5,s0,-64
    80005b56:	9abe                	add	s5,s5,a5
    80005b58:	e80ab023          	sd	zero,-384(s5)
  int ret = exec(path, argv);
    80005b5c:	e4040593          	addi	a1,s0,-448
    80005b60:	f4040513          	addi	a0,s0,-192
    80005b64:	fffff097          	auipc	ra,0xfffff
    80005b68:	194080e7          	jalr	404(ra) # 80004cf8 <exec>
    80005b6c:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b6e:	10048993          	addi	s3,s1,256
    80005b72:	6088                	ld	a0,0(s1)
    80005b74:	c911                	beqz	a0,80005b88 <sys_exec+0xfa>
    kfree(argv[i]);
    80005b76:	ffffb097          	auipc	ra,0xffffb
    80005b7a:	f2c080e7          	jalr	-212(ra) # 80000aa2 <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b7e:	04a1                	addi	s1,s1,8
    80005b80:	ff3499e3          	bne	s1,s3,80005b72 <sys_exec+0xe4>
    80005b84:	a011                	j	80005b88 <sys_exec+0xfa>
  return -1;
    80005b86:	597d                	li	s2,-1
}
    80005b88:	854a                	mv	a0,s2
    80005b8a:	60be                	ld	ra,456(sp)
    80005b8c:	641e                	ld	s0,448(sp)
    80005b8e:	74fa                	ld	s1,440(sp)
    80005b90:	795a                	ld	s2,432(sp)
    80005b92:	79ba                	ld	s3,424(sp)
    80005b94:	7a1a                	ld	s4,416(sp)
    80005b96:	6afa                	ld	s5,408(sp)
    80005b98:	6179                	addi	sp,sp,464
    80005b9a:	8082                	ret

0000000080005b9c <sys_pipe>:

uint64
sys_pipe(void)
{
    80005b9c:	7139                	addi	sp,sp,-64
    80005b9e:	fc06                	sd	ra,56(sp)
    80005ba0:	f822                	sd	s0,48(sp)
    80005ba2:	f426                	sd	s1,40(sp)
    80005ba4:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005ba6:	ffffc097          	auipc	ra,0xffffc
    80005baa:	eb6080e7          	jalr	-330(ra) # 80001a5c <myproc>
    80005bae:	84aa                	mv	s1,a0

  if(argaddr(0, &fdarray) < 0)
    80005bb0:	fd840593          	addi	a1,s0,-40
    80005bb4:	4501                	li	a0,0
    80005bb6:	ffffd097          	auipc	ra,0xffffd
    80005bba:	020080e7          	jalr	32(ra) # 80002bd6 <argaddr>
    return -1;
    80005bbe:	57fd                	li	a5,-1
  if(argaddr(0, &fdarray) < 0)
    80005bc0:	0e054063          	bltz	a0,80005ca0 <sys_pipe+0x104>
  if(pipealloc(&rf, &wf) < 0)
    80005bc4:	fc840593          	addi	a1,s0,-56
    80005bc8:	fd040513          	addi	a0,s0,-48
    80005bcc:	fffff097          	auipc	ra,0xfffff
    80005bd0:	dd2080e7          	jalr	-558(ra) # 8000499e <pipealloc>
    return -1;
    80005bd4:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80005bd6:	0c054563          	bltz	a0,80005ca0 <sys_pipe+0x104>
  fd0 = -1;
    80005bda:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80005bde:	fd043503          	ld	a0,-48(s0)
    80005be2:	fffff097          	auipc	ra,0xfffff
    80005be6:	508080e7          	jalr	1288(ra) # 800050ea <fdalloc>
    80005bea:	fca42223          	sw	a0,-60(s0)
    80005bee:	08054c63          	bltz	a0,80005c86 <sys_pipe+0xea>
    80005bf2:	fc843503          	ld	a0,-56(s0)
    80005bf6:	fffff097          	auipc	ra,0xfffff
    80005bfa:	4f4080e7          	jalr	1268(ra) # 800050ea <fdalloc>
    80005bfe:	fca42023          	sw	a0,-64(s0)
    80005c02:	06054863          	bltz	a0,80005c72 <sys_pipe+0xd6>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005c06:	4691                	li	a3,4
    80005c08:	fc440613          	addi	a2,s0,-60
    80005c0c:	fd843583          	ld	a1,-40(s0)
    80005c10:	68a8                	ld	a0,80(s1)
    80005c12:	ffffc097          	auipc	ra,0xffffc
    80005c16:	b3e080e7          	jalr	-1218(ra) # 80001750 <copyout>
    80005c1a:	02054063          	bltz	a0,80005c3a <sys_pipe+0x9e>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    80005c1e:	4691                	li	a3,4
    80005c20:	fc040613          	addi	a2,s0,-64
    80005c24:	fd843583          	ld	a1,-40(s0)
    80005c28:	0591                	addi	a1,a1,4
    80005c2a:	68a8                	ld	a0,80(s1)
    80005c2c:	ffffc097          	auipc	ra,0xffffc
    80005c30:	b24080e7          	jalr	-1244(ra) # 80001750 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005c34:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005c36:	06055563          	bgez	a0,80005ca0 <sys_pipe+0x104>
    p->ofile[fd0] = 0;
    80005c3a:	fc442783          	lw	a5,-60(s0)
    80005c3e:	07e9                	addi	a5,a5,26
    80005c40:	078e                	slli	a5,a5,0x3
    80005c42:	97a6                	add	a5,a5,s1
    80005c44:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005c48:	fc042503          	lw	a0,-64(s0)
    80005c4c:	0569                	addi	a0,a0,26
    80005c4e:	050e                	slli	a0,a0,0x3
    80005c50:	9526                	add	a0,a0,s1
    80005c52:	00053023          	sd	zero,0(a0)
    fileclose(rf);
    80005c56:	fd043503          	ld	a0,-48(s0)
    80005c5a:	fffff097          	auipc	ra,0xfffff
    80005c5e:	9ee080e7          	jalr	-1554(ra) # 80004648 <fileclose>
    fileclose(wf);
    80005c62:	fc843503          	ld	a0,-56(s0)
    80005c66:	fffff097          	auipc	ra,0xfffff
    80005c6a:	9e2080e7          	jalr	-1566(ra) # 80004648 <fileclose>
    return -1;
    80005c6e:	57fd                	li	a5,-1
    80005c70:	a805                	j	80005ca0 <sys_pipe+0x104>
    if(fd0 >= 0)
    80005c72:	fc442783          	lw	a5,-60(s0)
    80005c76:	0007c863          	bltz	a5,80005c86 <sys_pipe+0xea>
      p->ofile[fd0] = 0;
    80005c7a:	01a78513          	addi	a0,a5,26
    80005c7e:	050e                	slli	a0,a0,0x3
    80005c80:	9526                	add	a0,a0,s1
    80005c82:	00053023          	sd	zero,0(a0)
    fileclose(rf);
    80005c86:	fd043503          	ld	a0,-48(s0)
    80005c8a:	fffff097          	auipc	ra,0xfffff
    80005c8e:	9be080e7          	jalr	-1602(ra) # 80004648 <fileclose>
    fileclose(wf);
    80005c92:	fc843503          	ld	a0,-56(s0)
    80005c96:	fffff097          	auipc	ra,0xfffff
    80005c9a:	9b2080e7          	jalr	-1614(ra) # 80004648 <fileclose>
    return -1;
    80005c9e:	57fd                	li	a5,-1
}
    80005ca0:	853e                	mv	a0,a5
    80005ca2:	70e2                	ld	ra,56(sp)
    80005ca4:	7442                	ld	s0,48(sp)
    80005ca6:	74a2                	ld	s1,40(sp)
    80005ca8:	6121                	addi	sp,sp,64
    80005caa:	8082                	ret
    80005cac:	0000                	unimp
	...

0000000080005cb0 <kernelvec>:
    80005cb0:	7111                	addi	sp,sp,-256
    80005cb2:	e006                	sd	ra,0(sp)
    80005cb4:	e40a                	sd	sp,8(sp)
    80005cb6:	e80e                	sd	gp,16(sp)
    80005cb8:	ec12                	sd	tp,24(sp)
    80005cba:	f016                	sd	t0,32(sp)
    80005cbc:	f41a                	sd	t1,40(sp)
    80005cbe:	f81e                	sd	t2,48(sp)
    80005cc0:	fc22                	sd	s0,56(sp)
    80005cc2:	e0a6                	sd	s1,64(sp)
    80005cc4:	e4aa                	sd	a0,72(sp)
    80005cc6:	e8ae                	sd	a1,80(sp)
    80005cc8:	ecb2                	sd	a2,88(sp)
    80005cca:	f0b6                	sd	a3,96(sp)
    80005ccc:	f4ba                	sd	a4,104(sp)
    80005cce:	f8be                	sd	a5,112(sp)
    80005cd0:	fcc2                	sd	a6,120(sp)
    80005cd2:	e146                	sd	a7,128(sp)
    80005cd4:	e54a                	sd	s2,136(sp)
    80005cd6:	e94e                	sd	s3,144(sp)
    80005cd8:	ed52                	sd	s4,152(sp)
    80005cda:	f156                	sd	s5,160(sp)
    80005cdc:	f55a                	sd	s6,168(sp)
    80005cde:	f95e                	sd	s7,176(sp)
    80005ce0:	fd62                	sd	s8,184(sp)
    80005ce2:	e1e6                	sd	s9,192(sp)
    80005ce4:	e5ea                	sd	s10,200(sp)
    80005ce6:	e9ee                	sd	s11,208(sp)
    80005ce8:	edf2                	sd	t3,216(sp)
    80005cea:	f1f6                	sd	t4,224(sp)
    80005cec:	f5fa                	sd	t5,232(sp)
    80005cee:	f9fe                	sd	t6,240(sp)
    80005cf0:	cf7fc0ef          	jal	ra,800029e6 <kerneltrap>
    80005cf4:	6082                	ld	ra,0(sp)
    80005cf6:	6122                	ld	sp,8(sp)
    80005cf8:	61c2                	ld	gp,16(sp)
    80005cfa:	7282                	ld	t0,32(sp)
    80005cfc:	7322                	ld	t1,40(sp)
    80005cfe:	73c2                	ld	t2,48(sp)
    80005d00:	7462                	ld	s0,56(sp)
    80005d02:	6486                	ld	s1,64(sp)
    80005d04:	6526                	ld	a0,72(sp)
    80005d06:	65c6                	ld	a1,80(sp)
    80005d08:	6666                	ld	a2,88(sp)
    80005d0a:	7686                	ld	a3,96(sp)
    80005d0c:	7726                	ld	a4,104(sp)
    80005d0e:	77c6                	ld	a5,112(sp)
    80005d10:	7866                	ld	a6,120(sp)
    80005d12:	688a                	ld	a7,128(sp)
    80005d14:	692a                	ld	s2,136(sp)
    80005d16:	69ca                	ld	s3,144(sp)
    80005d18:	6a6a                	ld	s4,152(sp)
    80005d1a:	7a8a                	ld	s5,160(sp)
    80005d1c:	7b2a                	ld	s6,168(sp)
    80005d1e:	7bca                	ld	s7,176(sp)
    80005d20:	7c6a                	ld	s8,184(sp)
    80005d22:	6c8e                	ld	s9,192(sp)
    80005d24:	6d2e                	ld	s10,200(sp)
    80005d26:	6dce                	ld	s11,208(sp)
    80005d28:	6e6e                	ld	t3,216(sp)
    80005d2a:	7e8e                	ld	t4,224(sp)
    80005d2c:	7f2e                	ld	t5,232(sp)
    80005d2e:	7fce                	ld	t6,240(sp)
    80005d30:	6111                	addi	sp,sp,256
    80005d32:	10200073          	sret
    80005d36:	00000013          	nop
    80005d3a:	00000013          	nop
    80005d3e:	0001                	nop

0000000080005d40 <timervec>:
    80005d40:	34051573          	csrrw	a0,mscratch,a0
    80005d44:	e10c                	sd	a1,0(a0)
    80005d46:	e510                	sd	a2,8(a0)
    80005d48:	e914                	sd	a3,16(a0)
    80005d4a:	710c                	ld	a1,32(a0)
    80005d4c:	7510                	ld	a2,40(a0)
    80005d4e:	6194                	ld	a3,0(a1)
    80005d50:	96b2                	add	a3,a3,a2
    80005d52:	e194                	sd	a3,0(a1)
    80005d54:	4589                	li	a1,2
    80005d56:	14459073          	csrw	sip,a1
    80005d5a:	6914                	ld	a3,16(a0)
    80005d5c:	6510                	ld	a2,8(a0)
    80005d5e:	610c                	ld	a1,0(a0)
    80005d60:	34051573          	csrrw	a0,mscratch,a0
    80005d64:	30200073          	mret
	...

0000000080005d6a <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80005d6a:	1141                	addi	sp,sp,-16
    80005d6c:	e422                	sd	s0,8(sp)
    80005d6e:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80005d70:	0c0007b7          	lui	a5,0xc000
    80005d74:	4705                	li	a4,1
    80005d76:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    80005d78:	c3d8                	sw	a4,4(a5)
}
    80005d7a:	6422                	ld	s0,8(sp)
    80005d7c:	0141                	addi	sp,sp,16
    80005d7e:	8082                	ret

0000000080005d80 <plicinithart>:

void
plicinithart(void)
{
    80005d80:	1141                	addi	sp,sp,-16
    80005d82:	e406                	sd	ra,8(sp)
    80005d84:	e022                	sd	s0,0(sp)
    80005d86:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005d88:	ffffc097          	auipc	ra,0xffffc
    80005d8c:	ca8080e7          	jalr	-856(ra) # 80001a30 <cpuid>
  
  // set uart's enable bit for this hart's S-mode. 
  *(uint32*)PLIC_SENABLE(hart)= (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80005d90:	0085171b          	slliw	a4,a0,0x8
    80005d94:	0c0027b7          	lui	a5,0xc002
    80005d98:	97ba                	add	a5,a5,a4
    80005d9a:	40200713          	li	a4,1026
    80005d9e:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80005da2:	00d5151b          	slliw	a0,a0,0xd
    80005da6:	0c2017b7          	lui	a5,0xc201
    80005daa:	953e                	add	a0,a0,a5
    80005dac:	00052023          	sw	zero,0(a0)
}
    80005db0:	60a2                	ld	ra,8(sp)
    80005db2:	6402                	ld	s0,0(sp)
    80005db4:	0141                	addi	sp,sp,16
    80005db6:	8082                	ret

0000000080005db8 <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005db8:	1141                	addi	sp,sp,-16
    80005dba:	e406                	sd	ra,8(sp)
    80005dbc:	e022                	sd	s0,0(sp)
    80005dbe:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005dc0:	ffffc097          	auipc	ra,0xffffc
    80005dc4:	c70080e7          	jalr	-912(ra) # 80001a30 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80005dc8:	00d5179b          	slliw	a5,a0,0xd
    80005dcc:	0c201537          	lui	a0,0xc201
    80005dd0:	953e                	add	a0,a0,a5
  return irq;
}
    80005dd2:	4148                	lw	a0,4(a0)
    80005dd4:	60a2                	ld	ra,8(sp)
    80005dd6:	6402                	ld	s0,0(sp)
    80005dd8:	0141                	addi	sp,sp,16
    80005dda:	8082                	ret

0000000080005ddc <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005ddc:	1101                	addi	sp,sp,-32
    80005dde:	ec06                	sd	ra,24(sp)
    80005de0:	e822                	sd	s0,16(sp)
    80005de2:	e426                	sd	s1,8(sp)
    80005de4:	1000                	addi	s0,sp,32
    80005de6:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005de8:	ffffc097          	auipc	ra,0xffffc
    80005dec:	c48080e7          	jalr	-952(ra) # 80001a30 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    80005df0:	00d5151b          	slliw	a0,a0,0xd
    80005df4:	0c2017b7          	lui	a5,0xc201
    80005df8:	97aa                	add	a5,a5,a0
    80005dfa:	c3c4                	sw	s1,4(a5)
}
    80005dfc:	60e2                	ld	ra,24(sp)
    80005dfe:	6442                	ld	s0,16(sp)
    80005e00:	64a2                	ld	s1,8(sp)
    80005e02:	6105                	addi	sp,sp,32
    80005e04:	8082                	ret

0000000080005e06 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005e06:	1141                	addi	sp,sp,-16
    80005e08:	e406                	sd	ra,8(sp)
    80005e0a:	e022                	sd	s0,0(sp)
    80005e0c:	0800                	addi	s0,sp,16
  if(i >= NUM)
    80005e0e:	479d                	li	a5,7
    80005e10:	04a7cc63          	blt	a5,a0,80005e68 <free_desc+0x62>
    panic("virtio_disk_intr 1");
  if(disk.free[i])
    80005e14:	0001e797          	auipc	a5,0x1e
    80005e18:	1ec78793          	addi	a5,a5,492 # 80024000 <disk>
    80005e1c:	00a78733          	add	a4,a5,a0
    80005e20:	6789                	lui	a5,0x2
    80005e22:	97ba                	add	a5,a5,a4
    80005e24:	0187c783          	lbu	a5,24(a5) # 2018 <_entry-0x7fffdfe8>
    80005e28:	eba1                	bnez	a5,80005e78 <free_desc+0x72>
    panic("virtio_disk_intr 2");
  disk.desc[i].addr = 0;
    80005e2a:	00451713          	slli	a4,a0,0x4
    80005e2e:	00020797          	auipc	a5,0x20
    80005e32:	1d27b783          	ld	a5,466(a5) # 80026000 <disk+0x2000>
    80005e36:	97ba                	add	a5,a5,a4
    80005e38:	0007b023          	sd	zero,0(a5)
  disk.free[i] = 1;
    80005e3c:	0001e797          	auipc	a5,0x1e
    80005e40:	1c478793          	addi	a5,a5,452 # 80024000 <disk>
    80005e44:	97aa                	add	a5,a5,a0
    80005e46:	6509                	lui	a0,0x2
    80005e48:	953e                	add	a0,a0,a5
    80005e4a:	4785                	li	a5,1
    80005e4c:	00f50c23          	sb	a5,24(a0) # 2018 <_entry-0x7fffdfe8>
  wakeup(&disk.free[0]);
    80005e50:	00020517          	auipc	a0,0x20
    80005e54:	1c850513          	addi	a0,a0,456 # 80026018 <disk+0x2018>
    80005e58:	ffffc097          	auipc	ra,0xffffc
    80005e5c:	5f0080e7          	jalr	1520(ra) # 80002448 <wakeup>
}
    80005e60:	60a2                	ld	ra,8(sp)
    80005e62:	6402                	ld	s0,0(sp)
    80005e64:	0141                	addi	sp,sp,16
    80005e66:	8082                	ret
    panic("virtio_disk_intr 1");
    80005e68:	00003517          	auipc	a0,0x3
    80005e6c:	91850513          	addi	a0,a0,-1768 # 80008780 <syscalls+0x340>
    80005e70:	ffffa097          	auipc	ra,0xffffa
    80005e74:	6d8080e7          	jalr	1752(ra) # 80000548 <panic>
    panic("virtio_disk_intr 2");
    80005e78:	00003517          	auipc	a0,0x3
    80005e7c:	92050513          	addi	a0,a0,-1760 # 80008798 <syscalls+0x358>
    80005e80:	ffffa097          	auipc	ra,0xffffa
    80005e84:	6c8080e7          	jalr	1736(ra) # 80000548 <panic>

0000000080005e88 <virtio_disk_init>:
{
    80005e88:	1101                	addi	sp,sp,-32
    80005e8a:	ec06                	sd	ra,24(sp)
    80005e8c:	e822                	sd	s0,16(sp)
    80005e8e:	e426                	sd	s1,8(sp)
    80005e90:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005e92:	00003597          	auipc	a1,0x3
    80005e96:	91e58593          	addi	a1,a1,-1762 # 800087b0 <syscalls+0x370>
    80005e9a:	00020517          	auipc	a0,0x20
    80005e9e:	20e50513          	addi	a0,a0,526 # 800260a8 <disk+0x20a8>
    80005ea2:	ffffb097          	auipc	ra,0xffffb
    80005ea6:	d5c080e7          	jalr	-676(ra) # 80000bfe <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005eaa:	100017b7          	lui	a5,0x10001
    80005eae:	4398                	lw	a4,0(a5)
    80005eb0:	2701                	sext.w	a4,a4
    80005eb2:	747277b7          	lui	a5,0x74727
    80005eb6:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005eba:	0ef71163          	bne	a4,a5,80005f9c <virtio_disk_init+0x114>
     *R(VIRTIO_MMIO_VERSION) != 1 ||
    80005ebe:	100017b7          	lui	a5,0x10001
    80005ec2:	43dc                	lw	a5,4(a5)
    80005ec4:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005ec6:	4705                	li	a4,1
    80005ec8:	0ce79a63          	bne	a5,a4,80005f9c <virtio_disk_init+0x114>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005ecc:	100017b7          	lui	a5,0x10001
    80005ed0:	479c                	lw	a5,8(a5)
    80005ed2:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 1 ||
    80005ed4:	4709                	li	a4,2
    80005ed6:	0ce79363          	bne	a5,a4,80005f9c <virtio_disk_init+0x114>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    80005eda:	100017b7          	lui	a5,0x10001
    80005ede:	47d8                	lw	a4,12(a5)
    80005ee0:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005ee2:	554d47b7          	lui	a5,0x554d4
    80005ee6:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005eea:	0af71963          	bne	a4,a5,80005f9c <virtio_disk_init+0x114>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005eee:	100017b7          	lui	a5,0x10001
    80005ef2:	4705                	li	a4,1
    80005ef4:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005ef6:	470d                	li	a4,3
    80005ef8:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005efa:	4b94                	lw	a3,16(a5)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005efc:	c7ffe737          	lui	a4,0xc7ffe
    80005f00:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47fd775f>
    80005f04:	8f75                	and	a4,a4,a3
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005f06:	2701                	sext.w	a4,a4
    80005f08:	d398                	sw	a4,32(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f0a:	472d                	li	a4,11
    80005f0c:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f0e:	473d                	li	a4,15
    80005f10:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_GUEST_PAGE_SIZE) = PGSIZE;
    80005f12:	6705                	lui	a4,0x1
    80005f14:	d798                	sw	a4,40(a5)
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005f16:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005f1a:	5bdc                	lw	a5,52(a5)
    80005f1c:	2781                	sext.w	a5,a5
  if(max == 0)
    80005f1e:	c7d9                	beqz	a5,80005fac <virtio_disk_init+0x124>
  if(max < NUM)
    80005f20:	471d                	li	a4,7
    80005f22:	08f77d63          	bgeu	a4,a5,80005fbc <virtio_disk_init+0x134>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80005f26:	100014b7          	lui	s1,0x10001
    80005f2a:	47a1                	li	a5,8
    80005f2c:	dc9c                	sw	a5,56(s1)
  memset(disk.pages, 0, sizeof(disk.pages));
    80005f2e:	6609                	lui	a2,0x2
    80005f30:	4581                	li	a1,0
    80005f32:	0001e517          	auipc	a0,0x1e
    80005f36:	0ce50513          	addi	a0,a0,206 # 80024000 <disk>
    80005f3a:	ffffb097          	auipc	ra,0xffffb
    80005f3e:	e50080e7          	jalr	-432(ra) # 80000d8a <memset>
  *R(VIRTIO_MMIO_QUEUE_PFN) = ((uint64)disk.pages) >> PGSHIFT;
    80005f42:	0001e717          	auipc	a4,0x1e
    80005f46:	0be70713          	addi	a4,a4,190 # 80024000 <disk>
    80005f4a:	00c75793          	srli	a5,a4,0xc
    80005f4e:	2781                	sext.w	a5,a5
    80005f50:	c0bc                	sw	a5,64(s1)
  disk.desc = (struct VRingDesc *) disk.pages;
    80005f52:	00020797          	auipc	a5,0x20
    80005f56:	0ae78793          	addi	a5,a5,174 # 80026000 <disk+0x2000>
    80005f5a:	e398                	sd	a4,0(a5)
  disk.avail = (uint16*)(((char*)disk.desc) + NUM*sizeof(struct VRingDesc));
    80005f5c:	0001e717          	auipc	a4,0x1e
    80005f60:	12470713          	addi	a4,a4,292 # 80024080 <disk+0x80>
    80005f64:	e798                	sd	a4,8(a5)
  disk.used = (struct UsedArea *) (disk.pages + PGSIZE);
    80005f66:	0001f717          	auipc	a4,0x1f
    80005f6a:	09a70713          	addi	a4,a4,154 # 80025000 <disk+0x1000>
    80005f6e:	eb98                	sd	a4,16(a5)
    disk.free[i] = 1;
    80005f70:	4705                	li	a4,1
    80005f72:	00e78c23          	sb	a4,24(a5)
    80005f76:	00e78ca3          	sb	a4,25(a5)
    80005f7a:	00e78d23          	sb	a4,26(a5)
    80005f7e:	00e78da3          	sb	a4,27(a5)
    80005f82:	00e78e23          	sb	a4,28(a5)
    80005f86:	00e78ea3          	sb	a4,29(a5)
    80005f8a:	00e78f23          	sb	a4,30(a5)
    80005f8e:	00e78fa3          	sb	a4,31(a5)
}
    80005f92:	60e2                	ld	ra,24(sp)
    80005f94:	6442                	ld	s0,16(sp)
    80005f96:	64a2                	ld	s1,8(sp)
    80005f98:	6105                	addi	sp,sp,32
    80005f9a:	8082                	ret
    panic("could not find virtio disk");
    80005f9c:	00003517          	auipc	a0,0x3
    80005fa0:	82450513          	addi	a0,a0,-2012 # 800087c0 <syscalls+0x380>
    80005fa4:	ffffa097          	auipc	ra,0xffffa
    80005fa8:	5a4080e7          	jalr	1444(ra) # 80000548 <panic>
    panic("virtio disk has no queue 0");
    80005fac:	00003517          	auipc	a0,0x3
    80005fb0:	83450513          	addi	a0,a0,-1996 # 800087e0 <syscalls+0x3a0>
    80005fb4:	ffffa097          	auipc	ra,0xffffa
    80005fb8:	594080e7          	jalr	1428(ra) # 80000548 <panic>
    panic("virtio disk max queue too short");
    80005fbc:	00003517          	auipc	a0,0x3
    80005fc0:	84450513          	addi	a0,a0,-1980 # 80008800 <syscalls+0x3c0>
    80005fc4:	ffffa097          	auipc	ra,0xffffa
    80005fc8:	584080e7          	jalr	1412(ra) # 80000548 <panic>

0000000080005fcc <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80005fcc:	7119                	addi	sp,sp,-128
    80005fce:	fc86                	sd	ra,120(sp)
    80005fd0:	f8a2                	sd	s0,112(sp)
    80005fd2:	f4a6                	sd	s1,104(sp)
    80005fd4:	f0ca                	sd	s2,96(sp)
    80005fd6:	ecce                	sd	s3,88(sp)
    80005fd8:	e8d2                	sd	s4,80(sp)
    80005fda:	e4d6                	sd	s5,72(sp)
    80005fdc:	e0da                	sd	s6,64(sp)
    80005fde:	fc5e                	sd	s7,56(sp)
    80005fe0:	f862                	sd	s8,48(sp)
    80005fe2:	f466                	sd	s9,40(sp)
    80005fe4:	f06a                	sd	s10,32(sp)
    80005fe6:	0100                	addi	s0,sp,128
    80005fe8:	892a                	mv	s2,a0
    80005fea:	8d2e                	mv	s10,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80005fec:	00c52c83          	lw	s9,12(a0)
    80005ff0:	001c9c9b          	slliw	s9,s9,0x1
    80005ff4:	1c82                	slli	s9,s9,0x20
    80005ff6:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    80005ffa:	00020517          	auipc	a0,0x20
    80005ffe:	0ae50513          	addi	a0,a0,174 # 800260a8 <disk+0x20a8>
    80006002:	ffffb097          	auipc	ra,0xffffb
    80006006:	c8c080e7          	jalr	-884(ra) # 80000c8e <acquire>
  for(int i = 0; i < 3; i++){
    8000600a:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    8000600c:	4c21                	li	s8,8
      disk.free[i] = 0;
    8000600e:	0001eb97          	auipc	s7,0x1e
    80006012:	ff2b8b93          	addi	s7,s7,-14 # 80024000 <disk>
    80006016:	6b09                	lui	s6,0x2
  for(int i = 0; i < 3; i++){
    80006018:	4a8d                	li	s5,3
  for(int i = 0; i < NUM; i++){
    8000601a:	8a4e                	mv	s4,s3
    8000601c:	a051                	j	800060a0 <virtio_disk_rw+0xd4>
      disk.free[i] = 0;
    8000601e:	00fb86b3          	add	a3,s7,a5
    80006022:	96da                	add	a3,a3,s6
    80006024:	00068c23          	sb	zero,24(a3)
    idx[i] = alloc_desc();
    80006028:	c21c                	sw	a5,0(a2)
    if(idx[i] < 0){
    8000602a:	0207c563          	bltz	a5,80006054 <virtio_disk_rw+0x88>
  for(int i = 0; i < 3; i++){
    8000602e:	2485                	addiw	s1,s1,1
    80006030:	0711                	addi	a4,a4,4
    80006032:	23548d63          	beq	s1,s5,8000626c <virtio_disk_rw+0x2a0>
    idx[i] = alloc_desc();
    80006036:	863a                	mv	a2,a4
  for(int i = 0; i < NUM; i++){
    80006038:	00020697          	auipc	a3,0x20
    8000603c:	fe068693          	addi	a3,a3,-32 # 80026018 <disk+0x2018>
    80006040:	87d2                	mv	a5,s4
    if(disk.free[i]){
    80006042:	0006c583          	lbu	a1,0(a3)
    80006046:	fde1                	bnez	a1,8000601e <virtio_disk_rw+0x52>
  for(int i = 0; i < NUM; i++){
    80006048:	2785                	addiw	a5,a5,1
    8000604a:	0685                	addi	a3,a3,1
    8000604c:	ff879be3          	bne	a5,s8,80006042 <virtio_disk_rw+0x76>
    idx[i] = alloc_desc();
    80006050:	57fd                	li	a5,-1
    80006052:	c21c                	sw	a5,0(a2)
      for(int j = 0; j < i; j++)
    80006054:	02905a63          	blez	s1,80006088 <virtio_disk_rw+0xbc>
        free_desc(idx[j]);
    80006058:	f9042503          	lw	a0,-112(s0)
    8000605c:	00000097          	auipc	ra,0x0
    80006060:	daa080e7          	jalr	-598(ra) # 80005e06 <free_desc>
      for(int j = 0; j < i; j++)
    80006064:	4785                	li	a5,1
    80006066:	0297d163          	bge	a5,s1,80006088 <virtio_disk_rw+0xbc>
        free_desc(idx[j]);
    8000606a:	f9442503          	lw	a0,-108(s0)
    8000606e:	00000097          	auipc	ra,0x0
    80006072:	d98080e7          	jalr	-616(ra) # 80005e06 <free_desc>
      for(int j = 0; j < i; j++)
    80006076:	4789                	li	a5,2
    80006078:	0097d863          	bge	a5,s1,80006088 <virtio_disk_rw+0xbc>
        free_desc(idx[j]);
    8000607c:	f9842503          	lw	a0,-104(s0)
    80006080:	00000097          	auipc	ra,0x0
    80006084:	d86080e7          	jalr	-634(ra) # 80005e06 <free_desc>
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80006088:	00020597          	auipc	a1,0x20
    8000608c:	02058593          	addi	a1,a1,32 # 800260a8 <disk+0x20a8>
    80006090:	00020517          	auipc	a0,0x20
    80006094:	f8850513          	addi	a0,a0,-120 # 80026018 <disk+0x2018>
    80006098:	ffffc097          	auipc	ra,0xffffc
    8000609c:	22a080e7          	jalr	554(ra) # 800022c2 <sleep>
  for(int i = 0; i < 3; i++){
    800060a0:	f9040713          	addi	a4,s0,-112
    800060a4:	84ce                	mv	s1,s3
    800060a6:	bf41                	j	80006036 <virtio_disk_rw+0x6a>
    uint32 reserved;
    uint64 sector;
  } buf0;

  if(write)
    buf0.type = VIRTIO_BLK_T_OUT; // write the disk
    800060a8:	4785                	li	a5,1
    800060aa:	f8f42023          	sw	a5,-128(s0)
  else
    buf0.type = VIRTIO_BLK_T_IN; // read the disk
  buf0.reserved = 0;
    800060ae:	f8042223          	sw	zero,-124(s0)
  buf0.sector = sector;
    800060b2:	f9943423          	sd	s9,-120(s0)

  // buf0 is on a kernel stack, which is not direct mapped,
  // thus the call to kvmpa().
  disk.desc[idx[0]].addr = (uint64) kvmpa((uint64) &buf0);
    800060b6:	f9042983          	lw	s3,-112(s0)
    800060ba:	00499493          	slli	s1,s3,0x4
    800060be:	00020a17          	auipc	s4,0x20
    800060c2:	f42a0a13          	addi	s4,s4,-190 # 80026000 <disk+0x2000>
    800060c6:	000a3a83          	ld	s5,0(s4)
    800060ca:	9aa6                	add	s5,s5,s1
    800060cc:	f8040513          	addi	a0,s0,-128
    800060d0:	ffffb097          	auipc	ra,0xffffb
    800060d4:	08e080e7          	jalr	142(ra) # 8000115e <kvmpa>
    800060d8:	00aab023          	sd	a0,0(s5)
  disk.desc[idx[0]].len = sizeof(buf0);
    800060dc:	000a3783          	ld	a5,0(s4)
    800060e0:	97a6                	add	a5,a5,s1
    800060e2:	4741                	li	a4,16
    800060e4:	c798                	sw	a4,8(a5)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800060e6:	000a3783          	ld	a5,0(s4)
    800060ea:	97a6                	add	a5,a5,s1
    800060ec:	4705                	li	a4,1
    800060ee:	00e79623          	sh	a4,12(a5)
  disk.desc[idx[0]].next = idx[1];
    800060f2:	f9442703          	lw	a4,-108(s0)
    800060f6:	000a3783          	ld	a5,0(s4)
    800060fa:	97a6                	add	a5,a5,s1
    800060fc:	00e79723          	sh	a4,14(a5)

  disk.desc[idx[1]].addr = (uint64) b->data;
    80006100:	0712                	slli	a4,a4,0x4
    80006102:	000a3783          	ld	a5,0(s4)
    80006106:	97ba                	add	a5,a5,a4
    80006108:	05890693          	addi	a3,s2,88
    8000610c:	e394                	sd	a3,0(a5)
  disk.desc[idx[1]].len = BSIZE;
    8000610e:	000a3783          	ld	a5,0(s4)
    80006112:	97ba                	add	a5,a5,a4
    80006114:	40000693          	li	a3,1024
    80006118:	c794                	sw	a3,8(a5)
  if(write)
    8000611a:	100d0a63          	beqz	s10,8000622e <virtio_disk_rw+0x262>
    disk.desc[idx[1]].flags = 0; // device reads b->data
    8000611e:	00020797          	auipc	a5,0x20
    80006122:	ee27b783          	ld	a5,-286(a5) # 80026000 <disk+0x2000>
    80006126:	97ba                	add	a5,a5,a4
    80006128:	00079623          	sh	zero,12(a5)
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    8000612c:	0001e517          	auipc	a0,0x1e
    80006130:	ed450513          	addi	a0,a0,-300 # 80024000 <disk>
    80006134:	00020797          	auipc	a5,0x20
    80006138:	ecc78793          	addi	a5,a5,-308 # 80026000 <disk+0x2000>
    8000613c:	6394                	ld	a3,0(a5)
    8000613e:	96ba                	add	a3,a3,a4
    80006140:	00c6d603          	lhu	a2,12(a3)
    80006144:	00166613          	ori	a2,a2,1
    80006148:	00c69623          	sh	a2,12(a3)
  disk.desc[idx[1]].next = idx[2];
    8000614c:	f9842683          	lw	a3,-104(s0)
    80006150:	6390                	ld	a2,0(a5)
    80006152:	9732                	add	a4,a4,a2
    80006154:	00d71723          	sh	a3,14(a4)

  disk.info[idx[0]].status = 0;
    80006158:	20098613          	addi	a2,s3,512
    8000615c:	0612                	slli	a2,a2,0x4
    8000615e:	962a                	add	a2,a2,a0
    80006160:	02060823          	sb	zero,48(a2) # 2030 <_entry-0x7fffdfd0>
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80006164:	00469713          	slli	a4,a3,0x4
    80006168:	6394                	ld	a3,0(a5)
    8000616a:	96ba                	add	a3,a3,a4
    8000616c:	6589                	lui	a1,0x2
    8000616e:	03058593          	addi	a1,a1,48 # 2030 <_entry-0x7fffdfd0>
    80006172:	94ae                	add	s1,s1,a1
    80006174:	94aa                	add	s1,s1,a0
    80006176:	e284                	sd	s1,0(a3)
  disk.desc[idx[2]].len = 1;
    80006178:	6394                	ld	a3,0(a5)
    8000617a:	96ba                	add	a3,a3,a4
    8000617c:	4585                	li	a1,1
    8000617e:	c68c                	sw	a1,8(a3)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80006180:	6394                	ld	a3,0(a5)
    80006182:	96ba                	add	a3,a3,a4
    80006184:	4509                	li	a0,2
    80006186:	00a69623          	sh	a0,12(a3)
  disk.desc[idx[2]].next = 0;
    8000618a:	6394                	ld	a3,0(a5)
    8000618c:	9736                	add	a4,a4,a3
    8000618e:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80006192:	00b92223          	sw	a1,4(s2)
  disk.info[idx[0]].b = b;
    80006196:	03263423          	sd	s2,40(a2)

  // avail[0] is flags
  // avail[1] tells the device how far to look in avail[2...].
  // avail[2...] are desc[] indices the device should process.
  // we only tell device the first index in our chain of descriptors.
  disk.avail[2 + (disk.avail[1] % NUM)] = idx[0];
    8000619a:	6794                	ld	a3,8(a5)
    8000619c:	0026d703          	lhu	a4,2(a3)
    800061a0:	8b1d                	andi	a4,a4,7
    800061a2:	2709                	addiw	a4,a4,2
    800061a4:	0706                	slli	a4,a4,0x1
    800061a6:	9736                	add	a4,a4,a3
    800061a8:	01371023          	sh	s3,0(a4)
  __sync_synchronize();
    800061ac:	0ff0000f          	fence
  disk.avail[1] = disk.avail[1] + 1;
    800061b0:	6798                	ld	a4,8(a5)
    800061b2:	00275783          	lhu	a5,2(a4)
    800061b6:	2785                	addiw	a5,a5,1
    800061b8:	00f71123          	sh	a5,2(a4)

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    800061bc:	100017b7          	lui	a5,0x10001
    800061c0:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    800061c4:	00492703          	lw	a4,4(s2)
    800061c8:	4785                	li	a5,1
    800061ca:	02f71163          	bne	a4,a5,800061ec <virtio_disk_rw+0x220>
    sleep(b, &disk.vdisk_lock);
    800061ce:	00020997          	auipc	s3,0x20
    800061d2:	eda98993          	addi	s3,s3,-294 # 800260a8 <disk+0x20a8>
  while(b->disk == 1) {
    800061d6:	4485                	li	s1,1
    sleep(b, &disk.vdisk_lock);
    800061d8:	85ce                	mv	a1,s3
    800061da:	854a                	mv	a0,s2
    800061dc:	ffffc097          	auipc	ra,0xffffc
    800061e0:	0e6080e7          	jalr	230(ra) # 800022c2 <sleep>
  while(b->disk == 1) {
    800061e4:	00492783          	lw	a5,4(s2)
    800061e8:	fe9788e3          	beq	a5,s1,800061d8 <virtio_disk_rw+0x20c>
  }

  disk.info[idx[0]].b = 0;
    800061ec:	f9042483          	lw	s1,-112(s0)
    800061f0:	20048793          	addi	a5,s1,512 # 10001200 <_entry-0x6fffee00>
    800061f4:	00479713          	slli	a4,a5,0x4
    800061f8:	0001e797          	auipc	a5,0x1e
    800061fc:	e0878793          	addi	a5,a5,-504 # 80024000 <disk>
    80006200:	97ba                	add	a5,a5,a4
    80006202:	0207b423          	sd	zero,40(a5)
    if(disk.desc[i].flags & VRING_DESC_F_NEXT)
    80006206:	00020917          	auipc	s2,0x20
    8000620a:	dfa90913          	addi	s2,s2,-518 # 80026000 <disk+0x2000>
    free_desc(i);
    8000620e:	8526                	mv	a0,s1
    80006210:	00000097          	auipc	ra,0x0
    80006214:	bf6080e7          	jalr	-1034(ra) # 80005e06 <free_desc>
    if(disk.desc[i].flags & VRING_DESC_F_NEXT)
    80006218:	0492                	slli	s1,s1,0x4
    8000621a:	00093783          	ld	a5,0(s2)
    8000621e:	94be                	add	s1,s1,a5
    80006220:	00c4d783          	lhu	a5,12(s1)
    80006224:	8b85                	andi	a5,a5,1
    80006226:	cf89                	beqz	a5,80006240 <virtio_disk_rw+0x274>
      i = disk.desc[i].next;
    80006228:	00e4d483          	lhu	s1,14(s1)
    free_desc(i);
    8000622c:	b7cd                	j	8000620e <virtio_disk_rw+0x242>
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
    8000622e:	00020797          	auipc	a5,0x20
    80006232:	dd27b783          	ld	a5,-558(a5) # 80026000 <disk+0x2000>
    80006236:	97ba                	add	a5,a5,a4
    80006238:	4689                	li	a3,2
    8000623a:	00d79623          	sh	a3,12(a5)
    8000623e:	b5fd                	j	8000612c <virtio_disk_rw+0x160>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80006240:	00020517          	auipc	a0,0x20
    80006244:	e6850513          	addi	a0,a0,-408 # 800260a8 <disk+0x20a8>
    80006248:	ffffb097          	auipc	ra,0xffffb
    8000624c:	afa080e7          	jalr	-1286(ra) # 80000d42 <release>
}
    80006250:	70e6                	ld	ra,120(sp)
    80006252:	7446                	ld	s0,112(sp)
    80006254:	74a6                	ld	s1,104(sp)
    80006256:	7906                	ld	s2,96(sp)
    80006258:	69e6                	ld	s3,88(sp)
    8000625a:	6a46                	ld	s4,80(sp)
    8000625c:	6aa6                	ld	s5,72(sp)
    8000625e:	6b06                	ld	s6,64(sp)
    80006260:	7be2                	ld	s7,56(sp)
    80006262:	7c42                	ld	s8,48(sp)
    80006264:	7ca2                	ld	s9,40(sp)
    80006266:	7d02                	ld	s10,32(sp)
    80006268:	6109                	addi	sp,sp,128
    8000626a:	8082                	ret
  if(write)
    8000626c:	e20d1ee3          	bnez	s10,800060a8 <virtio_disk_rw+0xdc>
    buf0.type = VIRTIO_BLK_T_IN; // read the disk
    80006270:	f8042023          	sw	zero,-128(s0)
    80006274:	bd2d                	j	800060ae <virtio_disk_rw+0xe2>

0000000080006276 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80006276:	1101                	addi	sp,sp,-32
    80006278:	ec06                	sd	ra,24(sp)
    8000627a:	e822                	sd	s0,16(sp)
    8000627c:	e426                	sd	s1,8(sp)
    8000627e:	e04a                	sd	s2,0(sp)
    80006280:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80006282:	00020517          	auipc	a0,0x20
    80006286:	e2650513          	addi	a0,a0,-474 # 800260a8 <disk+0x20a8>
    8000628a:	ffffb097          	auipc	ra,0xffffb
    8000628e:	a04080e7          	jalr	-1532(ra) # 80000c8e <acquire>

  while((disk.used_idx % NUM) != (disk.used->id % NUM)){
    80006292:	00020717          	auipc	a4,0x20
    80006296:	d6e70713          	addi	a4,a4,-658 # 80026000 <disk+0x2000>
    8000629a:	02075783          	lhu	a5,32(a4)
    8000629e:	6b18                	ld	a4,16(a4)
    800062a0:	00275683          	lhu	a3,2(a4)
    800062a4:	8ebd                	xor	a3,a3,a5
    800062a6:	8a9d                	andi	a3,a3,7
    800062a8:	cab9                	beqz	a3,800062fe <virtio_disk_intr+0x88>
    int id = disk.used->elems[disk.used_idx].id;

    if(disk.info[id].status != 0)
    800062aa:	0001e917          	auipc	s2,0x1e
    800062ae:	d5690913          	addi	s2,s2,-682 # 80024000 <disk>
      panic("virtio_disk_intr status");
    
    disk.info[id].b->disk = 0;   // disk is done with buf
    wakeup(disk.info[id].b);

    disk.used_idx = (disk.used_idx + 1) % NUM;
    800062b2:	00020497          	auipc	s1,0x20
    800062b6:	d4e48493          	addi	s1,s1,-690 # 80026000 <disk+0x2000>
    int id = disk.used->elems[disk.used_idx].id;
    800062ba:	078e                	slli	a5,a5,0x3
    800062bc:	97ba                	add	a5,a5,a4
    800062be:	43dc                	lw	a5,4(a5)
    if(disk.info[id].status != 0)
    800062c0:	20078713          	addi	a4,a5,512
    800062c4:	0712                	slli	a4,a4,0x4
    800062c6:	974a                	add	a4,a4,s2
    800062c8:	03074703          	lbu	a4,48(a4)
    800062cc:	ef21                	bnez	a4,80006324 <virtio_disk_intr+0xae>
    disk.info[id].b->disk = 0;   // disk is done with buf
    800062ce:	20078793          	addi	a5,a5,512
    800062d2:	0792                	slli	a5,a5,0x4
    800062d4:	97ca                	add	a5,a5,s2
    800062d6:	7798                	ld	a4,40(a5)
    800062d8:	00072223          	sw	zero,4(a4)
    wakeup(disk.info[id].b);
    800062dc:	7788                	ld	a0,40(a5)
    800062de:	ffffc097          	auipc	ra,0xffffc
    800062e2:	16a080e7          	jalr	362(ra) # 80002448 <wakeup>
    disk.used_idx = (disk.used_idx + 1) % NUM;
    800062e6:	0204d783          	lhu	a5,32(s1)
    800062ea:	2785                	addiw	a5,a5,1
    800062ec:	8b9d                	andi	a5,a5,7
    800062ee:	02f49023          	sh	a5,32(s1)
  while((disk.used_idx % NUM) != (disk.used->id % NUM)){
    800062f2:	6898                	ld	a4,16(s1)
    800062f4:	00275683          	lhu	a3,2(a4)
    800062f8:	8a9d                	andi	a3,a3,7
    800062fa:	fcf690e3          	bne	a3,a5,800062ba <virtio_disk_intr+0x44>
  }
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    800062fe:	10001737          	lui	a4,0x10001
    80006302:	533c                	lw	a5,96(a4)
    80006304:	8b8d                	andi	a5,a5,3
    80006306:	d37c                	sw	a5,100(a4)

  release(&disk.vdisk_lock);
    80006308:	00020517          	auipc	a0,0x20
    8000630c:	da050513          	addi	a0,a0,-608 # 800260a8 <disk+0x20a8>
    80006310:	ffffb097          	auipc	ra,0xffffb
    80006314:	a32080e7          	jalr	-1486(ra) # 80000d42 <release>
}
    80006318:	60e2                	ld	ra,24(sp)
    8000631a:	6442                	ld	s0,16(sp)
    8000631c:	64a2                	ld	s1,8(sp)
    8000631e:	6902                	ld	s2,0(sp)
    80006320:	6105                	addi	sp,sp,32
    80006322:	8082                	ret
      panic("virtio_disk_intr status");
    80006324:	00002517          	auipc	a0,0x2
    80006328:	4fc50513          	addi	a0,a0,1276 # 80008820 <syscalls+0x3e0>
    8000632c:	ffffa097          	auipc	ra,0xffffa
    80006330:	21c080e7          	jalr	540(ra) # 80000548 <panic>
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

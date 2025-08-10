
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
    80000000:	00009117          	auipc	sp,0x9
    80000004:	17010113          	addi	sp,sp,368 # 80009170 <stack0>
    80000008:	6505                	lui	a0,0x1
    8000000a:	f14025f3          	csrr	a1,mhartid
    8000000e:	0585                	addi	a1,a1,1
    80000010:	02b50533          	mul	a0,a0,a1
    80000014:	912a                	add	sp,sp,a0
    80000016:	078000ef          	jal	ra,8000008e <start>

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
    80000026:	0007869b          	sext.w	a3,a5

  // ask the CLINT for a timer interrupt.
  int interval = 1000000; // cycles; about 1/10th second in qemu.
  *(uint64*)CLINT_MTIMECMP(id) = *(uint64*)CLINT_MTIME + interval;
    8000002a:	0037979b          	slliw	a5,a5,0x3
    8000002e:	02004737          	lui	a4,0x2004
    80000032:	97ba                	add	a5,a5,a4
    80000034:	0200c737          	lui	a4,0x200c
    80000038:	ff873583          	ld	a1,-8(a4) # 200bff8 <_entry-0x7dff4008>
    8000003c:	000f4637          	lui	a2,0xf4
    80000040:	24060613          	addi	a2,a2,576 # f4240 <_entry-0x7ff0bdc0>
    80000044:	95b2                	add	a1,a1,a2
    80000046:	e38c                	sd	a1,0(a5)

  // prepare information in scratch[] for timervec.
  // scratch[0..2] : space for timervec to save registers.
  // scratch[3] : address of CLINT MTIMECMP register.
  // scratch[4] : desired interval (in cycles) between timer interrupts.
  uint64 *scratch = &timer_scratch[id][0];
    80000048:	00269713          	slli	a4,a3,0x2
    8000004c:	9736                	add	a4,a4,a3
    8000004e:	00371693          	slli	a3,a4,0x3
    80000052:	00009717          	auipc	a4,0x9
    80000056:	fde70713          	addi	a4,a4,-34 # 80009030 <timer_scratch>
    8000005a:	9736                	add	a4,a4,a3
  scratch[3] = CLINT_MTIMECMP(id);
    8000005c:	ef1c                	sd	a5,24(a4)
  scratch[4] = interval;
    8000005e:	f310                	sd	a2,32(a4)
}

static inline void 
w_mscratch(uint64 x)
{
  asm volatile("csrw mscratch, %0" : : "r" (x));
    80000060:	34071073          	csrw	mscratch,a4
  asm volatile("csrw mtvec, %0" : : "r" (x));
    80000064:	00006797          	auipc	a5,0x6
    80000068:	17c78793          	addi	a5,a5,380 # 800061e0 <timervec>
    8000006c:	30579073          	csrw	mtvec,a5
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000070:	300027f3          	csrr	a5,mstatus

  // set the machine-mode trap handler.
  w_mtvec((uint64)timervec);

  // enable machine-mode interrupts.
  w_mstatus(r_mstatus() | MSTATUS_MIE);
    80000074:	0087e793          	ori	a5,a5,8
  asm volatile("csrw mstatus, %0" : : "r" (x));
    80000078:	30079073          	csrw	mstatus,a5
  asm volatile("csrr %0, mie" : "=r" (x) );
    8000007c:	304027f3          	csrr	a5,mie

  // enable machine-mode timer interrupts.
  w_mie(r_mie() | MIE_MTIE);
    80000080:	0807e793          	ori	a5,a5,128
  asm volatile("csrw mie, %0" : : "r" (x));
    80000084:	30479073          	csrw	mie,a5
}
    80000088:	6422                	ld	s0,8(sp)
    8000008a:	0141                	addi	sp,sp,16
    8000008c:	8082                	ret

000000008000008e <start>:
{
    8000008e:	1141                	addi	sp,sp,-16
    80000090:	e406                	sd	ra,8(sp)
    80000092:	e022                	sd	s0,0(sp)
    80000094:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000096:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    8000009a:	7779                	lui	a4,0xffffe
    8000009c:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffd37d7>
    800000a0:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    800000a2:	6705                	lui	a4,0x1
    800000a4:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    800000a8:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    800000aa:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    800000ae:	00001797          	auipc	a5,0x1
    800000b2:	28078793          	addi	a5,a5,640 # 8000132e <main>
    800000b6:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    800000ba:	4781                	li	a5,0
    800000bc:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    800000c0:	67c1                	lui	a5,0x10
    800000c2:	17fd                	addi	a5,a5,-1
    800000c4:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    800000c8:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    800000cc:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE | SIE_SSIE);
    800000d0:	2227e793          	ori	a5,a5,546
  asm volatile("csrw sie, %0" : : "r" (x));
    800000d4:	10479073          	csrw	sie,a5
  timerinit();
    800000d8:	00000097          	auipc	ra,0x0
    800000dc:	f44080e7          	jalr	-188(ra) # 8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000e0:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000e4:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000e6:	823e                	mv	tp,a5
  asm volatile("mret");
    800000e8:	30200073          	mret
}
    800000ec:	60a2                	ld	ra,8(sp)
    800000ee:	6402                	ld	s0,0(sp)
    800000f0:	0141                	addi	sp,sp,16
    800000f2:	8082                	ret

00000000800000f4 <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000f4:	715d                	addi	sp,sp,-80
    800000f6:	e486                	sd	ra,72(sp)
    800000f8:	e0a2                	sd	s0,64(sp)
    800000fa:	fc26                	sd	s1,56(sp)
    800000fc:	f84a                	sd	s2,48(sp)
    800000fe:	f44e                	sd	s3,40(sp)
    80000100:	f052                	sd	s4,32(sp)
    80000102:	ec56                	sd	s5,24(sp)
    80000104:	0880                	addi	s0,sp,80
    80000106:	8a2a                	mv	s4,a0
    80000108:	84ae                	mv	s1,a1
    8000010a:	89b2                	mv	s3,a2
  int i;

  acquire(&cons.lock);
    8000010c:	00011517          	auipc	a0,0x11
    80000110:	06450513          	addi	a0,a0,100 # 80011170 <cons>
    80000114:	00001097          	auipc	ra,0x1
    80000118:	c88080e7          	jalr	-888(ra) # 80000d9c <acquire>
  for(i = 0; i < n; i++){
    8000011c:	05305b63          	blez	s3,80000172 <consolewrite+0x7e>
    80000120:	4901                	li	s2,0
    char c;
    if(either_copyin(&c, user_src, src+i, 1) == -1)
    80000122:	5afd                	li	s5,-1
    80000124:	4685                	li	a3,1
    80000126:	8626                	mv	a2,s1
    80000128:	85d2                	mv	a1,s4
    8000012a:	fbf40513          	addi	a0,s0,-65
    8000012e:	00002097          	auipc	ra,0x2
    80000132:	77e080e7          	jalr	1918(ra) # 800028ac <either_copyin>
    80000136:	01550c63          	beq	a0,s5,8000014e <consolewrite+0x5a>
      break;
    uartputc(c);
    8000013a:	fbf44503          	lbu	a0,-65(s0)
    8000013e:	00000097          	auipc	ra,0x0
    80000142:	7aa080e7          	jalr	1962(ra) # 800008e8 <uartputc>
  for(i = 0; i < n; i++){
    80000146:	2905                	addiw	s2,s2,1
    80000148:	0485                	addi	s1,s1,1
    8000014a:	fd299de3          	bne	s3,s2,80000124 <consolewrite+0x30>
  }
  release(&cons.lock);
    8000014e:	00011517          	auipc	a0,0x11
    80000152:	02250513          	addi	a0,a0,34 # 80011170 <cons>
    80000156:	00001097          	auipc	ra,0x1
    8000015a:	d16080e7          	jalr	-746(ra) # 80000e6c <release>

  return i;
}
    8000015e:	854a                	mv	a0,s2
    80000160:	60a6                	ld	ra,72(sp)
    80000162:	6406                	ld	s0,64(sp)
    80000164:	74e2                	ld	s1,56(sp)
    80000166:	7942                	ld	s2,48(sp)
    80000168:	79a2                	ld	s3,40(sp)
    8000016a:	7a02                	ld	s4,32(sp)
    8000016c:	6ae2                	ld	s5,24(sp)
    8000016e:	6161                	addi	sp,sp,80
    80000170:	8082                	ret
  for(i = 0; i < n; i++){
    80000172:	4901                	li	s2,0
    80000174:	bfe9                	j	8000014e <consolewrite+0x5a>

0000000080000176 <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    80000176:	7119                	addi	sp,sp,-128
    80000178:	fc86                	sd	ra,120(sp)
    8000017a:	f8a2                	sd	s0,112(sp)
    8000017c:	f4a6                	sd	s1,104(sp)
    8000017e:	f0ca                	sd	s2,96(sp)
    80000180:	ecce                	sd	s3,88(sp)
    80000182:	e8d2                	sd	s4,80(sp)
    80000184:	e4d6                	sd	s5,72(sp)
    80000186:	e0da                	sd	s6,64(sp)
    80000188:	fc5e                	sd	s7,56(sp)
    8000018a:	f862                	sd	s8,48(sp)
    8000018c:	f466                	sd	s9,40(sp)
    8000018e:	f06a                	sd	s10,32(sp)
    80000190:	ec6e                	sd	s11,24(sp)
    80000192:	0100                	addi	s0,sp,128
    80000194:	8b2a                	mv	s6,a0
    80000196:	8aae                	mv	s5,a1
    80000198:	8a32                	mv	s4,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    8000019a:	00060b9b          	sext.w	s7,a2
  acquire(&cons.lock);
    8000019e:	00011517          	auipc	a0,0x11
    800001a2:	fd250513          	addi	a0,a0,-46 # 80011170 <cons>
    800001a6:	00001097          	auipc	ra,0x1
    800001aa:	bf6080e7          	jalr	-1034(ra) # 80000d9c <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    800001ae:	00011497          	auipc	s1,0x11
    800001b2:	fc248493          	addi	s1,s1,-62 # 80011170 <cons>
      if(myproc()->killed){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001b6:	89a6                	mv	s3,s1
    800001b8:	00011917          	auipc	s2,0x11
    800001bc:	05890913          	addi	s2,s2,88 # 80011210 <cons+0xa0>
    }

    c = cons.buf[cons.r++ % INPUT_BUF];

    if(c == C('D')){  // end-of-file
    800001c0:	4c91                	li	s9,4
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    800001c2:	5d7d                	li	s10,-1
      break;

    dst++;
    --n;

    if(c == '\n'){
    800001c4:	4da9                	li	s11,10
  while(n > 0){
    800001c6:	07405863          	blez	s4,80000236 <consoleread+0xc0>
    while(cons.r == cons.w){
    800001ca:	0a04a783          	lw	a5,160(s1)
    800001ce:	0a44a703          	lw	a4,164(s1)
    800001d2:	02f71463          	bne	a4,a5,800001fa <consoleread+0x84>
      if(myproc()->killed){
    800001d6:	00002097          	auipc	ra,0x2
    800001da:	c0e080e7          	jalr	-1010(ra) # 80001de4 <myproc>
    800001de:	5d1c                	lw	a5,56(a0)
    800001e0:	e7b5                	bnez	a5,8000024c <consoleread+0xd6>
      sleep(&cons.r, &cons.lock);
    800001e2:	85ce                	mv	a1,s3
    800001e4:	854a                	mv	a0,s2
    800001e6:	00002097          	auipc	ra,0x2
    800001ea:	40e080e7          	jalr	1038(ra) # 800025f4 <sleep>
    while(cons.r == cons.w){
    800001ee:	0a04a783          	lw	a5,160(s1)
    800001f2:	0a44a703          	lw	a4,164(s1)
    800001f6:	fef700e3          	beq	a4,a5,800001d6 <consoleread+0x60>
    c = cons.buf[cons.r++ % INPUT_BUF];
    800001fa:	0017871b          	addiw	a4,a5,1
    800001fe:	0ae4a023          	sw	a4,160(s1)
    80000202:	07f7f713          	andi	a4,a5,127
    80000206:	9726                	add	a4,a4,s1
    80000208:	02074703          	lbu	a4,32(a4)
    8000020c:	00070c1b          	sext.w	s8,a4
    if(c == C('D')){  // end-of-file
    80000210:	079c0663          	beq	s8,s9,8000027c <consoleread+0x106>
    cbuf = c;
    80000214:	f8e407a3          	sb	a4,-113(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000218:	4685                	li	a3,1
    8000021a:	f8f40613          	addi	a2,s0,-113
    8000021e:	85d6                	mv	a1,s5
    80000220:	855a                	mv	a0,s6
    80000222:	00002097          	auipc	ra,0x2
    80000226:	634080e7          	jalr	1588(ra) # 80002856 <either_copyout>
    8000022a:	01a50663          	beq	a0,s10,80000236 <consoleread+0xc0>
    dst++;
    8000022e:	0a85                	addi	s5,s5,1
    --n;
    80000230:	3a7d                	addiw	s4,s4,-1
    if(c == '\n'){
    80000232:	f9bc1ae3          	bne	s8,s11,800001c6 <consoleread+0x50>
      // a whole line has arrived, return to
      // the user-level read().
      break;
    }
  }
  release(&cons.lock);
    80000236:	00011517          	auipc	a0,0x11
    8000023a:	f3a50513          	addi	a0,a0,-198 # 80011170 <cons>
    8000023e:	00001097          	auipc	ra,0x1
    80000242:	c2e080e7          	jalr	-978(ra) # 80000e6c <release>

  return target - n;
    80000246:	414b853b          	subw	a0,s7,s4
    8000024a:	a811                	j	8000025e <consoleread+0xe8>
        release(&cons.lock);
    8000024c:	00011517          	auipc	a0,0x11
    80000250:	f2450513          	addi	a0,a0,-220 # 80011170 <cons>
    80000254:	00001097          	auipc	ra,0x1
    80000258:	c18080e7          	jalr	-1000(ra) # 80000e6c <release>
        return -1;
    8000025c:	557d                	li	a0,-1
}
    8000025e:	70e6                	ld	ra,120(sp)
    80000260:	7446                	ld	s0,112(sp)
    80000262:	74a6                	ld	s1,104(sp)
    80000264:	7906                	ld	s2,96(sp)
    80000266:	69e6                	ld	s3,88(sp)
    80000268:	6a46                	ld	s4,80(sp)
    8000026a:	6aa6                	ld	s5,72(sp)
    8000026c:	6b06                	ld	s6,64(sp)
    8000026e:	7be2                	ld	s7,56(sp)
    80000270:	7c42                	ld	s8,48(sp)
    80000272:	7ca2                	ld	s9,40(sp)
    80000274:	7d02                	ld	s10,32(sp)
    80000276:	6de2                	ld	s11,24(sp)
    80000278:	6109                	addi	sp,sp,128
    8000027a:	8082                	ret
      if(n < target){
    8000027c:	000a071b          	sext.w	a4,s4
    80000280:	fb777be3          	bgeu	a4,s7,80000236 <consoleread+0xc0>
        cons.r--;
    80000284:	00011717          	auipc	a4,0x11
    80000288:	f8f72623          	sw	a5,-116(a4) # 80011210 <cons+0xa0>
    8000028c:	b76d                	j	80000236 <consoleread+0xc0>

000000008000028e <consputc>:
{
    8000028e:	1141                	addi	sp,sp,-16
    80000290:	e406                	sd	ra,8(sp)
    80000292:	e022                	sd	s0,0(sp)
    80000294:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    80000296:	10000793          	li	a5,256
    8000029a:	00f50a63          	beq	a0,a5,800002ae <consputc+0x20>
    uartputc_sync(c);
    8000029e:	00000097          	auipc	ra,0x0
    800002a2:	564080e7          	jalr	1380(ra) # 80000802 <uartputc_sync>
}
    800002a6:	60a2                	ld	ra,8(sp)
    800002a8:	6402                	ld	s0,0(sp)
    800002aa:	0141                	addi	sp,sp,16
    800002ac:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    800002ae:	4521                	li	a0,8
    800002b0:	00000097          	auipc	ra,0x0
    800002b4:	552080e7          	jalr	1362(ra) # 80000802 <uartputc_sync>
    800002b8:	02000513          	li	a0,32
    800002bc:	00000097          	auipc	ra,0x0
    800002c0:	546080e7          	jalr	1350(ra) # 80000802 <uartputc_sync>
    800002c4:	4521                	li	a0,8
    800002c6:	00000097          	auipc	ra,0x0
    800002ca:	53c080e7          	jalr	1340(ra) # 80000802 <uartputc_sync>
    800002ce:	bfe1                	j	800002a6 <consputc+0x18>

00000000800002d0 <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002d0:	1101                	addi	sp,sp,-32
    800002d2:	ec06                	sd	ra,24(sp)
    800002d4:	e822                	sd	s0,16(sp)
    800002d6:	e426                	sd	s1,8(sp)
    800002d8:	e04a                	sd	s2,0(sp)
    800002da:	1000                	addi	s0,sp,32
    800002dc:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002de:	00011517          	auipc	a0,0x11
    800002e2:	e9250513          	addi	a0,a0,-366 # 80011170 <cons>
    800002e6:	00001097          	auipc	ra,0x1
    800002ea:	ab6080e7          	jalr	-1354(ra) # 80000d9c <acquire>

  switch(c){
    800002ee:	47d5                	li	a5,21
    800002f0:	0af48663          	beq	s1,a5,8000039c <consoleintr+0xcc>
    800002f4:	0297ca63          	blt	a5,s1,80000328 <consoleintr+0x58>
    800002f8:	47a1                	li	a5,8
    800002fa:	0ef48763          	beq	s1,a5,800003e8 <consoleintr+0x118>
    800002fe:	47c1                	li	a5,16
    80000300:	10f49a63          	bne	s1,a5,80000414 <consoleintr+0x144>
  case C('P'):  // Print process list.
    procdump();
    80000304:	00002097          	auipc	ra,0x2
    80000308:	5fe080e7          	jalr	1534(ra) # 80002902 <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    8000030c:	00011517          	auipc	a0,0x11
    80000310:	e6450513          	addi	a0,a0,-412 # 80011170 <cons>
    80000314:	00001097          	auipc	ra,0x1
    80000318:	b58080e7          	jalr	-1192(ra) # 80000e6c <release>
}
    8000031c:	60e2                	ld	ra,24(sp)
    8000031e:	6442                	ld	s0,16(sp)
    80000320:	64a2                	ld	s1,8(sp)
    80000322:	6902                	ld	s2,0(sp)
    80000324:	6105                	addi	sp,sp,32
    80000326:	8082                	ret
  switch(c){
    80000328:	07f00793          	li	a5,127
    8000032c:	0af48e63          	beq	s1,a5,800003e8 <consoleintr+0x118>
    if(c != 0 && cons.e-cons.r < INPUT_BUF){
    80000330:	00011717          	auipc	a4,0x11
    80000334:	e4070713          	addi	a4,a4,-448 # 80011170 <cons>
    80000338:	0a872783          	lw	a5,168(a4)
    8000033c:	0a072703          	lw	a4,160(a4)
    80000340:	9f99                	subw	a5,a5,a4
    80000342:	07f00713          	li	a4,127
    80000346:	fcf763e3          	bltu	a4,a5,8000030c <consoleintr+0x3c>
      c = (c == '\r') ? '\n' : c;
    8000034a:	47b5                	li	a5,13
    8000034c:	0cf48763          	beq	s1,a5,8000041a <consoleintr+0x14a>
      consputc(c);
    80000350:	8526                	mv	a0,s1
    80000352:	00000097          	auipc	ra,0x0
    80000356:	f3c080e7          	jalr	-196(ra) # 8000028e <consputc>
      cons.buf[cons.e++ % INPUT_BUF] = c;
    8000035a:	00011797          	auipc	a5,0x11
    8000035e:	e1678793          	addi	a5,a5,-490 # 80011170 <cons>
    80000362:	0a87a703          	lw	a4,168(a5)
    80000366:	0017069b          	addiw	a3,a4,1
    8000036a:	0006861b          	sext.w	a2,a3
    8000036e:	0ad7a423          	sw	a3,168(a5)
    80000372:	07f77713          	andi	a4,a4,127
    80000376:	97ba                	add	a5,a5,a4
    80000378:	02978023          	sb	s1,32(a5)
      if(c == '\n' || c == C('D') || cons.e == cons.r+INPUT_BUF){
    8000037c:	47a9                	li	a5,10
    8000037e:	0cf48563          	beq	s1,a5,80000448 <consoleintr+0x178>
    80000382:	4791                	li	a5,4
    80000384:	0cf48263          	beq	s1,a5,80000448 <consoleintr+0x178>
    80000388:	00011797          	auipc	a5,0x11
    8000038c:	e887a783          	lw	a5,-376(a5) # 80011210 <cons+0xa0>
    80000390:	0807879b          	addiw	a5,a5,128
    80000394:	f6f61ce3          	bne	a2,a5,8000030c <consoleintr+0x3c>
      cons.buf[cons.e++ % INPUT_BUF] = c;
    80000398:	863e                	mv	a2,a5
    8000039a:	a07d                	j	80000448 <consoleintr+0x178>
    while(cons.e != cons.w &&
    8000039c:	00011717          	auipc	a4,0x11
    800003a0:	dd470713          	addi	a4,a4,-556 # 80011170 <cons>
    800003a4:	0a872783          	lw	a5,168(a4)
    800003a8:	0a472703          	lw	a4,164(a4)
          cons.buf[(cons.e-1) % INPUT_BUF] != '\n'){
    800003ac:	00011497          	auipc	s1,0x11
    800003b0:	dc448493          	addi	s1,s1,-572 # 80011170 <cons>
    while(cons.e != cons.w &&
    800003b4:	4929                	li	s2,10
    800003b6:	f4f70be3          	beq	a4,a5,8000030c <consoleintr+0x3c>
          cons.buf[(cons.e-1) % INPUT_BUF] != '\n'){
    800003ba:	37fd                	addiw	a5,a5,-1
    800003bc:	07f7f713          	andi	a4,a5,127
    800003c0:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    800003c2:	02074703          	lbu	a4,32(a4)
    800003c6:	f52703e3          	beq	a4,s2,8000030c <consoleintr+0x3c>
      cons.e--;
    800003ca:	0af4a423          	sw	a5,168(s1)
      consputc(BACKSPACE);
    800003ce:	10000513          	li	a0,256
    800003d2:	00000097          	auipc	ra,0x0
    800003d6:	ebc080e7          	jalr	-324(ra) # 8000028e <consputc>
    while(cons.e != cons.w &&
    800003da:	0a84a783          	lw	a5,168(s1)
    800003de:	0a44a703          	lw	a4,164(s1)
    800003e2:	fcf71ce3          	bne	a4,a5,800003ba <consoleintr+0xea>
    800003e6:	b71d                	j	8000030c <consoleintr+0x3c>
    if(cons.e != cons.w){
    800003e8:	00011717          	auipc	a4,0x11
    800003ec:	d8870713          	addi	a4,a4,-632 # 80011170 <cons>
    800003f0:	0a872783          	lw	a5,168(a4)
    800003f4:	0a472703          	lw	a4,164(a4)
    800003f8:	f0f70ae3          	beq	a4,a5,8000030c <consoleintr+0x3c>
      cons.e--;
    800003fc:	37fd                	addiw	a5,a5,-1
    800003fe:	00011717          	auipc	a4,0x11
    80000402:	e0f72d23          	sw	a5,-486(a4) # 80011218 <cons+0xa8>
      consputc(BACKSPACE);
    80000406:	10000513          	li	a0,256
    8000040a:	00000097          	auipc	ra,0x0
    8000040e:	e84080e7          	jalr	-380(ra) # 8000028e <consputc>
    80000412:	bded                	j	8000030c <consoleintr+0x3c>
    if(c != 0 && cons.e-cons.r < INPUT_BUF){
    80000414:	ee048ce3          	beqz	s1,8000030c <consoleintr+0x3c>
    80000418:	bf21                	j	80000330 <consoleintr+0x60>
      consputc(c);
    8000041a:	4529                	li	a0,10
    8000041c:	00000097          	auipc	ra,0x0
    80000420:	e72080e7          	jalr	-398(ra) # 8000028e <consputc>
      cons.buf[cons.e++ % INPUT_BUF] = c;
    80000424:	00011797          	auipc	a5,0x11
    80000428:	d4c78793          	addi	a5,a5,-692 # 80011170 <cons>
    8000042c:	0a87a703          	lw	a4,168(a5)
    80000430:	0017069b          	addiw	a3,a4,1
    80000434:	0006861b          	sext.w	a2,a3
    80000438:	0ad7a423          	sw	a3,168(a5)
    8000043c:	07f77713          	andi	a4,a4,127
    80000440:	97ba                	add	a5,a5,a4
    80000442:	4729                	li	a4,10
    80000444:	02e78023          	sb	a4,32(a5)
        cons.w = cons.e;
    80000448:	00011797          	auipc	a5,0x11
    8000044c:	dcc7a623          	sw	a2,-564(a5) # 80011214 <cons+0xa4>
        wakeup(&cons.r);
    80000450:	00011517          	auipc	a0,0x11
    80000454:	dc050513          	addi	a0,a0,-576 # 80011210 <cons+0xa0>
    80000458:	00002097          	auipc	ra,0x2
    8000045c:	322080e7          	jalr	802(ra) # 8000277a <wakeup>
    80000460:	b575                	j	8000030c <consoleintr+0x3c>

0000000080000462 <consoleinit>:

void
consoleinit(void)
{
    80000462:	1141                	addi	sp,sp,-16
    80000464:	e406                	sd	ra,8(sp)
    80000466:	e022                	sd	s0,0(sp)
    80000468:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000046a:	00008597          	auipc	a1,0x8
    8000046e:	ba658593          	addi	a1,a1,-1114 # 80008010 <etext+0x10>
    80000472:	00011517          	auipc	a0,0x11
    80000476:	cfe50513          	addi	a0,a0,-770 # 80011170 <cons>
    8000047a:	00001097          	auipc	ra,0x1
    8000047e:	a9e080e7          	jalr	-1378(ra) # 80000f18 <initlock>

  uartinit();
    80000482:	00000097          	auipc	ra,0x0
    80000486:	330080e7          	jalr	816(ra) # 800007b2 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    8000048a:	00026797          	auipc	a5,0x26
    8000048e:	a9678793          	addi	a5,a5,-1386 # 80025f20 <devsw>
    80000492:	00000717          	auipc	a4,0x0
    80000496:	ce470713          	addi	a4,a4,-796 # 80000176 <consoleread>
    8000049a:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    8000049c:	00000717          	auipc	a4,0x0
    800004a0:	c5870713          	addi	a4,a4,-936 # 800000f4 <consolewrite>
    800004a4:	ef98                	sd	a4,24(a5)
}
    800004a6:	60a2                	ld	ra,8(sp)
    800004a8:	6402                	ld	s0,0(sp)
    800004aa:	0141                	addi	sp,sp,16
    800004ac:	8082                	ret

00000000800004ae <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(int xx, int base, int sign)
{
    800004ae:	7179                	addi	sp,sp,-48
    800004b0:	f406                	sd	ra,40(sp)
    800004b2:	f022                	sd	s0,32(sp)
    800004b4:	ec26                	sd	s1,24(sp)
    800004b6:	e84a                	sd	s2,16(sp)
    800004b8:	1800                	addi	s0,sp,48
  char buf[16];
  int i;
  uint x;

  if(sign && (sign = xx < 0))
    800004ba:	c219                	beqz	a2,800004c0 <printint+0x12>
    800004bc:	08054663          	bltz	a0,80000548 <printint+0x9a>
    x = -xx;
  else
    x = xx;
    800004c0:	2501                	sext.w	a0,a0
    800004c2:	4881                	li	a7,0
    800004c4:	fd040693          	addi	a3,s0,-48

  i = 0;
    800004c8:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    800004ca:	2581                	sext.w	a1,a1
    800004cc:	00008617          	auipc	a2,0x8
    800004d0:	b7460613          	addi	a2,a2,-1164 # 80008040 <digits>
    800004d4:	883a                	mv	a6,a4
    800004d6:	2705                	addiw	a4,a4,1
    800004d8:	02b577bb          	remuw	a5,a0,a1
    800004dc:	1782                	slli	a5,a5,0x20
    800004de:	9381                	srli	a5,a5,0x20
    800004e0:	97b2                	add	a5,a5,a2
    800004e2:	0007c783          	lbu	a5,0(a5)
    800004e6:	00f68023          	sb	a5,0(a3)
  } while((x /= base) != 0);
    800004ea:	0005079b          	sext.w	a5,a0
    800004ee:	02b5553b          	divuw	a0,a0,a1
    800004f2:	0685                	addi	a3,a3,1
    800004f4:	feb7f0e3          	bgeu	a5,a1,800004d4 <printint+0x26>

  if(sign)
    800004f8:	00088b63          	beqz	a7,8000050e <printint+0x60>
    buf[i++] = '-';
    800004fc:	fe040793          	addi	a5,s0,-32
    80000500:	973e                	add	a4,a4,a5
    80000502:	02d00793          	li	a5,45
    80000506:	fef70823          	sb	a5,-16(a4)
    8000050a:	0028071b          	addiw	a4,a6,2

  while(--i >= 0)
    8000050e:	02e05763          	blez	a4,8000053c <printint+0x8e>
    80000512:	fd040793          	addi	a5,s0,-48
    80000516:	00e784b3          	add	s1,a5,a4
    8000051a:	fff78913          	addi	s2,a5,-1
    8000051e:	993a                	add	s2,s2,a4
    80000520:	377d                	addiw	a4,a4,-1
    80000522:	1702                	slli	a4,a4,0x20
    80000524:	9301                	srli	a4,a4,0x20
    80000526:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    8000052a:	fff4c503          	lbu	a0,-1(s1)
    8000052e:	00000097          	auipc	ra,0x0
    80000532:	d60080e7          	jalr	-672(ra) # 8000028e <consputc>
  while(--i >= 0)
    80000536:	14fd                	addi	s1,s1,-1
    80000538:	ff2499e3          	bne	s1,s2,8000052a <printint+0x7c>
}
    8000053c:	70a2                	ld	ra,40(sp)
    8000053e:	7402                	ld	s0,32(sp)
    80000540:	64e2                	ld	s1,24(sp)
    80000542:	6942                	ld	s2,16(sp)
    80000544:	6145                	addi	sp,sp,48
    80000546:	8082                	ret
    x = -xx;
    80000548:	40a0053b          	negw	a0,a0
  if(sign && (sign = xx < 0))
    8000054c:	4885                	li	a7,1
    x = -xx;
    8000054e:	bf9d                	j	800004c4 <printint+0x16>

0000000080000550 <panic>:
    release(&pr.lock);
}

void
panic(char *s)
{
    80000550:	1101                	addi	sp,sp,-32
    80000552:	ec06                	sd	ra,24(sp)
    80000554:	e822                	sd	s0,16(sp)
    80000556:	e426                	sd	s1,8(sp)
    80000558:	1000                	addi	s0,sp,32
    8000055a:	84aa                	mv	s1,a0
  pr.locking = 0;
    8000055c:	00011797          	auipc	a5,0x11
    80000560:	ce07a223          	sw	zero,-796(a5) # 80011240 <pr+0x20>
  printf("panic: ");
    80000564:	00008517          	auipc	a0,0x8
    80000568:	ab450513          	addi	a0,a0,-1356 # 80008018 <etext+0x18>
    8000056c:	00000097          	auipc	ra,0x0
    80000570:	02e080e7          	jalr	46(ra) # 8000059a <printf>
  printf(s);
    80000574:	8526                	mv	a0,s1
    80000576:	00000097          	auipc	ra,0x0
    8000057a:	024080e7          	jalr	36(ra) # 8000059a <printf>
  printf("\n");
    8000057e:	00008517          	auipc	a0,0x8
    80000582:	bf250513          	addi	a0,a0,-1038 # 80008170 <digits+0x130>
    80000586:	00000097          	auipc	ra,0x0
    8000058a:	014080e7          	jalr	20(ra) # 8000059a <printf>
  panicked = 1; // freeze uart output from other CPUs
    8000058e:	4785                	li	a5,1
    80000590:	00009717          	auipc	a4,0x9
    80000594:	a6f72823          	sw	a5,-1424(a4) # 80009000 <panicked>
  for(;;)
    80000598:	a001                	j	80000598 <panic+0x48>

000000008000059a <printf>:
{
    8000059a:	7131                	addi	sp,sp,-192
    8000059c:	fc86                	sd	ra,120(sp)
    8000059e:	f8a2                	sd	s0,112(sp)
    800005a0:	f4a6                	sd	s1,104(sp)
    800005a2:	f0ca                	sd	s2,96(sp)
    800005a4:	ecce                	sd	s3,88(sp)
    800005a6:	e8d2                	sd	s4,80(sp)
    800005a8:	e4d6                	sd	s5,72(sp)
    800005aa:	e0da                	sd	s6,64(sp)
    800005ac:	fc5e                	sd	s7,56(sp)
    800005ae:	f862                	sd	s8,48(sp)
    800005b0:	f466                	sd	s9,40(sp)
    800005b2:	f06a                	sd	s10,32(sp)
    800005b4:	ec6e                	sd	s11,24(sp)
    800005b6:	0100                	addi	s0,sp,128
    800005b8:	8a2a                	mv	s4,a0
    800005ba:	e40c                	sd	a1,8(s0)
    800005bc:	e810                	sd	a2,16(s0)
    800005be:	ec14                	sd	a3,24(s0)
    800005c0:	f018                	sd	a4,32(s0)
    800005c2:	f41c                	sd	a5,40(s0)
    800005c4:	03043823          	sd	a6,48(s0)
    800005c8:	03143c23          	sd	a7,56(s0)
  locking = pr.locking;
    800005cc:	00011d97          	auipc	s11,0x11
    800005d0:	c74dad83          	lw	s11,-908(s11) # 80011240 <pr+0x20>
  if(locking)
    800005d4:	020d9b63          	bnez	s11,8000060a <printf+0x70>
  if (fmt == 0)
    800005d8:	040a0263          	beqz	s4,8000061c <printf+0x82>
  va_start(ap, fmt);
    800005dc:	00840793          	addi	a5,s0,8
    800005e0:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    800005e4:	000a4503          	lbu	a0,0(s4)
    800005e8:	16050263          	beqz	a0,8000074c <printf+0x1b2>
    800005ec:	4481                	li	s1,0
    if(c != '%'){
    800005ee:	02500a93          	li	s5,37
    switch(c){
    800005f2:	07000b13          	li	s6,112
  consputc('x');
    800005f6:	4d41                	li	s10,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800005f8:	00008b97          	auipc	s7,0x8
    800005fc:	a48b8b93          	addi	s7,s7,-1464 # 80008040 <digits>
    switch(c){
    80000600:	07300c93          	li	s9,115
    80000604:	06400c13          	li	s8,100
    80000608:	a82d                	j	80000642 <printf+0xa8>
    acquire(&pr.lock);
    8000060a:	00011517          	auipc	a0,0x11
    8000060e:	c1650513          	addi	a0,a0,-1002 # 80011220 <pr>
    80000612:	00000097          	auipc	ra,0x0
    80000616:	78a080e7          	jalr	1930(ra) # 80000d9c <acquire>
    8000061a:	bf7d                	j	800005d8 <printf+0x3e>
    panic("null fmt");
    8000061c:	00008517          	auipc	a0,0x8
    80000620:	a0c50513          	addi	a0,a0,-1524 # 80008028 <etext+0x28>
    80000624:	00000097          	auipc	ra,0x0
    80000628:	f2c080e7          	jalr	-212(ra) # 80000550 <panic>
      consputc(c);
    8000062c:	00000097          	auipc	ra,0x0
    80000630:	c62080e7          	jalr	-926(ra) # 8000028e <consputc>
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    80000634:	2485                	addiw	s1,s1,1
    80000636:	009a07b3          	add	a5,s4,s1
    8000063a:	0007c503          	lbu	a0,0(a5)
    8000063e:	10050763          	beqz	a0,8000074c <printf+0x1b2>
    if(c != '%'){
    80000642:	ff5515e3          	bne	a0,s5,8000062c <printf+0x92>
    c = fmt[++i] & 0xff;
    80000646:	2485                	addiw	s1,s1,1
    80000648:	009a07b3          	add	a5,s4,s1
    8000064c:	0007c783          	lbu	a5,0(a5)
    80000650:	0007891b          	sext.w	s2,a5
    if(c == 0)
    80000654:	cfe5                	beqz	a5,8000074c <printf+0x1b2>
    switch(c){
    80000656:	05678a63          	beq	a5,s6,800006aa <printf+0x110>
    8000065a:	02fb7663          	bgeu	s6,a5,80000686 <printf+0xec>
    8000065e:	09978963          	beq	a5,s9,800006f0 <printf+0x156>
    80000662:	07800713          	li	a4,120
    80000666:	0ce79863          	bne	a5,a4,80000736 <printf+0x19c>
      printint(va_arg(ap, int), 16, 1);
    8000066a:	f8843783          	ld	a5,-120(s0)
    8000066e:	00878713          	addi	a4,a5,8
    80000672:	f8e43423          	sd	a4,-120(s0)
    80000676:	4605                	li	a2,1
    80000678:	85ea                	mv	a1,s10
    8000067a:	4388                	lw	a0,0(a5)
    8000067c:	00000097          	auipc	ra,0x0
    80000680:	e32080e7          	jalr	-462(ra) # 800004ae <printint>
      break;
    80000684:	bf45                	j	80000634 <printf+0x9a>
    switch(c){
    80000686:	0b578263          	beq	a5,s5,8000072a <printf+0x190>
    8000068a:	0b879663          	bne	a5,s8,80000736 <printf+0x19c>
      printint(va_arg(ap, int), 10, 1);
    8000068e:	f8843783          	ld	a5,-120(s0)
    80000692:	00878713          	addi	a4,a5,8
    80000696:	f8e43423          	sd	a4,-120(s0)
    8000069a:	4605                	li	a2,1
    8000069c:	45a9                	li	a1,10
    8000069e:	4388                	lw	a0,0(a5)
    800006a0:	00000097          	auipc	ra,0x0
    800006a4:	e0e080e7          	jalr	-498(ra) # 800004ae <printint>
      break;
    800006a8:	b771                	j	80000634 <printf+0x9a>
      printptr(va_arg(ap, uint64));
    800006aa:	f8843783          	ld	a5,-120(s0)
    800006ae:	00878713          	addi	a4,a5,8
    800006b2:	f8e43423          	sd	a4,-120(s0)
    800006b6:	0007b983          	ld	s3,0(a5)
  consputc('0');
    800006ba:	03000513          	li	a0,48
    800006be:	00000097          	auipc	ra,0x0
    800006c2:	bd0080e7          	jalr	-1072(ra) # 8000028e <consputc>
  consputc('x');
    800006c6:	07800513          	li	a0,120
    800006ca:	00000097          	auipc	ra,0x0
    800006ce:	bc4080e7          	jalr	-1084(ra) # 8000028e <consputc>
    800006d2:	896a                	mv	s2,s10
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006d4:	03c9d793          	srli	a5,s3,0x3c
    800006d8:	97de                	add	a5,a5,s7
    800006da:	0007c503          	lbu	a0,0(a5)
    800006de:	00000097          	auipc	ra,0x0
    800006e2:	bb0080e7          	jalr	-1104(ra) # 8000028e <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    800006e6:	0992                	slli	s3,s3,0x4
    800006e8:	397d                	addiw	s2,s2,-1
    800006ea:	fe0915e3          	bnez	s2,800006d4 <printf+0x13a>
    800006ee:	b799                	j	80000634 <printf+0x9a>
      if((s = va_arg(ap, char*)) == 0)
    800006f0:	f8843783          	ld	a5,-120(s0)
    800006f4:	00878713          	addi	a4,a5,8
    800006f8:	f8e43423          	sd	a4,-120(s0)
    800006fc:	0007b903          	ld	s2,0(a5)
    80000700:	00090e63          	beqz	s2,8000071c <printf+0x182>
      for(; *s; s++)
    80000704:	00094503          	lbu	a0,0(s2)
    80000708:	d515                	beqz	a0,80000634 <printf+0x9a>
        consputc(*s);
    8000070a:	00000097          	auipc	ra,0x0
    8000070e:	b84080e7          	jalr	-1148(ra) # 8000028e <consputc>
      for(; *s; s++)
    80000712:	0905                	addi	s2,s2,1
    80000714:	00094503          	lbu	a0,0(s2)
    80000718:	f96d                	bnez	a0,8000070a <printf+0x170>
    8000071a:	bf29                	j	80000634 <printf+0x9a>
        s = "(null)";
    8000071c:	00008917          	auipc	s2,0x8
    80000720:	90490913          	addi	s2,s2,-1788 # 80008020 <etext+0x20>
      for(; *s; s++)
    80000724:	02800513          	li	a0,40
    80000728:	b7cd                	j	8000070a <printf+0x170>
      consputc('%');
    8000072a:	8556                	mv	a0,s5
    8000072c:	00000097          	auipc	ra,0x0
    80000730:	b62080e7          	jalr	-1182(ra) # 8000028e <consputc>
      break;
    80000734:	b701                	j	80000634 <printf+0x9a>
      consputc('%');
    80000736:	8556                	mv	a0,s5
    80000738:	00000097          	auipc	ra,0x0
    8000073c:	b56080e7          	jalr	-1194(ra) # 8000028e <consputc>
      consputc(c);
    80000740:	854a                	mv	a0,s2
    80000742:	00000097          	auipc	ra,0x0
    80000746:	b4c080e7          	jalr	-1204(ra) # 8000028e <consputc>
      break;
    8000074a:	b5ed                	j	80000634 <printf+0x9a>
  if(locking)
    8000074c:	020d9163          	bnez	s11,8000076e <printf+0x1d4>
}
    80000750:	70e6                	ld	ra,120(sp)
    80000752:	7446                	ld	s0,112(sp)
    80000754:	74a6                	ld	s1,104(sp)
    80000756:	7906                	ld	s2,96(sp)
    80000758:	69e6                	ld	s3,88(sp)
    8000075a:	6a46                	ld	s4,80(sp)
    8000075c:	6aa6                	ld	s5,72(sp)
    8000075e:	6b06                	ld	s6,64(sp)
    80000760:	7be2                	ld	s7,56(sp)
    80000762:	7c42                	ld	s8,48(sp)
    80000764:	7ca2                	ld	s9,40(sp)
    80000766:	7d02                	ld	s10,32(sp)
    80000768:	6de2                	ld	s11,24(sp)
    8000076a:	6129                	addi	sp,sp,192
    8000076c:	8082                	ret
    release(&pr.lock);
    8000076e:	00011517          	auipc	a0,0x11
    80000772:	ab250513          	addi	a0,a0,-1358 # 80011220 <pr>
    80000776:	00000097          	auipc	ra,0x0
    8000077a:	6f6080e7          	jalr	1782(ra) # 80000e6c <release>
}
    8000077e:	bfc9                	j	80000750 <printf+0x1b6>

0000000080000780 <printfinit>:
    ;
}

void
printfinit(void)
{
    80000780:	1101                	addi	sp,sp,-32
    80000782:	ec06                	sd	ra,24(sp)
    80000784:	e822                	sd	s0,16(sp)
    80000786:	e426                	sd	s1,8(sp)
    80000788:	1000                	addi	s0,sp,32
  initlock(&pr.lock, "pr");
    8000078a:	00011497          	auipc	s1,0x11
    8000078e:	a9648493          	addi	s1,s1,-1386 # 80011220 <pr>
    80000792:	00008597          	auipc	a1,0x8
    80000796:	8a658593          	addi	a1,a1,-1882 # 80008038 <etext+0x38>
    8000079a:	8526                	mv	a0,s1
    8000079c:	00000097          	auipc	ra,0x0
    800007a0:	77c080e7          	jalr	1916(ra) # 80000f18 <initlock>
  pr.locking = 1;
    800007a4:	4785                	li	a5,1
    800007a6:	d09c                	sw	a5,32(s1)
}
    800007a8:	60e2                	ld	ra,24(sp)
    800007aa:	6442                	ld	s0,16(sp)
    800007ac:	64a2                	ld	s1,8(sp)
    800007ae:	6105                	addi	sp,sp,32
    800007b0:	8082                	ret

00000000800007b2 <uartinit>:

void uartstart();

void
uartinit(void)
{
    800007b2:	1141                	addi	sp,sp,-16
    800007b4:	e406                	sd	ra,8(sp)
    800007b6:	e022                	sd	s0,0(sp)
    800007b8:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    800007ba:	100007b7          	lui	a5,0x10000
    800007be:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    800007c2:	f8000713          	li	a4,-128
    800007c6:	00e781a3          	sb	a4,3(a5)

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    800007ca:	470d                	li	a4,3
    800007cc:	00e78023          	sb	a4,0(a5)

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    800007d0:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    800007d4:	00e781a3          	sb	a4,3(a5)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    800007d8:	469d                	li	a3,7
    800007da:	00d78123          	sb	a3,2(a5)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    800007de:	00e780a3          	sb	a4,1(a5)

  initlock(&uart_tx_lock, "uart");
    800007e2:	00008597          	auipc	a1,0x8
    800007e6:	87658593          	addi	a1,a1,-1930 # 80008058 <digits+0x18>
    800007ea:	00011517          	auipc	a0,0x11
    800007ee:	a5e50513          	addi	a0,a0,-1442 # 80011248 <uart_tx_lock>
    800007f2:	00000097          	auipc	ra,0x0
    800007f6:	726080e7          	jalr	1830(ra) # 80000f18 <initlock>
}
    800007fa:	60a2                	ld	ra,8(sp)
    800007fc:	6402                	ld	s0,0(sp)
    800007fe:	0141                	addi	sp,sp,16
    80000800:	8082                	ret

0000000080000802 <uartputc_sync>:
// use interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80000802:	1101                	addi	sp,sp,-32
    80000804:	ec06                	sd	ra,24(sp)
    80000806:	e822                	sd	s0,16(sp)
    80000808:	e426                	sd	s1,8(sp)
    8000080a:	1000                	addi	s0,sp,32
    8000080c:	84aa                	mv	s1,a0
  push_off();
    8000080e:	00000097          	auipc	ra,0x0
    80000812:	542080e7          	jalr	1346(ra) # 80000d50 <push_off>

  if(panicked){
    80000816:	00008797          	auipc	a5,0x8
    8000081a:	7ea7a783          	lw	a5,2026(a5) # 80009000 <panicked>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000081e:	10000737          	lui	a4,0x10000
  if(panicked){
    80000822:	c391                	beqz	a5,80000826 <uartputc_sync+0x24>
    for(;;)
    80000824:	a001                	j	80000824 <uartputc_sync+0x22>
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    80000826:	00574783          	lbu	a5,5(a4) # 10000005 <_entry-0x6ffffffb>
    8000082a:	0ff7f793          	andi	a5,a5,255
    8000082e:	0207f793          	andi	a5,a5,32
    80000832:	dbf5                	beqz	a5,80000826 <uartputc_sync+0x24>
    ;
  WriteReg(THR, c);
    80000834:	0ff4f793          	andi	a5,s1,255
    80000838:	10000737          	lui	a4,0x10000
    8000083c:	00f70023          	sb	a5,0(a4) # 10000000 <_entry-0x70000000>

  pop_off();
    80000840:	00000097          	auipc	ra,0x0
    80000844:	5cc080e7          	jalr	1484(ra) # 80000e0c <pop_off>
}
    80000848:	60e2                	ld	ra,24(sp)
    8000084a:	6442                	ld	s0,16(sp)
    8000084c:	64a2                	ld	s1,8(sp)
    8000084e:	6105                	addi	sp,sp,32
    80000850:	8082                	ret

0000000080000852 <uartstart>:
// called from both the top- and bottom-half.
void
uartstart()
{
  while(1){
    if(uart_tx_w == uart_tx_r){
    80000852:	00008797          	auipc	a5,0x8
    80000856:	7b27a783          	lw	a5,1970(a5) # 80009004 <uart_tx_r>
    8000085a:	00008717          	auipc	a4,0x8
    8000085e:	7ae72703          	lw	a4,1966(a4) # 80009008 <uart_tx_w>
    80000862:	08f70263          	beq	a4,a5,800008e6 <uartstart+0x94>
{
    80000866:	7139                	addi	sp,sp,-64
    80000868:	fc06                	sd	ra,56(sp)
    8000086a:	f822                	sd	s0,48(sp)
    8000086c:	f426                	sd	s1,40(sp)
    8000086e:	f04a                	sd	s2,32(sp)
    80000870:	ec4e                	sd	s3,24(sp)
    80000872:	e852                	sd	s4,16(sp)
    80000874:	e456                	sd	s5,8(sp)
    80000876:	0080                	addi	s0,sp,64
      // transmit buffer is empty.
      return;
    }
    
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    80000878:	10000937          	lui	s2,0x10000
      // so we cannot give it another byte.
      // it will interrupt when it's ready for a new byte.
      return;
    }
    
    int c = uart_tx_buf[uart_tx_r];
    8000087c:	00011a17          	auipc	s4,0x11
    80000880:	9cca0a13          	addi	s4,s4,-1588 # 80011248 <uart_tx_lock>
    uart_tx_r = (uart_tx_r + 1) % UART_TX_BUF_SIZE;
    80000884:	00008497          	auipc	s1,0x8
    80000888:	78048493          	addi	s1,s1,1920 # 80009004 <uart_tx_r>
    if(uart_tx_w == uart_tx_r){
    8000088c:	00008997          	auipc	s3,0x8
    80000890:	77c98993          	addi	s3,s3,1916 # 80009008 <uart_tx_w>
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    80000894:	00594703          	lbu	a4,5(s2) # 10000005 <_entry-0x6ffffffb>
    80000898:	0ff77713          	andi	a4,a4,255
    8000089c:	02077713          	andi	a4,a4,32
    800008a0:	cb15                	beqz	a4,800008d4 <uartstart+0x82>
    int c = uart_tx_buf[uart_tx_r];
    800008a2:	00fa0733          	add	a4,s4,a5
    800008a6:	02074a83          	lbu	s5,32(a4)
    uart_tx_r = (uart_tx_r + 1) % UART_TX_BUF_SIZE;
    800008aa:	2785                	addiw	a5,a5,1
    800008ac:	41f7d71b          	sraiw	a4,a5,0x1f
    800008b0:	01b7571b          	srliw	a4,a4,0x1b
    800008b4:	9fb9                	addw	a5,a5,a4
    800008b6:	8bfd                	andi	a5,a5,31
    800008b8:	9f99                	subw	a5,a5,a4
    800008ba:	c09c                	sw	a5,0(s1)
    
    // maybe uartputc() is waiting for space in the buffer.
    wakeup(&uart_tx_r);
    800008bc:	8526                	mv	a0,s1
    800008be:	00002097          	auipc	ra,0x2
    800008c2:	ebc080e7          	jalr	-324(ra) # 8000277a <wakeup>
    
    WriteReg(THR, c);
    800008c6:	01590023          	sb	s5,0(s2)
    if(uart_tx_w == uart_tx_r){
    800008ca:	409c                	lw	a5,0(s1)
    800008cc:	0009a703          	lw	a4,0(s3)
    800008d0:	fcf712e3          	bne	a4,a5,80000894 <uartstart+0x42>
  }
}
    800008d4:	70e2                	ld	ra,56(sp)
    800008d6:	7442                	ld	s0,48(sp)
    800008d8:	74a2                	ld	s1,40(sp)
    800008da:	7902                	ld	s2,32(sp)
    800008dc:	69e2                	ld	s3,24(sp)
    800008de:	6a42                	ld	s4,16(sp)
    800008e0:	6aa2                	ld	s5,8(sp)
    800008e2:	6121                	addi	sp,sp,64
    800008e4:	8082                	ret
    800008e6:	8082                	ret

00000000800008e8 <uartputc>:
{
    800008e8:	7179                	addi	sp,sp,-48
    800008ea:	f406                	sd	ra,40(sp)
    800008ec:	f022                	sd	s0,32(sp)
    800008ee:	ec26                	sd	s1,24(sp)
    800008f0:	e84a                	sd	s2,16(sp)
    800008f2:	e44e                	sd	s3,8(sp)
    800008f4:	e052                	sd	s4,0(sp)
    800008f6:	1800                	addi	s0,sp,48
    800008f8:	89aa                	mv	s3,a0
  acquire(&uart_tx_lock);
    800008fa:	00011517          	auipc	a0,0x11
    800008fe:	94e50513          	addi	a0,a0,-1714 # 80011248 <uart_tx_lock>
    80000902:	00000097          	auipc	ra,0x0
    80000906:	49a080e7          	jalr	1178(ra) # 80000d9c <acquire>
  if(panicked){
    8000090a:	00008797          	auipc	a5,0x8
    8000090e:	6f67a783          	lw	a5,1782(a5) # 80009000 <panicked>
    80000912:	c391                	beqz	a5,80000916 <uartputc+0x2e>
    for(;;)
    80000914:	a001                	j	80000914 <uartputc+0x2c>
    if(((uart_tx_w + 1) % UART_TX_BUF_SIZE) == uart_tx_r){
    80000916:	00008717          	auipc	a4,0x8
    8000091a:	6f272703          	lw	a4,1778(a4) # 80009008 <uart_tx_w>
    8000091e:	0017079b          	addiw	a5,a4,1
    80000922:	41f7d69b          	sraiw	a3,a5,0x1f
    80000926:	01b6d69b          	srliw	a3,a3,0x1b
    8000092a:	9fb5                	addw	a5,a5,a3
    8000092c:	8bfd                	andi	a5,a5,31
    8000092e:	9f95                	subw	a5,a5,a3
    80000930:	00008697          	auipc	a3,0x8
    80000934:	6d46a683          	lw	a3,1748(a3) # 80009004 <uart_tx_r>
    80000938:	04f69263          	bne	a3,a5,8000097c <uartputc+0x94>
      sleep(&uart_tx_r, &uart_tx_lock);
    8000093c:	00011a17          	auipc	s4,0x11
    80000940:	90ca0a13          	addi	s4,s4,-1780 # 80011248 <uart_tx_lock>
    80000944:	00008497          	auipc	s1,0x8
    80000948:	6c048493          	addi	s1,s1,1728 # 80009004 <uart_tx_r>
    if(((uart_tx_w + 1) % UART_TX_BUF_SIZE) == uart_tx_r){
    8000094c:	00008917          	auipc	s2,0x8
    80000950:	6bc90913          	addi	s2,s2,1724 # 80009008 <uart_tx_w>
      sleep(&uart_tx_r, &uart_tx_lock);
    80000954:	85d2                	mv	a1,s4
    80000956:	8526                	mv	a0,s1
    80000958:	00002097          	auipc	ra,0x2
    8000095c:	c9c080e7          	jalr	-868(ra) # 800025f4 <sleep>
    if(((uart_tx_w + 1) % UART_TX_BUF_SIZE) == uart_tx_r){
    80000960:	00092703          	lw	a4,0(s2)
    80000964:	0017079b          	addiw	a5,a4,1
    80000968:	41f7d69b          	sraiw	a3,a5,0x1f
    8000096c:	01b6d69b          	srliw	a3,a3,0x1b
    80000970:	9fb5                	addw	a5,a5,a3
    80000972:	8bfd                	andi	a5,a5,31
    80000974:	9f95                	subw	a5,a5,a3
    80000976:	4094                	lw	a3,0(s1)
    80000978:	fcf68ee3          	beq	a3,a5,80000954 <uartputc+0x6c>
      uart_tx_buf[uart_tx_w] = c;
    8000097c:	00011497          	auipc	s1,0x11
    80000980:	8cc48493          	addi	s1,s1,-1844 # 80011248 <uart_tx_lock>
    80000984:	9726                	add	a4,a4,s1
    80000986:	03370023          	sb	s3,32(a4)
      uart_tx_w = (uart_tx_w + 1) % UART_TX_BUF_SIZE;
    8000098a:	00008717          	auipc	a4,0x8
    8000098e:	66f72f23          	sw	a5,1662(a4) # 80009008 <uart_tx_w>
      uartstart();
    80000992:	00000097          	auipc	ra,0x0
    80000996:	ec0080e7          	jalr	-320(ra) # 80000852 <uartstart>
      release(&uart_tx_lock);
    8000099a:	8526                	mv	a0,s1
    8000099c:	00000097          	auipc	ra,0x0
    800009a0:	4d0080e7          	jalr	1232(ra) # 80000e6c <release>
}
    800009a4:	70a2                	ld	ra,40(sp)
    800009a6:	7402                	ld	s0,32(sp)
    800009a8:	64e2                	ld	s1,24(sp)
    800009aa:	6942                	ld	s2,16(sp)
    800009ac:	69a2                	ld	s3,8(sp)
    800009ae:	6a02                	ld	s4,0(sp)
    800009b0:	6145                	addi	sp,sp,48
    800009b2:	8082                	ret

00000000800009b4 <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    800009b4:	1141                	addi	sp,sp,-16
    800009b6:	e422                	sd	s0,8(sp)
    800009b8:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & 0x01){
    800009ba:	100007b7          	lui	a5,0x10000
    800009be:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    800009c2:	8b85                	andi	a5,a5,1
    800009c4:	cb91                	beqz	a5,800009d8 <uartgetc+0x24>
    // input data is ready.
    return ReadReg(RHR);
    800009c6:	100007b7          	lui	a5,0x10000
    800009ca:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
    800009ce:	0ff57513          	andi	a0,a0,255
  } else {
    return -1;
  }
}
    800009d2:	6422                	ld	s0,8(sp)
    800009d4:	0141                	addi	sp,sp,16
    800009d6:	8082                	ret
    return -1;
    800009d8:	557d                	li	a0,-1
    800009da:	bfe5                	j	800009d2 <uartgetc+0x1e>

00000000800009dc <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from trap.c.
void
uartintr(void)
{
    800009dc:	1101                	addi	sp,sp,-32
    800009de:	ec06                	sd	ra,24(sp)
    800009e0:	e822                	sd	s0,16(sp)
    800009e2:	e426                	sd	s1,8(sp)
    800009e4:	1000                	addi	s0,sp,32
  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    800009e6:	54fd                	li	s1,-1
    int c = uartgetc();
    800009e8:	00000097          	auipc	ra,0x0
    800009ec:	fcc080e7          	jalr	-52(ra) # 800009b4 <uartgetc>
    if(c == -1)
    800009f0:	00950763          	beq	a0,s1,800009fe <uartintr+0x22>
      break;
    consoleintr(c);
    800009f4:	00000097          	auipc	ra,0x0
    800009f8:	8dc080e7          	jalr	-1828(ra) # 800002d0 <consoleintr>
  while(1){
    800009fc:	b7f5                	j	800009e8 <uartintr+0xc>
  }

  // send buffered characters.
  acquire(&uart_tx_lock);
    800009fe:	00011497          	auipc	s1,0x11
    80000a02:	84a48493          	addi	s1,s1,-1974 # 80011248 <uart_tx_lock>
    80000a06:	8526                	mv	a0,s1
    80000a08:	00000097          	auipc	ra,0x0
    80000a0c:	394080e7          	jalr	916(ra) # 80000d9c <acquire>
  uartstart();
    80000a10:	00000097          	auipc	ra,0x0
    80000a14:	e42080e7          	jalr	-446(ra) # 80000852 <uartstart>
  release(&uart_tx_lock);
    80000a18:	8526                	mv	a0,s1
    80000a1a:	00000097          	auipc	ra,0x0
    80000a1e:	452080e7          	jalr	1106(ra) # 80000e6c <release>
}
    80000a22:	60e2                	ld	ra,24(sp)
    80000a24:	6442                	ld	s0,16(sp)
    80000a26:	64a2                	ld	s1,8(sp)
    80000a28:	6105                	addi	sp,sp,32
    80000a2a:	8082                	ret

0000000080000a2c <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a2c:	7139                	addi	sp,sp,-64
    80000a2e:	fc06                	sd	ra,56(sp)
    80000a30:	f822                	sd	s0,48(sp)
    80000a32:	f426                	sd	s1,40(sp)
    80000a34:	f04a                	sd	s2,32(sp)
    80000a36:	ec4e                	sd	s3,24(sp)
    80000a38:	e852                	sd	s4,16(sp)
    80000a3a:	e456                	sd	s5,8(sp)
    80000a3c:	0080                	addi	s0,sp,64
  struct run *r;
  int c;    // cpuid - lab8-1

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000a3e:	03451793          	slli	a5,a0,0x34
    80000a42:	e3c9                	bnez	a5,80000ac4 <kfree+0x98>
    80000a44:	84aa                	mv	s1,a0
    80000a46:	0002a797          	auipc	a5,0x2a
    80000a4a:	5e278793          	addi	a5,a5,1506 # 8002b028 <end>
    80000a4e:	06f56b63          	bltu	a0,a5,80000ac4 <kfree+0x98>
    80000a52:	47c5                	li	a5,17
    80000a54:	07ee                	slli	a5,a5,0x1b
    80000a56:	06f57763          	bgeu	a0,a5,80000ac4 <kfree+0x98>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a5a:	6605                	lui	a2,0x1
    80000a5c:	4585                	li	a1,1
    80000a5e:	00000097          	auipc	ra,0x0
    80000a62:	71e080e7          	jalr	1822(ra) # 8000117c <memset>

  r = (struct run*)pa;

  // get the current core number - lab8-1
  push_off();
    80000a66:	00000097          	auipc	ra,0x0
    80000a6a:	2ea080e7          	jalr	746(ra) # 80000d50 <push_off>
  c = cpuid();
    80000a6e:	00001097          	auipc	ra,0x1
    80000a72:	34a080e7          	jalr	842(ra) # 80001db8 <cpuid>
    80000a76:	8a2a                	mv	s4,a0
  pop_off();
    80000a78:	00000097          	auipc	ra,0x0
    80000a7c:	394080e7          	jalr	916(ra) # 80000e0c <pop_off>
  // free the page to the current cpu's freelist - lab8-1
  acquire(&kmems[c].lock);
    80000a80:	00011a97          	auipc	s5,0x11
    80000a84:	808a8a93          	addi	s5,s5,-2040 # 80011288 <kmems>
    80000a88:	001a1993          	slli	s3,s4,0x1
    80000a8c:	01498933          	add	s2,s3,s4
    80000a90:	0912                	slli	s2,s2,0x4
    80000a92:	9956                	add	s2,s2,s5
    80000a94:	854a                	mv	a0,s2
    80000a96:	00000097          	auipc	ra,0x0
    80000a9a:	306080e7          	jalr	774(ra) # 80000d9c <acquire>
  r->next = kmems[c].freelist;
    80000a9e:	02093783          	ld	a5,32(s2)
    80000aa2:	e09c                	sd	a5,0(s1)
  kmems[c].freelist = r;
    80000aa4:	02993023          	sd	s1,32(s2)
  release(&kmems[c].lock);
    80000aa8:	854a                	mv	a0,s2
    80000aaa:	00000097          	auipc	ra,0x0
    80000aae:	3c2080e7          	jalr	962(ra) # 80000e6c <release>
}
    80000ab2:	70e2                	ld	ra,56(sp)
    80000ab4:	7442                	ld	s0,48(sp)
    80000ab6:	74a2                	ld	s1,40(sp)
    80000ab8:	7902                	ld	s2,32(sp)
    80000aba:	69e2                	ld	s3,24(sp)
    80000abc:	6a42                	ld	s4,16(sp)
    80000abe:	6aa2                	ld	s5,8(sp)
    80000ac0:	6121                	addi	sp,sp,64
    80000ac2:	8082                	ret
    panic("kfree");
    80000ac4:	00007517          	auipc	a0,0x7
    80000ac8:	59c50513          	addi	a0,a0,1436 # 80008060 <digits+0x20>
    80000acc:	00000097          	auipc	ra,0x0
    80000ad0:	a84080e7          	jalr	-1404(ra) # 80000550 <panic>

0000000080000ad4 <freerange>:
{
    80000ad4:	7179                	addi	sp,sp,-48
    80000ad6:	f406                	sd	ra,40(sp)
    80000ad8:	f022                	sd	s0,32(sp)
    80000ada:	ec26                	sd	s1,24(sp)
    80000adc:	e84a                	sd	s2,16(sp)
    80000ade:	e44e                	sd	s3,8(sp)
    80000ae0:	e052                	sd	s4,0(sp)
    80000ae2:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000ae4:	6785                	lui	a5,0x1
    80000ae6:	fff78493          	addi	s1,a5,-1 # fff <_entry-0x7ffff001>
    80000aea:	94aa                	add	s1,s1,a0
    80000aec:	757d                	lui	a0,0xfffff
    80000aee:	8ce9                	and	s1,s1,a0
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000af0:	94be                	add	s1,s1,a5
    80000af2:	0095ee63          	bltu	a1,s1,80000b0e <freerange+0x3a>
    80000af6:	892e                	mv	s2,a1
    kfree(p);
    80000af8:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000afa:	6985                	lui	s3,0x1
    kfree(p);
    80000afc:	01448533          	add	a0,s1,s4
    80000b00:	00000097          	auipc	ra,0x0
    80000b04:	f2c080e7          	jalr	-212(ra) # 80000a2c <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000b08:	94ce                	add	s1,s1,s3
    80000b0a:	fe9979e3          	bgeu	s2,s1,80000afc <freerange+0x28>
}
    80000b0e:	70a2                	ld	ra,40(sp)
    80000b10:	7402                	ld	s0,32(sp)
    80000b12:	64e2                	ld	s1,24(sp)
    80000b14:	6942                	ld	s2,16(sp)
    80000b16:	69a2                	ld	s3,8(sp)
    80000b18:	6a02                	ld	s4,0(sp)
    80000b1a:	6145                	addi	sp,sp,48
    80000b1c:	8082                	ret

0000000080000b1e <kinit>:
{
    80000b1e:	7179                	addi	sp,sp,-48
    80000b20:	f406                	sd	ra,40(sp)
    80000b22:	f022                	sd	s0,32(sp)
    80000b24:	ec26                	sd	s1,24(sp)
    80000b26:	e84a                	sd	s2,16(sp)
    80000b28:	e44e                	sd	s3,8(sp)
    80000b2a:	e052                	sd	s4,0(sp)
    80000b2c:	1800                	addi	s0,sp,48
  for (i = 0; i < NCPU; ++i) {
    80000b2e:	00010917          	auipc	s2,0x10
    80000b32:	75a90913          	addi	s2,s2,1882 # 80011288 <kmems>
    80000b36:	4481                	li	s1,0
    snprintf(kmems[i].lockname, 8, "kmem_%d", i);    // the name of the lock
    80000b38:	00007a17          	auipc	s4,0x7
    80000b3c:	530a0a13          	addi	s4,s4,1328 # 80008068 <digits+0x28>
    80000b40:	02890993          	addi	s3,s2,40
    80000b44:	86a6                	mv	a3,s1
    80000b46:	8652                	mv	a2,s4
    80000b48:	45a1                	li	a1,8
    80000b4a:	854e                	mv	a0,s3
    80000b4c:	00006097          	auipc	ra,0x6
    80000b50:	e96080e7          	jalr	-362(ra) # 800069e2 <snprintf>
    initlock(&kmems[i].lock, kmems[i].lockname);
    80000b54:	85ce                	mv	a1,s3
    80000b56:	854a                	mv	a0,s2
    80000b58:	00000097          	auipc	ra,0x0
    80000b5c:	3c0080e7          	jalr	960(ra) # 80000f18 <initlock>
  for (i = 0; i < NCPU; ++i) {
    80000b60:	2485                	addiw	s1,s1,1
    80000b62:	03090913          	addi	s2,s2,48
    80000b66:	47a1                	li	a5,8
    80000b68:	fcf49ce3          	bne	s1,a5,80000b40 <kinit+0x22>
  freerange(end, (void*)PHYSTOP);
    80000b6c:	45c5                	li	a1,17
    80000b6e:	05ee                	slli	a1,a1,0x1b
    80000b70:	0002a517          	auipc	a0,0x2a
    80000b74:	4b850513          	addi	a0,a0,1208 # 8002b028 <end>
    80000b78:	00000097          	auipc	ra,0x0
    80000b7c:	f5c080e7          	jalr	-164(ra) # 80000ad4 <freerange>
}
    80000b80:	70a2                	ld	ra,40(sp)
    80000b82:	7402                	ld	s0,32(sp)
    80000b84:	64e2                	ld	s1,24(sp)
    80000b86:	6942                	ld	s2,16(sp)
    80000b88:	69a2                	ld	s3,8(sp)
    80000b8a:	6a02                	ld	s4,0(sp)
    80000b8c:	6145                	addi	sp,sp,48
    80000b8e:	8082                	ret

0000000080000b90 <steal>:


// steal half page from other cpu's freelist - lab8-1
struct run *steal(int cpu_id) {
    80000b90:	715d                	addi	sp,sp,-80
    80000b92:	e486                	sd	ra,72(sp)
    80000b94:	e0a2                	sd	s0,64(sp)
    80000b96:	fc26                	sd	s1,56(sp)
    80000b98:	f84a                	sd	s2,48(sp)
    80000b9a:	f44e                	sd	s3,40(sp)
    80000b9c:	f052                	sd	s4,32(sp)
    80000b9e:	ec56                	sd	s5,24(sp)
    80000ba0:	e85a                	sd	s6,16(sp)
    80000ba2:	e45e                	sd	s7,8(sp)
    80000ba4:	0880                	addi	s0,sp,80
    80000ba6:	892a                	mv	s2,a0
    int i;
    int c = cpu_id;
    struct run *fast, *slow, *head;
    // 若传递的cpuid和实际运行的cpuid出现不一致,则引发panic
    // 加入该判断以检查在kalloc()调用steal时CPU不会被切换
    if(cpu_id != cpuid()) {
    80000ba8:	00001097          	auipc	ra,0x1
    80000bac:	210080e7          	jalr	528(ra) # 80001db8 <cpuid>
    80000bb0:	01251a63          	bne	a0,s2,80000bc4 <steal+0x34>
    80000bb4:	499d                	li	s3,7
      panic("steal");
    }    
    // 遍历其他NCPU-1个CPU的空闲物理页链表 
    for (i = 1; i < NCPU; ++i) {
        if (++c == NCPU) {
    80000bb6:	4b21                	li	s6,8
            c = 0;
    80000bb8:	4b81                	li	s7,0
        }
        acquire(&kmems[c].lock);
    80000bba:	00010a97          	auipc	s5,0x10
    80000bbe:	6cea8a93          	addi	s5,s5,1742 # 80011288 <kmems>
    80000bc2:	a83d                	j	80000c00 <steal+0x70>
      panic("steal");
    80000bc4:	00007517          	auipc	a0,0x7
    80000bc8:	4ac50513          	addi	a0,a0,1196 # 80008070 <digits+0x30>
    80000bcc:	00000097          	auipc	ra,0x0
    80000bd0:	984080e7          	jalr	-1660(ra) # 80000550 <panic>
        acquire(&kmems[c].lock);
    80000bd4:	00191493          	slli	s1,s2,0x1
    80000bd8:	94ca                	add	s1,s1,s2
    80000bda:	0492                	slli	s1,s1,0x4
    80000bdc:	94d6                	add	s1,s1,s5
    80000bde:	8526                	mv	a0,s1
    80000be0:	00000097          	auipc	ra,0x0
    80000be4:	1bc080e7          	jalr	444(ra) # 80000d9c <acquire>
        // 若链表不为空
        if (kmems[c].freelist) {
    80000be8:	0204ba03          	ld	s4,32(s1)
    80000bec:	000a1f63          	bnez	s4,80000c0a <steal+0x7a>
            // 前半部分的链表结尾清空,由于该部分链表与其他链表不再关联,因此无需加锁
            slow->next = 0;
            // 返回前半部分的链表头
            return head;
        }
        release(&kmems[c].lock);
    80000bf0:	8526                	mv	a0,s1
    80000bf2:	00000097          	auipc	ra,0x0
    80000bf6:	27a080e7          	jalr	634(ra) # 80000e6c <release>
    for (i = 1; i < NCPU; ++i) {
    80000bfa:	39fd                	addiw	s3,s3,-1
    80000bfc:	04098563          	beqz	s3,80000c46 <steal+0xb6>
        if (++c == NCPU) {
    80000c00:	2905                	addiw	s2,s2,1
    80000c02:	fd6919e3          	bne	s2,s6,80000bd4 <steal+0x44>
            c = 0;
    80000c06:	895e                	mv	s2,s7
    80000c08:	b7f1                	j	80000bd4 <steal+0x44>
            fast = slow->next;
    80000c0a:	000a3783          	ld	a5,0(s4)
        if (kmems[c].freelist) {
    80000c0e:	89d2                	mv	s3,s4
            while (fast) {
    80000c10:	c799                	beqz	a5,80000c1e <steal+0x8e>
                fast = fast->next;
    80000c12:	639c                	ld	a5,0(a5)
                if (fast) {
    80000c14:	dff5                	beqz	a5,80000c10 <steal+0x80>
                    slow = slow->next;
    80000c16:	0009b983          	ld	s3,0(s3) # 1000 <_entry-0x7ffff000>
                    fast = fast->next;
    80000c1a:	639c                	ld	a5,0(a5)
    80000c1c:	bfd5                	j	80000c10 <steal+0x80>
            kmems[c].freelist = slow->next;
    80000c1e:	0009b703          	ld	a4,0(s3)
    80000c22:	00191793          	slli	a5,s2,0x1
    80000c26:	993e                	add	s2,s2,a5
    80000c28:	0912                	slli	s2,s2,0x4
    80000c2a:	00010797          	auipc	a5,0x10
    80000c2e:	65e78793          	addi	a5,a5,1630 # 80011288 <kmems>
    80000c32:	993e                	add	s2,s2,a5
    80000c34:	02e93023          	sd	a4,32(s2)
            release(&kmems[c].lock);
    80000c38:	8526                	mv	a0,s1
    80000c3a:	00000097          	auipc	ra,0x0
    80000c3e:	232080e7          	jalr	562(ra) # 80000e6c <release>
            slow->next = 0;
    80000c42:	0009b023          	sd	zero,0(s3)
    }
    // 若其他CPU物理页均为空则返回空指针
    return 0;
}
    80000c46:	8552                	mv	a0,s4
    80000c48:	60a6                	ld	ra,72(sp)
    80000c4a:	6406                	ld	s0,64(sp)
    80000c4c:	74e2                	ld	s1,56(sp)
    80000c4e:	7942                	ld	s2,48(sp)
    80000c50:	79a2                	ld	s3,40(sp)
    80000c52:	7a02                	ld	s4,32(sp)
    80000c54:	6ae2                	ld	s5,24(sp)
    80000c56:	6b42                	ld	s6,16(sp)
    80000c58:	6ba2                	ld	s7,8(sp)
    80000c5a:	6161                	addi	sp,sp,80
    80000c5c:	8082                	ret

0000000080000c5e <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000c5e:	7179                	addi	sp,sp,-48
    80000c60:	f406                	sd	ra,40(sp)
    80000c62:	f022                	sd	s0,32(sp)
    80000c64:	ec26                	sd	s1,24(sp)
    80000c66:	e84a                	sd	s2,16(sp)
    80000c68:	e44e                	sd	s3,8(sp)
    80000c6a:	1800                	addi	s0,sp,48
  struct run *r;
  // lab8-1
  int c;
  push_off();
    80000c6c:	00000097          	auipc	ra,0x0
    80000c70:	0e4080e7          	jalr	228(ra) # 80000d50 <push_off>
  c = cpuid();
    80000c74:	00001097          	auipc	ra,0x1
    80000c78:	144080e7          	jalr	324(ra) # 80001db8 <cpuid>
    80000c7c:	84aa                	mv	s1,a0
  pop_off();
    80000c7e:	00000097          	auipc	ra,0x0
    80000c82:	18e080e7          	jalr	398(ra) # 80000e0c <pop_off>
  // get the page from the current cpu's freelist
  acquire(&kmems[c].lock);
    80000c86:	00149793          	slli	a5,s1,0x1
    80000c8a:	97a6                	add	a5,a5,s1
    80000c8c:	0792                	slli	a5,a5,0x4
    80000c8e:	00010517          	auipc	a0,0x10
    80000c92:	5fa50513          	addi	a0,a0,1530 # 80011288 <kmems>
    80000c96:	00f50933          	add	s2,a0,a5
    80000c9a:	854a                	mv	a0,s2
    80000c9c:	00000097          	auipc	ra,0x0
    80000ca0:	100080e7          	jalr	256(ra) # 80000d9c <acquire>
  r = kmems[c].freelist;
    80000ca4:	02093983          	ld	s3,32(s2)
  if(r)
    80000ca8:	02098a63          	beqz	s3,80000cdc <kalloc+0x7e>
    kmems[c].freelist = r->next;
    80000cac:	0009b703          	ld	a4,0(s3)
    80000cb0:	02e93023          	sd	a4,32(s2)
  release(&kmems[c].lock);
    80000cb4:	854a                	mv	a0,s2
    80000cb6:	00000097          	auipc	ra,0x0
    80000cba:	1b6080e7          	jalr	438(ra) # 80000e6c <release>
    kmems[c].freelist = r->next;
    release(&kmems[c].lock);
  }

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000cbe:	6605                	lui	a2,0x1
    80000cc0:	4595                	li	a1,5
    80000cc2:	854e                	mv	a0,s3
    80000cc4:	00000097          	auipc	ra,0x0
    80000cc8:	4b8080e7          	jalr	1208(ra) # 8000117c <memset>
  return (void*)r;
}
    80000ccc:	854e                	mv	a0,s3
    80000cce:	70a2                	ld	ra,40(sp)
    80000cd0:	7402                	ld	s0,32(sp)
    80000cd2:	64e2                	ld	s1,24(sp)
    80000cd4:	6942                	ld	s2,16(sp)
    80000cd6:	69a2                	ld	s3,8(sp)
    80000cd8:	6145                	addi	sp,sp,48
    80000cda:	8082                	ret
  release(&kmems[c].lock);
    80000cdc:	854a                	mv	a0,s2
    80000cde:	00000097          	auipc	ra,0x0
    80000ce2:	18e080e7          	jalr	398(ra) # 80000e6c <release>
  if(!r && (r = steal(c))) {
    80000ce6:	8526                	mv	a0,s1
    80000ce8:	00000097          	auipc	ra,0x0
    80000cec:	ea8080e7          	jalr	-344(ra) # 80000b90 <steal>
    80000cf0:	89aa                	mv	s3,a0
    80000cf2:	dd69                	beqz	a0,80000ccc <kalloc+0x6e>
    acquire(&kmems[c].lock);
    80000cf4:	854a                	mv	a0,s2
    80000cf6:	00000097          	auipc	ra,0x0
    80000cfa:	0a6080e7          	jalr	166(ra) # 80000d9c <acquire>
    kmems[c].freelist = r->next;
    80000cfe:	0009b703          	ld	a4,0(s3)
    80000d02:	00149513          	slli	a0,s1,0x1
    80000d06:	94aa                	add	s1,s1,a0
    80000d08:	0492                	slli	s1,s1,0x4
    80000d0a:	00010797          	auipc	a5,0x10
    80000d0e:	57e78793          	addi	a5,a5,1406 # 80011288 <kmems>
    80000d12:	94be                	add	s1,s1,a5
    80000d14:	f098                	sd	a4,32(s1)
    release(&kmems[c].lock);
    80000d16:	854a                	mv	a0,s2
    80000d18:	00000097          	auipc	ra,0x0
    80000d1c:	154080e7          	jalr	340(ra) # 80000e6c <release>
    80000d20:	bf79                	j	80000cbe <kalloc+0x60>

0000000080000d22 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000d22:	411c                	lw	a5,0(a0)
    80000d24:	e399                	bnez	a5,80000d2a <holding+0x8>
    80000d26:	4501                	li	a0,0
  return r;
}
    80000d28:	8082                	ret
{
    80000d2a:	1101                	addi	sp,sp,-32
    80000d2c:	ec06                	sd	ra,24(sp)
    80000d2e:	e822                	sd	s0,16(sp)
    80000d30:	e426                	sd	s1,8(sp)
    80000d32:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000d34:	6904                	ld	s1,16(a0)
    80000d36:	00001097          	auipc	ra,0x1
    80000d3a:	092080e7          	jalr	146(ra) # 80001dc8 <mycpu>
    80000d3e:	40a48533          	sub	a0,s1,a0
    80000d42:	00153513          	seqz	a0,a0
}
    80000d46:	60e2                	ld	ra,24(sp)
    80000d48:	6442                	ld	s0,16(sp)
    80000d4a:	64a2                	ld	s1,8(sp)
    80000d4c:	6105                	addi	sp,sp,32
    80000d4e:	8082                	ret

0000000080000d50 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000d50:	1101                	addi	sp,sp,-32
    80000d52:	ec06                	sd	ra,24(sp)
    80000d54:	e822                	sd	s0,16(sp)
    80000d56:	e426                	sd	s1,8(sp)
    80000d58:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000d5a:	100024f3          	csrr	s1,sstatus
    80000d5e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000d62:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000d64:	10079073          	csrw	sstatus,a5
  int old = intr_get();

  intr_off();
  if(mycpu()->noff == 0)
    80000d68:	00001097          	auipc	ra,0x1
    80000d6c:	060080e7          	jalr	96(ra) # 80001dc8 <mycpu>
    80000d70:	5d3c                	lw	a5,120(a0)
    80000d72:	cf89                	beqz	a5,80000d8c <push_off+0x3c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000d74:	00001097          	auipc	ra,0x1
    80000d78:	054080e7          	jalr	84(ra) # 80001dc8 <mycpu>
    80000d7c:	5d3c                	lw	a5,120(a0)
    80000d7e:	2785                	addiw	a5,a5,1
    80000d80:	dd3c                	sw	a5,120(a0)
}
    80000d82:	60e2                	ld	ra,24(sp)
    80000d84:	6442                	ld	s0,16(sp)
    80000d86:	64a2                	ld	s1,8(sp)
    80000d88:	6105                	addi	sp,sp,32
    80000d8a:	8082                	ret
    mycpu()->intena = old;
    80000d8c:	00001097          	auipc	ra,0x1
    80000d90:	03c080e7          	jalr	60(ra) # 80001dc8 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000d94:	8085                	srli	s1,s1,0x1
    80000d96:	8885                	andi	s1,s1,1
    80000d98:	dd64                	sw	s1,124(a0)
    80000d9a:	bfe9                	j	80000d74 <push_off+0x24>

0000000080000d9c <acquire>:
{
    80000d9c:	1101                	addi	sp,sp,-32
    80000d9e:	ec06                	sd	ra,24(sp)
    80000da0:	e822                	sd	s0,16(sp)
    80000da2:	e426                	sd	s1,8(sp)
    80000da4:	1000                	addi	s0,sp,32
    80000da6:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000da8:	00000097          	auipc	ra,0x0
    80000dac:	fa8080e7          	jalr	-88(ra) # 80000d50 <push_off>
  if(holding(lk))
    80000db0:	8526                	mv	a0,s1
    80000db2:	00000097          	auipc	ra,0x0
    80000db6:	f70080e7          	jalr	-144(ra) # 80000d22 <holding>
    80000dba:	e911                	bnez	a0,80000dce <acquire+0x32>
    __sync_fetch_and_add(&(lk->n), 1);
    80000dbc:	4785                	li	a5,1
    80000dbe:	01c48713          	addi	a4,s1,28
    80000dc2:	0f50000f          	fence	iorw,ow
    80000dc6:	04f7202f          	amoadd.w.aq	zero,a5,(a4)
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0) {
    80000dca:	4705                	li	a4,1
    80000dcc:	a839                	j	80000dea <acquire+0x4e>
    panic("acquire");
    80000dce:	00007517          	auipc	a0,0x7
    80000dd2:	2aa50513          	addi	a0,a0,682 # 80008078 <digits+0x38>
    80000dd6:	fffff097          	auipc	ra,0xfffff
    80000dda:	77a080e7          	jalr	1914(ra) # 80000550 <panic>
    __sync_fetch_and_add(&(lk->nts), 1);
    80000dde:	01848793          	addi	a5,s1,24
    80000de2:	0f50000f          	fence	iorw,ow
    80000de6:	04e7a02f          	amoadd.w.aq	zero,a4,(a5)
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0) {
    80000dea:	87ba                	mv	a5,a4
    80000dec:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000df0:	2781                	sext.w	a5,a5
    80000df2:	f7f5                	bnez	a5,80000dde <acquire+0x42>
  __sync_synchronize();
    80000df4:	0ff0000f          	fence
  lk->cpu = mycpu();
    80000df8:	00001097          	auipc	ra,0x1
    80000dfc:	fd0080e7          	jalr	-48(ra) # 80001dc8 <mycpu>
    80000e00:	e888                	sd	a0,16(s1)
}
    80000e02:	60e2                	ld	ra,24(sp)
    80000e04:	6442                	ld	s0,16(sp)
    80000e06:	64a2                	ld	s1,8(sp)
    80000e08:	6105                	addi	sp,sp,32
    80000e0a:	8082                	ret

0000000080000e0c <pop_off>:

void
pop_off(void)
{
    80000e0c:	1141                	addi	sp,sp,-16
    80000e0e:	e406                	sd	ra,8(sp)
    80000e10:	e022                	sd	s0,0(sp)
    80000e12:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000e14:	00001097          	auipc	ra,0x1
    80000e18:	fb4080e7          	jalr	-76(ra) # 80001dc8 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000e1c:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000e20:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000e22:	e78d                	bnez	a5,80000e4c <pop_off+0x40>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000e24:	5d3c                	lw	a5,120(a0)
    80000e26:	02f05b63          	blez	a5,80000e5c <pop_off+0x50>
    panic("pop_off");
  c->noff -= 1;
    80000e2a:	37fd                	addiw	a5,a5,-1
    80000e2c:	0007871b          	sext.w	a4,a5
    80000e30:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000e32:	eb09                	bnez	a4,80000e44 <pop_off+0x38>
    80000e34:	5d7c                	lw	a5,124(a0)
    80000e36:	c799                	beqz	a5,80000e44 <pop_off+0x38>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000e38:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000e3c:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000e40:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000e44:	60a2                	ld	ra,8(sp)
    80000e46:	6402                	ld	s0,0(sp)
    80000e48:	0141                	addi	sp,sp,16
    80000e4a:	8082                	ret
    panic("pop_off - interruptible");
    80000e4c:	00007517          	auipc	a0,0x7
    80000e50:	23450513          	addi	a0,a0,564 # 80008080 <digits+0x40>
    80000e54:	fffff097          	auipc	ra,0xfffff
    80000e58:	6fc080e7          	jalr	1788(ra) # 80000550 <panic>
    panic("pop_off");
    80000e5c:	00007517          	auipc	a0,0x7
    80000e60:	23c50513          	addi	a0,a0,572 # 80008098 <digits+0x58>
    80000e64:	fffff097          	auipc	ra,0xfffff
    80000e68:	6ec080e7          	jalr	1772(ra) # 80000550 <panic>

0000000080000e6c <release>:
{
    80000e6c:	1101                	addi	sp,sp,-32
    80000e6e:	ec06                	sd	ra,24(sp)
    80000e70:	e822                	sd	s0,16(sp)
    80000e72:	e426                	sd	s1,8(sp)
    80000e74:	1000                	addi	s0,sp,32
    80000e76:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000e78:	00000097          	auipc	ra,0x0
    80000e7c:	eaa080e7          	jalr	-342(ra) # 80000d22 <holding>
    80000e80:	c115                	beqz	a0,80000ea4 <release+0x38>
  lk->cpu = 0;
    80000e82:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000e86:	0ff0000f          	fence
  __sync_lock_release(&lk->locked);
    80000e8a:	0f50000f          	fence	iorw,ow
    80000e8e:	0804a02f          	amoswap.w	zero,zero,(s1)
  pop_off();
    80000e92:	00000097          	auipc	ra,0x0
    80000e96:	f7a080e7          	jalr	-134(ra) # 80000e0c <pop_off>
}
    80000e9a:	60e2                	ld	ra,24(sp)
    80000e9c:	6442                	ld	s0,16(sp)
    80000e9e:	64a2                	ld	s1,8(sp)
    80000ea0:	6105                	addi	sp,sp,32
    80000ea2:	8082                	ret
    panic("release");
    80000ea4:	00007517          	auipc	a0,0x7
    80000ea8:	1fc50513          	addi	a0,a0,508 # 800080a0 <digits+0x60>
    80000eac:	fffff097          	auipc	ra,0xfffff
    80000eb0:	6a4080e7          	jalr	1700(ra) # 80000550 <panic>

0000000080000eb4 <freelock>:
{
    80000eb4:	1101                	addi	sp,sp,-32
    80000eb6:	ec06                	sd	ra,24(sp)
    80000eb8:	e822                	sd	s0,16(sp)
    80000eba:	e426                	sd	s1,8(sp)
    80000ebc:	1000                	addi	s0,sp,32
    80000ebe:	84aa                	mv	s1,a0
  acquire(&lock_locks);
    80000ec0:	00010517          	auipc	a0,0x10
    80000ec4:	54850513          	addi	a0,a0,1352 # 80011408 <lock_locks>
    80000ec8:	00000097          	auipc	ra,0x0
    80000ecc:	ed4080e7          	jalr	-300(ra) # 80000d9c <acquire>
  for (i = 0; i < NLOCK; i++) {
    80000ed0:	00010717          	auipc	a4,0x10
    80000ed4:	55870713          	addi	a4,a4,1368 # 80011428 <locks>
    80000ed8:	4781                	li	a5,0
    80000eda:	1f400613          	li	a2,500
    if(locks[i] == lk) {
    80000ede:	6314                	ld	a3,0(a4)
    80000ee0:	00968763          	beq	a3,s1,80000eee <freelock+0x3a>
  for (i = 0; i < NLOCK; i++) {
    80000ee4:	2785                	addiw	a5,a5,1
    80000ee6:	0721                	addi	a4,a4,8
    80000ee8:	fec79be3          	bne	a5,a2,80000ede <freelock+0x2a>
    80000eec:	a809                	j	80000efe <freelock+0x4a>
      locks[i] = 0;
    80000eee:	078e                	slli	a5,a5,0x3
    80000ef0:	00010717          	auipc	a4,0x10
    80000ef4:	53870713          	addi	a4,a4,1336 # 80011428 <locks>
    80000ef8:	97ba                	add	a5,a5,a4
    80000efa:	0007b023          	sd	zero,0(a5)
  release(&lock_locks);
    80000efe:	00010517          	auipc	a0,0x10
    80000f02:	50a50513          	addi	a0,a0,1290 # 80011408 <lock_locks>
    80000f06:	00000097          	auipc	ra,0x0
    80000f0a:	f66080e7          	jalr	-154(ra) # 80000e6c <release>
}
    80000f0e:	60e2                	ld	ra,24(sp)
    80000f10:	6442                	ld	s0,16(sp)
    80000f12:	64a2                	ld	s1,8(sp)
    80000f14:	6105                	addi	sp,sp,32
    80000f16:	8082                	ret

0000000080000f18 <initlock>:
{
    80000f18:	1101                	addi	sp,sp,-32
    80000f1a:	ec06                	sd	ra,24(sp)
    80000f1c:	e822                	sd	s0,16(sp)
    80000f1e:	e426                	sd	s1,8(sp)
    80000f20:	1000                	addi	s0,sp,32
    80000f22:	84aa                	mv	s1,a0
  lk->name = name;
    80000f24:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000f26:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000f2a:	00053823          	sd	zero,16(a0)
  lk->nts = 0;
    80000f2e:	00052c23          	sw	zero,24(a0)
  lk->n = 0;
    80000f32:	00052e23          	sw	zero,28(a0)
  acquire(&lock_locks);
    80000f36:	00010517          	auipc	a0,0x10
    80000f3a:	4d250513          	addi	a0,a0,1234 # 80011408 <lock_locks>
    80000f3e:	00000097          	auipc	ra,0x0
    80000f42:	e5e080e7          	jalr	-418(ra) # 80000d9c <acquire>
  for (i = 0; i < NLOCK; i++) {
    80000f46:	00010717          	auipc	a4,0x10
    80000f4a:	4e270713          	addi	a4,a4,1250 # 80011428 <locks>
    80000f4e:	4781                	li	a5,0
    80000f50:	1f400693          	li	a3,500
    if(locks[i] == 0) {
    80000f54:	6310                	ld	a2,0(a4)
    80000f56:	ce09                	beqz	a2,80000f70 <initlock+0x58>
  for (i = 0; i < NLOCK; i++) {
    80000f58:	2785                	addiw	a5,a5,1
    80000f5a:	0721                	addi	a4,a4,8
    80000f5c:	fed79ce3          	bne	a5,a3,80000f54 <initlock+0x3c>
  panic("findslot");
    80000f60:	00007517          	auipc	a0,0x7
    80000f64:	14850513          	addi	a0,a0,328 # 800080a8 <digits+0x68>
    80000f68:	fffff097          	auipc	ra,0xfffff
    80000f6c:	5e8080e7          	jalr	1512(ra) # 80000550 <panic>
      locks[i] = lk;
    80000f70:	078e                	slli	a5,a5,0x3
    80000f72:	00010717          	auipc	a4,0x10
    80000f76:	4b670713          	addi	a4,a4,1206 # 80011428 <locks>
    80000f7a:	97ba                	add	a5,a5,a4
    80000f7c:	e384                	sd	s1,0(a5)
      release(&lock_locks);
    80000f7e:	00010517          	auipc	a0,0x10
    80000f82:	48a50513          	addi	a0,a0,1162 # 80011408 <lock_locks>
    80000f86:	00000097          	auipc	ra,0x0
    80000f8a:	ee6080e7          	jalr	-282(ra) # 80000e6c <release>
}
    80000f8e:	60e2                	ld	ra,24(sp)
    80000f90:	6442                	ld	s0,16(sp)
    80000f92:	64a2                	ld	s1,8(sp)
    80000f94:	6105                	addi	sp,sp,32
    80000f96:	8082                	ret

0000000080000f98 <snprint_lock>:
#ifdef LAB_LOCK
int
snprint_lock(char *buf, int sz, struct spinlock *lk)
{
  int n = 0;
  if(lk->n > 0) {
    80000f98:	4e5c                	lw	a5,28(a2)
    80000f9a:	00f04463          	bgtz	a5,80000fa2 <snprint_lock+0xa>
  int n = 0;
    80000f9e:	4501                	li	a0,0
    n = snprintf(buf, sz, "lock: %s: #fetch-and-add %d #acquire() %d\n",
                 lk->name, lk->nts, lk->n);
  }
  return n;
}
    80000fa0:	8082                	ret
{
    80000fa2:	1141                	addi	sp,sp,-16
    80000fa4:	e406                	sd	ra,8(sp)
    80000fa6:	e022                	sd	s0,0(sp)
    80000fa8:	0800                	addi	s0,sp,16
    n = snprintf(buf, sz, "lock: %s: #fetch-and-add %d #acquire() %d\n",
    80000faa:	4e18                	lw	a4,24(a2)
    80000fac:	6614                	ld	a3,8(a2)
    80000fae:	00007617          	auipc	a2,0x7
    80000fb2:	10a60613          	addi	a2,a2,266 # 800080b8 <digits+0x78>
    80000fb6:	00006097          	auipc	ra,0x6
    80000fba:	a2c080e7          	jalr	-1492(ra) # 800069e2 <snprintf>
}
    80000fbe:	60a2                	ld	ra,8(sp)
    80000fc0:	6402                	ld	s0,0(sp)
    80000fc2:	0141                	addi	sp,sp,16
    80000fc4:	8082                	ret

0000000080000fc6 <statslock>:

int
statslock(char *buf, int sz) {
    80000fc6:	7159                	addi	sp,sp,-112
    80000fc8:	f486                	sd	ra,104(sp)
    80000fca:	f0a2                	sd	s0,96(sp)
    80000fcc:	eca6                	sd	s1,88(sp)
    80000fce:	e8ca                	sd	s2,80(sp)
    80000fd0:	e4ce                	sd	s3,72(sp)
    80000fd2:	e0d2                	sd	s4,64(sp)
    80000fd4:	fc56                	sd	s5,56(sp)
    80000fd6:	f85a                	sd	s6,48(sp)
    80000fd8:	f45e                	sd	s7,40(sp)
    80000fda:	f062                	sd	s8,32(sp)
    80000fdc:	ec66                	sd	s9,24(sp)
    80000fde:	e86a                	sd	s10,16(sp)
    80000fe0:	e46e                	sd	s11,8(sp)
    80000fe2:	1880                	addi	s0,sp,112
    80000fe4:	8aaa                	mv	s5,a0
    80000fe6:	8b2e                	mv	s6,a1
  int n;
  int tot = 0;

  acquire(&lock_locks);
    80000fe8:	00010517          	auipc	a0,0x10
    80000fec:	42050513          	addi	a0,a0,1056 # 80011408 <lock_locks>
    80000ff0:	00000097          	auipc	ra,0x0
    80000ff4:	dac080e7          	jalr	-596(ra) # 80000d9c <acquire>
  n = snprintf(buf, sz, "--- lock kmem/bcache stats\n");
    80000ff8:	00007617          	auipc	a2,0x7
    80000ffc:	0f060613          	addi	a2,a2,240 # 800080e8 <digits+0xa8>
    80001000:	85da                	mv	a1,s6
    80001002:	8556                	mv	a0,s5
    80001004:	00006097          	auipc	ra,0x6
    80001008:	9de080e7          	jalr	-1570(ra) # 800069e2 <snprintf>
    8000100c:	892a                	mv	s2,a0
  for(int i = 0; i < NLOCK; i++) {
    8000100e:	00010c97          	auipc	s9,0x10
    80001012:	41ac8c93          	addi	s9,s9,1050 # 80011428 <locks>
    80001016:	00011c17          	auipc	s8,0x11
    8000101a:	3b2c0c13          	addi	s8,s8,946 # 800123c8 <pid_lock>
  n = snprintf(buf, sz, "--- lock kmem/bcache stats\n");
    8000101e:	84e6                	mv	s1,s9
  int tot = 0;
    80001020:	4a01                	li	s4,0
    if(locks[i] == 0)
      break;
    if(strncmp(locks[i]->name, "bcache", strlen("bcache")) == 0 ||
    80001022:	00007b97          	auipc	s7,0x7
    80001026:	0e6b8b93          	addi	s7,s7,230 # 80008108 <digits+0xc8>
       strncmp(locks[i]->name, "kmem", strlen("kmem")) == 0) {
    8000102a:	00007d17          	auipc	s10,0x7
    8000102e:	0e6d0d13          	addi	s10,s10,230 # 80008110 <digits+0xd0>
    80001032:	a01d                	j	80001058 <statslock+0x92>
      tot += locks[i]->nts;
    80001034:	0009b603          	ld	a2,0(s3)
    80001038:	4e1c                	lw	a5,24(a2)
    8000103a:	01478a3b          	addw	s4,a5,s4
      n += snprint_lock(buf +n, sz-n, locks[i]);
    8000103e:	412b05bb          	subw	a1,s6,s2
    80001042:	012a8533          	add	a0,s5,s2
    80001046:	00000097          	auipc	ra,0x0
    8000104a:	f52080e7          	jalr	-174(ra) # 80000f98 <snprint_lock>
    8000104e:	0125093b          	addw	s2,a0,s2
  for(int i = 0; i < NLOCK; i++) {
    80001052:	04a1                	addi	s1,s1,8
    80001054:	05848763          	beq	s1,s8,800010a2 <statslock+0xdc>
    if(locks[i] == 0)
    80001058:	89a6                	mv	s3,s1
    8000105a:	609c                	ld	a5,0(s1)
    8000105c:	c3b9                	beqz	a5,800010a2 <statslock+0xdc>
    if(strncmp(locks[i]->name, "bcache", strlen("bcache")) == 0 ||
    8000105e:	0087bd83          	ld	s11,8(a5)
    80001062:	855e                	mv	a0,s7
    80001064:	00000097          	auipc	ra,0x0
    80001068:	2a0080e7          	jalr	672(ra) # 80001304 <strlen>
    8000106c:	0005061b          	sext.w	a2,a0
    80001070:	85de                	mv	a1,s7
    80001072:	856e                	mv	a0,s11
    80001074:	00000097          	auipc	ra,0x0
    80001078:	1e4080e7          	jalr	484(ra) # 80001258 <strncmp>
    8000107c:	dd45                	beqz	a0,80001034 <statslock+0x6e>
       strncmp(locks[i]->name, "kmem", strlen("kmem")) == 0) {
    8000107e:	609c                	ld	a5,0(s1)
    80001080:	0087bd83          	ld	s11,8(a5)
    80001084:	856a                	mv	a0,s10
    80001086:	00000097          	auipc	ra,0x0
    8000108a:	27e080e7          	jalr	638(ra) # 80001304 <strlen>
    8000108e:	0005061b          	sext.w	a2,a0
    80001092:	85ea                	mv	a1,s10
    80001094:	856e                	mv	a0,s11
    80001096:	00000097          	auipc	ra,0x0
    8000109a:	1c2080e7          	jalr	450(ra) # 80001258 <strncmp>
    if(strncmp(locks[i]->name, "bcache", strlen("bcache")) == 0 ||
    8000109e:	f955                	bnez	a0,80001052 <statslock+0x8c>
    800010a0:	bf51                	j	80001034 <statslock+0x6e>
    }
  }
  
  n += snprintf(buf+n, sz-n, "--- top 5 contended locks:\n");
    800010a2:	00007617          	auipc	a2,0x7
    800010a6:	07660613          	addi	a2,a2,118 # 80008118 <digits+0xd8>
    800010aa:	412b05bb          	subw	a1,s6,s2
    800010ae:	012a8533          	add	a0,s5,s2
    800010b2:	00006097          	auipc	ra,0x6
    800010b6:	930080e7          	jalr	-1744(ra) # 800069e2 <snprintf>
    800010ba:	012509bb          	addw	s3,a0,s2
    800010be:	4b95                	li	s7,5
  int last = 100000000;
    800010c0:	05f5e537          	lui	a0,0x5f5e
    800010c4:	10050513          	addi	a0,a0,256 # 5f5e100 <_entry-0x7a0a1f00>
  // stupid way to compute top 5 contended locks
  for(int t = 0; t < 5; t++) {
    int top = 0;
    for(int i = 0; i < NLOCK; i++) {
    800010c8:	4c01                	li	s8,0
      if(locks[i] == 0)
        break;
      if(locks[i]->nts > locks[top]->nts && locks[i]->nts < last) {
    800010ca:	00010497          	auipc	s1,0x10
    800010ce:	35e48493          	addi	s1,s1,862 # 80011428 <locks>
    for(int i = 0; i < NLOCK; i++) {
    800010d2:	1f400913          	li	s2,500
    800010d6:	a881                	j	80001126 <statslock+0x160>
    800010d8:	2705                	addiw	a4,a4,1
    800010da:	06a1                	addi	a3,a3,8
    800010dc:	03270063          	beq	a4,s2,800010fc <statslock+0x136>
      if(locks[i] == 0)
    800010e0:	629c                	ld	a5,0(a3)
    800010e2:	cf89                	beqz	a5,800010fc <statslock+0x136>
      if(locks[i]->nts > locks[top]->nts && locks[i]->nts < last) {
    800010e4:	4f90                	lw	a2,24(a5)
    800010e6:	00359793          	slli	a5,a1,0x3
    800010ea:	97a6                	add	a5,a5,s1
    800010ec:	639c                	ld	a5,0(a5)
    800010ee:	4f9c                	lw	a5,24(a5)
    800010f0:	fec7d4e3          	bge	a5,a2,800010d8 <statslock+0x112>
    800010f4:	fea652e3          	bge	a2,a0,800010d8 <statslock+0x112>
    800010f8:	85ba                	mv	a1,a4
    800010fa:	bff9                	j	800010d8 <statslock+0x112>
        top = i;
      }
    }
    n += snprint_lock(buf+n, sz-n, locks[top]);
    800010fc:	058e                	slli	a1,a1,0x3
    800010fe:	00b48d33          	add	s10,s1,a1
    80001102:	000d3603          	ld	a2,0(s10)
    80001106:	413b05bb          	subw	a1,s6,s3
    8000110a:	013a8533          	add	a0,s5,s3
    8000110e:	00000097          	auipc	ra,0x0
    80001112:	e8a080e7          	jalr	-374(ra) # 80000f98 <snprint_lock>
    80001116:	013509bb          	addw	s3,a0,s3
    last = locks[top]->nts;
    8000111a:	000d3783          	ld	a5,0(s10)
    8000111e:	4f88                	lw	a0,24(a5)
  for(int t = 0; t < 5; t++) {
    80001120:	3bfd                	addiw	s7,s7,-1
    80001122:	000b8663          	beqz	s7,8000112e <statslock+0x168>
  int tot = 0;
    80001126:	86e6                	mv	a3,s9
    for(int i = 0; i < NLOCK; i++) {
    80001128:	8762                	mv	a4,s8
    int top = 0;
    8000112a:	85e2                	mv	a1,s8
    8000112c:	bf55                	j	800010e0 <statslock+0x11a>
  }
  n += snprintf(buf+n, sz-n, "tot= %d\n", tot);
    8000112e:	86d2                	mv	a3,s4
    80001130:	00007617          	auipc	a2,0x7
    80001134:	00860613          	addi	a2,a2,8 # 80008138 <digits+0xf8>
    80001138:	413b05bb          	subw	a1,s6,s3
    8000113c:	013a8533          	add	a0,s5,s3
    80001140:	00006097          	auipc	ra,0x6
    80001144:	8a2080e7          	jalr	-1886(ra) # 800069e2 <snprintf>
    80001148:	013509bb          	addw	s3,a0,s3
  release(&lock_locks);  
    8000114c:	00010517          	auipc	a0,0x10
    80001150:	2bc50513          	addi	a0,a0,700 # 80011408 <lock_locks>
    80001154:	00000097          	auipc	ra,0x0
    80001158:	d18080e7          	jalr	-744(ra) # 80000e6c <release>
  return n;
}
    8000115c:	854e                	mv	a0,s3
    8000115e:	70a6                	ld	ra,104(sp)
    80001160:	7406                	ld	s0,96(sp)
    80001162:	64e6                	ld	s1,88(sp)
    80001164:	6946                	ld	s2,80(sp)
    80001166:	69a6                	ld	s3,72(sp)
    80001168:	6a06                	ld	s4,64(sp)
    8000116a:	7ae2                	ld	s5,56(sp)
    8000116c:	7b42                	ld	s6,48(sp)
    8000116e:	7ba2                	ld	s7,40(sp)
    80001170:	7c02                	ld	s8,32(sp)
    80001172:	6ce2                	ld	s9,24(sp)
    80001174:	6d42                	ld	s10,16(sp)
    80001176:	6da2                	ld	s11,8(sp)
    80001178:	6165                	addi	sp,sp,112
    8000117a:	8082                	ret

000000008000117c <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    8000117c:	1141                	addi	sp,sp,-16
    8000117e:	e422                	sd	s0,8(sp)
    80001180:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80001182:	ce09                	beqz	a2,8000119c <memset+0x20>
    80001184:	87aa                	mv	a5,a0
    80001186:	fff6071b          	addiw	a4,a2,-1
    8000118a:	1702                	slli	a4,a4,0x20
    8000118c:	9301                	srli	a4,a4,0x20
    8000118e:	0705                	addi	a4,a4,1
    80001190:	972a                	add	a4,a4,a0
    cdst[i] = c;
    80001192:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80001196:	0785                	addi	a5,a5,1
    80001198:	fee79de3          	bne	a5,a4,80001192 <memset+0x16>
  }
  return dst;
}
    8000119c:	6422                	ld	s0,8(sp)
    8000119e:	0141                	addi	sp,sp,16
    800011a0:	8082                	ret

00000000800011a2 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    800011a2:	1141                	addi	sp,sp,-16
    800011a4:	e422                	sd	s0,8(sp)
    800011a6:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    800011a8:	ca05                	beqz	a2,800011d8 <memcmp+0x36>
    800011aa:	fff6069b          	addiw	a3,a2,-1
    800011ae:	1682                	slli	a3,a3,0x20
    800011b0:	9281                	srli	a3,a3,0x20
    800011b2:	0685                	addi	a3,a3,1
    800011b4:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    800011b6:	00054783          	lbu	a5,0(a0)
    800011ba:	0005c703          	lbu	a4,0(a1)
    800011be:	00e79863          	bne	a5,a4,800011ce <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    800011c2:	0505                	addi	a0,a0,1
    800011c4:	0585                	addi	a1,a1,1
  while(n-- > 0){
    800011c6:	fed518e3          	bne	a0,a3,800011b6 <memcmp+0x14>
  }

  return 0;
    800011ca:	4501                	li	a0,0
    800011cc:	a019                	j	800011d2 <memcmp+0x30>
      return *s1 - *s2;
    800011ce:	40e7853b          	subw	a0,a5,a4
}
    800011d2:	6422                	ld	s0,8(sp)
    800011d4:	0141                	addi	sp,sp,16
    800011d6:	8082                	ret
  return 0;
    800011d8:	4501                	li	a0,0
    800011da:	bfe5                	j	800011d2 <memcmp+0x30>

00000000800011dc <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    800011dc:	1141                	addi	sp,sp,-16
    800011de:	e422                	sd	s0,8(sp)
    800011e0:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  s = src;
  d = dst;
  if(s < d && s + n > d){
    800011e2:	00a5f963          	bgeu	a1,a0,800011f4 <memmove+0x18>
    800011e6:	02061713          	slli	a4,a2,0x20
    800011ea:	9301                	srli	a4,a4,0x20
    800011ec:	00e587b3          	add	a5,a1,a4
    800011f0:	02f56563          	bltu	a0,a5,8000121a <memmove+0x3e>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    800011f4:	fff6069b          	addiw	a3,a2,-1
    800011f8:	ce11                	beqz	a2,80001214 <memmove+0x38>
    800011fa:	1682                	slli	a3,a3,0x20
    800011fc:	9281                	srli	a3,a3,0x20
    800011fe:	0685                	addi	a3,a3,1
    80001200:	96ae                	add	a3,a3,a1
    80001202:	87aa                	mv	a5,a0
      *d++ = *s++;
    80001204:	0585                	addi	a1,a1,1
    80001206:	0785                	addi	a5,a5,1
    80001208:	fff5c703          	lbu	a4,-1(a1)
    8000120c:	fee78fa3          	sb	a4,-1(a5)
    while(n-- > 0)
    80001210:	fed59ae3          	bne	a1,a3,80001204 <memmove+0x28>

  return dst;
}
    80001214:	6422                	ld	s0,8(sp)
    80001216:	0141                	addi	sp,sp,16
    80001218:	8082                	ret
    d += n;
    8000121a:	972a                	add	a4,a4,a0
    while(n-- > 0)
    8000121c:	fff6069b          	addiw	a3,a2,-1
    80001220:	da75                	beqz	a2,80001214 <memmove+0x38>
    80001222:	02069613          	slli	a2,a3,0x20
    80001226:	9201                	srli	a2,a2,0x20
    80001228:	fff64613          	not	a2,a2
    8000122c:	963e                	add	a2,a2,a5
      *--d = *--s;
    8000122e:	17fd                	addi	a5,a5,-1
    80001230:	177d                	addi	a4,a4,-1
    80001232:	0007c683          	lbu	a3,0(a5)
    80001236:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
    8000123a:	fec79ae3          	bne	a5,a2,8000122e <memmove+0x52>
    8000123e:	bfd9                	j	80001214 <memmove+0x38>

0000000080001240 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80001240:	1141                	addi	sp,sp,-16
    80001242:	e406                	sd	ra,8(sp)
    80001244:	e022                	sd	s0,0(sp)
    80001246:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80001248:	00000097          	auipc	ra,0x0
    8000124c:	f94080e7          	jalr	-108(ra) # 800011dc <memmove>
}
    80001250:	60a2                	ld	ra,8(sp)
    80001252:	6402                	ld	s0,0(sp)
    80001254:	0141                	addi	sp,sp,16
    80001256:	8082                	ret

0000000080001258 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80001258:	1141                	addi	sp,sp,-16
    8000125a:	e422                	sd	s0,8(sp)
    8000125c:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    8000125e:	ce11                	beqz	a2,8000127a <strncmp+0x22>
    80001260:	00054783          	lbu	a5,0(a0)
    80001264:	cf89                	beqz	a5,8000127e <strncmp+0x26>
    80001266:	0005c703          	lbu	a4,0(a1)
    8000126a:	00f71a63          	bne	a4,a5,8000127e <strncmp+0x26>
    n--, p++, q++;
    8000126e:	367d                	addiw	a2,a2,-1
    80001270:	0505                	addi	a0,a0,1
    80001272:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80001274:	f675                	bnez	a2,80001260 <strncmp+0x8>
  if(n == 0)
    return 0;
    80001276:	4501                	li	a0,0
    80001278:	a809                	j	8000128a <strncmp+0x32>
    8000127a:	4501                	li	a0,0
    8000127c:	a039                	j	8000128a <strncmp+0x32>
  if(n == 0)
    8000127e:	ca09                	beqz	a2,80001290 <strncmp+0x38>
  return (uchar)*p - (uchar)*q;
    80001280:	00054503          	lbu	a0,0(a0)
    80001284:	0005c783          	lbu	a5,0(a1)
    80001288:	9d1d                	subw	a0,a0,a5
}
    8000128a:	6422                	ld	s0,8(sp)
    8000128c:	0141                	addi	sp,sp,16
    8000128e:	8082                	ret
    return 0;
    80001290:	4501                	li	a0,0
    80001292:	bfe5                	j	8000128a <strncmp+0x32>

0000000080001294 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80001294:	1141                	addi	sp,sp,-16
    80001296:	e422                	sd	s0,8(sp)
    80001298:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    8000129a:	872a                	mv	a4,a0
    8000129c:	8832                	mv	a6,a2
    8000129e:	367d                	addiw	a2,a2,-1
    800012a0:	01005963          	blez	a6,800012b2 <strncpy+0x1e>
    800012a4:	0705                	addi	a4,a4,1
    800012a6:	0005c783          	lbu	a5,0(a1)
    800012aa:	fef70fa3          	sb	a5,-1(a4)
    800012ae:	0585                	addi	a1,a1,1
    800012b0:	f7f5                	bnez	a5,8000129c <strncpy+0x8>
    ;
  while(n-- > 0)
    800012b2:	00c05d63          	blez	a2,800012cc <strncpy+0x38>
    800012b6:	86ba                	mv	a3,a4
    *s++ = 0;
    800012b8:	0685                	addi	a3,a3,1
    800012ba:	fe068fa3          	sb	zero,-1(a3)
  while(n-- > 0)
    800012be:	fff6c793          	not	a5,a3
    800012c2:	9fb9                	addw	a5,a5,a4
    800012c4:	010787bb          	addw	a5,a5,a6
    800012c8:	fef048e3          	bgtz	a5,800012b8 <strncpy+0x24>
  return os;
}
    800012cc:	6422                	ld	s0,8(sp)
    800012ce:	0141                	addi	sp,sp,16
    800012d0:	8082                	ret

00000000800012d2 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    800012d2:	1141                	addi	sp,sp,-16
    800012d4:	e422                	sd	s0,8(sp)
    800012d6:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    800012d8:	02c05363          	blez	a2,800012fe <safestrcpy+0x2c>
    800012dc:	fff6069b          	addiw	a3,a2,-1
    800012e0:	1682                	slli	a3,a3,0x20
    800012e2:	9281                	srli	a3,a3,0x20
    800012e4:	96ae                	add	a3,a3,a1
    800012e6:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    800012e8:	00d58963          	beq	a1,a3,800012fa <safestrcpy+0x28>
    800012ec:	0585                	addi	a1,a1,1
    800012ee:	0785                	addi	a5,a5,1
    800012f0:	fff5c703          	lbu	a4,-1(a1)
    800012f4:	fee78fa3          	sb	a4,-1(a5)
    800012f8:	fb65                	bnez	a4,800012e8 <safestrcpy+0x16>
    ;
  *s = 0;
    800012fa:	00078023          	sb	zero,0(a5)
  return os;
}
    800012fe:	6422                	ld	s0,8(sp)
    80001300:	0141                	addi	sp,sp,16
    80001302:	8082                	ret

0000000080001304 <strlen>:

int
strlen(const char *s)
{
    80001304:	1141                	addi	sp,sp,-16
    80001306:	e422                	sd	s0,8(sp)
    80001308:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    8000130a:	00054783          	lbu	a5,0(a0)
    8000130e:	cf91                	beqz	a5,8000132a <strlen+0x26>
    80001310:	0505                	addi	a0,a0,1
    80001312:	87aa                	mv	a5,a0
    80001314:	4685                	li	a3,1
    80001316:	9e89                	subw	a3,a3,a0
    80001318:	00f6853b          	addw	a0,a3,a5
    8000131c:	0785                	addi	a5,a5,1
    8000131e:	fff7c703          	lbu	a4,-1(a5)
    80001322:	fb7d                	bnez	a4,80001318 <strlen+0x14>
    ;
  return n;
}
    80001324:	6422                	ld	s0,8(sp)
    80001326:	0141                	addi	sp,sp,16
    80001328:	8082                	ret
  for(n = 0; s[n]; n++)
    8000132a:	4501                	li	a0,0
    8000132c:	bfe5                	j	80001324 <strlen+0x20>

000000008000132e <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    8000132e:	1141                	addi	sp,sp,-16
    80001330:	e406                	sd	ra,8(sp)
    80001332:	e022                	sd	s0,0(sp)
    80001334:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80001336:	00001097          	auipc	ra,0x1
    8000133a:	a82080e7          	jalr	-1406(ra) # 80001db8 <cpuid>
#endif    
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    8000133e:	00008717          	auipc	a4,0x8
    80001342:	cce70713          	addi	a4,a4,-818 # 8000900c <started>
  if(cpuid() == 0){
    80001346:	c139                	beqz	a0,8000138c <main+0x5e>
    while(started == 0)
    80001348:	431c                	lw	a5,0(a4)
    8000134a:	2781                	sext.w	a5,a5
    8000134c:	dff5                	beqz	a5,80001348 <main+0x1a>
      ;
    __sync_synchronize();
    8000134e:	0ff0000f          	fence
    printf("hart %d starting\n", cpuid());
    80001352:	00001097          	auipc	ra,0x1
    80001356:	a66080e7          	jalr	-1434(ra) # 80001db8 <cpuid>
    8000135a:	85aa                	mv	a1,a0
    8000135c:	00007517          	auipc	a0,0x7
    80001360:	e0450513          	addi	a0,a0,-508 # 80008160 <digits+0x120>
    80001364:	fffff097          	auipc	ra,0xfffff
    80001368:	236080e7          	jalr	566(ra) # 8000059a <printf>
    kvminithart();    // turn on paging
    8000136c:	00000097          	auipc	ra,0x0
    80001370:	186080e7          	jalr	390(ra) # 800014f2 <kvminithart>
    trapinithart();   // install kernel trap vector
    80001374:	00001097          	auipc	ra,0x1
    80001378:	6ce080e7          	jalr	1742(ra) # 80002a42 <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    8000137c:	00005097          	auipc	ra,0x5
    80001380:	ea4080e7          	jalr	-348(ra) # 80006220 <plicinithart>
  }

  scheduler();        
    80001384:	00001097          	auipc	ra,0x1
    80001388:	f90080e7          	jalr	-112(ra) # 80002314 <scheduler>
    consoleinit();
    8000138c:	fffff097          	auipc	ra,0xfffff
    80001390:	0d6080e7          	jalr	214(ra) # 80000462 <consoleinit>
    statsinit();
    80001394:	00005097          	auipc	ra,0x5
    80001398:	572080e7          	jalr	1394(ra) # 80006906 <statsinit>
    printfinit();
    8000139c:	fffff097          	auipc	ra,0xfffff
    800013a0:	3e4080e7          	jalr	996(ra) # 80000780 <printfinit>
    printf("\n");
    800013a4:	00007517          	auipc	a0,0x7
    800013a8:	dcc50513          	addi	a0,a0,-564 # 80008170 <digits+0x130>
    800013ac:	fffff097          	auipc	ra,0xfffff
    800013b0:	1ee080e7          	jalr	494(ra) # 8000059a <printf>
    printf("xv6 kernel is booting\n");
    800013b4:	00007517          	auipc	a0,0x7
    800013b8:	d9450513          	addi	a0,a0,-620 # 80008148 <digits+0x108>
    800013bc:	fffff097          	auipc	ra,0xfffff
    800013c0:	1de080e7          	jalr	478(ra) # 8000059a <printf>
    printf("\n");
    800013c4:	00007517          	auipc	a0,0x7
    800013c8:	dac50513          	addi	a0,a0,-596 # 80008170 <digits+0x130>
    800013cc:	fffff097          	auipc	ra,0xfffff
    800013d0:	1ce080e7          	jalr	462(ra) # 8000059a <printf>
    kinit();         // physical page allocator
    800013d4:	fffff097          	auipc	ra,0xfffff
    800013d8:	74a080e7          	jalr	1866(ra) # 80000b1e <kinit>
    kvminit();       // create kernel page table
    800013dc:	00000097          	auipc	ra,0x0
    800013e0:	242080e7          	jalr	578(ra) # 8000161e <kvminit>
    kvminithart();   // turn on paging
    800013e4:	00000097          	auipc	ra,0x0
    800013e8:	10e080e7          	jalr	270(ra) # 800014f2 <kvminithart>
    procinit();      // process table
    800013ec:	00001097          	auipc	ra,0x1
    800013f0:	8fc080e7          	jalr	-1796(ra) # 80001ce8 <procinit>
    trapinit();      // trap vectors
    800013f4:	00001097          	auipc	ra,0x1
    800013f8:	626080e7          	jalr	1574(ra) # 80002a1a <trapinit>
    trapinithart();  // install kernel trap vector
    800013fc:	00001097          	auipc	ra,0x1
    80001400:	646080e7          	jalr	1606(ra) # 80002a42 <trapinithart>
    plicinit();      // set up interrupt controller
    80001404:	00005097          	auipc	ra,0x5
    80001408:	e06080e7          	jalr	-506(ra) # 8000620a <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    8000140c:	00005097          	auipc	ra,0x5
    80001410:	e14080e7          	jalr	-492(ra) # 80006220 <plicinithart>
    binit();         // buffer cache
    80001414:	00002097          	auipc	ra,0x2
    80001418:	d70080e7          	jalr	-656(ra) # 80003184 <binit>
    iinit();         // inode cache
    8000141c:	00002097          	auipc	ra,0x2
    80001420:	62a080e7          	jalr	1578(ra) # 80003a46 <iinit>
    fileinit();      // file table
    80001424:	00003097          	auipc	ra,0x3
    80001428:	5da080e7          	jalr	1498(ra) # 800049fe <fileinit>
    virtio_disk_init(); // emulated hard disk
    8000142c:	00005097          	auipc	ra,0x5
    80001430:	f16080e7          	jalr	-234(ra) # 80006342 <virtio_disk_init>
    userinit();      // first user process
    80001434:	00001097          	auipc	ra,0x1
    80001438:	c7a080e7          	jalr	-902(ra) # 800020ae <userinit>
    __sync_synchronize();
    8000143c:	0ff0000f          	fence
    started = 1;
    80001440:	4785                	li	a5,1
    80001442:	00008717          	auipc	a4,0x8
    80001446:	bcf72523          	sw	a5,-1078(a4) # 8000900c <started>
    8000144a:	bf2d                	j	80001384 <main+0x56>

000000008000144c <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
static pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    8000144c:	7139                	addi	sp,sp,-64
    8000144e:	fc06                	sd	ra,56(sp)
    80001450:	f822                	sd	s0,48(sp)
    80001452:	f426                	sd	s1,40(sp)
    80001454:	f04a                	sd	s2,32(sp)
    80001456:	ec4e                	sd	s3,24(sp)
    80001458:	e852                	sd	s4,16(sp)
    8000145a:	e456                	sd	s5,8(sp)
    8000145c:	e05a                	sd	s6,0(sp)
    8000145e:	0080                	addi	s0,sp,64
    80001460:	84aa                	mv	s1,a0
    80001462:	89ae                	mv	s3,a1
    80001464:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    80001466:	57fd                	li	a5,-1
    80001468:	83e9                	srli	a5,a5,0x1a
    8000146a:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    8000146c:	4b31                	li	s6,12
  if(va >= MAXVA)
    8000146e:	04b7f263          	bgeu	a5,a1,800014b2 <walk+0x66>
    panic("walk");
    80001472:	00007517          	auipc	a0,0x7
    80001476:	d0650513          	addi	a0,a0,-762 # 80008178 <digits+0x138>
    8000147a:	fffff097          	auipc	ra,0xfffff
    8000147e:	0d6080e7          	jalr	214(ra) # 80000550 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80001482:	060a8663          	beqz	s5,800014ee <walk+0xa2>
    80001486:	fffff097          	auipc	ra,0xfffff
    8000148a:	7d8080e7          	jalr	2008(ra) # 80000c5e <kalloc>
    8000148e:	84aa                	mv	s1,a0
    80001490:	c529                	beqz	a0,800014da <walk+0x8e>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80001492:	6605                	lui	a2,0x1
    80001494:	4581                	li	a1,0
    80001496:	00000097          	auipc	ra,0x0
    8000149a:	ce6080e7          	jalr	-794(ra) # 8000117c <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    8000149e:	00c4d793          	srli	a5,s1,0xc
    800014a2:	07aa                	slli	a5,a5,0xa
    800014a4:	0017e793          	ori	a5,a5,1
    800014a8:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    800014ac:	3a5d                	addiw	s4,s4,-9
    800014ae:	036a0063          	beq	s4,s6,800014ce <walk+0x82>
    pte_t *pte = &pagetable[PX(level, va)];
    800014b2:	0149d933          	srl	s2,s3,s4
    800014b6:	1ff97913          	andi	s2,s2,511
    800014ba:	090e                	slli	s2,s2,0x3
    800014bc:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    800014be:	00093483          	ld	s1,0(s2)
    800014c2:	0014f793          	andi	a5,s1,1
    800014c6:	dfd5                	beqz	a5,80001482 <walk+0x36>
      pagetable = (pagetable_t)PTE2PA(*pte);
    800014c8:	80a9                	srli	s1,s1,0xa
    800014ca:	04b2                	slli	s1,s1,0xc
    800014cc:	b7c5                	j	800014ac <walk+0x60>
    }
  }
  return &pagetable[PX(0, va)];
    800014ce:	00c9d513          	srli	a0,s3,0xc
    800014d2:	1ff57513          	andi	a0,a0,511
    800014d6:	050e                	slli	a0,a0,0x3
    800014d8:	9526                	add	a0,a0,s1
}
    800014da:	70e2                	ld	ra,56(sp)
    800014dc:	7442                	ld	s0,48(sp)
    800014de:	74a2                	ld	s1,40(sp)
    800014e0:	7902                	ld	s2,32(sp)
    800014e2:	69e2                	ld	s3,24(sp)
    800014e4:	6a42                	ld	s4,16(sp)
    800014e6:	6aa2                	ld	s5,8(sp)
    800014e8:	6b02                	ld	s6,0(sp)
    800014ea:	6121                	addi	sp,sp,64
    800014ec:	8082                	ret
        return 0;
    800014ee:	4501                	li	a0,0
    800014f0:	b7ed                	j	800014da <walk+0x8e>

00000000800014f2 <kvminithart>:
{
    800014f2:	1141                	addi	sp,sp,-16
    800014f4:	e422                	sd	s0,8(sp)
    800014f6:	0800                	addi	s0,sp,16
  w_satp(MAKE_SATP(kernel_pagetable));
    800014f8:	00008797          	auipc	a5,0x8
    800014fc:	b187b783          	ld	a5,-1256(a5) # 80009010 <kernel_pagetable>
    80001500:	83b1                	srli	a5,a5,0xc
    80001502:	577d                	li	a4,-1
    80001504:	177e                	slli	a4,a4,0x3f
    80001506:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80001508:	18079073          	csrw	satp,a5
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    8000150c:	12000073          	sfence.vma
}
    80001510:	6422                	ld	s0,8(sp)
    80001512:	0141                	addi	sp,sp,16
    80001514:	8082                	ret

0000000080001516 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    80001516:	57fd                	li	a5,-1
    80001518:	83e9                	srli	a5,a5,0x1a
    8000151a:	00b7f463          	bgeu	a5,a1,80001522 <walkaddr+0xc>
    return 0;
    8000151e:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80001520:	8082                	ret
{
    80001522:	1141                	addi	sp,sp,-16
    80001524:	e406                	sd	ra,8(sp)
    80001526:	e022                	sd	s0,0(sp)
    80001528:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    8000152a:	4601                	li	a2,0
    8000152c:	00000097          	auipc	ra,0x0
    80001530:	f20080e7          	jalr	-224(ra) # 8000144c <walk>
  if(pte == 0)
    80001534:	c105                	beqz	a0,80001554 <walkaddr+0x3e>
  if((*pte & PTE_V) == 0)
    80001536:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    80001538:	0117f693          	andi	a3,a5,17
    8000153c:	4745                	li	a4,17
    return 0;
    8000153e:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    80001540:	00e68663          	beq	a3,a4,8000154c <walkaddr+0x36>
}
    80001544:	60a2                	ld	ra,8(sp)
    80001546:	6402                	ld	s0,0(sp)
    80001548:	0141                	addi	sp,sp,16
    8000154a:	8082                	ret
  pa = PTE2PA(*pte);
    8000154c:	00a7d513          	srli	a0,a5,0xa
    80001550:	0532                	slli	a0,a0,0xc
  return pa;
    80001552:	bfcd                	j	80001544 <walkaddr+0x2e>
    return 0;
    80001554:	4501                	li	a0,0
    80001556:	b7fd                	j	80001544 <walkaddr+0x2e>

0000000080001558 <mappages>:
// physical addresses starting at pa. va and size might not
// be page-aligned. Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80001558:	715d                	addi	sp,sp,-80
    8000155a:	e486                	sd	ra,72(sp)
    8000155c:	e0a2                	sd	s0,64(sp)
    8000155e:	fc26                	sd	s1,56(sp)
    80001560:	f84a                	sd	s2,48(sp)
    80001562:	f44e                	sd	s3,40(sp)
    80001564:	f052                	sd	s4,32(sp)
    80001566:	ec56                	sd	s5,24(sp)
    80001568:	e85a                	sd	s6,16(sp)
    8000156a:	e45e                	sd	s7,8(sp)
    8000156c:	0880                	addi	s0,sp,80
    8000156e:	8aaa                	mv	s5,a0
    80001570:	8b3a                	mv	s6,a4
  uint64 a, last;
  pte_t *pte;

  a = PGROUNDDOWN(va);
    80001572:	777d                	lui	a4,0xfffff
    80001574:	00e5f7b3          	and	a5,a1,a4
  last = PGROUNDDOWN(va + size - 1);
    80001578:	167d                	addi	a2,a2,-1
    8000157a:	00b609b3          	add	s3,a2,a1
    8000157e:	00e9f9b3          	and	s3,s3,a4
  a = PGROUNDDOWN(va);
    80001582:	893e                	mv	s2,a5
    80001584:	40f68a33          	sub	s4,a3,a5
    if(*pte & PTE_V)
      panic("remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    80001588:	6b85                	lui	s7,0x1
    8000158a:	012a04b3          	add	s1,s4,s2
    if((pte = walk(pagetable, a, 1)) == 0)
    8000158e:	4605                	li	a2,1
    80001590:	85ca                	mv	a1,s2
    80001592:	8556                	mv	a0,s5
    80001594:	00000097          	auipc	ra,0x0
    80001598:	eb8080e7          	jalr	-328(ra) # 8000144c <walk>
    8000159c:	c51d                	beqz	a0,800015ca <mappages+0x72>
    if(*pte & PTE_V)
    8000159e:	611c                	ld	a5,0(a0)
    800015a0:	8b85                	andi	a5,a5,1
    800015a2:	ef81                	bnez	a5,800015ba <mappages+0x62>
    *pte = PA2PTE(pa) | perm | PTE_V;
    800015a4:	80b1                	srli	s1,s1,0xc
    800015a6:	04aa                	slli	s1,s1,0xa
    800015a8:	0164e4b3          	or	s1,s1,s6
    800015ac:	0014e493          	ori	s1,s1,1
    800015b0:	e104                	sd	s1,0(a0)
    if(a == last)
    800015b2:	03390863          	beq	s2,s3,800015e2 <mappages+0x8a>
    a += PGSIZE;
    800015b6:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    800015b8:	bfc9                	j	8000158a <mappages+0x32>
      panic("remap");
    800015ba:	00007517          	auipc	a0,0x7
    800015be:	bc650513          	addi	a0,a0,-1082 # 80008180 <digits+0x140>
    800015c2:	fffff097          	auipc	ra,0xfffff
    800015c6:	f8e080e7          	jalr	-114(ra) # 80000550 <panic>
      return -1;
    800015ca:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    800015cc:	60a6                	ld	ra,72(sp)
    800015ce:	6406                	ld	s0,64(sp)
    800015d0:	74e2                	ld	s1,56(sp)
    800015d2:	7942                	ld	s2,48(sp)
    800015d4:	79a2                	ld	s3,40(sp)
    800015d6:	7a02                	ld	s4,32(sp)
    800015d8:	6ae2                	ld	s5,24(sp)
    800015da:	6b42                	ld	s6,16(sp)
    800015dc:	6ba2                	ld	s7,8(sp)
    800015de:	6161                	addi	sp,sp,80
    800015e0:	8082                	ret
  return 0;
    800015e2:	4501                	li	a0,0
    800015e4:	b7e5                	j	800015cc <mappages+0x74>

00000000800015e6 <kvmmap>:
{
    800015e6:	1141                	addi	sp,sp,-16
    800015e8:	e406                	sd	ra,8(sp)
    800015ea:	e022                	sd	s0,0(sp)
    800015ec:	0800                	addi	s0,sp,16
    800015ee:	8736                	mv	a4,a3
  if(mappages(kernel_pagetable, va, sz, pa, perm) != 0)
    800015f0:	86ae                	mv	a3,a1
    800015f2:	85aa                	mv	a1,a0
    800015f4:	00008517          	auipc	a0,0x8
    800015f8:	a1c53503          	ld	a0,-1508(a0) # 80009010 <kernel_pagetable>
    800015fc:	00000097          	auipc	ra,0x0
    80001600:	f5c080e7          	jalr	-164(ra) # 80001558 <mappages>
    80001604:	e509                	bnez	a0,8000160e <kvmmap+0x28>
}
    80001606:	60a2                	ld	ra,8(sp)
    80001608:	6402                	ld	s0,0(sp)
    8000160a:	0141                	addi	sp,sp,16
    8000160c:	8082                	ret
    panic("kvmmap");
    8000160e:	00007517          	auipc	a0,0x7
    80001612:	b7a50513          	addi	a0,a0,-1158 # 80008188 <digits+0x148>
    80001616:	fffff097          	auipc	ra,0xfffff
    8000161a:	f3a080e7          	jalr	-198(ra) # 80000550 <panic>

000000008000161e <kvminit>:
{
    8000161e:	1101                	addi	sp,sp,-32
    80001620:	ec06                	sd	ra,24(sp)
    80001622:	e822                	sd	s0,16(sp)
    80001624:	e426                	sd	s1,8(sp)
    80001626:	1000                	addi	s0,sp,32
  kernel_pagetable = (pagetable_t) kalloc();
    80001628:	fffff097          	auipc	ra,0xfffff
    8000162c:	636080e7          	jalr	1590(ra) # 80000c5e <kalloc>
    80001630:	00008797          	auipc	a5,0x8
    80001634:	9ea7b023          	sd	a0,-1568(a5) # 80009010 <kernel_pagetable>
  memset(kernel_pagetable, 0, PGSIZE);
    80001638:	6605                	lui	a2,0x1
    8000163a:	4581                	li	a1,0
    8000163c:	00000097          	auipc	ra,0x0
    80001640:	b40080e7          	jalr	-1216(ra) # 8000117c <memset>
  kvmmap(UART0, UART0, PGSIZE, PTE_R | PTE_W);
    80001644:	4699                	li	a3,6
    80001646:	6605                	lui	a2,0x1
    80001648:	100005b7          	lui	a1,0x10000
    8000164c:	10000537          	lui	a0,0x10000
    80001650:	00000097          	auipc	ra,0x0
    80001654:	f96080e7          	jalr	-106(ra) # 800015e6 <kvmmap>
  kvmmap(VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    80001658:	4699                	li	a3,6
    8000165a:	6605                	lui	a2,0x1
    8000165c:	100015b7          	lui	a1,0x10001
    80001660:	10001537          	lui	a0,0x10001
    80001664:	00000097          	auipc	ra,0x0
    80001668:	f82080e7          	jalr	-126(ra) # 800015e6 <kvmmap>
  kvmmap(PLIC, PLIC, 0x400000, PTE_R | PTE_W);
    8000166c:	4699                	li	a3,6
    8000166e:	00400637          	lui	a2,0x400
    80001672:	0c0005b7          	lui	a1,0xc000
    80001676:	0c000537          	lui	a0,0xc000
    8000167a:	00000097          	auipc	ra,0x0
    8000167e:	f6c080e7          	jalr	-148(ra) # 800015e6 <kvmmap>
  kvmmap(KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    80001682:	00007497          	auipc	s1,0x7
    80001686:	97e48493          	addi	s1,s1,-1666 # 80008000 <etext>
    8000168a:	46a9                	li	a3,10
    8000168c:	80007617          	auipc	a2,0x80007
    80001690:	97460613          	addi	a2,a2,-1676 # 8000 <_entry-0x7fff8000>
    80001694:	4585                	li	a1,1
    80001696:	05fe                	slli	a1,a1,0x1f
    80001698:	852e                	mv	a0,a1
    8000169a:	00000097          	auipc	ra,0x0
    8000169e:	f4c080e7          	jalr	-180(ra) # 800015e6 <kvmmap>
  kvmmap((uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    800016a2:	4699                	li	a3,6
    800016a4:	4645                	li	a2,17
    800016a6:	066e                	slli	a2,a2,0x1b
    800016a8:	8e05                	sub	a2,a2,s1
    800016aa:	85a6                	mv	a1,s1
    800016ac:	8526                	mv	a0,s1
    800016ae:	00000097          	auipc	ra,0x0
    800016b2:	f38080e7          	jalr	-200(ra) # 800015e6 <kvmmap>
  kvmmap(TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    800016b6:	46a9                	li	a3,10
    800016b8:	6605                	lui	a2,0x1
    800016ba:	00006597          	auipc	a1,0x6
    800016be:	94658593          	addi	a1,a1,-1722 # 80007000 <_trampoline>
    800016c2:	04000537          	lui	a0,0x4000
    800016c6:	157d                	addi	a0,a0,-1
    800016c8:	0532                	slli	a0,a0,0xc
    800016ca:	00000097          	auipc	ra,0x0
    800016ce:	f1c080e7          	jalr	-228(ra) # 800015e6 <kvmmap>
}
    800016d2:	60e2                	ld	ra,24(sp)
    800016d4:	6442                	ld	s0,16(sp)
    800016d6:	64a2                	ld	s1,8(sp)
    800016d8:	6105                	addi	sp,sp,32
    800016da:	8082                	ret

00000000800016dc <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. The mappings must exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    800016dc:	715d                	addi	sp,sp,-80
    800016de:	e486                	sd	ra,72(sp)
    800016e0:	e0a2                	sd	s0,64(sp)
    800016e2:	fc26                	sd	s1,56(sp)
    800016e4:	f84a                	sd	s2,48(sp)
    800016e6:	f44e                	sd	s3,40(sp)
    800016e8:	f052                	sd	s4,32(sp)
    800016ea:	ec56                	sd	s5,24(sp)
    800016ec:	e85a                	sd	s6,16(sp)
    800016ee:	e45e                	sd	s7,8(sp)
    800016f0:	0880                	addi	s0,sp,80
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    800016f2:	03459793          	slli	a5,a1,0x34
    800016f6:	e795                	bnez	a5,80001722 <uvmunmap+0x46>
    800016f8:	8a2a                	mv	s4,a0
    800016fa:	892e                	mv	s2,a1
    800016fc:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800016fe:	0632                	slli	a2,a2,0xc
    80001700:	00b609b3          	add	s3,a2,a1
    if((pte = walk(pagetable, a, 0)) == 0)
      panic("uvmunmap: walk");
    if((*pte & PTE_V) == 0)
      panic("uvmunmap: not mapped");
    if(PTE_FLAGS(*pte) == PTE_V)
    80001704:	4b85                	li	s7,1
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001706:	6b05                	lui	s6,0x1
    80001708:	0735e863          	bltu	a1,s3,80001778 <uvmunmap+0x9c>
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
  }
}
    8000170c:	60a6                	ld	ra,72(sp)
    8000170e:	6406                	ld	s0,64(sp)
    80001710:	74e2                	ld	s1,56(sp)
    80001712:	7942                	ld	s2,48(sp)
    80001714:	79a2                	ld	s3,40(sp)
    80001716:	7a02                	ld	s4,32(sp)
    80001718:	6ae2                	ld	s5,24(sp)
    8000171a:	6b42                	ld	s6,16(sp)
    8000171c:	6ba2                	ld	s7,8(sp)
    8000171e:	6161                	addi	sp,sp,80
    80001720:	8082                	ret
    panic("uvmunmap: not aligned");
    80001722:	00007517          	auipc	a0,0x7
    80001726:	a6e50513          	addi	a0,a0,-1426 # 80008190 <digits+0x150>
    8000172a:	fffff097          	auipc	ra,0xfffff
    8000172e:	e26080e7          	jalr	-474(ra) # 80000550 <panic>
      panic("uvmunmap: walk");
    80001732:	00007517          	auipc	a0,0x7
    80001736:	a7650513          	addi	a0,a0,-1418 # 800081a8 <digits+0x168>
    8000173a:	fffff097          	auipc	ra,0xfffff
    8000173e:	e16080e7          	jalr	-490(ra) # 80000550 <panic>
      panic("uvmunmap: not mapped");
    80001742:	00007517          	auipc	a0,0x7
    80001746:	a7650513          	addi	a0,a0,-1418 # 800081b8 <digits+0x178>
    8000174a:	fffff097          	auipc	ra,0xfffff
    8000174e:	e06080e7          	jalr	-506(ra) # 80000550 <panic>
      panic("uvmunmap: not a leaf");
    80001752:	00007517          	auipc	a0,0x7
    80001756:	a7e50513          	addi	a0,a0,-1410 # 800081d0 <digits+0x190>
    8000175a:	fffff097          	auipc	ra,0xfffff
    8000175e:	df6080e7          	jalr	-522(ra) # 80000550 <panic>
      uint64 pa = PTE2PA(*pte);
    80001762:	8129                	srli	a0,a0,0xa
      kfree((void*)pa);
    80001764:	0532                	slli	a0,a0,0xc
    80001766:	fffff097          	auipc	ra,0xfffff
    8000176a:	2c6080e7          	jalr	710(ra) # 80000a2c <kfree>
    *pte = 0;
    8000176e:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001772:	995a                	add	s2,s2,s6
    80001774:	f9397ce3          	bgeu	s2,s3,8000170c <uvmunmap+0x30>
    if((pte = walk(pagetable, a, 0)) == 0)
    80001778:	4601                	li	a2,0
    8000177a:	85ca                	mv	a1,s2
    8000177c:	8552                	mv	a0,s4
    8000177e:	00000097          	auipc	ra,0x0
    80001782:	cce080e7          	jalr	-818(ra) # 8000144c <walk>
    80001786:	84aa                	mv	s1,a0
    80001788:	d54d                	beqz	a0,80001732 <uvmunmap+0x56>
    if((*pte & PTE_V) == 0)
    8000178a:	6108                	ld	a0,0(a0)
    8000178c:	00157793          	andi	a5,a0,1
    80001790:	dbcd                	beqz	a5,80001742 <uvmunmap+0x66>
    if(PTE_FLAGS(*pte) == PTE_V)
    80001792:	3ff57793          	andi	a5,a0,1023
    80001796:	fb778ee3          	beq	a5,s7,80001752 <uvmunmap+0x76>
    if(do_free){
    8000179a:	fc0a8ae3          	beqz	s5,8000176e <uvmunmap+0x92>
    8000179e:	b7d1                	j	80001762 <uvmunmap+0x86>

00000000800017a0 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    800017a0:	1101                	addi	sp,sp,-32
    800017a2:	ec06                	sd	ra,24(sp)
    800017a4:	e822                	sd	s0,16(sp)
    800017a6:	e426                	sd	s1,8(sp)
    800017a8:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    800017aa:	fffff097          	auipc	ra,0xfffff
    800017ae:	4b4080e7          	jalr	1204(ra) # 80000c5e <kalloc>
    800017b2:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800017b4:	c519                	beqz	a0,800017c2 <uvmcreate+0x22>
    return 0;
  memset(pagetable, 0, PGSIZE);
    800017b6:	6605                	lui	a2,0x1
    800017b8:	4581                	li	a1,0
    800017ba:	00000097          	auipc	ra,0x0
    800017be:	9c2080e7          	jalr	-1598(ra) # 8000117c <memset>
  return pagetable;
}
    800017c2:	8526                	mv	a0,s1
    800017c4:	60e2                	ld	ra,24(sp)
    800017c6:	6442                	ld	s0,16(sp)
    800017c8:	64a2                	ld	s1,8(sp)
    800017ca:	6105                	addi	sp,sp,32
    800017cc:	8082                	ret

00000000800017ce <uvminit>:
// Load the user initcode into address 0 of pagetable,
// for the very first process.
// sz must be less than a page.
void
uvminit(pagetable_t pagetable, uchar *src, uint sz)
{
    800017ce:	7179                	addi	sp,sp,-48
    800017d0:	f406                	sd	ra,40(sp)
    800017d2:	f022                	sd	s0,32(sp)
    800017d4:	ec26                	sd	s1,24(sp)
    800017d6:	e84a                	sd	s2,16(sp)
    800017d8:	e44e                	sd	s3,8(sp)
    800017da:	e052                	sd	s4,0(sp)
    800017dc:	1800                	addi	s0,sp,48
  char *mem;

  if(sz >= PGSIZE)
    800017de:	6785                	lui	a5,0x1
    800017e0:	04f67863          	bgeu	a2,a5,80001830 <uvminit+0x62>
    800017e4:	8a2a                	mv	s4,a0
    800017e6:	89ae                	mv	s3,a1
    800017e8:	84b2                	mv	s1,a2
    panic("inituvm: more than a page");
  mem = kalloc();
    800017ea:	fffff097          	auipc	ra,0xfffff
    800017ee:	474080e7          	jalr	1140(ra) # 80000c5e <kalloc>
    800017f2:	892a                	mv	s2,a0
  memset(mem, 0, PGSIZE);
    800017f4:	6605                	lui	a2,0x1
    800017f6:	4581                	li	a1,0
    800017f8:	00000097          	auipc	ra,0x0
    800017fc:	984080e7          	jalr	-1660(ra) # 8000117c <memset>
  mappages(pagetable, 0, PGSIZE, (uint64)mem, PTE_W|PTE_R|PTE_X|PTE_U);
    80001800:	4779                	li	a4,30
    80001802:	86ca                	mv	a3,s2
    80001804:	6605                	lui	a2,0x1
    80001806:	4581                	li	a1,0
    80001808:	8552                	mv	a0,s4
    8000180a:	00000097          	auipc	ra,0x0
    8000180e:	d4e080e7          	jalr	-690(ra) # 80001558 <mappages>
  memmove(mem, src, sz);
    80001812:	8626                	mv	a2,s1
    80001814:	85ce                	mv	a1,s3
    80001816:	854a                	mv	a0,s2
    80001818:	00000097          	auipc	ra,0x0
    8000181c:	9c4080e7          	jalr	-1596(ra) # 800011dc <memmove>
}
    80001820:	70a2                	ld	ra,40(sp)
    80001822:	7402                	ld	s0,32(sp)
    80001824:	64e2                	ld	s1,24(sp)
    80001826:	6942                	ld	s2,16(sp)
    80001828:	69a2                	ld	s3,8(sp)
    8000182a:	6a02                	ld	s4,0(sp)
    8000182c:	6145                	addi	sp,sp,48
    8000182e:	8082                	ret
    panic("inituvm: more than a page");
    80001830:	00007517          	auipc	a0,0x7
    80001834:	9b850513          	addi	a0,a0,-1608 # 800081e8 <digits+0x1a8>
    80001838:	fffff097          	auipc	ra,0xfffff
    8000183c:	d18080e7          	jalr	-744(ra) # 80000550 <panic>

0000000080001840 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    80001840:	1101                	addi	sp,sp,-32
    80001842:	ec06                	sd	ra,24(sp)
    80001844:	e822                	sd	s0,16(sp)
    80001846:	e426                	sd	s1,8(sp)
    80001848:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    8000184a:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    8000184c:	00b67d63          	bgeu	a2,a1,80001866 <uvmdealloc+0x26>
    80001850:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    80001852:	6785                	lui	a5,0x1
    80001854:	17fd                	addi	a5,a5,-1
    80001856:	00f60733          	add	a4,a2,a5
    8000185a:	767d                	lui	a2,0xfffff
    8000185c:	8f71                	and	a4,a4,a2
    8000185e:	97ae                	add	a5,a5,a1
    80001860:	8ff1                	and	a5,a5,a2
    80001862:	00f76863          	bltu	a4,a5,80001872 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    80001866:	8526                	mv	a0,s1
    80001868:	60e2                	ld	ra,24(sp)
    8000186a:	6442                	ld	s0,16(sp)
    8000186c:	64a2                	ld	s1,8(sp)
    8000186e:	6105                	addi	sp,sp,32
    80001870:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    80001872:	8f99                	sub	a5,a5,a4
    80001874:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    80001876:	4685                	li	a3,1
    80001878:	0007861b          	sext.w	a2,a5
    8000187c:	85ba                	mv	a1,a4
    8000187e:	00000097          	auipc	ra,0x0
    80001882:	e5e080e7          	jalr	-418(ra) # 800016dc <uvmunmap>
    80001886:	b7c5                	j	80001866 <uvmdealloc+0x26>

0000000080001888 <uvmalloc>:
  if(newsz < oldsz)
    80001888:	0ab66163          	bltu	a2,a1,8000192a <uvmalloc+0xa2>
{
    8000188c:	7139                	addi	sp,sp,-64
    8000188e:	fc06                	sd	ra,56(sp)
    80001890:	f822                	sd	s0,48(sp)
    80001892:	f426                	sd	s1,40(sp)
    80001894:	f04a                	sd	s2,32(sp)
    80001896:	ec4e                	sd	s3,24(sp)
    80001898:	e852                	sd	s4,16(sp)
    8000189a:	e456                	sd	s5,8(sp)
    8000189c:	0080                	addi	s0,sp,64
    8000189e:	8aaa                	mv	s5,a0
    800018a0:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    800018a2:	6985                	lui	s3,0x1
    800018a4:	19fd                	addi	s3,s3,-1
    800018a6:	95ce                	add	a1,a1,s3
    800018a8:	79fd                	lui	s3,0xfffff
    800018aa:	0135f9b3          	and	s3,a1,s3
  for(a = oldsz; a < newsz; a += PGSIZE){
    800018ae:	08c9f063          	bgeu	s3,a2,8000192e <uvmalloc+0xa6>
    800018b2:	894e                	mv	s2,s3
    mem = kalloc();
    800018b4:	fffff097          	auipc	ra,0xfffff
    800018b8:	3aa080e7          	jalr	938(ra) # 80000c5e <kalloc>
    800018bc:	84aa                	mv	s1,a0
    if(mem == 0){
    800018be:	c51d                	beqz	a0,800018ec <uvmalloc+0x64>
    memset(mem, 0, PGSIZE);
    800018c0:	6605                	lui	a2,0x1
    800018c2:	4581                	li	a1,0
    800018c4:	00000097          	auipc	ra,0x0
    800018c8:	8b8080e7          	jalr	-1864(ra) # 8000117c <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_W|PTE_X|PTE_R|PTE_U) != 0){
    800018cc:	4779                	li	a4,30
    800018ce:	86a6                	mv	a3,s1
    800018d0:	6605                	lui	a2,0x1
    800018d2:	85ca                	mv	a1,s2
    800018d4:	8556                	mv	a0,s5
    800018d6:	00000097          	auipc	ra,0x0
    800018da:	c82080e7          	jalr	-894(ra) # 80001558 <mappages>
    800018de:	e905                	bnez	a0,8000190e <uvmalloc+0x86>
  for(a = oldsz; a < newsz; a += PGSIZE){
    800018e0:	6785                	lui	a5,0x1
    800018e2:	993e                	add	s2,s2,a5
    800018e4:	fd4968e3          	bltu	s2,s4,800018b4 <uvmalloc+0x2c>
  return newsz;
    800018e8:	8552                	mv	a0,s4
    800018ea:	a809                	j	800018fc <uvmalloc+0x74>
      uvmdealloc(pagetable, a, oldsz);
    800018ec:	864e                	mv	a2,s3
    800018ee:	85ca                	mv	a1,s2
    800018f0:	8556                	mv	a0,s5
    800018f2:	00000097          	auipc	ra,0x0
    800018f6:	f4e080e7          	jalr	-178(ra) # 80001840 <uvmdealloc>
      return 0;
    800018fa:	4501                	li	a0,0
}
    800018fc:	70e2                	ld	ra,56(sp)
    800018fe:	7442                	ld	s0,48(sp)
    80001900:	74a2                	ld	s1,40(sp)
    80001902:	7902                	ld	s2,32(sp)
    80001904:	69e2                	ld	s3,24(sp)
    80001906:	6a42                	ld	s4,16(sp)
    80001908:	6aa2                	ld	s5,8(sp)
    8000190a:	6121                	addi	sp,sp,64
    8000190c:	8082                	ret
      kfree(mem);
    8000190e:	8526                	mv	a0,s1
    80001910:	fffff097          	auipc	ra,0xfffff
    80001914:	11c080e7          	jalr	284(ra) # 80000a2c <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001918:	864e                	mv	a2,s3
    8000191a:	85ca                	mv	a1,s2
    8000191c:	8556                	mv	a0,s5
    8000191e:	00000097          	auipc	ra,0x0
    80001922:	f22080e7          	jalr	-222(ra) # 80001840 <uvmdealloc>
      return 0;
    80001926:	4501                	li	a0,0
    80001928:	bfd1                	j	800018fc <uvmalloc+0x74>
    return oldsz;
    8000192a:	852e                	mv	a0,a1
}
    8000192c:	8082                	ret
  return newsz;
    8000192e:	8532                	mv	a0,a2
    80001930:	b7f1                	j	800018fc <uvmalloc+0x74>

0000000080001932 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    80001932:	7179                	addi	sp,sp,-48
    80001934:	f406                	sd	ra,40(sp)
    80001936:	f022                	sd	s0,32(sp)
    80001938:	ec26                	sd	s1,24(sp)
    8000193a:	e84a                	sd	s2,16(sp)
    8000193c:	e44e                	sd	s3,8(sp)
    8000193e:	e052                	sd	s4,0(sp)
    80001940:	1800                	addi	s0,sp,48
    80001942:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    80001944:	84aa                	mv	s1,a0
    80001946:	6905                	lui	s2,0x1
    80001948:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    8000194a:	4985                	li	s3,1
    8000194c:	a821                	j	80001964 <freewalk+0x32>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    8000194e:	8129                	srli	a0,a0,0xa
      freewalk((pagetable_t)child);
    80001950:	0532                	slli	a0,a0,0xc
    80001952:	00000097          	auipc	ra,0x0
    80001956:	fe0080e7          	jalr	-32(ra) # 80001932 <freewalk>
      pagetable[i] = 0;
    8000195a:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    8000195e:	04a1                	addi	s1,s1,8
    80001960:	03248163          	beq	s1,s2,80001982 <freewalk+0x50>
    pte_t pte = pagetable[i];
    80001964:	6088                	ld	a0,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    80001966:	00f57793          	andi	a5,a0,15
    8000196a:	ff3782e3          	beq	a5,s3,8000194e <freewalk+0x1c>
    } else if(pte & PTE_V){
    8000196e:	8905                	andi	a0,a0,1
    80001970:	d57d                	beqz	a0,8000195e <freewalk+0x2c>
      panic("freewalk: leaf");
    80001972:	00007517          	auipc	a0,0x7
    80001976:	89650513          	addi	a0,a0,-1898 # 80008208 <digits+0x1c8>
    8000197a:	fffff097          	auipc	ra,0xfffff
    8000197e:	bd6080e7          	jalr	-1066(ra) # 80000550 <panic>
    }
  }
  kfree((void*)pagetable);
    80001982:	8552                	mv	a0,s4
    80001984:	fffff097          	auipc	ra,0xfffff
    80001988:	0a8080e7          	jalr	168(ra) # 80000a2c <kfree>
}
    8000198c:	70a2                	ld	ra,40(sp)
    8000198e:	7402                	ld	s0,32(sp)
    80001990:	64e2                	ld	s1,24(sp)
    80001992:	6942                	ld	s2,16(sp)
    80001994:	69a2                	ld	s3,8(sp)
    80001996:	6a02                	ld	s4,0(sp)
    80001998:	6145                	addi	sp,sp,48
    8000199a:	8082                	ret

000000008000199c <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    8000199c:	1101                	addi	sp,sp,-32
    8000199e:	ec06                	sd	ra,24(sp)
    800019a0:	e822                	sd	s0,16(sp)
    800019a2:	e426                	sd	s1,8(sp)
    800019a4:	1000                	addi	s0,sp,32
    800019a6:	84aa                	mv	s1,a0
  if(sz > 0)
    800019a8:	e999                	bnez	a1,800019be <uvmfree+0x22>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    800019aa:	8526                	mv	a0,s1
    800019ac:	00000097          	auipc	ra,0x0
    800019b0:	f86080e7          	jalr	-122(ra) # 80001932 <freewalk>
}
    800019b4:	60e2                	ld	ra,24(sp)
    800019b6:	6442                	ld	s0,16(sp)
    800019b8:	64a2                	ld	s1,8(sp)
    800019ba:	6105                	addi	sp,sp,32
    800019bc:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    800019be:	6605                	lui	a2,0x1
    800019c0:	167d                	addi	a2,a2,-1
    800019c2:	962e                	add	a2,a2,a1
    800019c4:	4685                	li	a3,1
    800019c6:	8231                	srli	a2,a2,0xc
    800019c8:	4581                	li	a1,0
    800019ca:	00000097          	auipc	ra,0x0
    800019ce:	d12080e7          	jalr	-750(ra) # 800016dc <uvmunmap>
    800019d2:	bfe1                	j	800019aa <uvmfree+0xe>

00000000800019d4 <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    800019d4:	c679                	beqz	a2,80001aa2 <uvmcopy+0xce>
{
    800019d6:	715d                	addi	sp,sp,-80
    800019d8:	e486                	sd	ra,72(sp)
    800019da:	e0a2                	sd	s0,64(sp)
    800019dc:	fc26                	sd	s1,56(sp)
    800019de:	f84a                	sd	s2,48(sp)
    800019e0:	f44e                	sd	s3,40(sp)
    800019e2:	f052                	sd	s4,32(sp)
    800019e4:	ec56                	sd	s5,24(sp)
    800019e6:	e85a                	sd	s6,16(sp)
    800019e8:	e45e                	sd	s7,8(sp)
    800019ea:	0880                	addi	s0,sp,80
    800019ec:	8b2a                	mv	s6,a0
    800019ee:	8aae                	mv	s5,a1
    800019f0:	8a32                	mv	s4,a2
  for(i = 0; i < sz; i += PGSIZE){
    800019f2:	4981                	li	s3,0
    if((pte = walk(old, i, 0)) == 0)
    800019f4:	4601                	li	a2,0
    800019f6:	85ce                	mv	a1,s3
    800019f8:	855a                	mv	a0,s6
    800019fa:	00000097          	auipc	ra,0x0
    800019fe:	a52080e7          	jalr	-1454(ra) # 8000144c <walk>
    80001a02:	c531                	beqz	a0,80001a4e <uvmcopy+0x7a>
      panic("uvmcopy: pte should exist");
    if((*pte & PTE_V) == 0)
    80001a04:	6118                	ld	a4,0(a0)
    80001a06:	00177793          	andi	a5,a4,1
    80001a0a:	cbb1                	beqz	a5,80001a5e <uvmcopy+0x8a>
      panic("uvmcopy: page not present");
    pa = PTE2PA(*pte);
    80001a0c:	00a75593          	srli	a1,a4,0xa
    80001a10:	00c59b93          	slli	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    80001a14:	3ff77493          	andi	s1,a4,1023
    if((mem = kalloc()) == 0)
    80001a18:	fffff097          	auipc	ra,0xfffff
    80001a1c:	246080e7          	jalr	582(ra) # 80000c5e <kalloc>
    80001a20:	892a                	mv	s2,a0
    80001a22:	c939                	beqz	a0,80001a78 <uvmcopy+0xa4>
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    80001a24:	6605                	lui	a2,0x1
    80001a26:	85de                	mv	a1,s7
    80001a28:	fffff097          	auipc	ra,0xfffff
    80001a2c:	7b4080e7          	jalr	1972(ra) # 800011dc <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    80001a30:	8726                	mv	a4,s1
    80001a32:	86ca                	mv	a3,s2
    80001a34:	6605                	lui	a2,0x1
    80001a36:	85ce                	mv	a1,s3
    80001a38:	8556                	mv	a0,s5
    80001a3a:	00000097          	auipc	ra,0x0
    80001a3e:	b1e080e7          	jalr	-1250(ra) # 80001558 <mappages>
    80001a42:	e515                	bnez	a0,80001a6e <uvmcopy+0x9a>
  for(i = 0; i < sz; i += PGSIZE){
    80001a44:	6785                	lui	a5,0x1
    80001a46:	99be                	add	s3,s3,a5
    80001a48:	fb49e6e3          	bltu	s3,s4,800019f4 <uvmcopy+0x20>
    80001a4c:	a081                	j	80001a8c <uvmcopy+0xb8>
      panic("uvmcopy: pte should exist");
    80001a4e:	00006517          	auipc	a0,0x6
    80001a52:	7ca50513          	addi	a0,a0,1994 # 80008218 <digits+0x1d8>
    80001a56:	fffff097          	auipc	ra,0xfffff
    80001a5a:	afa080e7          	jalr	-1286(ra) # 80000550 <panic>
      panic("uvmcopy: page not present");
    80001a5e:	00006517          	auipc	a0,0x6
    80001a62:	7da50513          	addi	a0,a0,2010 # 80008238 <digits+0x1f8>
    80001a66:	fffff097          	auipc	ra,0xfffff
    80001a6a:	aea080e7          	jalr	-1302(ra) # 80000550 <panic>
      kfree(mem);
    80001a6e:	854a                	mv	a0,s2
    80001a70:	fffff097          	auipc	ra,0xfffff
    80001a74:	fbc080e7          	jalr	-68(ra) # 80000a2c <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80001a78:	4685                	li	a3,1
    80001a7a:	00c9d613          	srli	a2,s3,0xc
    80001a7e:	4581                	li	a1,0
    80001a80:	8556                	mv	a0,s5
    80001a82:	00000097          	auipc	ra,0x0
    80001a86:	c5a080e7          	jalr	-934(ra) # 800016dc <uvmunmap>
  return -1;
    80001a8a:	557d                	li	a0,-1
}
    80001a8c:	60a6                	ld	ra,72(sp)
    80001a8e:	6406                	ld	s0,64(sp)
    80001a90:	74e2                	ld	s1,56(sp)
    80001a92:	7942                	ld	s2,48(sp)
    80001a94:	79a2                	ld	s3,40(sp)
    80001a96:	7a02                	ld	s4,32(sp)
    80001a98:	6ae2                	ld	s5,24(sp)
    80001a9a:	6b42                	ld	s6,16(sp)
    80001a9c:	6ba2                	ld	s7,8(sp)
    80001a9e:	6161                	addi	sp,sp,80
    80001aa0:	8082                	ret
  return 0;
    80001aa2:	4501                	li	a0,0
}
    80001aa4:	8082                	ret

0000000080001aa6 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    80001aa6:	1141                	addi	sp,sp,-16
    80001aa8:	e406                	sd	ra,8(sp)
    80001aaa:	e022                	sd	s0,0(sp)
    80001aac:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    80001aae:	4601                	li	a2,0
    80001ab0:	00000097          	auipc	ra,0x0
    80001ab4:	99c080e7          	jalr	-1636(ra) # 8000144c <walk>
  if(pte == 0)
    80001ab8:	c901                	beqz	a0,80001ac8 <uvmclear+0x22>
    panic("uvmclear");
  *pte &= ~PTE_U;
    80001aba:	611c                	ld	a5,0(a0)
    80001abc:	9bbd                	andi	a5,a5,-17
    80001abe:	e11c                	sd	a5,0(a0)
}
    80001ac0:	60a2                	ld	ra,8(sp)
    80001ac2:	6402                	ld	s0,0(sp)
    80001ac4:	0141                	addi	sp,sp,16
    80001ac6:	8082                	ret
    panic("uvmclear");
    80001ac8:	00006517          	auipc	a0,0x6
    80001acc:	79050513          	addi	a0,a0,1936 # 80008258 <digits+0x218>
    80001ad0:	fffff097          	auipc	ra,0xfffff
    80001ad4:	a80080e7          	jalr	-1408(ra) # 80000550 <panic>

0000000080001ad8 <copyout>:
int
copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    80001ad8:	c6bd                	beqz	a3,80001b46 <copyout+0x6e>
{
    80001ada:	715d                	addi	sp,sp,-80
    80001adc:	e486                	sd	ra,72(sp)
    80001ade:	e0a2                	sd	s0,64(sp)
    80001ae0:	fc26                	sd	s1,56(sp)
    80001ae2:	f84a                	sd	s2,48(sp)
    80001ae4:	f44e                	sd	s3,40(sp)
    80001ae6:	f052                	sd	s4,32(sp)
    80001ae8:	ec56                	sd	s5,24(sp)
    80001aea:	e85a                	sd	s6,16(sp)
    80001aec:	e45e                	sd	s7,8(sp)
    80001aee:	e062                	sd	s8,0(sp)
    80001af0:	0880                	addi	s0,sp,80
    80001af2:	8b2a                	mv	s6,a0
    80001af4:	8c2e                	mv	s8,a1
    80001af6:	8a32                	mv	s4,a2
    80001af8:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(dstva);
    80001afa:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (dstva - va0);
    80001afc:	6a85                	lui	s5,0x1
    80001afe:	a015                	j	80001b22 <copyout+0x4a>
    if(n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80001b00:	9562                	add	a0,a0,s8
    80001b02:	0004861b          	sext.w	a2,s1
    80001b06:	85d2                	mv	a1,s4
    80001b08:	41250533          	sub	a0,a0,s2
    80001b0c:	fffff097          	auipc	ra,0xfffff
    80001b10:	6d0080e7          	jalr	1744(ra) # 800011dc <memmove>

    len -= n;
    80001b14:	409989b3          	sub	s3,s3,s1
    src += n;
    80001b18:	9a26                	add	s4,s4,s1
    dstva = va0 + PGSIZE;
    80001b1a:	01590c33          	add	s8,s2,s5
  while(len > 0){
    80001b1e:	02098263          	beqz	s3,80001b42 <copyout+0x6a>
    va0 = PGROUNDDOWN(dstva);
    80001b22:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    80001b26:	85ca                	mv	a1,s2
    80001b28:	855a                	mv	a0,s6
    80001b2a:	00000097          	auipc	ra,0x0
    80001b2e:	9ec080e7          	jalr	-1556(ra) # 80001516 <walkaddr>
    if(pa0 == 0)
    80001b32:	cd01                	beqz	a0,80001b4a <copyout+0x72>
    n = PGSIZE - (dstva - va0);
    80001b34:	418904b3          	sub	s1,s2,s8
    80001b38:	94d6                	add	s1,s1,s5
    if(n > len)
    80001b3a:	fc99f3e3          	bgeu	s3,s1,80001b00 <copyout+0x28>
    80001b3e:	84ce                	mv	s1,s3
    80001b40:	b7c1                	j	80001b00 <copyout+0x28>
  }
  return 0;
    80001b42:	4501                	li	a0,0
    80001b44:	a021                	j	80001b4c <copyout+0x74>
    80001b46:	4501                	li	a0,0
}
    80001b48:	8082                	ret
      return -1;
    80001b4a:	557d                	li	a0,-1
}
    80001b4c:	60a6                	ld	ra,72(sp)
    80001b4e:	6406                	ld	s0,64(sp)
    80001b50:	74e2                	ld	s1,56(sp)
    80001b52:	7942                	ld	s2,48(sp)
    80001b54:	79a2                	ld	s3,40(sp)
    80001b56:	7a02                	ld	s4,32(sp)
    80001b58:	6ae2                	ld	s5,24(sp)
    80001b5a:	6b42                	ld	s6,16(sp)
    80001b5c:	6ba2                	ld	s7,8(sp)
    80001b5e:	6c02                	ld	s8,0(sp)
    80001b60:	6161                	addi	sp,sp,80
    80001b62:	8082                	ret

0000000080001b64 <copyin>:
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    80001b64:	c6bd                	beqz	a3,80001bd2 <copyin+0x6e>
{
    80001b66:	715d                	addi	sp,sp,-80
    80001b68:	e486                	sd	ra,72(sp)
    80001b6a:	e0a2                	sd	s0,64(sp)
    80001b6c:	fc26                	sd	s1,56(sp)
    80001b6e:	f84a                	sd	s2,48(sp)
    80001b70:	f44e                	sd	s3,40(sp)
    80001b72:	f052                	sd	s4,32(sp)
    80001b74:	ec56                	sd	s5,24(sp)
    80001b76:	e85a                	sd	s6,16(sp)
    80001b78:	e45e                	sd	s7,8(sp)
    80001b7a:	e062                	sd	s8,0(sp)
    80001b7c:	0880                	addi	s0,sp,80
    80001b7e:	8b2a                	mv	s6,a0
    80001b80:	8a2e                	mv	s4,a1
    80001b82:	8c32                	mv	s8,a2
    80001b84:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    80001b86:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    80001b88:	6a85                	lui	s5,0x1
    80001b8a:	a015                	j	80001bae <copyin+0x4a>
    if(n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001b8c:	9562                	add	a0,a0,s8
    80001b8e:	0004861b          	sext.w	a2,s1
    80001b92:	412505b3          	sub	a1,a0,s2
    80001b96:	8552                	mv	a0,s4
    80001b98:	fffff097          	auipc	ra,0xfffff
    80001b9c:	644080e7          	jalr	1604(ra) # 800011dc <memmove>

    len -= n;
    80001ba0:	409989b3          	sub	s3,s3,s1
    dst += n;
    80001ba4:	9a26                	add	s4,s4,s1
    srcva = va0 + PGSIZE;
    80001ba6:	01590c33          	add	s8,s2,s5
  while(len > 0){
    80001baa:	02098263          	beqz	s3,80001bce <copyin+0x6a>
    va0 = PGROUNDDOWN(srcva);
    80001bae:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    80001bb2:	85ca                	mv	a1,s2
    80001bb4:	855a                	mv	a0,s6
    80001bb6:	00000097          	auipc	ra,0x0
    80001bba:	960080e7          	jalr	-1696(ra) # 80001516 <walkaddr>
    if(pa0 == 0)
    80001bbe:	cd01                	beqz	a0,80001bd6 <copyin+0x72>
    n = PGSIZE - (srcva - va0);
    80001bc0:	418904b3          	sub	s1,s2,s8
    80001bc4:	94d6                	add	s1,s1,s5
    if(n > len)
    80001bc6:	fc99f3e3          	bgeu	s3,s1,80001b8c <copyin+0x28>
    80001bca:	84ce                	mv	s1,s3
    80001bcc:	b7c1                	j	80001b8c <copyin+0x28>
  }
  return 0;
    80001bce:	4501                	li	a0,0
    80001bd0:	a021                	j	80001bd8 <copyin+0x74>
    80001bd2:	4501                	li	a0,0
}
    80001bd4:	8082                	ret
      return -1;
    80001bd6:	557d                	li	a0,-1
}
    80001bd8:	60a6                	ld	ra,72(sp)
    80001bda:	6406                	ld	s0,64(sp)
    80001bdc:	74e2                	ld	s1,56(sp)
    80001bde:	7942                	ld	s2,48(sp)
    80001be0:	79a2                	ld	s3,40(sp)
    80001be2:	7a02                	ld	s4,32(sp)
    80001be4:	6ae2                	ld	s5,24(sp)
    80001be6:	6b42                	ld	s6,16(sp)
    80001be8:	6ba2                	ld	s7,8(sp)
    80001bea:	6c02                	ld	s8,0(sp)
    80001bec:	6161                	addi	sp,sp,80
    80001bee:	8082                	ret

0000000080001bf0 <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    80001bf0:	c6c5                	beqz	a3,80001c98 <copyinstr+0xa8>
{
    80001bf2:	715d                	addi	sp,sp,-80
    80001bf4:	e486                	sd	ra,72(sp)
    80001bf6:	e0a2                	sd	s0,64(sp)
    80001bf8:	fc26                	sd	s1,56(sp)
    80001bfa:	f84a                	sd	s2,48(sp)
    80001bfc:	f44e                	sd	s3,40(sp)
    80001bfe:	f052                	sd	s4,32(sp)
    80001c00:	ec56                	sd	s5,24(sp)
    80001c02:	e85a                	sd	s6,16(sp)
    80001c04:	e45e                	sd	s7,8(sp)
    80001c06:	0880                	addi	s0,sp,80
    80001c08:	8a2a                	mv	s4,a0
    80001c0a:	8b2e                	mv	s6,a1
    80001c0c:	8bb2                	mv	s7,a2
    80001c0e:	84b6                	mv	s1,a3
    va0 = PGROUNDDOWN(srcva);
    80001c10:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    80001c12:	6985                	lui	s3,0x1
    80001c14:	a035                	j	80001c40 <copyinstr+0x50>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    80001c16:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    80001c1a:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    80001c1c:	0017b793          	seqz	a5,a5
    80001c20:	40f00533          	neg	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    80001c24:	60a6                	ld	ra,72(sp)
    80001c26:	6406                	ld	s0,64(sp)
    80001c28:	74e2                	ld	s1,56(sp)
    80001c2a:	7942                	ld	s2,48(sp)
    80001c2c:	79a2                	ld	s3,40(sp)
    80001c2e:	7a02                	ld	s4,32(sp)
    80001c30:	6ae2                	ld	s5,24(sp)
    80001c32:	6b42                	ld	s6,16(sp)
    80001c34:	6ba2                	ld	s7,8(sp)
    80001c36:	6161                	addi	sp,sp,80
    80001c38:	8082                	ret
    srcva = va0 + PGSIZE;
    80001c3a:	01390bb3          	add	s7,s2,s3
  while(got_null == 0 && max > 0){
    80001c3e:	c8a9                	beqz	s1,80001c90 <copyinstr+0xa0>
    va0 = PGROUNDDOWN(srcva);
    80001c40:	015bf933          	and	s2,s7,s5
    pa0 = walkaddr(pagetable, va0);
    80001c44:	85ca                	mv	a1,s2
    80001c46:	8552                	mv	a0,s4
    80001c48:	00000097          	auipc	ra,0x0
    80001c4c:	8ce080e7          	jalr	-1842(ra) # 80001516 <walkaddr>
    if(pa0 == 0)
    80001c50:	c131                	beqz	a0,80001c94 <copyinstr+0xa4>
    n = PGSIZE - (srcva - va0);
    80001c52:	41790833          	sub	a6,s2,s7
    80001c56:	984e                	add	a6,a6,s3
    if(n > max)
    80001c58:	0104f363          	bgeu	s1,a6,80001c5e <copyinstr+0x6e>
    80001c5c:	8826                	mv	a6,s1
    char *p = (char *) (pa0 + (srcva - va0));
    80001c5e:	955e                	add	a0,a0,s7
    80001c60:	41250533          	sub	a0,a0,s2
    while(n > 0){
    80001c64:	fc080be3          	beqz	a6,80001c3a <copyinstr+0x4a>
    80001c68:	985a                	add	a6,a6,s6
    80001c6a:	87da                	mv	a5,s6
      if(*p == '\0'){
    80001c6c:	41650633          	sub	a2,a0,s6
    80001c70:	14fd                	addi	s1,s1,-1
    80001c72:	9b26                	add	s6,s6,s1
    80001c74:	00f60733          	add	a4,a2,a5
    80001c78:	00074703          	lbu	a4,0(a4) # fffffffffffff000 <end+0xffffffff7ffd3fd8>
    80001c7c:	df49                	beqz	a4,80001c16 <copyinstr+0x26>
        *dst = *p;
    80001c7e:	00e78023          	sb	a4,0(a5)
      --max;
    80001c82:	40fb04b3          	sub	s1,s6,a5
      dst++;
    80001c86:	0785                	addi	a5,a5,1
    while(n > 0){
    80001c88:	ff0796e3          	bne	a5,a6,80001c74 <copyinstr+0x84>
      dst++;
    80001c8c:	8b42                	mv	s6,a6
    80001c8e:	b775                	j	80001c3a <copyinstr+0x4a>
    80001c90:	4781                	li	a5,0
    80001c92:	b769                	j	80001c1c <copyinstr+0x2c>
      return -1;
    80001c94:	557d                	li	a0,-1
    80001c96:	b779                	j	80001c24 <copyinstr+0x34>
  int got_null = 0;
    80001c98:	4781                	li	a5,0
  if(got_null){
    80001c9a:	0017b793          	seqz	a5,a5
    80001c9e:	40f00533          	neg	a0,a5
}
    80001ca2:	8082                	ret

0000000080001ca4 <wakeup1>:

// Wake up p if it is sleeping in wait(); used by exit().
// Caller must hold p->lock.
static void
wakeup1(struct proc *p)
{
    80001ca4:	1101                	addi	sp,sp,-32
    80001ca6:	ec06                	sd	ra,24(sp)
    80001ca8:	e822                	sd	s0,16(sp)
    80001caa:	e426                	sd	s1,8(sp)
    80001cac:	1000                	addi	s0,sp,32
    80001cae:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001cb0:	fffff097          	auipc	ra,0xfffff
    80001cb4:	072080e7          	jalr	114(ra) # 80000d22 <holding>
    80001cb8:	c909                	beqz	a0,80001cca <wakeup1+0x26>
    panic("wakeup1");
  if(p->chan == p && p->state == SLEEPING) {
    80001cba:	789c                	ld	a5,48(s1)
    80001cbc:	00978f63          	beq	a5,s1,80001cda <wakeup1+0x36>
    p->state = RUNNABLE;
  }
}
    80001cc0:	60e2                	ld	ra,24(sp)
    80001cc2:	6442                	ld	s0,16(sp)
    80001cc4:	64a2                	ld	s1,8(sp)
    80001cc6:	6105                	addi	sp,sp,32
    80001cc8:	8082                	ret
    panic("wakeup1");
    80001cca:	00006517          	auipc	a0,0x6
    80001cce:	59e50513          	addi	a0,a0,1438 # 80008268 <digits+0x228>
    80001cd2:	fffff097          	auipc	ra,0xfffff
    80001cd6:	87e080e7          	jalr	-1922(ra) # 80000550 <panic>
  if(p->chan == p && p->state == SLEEPING) {
    80001cda:	5098                	lw	a4,32(s1)
    80001cdc:	4785                	li	a5,1
    80001cde:	fef711e3          	bne	a4,a5,80001cc0 <wakeup1+0x1c>
    p->state = RUNNABLE;
    80001ce2:	4789                	li	a5,2
    80001ce4:	d09c                	sw	a5,32(s1)
}
    80001ce6:	bfe9                	j	80001cc0 <wakeup1+0x1c>

0000000080001ce8 <procinit>:
{
    80001ce8:	715d                	addi	sp,sp,-80
    80001cea:	e486                	sd	ra,72(sp)
    80001cec:	e0a2                	sd	s0,64(sp)
    80001cee:	fc26                	sd	s1,56(sp)
    80001cf0:	f84a                	sd	s2,48(sp)
    80001cf2:	f44e                	sd	s3,40(sp)
    80001cf4:	f052                	sd	s4,32(sp)
    80001cf6:	ec56                	sd	s5,24(sp)
    80001cf8:	e85a                	sd	s6,16(sp)
    80001cfa:	e45e                	sd	s7,8(sp)
    80001cfc:	0880                	addi	s0,sp,80
  initlock(&pid_lock, "nextpid");
    80001cfe:	00006597          	auipc	a1,0x6
    80001d02:	57258593          	addi	a1,a1,1394 # 80008270 <digits+0x230>
    80001d06:	00010517          	auipc	a0,0x10
    80001d0a:	6c250513          	addi	a0,a0,1730 # 800123c8 <pid_lock>
    80001d0e:	fffff097          	auipc	ra,0xfffff
    80001d12:	20a080e7          	jalr	522(ra) # 80000f18 <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001d16:	00011917          	auipc	s2,0x11
    80001d1a:	ad290913          	addi	s2,s2,-1326 # 800127e8 <proc>
      initlock(&p->lock, "proc");
    80001d1e:	00006b97          	auipc	s7,0x6
    80001d22:	55ab8b93          	addi	s7,s7,1370 # 80008278 <digits+0x238>
      uint64 va = KSTACK((int) (p - proc));
    80001d26:	8b4a                	mv	s6,s2
    80001d28:	00006a97          	auipc	s5,0x6
    80001d2c:	2d8a8a93          	addi	s5,s5,728 # 80008000 <etext>
    80001d30:	040009b7          	lui	s3,0x4000
    80001d34:	19fd                	addi	s3,s3,-1
    80001d36:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80001d38:	00016a17          	auipc	s4,0x16
    80001d3c:	6b0a0a13          	addi	s4,s4,1712 # 800183e8 <tickslock>
      initlock(&p->lock, "proc");
    80001d40:	85de                	mv	a1,s7
    80001d42:	854a                	mv	a0,s2
    80001d44:	fffff097          	auipc	ra,0xfffff
    80001d48:	1d4080e7          	jalr	468(ra) # 80000f18 <initlock>
      char *pa = kalloc();
    80001d4c:	fffff097          	auipc	ra,0xfffff
    80001d50:	f12080e7          	jalr	-238(ra) # 80000c5e <kalloc>
    80001d54:	85aa                	mv	a1,a0
      if(pa == 0)
    80001d56:	c929                	beqz	a0,80001da8 <procinit+0xc0>
      uint64 va = KSTACK((int) (p - proc));
    80001d58:	416904b3          	sub	s1,s2,s6
    80001d5c:	8491                	srai	s1,s1,0x4
    80001d5e:	000ab783          	ld	a5,0(s5)
    80001d62:	02f484b3          	mul	s1,s1,a5
    80001d66:	2485                	addiw	s1,s1,1
    80001d68:	00d4949b          	slliw	s1,s1,0xd
    80001d6c:	409984b3          	sub	s1,s3,s1
      kvmmap(va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001d70:	4699                	li	a3,6
    80001d72:	6605                	lui	a2,0x1
    80001d74:	8526                	mv	a0,s1
    80001d76:	00000097          	auipc	ra,0x0
    80001d7a:	870080e7          	jalr	-1936(ra) # 800015e6 <kvmmap>
      p->kstack = va;
    80001d7e:	04993423          	sd	s1,72(s2)
  for(p = proc; p < &proc[NPROC]; p++) {
    80001d82:	17090913          	addi	s2,s2,368
    80001d86:	fb491de3          	bne	s2,s4,80001d40 <procinit+0x58>
  kvminithart();
    80001d8a:	fffff097          	auipc	ra,0xfffff
    80001d8e:	768080e7          	jalr	1896(ra) # 800014f2 <kvminithart>
}
    80001d92:	60a6                	ld	ra,72(sp)
    80001d94:	6406                	ld	s0,64(sp)
    80001d96:	74e2                	ld	s1,56(sp)
    80001d98:	7942                	ld	s2,48(sp)
    80001d9a:	79a2                	ld	s3,40(sp)
    80001d9c:	7a02                	ld	s4,32(sp)
    80001d9e:	6ae2                	ld	s5,24(sp)
    80001da0:	6b42                	ld	s6,16(sp)
    80001da2:	6ba2                	ld	s7,8(sp)
    80001da4:	6161                	addi	sp,sp,80
    80001da6:	8082                	ret
        panic("kalloc");
    80001da8:	00006517          	auipc	a0,0x6
    80001dac:	4d850513          	addi	a0,a0,1240 # 80008280 <digits+0x240>
    80001db0:	ffffe097          	auipc	ra,0xffffe
    80001db4:	7a0080e7          	jalr	1952(ra) # 80000550 <panic>

0000000080001db8 <cpuid>:
{
    80001db8:	1141                	addi	sp,sp,-16
    80001dba:	e422                	sd	s0,8(sp)
    80001dbc:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80001dbe:	8512                	mv	a0,tp
}
    80001dc0:	2501                	sext.w	a0,a0
    80001dc2:	6422                	ld	s0,8(sp)
    80001dc4:	0141                	addi	sp,sp,16
    80001dc6:	8082                	ret

0000000080001dc8 <mycpu>:
mycpu(void) {
    80001dc8:	1141                	addi	sp,sp,-16
    80001dca:	e422                	sd	s0,8(sp)
    80001dcc:	0800                	addi	s0,sp,16
    80001dce:	8792                	mv	a5,tp
  struct cpu *c = &cpus[id];
    80001dd0:	2781                	sext.w	a5,a5
    80001dd2:	079e                	slli	a5,a5,0x7
}
    80001dd4:	00010517          	auipc	a0,0x10
    80001dd8:	61450513          	addi	a0,a0,1556 # 800123e8 <cpus>
    80001ddc:	953e                	add	a0,a0,a5
    80001dde:	6422                	ld	s0,8(sp)
    80001de0:	0141                	addi	sp,sp,16
    80001de2:	8082                	ret

0000000080001de4 <myproc>:
myproc(void) {
    80001de4:	1101                	addi	sp,sp,-32
    80001de6:	ec06                	sd	ra,24(sp)
    80001de8:	e822                	sd	s0,16(sp)
    80001dea:	e426                	sd	s1,8(sp)
    80001dec:	1000                	addi	s0,sp,32
  push_off();
    80001dee:	fffff097          	auipc	ra,0xfffff
    80001df2:	f62080e7          	jalr	-158(ra) # 80000d50 <push_off>
    80001df6:	8792                	mv	a5,tp
  struct proc *p = c->proc;
    80001df8:	2781                	sext.w	a5,a5
    80001dfa:	079e                	slli	a5,a5,0x7
    80001dfc:	00010717          	auipc	a4,0x10
    80001e00:	5cc70713          	addi	a4,a4,1484 # 800123c8 <pid_lock>
    80001e04:	97ba                	add	a5,a5,a4
    80001e06:	7384                	ld	s1,32(a5)
  pop_off();
    80001e08:	fffff097          	auipc	ra,0xfffff
    80001e0c:	004080e7          	jalr	4(ra) # 80000e0c <pop_off>
}
    80001e10:	8526                	mv	a0,s1
    80001e12:	60e2                	ld	ra,24(sp)
    80001e14:	6442                	ld	s0,16(sp)
    80001e16:	64a2                	ld	s1,8(sp)
    80001e18:	6105                	addi	sp,sp,32
    80001e1a:	8082                	ret

0000000080001e1c <forkret>:
{
    80001e1c:	1141                	addi	sp,sp,-16
    80001e1e:	e406                	sd	ra,8(sp)
    80001e20:	e022                	sd	s0,0(sp)
    80001e22:	0800                	addi	s0,sp,16
  release(&myproc()->lock);
    80001e24:	00000097          	auipc	ra,0x0
    80001e28:	fc0080e7          	jalr	-64(ra) # 80001de4 <myproc>
    80001e2c:	fffff097          	auipc	ra,0xfffff
    80001e30:	040080e7          	jalr	64(ra) # 80000e6c <release>
  if (first) {
    80001e34:	00007797          	auipc	a5,0x7
    80001e38:	aac7a783          	lw	a5,-1364(a5) # 800088e0 <first.1672>
    80001e3c:	eb89                	bnez	a5,80001e4e <forkret+0x32>
  usertrapret();
    80001e3e:	00001097          	auipc	ra,0x1
    80001e42:	c1c080e7          	jalr	-996(ra) # 80002a5a <usertrapret>
}
    80001e46:	60a2                	ld	ra,8(sp)
    80001e48:	6402                	ld	s0,0(sp)
    80001e4a:	0141                	addi	sp,sp,16
    80001e4c:	8082                	ret
    first = 0;
    80001e4e:	00007797          	auipc	a5,0x7
    80001e52:	a807a923          	sw	zero,-1390(a5) # 800088e0 <first.1672>
    fsinit(ROOTDEV);
    80001e56:	4505                	li	a0,1
    80001e58:	00002097          	auipc	ra,0x2
    80001e5c:	b6e080e7          	jalr	-1170(ra) # 800039c6 <fsinit>
    80001e60:	bff9                	j	80001e3e <forkret+0x22>

0000000080001e62 <allocpid>:
allocpid() {
    80001e62:	1101                	addi	sp,sp,-32
    80001e64:	ec06                	sd	ra,24(sp)
    80001e66:	e822                	sd	s0,16(sp)
    80001e68:	e426                	sd	s1,8(sp)
    80001e6a:	e04a                	sd	s2,0(sp)
    80001e6c:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001e6e:	00010917          	auipc	s2,0x10
    80001e72:	55a90913          	addi	s2,s2,1370 # 800123c8 <pid_lock>
    80001e76:	854a                	mv	a0,s2
    80001e78:	fffff097          	auipc	ra,0xfffff
    80001e7c:	f24080e7          	jalr	-220(ra) # 80000d9c <acquire>
  pid = nextpid;
    80001e80:	00007797          	auipc	a5,0x7
    80001e84:	a6478793          	addi	a5,a5,-1436 # 800088e4 <nextpid>
    80001e88:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001e8a:	0014871b          	addiw	a4,s1,1
    80001e8e:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001e90:	854a                	mv	a0,s2
    80001e92:	fffff097          	auipc	ra,0xfffff
    80001e96:	fda080e7          	jalr	-38(ra) # 80000e6c <release>
}
    80001e9a:	8526                	mv	a0,s1
    80001e9c:	60e2                	ld	ra,24(sp)
    80001e9e:	6442                	ld	s0,16(sp)
    80001ea0:	64a2                	ld	s1,8(sp)
    80001ea2:	6902                	ld	s2,0(sp)
    80001ea4:	6105                	addi	sp,sp,32
    80001ea6:	8082                	ret

0000000080001ea8 <proc_pagetable>:
{
    80001ea8:	1101                	addi	sp,sp,-32
    80001eaa:	ec06                	sd	ra,24(sp)
    80001eac:	e822                	sd	s0,16(sp)
    80001eae:	e426                	sd	s1,8(sp)
    80001eb0:	e04a                	sd	s2,0(sp)
    80001eb2:	1000                	addi	s0,sp,32
    80001eb4:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001eb6:	00000097          	auipc	ra,0x0
    80001eba:	8ea080e7          	jalr	-1814(ra) # 800017a0 <uvmcreate>
    80001ebe:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001ec0:	c121                	beqz	a0,80001f00 <proc_pagetable+0x58>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001ec2:	4729                	li	a4,10
    80001ec4:	00005697          	auipc	a3,0x5
    80001ec8:	13c68693          	addi	a3,a3,316 # 80007000 <_trampoline>
    80001ecc:	6605                	lui	a2,0x1
    80001ece:	040005b7          	lui	a1,0x4000
    80001ed2:	15fd                	addi	a1,a1,-1
    80001ed4:	05b2                	slli	a1,a1,0xc
    80001ed6:	fffff097          	auipc	ra,0xfffff
    80001eda:	682080e7          	jalr	1666(ra) # 80001558 <mappages>
    80001ede:	02054863          	bltz	a0,80001f0e <proc_pagetable+0x66>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001ee2:	4719                	li	a4,6
    80001ee4:	06093683          	ld	a3,96(s2)
    80001ee8:	6605                	lui	a2,0x1
    80001eea:	020005b7          	lui	a1,0x2000
    80001eee:	15fd                	addi	a1,a1,-1
    80001ef0:	05b6                	slli	a1,a1,0xd
    80001ef2:	8526                	mv	a0,s1
    80001ef4:	fffff097          	auipc	ra,0xfffff
    80001ef8:	664080e7          	jalr	1636(ra) # 80001558 <mappages>
    80001efc:	02054163          	bltz	a0,80001f1e <proc_pagetable+0x76>
}
    80001f00:	8526                	mv	a0,s1
    80001f02:	60e2                	ld	ra,24(sp)
    80001f04:	6442                	ld	s0,16(sp)
    80001f06:	64a2                	ld	s1,8(sp)
    80001f08:	6902                	ld	s2,0(sp)
    80001f0a:	6105                	addi	sp,sp,32
    80001f0c:	8082                	ret
    uvmfree(pagetable, 0);
    80001f0e:	4581                	li	a1,0
    80001f10:	8526                	mv	a0,s1
    80001f12:	00000097          	auipc	ra,0x0
    80001f16:	a8a080e7          	jalr	-1398(ra) # 8000199c <uvmfree>
    return 0;
    80001f1a:	4481                	li	s1,0
    80001f1c:	b7d5                	j	80001f00 <proc_pagetable+0x58>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001f1e:	4681                	li	a3,0
    80001f20:	4605                	li	a2,1
    80001f22:	040005b7          	lui	a1,0x4000
    80001f26:	15fd                	addi	a1,a1,-1
    80001f28:	05b2                	slli	a1,a1,0xc
    80001f2a:	8526                	mv	a0,s1
    80001f2c:	fffff097          	auipc	ra,0xfffff
    80001f30:	7b0080e7          	jalr	1968(ra) # 800016dc <uvmunmap>
    uvmfree(pagetable, 0);
    80001f34:	4581                	li	a1,0
    80001f36:	8526                	mv	a0,s1
    80001f38:	00000097          	auipc	ra,0x0
    80001f3c:	a64080e7          	jalr	-1436(ra) # 8000199c <uvmfree>
    return 0;
    80001f40:	4481                	li	s1,0
    80001f42:	bf7d                	j	80001f00 <proc_pagetable+0x58>

0000000080001f44 <proc_freepagetable>:
{
    80001f44:	1101                	addi	sp,sp,-32
    80001f46:	ec06                	sd	ra,24(sp)
    80001f48:	e822                	sd	s0,16(sp)
    80001f4a:	e426                	sd	s1,8(sp)
    80001f4c:	e04a                	sd	s2,0(sp)
    80001f4e:	1000                	addi	s0,sp,32
    80001f50:	84aa                	mv	s1,a0
    80001f52:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001f54:	4681                	li	a3,0
    80001f56:	4605                	li	a2,1
    80001f58:	040005b7          	lui	a1,0x4000
    80001f5c:	15fd                	addi	a1,a1,-1
    80001f5e:	05b2                	slli	a1,a1,0xc
    80001f60:	fffff097          	auipc	ra,0xfffff
    80001f64:	77c080e7          	jalr	1916(ra) # 800016dc <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001f68:	4681                	li	a3,0
    80001f6a:	4605                	li	a2,1
    80001f6c:	020005b7          	lui	a1,0x2000
    80001f70:	15fd                	addi	a1,a1,-1
    80001f72:	05b6                	slli	a1,a1,0xd
    80001f74:	8526                	mv	a0,s1
    80001f76:	fffff097          	auipc	ra,0xfffff
    80001f7a:	766080e7          	jalr	1894(ra) # 800016dc <uvmunmap>
  uvmfree(pagetable, sz);
    80001f7e:	85ca                	mv	a1,s2
    80001f80:	8526                	mv	a0,s1
    80001f82:	00000097          	auipc	ra,0x0
    80001f86:	a1a080e7          	jalr	-1510(ra) # 8000199c <uvmfree>
}
    80001f8a:	60e2                	ld	ra,24(sp)
    80001f8c:	6442                	ld	s0,16(sp)
    80001f8e:	64a2                	ld	s1,8(sp)
    80001f90:	6902                	ld	s2,0(sp)
    80001f92:	6105                	addi	sp,sp,32
    80001f94:	8082                	ret

0000000080001f96 <freeproc>:
{
    80001f96:	1101                	addi	sp,sp,-32
    80001f98:	ec06                	sd	ra,24(sp)
    80001f9a:	e822                	sd	s0,16(sp)
    80001f9c:	e426                	sd	s1,8(sp)
    80001f9e:	1000                	addi	s0,sp,32
    80001fa0:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001fa2:	7128                	ld	a0,96(a0)
    80001fa4:	c509                	beqz	a0,80001fae <freeproc+0x18>
    kfree((void*)p->trapframe);
    80001fa6:	fffff097          	auipc	ra,0xfffff
    80001faa:	a86080e7          	jalr	-1402(ra) # 80000a2c <kfree>
  p->trapframe = 0;
    80001fae:	0604b023          	sd	zero,96(s1)
  if(p->pagetable)
    80001fb2:	6ca8                	ld	a0,88(s1)
    80001fb4:	c511                	beqz	a0,80001fc0 <freeproc+0x2a>
    proc_freepagetable(p->pagetable, p->sz);
    80001fb6:	68ac                	ld	a1,80(s1)
    80001fb8:	00000097          	auipc	ra,0x0
    80001fbc:	f8c080e7          	jalr	-116(ra) # 80001f44 <proc_freepagetable>
  p->pagetable = 0;
    80001fc0:	0404bc23          	sd	zero,88(s1)
  p->sz = 0;
    80001fc4:	0404b823          	sd	zero,80(s1)
  p->pid = 0;
    80001fc8:	0404a023          	sw	zero,64(s1)
  p->parent = 0;
    80001fcc:	0204b423          	sd	zero,40(s1)
  p->name[0] = 0;
    80001fd0:	16048023          	sb	zero,352(s1)
  p->chan = 0;
    80001fd4:	0204b823          	sd	zero,48(s1)
  p->killed = 0;
    80001fd8:	0204ac23          	sw	zero,56(s1)
  p->xstate = 0;
    80001fdc:	0204ae23          	sw	zero,60(s1)
  p->state = UNUSED;
    80001fe0:	0204a023          	sw	zero,32(s1)
}
    80001fe4:	60e2                	ld	ra,24(sp)
    80001fe6:	6442                	ld	s0,16(sp)
    80001fe8:	64a2                	ld	s1,8(sp)
    80001fea:	6105                	addi	sp,sp,32
    80001fec:	8082                	ret

0000000080001fee <allocproc>:
{
    80001fee:	1101                	addi	sp,sp,-32
    80001ff0:	ec06                	sd	ra,24(sp)
    80001ff2:	e822                	sd	s0,16(sp)
    80001ff4:	e426                	sd	s1,8(sp)
    80001ff6:	e04a                	sd	s2,0(sp)
    80001ff8:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001ffa:	00010497          	auipc	s1,0x10
    80001ffe:	7ee48493          	addi	s1,s1,2030 # 800127e8 <proc>
    80002002:	00016917          	auipc	s2,0x16
    80002006:	3e690913          	addi	s2,s2,998 # 800183e8 <tickslock>
    acquire(&p->lock);
    8000200a:	8526                	mv	a0,s1
    8000200c:	fffff097          	auipc	ra,0xfffff
    80002010:	d90080e7          	jalr	-624(ra) # 80000d9c <acquire>
    if(p->state == UNUSED) {
    80002014:	509c                	lw	a5,32(s1)
    80002016:	cf81                	beqz	a5,8000202e <allocproc+0x40>
      release(&p->lock);
    80002018:	8526                	mv	a0,s1
    8000201a:	fffff097          	auipc	ra,0xfffff
    8000201e:	e52080e7          	jalr	-430(ra) # 80000e6c <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80002022:	17048493          	addi	s1,s1,368
    80002026:	ff2492e3          	bne	s1,s2,8000200a <allocproc+0x1c>
  return 0;
    8000202a:	4481                	li	s1,0
    8000202c:	a0b9                	j	8000207a <allocproc+0x8c>
  p->pid = allocpid();
    8000202e:	00000097          	auipc	ra,0x0
    80002032:	e34080e7          	jalr	-460(ra) # 80001e62 <allocpid>
    80002036:	c0a8                	sw	a0,64(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80002038:	fffff097          	auipc	ra,0xfffff
    8000203c:	c26080e7          	jalr	-986(ra) # 80000c5e <kalloc>
    80002040:	892a                	mv	s2,a0
    80002042:	f0a8                	sd	a0,96(s1)
    80002044:	c131                	beqz	a0,80002088 <allocproc+0x9a>
  p->pagetable = proc_pagetable(p);
    80002046:	8526                	mv	a0,s1
    80002048:	00000097          	auipc	ra,0x0
    8000204c:	e60080e7          	jalr	-416(ra) # 80001ea8 <proc_pagetable>
    80002050:	892a                	mv	s2,a0
    80002052:	eca8                	sd	a0,88(s1)
  if(p->pagetable == 0){
    80002054:	c129                	beqz	a0,80002096 <allocproc+0xa8>
  memset(&p->context, 0, sizeof(p->context));
    80002056:	07000613          	li	a2,112
    8000205a:	4581                	li	a1,0
    8000205c:	06848513          	addi	a0,s1,104
    80002060:	fffff097          	auipc	ra,0xfffff
    80002064:	11c080e7          	jalr	284(ra) # 8000117c <memset>
  p->context.ra = (uint64)forkret;
    80002068:	00000797          	auipc	a5,0x0
    8000206c:	db478793          	addi	a5,a5,-588 # 80001e1c <forkret>
    80002070:	f4bc                	sd	a5,104(s1)
  p->context.sp = p->kstack + PGSIZE;
    80002072:	64bc                	ld	a5,72(s1)
    80002074:	6705                	lui	a4,0x1
    80002076:	97ba                	add	a5,a5,a4
    80002078:	f8bc                	sd	a5,112(s1)
}
    8000207a:	8526                	mv	a0,s1
    8000207c:	60e2                	ld	ra,24(sp)
    8000207e:	6442                	ld	s0,16(sp)
    80002080:	64a2                	ld	s1,8(sp)
    80002082:	6902                	ld	s2,0(sp)
    80002084:	6105                	addi	sp,sp,32
    80002086:	8082                	ret
    release(&p->lock);
    80002088:	8526                	mv	a0,s1
    8000208a:	fffff097          	auipc	ra,0xfffff
    8000208e:	de2080e7          	jalr	-542(ra) # 80000e6c <release>
    return 0;
    80002092:	84ca                	mv	s1,s2
    80002094:	b7dd                	j	8000207a <allocproc+0x8c>
    freeproc(p);
    80002096:	8526                	mv	a0,s1
    80002098:	00000097          	auipc	ra,0x0
    8000209c:	efe080e7          	jalr	-258(ra) # 80001f96 <freeproc>
    release(&p->lock);
    800020a0:	8526                	mv	a0,s1
    800020a2:	fffff097          	auipc	ra,0xfffff
    800020a6:	dca080e7          	jalr	-566(ra) # 80000e6c <release>
    return 0;
    800020aa:	84ca                	mv	s1,s2
    800020ac:	b7f9                	j	8000207a <allocproc+0x8c>

00000000800020ae <userinit>:
{
    800020ae:	1101                	addi	sp,sp,-32
    800020b0:	ec06                	sd	ra,24(sp)
    800020b2:	e822                	sd	s0,16(sp)
    800020b4:	e426                	sd	s1,8(sp)
    800020b6:	1000                	addi	s0,sp,32
  p = allocproc();
    800020b8:	00000097          	auipc	ra,0x0
    800020bc:	f36080e7          	jalr	-202(ra) # 80001fee <allocproc>
    800020c0:	84aa                	mv	s1,a0
  initproc = p;
    800020c2:	00007797          	auipc	a5,0x7
    800020c6:	f4a7bb23          	sd	a0,-170(a5) # 80009018 <initproc>
  uvminit(p->pagetable, initcode, sizeof(initcode));
    800020ca:	03400613          	li	a2,52
    800020ce:	00007597          	auipc	a1,0x7
    800020d2:	82258593          	addi	a1,a1,-2014 # 800088f0 <initcode>
    800020d6:	6d28                	ld	a0,88(a0)
    800020d8:	fffff097          	auipc	ra,0xfffff
    800020dc:	6f6080e7          	jalr	1782(ra) # 800017ce <uvminit>
  p->sz = PGSIZE;
    800020e0:	6785                	lui	a5,0x1
    800020e2:	e8bc                	sd	a5,80(s1)
  p->trapframe->epc = 0;      // user program counter
    800020e4:	70b8                	ld	a4,96(s1)
    800020e6:	00073c23          	sd	zero,24(a4) # 1018 <_entry-0x7fffefe8>
  p->trapframe->sp = PGSIZE;  // user stack pointer
    800020ea:	70b8                	ld	a4,96(s1)
    800020ec:	fb1c                	sd	a5,48(a4)
  safestrcpy(p->name, "initcode", sizeof(p->name));
    800020ee:	4641                	li	a2,16
    800020f0:	00006597          	auipc	a1,0x6
    800020f4:	19858593          	addi	a1,a1,408 # 80008288 <digits+0x248>
    800020f8:	16048513          	addi	a0,s1,352
    800020fc:	fffff097          	auipc	ra,0xfffff
    80002100:	1d6080e7          	jalr	470(ra) # 800012d2 <safestrcpy>
  p->cwd = namei("/");
    80002104:	00006517          	auipc	a0,0x6
    80002108:	19450513          	addi	a0,a0,404 # 80008298 <digits+0x258>
    8000210c:	00002097          	auipc	ra,0x2
    80002110:	2e6080e7          	jalr	742(ra) # 800043f2 <namei>
    80002114:	14a4bc23          	sd	a0,344(s1)
  p->state = RUNNABLE;
    80002118:	4789                	li	a5,2
    8000211a:	d09c                	sw	a5,32(s1)
  release(&p->lock);
    8000211c:	8526                	mv	a0,s1
    8000211e:	fffff097          	auipc	ra,0xfffff
    80002122:	d4e080e7          	jalr	-690(ra) # 80000e6c <release>
}
    80002126:	60e2                	ld	ra,24(sp)
    80002128:	6442                	ld	s0,16(sp)
    8000212a:	64a2                	ld	s1,8(sp)
    8000212c:	6105                	addi	sp,sp,32
    8000212e:	8082                	ret

0000000080002130 <growproc>:
{
    80002130:	1101                	addi	sp,sp,-32
    80002132:	ec06                	sd	ra,24(sp)
    80002134:	e822                	sd	s0,16(sp)
    80002136:	e426                	sd	s1,8(sp)
    80002138:	e04a                	sd	s2,0(sp)
    8000213a:	1000                	addi	s0,sp,32
    8000213c:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    8000213e:	00000097          	auipc	ra,0x0
    80002142:	ca6080e7          	jalr	-858(ra) # 80001de4 <myproc>
    80002146:	892a                	mv	s2,a0
  sz = p->sz;
    80002148:	692c                	ld	a1,80(a0)
    8000214a:	0005861b          	sext.w	a2,a1
  if(n > 0){
    8000214e:	00904f63          	bgtz	s1,8000216c <growproc+0x3c>
  } else if(n < 0){
    80002152:	0204cc63          	bltz	s1,8000218a <growproc+0x5a>
  p->sz = sz;
    80002156:	1602                	slli	a2,a2,0x20
    80002158:	9201                	srli	a2,a2,0x20
    8000215a:	04c93823          	sd	a2,80(s2)
  return 0;
    8000215e:	4501                	li	a0,0
}
    80002160:	60e2                	ld	ra,24(sp)
    80002162:	6442                	ld	s0,16(sp)
    80002164:	64a2                	ld	s1,8(sp)
    80002166:	6902                	ld	s2,0(sp)
    80002168:	6105                	addi	sp,sp,32
    8000216a:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n)) == 0) {
    8000216c:	9e25                	addw	a2,a2,s1
    8000216e:	1602                	slli	a2,a2,0x20
    80002170:	9201                	srli	a2,a2,0x20
    80002172:	1582                	slli	a1,a1,0x20
    80002174:	9181                	srli	a1,a1,0x20
    80002176:	6d28                	ld	a0,88(a0)
    80002178:	fffff097          	auipc	ra,0xfffff
    8000217c:	710080e7          	jalr	1808(ra) # 80001888 <uvmalloc>
    80002180:	0005061b          	sext.w	a2,a0
    80002184:	fa69                	bnez	a2,80002156 <growproc+0x26>
      return -1;
    80002186:	557d                	li	a0,-1
    80002188:	bfe1                	j	80002160 <growproc+0x30>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    8000218a:	9e25                	addw	a2,a2,s1
    8000218c:	1602                	slli	a2,a2,0x20
    8000218e:	9201                	srli	a2,a2,0x20
    80002190:	1582                	slli	a1,a1,0x20
    80002192:	9181                	srli	a1,a1,0x20
    80002194:	6d28                	ld	a0,88(a0)
    80002196:	fffff097          	auipc	ra,0xfffff
    8000219a:	6aa080e7          	jalr	1706(ra) # 80001840 <uvmdealloc>
    8000219e:	0005061b          	sext.w	a2,a0
    800021a2:	bf55                	j	80002156 <growproc+0x26>

00000000800021a4 <fork>:
{
    800021a4:	7179                	addi	sp,sp,-48
    800021a6:	f406                	sd	ra,40(sp)
    800021a8:	f022                	sd	s0,32(sp)
    800021aa:	ec26                	sd	s1,24(sp)
    800021ac:	e84a                	sd	s2,16(sp)
    800021ae:	e44e                	sd	s3,8(sp)
    800021b0:	e052                	sd	s4,0(sp)
    800021b2:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    800021b4:	00000097          	auipc	ra,0x0
    800021b8:	c30080e7          	jalr	-976(ra) # 80001de4 <myproc>
    800021bc:	892a                	mv	s2,a0
  if((np = allocproc()) == 0){
    800021be:	00000097          	auipc	ra,0x0
    800021c2:	e30080e7          	jalr	-464(ra) # 80001fee <allocproc>
    800021c6:	c175                	beqz	a0,800022aa <fork+0x106>
    800021c8:	89aa                	mv	s3,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    800021ca:	05093603          	ld	a2,80(s2)
    800021ce:	6d2c                	ld	a1,88(a0)
    800021d0:	05893503          	ld	a0,88(s2)
    800021d4:	00000097          	auipc	ra,0x0
    800021d8:	800080e7          	jalr	-2048(ra) # 800019d4 <uvmcopy>
    800021dc:	04054863          	bltz	a0,8000222c <fork+0x88>
  np->sz = p->sz;
    800021e0:	05093783          	ld	a5,80(s2)
    800021e4:	04f9b823          	sd	a5,80(s3) # 4000050 <_entry-0x7bffffb0>
  np->parent = p;
    800021e8:	0329b423          	sd	s2,40(s3)
  *(np->trapframe) = *(p->trapframe);
    800021ec:	06093683          	ld	a3,96(s2)
    800021f0:	87b6                	mv	a5,a3
    800021f2:	0609b703          	ld	a4,96(s3)
    800021f6:	12068693          	addi	a3,a3,288
    800021fa:	0007b803          	ld	a6,0(a5) # 1000 <_entry-0x7ffff000>
    800021fe:	6788                	ld	a0,8(a5)
    80002200:	6b8c                	ld	a1,16(a5)
    80002202:	6f90                	ld	a2,24(a5)
    80002204:	01073023          	sd	a6,0(a4)
    80002208:	e708                	sd	a0,8(a4)
    8000220a:	eb0c                	sd	a1,16(a4)
    8000220c:	ef10                	sd	a2,24(a4)
    8000220e:	02078793          	addi	a5,a5,32
    80002212:	02070713          	addi	a4,a4,32
    80002216:	fed792e3          	bne	a5,a3,800021fa <fork+0x56>
  np->trapframe->a0 = 0;
    8000221a:	0609b783          	ld	a5,96(s3)
    8000221e:	0607b823          	sd	zero,112(a5)
    80002222:	0d800493          	li	s1,216
  for(i = 0; i < NOFILE; i++)
    80002226:	15800a13          	li	s4,344
    8000222a:	a03d                	j	80002258 <fork+0xb4>
    freeproc(np);
    8000222c:	854e                	mv	a0,s3
    8000222e:	00000097          	auipc	ra,0x0
    80002232:	d68080e7          	jalr	-664(ra) # 80001f96 <freeproc>
    release(&np->lock);
    80002236:	854e                	mv	a0,s3
    80002238:	fffff097          	auipc	ra,0xfffff
    8000223c:	c34080e7          	jalr	-972(ra) # 80000e6c <release>
    return -1;
    80002240:	54fd                	li	s1,-1
    80002242:	a899                	j	80002298 <fork+0xf4>
      np->ofile[i] = filedup(p->ofile[i]);
    80002244:	00003097          	auipc	ra,0x3
    80002248:	84c080e7          	jalr	-1972(ra) # 80004a90 <filedup>
    8000224c:	009987b3          	add	a5,s3,s1
    80002250:	e388                	sd	a0,0(a5)
  for(i = 0; i < NOFILE; i++)
    80002252:	04a1                	addi	s1,s1,8
    80002254:	01448763          	beq	s1,s4,80002262 <fork+0xbe>
    if(p->ofile[i])
    80002258:	009907b3          	add	a5,s2,s1
    8000225c:	6388                	ld	a0,0(a5)
    8000225e:	f17d                	bnez	a0,80002244 <fork+0xa0>
    80002260:	bfcd                	j	80002252 <fork+0xae>
  np->cwd = idup(p->cwd);
    80002262:	15893503          	ld	a0,344(s2)
    80002266:	00002097          	auipc	ra,0x2
    8000226a:	99a080e7          	jalr	-1638(ra) # 80003c00 <idup>
    8000226e:	14a9bc23          	sd	a0,344(s3)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80002272:	4641                	li	a2,16
    80002274:	16090593          	addi	a1,s2,352
    80002278:	16098513          	addi	a0,s3,352
    8000227c:	fffff097          	auipc	ra,0xfffff
    80002280:	056080e7          	jalr	86(ra) # 800012d2 <safestrcpy>
  pid = np->pid;
    80002284:	0409a483          	lw	s1,64(s3)
  np->state = RUNNABLE;
    80002288:	4789                	li	a5,2
    8000228a:	02f9a023          	sw	a5,32(s3)
  release(&np->lock);
    8000228e:	854e                	mv	a0,s3
    80002290:	fffff097          	auipc	ra,0xfffff
    80002294:	bdc080e7          	jalr	-1060(ra) # 80000e6c <release>
}
    80002298:	8526                	mv	a0,s1
    8000229a:	70a2                	ld	ra,40(sp)
    8000229c:	7402                	ld	s0,32(sp)
    8000229e:	64e2                	ld	s1,24(sp)
    800022a0:	6942                	ld	s2,16(sp)
    800022a2:	69a2                	ld	s3,8(sp)
    800022a4:	6a02                	ld	s4,0(sp)
    800022a6:	6145                	addi	sp,sp,48
    800022a8:	8082                	ret
    return -1;
    800022aa:	54fd                	li	s1,-1
    800022ac:	b7f5                	j	80002298 <fork+0xf4>

00000000800022ae <reparent>:
{
    800022ae:	7179                	addi	sp,sp,-48
    800022b0:	f406                	sd	ra,40(sp)
    800022b2:	f022                	sd	s0,32(sp)
    800022b4:	ec26                	sd	s1,24(sp)
    800022b6:	e84a                	sd	s2,16(sp)
    800022b8:	e44e                	sd	s3,8(sp)
    800022ba:	e052                	sd	s4,0(sp)
    800022bc:	1800                	addi	s0,sp,48
    800022be:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800022c0:	00010497          	auipc	s1,0x10
    800022c4:	52848493          	addi	s1,s1,1320 # 800127e8 <proc>
      pp->parent = initproc;
    800022c8:	00007a17          	auipc	s4,0x7
    800022cc:	d50a0a13          	addi	s4,s4,-688 # 80009018 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800022d0:	00016997          	auipc	s3,0x16
    800022d4:	11898993          	addi	s3,s3,280 # 800183e8 <tickslock>
    800022d8:	a029                	j	800022e2 <reparent+0x34>
    800022da:	17048493          	addi	s1,s1,368
    800022de:	03348363          	beq	s1,s3,80002304 <reparent+0x56>
    if(pp->parent == p){
    800022e2:	749c                	ld	a5,40(s1)
    800022e4:	ff279be3          	bne	a5,s2,800022da <reparent+0x2c>
      acquire(&pp->lock);
    800022e8:	8526                	mv	a0,s1
    800022ea:	fffff097          	auipc	ra,0xfffff
    800022ee:	ab2080e7          	jalr	-1358(ra) # 80000d9c <acquire>
      pp->parent = initproc;
    800022f2:	000a3783          	ld	a5,0(s4)
    800022f6:	f49c                	sd	a5,40(s1)
      release(&pp->lock);
    800022f8:	8526                	mv	a0,s1
    800022fa:	fffff097          	auipc	ra,0xfffff
    800022fe:	b72080e7          	jalr	-1166(ra) # 80000e6c <release>
    80002302:	bfe1                	j	800022da <reparent+0x2c>
}
    80002304:	70a2                	ld	ra,40(sp)
    80002306:	7402                	ld	s0,32(sp)
    80002308:	64e2                	ld	s1,24(sp)
    8000230a:	6942                	ld	s2,16(sp)
    8000230c:	69a2                	ld	s3,8(sp)
    8000230e:	6a02                	ld	s4,0(sp)
    80002310:	6145                	addi	sp,sp,48
    80002312:	8082                	ret

0000000080002314 <scheduler>:
{
    80002314:	711d                	addi	sp,sp,-96
    80002316:	ec86                	sd	ra,88(sp)
    80002318:	e8a2                	sd	s0,80(sp)
    8000231a:	e4a6                	sd	s1,72(sp)
    8000231c:	e0ca                	sd	s2,64(sp)
    8000231e:	fc4e                	sd	s3,56(sp)
    80002320:	f852                	sd	s4,48(sp)
    80002322:	f456                	sd	s5,40(sp)
    80002324:	f05a                	sd	s6,32(sp)
    80002326:	ec5e                	sd	s7,24(sp)
    80002328:	e862                	sd	s8,16(sp)
    8000232a:	e466                	sd	s9,8(sp)
    8000232c:	1080                	addi	s0,sp,96
    8000232e:	8792                	mv	a5,tp
  int id = r_tp();
    80002330:	2781                	sext.w	a5,a5
  c->proc = 0;
    80002332:	00779c13          	slli	s8,a5,0x7
    80002336:	00010717          	auipc	a4,0x10
    8000233a:	09270713          	addi	a4,a4,146 # 800123c8 <pid_lock>
    8000233e:	9762                	add	a4,a4,s8
    80002340:	02073023          	sd	zero,32(a4)
        swtch(&c->context, &p->context);
    80002344:	00010717          	auipc	a4,0x10
    80002348:	0ac70713          	addi	a4,a4,172 # 800123f0 <cpus+0x8>
    8000234c:	9c3a                	add	s8,s8,a4
      if(p->state == RUNNABLE) {
    8000234e:	4a89                	li	s5,2
        c->proc = p;
    80002350:	079e                	slli	a5,a5,0x7
    80002352:	00010b17          	auipc	s6,0x10
    80002356:	076b0b13          	addi	s6,s6,118 # 800123c8 <pid_lock>
    8000235a:	9b3e                	add	s6,s6,a5
    for(p = proc; p < &proc[NPROC]; p++) {
    8000235c:	00016a17          	auipc	s4,0x16
    80002360:	08ca0a13          	addi	s4,s4,140 # 800183e8 <tickslock>
    int nproc = 0;
    80002364:	4c81                	li	s9,0
    80002366:	a8a1                	j	800023be <scheduler+0xaa>
        p->state = RUNNING;
    80002368:	0374a023          	sw	s7,32(s1)
        c->proc = p;
    8000236c:	029b3023          	sd	s1,32(s6)
        swtch(&c->context, &p->context);
    80002370:	06848593          	addi	a1,s1,104
    80002374:	8562                	mv	a0,s8
    80002376:	00000097          	auipc	ra,0x0
    8000237a:	63a080e7          	jalr	1594(ra) # 800029b0 <swtch>
        c->proc = 0;
    8000237e:	020b3023          	sd	zero,32(s6)
      release(&p->lock);
    80002382:	8526                	mv	a0,s1
    80002384:	fffff097          	auipc	ra,0xfffff
    80002388:	ae8080e7          	jalr	-1304(ra) # 80000e6c <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    8000238c:	17048493          	addi	s1,s1,368
    80002390:	01448d63          	beq	s1,s4,800023aa <scheduler+0x96>
      acquire(&p->lock);
    80002394:	8526                	mv	a0,s1
    80002396:	fffff097          	auipc	ra,0xfffff
    8000239a:	a06080e7          	jalr	-1530(ra) # 80000d9c <acquire>
      if(p->state != UNUSED) {
    8000239e:	509c                	lw	a5,32(s1)
    800023a0:	d3ed                	beqz	a5,80002382 <scheduler+0x6e>
        nproc++;
    800023a2:	2985                	addiw	s3,s3,1
      if(p->state == RUNNABLE) {
    800023a4:	fd579fe3          	bne	a5,s5,80002382 <scheduler+0x6e>
    800023a8:	b7c1                	j	80002368 <scheduler+0x54>
    if(nproc <= 2) {   // only init and sh exist
    800023aa:	013aca63          	blt	s5,s3,800023be <scheduler+0xaa>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800023ae:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    800023b2:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800023b6:	10079073          	csrw	sstatus,a5
      asm volatile("wfi");
    800023ba:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800023be:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    800023c2:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800023c6:	10079073          	csrw	sstatus,a5
    int nproc = 0;
    800023ca:	89e6                	mv	s3,s9
    for(p = proc; p < &proc[NPROC]; p++) {
    800023cc:	00010497          	auipc	s1,0x10
    800023d0:	41c48493          	addi	s1,s1,1052 # 800127e8 <proc>
        p->state = RUNNING;
    800023d4:	4b8d                	li	s7,3
    800023d6:	bf7d                	j	80002394 <scheduler+0x80>

00000000800023d8 <sched>:
{
    800023d8:	7179                	addi	sp,sp,-48
    800023da:	f406                	sd	ra,40(sp)
    800023dc:	f022                	sd	s0,32(sp)
    800023de:	ec26                	sd	s1,24(sp)
    800023e0:	e84a                	sd	s2,16(sp)
    800023e2:	e44e                	sd	s3,8(sp)
    800023e4:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    800023e6:	00000097          	auipc	ra,0x0
    800023ea:	9fe080e7          	jalr	-1538(ra) # 80001de4 <myproc>
    800023ee:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    800023f0:	fffff097          	auipc	ra,0xfffff
    800023f4:	932080e7          	jalr	-1742(ra) # 80000d22 <holding>
    800023f8:	c93d                	beqz	a0,8000246e <sched+0x96>
  asm volatile("mv %0, tp" : "=r" (x) );
    800023fa:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    800023fc:	2781                	sext.w	a5,a5
    800023fe:	079e                	slli	a5,a5,0x7
    80002400:	00010717          	auipc	a4,0x10
    80002404:	fc870713          	addi	a4,a4,-56 # 800123c8 <pid_lock>
    80002408:	97ba                	add	a5,a5,a4
    8000240a:	0987a703          	lw	a4,152(a5)
    8000240e:	4785                	li	a5,1
    80002410:	06f71763          	bne	a4,a5,8000247e <sched+0xa6>
  if(p->state == RUNNING)
    80002414:	5098                	lw	a4,32(s1)
    80002416:	478d                	li	a5,3
    80002418:	06f70b63          	beq	a4,a5,8000248e <sched+0xb6>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000241c:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002420:	8b89                	andi	a5,a5,2
  if(intr_get())
    80002422:	efb5                	bnez	a5,8000249e <sched+0xc6>
  asm volatile("mv %0, tp" : "=r" (x) );
    80002424:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80002426:	00010917          	auipc	s2,0x10
    8000242a:	fa290913          	addi	s2,s2,-94 # 800123c8 <pid_lock>
    8000242e:	2781                	sext.w	a5,a5
    80002430:	079e                	slli	a5,a5,0x7
    80002432:	97ca                	add	a5,a5,s2
    80002434:	09c7a983          	lw	s3,156(a5)
    80002438:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    8000243a:	2781                	sext.w	a5,a5
    8000243c:	079e                	slli	a5,a5,0x7
    8000243e:	00010597          	auipc	a1,0x10
    80002442:	fb258593          	addi	a1,a1,-78 # 800123f0 <cpus+0x8>
    80002446:	95be                	add	a1,a1,a5
    80002448:	06848513          	addi	a0,s1,104
    8000244c:	00000097          	auipc	ra,0x0
    80002450:	564080e7          	jalr	1380(ra) # 800029b0 <swtch>
    80002454:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80002456:	2781                	sext.w	a5,a5
    80002458:	079e                	slli	a5,a5,0x7
    8000245a:	97ca                	add	a5,a5,s2
    8000245c:	0937ae23          	sw	s3,156(a5)
}
    80002460:	70a2                	ld	ra,40(sp)
    80002462:	7402                	ld	s0,32(sp)
    80002464:	64e2                	ld	s1,24(sp)
    80002466:	6942                	ld	s2,16(sp)
    80002468:	69a2                	ld	s3,8(sp)
    8000246a:	6145                	addi	sp,sp,48
    8000246c:	8082                	ret
    panic("sched p->lock");
    8000246e:	00006517          	auipc	a0,0x6
    80002472:	e3250513          	addi	a0,a0,-462 # 800082a0 <digits+0x260>
    80002476:	ffffe097          	auipc	ra,0xffffe
    8000247a:	0da080e7          	jalr	218(ra) # 80000550 <panic>
    panic("sched locks");
    8000247e:	00006517          	auipc	a0,0x6
    80002482:	e3250513          	addi	a0,a0,-462 # 800082b0 <digits+0x270>
    80002486:	ffffe097          	auipc	ra,0xffffe
    8000248a:	0ca080e7          	jalr	202(ra) # 80000550 <panic>
    panic("sched running");
    8000248e:	00006517          	auipc	a0,0x6
    80002492:	e3250513          	addi	a0,a0,-462 # 800082c0 <digits+0x280>
    80002496:	ffffe097          	auipc	ra,0xffffe
    8000249a:	0ba080e7          	jalr	186(ra) # 80000550 <panic>
    panic("sched interruptible");
    8000249e:	00006517          	auipc	a0,0x6
    800024a2:	e3250513          	addi	a0,a0,-462 # 800082d0 <digits+0x290>
    800024a6:	ffffe097          	auipc	ra,0xffffe
    800024aa:	0aa080e7          	jalr	170(ra) # 80000550 <panic>

00000000800024ae <exit>:
{
    800024ae:	7179                	addi	sp,sp,-48
    800024b0:	f406                	sd	ra,40(sp)
    800024b2:	f022                	sd	s0,32(sp)
    800024b4:	ec26                	sd	s1,24(sp)
    800024b6:	e84a                	sd	s2,16(sp)
    800024b8:	e44e                	sd	s3,8(sp)
    800024ba:	e052                	sd	s4,0(sp)
    800024bc:	1800                	addi	s0,sp,48
    800024be:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    800024c0:	00000097          	auipc	ra,0x0
    800024c4:	924080e7          	jalr	-1756(ra) # 80001de4 <myproc>
    800024c8:	89aa                	mv	s3,a0
  if(p == initproc)
    800024ca:	00007797          	auipc	a5,0x7
    800024ce:	b4e7b783          	ld	a5,-1202(a5) # 80009018 <initproc>
    800024d2:	0d850493          	addi	s1,a0,216
    800024d6:	15850913          	addi	s2,a0,344
    800024da:	02a79363          	bne	a5,a0,80002500 <exit+0x52>
    panic("init exiting");
    800024de:	00006517          	auipc	a0,0x6
    800024e2:	e0a50513          	addi	a0,a0,-502 # 800082e8 <digits+0x2a8>
    800024e6:	ffffe097          	auipc	ra,0xffffe
    800024ea:	06a080e7          	jalr	106(ra) # 80000550 <panic>
      fileclose(f);
    800024ee:	00002097          	auipc	ra,0x2
    800024f2:	5f4080e7          	jalr	1524(ra) # 80004ae2 <fileclose>
      p->ofile[fd] = 0;
    800024f6:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    800024fa:	04a1                	addi	s1,s1,8
    800024fc:	01248563          	beq	s1,s2,80002506 <exit+0x58>
    if(p->ofile[fd]){
    80002500:	6088                	ld	a0,0(s1)
    80002502:	f575                	bnez	a0,800024ee <exit+0x40>
    80002504:	bfdd                	j	800024fa <exit+0x4c>
  begin_op();
    80002506:	00002097          	auipc	ra,0x2
    8000250a:	108080e7          	jalr	264(ra) # 8000460e <begin_op>
  iput(p->cwd);
    8000250e:	1589b503          	ld	a0,344(s3)
    80002512:	00002097          	auipc	ra,0x2
    80002516:	8e6080e7          	jalr	-1818(ra) # 80003df8 <iput>
  end_op();
    8000251a:	00002097          	auipc	ra,0x2
    8000251e:	174080e7          	jalr	372(ra) # 8000468e <end_op>
  p->cwd = 0;
    80002522:	1409bc23          	sd	zero,344(s3)
  acquire(&initproc->lock);
    80002526:	00007497          	auipc	s1,0x7
    8000252a:	af248493          	addi	s1,s1,-1294 # 80009018 <initproc>
    8000252e:	6088                	ld	a0,0(s1)
    80002530:	fffff097          	auipc	ra,0xfffff
    80002534:	86c080e7          	jalr	-1940(ra) # 80000d9c <acquire>
  wakeup1(initproc);
    80002538:	6088                	ld	a0,0(s1)
    8000253a:	fffff097          	auipc	ra,0xfffff
    8000253e:	76a080e7          	jalr	1898(ra) # 80001ca4 <wakeup1>
  release(&initproc->lock);
    80002542:	6088                	ld	a0,0(s1)
    80002544:	fffff097          	auipc	ra,0xfffff
    80002548:	928080e7          	jalr	-1752(ra) # 80000e6c <release>
  acquire(&p->lock);
    8000254c:	854e                	mv	a0,s3
    8000254e:	fffff097          	auipc	ra,0xfffff
    80002552:	84e080e7          	jalr	-1970(ra) # 80000d9c <acquire>
  struct proc *original_parent = p->parent;
    80002556:	0289b483          	ld	s1,40(s3)
  release(&p->lock);
    8000255a:	854e                	mv	a0,s3
    8000255c:	fffff097          	auipc	ra,0xfffff
    80002560:	910080e7          	jalr	-1776(ra) # 80000e6c <release>
  acquire(&original_parent->lock);
    80002564:	8526                	mv	a0,s1
    80002566:	fffff097          	auipc	ra,0xfffff
    8000256a:	836080e7          	jalr	-1994(ra) # 80000d9c <acquire>
  acquire(&p->lock);
    8000256e:	854e                	mv	a0,s3
    80002570:	fffff097          	auipc	ra,0xfffff
    80002574:	82c080e7          	jalr	-2004(ra) # 80000d9c <acquire>
  reparent(p);
    80002578:	854e                	mv	a0,s3
    8000257a:	00000097          	auipc	ra,0x0
    8000257e:	d34080e7          	jalr	-716(ra) # 800022ae <reparent>
  wakeup1(original_parent);
    80002582:	8526                	mv	a0,s1
    80002584:	fffff097          	auipc	ra,0xfffff
    80002588:	720080e7          	jalr	1824(ra) # 80001ca4 <wakeup1>
  p->xstate = status;
    8000258c:	0349ae23          	sw	s4,60(s3)
  p->state = ZOMBIE;
    80002590:	4791                	li	a5,4
    80002592:	02f9a023          	sw	a5,32(s3)
  release(&original_parent->lock);
    80002596:	8526                	mv	a0,s1
    80002598:	fffff097          	auipc	ra,0xfffff
    8000259c:	8d4080e7          	jalr	-1836(ra) # 80000e6c <release>
  sched();
    800025a0:	00000097          	auipc	ra,0x0
    800025a4:	e38080e7          	jalr	-456(ra) # 800023d8 <sched>
  panic("zombie exit");
    800025a8:	00006517          	auipc	a0,0x6
    800025ac:	d5050513          	addi	a0,a0,-688 # 800082f8 <digits+0x2b8>
    800025b0:	ffffe097          	auipc	ra,0xffffe
    800025b4:	fa0080e7          	jalr	-96(ra) # 80000550 <panic>

00000000800025b8 <yield>:
{
    800025b8:	1101                	addi	sp,sp,-32
    800025ba:	ec06                	sd	ra,24(sp)
    800025bc:	e822                	sd	s0,16(sp)
    800025be:	e426                	sd	s1,8(sp)
    800025c0:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800025c2:	00000097          	auipc	ra,0x0
    800025c6:	822080e7          	jalr	-2014(ra) # 80001de4 <myproc>
    800025ca:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800025cc:	ffffe097          	auipc	ra,0xffffe
    800025d0:	7d0080e7          	jalr	2000(ra) # 80000d9c <acquire>
  p->state = RUNNABLE;
    800025d4:	4789                	li	a5,2
    800025d6:	d09c                	sw	a5,32(s1)
  sched();
    800025d8:	00000097          	auipc	ra,0x0
    800025dc:	e00080e7          	jalr	-512(ra) # 800023d8 <sched>
  release(&p->lock);
    800025e0:	8526                	mv	a0,s1
    800025e2:	fffff097          	auipc	ra,0xfffff
    800025e6:	88a080e7          	jalr	-1910(ra) # 80000e6c <release>
}
    800025ea:	60e2                	ld	ra,24(sp)
    800025ec:	6442                	ld	s0,16(sp)
    800025ee:	64a2                	ld	s1,8(sp)
    800025f0:	6105                	addi	sp,sp,32
    800025f2:	8082                	ret

00000000800025f4 <sleep>:
{
    800025f4:	7179                	addi	sp,sp,-48
    800025f6:	f406                	sd	ra,40(sp)
    800025f8:	f022                	sd	s0,32(sp)
    800025fa:	ec26                	sd	s1,24(sp)
    800025fc:	e84a                	sd	s2,16(sp)
    800025fe:	e44e                	sd	s3,8(sp)
    80002600:	1800                	addi	s0,sp,48
    80002602:	89aa                	mv	s3,a0
    80002604:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002606:	fffff097          	auipc	ra,0xfffff
    8000260a:	7de080e7          	jalr	2014(ra) # 80001de4 <myproc>
    8000260e:	84aa                	mv	s1,a0
  if(lk != &p->lock){  //DOC: sleeplock0
    80002610:	05250663          	beq	a0,s2,8000265c <sleep+0x68>
    acquire(&p->lock);  //DOC: sleeplock1
    80002614:	ffffe097          	auipc	ra,0xffffe
    80002618:	788080e7          	jalr	1928(ra) # 80000d9c <acquire>
    release(lk);
    8000261c:	854a                	mv	a0,s2
    8000261e:	fffff097          	auipc	ra,0xfffff
    80002622:	84e080e7          	jalr	-1970(ra) # 80000e6c <release>
  p->chan = chan;
    80002626:	0334b823          	sd	s3,48(s1)
  p->state = SLEEPING;
    8000262a:	4785                	li	a5,1
    8000262c:	d09c                	sw	a5,32(s1)
  sched();
    8000262e:	00000097          	auipc	ra,0x0
    80002632:	daa080e7          	jalr	-598(ra) # 800023d8 <sched>
  p->chan = 0;
    80002636:	0204b823          	sd	zero,48(s1)
    release(&p->lock);
    8000263a:	8526                	mv	a0,s1
    8000263c:	fffff097          	auipc	ra,0xfffff
    80002640:	830080e7          	jalr	-2000(ra) # 80000e6c <release>
    acquire(lk);
    80002644:	854a                	mv	a0,s2
    80002646:	ffffe097          	auipc	ra,0xffffe
    8000264a:	756080e7          	jalr	1878(ra) # 80000d9c <acquire>
}
    8000264e:	70a2                	ld	ra,40(sp)
    80002650:	7402                	ld	s0,32(sp)
    80002652:	64e2                	ld	s1,24(sp)
    80002654:	6942                	ld	s2,16(sp)
    80002656:	69a2                	ld	s3,8(sp)
    80002658:	6145                	addi	sp,sp,48
    8000265a:	8082                	ret
  p->chan = chan;
    8000265c:	03353823          	sd	s3,48(a0)
  p->state = SLEEPING;
    80002660:	4785                	li	a5,1
    80002662:	d11c                	sw	a5,32(a0)
  sched();
    80002664:	00000097          	auipc	ra,0x0
    80002668:	d74080e7          	jalr	-652(ra) # 800023d8 <sched>
  p->chan = 0;
    8000266c:	0204b823          	sd	zero,48(s1)
  if(lk != &p->lock){
    80002670:	bff9                	j	8000264e <sleep+0x5a>

0000000080002672 <wait>:
{
    80002672:	715d                	addi	sp,sp,-80
    80002674:	e486                	sd	ra,72(sp)
    80002676:	e0a2                	sd	s0,64(sp)
    80002678:	fc26                	sd	s1,56(sp)
    8000267a:	f84a                	sd	s2,48(sp)
    8000267c:	f44e                	sd	s3,40(sp)
    8000267e:	f052                	sd	s4,32(sp)
    80002680:	ec56                	sd	s5,24(sp)
    80002682:	e85a                	sd	s6,16(sp)
    80002684:	e45e                	sd	s7,8(sp)
    80002686:	e062                	sd	s8,0(sp)
    80002688:	0880                	addi	s0,sp,80
    8000268a:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    8000268c:	fffff097          	auipc	ra,0xfffff
    80002690:	758080e7          	jalr	1880(ra) # 80001de4 <myproc>
    80002694:	892a                	mv	s2,a0
  acquire(&p->lock);
    80002696:	8c2a                	mv	s8,a0
    80002698:	ffffe097          	auipc	ra,0xffffe
    8000269c:	704080e7          	jalr	1796(ra) # 80000d9c <acquire>
    havekids = 0;
    800026a0:	4b81                	li	s7,0
        if(np->state == ZOMBIE){
    800026a2:	4a11                	li	s4,4
    for(np = proc; np < &proc[NPROC]; np++){
    800026a4:	00016997          	auipc	s3,0x16
    800026a8:	d4498993          	addi	s3,s3,-700 # 800183e8 <tickslock>
        havekids = 1;
    800026ac:	4a85                	li	s5,1
    havekids = 0;
    800026ae:	875e                	mv	a4,s7
    for(np = proc; np < &proc[NPROC]; np++){
    800026b0:	00010497          	auipc	s1,0x10
    800026b4:	13848493          	addi	s1,s1,312 # 800127e8 <proc>
    800026b8:	a08d                	j	8000271a <wait+0xa8>
          pid = np->pid;
    800026ba:	0404a983          	lw	s3,64(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&np->xstate,
    800026be:	000b0e63          	beqz	s6,800026da <wait+0x68>
    800026c2:	4691                	li	a3,4
    800026c4:	03c48613          	addi	a2,s1,60
    800026c8:	85da                	mv	a1,s6
    800026ca:	05893503          	ld	a0,88(s2)
    800026ce:	fffff097          	auipc	ra,0xfffff
    800026d2:	40a080e7          	jalr	1034(ra) # 80001ad8 <copyout>
    800026d6:	02054263          	bltz	a0,800026fa <wait+0x88>
          freeproc(np);
    800026da:	8526                	mv	a0,s1
    800026dc:	00000097          	auipc	ra,0x0
    800026e0:	8ba080e7          	jalr	-1862(ra) # 80001f96 <freeproc>
          release(&np->lock);
    800026e4:	8526                	mv	a0,s1
    800026e6:	ffffe097          	auipc	ra,0xffffe
    800026ea:	786080e7          	jalr	1926(ra) # 80000e6c <release>
          release(&p->lock);
    800026ee:	854a                	mv	a0,s2
    800026f0:	ffffe097          	auipc	ra,0xffffe
    800026f4:	77c080e7          	jalr	1916(ra) # 80000e6c <release>
          return pid;
    800026f8:	a8a9                	j	80002752 <wait+0xe0>
            release(&np->lock);
    800026fa:	8526                	mv	a0,s1
    800026fc:	ffffe097          	auipc	ra,0xffffe
    80002700:	770080e7          	jalr	1904(ra) # 80000e6c <release>
            release(&p->lock);
    80002704:	854a                	mv	a0,s2
    80002706:	ffffe097          	auipc	ra,0xffffe
    8000270a:	766080e7          	jalr	1894(ra) # 80000e6c <release>
            return -1;
    8000270e:	59fd                	li	s3,-1
    80002710:	a089                	j	80002752 <wait+0xe0>
    for(np = proc; np < &proc[NPROC]; np++){
    80002712:	17048493          	addi	s1,s1,368
    80002716:	03348463          	beq	s1,s3,8000273e <wait+0xcc>
      if(np->parent == p){
    8000271a:	749c                	ld	a5,40(s1)
    8000271c:	ff279be3          	bne	a5,s2,80002712 <wait+0xa0>
        acquire(&np->lock);
    80002720:	8526                	mv	a0,s1
    80002722:	ffffe097          	auipc	ra,0xffffe
    80002726:	67a080e7          	jalr	1658(ra) # 80000d9c <acquire>
        if(np->state == ZOMBIE){
    8000272a:	509c                	lw	a5,32(s1)
    8000272c:	f94787e3          	beq	a5,s4,800026ba <wait+0x48>
        release(&np->lock);
    80002730:	8526                	mv	a0,s1
    80002732:	ffffe097          	auipc	ra,0xffffe
    80002736:	73a080e7          	jalr	1850(ra) # 80000e6c <release>
        havekids = 1;
    8000273a:	8756                	mv	a4,s5
    8000273c:	bfd9                	j	80002712 <wait+0xa0>
    if(!havekids || p->killed){
    8000273e:	c701                	beqz	a4,80002746 <wait+0xd4>
    80002740:	03892783          	lw	a5,56(s2)
    80002744:	c785                	beqz	a5,8000276c <wait+0xfa>
      release(&p->lock);
    80002746:	854a                	mv	a0,s2
    80002748:	ffffe097          	auipc	ra,0xffffe
    8000274c:	724080e7          	jalr	1828(ra) # 80000e6c <release>
      return -1;
    80002750:	59fd                	li	s3,-1
}
    80002752:	854e                	mv	a0,s3
    80002754:	60a6                	ld	ra,72(sp)
    80002756:	6406                	ld	s0,64(sp)
    80002758:	74e2                	ld	s1,56(sp)
    8000275a:	7942                	ld	s2,48(sp)
    8000275c:	79a2                	ld	s3,40(sp)
    8000275e:	7a02                	ld	s4,32(sp)
    80002760:	6ae2                	ld	s5,24(sp)
    80002762:	6b42                	ld	s6,16(sp)
    80002764:	6ba2                	ld	s7,8(sp)
    80002766:	6c02                	ld	s8,0(sp)
    80002768:	6161                	addi	sp,sp,80
    8000276a:	8082                	ret
    sleep(p, &p->lock);  //DOC: wait-sleep
    8000276c:	85e2                	mv	a1,s8
    8000276e:	854a                	mv	a0,s2
    80002770:	00000097          	auipc	ra,0x0
    80002774:	e84080e7          	jalr	-380(ra) # 800025f4 <sleep>
    havekids = 0;
    80002778:	bf1d                	j	800026ae <wait+0x3c>

000000008000277a <wakeup>:
{
    8000277a:	7139                	addi	sp,sp,-64
    8000277c:	fc06                	sd	ra,56(sp)
    8000277e:	f822                	sd	s0,48(sp)
    80002780:	f426                	sd	s1,40(sp)
    80002782:	f04a                	sd	s2,32(sp)
    80002784:	ec4e                	sd	s3,24(sp)
    80002786:	e852                	sd	s4,16(sp)
    80002788:	e456                	sd	s5,8(sp)
    8000278a:	0080                	addi	s0,sp,64
    8000278c:	8a2a                	mv	s4,a0
  for(p = proc; p < &proc[NPROC]; p++) {
    8000278e:	00010497          	auipc	s1,0x10
    80002792:	05a48493          	addi	s1,s1,90 # 800127e8 <proc>
    if(p->state == SLEEPING && p->chan == chan) {
    80002796:	4985                	li	s3,1
      p->state = RUNNABLE;
    80002798:	4a89                	li	s5,2
  for(p = proc; p < &proc[NPROC]; p++) {
    8000279a:	00016917          	auipc	s2,0x16
    8000279e:	c4e90913          	addi	s2,s2,-946 # 800183e8 <tickslock>
    800027a2:	a821                	j	800027ba <wakeup+0x40>
      p->state = RUNNABLE;
    800027a4:	0354a023          	sw	s5,32(s1)
    release(&p->lock);
    800027a8:	8526                	mv	a0,s1
    800027aa:	ffffe097          	auipc	ra,0xffffe
    800027ae:	6c2080e7          	jalr	1730(ra) # 80000e6c <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    800027b2:	17048493          	addi	s1,s1,368
    800027b6:	01248e63          	beq	s1,s2,800027d2 <wakeup+0x58>
    acquire(&p->lock);
    800027ba:	8526                	mv	a0,s1
    800027bc:	ffffe097          	auipc	ra,0xffffe
    800027c0:	5e0080e7          	jalr	1504(ra) # 80000d9c <acquire>
    if(p->state == SLEEPING && p->chan == chan) {
    800027c4:	509c                	lw	a5,32(s1)
    800027c6:	ff3791e3          	bne	a5,s3,800027a8 <wakeup+0x2e>
    800027ca:	789c                	ld	a5,48(s1)
    800027cc:	fd479ee3          	bne	a5,s4,800027a8 <wakeup+0x2e>
    800027d0:	bfd1                	j	800027a4 <wakeup+0x2a>
}
    800027d2:	70e2                	ld	ra,56(sp)
    800027d4:	7442                	ld	s0,48(sp)
    800027d6:	74a2                	ld	s1,40(sp)
    800027d8:	7902                	ld	s2,32(sp)
    800027da:	69e2                	ld	s3,24(sp)
    800027dc:	6a42                	ld	s4,16(sp)
    800027de:	6aa2                	ld	s5,8(sp)
    800027e0:	6121                	addi	sp,sp,64
    800027e2:	8082                	ret

00000000800027e4 <kill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kill(int pid)
{
    800027e4:	7179                	addi	sp,sp,-48
    800027e6:	f406                	sd	ra,40(sp)
    800027e8:	f022                	sd	s0,32(sp)
    800027ea:	ec26                	sd	s1,24(sp)
    800027ec:	e84a                	sd	s2,16(sp)
    800027ee:	e44e                	sd	s3,8(sp)
    800027f0:	1800                	addi	s0,sp,48
    800027f2:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    800027f4:	00010497          	auipc	s1,0x10
    800027f8:	ff448493          	addi	s1,s1,-12 # 800127e8 <proc>
    800027fc:	00016997          	auipc	s3,0x16
    80002800:	bec98993          	addi	s3,s3,-1044 # 800183e8 <tickslock>
    acquire(&p->lock);
    80002804:	8526                	mv	a0,s1
    80002806:	ffffe097          	auipc	ra,0xffffe
    8000280a:	596080e7          	jalr	1430(ra) # 80000d9c <acquire>
    if(p->pid == pid){
    8000280e:	40bc                	lw	a5,64(s1)
    80002810:	01278d63          	beq	a5,s2,8000282a <kill+0x46>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002814:	8526                	mv	a0,s1
    80002816:	ffffe097          	auipc	ra,0xffffe
    8000281a:	656080e7          	jalr	1622(ra) # 80000e6c <release>
  for(p = proc; p < &proc[NPROC]; p++){
    8000281e:	17048493          	addi	s1,s1,368
    80002822:	ff3491e3          	bne	s1,s3,80002804 <kill+0x20>
  }
  return -1;
    80002826:	557d                	li	a0,-1
    80002828:	a829                	j	80002842 <kill+0x5e>
      p->killed = 1;
    8000282a:	4785                	li	a5,1
    8000282c:	dc9c                	sw	a5,56(s1)
      if(p->state == SLEEPING){
    8000282e:	5098                	lw	a4,32(s1)
    80002830:	4785                	li	a5,1
    80002832:	00f70f63          	beq	a4,a5,80002850 <kill+0x6c>
      release(&p->lock);
    80002836:	8526                	mv	a0,s1
    80002838:	ffffe097          	auipc	ra,0xffffe
    8000283c:	634080e7          	jalr	1588(ra) # 80000e6c <release>
      return 0;
    80002840:	4501                	li	a0,0
}
    80002842:	70a2                	ld	ra,40(sp)
    80002844:	7402                	ld	s0,32(sp)
    80002846:	64e2                	ld	s1,24(sp)
    80002848:	6942                	ld	s2,16(sp)
    8000284a:	69a2                	ld	s3,8(sp)
    8000284c:	6145                	addi	sp,sp,48
    8000284e:	8082                	ret
        p->state = RUNNABLE;
    80002850:	4789                	li	a5,2
    80002852:	d09c                	sw	a5,32(s1)
    80002854:	b7cd                	j	80002836 <kill+0x52>

0000000080002856 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002856:	7179                	addi	sp,sp,-48
    80002858:	f406                	sd	ra,40(sp)
    8000285a:	f022                	sd	s0,32(sp)
    8000285c:	ec26                	sd	s1,24(sp)
    8000285e:	e84a                	sd	s2,16(sp)
    80002860:	e44e                	sd	s3,8(sp)
    80002862:	e052                	sd	s4,0(sp)
    80002864:	1800                	addi	s0,sp,48
    80002866:	84aa                	mv	s1,a0
    80002868:	892e                	mv	s2,a1
    8000286a:	89b2                	mv	s3,a2
    8000286c:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    8000286e:	fffff097          	auipc	ra,0xfffff
    80002872:	576080e7          	jalr	1398(ra) # 80001de4 <myproc>
  if(user_dst){
    80002876:	c08d                	beqz	s1,80002898 <either_copyout+0x42>
    return copyout(p->pagetable, dst, src, len);
    80002878:	86d2                	mv	a3,s4
    8000287a:	864e                	mv	a2,s3
    8000287c:	85ca                	mv	a1,s2
    8000287e:	6d28                	ld	a0,88(a0)
    80002880:	fffff097          	auipc	ra,0xfffff
    80002884:	258080e7          	jalr	600(ra) # 80001ad8 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80002888:	70a2                	ld	ra,40(sp)
    8000288a:	7402                	ld	s0,32(sp)
    8000288c:	64e2                	ld	s1,24(sp)
    8000288e:	6942                	ld	s2,16(sp)
    80002890:	69a2                	ld	s3,8(sp)
    80002892:	6a02                	ld	s4,0(sp)
    80002894:	6145                	addi	sp,sp,48
    80002896:	8082                	ret
    memmove((char *)dst, src, len);
    80002898:	000a061b          	sext.w	a2,s4
    8000289c:	85ce                	mv	a1,s3
    8000289e:	854a                	mv	a0,s2
    800028a0:	fffff097          	auipc	ra,0xfffff
    800028a4:	93c080e7          	jalr	-1732(ra) # 800011dc <memmove>
    return 0;
    800028a8:	8526                	mv	a0,s1
    800028aa:	bff9                	j	80002888 <either_copyout+0x32>

00000000800028ac <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800028ac:	7179                	addi	sp,sp,-48
    800028ae:	f406                	sd	ra,40(sp)
    800028b0:	f022                	sd	s0,32(sp)
    800028b2:	ec26                	sd	s1,24(sp)
    800028b4:	e84a                	sd	s2,16(sp)
    800028b6:	e44e                	sd	s3,8(sp)
    800028b8:	e052                	sd	s4,0(sp)
    800028ba:	1800                	addi	s0,sp,48
    800028bc:	892a                	mv	s2,a0
    800028be:	84ae                	mv	s1,a1
    800028c0:	89b2                	mv	s3,a2
    800028c2:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800028c4:	fffff097          	auipc	ra,0xfffff
    800028c8:	520080e7          	jalr	1312(ra) # 80001de4 <myproc>
  if(user_src){
    800028cc:	c08d                	beqz	s1,800028ee <either_copyin+0x42>
    return copyin(p->pagetable, dst, src, len);
    800028ce:	86d2                	mv	a3,s4
    800028d0:	864e                	mv	a2,s3
    800028d2:	85ca                	mv	a1,s2
    800028d4:	6d28                	ld	a0,88(a0)
    800028d6:	fffff097          	auipc	ra,0xfffff
    800028da:	28e080e7          	jalr	654(ra) # 80001b64 <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    800028de:	70a2                	ld	ra,40(sp)
    800028e0:	7402                	ld	s0,32(sp)
    800028e2:	64e2                	ld	s1,24(sp)
    800028e4:	6942                	ld	s2,16(sp)
    800028e6:	69a2                	ld	s3,8(sp)
    800028e8:	6a02                	ld	s4,0(sp)
    800028ea:	6145                	addi	sp,sp,48
    800028ec:	8082                	ret
    memmove(dst, (char*)src, len);
    800028ee:	000a061b          	sext.w	a2,s4
    800028f2:	85ce                	mv	a1,s3
    800028f4:	854a                	mv	a0,s2
    800028f6:	fffff097          	auipc	ra,0xfffff
    800028fa:	8e6080e7          	jalr	-1818(ra) # 800011dc <memmove>
    return 0;
    800028fe:	8526                	mv	a0,s1
    80002900:	bff9                	j	800028de <either_copyin+0x32>

0000000080002902 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    80002902:	715d                	addi	sp,sp,-80
    80002904:	e486                	sd	ra,72(sp)
    80002906:	e0a2                	sd	s0,64(sp)
    80002908:	fc26                	sd	s1,56(sp)
    8000290a:	f84a                	sd	s2,48(sp)
    8000290c:	f44e                	sd	s3,40(sp)
    8000290e:	f052                	sd	s4,32(sp)
    80002910:	ec56                	sd	s5,24(sp)
    80002912:	e85a                	sd	s6,16(sp)
    80002914:	e45e                	sd	s7,8(sp)
    80002916:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    80002918:	00006517          	auipc	a0,0x6
    8000291c:	85850513          	addi	a0,a0,-1960 # 80008170 <digits+0x130>
    80002920:	ffffe097          	auipc	ra,0xffffe
    80002924:	c7a080e7          	jalr	-902(ra) # 8000059a <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002928:	00010497          	auipc	s1,0x10
    8000292c:	02048493          	addi	s1,s1,32 # 80012948 <proc+0x160>
    80002930:	00016917          	auipc	s2,0x16
    80002934:	c1890913          	addi	s2,s2,-1000 # 80018548 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002938:	4b11                	li	s6,4
      state = states[p->state];
    else
      state = "???";
    8000293a:	00006997          	auipc	s3,0x6
    8000293e:	9ce98993          	addi	s3,s3,-1586 # 80008308 <digits+0x2c8>
    printf("%d %s %s", p->pid, state, p->name);
    80002942:	00006a97          	auipc	s5,0x6
    80002946:	9cea8a93          	addi	s5,s5,-1586 # 80008310 <digits+0x2d0>
    printf("\n");
    8000294a:	00006a17          	auipc	s4,0x6
    8000294e:	826a0a13          	addi	s4,s4,-2010 # 80008170 <digits+0x130>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002952:	00006b97          	auipc	s7,0x6
    80002956:	9f6b8b93          	addi	s7,s7,-1546 # 80008348 <states.1712>
    8000295a:	a00d                	j	8000297c <procdump+0x7a>
    printf("%d %s %s", p->pid, state, p->name);
    8000295c:	ee06a583          	lw	a1,-288(a3)
    80002960:	8556                	mv	a0,s5
    80002962:	ffffe097          	auipc	ra,0xffffe
    80002966:	c38080e7          	jalr	-968(ra) # 8000059a <printf>
    printf("\n");
    8000296a:	8552                	mv	a0,s4
    8000296c:	ffffe097          	auipc	ra,0xffffe
    80002970:	c2e080e7          	jalr	-978(ra) # 8000059a <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002974:	17048493          	addi	s1,s1,368
    80002978:	03248163          	beq	s1,s2,8000299a <procdump+0x98>
    if(p->state == UNUSED)
    8000297c:	86a6                	mv	a3,s1
    8000297e:	ec04a783          	lw	a5,-320(s1)
    80002982:	dbed                	beqz	a5,80002974 <procdump+0x72>
      state = "???";
    80002984:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002986:	fcfb6be3          	bltu	s6,a5,8000295c <procdump+0x5a>
    8000298a:	1782                	slli	a5,a5,0x20
    8000298c:	9381                	srli	a5,a5,0x20
    8000298e:	078e                	slli	a5,a5,0x3
    80002990:	97de                	add	a5,a5,s7
    80002992:	6390                	ld	a2,0(a5)
    80002994:	f661                	bnez	a2,8000295c <procdump+0x5a>
      state = "???";
    80002996:	864e                	mv	a2,s3
    80002998:	b7d1                	j	8000295c <procdump+0x5a>
  }
}
    8000299a:	60a6                	ld	ra,72(sp)
    8000299c:	6406                	ld	s0,64(sp)
    8000299e:	74e2                	ld	s1,56(sp)
    800029a0:	7942                	ld	s2,48(sp)
    800029a2:	79a2                	ld	s3,40(sp)
    800029a4:	7a02                	ld	s4,32(sp)
    800029a6:	6ae2                	ld	s5,24(sp)
    800029a8:	6b42                	ld	s6,16(sp)
    800029aa:	6ba2                	ld	s7,8(sp)
    800029ac:	6161                	addi	sp,sp,80
    800029ae:	8082                	ret

00000000800029b0 <swtch>:
    800029b0:	00153023          	sd	ra,0(a0)
    800029b4:	00253423          	sd	sp,8(a0)
    800029b8:	e900                	sd	s0,16(a0)
    800029ba:	ed04                	sd	s1,24(a0)
    800029bc:	03253023          	sd	s2,32(a0)
    800029c0:	03353423          	sd	s3,40(a0)
    800029c4:	03453823          	sd	s4,48(a0)
    800029c8:	03553c23          	sd	s5,56(a0)
    800029cc:	05653023          	sd	s6,64(a0)
    800029d0:	05753423          	sd	s7,72(a0)
    800029d4:	05853823          	sd	s8,80(a0)
    800029d8:	05953c23          	sd	s9,88(a0)
    800029dc:	07a53023          	sd	s10,96(a0)
    800029e0:	07b53423          	sd	s11,104(a0)
    800029e4:	0005b083          	ld	ra,0(a1)
    800029e8:	0085b103          	ld	sp,8(a1)
    800029ec:	6980                	ld	s0,16(a1)
    800029ee:	6d84                	ld	s1,24(a1)
    800029f0:	0205b903          	ld	s2,32(a1)
    800029f4:	0285b983          	ld	s3,40(a1)
    800029f8:	0305ba03          	ld	s4,48(a1)
    800029fc:	0385ba83          	ld	s5,56(a1)
    80002a00:	0405bb03          	ld	s6,64(a1)
    80002a04:	0485bb83          	ld	s7,72(a1)
    80002a08:	0505bc03          	ld	s8,80(a1)
    80002a0c:	0585bc83          	ld	s9,88(a1)
    80002a10:	0605bd03          	ld	s10,96(a1)
    80002a14:	0685bd83          	ld	s11,104(a1)
    80002a18:	8082                	ret

0000000080002a1a <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80002a1a:	1141                	addi	sp,sp,-16
    80002a1c:	e406                	sd	ra,8(sp)
    80002a1e:	e022                	sd	s0,0(sp)
    80002a20:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80002a22:	00006597          	auipc	a1,0x6
    80002a26:	94e58593          	addi	a1,a1,-1714 # 80008370 <states.1712+0x28>
    80002a2a:	00016517          	auipc	a0,0x16
    80002a2e:	9be50513          	addi	a0,a0,-1602 # 800183e8 <tickslock>
    80002a32:	ffffe097          	auipc	ra,0xffffe
    80002a36:	4e6080e7          	jalr	1254(ra) # 80000f18 <initlock>
}
    80002a3a:	60a2                	ld	ra,8(sp)
    80002a3c:	6402                	ld	s0,0(sp)
    80002a3e:	0141                	addi	sp,sp,16
    80002a40:	8082                	ret

0000000080002a42 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80002a42:	1141                	addi	sp,sp,-16
    80002a44:	e422                	sd	s0,8(sp)
    80002a46:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002a48:	00003797          	auipc	a5,0x3
    80002a4c:	70878793          	addi	a5,a5,1800 # 80006150 <kernelvec>
    80002a50:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002a54:	6422                	ld	s0,8(sp)
    80002a56:	0141                	addi	sp,sp,16
    80002a58:	8082                	ret

0000000080002a5a <usertrapret>:
//
// return to user space
//
void
usertrapret(void)
{
    80002a5a:	1141                	addi	sp,sp,-16
    80002a5c:	e406                	sd	ra,8(sp)
    80002a5e:	e022                	sd	s0,0(sp)
    80002a60:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80002a62:	fffff097          	auipc	ra,0xfffff
    80002a66:	382080e7          	jalr	898(ra) # 80001de4 <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002a6a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80002a6e:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002a70:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(), so turn off interrupts until
  // we're back in user space, where usertrap() is correct.
  intr_off();

  // send syscalls, interrupts, and exceptions to trampoline.S
  w_stvec(TRAMPOLINE + (uservec - trampoline));
    80002a74:	00004617          	auipc	a2,0x4
    80002a78:	58c60613          	addi	a2,a2,1420 # 80007000 <_trampoline>
    80002a7c:	00004697          	auipc	a3,0x4
    80002a80:	58468693          	addi	a3,a3,1412 # 80007000 <_trampoline>
    80002a84:	8e91                	sub	a3,a3,a2
    80002a86:	040007b7          	lui	a5,0x4000
    80002a8a:	17fd                	addi	a5,a5,-1
    80002a8c:	07b2                	slli	a5,a5,0xc
    80002a8e:	96be                	add	a3,a3,a5
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002a90:	10569073          	csrw	stvec,a3

  // set up trapframe values that uservec will need when
  // the process next re-enters the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002a94:	7138                	ld	a4,96(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    80002a96:	180026f3          	csrr	a3,satp
    80002a9a:	e314                	sd	a3,0(a4)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80002a9c:	7138                	ld	a4,96(a0)
    80002a9e:	6534                	ld	a3,72(a0)
    80002aa0:	6585                	lui	a1,0x1
    80002aa2:	96ae                	add	a3,a3,a1
    80002aa4:	e714                	sd	a3,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80002aa6:	7138                	ld	a4,96(a0)
    80002aa8:	00000697          	auipc	a3,0x0
    80002aac:	13868693          	addi	a3,a3,312 # 80002be0 <usertrap>
    80002ab0:	eb14                	sd	a3,16(a4)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    80002ab2:	7138                	ld	a4,96(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    80002ab4:	8692                	mv	a3,tp
    80002ab6:	f314                	sd	a3,32(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002ab8:	100026f3          	csrr	a3,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002abc:	eff6f693          	andi	a3,a3,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002ac0:	0206e693          	ori	a3,a3,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002ac4:	10069073          	csrw	sstatus,a3
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002ac8:	7138                	ld	a4,96(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002aca:	6f18                	ld	a4,24(a4)
    80002acc:	14171073          	csrw	sepc,a4

  // tell trampoline.S the user page table to switch to.
  uint64 satp = MAKE_SATP(p->pagetable);
    80002ad0:	6d2c                	ld	a1,88(a0)
    80002ad2:	81b1                	srli	a1,a1,0xc

  // jump to trampoline.S at the top of memory, which 
  // switches to the user page table, restores user registers,
  // and switches to user mode with sret.
  uint64 fn = TRAMPOLINE + (userret - trampoline);
    80002ad4:	00004717          	auipc	a4,0x4
    80002ad8:	5bc70713          	addi	a4,a4,1468 # 80007090 <userret>
    80002adc:	8f11                	sub	a4,a4,a2
    80002ade:	97ba                	add	a5,a5,a4
  ((void (*)(uint64,uint64))fn)(TRAPFRAME, satp);
    80002ae0:	577d                	li	a4,-1
    80002ae2:	177e                	slli	a4,a4,0x3f
    80002ae4:	8dd9                	or	a1,a1,a4
    80002ae6:	02000537          	lui	a0,0x2000
    80002aea:	157d                	addi	a0,a0,-1
    80002aec:	0536                	slli	a0,a0,0xd
    80002aee:	9782                	jalr	a5
}
    80002af0:	60a2                	ld	ra,8(sp)
    80002af2:	6402                	ld	s0,0(sp)
    80002af4:	0141                	addi	sp,sp,16
    80002af6:	8082                	ret

0000000080002af8 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002af8:	1101                	addi	sp,sp,-32
    80002afa:	ec06                	sd	ra,24(sp)
    80002afc:	e822                	sd	s0,16(sp)
    80002afe:	e426                	sd	s1,8(sp)
    80002b00:	1000                	addi	s0,sp,32
  acquire(&tickslock);
    80002b02:	00016497          	auipc	s1,0x16
    80002b06:	8e648493          	addi	s1,s1,-1818 # 800183e8 <tickslock>
    80002b0a:	8526                	mv	a0,s1
    80002b0c:	ffffe097          	auipc	ra,0xffffe
    80002b10:	290080e7          	jalr	656(ra) # 80000d9c <acquire>
  ticks++;
    80002b14:	00006517          	auipc	a0,0x6
    80002b18:	50c50513          	addi	a0,a0,1292 # 80009020 <ticks>
    80002b1c:	411c                	lw	a5,0(a0)
    80002b1e:	2785                	addiw	a5,a5,1
    80002b20:	c11c                	sw	a5,0(a0)
  wakeup(&ticks);
    80002b22:	00000097          	auipc	ra,0x0
    80002b26:	c58080e7          	jalr	-936(ra) # 8000277a <wakeup>
  release(&tickslock);
    80002b2a:	8526                	mv	a0,s1
    80002b2c:	ffffe097          	auipc	ra,0xffffe
    80002b30:	340080e7          	jalr	832(ra) # 80000e6c <release>
}
    80002b34:	60e2                	ld	ra,24(sp)
    80002b36:	6442                	ld	s0,16(sp)
    80002b38:	64a2                	ld	s1,8(sp)
    80002b3a:	6105                	addi	sp,sp,32
    80002b3c:	8082                	ret

0000000080002b3e <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80002b3e:	1101                	addi	sp,sp,-32
    80002b40:	ec06                	sd	ra,24(sp)
    80002b42:	e822                	sd	s0,16(sp)
    80002b44:	e426                	sd	s1,8(sp)
    80002b46:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002b48:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if((scause & 0x8000000000000000L) &&
    80002b4c:	00074d63          	bltz	a4,80002b66 <devintr+0x28>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000001L){
    80002b50:	57fd                	li	a5,-1
    80002b52:	17fe                	slli	a5,a5,0x3f
    80002b54:	0785                	addi	a5,a5,1
    // the SSIP bit in sip.
    w_sip(r_sip() & ~2);

    return 2;
  } else {
    return 0;
    80002b56:	4501                	li	a0,0
  } else if(scause == 0x8000000000000001L){
    80002b58:	06f70363          	beq	a4,a5,80002bbe <devintr+0x80>
  }
}
    80002b5c:	60e2                	ld	ra,24(sp)
    80002b5e:	6442                	ld	s0,16(sp)
    80002b60:	64a2                	ld	s1,8(sp)
    80002b62:	6105                	addi	sp,sp,32
    80002b64:	8082                	ret
     (scause & 0xff) == 9){
    80002b66:	0ff77793          	andi	a5,a4,255
  if((scause & 0x8000000000000000L) &&
    80002b6a:	46a5                	li	a3,9
    80002b6c:	fed792e3          	bne	a5,a3,80002b50 <devintr+0x12>
    int irq = plic_claim();
    80002b70:	00003097          	auipc	ra,0x3
    80002b74:	6e8080e7          	jalr	1768(ra) # 80006258 <plic_claim>
    80002b78:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    80002b7a:	47a9                	li	a5,10
    80002b7c:	02f50763          	beq	a0,a5,80002baa <devintr+0x6c>
    } else if(irq == VIRTIO0_IRQ){
    80002b80:	4785                	li	a5,1
    80002b82:	02f50963          	beq	a0,a5,80002bb4 <devintr+0x76>
    return 1;
    80002b86:	4505                	li	a0,1
    } else if(irq){
    80002b88:	d8f1                	beqz	s1,80002b5c <devintr+0x1e>
      printf("unexpected interrupt irq=%d\n", irq);
    80002b8a:	85a6                	mv	a1,s1
    80002b8c:	00005517          	auipc	a0,0x5
    80002b90:	7ec50513          	addi	a0,a0,2028 # 80008378 <states.1712+0x30>
    80002b94:	ffffe097          	auipc	ra,0xffffe
    80002b98:	a06080e7          	jalr	-1530(ra) # 8000059a <printf>
      plic_complete(irq);
    80002b9c:	8526                	mv	a0,s1
    80002b9e:	00003097          	auipc	ra,0x3
    80002ba2:	6de080e7          	jalr	1758(ra) # 8000627c <plic_complete>
    return 1;
    80002ba6:	4505                	li	a0,1
    80002ba8:	bf55                	j	80002b5c <devintr+0x1e>
      uartintr();
    80002baa:	ffffe097          	auipc	ra,0xffffe
    80002bae:	e32080e7          	jalr	-462(ra) # 800009dc <uartintr>
    80002bb2:	b7ed                	j	80002b9c <devintr+0x5e>
      virtio_disk_intr();
    80002bb4:	00004097          	auipc	ra,0x4
    80002bb8:	ba8080e7          	jalr	-1112(ra) # 8000675c <virtio_disk_intr>
    80002bbc:	b7c5                	j	80002b9c <devintr+0x5e>
    if(cpuid() == 0){
    80002bbe:	fffff097          	auipc	ra,0xfffff
    80002bc2:	1fa080e7          	jalr	506(ra) # 80001db8 <cpuid>
    80002bc6:	c901                	beqz	a0,80002bd6 <devintr+0x98>
  asm volatile("csrr %0, sip" : "=r" (x) );
    80002bc8:	144027f3          	csrr	a5,sip
    w_sip(r_sip() & ~2);
    80002bcc:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sip, %0" : : "r" (x));
    80002bce:	14479073          	csrw	sip,a5
    return 2;
    80002bd2:	4509                	li	a0,2
    80002bd4:	b761                	j	80002b5c <devintr+0x1e>
      clockintr();
    80002bd6:	00000097          	auipc	ra,0x0
    80002bda:	f22080e7          	jalr	-222(ra) # 80002af8 <clockintr>
    80002bde:	b7ed                	j	80002bc8 <devintr+0x8a>

0000000080002be0 <usertrap>:
{
    80002be0:	1101                	addi	sp,sp,-32
    80002be2:	ec06                	sd	ra,24(sp)
    80002be4:	e822                	sd	s0,16(sp)
    80002be6:	e426                	sd	s1,8(sp)
    80002be8:	e04a                	sd	s2,0(sp)
    80002bea:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002bec:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    80002bf0:	1007f793          	andi	a5,a5,256
    80002bf4:	e3ad                	bnez	a5,80002c56 <usertrap+0x76>
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002bf6:	00003797          	auipc	a5,0x3
    80002bfa:	55a78793          	addi	a5,a5,1370 # 80006150 <kernelvec>
    80002bfe:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80002c02:	fffff097          	auipc	ra,0xfffff
    80002c06:	1e2080e7          	jalr	482(ra) # 80001de4 <myproc>
    80002c0a:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80002c0c:	713c                	ld	a5,96(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002c0e:	14102773          	csrr	a4,sepc
    80002c12:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002c14:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    80002c18:	47a1                	li	a5,8
    80002c1a:	04f71c63          	bne	a4,a5,80002c72 <usertrap+0x92>
    if(p->killed)
    80002c1e:	5d1c                	lw	a5,56(a0)
    80002c20:	e3b9                	bnez	a5,80002c66 <usertrap+0x86>
    p->trapframe->epc += 4;
    80002c22:	70b8                	ld	a4,96(s1)
    80002c24:	6f1c                	ld	a5,24(a4)
    80002c26:	0791                	addi	a5,a5,4
    80002c28:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002c2a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002c2e:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002c32:	10079073          	csrw	sstatus,a5
    syscall();
    80002c36:	00000097          	auipc	ra,0x0
    80002c3a:	2e0080e7          	jalr	736(ra) # 80002f16 <syscall>
  if(p->killed)
    80002c3e:	5c9c                	lw	a5,56(s1)
    80002c40:	ebc1                	bnez	a5,80002cd0 <usertrap+0xf0>
  usertrapret();
    80002c42:	00000097          	auipc	ra,0x0
    80002c46:	e18080e7          	jalr	-488(ra) # 80002a5a <usertrapret>
}
    80002c4a:	60e2                	ld	ra,24(sp)
    80002c4c:	6442                	ld	s0,16(sp)
    80002c4e:	64a2                	ld	s1,8(sp)
    80002c50:	6902                	ld	s2,0(sp)
    80002c52:	6105                	addi	sp,sp,32
    80002c54:	8082                	ret
    panic("usertrap: not from user mode");
    80002c56:	00005517          	auipc	a0,0x5
    80002c5a:	74250513          	addi	a0,a0,1858 # 80008398 <states.1712+0x50>
    80002c5e:	ffffe097          	auipc	ra,0xffffe
    80002c62:	8f2080e7          	jalr	-1806(ra) # 80000550 <panic>
      exit(-1);
    80002c66:	557d                	li	a0,-1
    80002c68:	00000097          	auipc	ra,0x0
    80002c6c:	846080e7          	jalr	-1978(ra) # 800024ae <exit>
    80002c70:	bf4d                	j	80002c22 <usertrap+0x42>
  } else if((which_dev = devintr()) != 0){
    80002c72:	00000097          	auipc	ra,0x0
    80002c76:	ecc080e7          	jalr	-308(ra) # 80002b3e <devintr>
    80002c7a:	892a                	mv	s2,a0
    80002c7c:	c501                	beqz	a0,80002c84 <usertrap+0xa4>
  if(p->killed)
    80002c7e:	5c9c                	lw	a5,56(s1)
    80002c80:	c3a1                	beqz	a5,80002cc0 <usertrap+0xe0>
    80002c82:	a815                	j	80002cb6 <usertrap+0xd6>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002c84:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause %p pid=%d\n", r_scause(), p->pid);
    80002c88:	40b0                	lw	a2,64(s1)
    80002c8a:	00005517          	auipc	a0,0x5
    80002c8e:	72e50513          	addi	a0,a0,1838 # 800083b8 <states.1712+0x70>
    80002c92:	ffffe097          	auipc	ra,0xffffe
    80002c96:	908080e7          	jalr	-1784(ra) # 8000059a <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002c9a:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002c9e:	14302673          	csrr	a2,stval
    printf("            sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002ca2:	00005517          	auipc	a0,0x5
    80002ca6:	74650513          	addi	a0,a0,1862 # 800083e8 <states.1712+0xa0>
    80002caa:	ffffe097          	auipc	ra,0xffffe
    80002cae:	8f0080e7          	jalr	-1808(ra) # 8000059a <printf>
    p->killed = 1;
    80002cb2:	4785                	li	a5,1
    80002cb4:	dc9c                	sw	a5,56(s1)
    exit(-1);
    80002cb6:	557d                	li	a0,-1
    80002cb8:	fffff097          	auipc	ra,0xfffff
    80002cbc:	7f6080e7          	jalr	2038(ra) # 800024ae <exit>
  if(which_dev == 2)
    80002cc0:	4789                	li	a5,2
    80002cc2:	f8f910e3          	bne	s2,a5,80002c42 <usertrap+0x62>
    yield();
    80002cc6:	00000097          	auipc	ra,0x0
    80002cca:	8f2080e7          	jalr	-1806(ra) # 800025b8 <yield>
    80002cce:	bf95                	j	80002c42 <usertrap+0x62>
  int which_dev = 0;
    80002cd0:	4901                	li	s2,0
    80002cd2:	b7d5                	j	80002cb6 <usertrap+0xd6>

0000000080002cd4 <kerneltrap>:
{
    80002cd4:	7179                	addi	sp,sp,-48
    80002cd6:	f406                	sd	ra,40(sp)
    80002cd8:	f022                	sd	s0,32(sp)
    80002cda:	ec26                	sd	s1,24(sp)
    80002cdc:	e84a                	sd	s2,16(sp)
    80002cde:	e44e                	sd	s3,8(sp)
    80002ce0:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002ce2:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002ce6:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002cea:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    80002cee:	1004f793          	andi	a5,s1,256
    80002cf2:	cb85                	beqz	a5,80002d22 <kerneltrap+0x4e>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002cf4:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002cf8:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    80002cfa:	ef85                	bnez	a5,80002d32 <kerneltrap+0x5e>
  if((which_dev = devintr()) == 0){
    80002cfc:	00000097          	auipc	ra,0x0
    80002d00:	e42080e7          	jalr	-446(ra) # 80002b3e <devintr>
    80002d04:	cd1d                	beqz	a0,80002d42 <kerneltrap+0x6e>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002d06:	4789                	li	a5,2
    80002d08:	06f50a63          	beq	a0,a5,80002d7c <kerneltrap+0xa8>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002d0c:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002d10:	10049073          	csrw	sstatus,s1
}
    80002d14:	70a2                	ld	ra,40(sp)
    80002d16:	7402                	ld	s0,32(sp)
    80002d18:	64e2                	ld	s1,24(sp)
    80002d1a:	6942                	ld	s2,16(sp)
    80002d1c:	69a2                	ld	s3,8(sp)
    80002d1e:	6145                	addi	sp,sp,48
    80002d20:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002d22:	00005517          	auipc	a0,0x5
    80002d26:	6e650513          	addi	a0,a0,1766 # 80008408 <states.1712+0xc0>
    80002d2a:	ffffe097          	auipc	ra,0xffffe
    80002d2e:	826080e7          	jalr	-2010(ra) # 80000550 <panic>
    panic("kerneltrap: interrupts enabled");
    80002d32:	00005517          	auipc	a0,0x5
    80002d36:	6fe50513          	addi	a0,a0,1790 # 80008430 <states.1712+0xe8>
    80002d3a:	ffffe097          	auipc	ra,0xffffe
    80002d3e:	816080e7          	jalr	-2026(ra) # 80000550 <panic>
    printf("scause %p\n", scause);
    80002d42:	85ce                	mv	a1,s3
    80002d44:	00005517          	auipc	a0,0x5
    80002d48:	70c50513          	addi	a0,a0,1804 # 80008450 <states.1712+0x108>
    80002d4c:	ffffe097          	auipc	ra,0xffffe
    80002d50:	84e080e7          	jalr	-1970(ra) # 8000059a <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002d54:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002d58:	14302673          	csrr	a2,stval
    printf("sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002d5c:	00005517          	auipc	a0,0x5
    80002d60:	70450513          	addi	a0,a0,1796 # 80008460 <states.1712+0x118>
    80002d64:	ffffe097          	auipc	ra,0xffffe
    80002d68:	836080e7          	jalr	-1994(ra) # 8000059a <printf>
    panic("kerneltrap");
    80002d6c:	00005517          	auipc	a0,0x5
    80002d70:	70c50513          	addi	a0,a0,1804 # 80008478 <states.1712+0x130>
    80002d74:	ffffd097          	auipc	ra,0xffffd
    80002d78:	7dc080e7          	jalr	2012(ra) # 80000550 <panic>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002d7c:	fffff097          	auipc	ra,0xfffff
    80002d80:	068080e7          	jalr	104(ra) # 80001de4 <myproc>
    80002d84:	d541                	beqz	a0,80002d0c <kerneltrap+0x38>
    80002d86:	fffff097          	auipc	ra,0xfffff
    80002d8a:	05e080e7          	jalr	94(ra) # 80001de4 <myproc>
    80002d8e:	5118                	lw	a4,32(a0)
    80002d90:	478d                	li	a5,3
    80002d92:	f6f71de3          	bne	a4,a5,80002d0c <kerneltrap+0x38>
    yield();
    80002d96:	00000097          	auipc	ra,0x0
    80002d9a:	822080e7          	jalr	-2014(ra) # 800025b8 <yield>
    80002d9e:	b7bd                	j	80002d0c <kerneltrap+0x38>

0000000080002da0 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002da0:	1101                	addi	sp,sp,-32
    80002da2:	ec06                	sd	ra,24(sp)
    80002da4:	e822                	sd	s0,16(sp)
    80002da6:	e426                	sd	s1,8(sp)
    80002da8:	1000                	addi	s0,sp,32
    80002daa:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002dac:	fffff097          	auipc	ra,0xfffff
    80002db0:	038080e7          	jalr	56(ra) # 80001de4 <myproc>
  switch (n) {
    80002db4:	4795                	li	a5,5
    80002db6:	0497e163          	bltu	a5,s1,80002df8 <argraw+0x58>
    80002dba:	048a                	slli	s1,s1,0x2
    80002dbc:	00005717          	auipc	a4,0x5
    80002dc0:	6f470713          	addi	a4,a4,1780 # 800084b0 <states.1712+0x168>
    80002dc4:	94ba                	add	s1,s1,a4
    80002dc6:	409c                	lw	a5,0(s1)
    80002dc8:	97ba                	add	a5,a5,a4
    80002dca:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002dcc:	713c                	ld	a5,96(a0)
    80002dce:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002dd0:	60e2                	ld	ra,24(sp)
    80002dd2:	6442                	ld	s0,16(sp)
    80002dd4:	64a2                	ld	s1,8(sp)
    80002dd6:	6105                	addi	sp,sp,32
    80002dd8:	8082                	ret
    return p->trapframe->a1;
    80002dda:	713c                	ld	a5,96(a0)
    80002ddc:	7fa8                	ld	a0,120(a5)
    80002dde:	bfcd                	j	80002dd0 <argraw+0x30>
    return p->trapframe->a2;
    80002de0:	713c                	ld	a5,96(a0)
    80002de2:	63c8                	ld	a0,128(a5)
    80002de4:	b7f5                	j	80002dd0 <argraw+0x30>
    return p->trapframe->a3;
    80002de6:	713c                	ld	a5,96(a0)
    80002de8:	67c8                	ld	a0,136(a5)
    80002dea:	b7dd                	j	80002dd0 <argraw+0x30>
    return p->trapframe->a4;
    80002dec:	713c                	ld	a5,96(a0)
    80002dee:	6bc8                	ld	a0,144(a5)
    80002df0:	b7c5                	j	80002dd0 <argraw+0x30>
    return p->trapframe->a5;
    80002df2:	713c                	ld	a5,96(a0)
    80002df4:	6fc8                	ld	a0,152(a5)
    80002df6:	bfe9                	j	80002dd0 <argraw+0x30>
  panic("argraw");
    80002df8:	00005517          	auipc	a0,0x5
    80002dfc:	69050513          	addi	a0,a0,1680 # 80008488 <states.1712+0x140>
    80002e00:	ffffd097          	auipc	ra,0xffffd
    80002e04:	750080e7          	jalr	1872(ra) # 80000550 <panic>

0000000080002e08 <fetchaddr>:
{
    80002e08:	1101                	addi	sp,sp,-32
    80002e0a:	ec06                	sd	ra,24(sp)
    80002e0c:	e822                	sd	s0,16(sp)
    80002e0e:	e426                	sd	s1,8(sp)
    80002e10:	e04a                	sd	s2,0(sp)
    80002e12:	1000                	addi	s0,sp,32
    80002e14:	84aa                	mv	s1,a0
    80002e16:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002e18:	fffff097          	auipc	ra,0xfffff
    80002e1c:	fcc080e7          	jalr	-52(ra) # 80001de4 <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz)
    80002e20:	693c                	ld	a5,80(a0)
    80002e22:	02f4f863          	bgeu	s1,a5,80002e52 <fetchaddr+0x4a>
    80002e26:	00848713          	addi	a4,s1,8
    80002e2a:	02e7e663          	bltu	a5,a4,80002e56 <fetchaddr+0x4e>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002e2e:	46a1                	li	a3,8
    80002e30:	8626                	mv	a2,s1
    80002e32:	85ca                	mv	a1,s2
    80002e34:	6d28                	ld	a0,88(a0)
    80002e36:	fffff097          	auipc	ra,0xfffff
    80002e3a:	d2e080e7          	jalr	-722(ra) # 80001b64 <copyin>
    80002e3e:	00a03533          	snez	a0,a0
    80002e42:	40a00533          	neg	a0,a0
}
    80002e46:	60e2                	ld	ra,24(sp)
    80002e48:	6442                	ld	s0,16(sp)
    80002e4a:	64a2                	ld	s1,8(sp)
    80002e4c:	6902                	ld	s2,0(sp)
    80002e4e:	6105                	addi	sp,sp,32
    80002e50:	8082                	ret
    return -1;
    80002e52:	557d                	li	a0,-1
    80002e54:	bfcd                	j	80002e46 <fetchaddr+0x3e>
    80002e56:	557d                	li	a0,-1
    80002e58:	b7fd                	j	80002e46 <fetchaddr+0x3e>

0000000080002e5a <fetchstr>:
{
    80002e5a:	7179                	addi	sp,sp,-48
    80002e5c:	f406                	sd	ra,40(sp)
    80002e5e:	f022                	sd	s0,32(sp)
    80002e60:	ec26                	sd	s1,24(sp)
    80002e62:	e84a                	sd	s2,16(sp)
    80002e64:	e44e                	sd	s3,8(sp)
    80002e66:	1800                	addi	s0,sp,48
    80002e68:	892a                	mv	s2,a0
    80002e6a:	84ae                	mv	s1,a1
    80002e6c:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80002e6e:	fffff097          	auipc	ra,0xfffff
    80002e72:	f76080e7          	jalr	-138(ra) # 80001de4 <myproc>
  int err = copyinstr(p->pagetable, buf, addr, max);
    80002e76:	86ce                	mv	a3,s3
    80002e78:	864a                	mv	a2,s2
    80002e7a:	85a6                	mv	a1,s1
    80002e7c:	6d28                	ld	a0,88(a0)
    80002e7e:	fffff097          	auipc	ra,0xfffff
    80002e82:	d72080e7          	jalr	-654(ra) # 80001bf0 <copyinstr>
  if(err < 0)
    80002e86:	00054763          	bltz	a0,80002e94 <fetchstr+0x3a>
  return strlen(buf);
    80002e8a:	8526                	mv	a0,s1
    80002e8c:	ffffe097          	auipc	ra,0xffffe
    80002e90:	478080e7          	jalr	1144(ra) # 80001304 <strlen>
}
    80002e94:	70a2                	ld	ra,40(sp)
    80002e96:	7402                	ld	s0,32(sp)
    80002e98:	64e2                	ld	s1,24(sp)
    80002e9a:	6942                	ld	s2,16(sp)
    80002e9c:	69a2                	ld	s3,8(sp)
    80002e9e:	6145                	addi	sp,sp,48
    80002ea0:	8082                	ret

0000000080002ea2 <argint>:

// Fetch the nth 32-bit system call argument.
int
argint(int n, int *ip)
{
    80002ea2:	1101                	addi	sp,sp,-32
    80002ea4:	ec06                	sd	ra,24(sp)
    80002ea6:	e822                	sd	s0,16(sp)
    80002ea8:	e426                	sd	s1,8(sp)
    80002eaa:	1000                	addi	s0,sp,32
    80002eac:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002eae:	00000097          	auipc	ra,0x0
    80002eb2:	ef2080e7          	jalr	-270(ra) # 80002da0 <argraw>
    80002eb6:	c088                	sw	a0,0(s1)
  return 0;
}
    80002eb8:	4501                	li	a0,0
    80002eba:	60e2                	ld	ra,24(sp)
    80002ebc:	6442                	ld	s0,16(sp)
    80002ebe:	64a2                	ld	s1,8(sp)
    80002ec0:	6105                	addi	sp,sp,32
    80002ec2:	8082                	ret

0000000080002ec4 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
int
argaddr(int n, uint64 *ip)
{
    80002ec4:	1101                	addi	sp,sp,-32
    80002ec6:	ec06                	sd	ra,24(sp)
    80002ec8:	e822                	sd	s0,16(sp)
    80002eca:	e426                	sd	s1,8(sp)
    80002ecc:	1000                	addi	s0,sp,32
    80002ece:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002ed0:	00000097          	auipc	ra,0x0
    80002ed4:	ed0080e7          	jalr	-304(ra) # 80002da0 <argraw>
    80002ed8:	e088                	sd	a0,0(s1)
  return 0;
}
    80002eda:	4501                	li	a0,0
    80002edc:	60e2                	ld	ra,24(sp)
    80002ede:	6442                	ld	s0,16(sp)
    80002ee0:	64a2                	ld	s1,8(sp)
    80002ee2:	6105                	addi	sp,sp,32
    80002ee4:	8082                	ret

0000000080002ee6 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002ee6:	1101                	addi	sp,sp,-32
    80002ee8:	ec06                	sd	ra,24(sp)
    80002eea:	e822                	sd	s0,16(sp)
    80002eec:	e426                	sd	s1,8(sp)
    80002eee:	e04a                	sd	s2,0(sp)
    80002ef0:	1000                	addi	s0,sp,32
    80002ef2:	84ae                	mv	s1,a1
    80002ef4:	8932                	mv	s2,a2
  *ip = argraw(n);
    80002ef6:	00000097          	auipc	ra,0x0
    80002efa:	eaa080e7          	jalr	-342(ra) # 80002da0 <argraw>
  uint64 addr;
  if(argaddr(n, &addr) < 0)
    return -1;
  return fetchstr(addr, buf, max);
    80002efe:	864a                	mv	a2,s2
    80002f00:	85a6                	mv	a1,s1
    80002f02:	00000097          	auipc	ra,0x0
    80002f06:	f58080e7          	jalr	-168(ra) # 80002e5a <fetchstr>
}
    80002f0a:	60e2                	ld	ra,24(sp)
    80002f0c:	6442                	ld	s0,16(sp)
    80002f0e:	64a2                	ld	s1,8(sp)
    80002f10:	6902                	ld	s2,0(sp)
    80002f12:	6105                	addi	sp,sp,32
    80002f14:	8082                	ret

0000000080002f16 <syscall>:
[SYS_close]   sys_close,
};

void
syscall(void)
{
    80002f16:	1101                	addi	sp,sp,-32
    80002f18:	ec06                	sd	ra,24(sp)
    80002f1a:	e822                	sd	s0,16(sp)
    80002f1c:	e426                	sd	s1,8(sp)
    80002f1e:	e04a                	sd	s2,0(sp)
    80002f20:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002f22:	fffff097          	auipc	ra,0xfffff
    80002f26:	ec2080e7          	jalr	-318(ra) # 80001de4 <myproc>
    80002f2a:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002f2c:	06053903          	ld	s2,96(a0)
    80002f30:	0a893783          	ld	a5,168(s2)
    80002f34:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002f38:	37fd                	addiw	a5,a5,-1
    80002f3a:	4751                	li	a4,20
    80002f3c:	00f76f63          	bltu	a4,a5,80002f5a <syscall+0x44>
    80002f40:	00369713          	slli	a4,a3,0x3
    80002f44:	00005797          	auipc	a5,0x5
    80002f48:	58478793          	addi	a5,a5,1412 # 800084c8 <syscalls>
    80002f4c:	97ba                	add	a5,a5,a4
    80002f4e:	639c                	ld	a5,0(a5)
    80002f50:	c789                	beqz	a5,80002f5a <syscall+0x44>
    p->trapframe->a0 = syscalls[num]();
    80002f52:	9782                	jalr	a5
    80002f54:	06a93823          	sd	a0,112(s2)
    80002f58:	a839                	j	80002f76 <syscall+0x60>
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002f5a:	16048613          	addi	a2,s1,352
    80002f5e:	40ac                	lw	a1,64(s1)
    80002f60:	00005517          	auipc	a0,0x5
    80002f64:	53050513          	addi	a0,a0,1328 # 80008490 <states.1712+0x148>
    80002f68:	ffffd097          	auipc	ra,0xffffd
    80002f6c:	632080e7          	jalr	1586(ra) # 8000059a <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002f70:	70bc                	ld	a5,96(s1)
    80002f72:	577d                	li	a4,-1
    80002f74:	fbb8                	sd	a4,112(a5)
  }
}
    80002f76:	60e2                	ld	ra,24(sp)
    80002f78:	6442                	ld	s0,16(sp)
    80002f7a:	64a2                	ld	s1,8(sp)
    80002f7c:	6902                	ld	s2,0(sp)
    80002f7e:	6105                	addi	sp,sp,32
    80002f80:	8082                	ret

0000000080002f82 <sys_exit>:
#include "spinlock.h"
#include "proc.h"

uint64
sys_exit(void)
{
    80002f82:	1101                	addi	sp,sp,-32
    80002f84:	ec06                	sd	ra,24(sp)
    80002f86:	e822                	sd	s0,16(sp)
    80002f88:	1000                	addi	s0,sp,32
  int n;
  if(argint(0, &n) < 0)
    80002f8a:	fec40593          	addi	a1,s0,-20
    80002f8e:	4501                	li	a0,0
    80002f90:	00000097          	auipc	ra,0x0
    80002f94:	f12080e7          	jalr	-238(ra) # 80002ea2 <argint>
    return -1;
    80002f98:	57fd                	li	a5,-1
  if(argint(0, &n) < 0)
    80002f9a:	00054963          	bltz	a0,80002fac <sys_exit+0x2a>
  exit(n);
    80002f9e:	fec42503          	lw	a0,-20(s0)
    80002fa2:	fffff097          	auipc	ra,0xfffff
    80002fa6:	50c080e7          	jalr	1292(ra) # 800024ae <exit>
  return 0;  // not reached
    80002faa:	4781                	li	a5,0
}
    80002fac:	853e                	mv	a0,a5
    80002fae:	60e2                	ld	ra,24(sp)
    80002fb0:	6442                	ld	s0,16(sp)
    80002fb2:	6105                	addi	sp,sp,32
    80002fb4:	8082                	ret

0000000080002fb6 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002fb6:	1141                	addi	sp,sp,-16
    80002fb8:	e406                	sd	ra,8(sp)
    80002fba:	e022                	sd	s0,0(sp)
    80002fbc:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002fbe:	fffff097          	auipc	ra,0xfffff
    80002fc2:	e26080e7          	jalr	-474(ra) # 80001de4 <myproc>
}
    80002fc6:	4128                	lw	a0,64(a0)
    80002fc8:	60a2                	ld	ra,8(sp)
    80002fca:	6402                	ld	s0,0(sp)
    80002fcc:	0141                	addi	sp,sp,16
    80002fce:	8082                	ret

0000000080002fd0 <sys_fork>:

uint64
sys_fork(void)
{
    80002fd0:	1141                	addi	sp,sp,-16
    80002fd2:	e406                	sd	ra,8(sp)
    80002fd4:	e022                	sd	s0,0(sp)
    80002fd6:	0800                	addi	s0,sp,16
  return fork();
    80002fd8:	fffff097          	auipc	ra,0xfffff
    80002fdc:	1cc080e7          	jalr	460(ra) # 800021a4 <fork>
}
    80002fe0:	60a2                	ld	ra,8(sp)
    80002fe2:	6402                	ld	s0,0(sp)
    80002fe4:	0141                	addi	sp,sp,16
    80002fe6:	8082                	ret

0000000080002fe8 <sys_wait>:

uint64
sys_wait(void)
{
    80002fe8:	1101                	addi	sp,sp,-32
    80002fea:	ec06                	sd	ra,24(sp)
    80002fec:	e822                	sd	s0,16(sp)
    80002fee:	1000                	addi	s0,sp,32
  uint64 p;
  if(argaddr(0, &p) < 0)
    80002ff0:	fe840593          	addi	a1,s0,-24
    80002ff4:	4501                	li	a0,0
    80002ff6:	00000097          	auipc	ra,0x0
    80002ffa:	ece080e7          	jalr	-306(ra) # 80002ec4 <argaddr>
    80002ffe:	87aa                	mv	a5,a0
    return -1;
    80003000:	557d                	li	a0,-1
  if(argaddr(0, &p) < 0)
    80003002:	0007c863          	bltz	a5,80003012 <sys_wait+0x2a>
  return wait(p);
    80003006:	fe843503          	ld	a0,-24(s0)
    8000300a:	fffff097          	auipc	ra,0xfffff
    8000300e:	668080e7          	jalr	1640(ra) # 80002672 <wait>
}
    80003012:	60e2                	ld	ra,24(sp)
    80003014:	6442                	ld	s0,16(sp)
    80003016:	6105                	addi	sp,sp,32
    80003018:	8082                	ret

000000008000301a <sys_sbrk>:

uint64
sys_sbrk(void)
{
    8000301a:	7179                	addi	sp,sp,-48
    8000301c:	f406                	sd	ra,40(sp)
    8000301e:	f022                	sd	s0,32(sp)
    80003020:	ec26                	sd	s1,24(sp)
    80003022:	1800                	addi	s0,sp,48
  int addr;
  int n;

  if(argint(0, &n) < 0)
    80003024:	fdc40593          	addi	a1,s0,-36
    80003028:	4501                	li	a0,0
    8000302a:	00000097          	auipc	ra,0x0
    8000302e:	e78080e7          	jalr	-392(ra) # 80002ea2 <argint>
    80003032:	87aa                	mv	a5,a0
    return -1;
    80003034:	557d                	li	a0,-1
  if(argint(0, &n) < 0)
    80003036:	0207c063          	bltz	a5,80003056 <sys_sbrk+0x3c>
  addr = myproc()->sz;
    8000303a:	fffff097          	auipc	ra,0xfffff
    8000303e:	daa080e7          	jalr	-598(ra) # 80001de4 <myproc>
    80003042:	4924                	lw	s1,80(a0)
  if(growproc(n) < 0)
    80003044:	fdc42503          	lw	a0,-36(s0)
    80003048:	fffff097          	auipc	ra,0xfffff
    8000304c:	0e8080e7          	jalr	232(ra) # 80002130 <growproc>
    80003050:	00054863          	bltz	a0,80003060 <sys_sbrk+0x46>
    return -1;
  return addr;
    80003054:	8526                	mv	a0,s1
}
    80003056:	70a2                	ld	ra,40(sp)
    80003058:	7402                	ld	s0,32(sp)
    8000305a:	64e2                	ld	s1,24(sp)
    8000305c:	6145                	addi	sp,sp,48
    8000305e:	8082                	ret
    return -1;
    80003060:	557d                	li	a0,-1
    80003062:	bfd5                	j	80003056 <sys_sbrk+0x3c>

0000000080003064 <sys_sleep>:

uint64
sys_sleep(void)
{
    80003064:	7139                	addi	sp,sp,-64
    80003066:	fc06                	sd	ra,56(sp)
    80003068:	f822                	sd	s0,48(sp)
    8000306a:	f426                	sd	s1,40(sp)
    8000306c:	f04a                	sd	s2,32(sp)
    8000306e:	ec4e                	sd	s3,24(sp)
    80003070:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  if(argint(0, &n) < 0)
    80003072:	fcc40593          	addi	a1,s0,-52
    80003076:	4501                	li	a0,0
    80003078:	00000097          	auipc	ra,0x0
    8000307c:	e2a080e7          	jalr	-470(ra) # 80002ea2 <argint>
    return -1;
    80003080:	57fd                	li	a5,-1
  if(argint(0, &n) < 0)
    80003082:	06054563          	bltz	a0,800030ec <sys_sleep+0x88>
  acquire(&tickslock);
    80003086:	00015517          	auipc	a0,0x15
    8000308a:	36250513          	addi	a0,a0,866 # 800183e8 <tickslock>
    8000308e:	ffffe097          	auipc	ra,0xffffe
    80003092:	d0e080e7          	jalr	-754(ra) # 80000d9c <acquire>
  ticks0 = ticks;
    80003096:	00006917          	auipc	s2,0x6
    8000309a:	f8a92903          	lw	s2,-118(s2) # 80009020 <ticks>
  while(ticks - ticks0 < n){
    8000309e:	fcc42783          	lw	a5,-52(s0)
    800030a2:	cf85                	beqz	a5,800030da <sys_sleep+0x76>
    if(myproc()->killed){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    800030a4:	00015997          	auipc	s3,0x15
    800030a8:	34498993          	addi	s3,s3,836 # 800183e8 <tickslock>
    800030ac:	00006497          	auipc	s1,0x6
    800030b0:	f7448493          	addi	s1,s1,-140 # 80009020 <ticks>
    if(myproc()->killed){
    800030b4:	fffff097          	auipc	ra,0xfffff
    800030b8:	d30080e7          	jalr	-720(ra) # 80001de4 <myproc>
    800030bc:	5d1c                	lw	a5,56(a0)
    800030be:	ef9d                	bnez	a5,800030fc <sys_sleep+0x98>
    sleep(&ticks, &tickslock);
    800030c0:	85ce                	mv	a1,s3
    800030c2:	8526                	mv	a0,s1
    800030c4:	fffff097          	auipc	ra,0xfffff
    800030c8:	530080e7          	jalr	1328(ra) # 800025f4 <sleep>
  while(ticks - ticks0 < n){
    800030cc:	409c                	lw	a5,0(s1)
    800030ce:	412787bb          	subw	a5,a5,s2
    800030d2:	fcc42703          	lw	a4,-52(s0)
    800030d6:	fce7efe3          	bltu	a5,a4,800030b4 <sys_sleep+0x50>
  }
  release(&tickslock);
    800030da:	00015517          	auipc	a0,0x15
    800030de:	30e50513          	addi	a0,a0,782 # 800183e8 <tickslock>
    800030e2:	ffffe097          	auipc	ra,0xffffe
    800030e6:	d8a080e7          	jalr	-630(ra) # 80000e6c <release>
  return 0;
    800030ea:	4781                	li	a5,0
}
    800030ec:	853e                	mv	a0,a5
    800030ee:	70e2                	ld	ra,56(sp)
    800030f0:	7442                	ld	s0,48(sp)
    800030f2:	74a2                	ld	s1,40(sp)
    800030f4:	7902                	ld	s2,32(sp)
    800030f6:	69e2                	ld	s3,24(sp)
    800030f8:	6121                	addi	sp,sp,64
    800030fa:	8082                	ret
      release(&tickslock);
    800030fc:	00015517          	auipc	a0,0x15
    80003100:	2ec50513          	addi	a0,a0,748 # 800183e8 <tickslock>
    80003104:	ffffe097          	auipc	ra,0xffffe
    80003108:	d68080e7          	jalr	-664(ra) # 80000e6c <release>
      return -1;
    8000310c:	57fd                	li	a5,-1
    8000310e:	bff9                	j	800030ec <sys_sleep+0x88>

0000000080003110 <sys_kill>:

uint64
sys_kill(void)
{
    80003110:	1101                	addi	sp,sp,-32
    80003112:	ec06                	sd	ra,24(sp)
    80003114:	e822                	sd	s0,16(sp)
    80003116:	1000                	addi	s0,sp,32
  int pid;

  if(argint(0, &pid) < 0)
    80003118:	fec40593          	addi	a1,s0,-20
    8000311c:	4501                	li	a0,0
    8000311e:	00000097          	auipc	ra,0x0
    80003122:	d84080e7          	jalr	-636(ra) # 80002ea2 <argint>
    80003126:	87aa                	mv	a5,a0
    return -1;
    80003128:	557d                	li	a0,-1
  if(argint(0, &pid) < 0)
    8000312a:	0007c863          	bltz	a5,8000313a <sys_kill+0x2a>
  return kill(pid);
    8000312e:	fec42503          	lw	a0,-20(s0)
    80003132:	fffff097          	auipc	ra,0xfffff
    80003136:	6b2080e7          	jalr	1714(ra) # 800027e4 <kill>
}
    8000313a:	60e2                	ld	ra,24(sp)
    8000313c:	6442                	ld	s0,16(sp)
    8000313e:	6105                	addi	sp,sp,32
    80003140:	8082                	ret

0000000080003142 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80003142:	1101                	addi	sp,sp,-32
    80003144:	ec06                	sd	ra,24(sp)
    80003146:	e822                	sd	s0,16(sp)
    80003148:	e426                	sd	s1,8(sp)
    8000314a:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    8000314c:	00015517          	auipc	a0,0x15
    80003150:	29c50513          	addi	a0,a0,668 # 800183e8 <tickslock>
    80003154:	ffffe097          	auipc	ra,0xffffe
    80003158:	c48080e7          	jalr	-952(ra) # 80000d9c <acquire>
  xticks = ticks;
    8000315c:	00006497          	auipc	s1,0x6
    80003160:	ec44a483          	lw	s1,-316(s1) # 80009020 <ticks>
  release(&tickslock);
    80003164:	00015517          	auipc	a0,0x15
    80003168:	28450513          	addi	a0,a0,644 # 800183e8 <tickslock>
    8000316c:	ffffe097          	auipc	ra,0xffffe
    80003170:	d00080e7          	jalr	-768(ra) # 80000e6c <release>
  return xticks;
}
    80003174:	02049513          	slli	a0,s1,0x20
    80003178:	9101                	srli	a0,a0,0x20
    8000317a:	60e2                	ld	ra,24(sp)
    8000317c:	6442                	ld	s0,16(sp)
    8000317e:	64a2                	ld	s1,8(sp)
    80003180:	6105                	addi	sp,sp,32
    80003182:	8082                	ret

0000000080003184 <binit>:
} bcache;


void
binit(void)
{
    80003184:	7179                	addi	sp,sp,-48
    80003186:	f406                	sd	ra,40(sp)
    80003188:	f022                	sd	s0,32(sp)
    8000318a:	ec26                	sd	s1,24(sp)
    8000318c:	e84a                	sd	s2,16(sp)
    8000318e:	e44e                	sd	s3,8(sp)
    80003190:	e052                	sd	s4,0(sp)
    80003192:	1800                	addi	s0,sp,48
  int i;
  struct buf *b;

  bcache.size = 0;  // lab8-2
    80003194:	00015917          	auipc	s2,0x15
    80003198:	27490913          	addi	s2,s2,628 # 80018408 <bcache>
    8000319c:	0001d797          	auipc	a5,0x1d
    800031a0:	5c07a623          	sw	zero,1484(a5) # 80020768 <bcache+0x8360>
  initlock(&bcache.lock, "bcache");
    800031a4:	00005597          	auipc	a1,0x5
    800031a8:	f6458593          	addi	a1,a1,-156 # 80008108 <digits+0xc8>
    800031ac:	854a                	mv	a0,s2
    800031ae:	ffffe097          	auipc	ra,0xffffe
    800031b2:	d6a080e7          	jalr	-662(ra) # 80000f18 <initlock>
  initlock(&bcache.hashlock, "bcache_hash");    // init hash lock - lab8-2
    800031b6:	00005597          	auipc	a1,0x5
    800031ba:	3c258593          	addi	a1,a1,962 # 80008578 <syscalls+0xb0>
    800031be:	00021517          	auipc	a0,0x21
    800031c2:	03250513          	addi	a0,a0,50 # 800241f0 <bcache+0xbde8>
    800031c6:	ffffe097          	auipc	ra,0xffffe
    800031ca:	d52080e7          	jalr	-686(ra) # 80000f18 <initlock>
  // init all buckets' locks  - lab8-2
  for(i = 0; i < NBUCKET; ++i) {
    800031ce:	00021497          	auipc	s1,0x21
    800031d2:	e8248493          	addi	s1,s1,-382 # 80024050 <bcache+0xbc48>
    800031d6:	00021a17          	auipc	s4,0x21
    800031da:	01aa0a13          	addi	s4,s4,26 # 800241f0 <bcache+0xbde8>
    initlock(&bcache.locks[i], "bcache_bucket");
    800031de:	00005997          	auipc	s3,0x5
    800031e2:	3aa98993          	addi	s3,s3,938 # 80008588 <syscalls+0xc0>
    800031e6:	85ce                	mv	a1,s3
    800031e8:	8526                	mv	a0,s1
    800031ea:	ffffe097          	auipc	ra,0xffffe
    800031ee:	d2e080e7          	jalr	-722(ra) # 80000f18 <initlock>
  for(i = 0; i < NBUCKET; ++i) {
    800031f2:	02048493          	addi	s1,s1,32
    800031f6:	ff4498e3          	bne	s1,s4,800031e6 <binit+0x62>
    800031fa:	00015497          	auipc	s1,0x15
    800031fe:	23e48493          	addi	s1,s1,574 # 80018438 <bcache+0x30>
    80003202:	67a1                	lui	a5,0x8
    80003204:	37078793          	addi	a5,a5,880 # 8370 <_entry-0x7fff7c90>
    80003208:	993e                	add	s2,s2,a5
//  bcache.head.next = &bcache.head;
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
// lab8-2
//    b->next = bcache.head.next;
//    b->prev = &bcache.head;
    initsleeplock(&b->lock, "buffer");
    8000320a:	00005997          	auipc	s3,0x5
    8000320e:	38e98993          	addi	s3,s3,910 # 80008598 <syscalls+0xd0>
    80003212:	85ce                	mv	a1,s3
    80003214:	8526                	mv	a0,s1
    80003216:	00001097          	auipc	ra,0x1
    8000321a:	6be080e7          	jalr	1726(ra) # 800048d4 <initsleeplock>
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    8000321e:	46048493          	addi	s1,s1,1120
    80003222:	ff2498e3          	bne	s1,s2,80003212 <binit+0x8e>
//    bcache.head.next->prev = b;
//    bcache.head.next = b;
  }
}
    80003226:	70a2                	ld	ra,40(sp)
    80003228:	7402                	ld	s0,32(sp)
    8000322a:	64e2                	ld	s1,24(sp)
    8000322c:	6942                	ld	s2,16(sp)
    8000322e:	69a2                	ld	s3,8(sp)
    80003230:	6a02                	ld	s4,0(sp)
    80003232:	6145                	addi	sp,sp,48
    80003234:	8082                	ret

0000000080003236 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80003236:	7119                	addi	sp,sp,-128
    80003238:	fc86                	sd	ra,120(sp)
    8000323a:	f8a2                	sd	s0,112(sp)
    8000323c:	f4a6                	sd	s1,104(sp)
    8000323e:	f0ca                	sd	s2,96(sp)
    80003240:	ecce                	sd	s3,88(sp)
    80003242:	e8d2                	sd	s4,80(sp)
    80003244:	e4d6                	sd	s5,72(sp)
    80003246:	e0da                	sd	s6,64(sp)
    80003248:	fc5e                	sd	s7,56(sp)
    8000324a:	f862                	sd	s8,48(sp)
    8000324c:	f466                	sd	s9,40(sp)
    8000324e:	f06a                	sd	s10,32(sp)
    80003250:	ec6e                	sd	s11,24(sp)
    80003252:	0100                	addi	s0,sp,128
    80003254:	8baa                	mv	s7,a0
    80003256:	8b2e                	mv	s6,a1
  int idx = HASH(blockno);
    80003258:	4a35                	li	s4,13
    8000325a:	0345fa3b          	remuw	s4,a1,s4
    8000325e:	000a0d1b          	sext.w	s10,s4
    80003262:	8a6a                	mv	s4,s10
  acquire(&bcache.locks[idx]);  // lab8-2
    80003264:	5e2d0993          	addi	s3,s10,1506
    80003268:	0996                	slli	s3,s3,0x5
    8000326a:	09a1                	addi	s3,s3,8
    8000326c:	00015497          	auipc	s1,0x15
    80003270:	19c48493          	addi	s1,s1,412 # 80018408 <bcache>
    80003274:	99a6                	add	s3,s3,s1
    80003276:	854e                	mv	a0,s3
    80003278:	ffffe097          	auipc	ra,0xffffe
    8000327c:	b24080e7          	jalr	-1244(ra) # 80000d9c <acquire>
  for(b = bcache.buckets[idx].next; b; b = b->next){
    80003280:	46000793          	li	a5,1120
    80003284:	02fd07b3          	mul	a5,s10,a5
    80003288:	94be                	add	s1,s1,a5
    8000328a:	67a1                	lui	a5,0x8
    8000328c:	94be                	add	s1,s1,a5
    8000328e:	3b84b483          	ld	s1,952(s1)
    80003292:	ecb9                	bnez	s1,800032f0 <bread+0xba>
  acquire(&bcache.lock);
    80003294:	00015517          	auipc	a0,0x15
    80003298:	17450513          	addi	a0,a0,372 # 80018408 <bcache>
    8000329c:	ffffe097          	auipc	ra,0xffffe
    800032a0:	b00080e7          	jalr	-1280(ra) # 80000d9c <acquire>
  if(bcache.size < NBUF) {
    800032a4:	0001d517          	auipc	a0,0x1d
    800032a8:	4c452503          	lw	a0,1220(a0) # 80020768 <bcache+0x8360>
    800032ac:	47f5                	li	a5,29
    800032ae:	06a7d663          	bge	a5,a0,8000331a <bread+0xe4>
  release(&bcache.lock);
    800032b2:	00015517          	auipc	a0,0x15
    800032b6:	15650513          	addi	a0,a0,342 # 80018408 <bcache>
    800032ba:	ffffe097          	auipc	ra,0xffffe
    800032be:	bb2080e7          	jalr	-1102(ra) # 80000e6c <release>
  release(&bcache.locks[idx]);
    800032c2:	854e                	mv	a0,s3
    800032c4:	ffffe097          	auipc	ra,0xffffe
    800032c8:	ba8080e7          	jalr	-1112(ra) # 80000e6c <release>
  acquire(&bcache.hashlock);
    800032cc:	00021517          	auipc	a0,0x21
    800032d0:	f2450513          	addi	a0,a0,-220 # 800241f0 <bcache+0xbde8>
    800032d4:	ffffe097          	auipc	ra,0xffffe
    800032d8:	ac8080e7          	jalr	-1336(ra) # 80000d9c <acquire>
  int idx = HASH(blockno);
    800032dc:	8ad2                	mv	s5,s4
  acquire(&bcache.hashlock);
    800032de:	4cb5                	li	s9,13
      acquire(&bcache.locks[idx]);
    800032e0:	00015c17          	auipc	s8,0x15
    800032e4:	128c0c13          	addi	s8,s8,296 # 80018408 <bcache>
      for(pre = &bcache.buckets[idx], b = pre->next; b; pre = b, b = b->next) {
    800032e8:	6da1                	lui	s11,0x8
    800032ea:	aa35                	j	80003426 <bread+0x1f0>
  for(b = bcache.buckets[idx].next; b; b = b->next){
    800032ec:	68a4                	ld	s1,80(s1)
    800032ee:	d0dd                	beqz	s1,80003294 <bread+0x5e>
    if(b->dev == dev && b->blockno == blockno){
    800032f0:	449c                	lw	a5,8(s1)
    800032f2:	ff779de3          	bne	a5,s7,800032ec <bread+0xb6>
    800032f6:	44dc                	lw	a5,12(s1)
    800032f8:	ff679ae3          	bne	a5,s6,800032ec <bread+0xb6>
      b->refcnt++;
    800032fc:	44bc                	lw	a5,72(s1)
    800032fe:	2785                	addiw	a5,a5,1
    80003300:	c4bc                	sw	a5,72(s1)
      release(&bcache.locks[idx]);  // lab8-2
    80003302:	854e                	mv	a0,s3
    80003304:	ffffe097          	auipc	ra,0xffffe
    80003308:	b68080e7          	jalr	-1176(ra) # 80000e6c <release>
      acquiresleep(&b->lock);
    8000330c:	01048513          	addi	a0,s1,16
    80003310:	00001097          	auipc	ra,0x1
    80003314:	5fe080e7          	jalr	1534(ra) # 8000490e <acquiresleep>
      return b;
    80003318:	a0bd                	j	80003386 <bread+0x150>
    b = &bcache.buf[bcache.size++];
    8000331a:	00015c17          	auipc	s8,0x15
    8000331e:	0eec0c13          	addi	s8,s8,238 # 80018408 <bcache>
    80003322:	0015079b          	addiw	a5,a0,1
    80003326:	0001d717          	auipc	a4,0x1d
    8000332a:	44f72123          	sw	a5,1090(a4) # 80020768 <bcache+0x8360>
    8000332e:	46000a93          	li	s5,1120
    80003332:	03550933          	mul	s2,a0,s5
    80003336:	02090493          	addi	s1,s2,32
    8000333a:	94e2                	add	s1,s1,s8
    release(&bcache.lock);
    8000333c:	8562                	mv	a0,s8
    8000333e:	ffffe097          	auipc	ra,0xffffe
    80003342:	b2e080e7          	jalr	-1234(ra) # 80000e6c <release>
    b->dev = dev;
    80003346:	012c07b3          	add	a5,s8,s2
    8000334a:	0377a423          	sw	s7,40(a5) # 8028 <_entry-0x7fff7fd8>
    b->blockno = blockno;
    8000334e:	0367a623          	sw	s6,44(a5)
    b->valid = 0;
    80003352:	0207a023          	sw	zero,32(a5)
    b->refcnt = 1;
    80003356:	4705                	li	a4,1
    80003358:	d7b8                	sw	a4,104(a5)
    b->next = bcache.buckets[idx].next;
    8000335a:	035a0a33          	mul	s4,s4,s5
    8000335e:	9a62                	add	s4,s4,s8
    80003360:	6aa1                	lui	s5,0x8
    80003362:	9a56                	add	s4,s4,s5
    80003364:	3b8a3703          	ld	a4,952(s4)
    80003368:	fbb8                	sd	a4,112(a5)
    bcache.buckets[idx].next = b;
    8000336a:	3a9a3c23          	sd	s1,952(s4)
    release(&bcache.locks[idx]);
    8000336e:	854e                	mv	a0,s3
    80003370:	ffffe097          	auipc	ra,0xffffe
    80003374:	afc080e7          	jalr	-1284(ra) # 80000e6c <release>
    acquiresleep(&b->lock);
    80003378:	03090513          	addi	a0,s2,48
    8000337c:	9562                	add	a0,a0,s8
    8000337e:	00001097          	auipc	ra,0x1
    80003382:	590080e7          	jalr	1424(ra) # 8000490e <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80003386:	409c                	lw	a5,0(s1)
    80003388:	16078e63          	beqz	a5,80003504 <bread+0x2ce>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    8000338c:	8526                	mv	a0,s1
    8000338e:	70e6                	ld	ra,120(sp)
    80003390:	7446                	ld	s0,112(sp)
    80003392:	74a6                	ld	s1,104(sp)
    80003394:	7906                	ld	s2,96(sp)
    80003396:	69e6                	ld	s3,88(sp)
    80003398:	6a46                	ld	s4,80(sp)
    8000339a:	6aa6                	ld	s5,72(sp)
    8000339c:	6b06                	ld	s6,64(sp)
    8000339e:	7be2                	ld	s7,56(sp)
    800033a0:	7c42                	ld	s8,48(sp)
    800033a2:	7ca2                	ld	s9,40(sp)
    800033a4:	7d02                	ld	s10,32(sp)
    800033a6:	6de2                	ld	s11,24(sp)
    800033a8:	6109                	addi	sp,sp,128
    800033aa:	8082                	ret
          if(idx == HASH(blockno) && b->dev == dev && b->blockno == blockno){
    800033ac:	449c                	lw	a5,8(s1)
    800033ae:	05779263          	bne	a5,s7,800033f2 <bread+0x1bc>
    800033b2:	44dc                	lw	a5,12(s1)
    800033b4:	03679f63          	bne	a5,s6,800033f2 <bread+0x1bc>
              b->refcnt++;
    800033b8:	44bc                	lw	a5,72(s1)
    800033ba:	2785                	addiw	a5,a5,1
    800033bc:	c4bc                	sw	a5,72(s1)
              release(&bcache.locks[idx]);
    800033be:	854a                	mv	a0,s2
    800033c0:	ffffe097          	auipc	ra,0xffffe
    800033c4:	aac080e7          	jalr	-1364(ra) # 80000e6c <release>
              release(&bcache.hashlock);
    800033c8:	00021517          	auipc	a0,0x21
    800033cc:	e2850513          	addi	a0,a0,-472 # 800241f0 <bcache+0xbde8>
    800033d0:	ffffe097          	auipc	ra,0xffffe
    800033d4:	a9c080e7          	jalr	-1380(ra) # 80000e6c <release>
              acquiresleep(&b->lock);
    800033d8:	01048513          	addi	a0,s1,16
    800033dc:	00001097          	auipc	ra,0x1
    800033e0:	532080e7          	jalr	1330(ra) # 8000490e <acquiresleep>
              return b;
    800033e4:	b74d                	j	80003386 <bread+0x150>
      for(pre = &bcache.buckets[idx], b = pre->next; b; pre = b, b = b->next) {
    800033e6:	68bc                	ld	a5,80(s1)
    800033e8:	c395                	beqz	a5,8000340c <bread+0x1d6>
  acquire(&bcache.hashlock);
    800033ea:	8726                	mv	a4,s1
    800033ec:	84be                	mv	s1,a5
          if(idx == HASH(blockno) && b->dev == dev && b->blockno == blockno){
    800033ee:	faad0fe3          	beq	s10,a0,800033ac <bread+0x176>
          if(b->refcnt == 0 && b->timestamp < mintimestamp) {
    800033f2:	44bc                	lw	a5,72(s1)
    800033f4:	fbed                	bnez	a5,800033e6 <bread+0x1b0>
    800033f6:	4584a583          	lw	a1,1112(s1)
    800033fa:	fec5f6e3          	bgeu	a1,a2,800033e6 <bread+0x1b0>
      for(pre = &bcache.buckets[idx], b = pre->next; b; pre = b, b = b->next) {
    800033fe:	68bc                	ld	a5,80(s1)
    80003400:	c3bd                	beqz	a5,80003466 <bread+0x230>
              mintimestamp = b->timestamp;
    80003402:	862e                	mv	a2,a1
      for(pre = &bcache.buckets[idx], b = pre->next; b; pre = b, b = b->next) {
    80003404:	f8e43423          	sd	a4,-120(s0)
    80003408:	86a6                	mv	a3,s1
    8000340a:	b7c5                	j	800033ea <bread+0x1b4>
      if(minb) {
    8000340c:	eab1                	bnez	a3,80003460 <bread+0x22a>
      release(&bcache.locks[idx]);
    8000340e:	854a                	mv	a0,s2
    80003410:	ffffe097          	auipc	ra,0xffffe
    80003414:	a5c080e7          	jalr	-1444(ra) # 80000e6c <release>
      if(++idx == NBUCKET) {
    80003418:	2a85                	addiw	s5,s5,1
    8000341a:	47b5                	li	a5,13
    8000341c:	0cfa8a63          	beq	s5,a5,800034f0 <bread+0x2ba>
  for(i = 0; i < NBUCKET; ++i) {
    80003420:	3cfd                	addiw	s9,s9,-1
    80003422:	0c0c8963          	beqz	s9,800034f4 <bread+0x2be>
      acquire(&bcache.locks[idx]);
    80003426:	5e2a8913          	addi	s2,s5,1506 # 85e2 <_entry-0x7fff7a1e>
    8000342a:	0916                	slli	s2,s2,0x5
    8000342c:	0921                	addi	s2,s2,8
    8000342e:	9962                	add	s2,s2,s8
    80003430:	854a                	mv	a0,s2
    80003432:	ffffe097          	auipc	ra,0xffffe
    80003436:	96a080e7          	jalr	-1686(ra) # 80000d9c <acquire>
      for(pre = &bcache.buckets[idx], b = pre->next; b; pre = b, b = b->next) {
    8000343a:	46000793          	li	a5,1120
    8000343e:	02fa87b3          	mul	a5,s5,a5
    80003442:	6721                	lui	a4,0x8
    80003444:	36870713          	addi	a4,a4,872 # 8368 <_entry-0x7fff7c98>
    80003448:	973e                	add	a4,a4,a5
    8000344a:	9762                	add	a4,a4,s8
    8000344c:	97e2                	add	a5,a5,s8
    8000344e:	97ee                	add	a5,a5,s11
    80003450:	3b87b483          	ld	s1,952(a5)
    80003454:	dccd                	beqz	s1,8000340e <bread+0x1d8>
    80003456:	4681                	li	a3,0
      mintimestamp = -1;
    80003458:	567d                	li	a2,-1
          if(idx == HASH(blockno) && b->dev == dev && b->blockno == blockno){
    8000345a:	000a851b          	sext.w	a0,s5
    8000345e:	bf41                	j	800033ee <bread+0x1b8>
    80003460:	f8843703          	ld	a4,-120(s0)
    80003464:	84b6                	mv	s1,a3
          minb->dev = dev;
    80003466:	0174a423          	sw	s7,8(s1)
          minb->blockno = blockno;
    8000346a:	0164a623          	sw	s6,12(s1)
          minb->valid = 0;
    8000346e:	0004a023          	sw	zero,0(s1)
          minb->refcnt = 1;
    80003472:	4785                	li	a5,1
    80003474:	c4bc                	sw	a5,72(s1)
          if(idx != HASH(blockno)) {
    80003476:	000a879b          	sext.w	a5,s5
    8000347a:	02fd1d63          	bne	s10,a5,800034b4 <bread+0x27e>
          release(&bcache.locks[idx]);
    8000347e:	5e2a8a93          	addi	s5,s5,1506
    80003482:	0a96                	slli	s5,s5,0x5
    80003484:	00015517          	auipc	a0,0x15
    80003488:	f8c50513          	addi	a0,a0,-116 # 80018410 <bcache+0x8>
    8000348c:	9556                	add	a0,a0,s5
    8000348e:	ffffe097          	auipc	ra,0xffffe
    80003492:	9de080e7          	jalr	-1570(ra) # 80000e6c <release>
          release(&bcache.hashlock);
    80003496:	00021517          	auipc	a0,0x21
    8000349a:	d5a50513          	addi	a0,a0,-678 # 800241f0 <bcache+0xbde8>
    8000349e:	ffffe097          	auipc	ra,0xffffe
    800034a2:	9ce080e7          	jalr	-1586(ra) # 80000e6c <release>
          acquiresleep(&minb->lock);
    800034a6:	01048513          	addi	a0,s1,16
    800034aa:	00001097          	auipc	ra,0x1
    800034ae:	464080e7          	jalr	1124(ra) # 8000490e <acquiresleep>
          return minb;
    800034b2:	bdd1                	j	80003386 <bread+0x150>
              minpre->next = minb->next;    // remove block
    800034b4:	68bc                	ld	a5,80(s1)
    800034b6:	eb3c                	sd	a5,80(a4)
              release(&bcache.locks[idx]);
    800034b8:	854a                	mv	a0,s2
    800034ba:	ffffe097          	auipc	ra,0xffffe
    800034be:	9b2080e7          	jalr	-1614(ra) # 80000e6c <release>
              acquire(&bcache.locks[idx]);
    800034c2:	854e                	mv	a0,s3
    800034c4:	ffffe097          	auipc	ra,0xffffe
    800034c8:	8d8080e7          	jalr	-1832(ra) # 80000d9c <acquire>
              minb->next = bcache.buckets[idx].next;    // move block to correct bucket
    800034cc:	46000713          	li	a4,1120
    800034d0:	02ea0733          	mul	a4,s4,a4
    800034d4:	00015797          	auipc	a5,0x15
    800034d8:	f3478793          	addi	a5,a5,-204 # 80018408 <bcache>
    800034dc:	973e                	add	a4,a4,a5
    800034de:	67a1                	lui	a5,0x8
    800034e0:	97ba                	add	a5,a5,a4
    800034e2:	3b87b703          	ld	a4,952(a5) # 83b8 <_entry-0x7fff7c48>
    800034e6:	e8b8                	sd	a4,80(s1)
              bcache.buckets[idx].next = minb;
    800034e8:	3a97bc23          	sd	s1,952(a5)
              idx = HASH(blockno);  // the correct bucket index
    800034ec:	8ad2                	mv	s5,s4
    800034ee:	bf41                	j	8000347e <bread+0x248>
          idx = 0;
    800034f0:	4a81                	li	s5,0
    800034f2:	b73d                	j	80003420 <bread+0x1ea>
  panic("bget: no buffers");
    800034f4:	00005517          	auipc	a0,0x5
    800034f8:	0ac50513          	addi	a0,a0,172 # 800085a0 <syscalls+0xd8>
    800034fc:	ffffd097          	auipc	ra,0xffffd
    80003500:	054080e7          	jalr	84(ra) # 80000550 <panic>
    virtio_disk_rw(b, 0);
    80003504:	4581                	li	a1,0
    80003506:	8526                	mv	a0,s1
    80003508:	00003097          	auipc	ra,0x3
    8000350c:	f7e080e7          	jalr	-130(ra) # 80006486 <virtio_disk_rw>
    b->valid = 1;
    80003510:	4785                	li	a5,1
    80003512:	c09c                	sw	a5,0(s1)
  return b;
    80003514:	bda5                	j	8000338c <bread+0x156>

0000000080003516 <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80003516:	1101                	addi	sp,sp,-32
    80003518:	ec06                	sd	ra,24(sp)
    8000351a:	e822                	sd	s0,16(sp)
    8000351c:	e426                	sd	s1,8(sp)
    8000351e:	1000                	addi	s0,sp,32
    80003520:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80003522:	0541                	addi	a0,a0,16
    80003524:	00001097          	auipc	ra,0x1
    80003528:	484080e7          	jalr	1156(ra) # 800049a8 <holdingsleep>
    8000352c:	cd01                	beqz	a0,80003544 <bwrite+0x2e>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    8000352e:	4585                	li	a1,1
    80003530:	8526                	mv	a0,s1
    80003532:	00003097          	auipc	ra,0x3
    80003536:	f54080e7          	jalr	-172(ra) # 80006486 <virtio_disk_rw>
}
    8000353a:	60e2                	ld	ra,24(sp)
    8000353c:	6442                	ld	s0,16(sp)
    8000353e:	64a2                	ld	s1,8(sp)
    80003540:	6105                	addi	sp,sp,32
    80003542:	8082                	ret
    panic("bwrite");
    80003544:	00005517          	auipc	a0,0x5
    80003548:	07450513          	addi	a0,a0,116 # 800085b8 <syscalls+0xf0>
    8000354c:	ffffd097          	auipc	ra,0xffffd
    80003550:	004080e7          	jalr	4(ra) # 80000550 <panic>

0000000080003554 <brelse>:
// Move to the head of the most-recently-used list.
extern uint ticks;  // lab8-2

void
brelse(struct buf *b)
{
    80003554:	1101                	addi	sp,sp,-32
    80003556:	ec06                	sd	ra,24(sp)
    80003558:	e822                	sd	s0,16(sp)
    8000355a:	e426                	sd	s1,8(sp)
    8000355c:	e04a                	sd	s2,0(sp)
    8000355e:	1000                	addi	s0,sp,32
    80003560:	892a                	mv	s2,a0
  int idx;
  if(!holdingsleep(&b->lock))
    80003562:	01050493          	addi	s1,a0,16
    80003566:	8526                	mv	a0,s1
    80003568:	00001097          	auipc	ra,0x1
    8000356c:	440080e7          	jalr	1088(ra) # 800049a8 <holdingsleep>
    80003570:	c12d                	beqz	a0,800035d2 <brelse+0x7e>
    panic("brelse");

  releasesleep(&b->lock);
    80003572:	8526                	mv	a0,s1
    80003574:	00001097          	auipc	ra,0x1
    80003578:	3f0080e7          	jalr	1008(ra) # 80004964 <releasesleep>

  // change the lock - lab8-2
  idx = HASH(b->blockno);
    8000357c:	00c92483          	lw	s1,12(s2)
  acquire(&bcache.locks[idx]);
    80003580:	47b5                	li	a5,13
    80003582:	02f4f4bb          	remuw	s1,s1,a5
    80003586:	5e248493          	addi	s1,s1,1506
    8000358a:	0496                	slli	s1,s1,0x5
    8000358c:	00015797          	auipc	a5,0x15
    80003590:	e8478793          	addi	a5,a5,-380 # 80018410 <bcache+0x8>
    80003594:	94be                	add	s1,s1,a5
    80003596:	8526                	mv	a0,s1
    80003598:	ffffe097          	auipc	ra,0xffffe
    8000359c:	804080e7          	jalr	-2044(ra) # 80000d9c <acquire>
  b->refcnt--;
    800035a0:	04892783          	lw	a5,72(s2)
    800035a4:	37fd                	addiw	a5,a5,-1
    800035a6:	0007871b          	sext.w	a4,a5
    800035aa:	04f92423          	sw	a5,72(s2)
  if (b->refcnt == 0) {
    800035ae:	e719                	bnez	a4,800035bc <brelse+0x68>
//    b->prev->next = b->next;
//    b->next = bcache.head.next;
//    b->prev = &bcache.head;
//    bcache.head.next->prev = b;
//    bcache.head.next = b;
    b->timestamp = ticks;
    800035b0:	00006797          	auipc	a5,0x6
    800035b4:	a707a783          	lw	a5,-1424(a5) # 80009020 <ticks>
    800035b8:	44f92c23          	sw	a5,1112(s2)
  }
  
  release(&bcache.locks[idx]);
    800035bc:	8526                	mv	a0,s1
    800035be:	ffffe097          	auipc	ra,0xffffe
    800035c2:	8ae080e7          	jalr	-1874(ra) # 80000e6c <release>
}
    800035c6:	60e2                	ld	ra,24(sp)
    800035c8:	6442                	ld	s0,16(sp)
    800035ca:	64a2                	ld	s1,8(sp)
    800035cc:	6902                	ld	s2,0(sp)
    800035ce:	6105                	addi	sp,sp,32
    800035d0:	8082                	ret
    panic("brelse");
    800035d2:	00005517          	auipc	a0,0x5
    800035d6:	fee50513          	addi	a0,a0,-18 # 800085c0 <syscalls+0xf8>
    800035da:	ffffd097          	auipc	ra,0xffffd
    800035de:	f76080e7          	jalr	-138(ra) # 80000550 <panic>

00000000800035e2 <bpin>:
void
bpin(struct buf *b) {
    800035e2:	1101                	addi	sp,sp,-32
    800035e4:	ec06                	sd	ra,24(sp)
    800035e6:	e822                	sd	s0,16(sp)
    800035e8:	e426                	sd	s1,8(sp)
    800035ea:	e04a                	sd	s2,0(sp)
    800035ec:	1000                	addi	s0,sp,32
    800035ee:	892a                	mv	s2,a0
  // change the lock - lab8-2
  int idx = HASH(b->blockno);
    800035f0:	4544                	lw	s1,12(a0)
  acquire(&bcache.locks[idx]);
    800035f2:	47b5                	li	a5,13
    800035f4:	02f4f4bb          	remuw	s1,s1,a5
    800035f8:	5e248493          	addi	s1,s1,1506
    800035fc:	0496                	slli	s1,s1,0x5
    800035fe:	00015797          	auipc	a5,0x15
    80003602:	e1278793          	addi	a5,a5,-494 # 80018410 <bcache+0x8>
    80003606:	94be                	add	s1,s1,a5
    80003608:	8526                	mv	a0,s1
    8000360a:	ffffd097          	auipc	ra,0xffffd
    8000360e:	792080e7          	jalr	1938(ra) # 80000d9c <acquire>
  b->refcnt++;
    80003612:	04892783          	lw	a5,72(s2)
    80003616:	2785                	addiw	a5,a5,1
    80003618:	04f92423          	sw	a5,72(s2)
  release(&bcache.locks[idx]);
    8000361c:	8526                	mv	a0,s1
    8000361e:	ffffe097          	auipc	ra,0xffffe
    80003622:	84e080e7          	jalr	-1970(ra) # 80000e6c <release>
}
    80003626:	60e2                	ld	ra,24(sp)
    80003628:	6442                	ld	s0,16(sp)
    8000362a:	64a2                	ld	s1,8(sp)
    8000362c:	6902                	ld	s2,0(sp)
    8000362e:	6105                	addi	sp,sp,32
    80003630:	8082                	ret

0000000080003632 <bunpin>:

void
bunpin(struct buf *b) {
    80003632:	1101                	addi	sp,sp,-32
    80003634:	ec06                	sd	ra,24(sp)
    80003636:	e822                	sd	s0,16(sp)
    80003638:	e426                	sd	s1,8(sp)
    8000363a:	e04a                	sd	s2,0(sp)
    8000363c:	1000                	addi	s0,sp,32
    8000363e:	892a                	mv	s2,a0
  // change the lock - lab8-2
  int idx = HASH(b->blockno);
    80003640:	4544                	lw	s1,12(a0)
  acquire(&bcache.locks[idx]);
    80003642:	47b5                	li	a5,13
    80003644:	02f4f4bb          	remuw	s1,s1,a5
    80003648:	5e248493          	addi	s1,s1,1506
    8000364c:	0496                	slli	s1,s1,0x5
    8000364e:	00015797          	auipc	a5,0x15
    80003652:	dc278793          	addi	a5,a5,-574 # 80018410 <bcache+0x8>
    80003656:	94be                	add	s1,s1,a5
    80003658:	8526                	mv	a0,s1
    8000365a:	ffffd097          	auipc	ra,0xffffd
    8000365e:	742080e7          	jalr	1858(ra) # 80000d9c <acquire>
  b->refcnt--;
    80003662:	04892783          	lw	a5,72(s2)
    80003666:	37fd                	addiw	a5,a5,-1
    80003668:	04f92423          	sw	a5,72(s2)
  release(&bcache.locks[idx]);
    8000366c:	8526                	mv	a0,s1
    8000366e:	ffffd097          	auipc	ra,0xffffd
    80003672:	7fe080e7          	jalr	2046(ra) # 80000e6c <release>
}
    80003676:	60e2                	ld	ra,24(sp)
    80003678:	6442                	ld	s0,16(sp)
    8000367a:	64a2                	ld	s1,8(sp)
    8000367c:	6902                	ld	s2,0(sp)
    8000367e:	6105                	addi	sp,sp,32
    80003680:	8082                	ret

0000000080003682 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80003682:	1101                	addi	sp,sp,-32
    80003684:	ec06                	sd	ra,24(sp)
    80003686:	e822                	sd	s0,16(sp)
    80003688:	e426                	sd	s1,8(sp)
    8000368a:	e04a                	sd	s2,0(sp)
    8000368c:	1000                	addi	s0,sp,32
    8000368e:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80003690:	00d5d59b          	srliw	a1,a1,0xd
    80003694:	00021797          	auipc	a5,0x21
    80003698:	b987a783          	lw	a5,-1128(a5) # 8002422c <sb+0x1c>
    8000369c:	9dbd                	addw	a1,a1,a5
    8000369e:	00000097          	auipc	ra,0x0
    800036a2:	b98080e7          	jalr	-1128(ra) # 80003236 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    800036a6:	0074f713          	andi	a4,s1,7
    800036aa:	4785                	li	a5,1
    800036ac:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    800036b0:	14ce                	slli	s1,s1,0x33
    800036b2:	90d9                	srli	s1,s1,0x36
    800036b4:	00950733          	add	a4,a0,s1
    800036b8:	05874703          	lbu	a4,88(a4)
    800036bc:	00e7f6b3          	and	a3,a5,a4
    800036c0:	c69d                	beqz	a3,800036ee <bfree+0x6c>
    800036c2:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    800036c4:	94aa                	add	s1,s1,a0
    800036c6:	fff7c793          	not	a5,a5
    800036ca:	8ff9                	and	a5,a5,a4
    800036cc:	04f48c23          	sb	a5,88(s1)
  log_write(bp);
    800036d0:	00001097          	auipc	ra,0x1
    800036d4:	116080e7          	jalr	278(ra) # 800047e6 <log_write>
  brelse(bp);
    800036d8:	854a                	mv	a0,s2
    800036da:	00000097          	auipc	ra,0x0
    800036de:	e7a080e7          	jalr	-390(ra) # 80003554 <brelse>
}
    800036e2:	60e2                	ld	ra,24(sp)
    800036e4:	6442                	ld	s0,16(sp)
    800036e6:	64a2                	ld	s1,8(sp)
    800036e8:	6902                	ld	s2,0(sp)
    800036ea:	6105                	addi	sp,sp,32
    800036ec:	8082                	ret
    panic("freeing free block");
    800036ee:	00005517          	auipc	a0,0x5
    800036f2:	eda50513          	addi	a0,a0,-294 # 800085c8 <syscalls+0x100>
    800036f6:	ffffd097          	auipc	ra,0xffffd
    800036fa:	e5a080e7          	jalr	-422(ra) # 80000550 <panic>

00000000800036fe <balloc>:
{
    800036fe:	711d                	addi	sp,sp,-96
    80003700:	ec86                	sd	ra,88(sp)
    80003702:	e8a2                	sd	s0,80(sp)
    80003704:	e4a6                	sd	s1,72(sp)
    80003706:	e0ca                	sd	s2,64(sp)
    80003708:	fc4e                	sd	s3,56(sp)
    8000370a:	f852                	sd	s4,48(sp)
    8000370c:	f456                	sd	s5,40(sp)
    8000370e:	f05a                	sd	s6,32(sp)
    80003710:	ec5e                	sd	s7,24(sp)
    80003712:	e862                	sd	s8,16(sp)
    80003714:	e466                	sd	s9,8(sp)
    80003716:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80003718:	00021797          	auipc	a5,0x21
    8000371c:	afc7a783          	lw	a5,-1284(a5) # 80024214 <sb+0x4>
    80003720:	cbd1                	beqz	a5,800037b4 <balloc+0xb6>
    80003722:	8baa                	mv	s7,a0
    80003724:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80003726:	00021b17          	auipc	s6,0x21
    8000372a:	aeab0b13          	addi	s6,s6,-1302 # 80024210 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000372e:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    80003730:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003732:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80003734:	6c89                	lui	s9,0x2
    80003736:	a831                	j	80003752 <balloc+0x54>
    brelse(bp);
    80003738:	854a                	mv	a0,s2
    8000373a:	00000097          	auipc	ra,0x0
    8000373e:	e1a080e7          	jalr	-486(ra) # 80003554 <brelse>
  for(b = 0; b < sb.size; b += BPB){
    80003742:	015c87bb          	addw	a5,s9,s5
    80003746:	00078a9b          	sext.w	s5,a5
    8000374a:	004b2703          	lw	a4,4(s6)
    8000374e:	06eaf363          	bgeu	s5,a4,800037b4 <balloc+0xb6>
    bp = bread(dev, BBLOCK(b, sb));
    80003752:	41fad79b          	sraiw	a5,s5,0x1f
    80003756:	0137d79b          	srliw	a5,a5,0x13
    8000375a:	015787bb          	addw	a5,a5,s5
    8000375e:	40d7d79b          	sraiw	a5,a5,0xd
    80003762:	01cb2583          	lw	a1,28(s6)
    80003766:	9dbd                	addw	a1,a1,a5
    80003768:	855e                	mv	a0,s7
    8000376a:	00000097          	auipc	ra,0x0
    8000376e:	acc080e7          	jalr	-1332(ra) # 80003236 <bread>
    80003772:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003774:	004b2503          	lw	a0,4(s6)
    80003778:	000a849b          	sext.w	s1,s5
    8000377c:	8662                	mv	a2,s8
    8000377e:	faa4fde3          	bgeu	s1,a0,80003738 <balloc+0x3a>
      m = 1 << (bi % 8);
    80003782:	41f6579b          	sraiw	a5,a2,0x1f
    80003786:	01d7d69b          	srliw	a3,a5,0x1d
    8000378a:	00c6873b          	addw	a4,a3,a2
    8000378e:	00777793          	andi	a5,a4,7
    80003792:	9f95                	subw	a5,a5,a3
    80003794:	00f997bb          	sllw	a5,s3,a5
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    80003798:	4037571b          	sraiw	a4,a4,0x3
    8000379c:	00e906b3          	add	a3,s2,a4
    800037a0:	0586c683          	lbu	a3,88(a3)
    800037a4:	00d7f5b3          	and	a1,a5,a3
    800037a8:	cd91                	beqz	a1,800037c4 <balloc+0xc6>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800037aa:	2605                	addiw	a2,a2,1
    800037ac:	2485                	addiw	s1,s1,1
    800037ae:	fd4618e3          	bne	a2,s4,8000377e <balloc+0x80>
    800037b2:	b759                	j	80003738 <balloc+0x3a>
  panic("balloc: out of blocks");
    800037b4:	00005517          	auipc	a0,0x5
    800037b8:	e2c50513          	addi	a0,a0,-468 # 800085e0 <syscalls+0x118>
    800037bc:	ffffd097          	auipc	ra,0xffffd
    800037c0:	d94080e7          	jalr	-620(ra) # 80000550 <panic>
        bp->data[bi/8] |= m;  // Mark block in use.
    800037c4:	974a                	add	a4,a4,s2
    800037c6:	8fd5                	or	a5,a5,a3
    800037c8:	04f70c23          	sb	a5,88(a4)
        log_write(bp);
    800037cc:	854a                	mv	a0,s2
    800037ce:	00001097          	auipc	ra,0x1
    800037d2:	018080e7          	jalr	24(ra) # 800047e6 <log_write>
        brelse(bp);
    800037d6:	854a                	mv	a0,s2
    800037d8:	00000097          	auipc	ra,0x0
    800037dc:	d7c080e7          	jalr	-644(ra) # 80003554 <brelse>
  bp = bread(dev, bno);
    800037e0:	85a6                	mv	a1,s1
    800037e2:	855e                	mv	a0,s7
    800037e4:	00000097          	auipc	ra,0x0
    800037e8:	a52080e7          	jalr	-1454(ra) # 80003236 <bread>
    800037ec:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    800037ee:	40000613          	li	a2,1024
    800037f2:	4581                	li	a1,0
    800037f4:	05850513          	addi	a0,a0,88
    800037f8:	ffffe097          	auipc	ra,0xffffe
    800037fc:	984080e7          	jalr	-1660(ra) # 8000117c <memset>
  log_write(bp);
    80003800:	854a                	mv	a0,s2
    80003802:	00001097          	auipc	ra,0x1
    80003806:	fe4080e7          	jalr	-28(ra) # 800047e6 <log_write>
  brelse(bp);
    8000380a:	854a                	mv	a0,s2
    8000380c:	00000097          	auipc	ra,0x0
    80003810:	d48080e7          	jalr	-696(ra) # 80003554 <brelse>
}
    80003814:	8526                	mv	a0,s1
    80003816:	60e6                	ld	ra,88(sp)
    80003818:	6446                	ld	s0,80(sp)
    8000381a:	64a6                	ld	s1,72(sp)
    8000381c:	6906                	ld	s2,64(sp)
    8000381e:	79e2                	ld	s3,56(sp)
    80003820:	7a42                	ld	s4,48(sp)
    80003822:	7aa2                	ld	s5,40(sp)
    80003824:	7b02                	ld	s6,32(sp)
    80003826:	6be2                	ld	s7,24(sp)
    80003828:	6c42                	ld	s8,16(sp)
    8000382a:	6ca2                	ld	s9,8(sp)
    8000382c:	6125                	addi	sp,sp,96
    8000382e:	8082                	ret

0000000080003830 <bmap>:

// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
static uint
bmap(struct inode *ip, uint bn)
{
    80003830:	7179                	addi	sp,sp,-48
    80003832:	f406                	sd	ra,40(sp)
    80003834:	f022                	sd	s0,32(sp)
    80003836:	ec26                	sd	s1,24(sp)
    80003838:	e84a                	sd	s2,16(sp)
    8000383a:	e44e                	sd	s3,8(sp)
    8000383c:	e052                	sd	s4,0(sp)
    8000383e:	1800                	addi	s0,sp,48
    80003840:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    80003842:	47ad                	li	a5,11
    80003844:	04b7fe63          	bgeu	a5,a1,800038a0 <bmap+0x70>
    if((addr = ip->addrs[bn]) == 0)
      ip->addrs[bn] = addr = balloc(ip->dev);
    return addr;
  }
  bn -= NDIRECT;
    80003848:	ff45849b          	addiw	s1,a1,-12
    8000384c:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    80003850:	0ff00793          	li	a5,255
    80003854:	0ae7e363          	bltu	a5,a4,800038fa <bmap+0xca>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0)
    80003858:	08852583          	lw	a1,136(a0)
    8000385c:	c5ad                	beqz	a1,800038c6 <bmap+0x96>
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
    bp = bread(ip->dev, addr);
    8000385e:	00092503          	lw	a0,0(s2)
    80003862:	00000097          	auipc	ra,0x0
    80003866:	9d4080e7          	jalr	-1580(ra) # 80003236 <bread>
    8000386a:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    8000386c:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    80003870:	02049593          	slli	a1,s1,0x20
    80003874:	9181                	srli	a1,a1,0x20
    80003876:	058a                	slli	a1,a1,0x2
    80003878:	00b784b3          	add	s1,a5,a1
    8000387c:	0004a983          	lw	s3,0(s1)
    80003880:	04098d63          	beqz	s3,800038da <bmap+0xaa>
      a[bn] = addr = balloc(ip->dev);
      log_write(bp);
    }
    brelse(bp);
    80003884:	8552                	mv	a0,s4
    80003886:	00000097          	auipc	ra,0x0
    8000388a:	cce080e7          	jalr	-818(ra) # 80003554 <brelse>
    return addr;
  }

  panic("bmap: out of range");
}
    8000388e:	854e                	mv	a0,s3
    80003890:	70a2                	ld	ra,40(sp)
    80003892:	7402                	ld	s0,32(sp)
    80003894:	64e2                	ld	s1,24(sp)
    80003896:	6942                	ld	s2,16(sp)
    80003898:	69a2                	ld	s3,8(sp)
    8000389a:	6a02                	ld	s4,0(sp)
    8000389c:	6145                	addi	sp,sp,48
    8000389e:	8082                	ret
    if((addr = ip->addrs[bn]) == 0)
    800038a0:	02059493          	slli	s1,a1,0x20
    800038a4:	9081                	srli	s1,s1,0x20
    800038a6:	048a                	slli	s1,s1,0x2
    800038a8:	94aa                	add	s1,s1,a0
    800038aa:	0584a983          	lw	s3,88(s1)
    800038ae:	fe0990e3          	bnez	s3,8000388e <bmap+0x5e>
      ip->addrs[bn] = addr = balloc(ip->dev);
    800038b2:	4108                	lw	a0,0(a0)
    800038b4:	00000097          	auipc	ra,0x0
    800038b8:	e4a080e7          	jalr	-438(ra) # 800036fe <balloc>
    800038bc:	0005099b          	sext.w	s3,a0
    800038c0:	0534ac23          	sw	s3,88(s1)
    800038c4:	b7e9                	j	8000388e <bmap+0x5e>
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
    800038c6:	4108                	lw	a0,0(a0)
    800038c8:	00000097          	auipc	ra,0x0
    800038cc:	e36080e7          	jalr	-458(ra) # 800036fe <balloc>
    800038d0:	0005059b          	sext.w	a1,a0
    800038d4:	08b92423          	sw	a1,136(s2)
    800038d8:	b759                	j	8000385e <bmap+0x2e>
      a[bn] = addr = balloc(ip->dev);
    800038da:	00092503          	lw	a0,0(s2)
    800038de:	00000097          	auipc	ra,0x0
    800038e2:	e20080e7          	jalr	-480(ra) # 800036fe <balloc>
    800038e6:	0005099b          	sext.w	s3,a0
    800038ea:	0134a023          	sw	s3,0(s1)
      log_write(bp);
    800038ee:	8552                	mv	a0,s4
    800038f0:	00001097          	auipc	ra,0x1
    800038f4:	ef6080e7          	jalr	-266(ra) # 800047e6 <log_write>
    800038f8:	b771                	j	80003884 <bmap+0x54>
  panic("bmap: out of range");
    800038fa:	00005517          	auipc	a0,0x5
    800038fe:	cfe50513          	addi	a0,a0,-770 # 800085f8 <syscalls+0x130>
    80003902:	ffffd097          	auipc	ra,0xffffd
    80003906:	c4e080e7          	jalr	-946(ra) # 80000550 <panic>

000000008000390a <iget>:
{
    8000390a:	7179                	addi	sp,sp,-48
    8000390c:	f406                	sd	ra,40(sp)
    8000390e:	f022                	sd	s0,32(sp)
    80003910:	ec26                	sd	s1,24(sp)
    80003912:	e84a                	sd	s2,16(sp)
    80003914:	e44e                	sd	s3,8(sp)
    80003916:	e052                	sd	s4,0(sp)
    80003918:	1800                	addi	s0,sp,48
    8000391a:	89aa                	mv	s3,a0
    8000391c:	8a2e                	mv	s4,a1
  acquire(&icache.lock);
    8000391e:	00021517          	auipc	a0,0x21
    80003922:	91250513          	addi	a0,a0,-1774 # 80024230 <icache>
    80003926:	ffffd097          	auipc	ra,0xffffd
    8000392a:	476080e7          	jalr	1142(ra) # 80000d9c <acquire>
  empty = 0;
    8000392e:	4901                	li	s2,0
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
    80003930:	00021497          	auipc	s1,0x21
    80003934:	92048493          	addi	s1,s1,-1760 # 80024250 <icache+0x20>
    80003938:	00022697          	auipc	a3,0x22
    8000393c:	53868693          	addi	a3,a3,1336 # 80025e70 <log>
    80003940:	a039                	j	8000394e <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80003942:	02090b63          	beqz	s2,80003978 <iget+0x6e>
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
    80003946:	09048493          	addi	s1,s1,144
    8000394a:	02d48a63          	beq	s1,a3,8000397e <iget+0x74>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    8000394e:	449c                	lw	a5,8(s1)
    80003950:	fef059e3          	blez	a5,80003942 <iget+0x38>
    80003954:	4098                	lw	a4,0(s1)
    80003956:	ff3716e3          	bne	a4,s3,80003942 <iget+0x38>
    8000395a:	40d8                	lw	a4,4(s1)
    8000395c:	ff4713e3          	bne	a4,s4,80003942 <iget+0x38>
      ip->ref++;
    80003960:	2785                	addiw	a5,a5,1
    80003962:	c49c                	sw	a5,8(s1)
      release(&icache.lock);
    80003964:	00021517          	auipc	a0,0x21
    80003968:	8cc50513          	addi	a0,a0,-1844 # 80024230 <icache>
    8000396c:	ffffd097          	auipc	ra,0xffffd
    80003970:	500080e7          	jalr	1280(ra) # 80000e6c <release>
      return ip;
    80003974:	8926                	mv	s2,s1
    80003976:	a03d                	j	800039a4 <iget+0x9a>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80003978:	f7f9                	bnez	a5,80003946 <iget+0x3c>
    8000397a:	8926                	mv	s2,s1
    8000397c:	b7e9                	j	80003946 <iget+0x3c>
  if(empty == 0)
    8000397e:	02090c63          	beqz	s2,800039b6 <iget+0xac>
  ip->dev = dev;
    80003982:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80003986:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    8000398a:	4785                	li	a5,1
    8000398c:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    80003990:	04092423          	sw	zero,72(s2)
  release(&icache.lock);
    80003994:	00021517          	auipc	a0,0x21
    80003998:	89c50513          	addi	a0,a0,-1892 # 80024230 <icache>
    8000399c:	ffffd097          	auipc	ra,0xffffd
    800039a0:	4d0080e7          	jalr	1232(ra) # 80000e6c <release>
}
    800039a4:	854a                	mv	a0,s2
    800039a6:	70a2                	ld	ra,40(sp)
    800039a8:	7402                	ld	s0,32(sp)
    800039aa:	64e2                	ld	s1,24(sp)
    800039ac:	6942                	ld	s2,16(sp)
    800039ae:	69a2                	ld	s3,8(sp)
    800039b0:	6a02                	ld	s4,0(sp)
    800039b2:	6145                	addi	sp,sp,48
    800039b4:	8082                	ret
    panic("iget: no inodes");
    800039b6:	00005517          	auipc	a0,0x5
    800039ba:	c5a50513          	addi	a0,a0,-934 # 80008610 <syscalls+0x148>
    800039be:	ffffd097          	auipc	ra,0xffffd
    800039c2:	b92080e7          	jalr	-1134(ra) # 80000550 <panic>

00000000800039c6 <fsinit>:
fsinit(int dev) {
    800039c6:	7179                	addi	sp,sp,-48
    800039c8:	f406                	sd	ra,40(sp)
    800039ca:	f022                	sd	s0,32(sp)
    800039cc:	ec26                	sd	s1,24(sp)
    800039ce:	e84a                	sd	s2,16(sp)
    800039d0:	e44e                	sd	s3,8(sp)
    800039d2:	1800                	addi	s0,sp,48
    800039d4:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    800039d6:	4585                	li	a1,1
    800039d8:	00000097          	auipc	ra,0x0
    800039dc:	85e080e7          	jalr	-1954(ra) # 80003236 <bread>
    800039e0:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    800039e2:	00021997          	auipc	s3,0x21
    800039e6:	82e98993          	addi	s3,s3,-2002 # 80024210 <sb>
    800039ea:	02000613          	li	a2,32
    800039ee:	05850593          	addi	a1,a0,88
    800039f2:	854e                	mv	a0,s3
    800039f4:	ffffd097          	auipc	ra,0xffffd
    800039f8:	7e8080e7          	jalr	2024(ra) # 800011dc <memmove>
  brelse(bp);
    800039fc:	8526                	mv	a0,s1
    800039fe:	00000097          	auipc	ra,0x0
    80003a02:	b56080e7          	jalr	-1194(ra) # 80003554 <brelse>
  if(sb.magic != FSMAGIC)
    80003a06:	0009a703          	lw	a4,0(s3)
    80003a0a:	102037b7          	lui	a5,0x10203
    80003a0e:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003a12:	02f71263          	bne	a4,a5,80003a36 <fsinit+0x70>
  initlog(dev, &sb);
    80003a16:	00020597          	auipc	a1,0x20
    80003a1a:	7fa58593          	addi	a1,a1,2042 # 80024210 <sb>
    80003a1e:	854a                	mv	a0,s2
    80003a20:	00001097          	auipc	ra,0x1
    80003a24:	b4a080e7          	jalr	-1206(ra) # 8000456a <initlog>
}
    80003a28:	70a2                	ld	ra,40(sp)
    80003a2a:	7402                	ld	s0,32(sp)
    80003a2c:	64e2                	ld	s1,24(sp)
    80003a2e:	6942                	ld	s2,16(sp)
    80003a30:	69a2                	ld	s3,8(sp)
    80003a32:	6145                	addi	sp,sp,48
    80003a34:	8082                	ret
    panic("invalid file system");
    80003a36:	00005517          	auipc	a0,0x5
    80003a3a:	bea50513          	addi	a0,a0,-1046 # 80008620 <syscalls+0x158>
    80003a3e:	ffffd097          	auipc	ra,0xffffd
    80003a42:	b12080e7          	jalr	-1262(ra) # 80000550 <panic>

0000000080003a46 <iinit>:
{
    80003a46:	7179                	addi	sp,sp,-48
    80003a48:	f406                	sd	ra,40(sp)
    80003a4a:	f022                	sd	s0,32(sp)
    80003a4c:	ec26                	sd	s1,24(sp)
    80003a4e:	e84a                	sd	s2,16(sp)
    80003a50:	e44e                	sd	s3,8(sp)
    80003a52:	1800                	addi	s0,sp,48
  initlock(&icache.lock, "icache");
    80003a54:	00005597          	auipc	a1,0x5
    80003a58:	be458593          	addi	a1,a1,-1052 # 80008638 <syscalls+0x170>
    80003a5c:	00020517          	auipc	a0,0x20
    80003a60:	7d450513          	addi	a0,a0,2004 # 80024230 <icache>
    80003a64:	ffffd097          	auipc	ra,0xffffd
    80003a68:	4b4080e7          	jalr	1204(ra) # 80000f18 <initlock>
  for(i = 0; i < NINODE; i++) {
    80003a6c:	00020497          	auipc	s1,0x20
    80003a70:	7f448493          	addi	s1,s1,2036 # 80024260 <icache+0x30>
    80003a74:	00022997          	auipc	s3,0x22
    80003a78:	40c98993          	addi	s3,s3,1036 # 80025e80 <log+0x10>
    initsleeplock(&icache.inode[i].lock, "inode");
    80003a7c:	00005917          	auipc	s2,0x5
    80003a80:	bc490913          	addi	s2,s2,-1084 # 80008640 <syscalls+0x178>
    80003a84:	85ca                	mv	a1,s2
    80003a86:	8526                	mv	a0,s1
    80003a88:	00001097          	auipc	ra,0x1
    80003a8c:	e4c080e7          	jalr	-436(ra) # 800048d4 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    80003a90:	09048493          	addi	s1,s1,144
    80003a94:	ff3498e3          	bne	s1,s3,80003a84 <iinit+0x3e>
}
    80003a98:	70a2                	ld	ra,40(sp)
    80003a9a:	7402                	ld	s0,32(sp)
    80003a9c:	64e2                	ld	s1,24(sp)
    80003a9e:	6942                	ld	s2,16(sp)
    80003aa0:	69a2                	ld	s3,8(sp)
    80003aa2:	6145                	addi	sp,sp,48
    80003aa4:	8082                	ret

0000000080003aa6 <ialloc>:
{
    80003aa6:	715d                	addi	sp,sp,-80
    80003aa8:	e486                	sd	ra,72(sp)
    80003aaa:	e0a2                	sd	s0,64(sp)
    80003aac:	fc26                	sd	s1,56(sp)
    80003aae:	f84a                	sd	s2,48(sp)
    80003ab0:	f44e                	sd	s3,40(sp)
    80003ab2:	f052                	sd	s4,32(sp)
    80003ab4:	ec56                	sd	s5,24(sp)
    80003ab6:	e85a                	sd	s6,16(sp)
    80003ab8:	e45e                	sd	s7,8(sp)
    80003aba:	0880                	addi	s0,sp,80
  for(inum = 1; inum < sb.ninodes; inum++){
    80003abc:	00020717          	auipc	a4,0x20
    80003ac0:	76072703          	lw	a4,1888(a4) # 8002421c <sb+0xc>
    80003ac4:	4785                	li	a5,1
    80003ac6:	04e7fa63          	bgeu	a5,a4,80003b1a <ialloc+0x74>
    80003aca:	8aaa                	mv	s5,a0
    80003acc:	8bae                	mv	s7,a1
    80003ace:	4485                	li	s1,1
    bp = bread(dev, IBLOCK(inum, sb));
    80003ad0:	00020a17          	auipc	s4,0x20
    80003ad4:	740a0a13          	addi	s4,s4,1856 # 80024210 <sb>
    80003ad8:	00048b1b          	sext.w	s6,s1
    80003adc:	0044d593          	srli	a1,s1,0x4
    80003ae0:	018a2783          	lw	a5,24(s4)
    80003ae4:	9dbd                	addw	a1,a1,a5
    80003ae6:	8556                	mv	a0,s5
    80003ae8:	fffff097          	auipc	ra,0xfffff
    80003aec:	74e080e7          	jalr	1870(ra) # 80003236 <bread>
    80003af0:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    80003af2:	05850993          	addi	s3,a0,88
    80003af6:	00f4f793          	andi	a5,s1,15
    80003afa:	079a                	slli	a5,a5,0x6
    80003afc:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    80003afe:	00099783          	lh	a5,0(s3)
    80003b02:	c785                	beqz	a5,80003b2a <ialloc+0x84>
    brelse(bp);
    80003b04:	00000097          	auipc	ra,0x0
    80003b08:	a50080e7          	jalr	-1456(ra) # 80003554 <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    80003b0c:	0485                	addi	s1,s1,1
    80003b0e:	00ca2703          	lw	a4,12(s4)
    80003b12:	0004879b          	sext.w	a5,s1
    80003b16:	fce7e1e3          	bltu	a5,a4,80003ad8 <ialloc+0x32>
  panic("ialloc: no inodes");
    80003b1a:	00005517          	auipc	a0,0x5
    80003b1e:	b2e50513          	addi	a0,a0,-1234 # 80008648 <syscalls+0x180>
    80003b22:	ffffd097          	auipc	ra,0xffffd
    80003b26:	a2e080e7          	jalr	-1490(ra) # 80000550 <panic>
      memset(dip, 0, sizeof(*dip));
    80003b2a:	04000613          	li	a2,64
    80003b2e:	4581                	li	a1,0
    80003b30:	854e                	mv	a0,s3
    80003b32:	ffffd097          	auipc	ra,0xffffd
    80003b36:	64a080e7          	jalr	1610(ra) # 8000117c <memset>
      dip->type = type;
    80003b3a:	01799023          	sh	s7,0(s3)
      log_write(bp);   // mark it allocated on the disk
    80003b3e:	854a                	mv	a0,s2
    80003b40:	00001097          	auipc	ra,0x1
    80003b44:	ca6080e7          	jalr	-858(ra) # 800047e6 <log_write>
      brelse(bp);
    80003b48:	854a                	mv	a0,s2
    80003b4a:	00000097          	auipc	ra,0x0
    80003b4e:	a0a080e7          	jalr	-1526(ra) # 80003554 <brelse>
      return iget(dev, inum);
    80003b52:	85da                	mv	a1,s6
    80003b54:	8556                	mv	a0,s5
    80003b56:	00000097          	auipc	ra,0x0
    80003b5a:	db4080e7          	jalr	-588(ra) # 8000390a <iget>
}
    80003b5e:	60a6                	ld	ra,72(sp)
    80003b60:	6406                	ld	s0,64(sp)
    80003b62:	74e2                	ld	s1,56(sp)
    80003b64:	7942                	ld	s2,48(sp)
    80003b66:	79a2                	ld	s3,40(sp)
    80003b68:	7a02                	ld	s4,32(sp)
    80003b6a:	6ae2                	ld	s5,24(sp)
    80003b6c:	6b42                	ld	s6,16(sp)
    80003b6e:	6ba2                	ld	s7,8(sp)
    80003b70:	6161                	addi	sp,sp,80
    80003b72:	8082                	ret

0000000080003b74 <iupdate>:
{
    80003b74:	1101                	addi	sp,sp,-32
    80003b76:	ec06                	sd	ra,24(sp)
    80003b78:	e822                	sd	s0,16(sp)
    80003b7a:	e426                	sd	s1,8(sp)
    80003b7c:	e04a                	sd	s2,0(sp)
    80003b7e:	1000                	addi	s0,sp,32
    80003b80:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003b82:	415c                	lw	a5,4(a0)
    80003b84:	0047d79b          	srliw	a5,a5,0x4
    80003b88:	00020597          	auipc	a1,0x20
    80003b8c:	6a05a583          	lw	a1,1696(a1) # 80024228 <sb+0x18>
    80003b90:	9dbd                	addw	a1,a1,a5
    80003b92:	4108                	lw	a0,0(a0)
    80003b94:	fffff097          	auipc	ra,0xfffff
    80003b98:	6a2080e7          	jalr	1698(ra) # 80003236 <bread>
    80003b9c:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003b9e:	05850793          	addi	a5,a0,88
    80003ba2:	40c8                	lw	a0,4(s1)
    80003ba4:	893d                	andi	a0,a0,15
    80003ba6:	051a                	slli	a0,a0,0x6
    80003ba8:	953e                	add	a0,a0,a5
  dip->type = ip->type;
    80003baa:	04c49703          	lh	a4,76(s1)
    80003bae:	00e51023          	sh	a4,0(a0)
  dip->major = ip->major;
    80003bb2:	04e49703          	lh	a4,78(s1)
    80003bb6:	00e51123          	sh	a4,2(a0)
  dip->minor = ip->minor;
    80003bba:	05049703          	lh	a4,80(s1)
    80003bbe:	00e51223          	sh	a4,4(a0)
  dip->nlink = ip->nlink;
    80003bc2:	05249703          	lh	a4,82(s1)
    80003bc6:	00e51323          	sh	a4,6(a0)
  dip->size = ip->size;
    80003bca:	48f8                	lw	a4,84(s1)
    80003bcc:	c518                	sw	a4,8(a0)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003bce:	03400613          	li	a2,52
    80003bd2:	05848593          	addi	a1,s1,88
    80003bd6:	0531                	addi	a0,a0,12
    80003bd8:	ffffd097          	auipc	ra,0xffffd
    80003bdc:	604080e7          	jalr	1540(ra) # 800011dc <memmove>
  log_write(bp);
    80003be0:	854a                	mv	a0,s2
    80003be2:	00001097          	auipc	ra,0x1
    80003be6:	c04080e7          	jalr	-1020(ra) # 800047e6 <log_write>
  brelse(bp);
    80003bea:	854a                	mv	a0,s2
    80003bec:	00000097          	auipc	ra,0x0
    80003bf0:	968080e7          	jalr	-1688(ra) # 80003554 <brelse>
}
    80003bf4:	60e2                	ld	ra,24(sp)
    80003bf6:	6442                	ld	s0,16(sp)
    80003bf8:	64a2                	ld	s1,8(sp)
    80003bfa:	6902                	ld	s2,0(sp)
    80003bfc:	6105                	addi	sp,sp,32
    80003bfe:	8082                	ret

0000000080003c00 <idup>:
{
    80003c00:	1101                	addi	sp,sp,-32
    80003c02:	ec06                	sd	ra,24(sp)
    80003c04:	e822                	sd	s0,16(sp)
    80003c06:	e426                	sd	s1,8(sp)
    80003c08:	1000                	addi	s0,sp,32
    80003c0a:	84aa                	mv	s1,a0
  acquire(&icache.lock);
    80003c0c:	00020517          	auipc	a0,0x20
    80003c10:	62450513          	addi	a0,a0,1572 # 80024230 <icache>
    80003c14:	ffffd097          	auipc	ra,0xffffd
    80003c18:	188080e7          	jalr	392(ra) # 80000d9c <acquire>
  ip->ref++;
    80003c1c:	449c                	lw	a5,8(s1)
    80003c1e:	2785                	addiw	a5,a5,1
    80003c20:	c49c                	sw	a5,8(s1)
  release(&icache.lock);
    80003c22:	00020517          	auipc	a0,0x20
    80003c26:	60e50513          	addi	a0,a0,1550 # 80024230 <icache>
    80003c2a:	ffffd097          	auipc	ra,0xffffd
    80003c2e:	242080e7          	jalr	578(ra) # 80000e6c <release>
}
    80003c32:	8526                	mv	a0,s1
    80003c34:	60e2                	ld	ra,24(sp)
    80003c36:	6442                	ld	s0,16(sp)
    80003c38:	64a2                	ld	s1,8(sp)
    80003c3a:	6105                	addi	sp,sp,32
    80003c3c:	8082                	ret

0000000080003c3e <ilock>:
{
    80003c3e:	1101                	addi	sp,sp,-32
    80003c40:	ec06                	sd	ra,24(sp)
    80003c42:	e822                	sd	s0,16(sp)
    80003c44:	e426                	sd	s1,8(sp)
    80003c46:	e04a                	sd	s2,0(sp)
    80003c48:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    80003c4a:	c115                	beqz	a0,80003c6e <ilock+0x30>
    80003c4c:	84aa                	mv	s1,a0
    80003c4e:	451c                	lw	a5,8(a0)
    80003c50:	00f05f63          	blez	a5,80003c6e <ilock+0x30>
  acquiresleep(&ip->lock);
    80003c54:	0541                	addi	a0,a0,16
    80003c56:	00001097          	auipc	ra,0x1
    80003c5a:	cb8080e7          	jalr	-840(ra) # 8000490e <acquiresleep>
  if(ip->valid == 0){
    80003c5e:	44bc                	lw	a5,72(s1)
    80003c60:	cf99                	beqz	a5,80003c7e <ilock+0x40>
}
    80003c62:	60e2                	ld	ra,24(sp)
    80003c64:	6442                	ld	s0,16(sp)
    80003c66:	64a2                	ld	s1,8(sp)
    80003c68:	6902                	ld	s2,0(sp)
    80003c6a:	6105                	addi	sp,sp,32
    80003c6c:	8082                	ret
    panic("ilock");
    80003c6e:	00005517          	auipc	a0,0x5
    80003c72:	9f250513          	addi	a0,a0,-1550 # 80008660 <syscalls+0x198>
    80003c76:	ffffd097          	auipc	ra,0xffffd
    80003c7a:	8da080e7          	jalr	-1830(ra) # 80000550 <panic>
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003c7e:	40dc                	lw	a5,4(s1)
    80003c80:	0047d79b          	srliw	a5,a5,0x4
    80003c84:	00020597          	auipc	a1,0x20
    80003c88:	5a45a583          	lw	a1,1444(a1) # 80024228 <sb+0x18>
    80003c8c:	9dbd                	addw	a1,a1,a5
    80003c8e:	4088                	lw	a0,0(s1)
    80003c90:	fffff097          	auipc	ra,0xfffff
    80003c94:	5a6080e7          	jalr	1446(ra) # 80003236 <bread>
    80003c98:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003c9a:	05850593          	addi	a1,a0,88
    80003c9e:	40dc                	lw	a5,4(s1)
    80003ca0:	8bbd                	andi	a5,a5,15
    80003ca2:	079a                	slli	a5,a5,0x6
    80003ca4:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003ca6:	00059783          	lh	a5,0(a1)
    80003caa:	04f49623          	sh	a5,76(s1)
    ip->major = dip->major;
    80003cae:	00259783          	lh	a5,2(a1)
    80003cb2:	04f49723          	sh	a5,78(s1)
    ip->minor = dip->minor;
    80003cb6:	00459783          	lh	a5,4(a1)
    80003cba:	04f49823          	sh	a5,80(s1)
    ip->nlink = dip->nlink;
    80003cbe:	00659783          	lh	a5,6(a1)
    80003cc2:	04f49923          	sh	a5,82(s1)
    ip->size = dip->size;
    80003cc6:	459c                	lw	a5,8(a1)
    80003cc8:	c8fc                	sw	a5,84(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003cca:	03400613          	li	a2,52
    80003cce:	05b1                	addi	a1,a1,12
    80003cd0:	05848513          	addi	a0,s1,88
    80003cd4:	ffffd097          	auipc	ra,0xffffd
    80003cd8:	508080e7          	jalr	1288(ra) # 800011dc <memmove>
    brelse(bp);
    80003cdc:	854a                	mv	a0,s2
    80003cde:	00000097          	auipc	ra,0x0
    80003ce2:	876080e7          	jalr	-1930(ra) # 80003554 <brelse>
    ip->valid = 1;
    80003ce6:	4785                	li	a5,1
    80003ce8:	c4bc                	sw	a5,72(s1)
    if(ip->type == 0)
    80003cea:	04c49783          	lh	a5,76(s1)
    80003cee:	fbb5                	bnez	a5,80003c62 <ilock+0x24>
      panic("ilock: no type");
    80003cf0:	00005517          	auipc	a0,0x5
    80003cf4:	97850513          	addi	a0,a0,-1672 # 80008668 <syscalls+0x1a0>
    80003cf8:	ffffd097          	auipc	ra,0xffffd
    80003cfc:	858080e7          	jalr	-1960(ra) # 80000550 <panic>

0000000080003d00 <iunlock>:
{
    80003d00:	1101                	addi	sp,sp,-32
    80003d02:	ec06                	sd	ra,24(sp)
    80003d04:	e822                	sd	s0,16(sp)
    80003d06:	e426                	sd	s1,8(sp)
    80003d08:	e04a                	sd	s2,0(sp)
    80003d0a:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80003d0c:	c905                	beqz	a0,80003d3c <iunlock+0x3c>
    80003d0e:	84aa                	mv	s1,a0
    80003d10:	01050913          	addi	s2,a0,16
    80003d14:	854a                	mv	a0,s2
    80003d16:	00001097          	auipc	ra,0x1
    80003d1a:	c92080e7          	jalr	-878(ra) # 800049a8 <holdingsleep>
    80003d1e:	cd19                	beqz	a0,80003d3c <iunlock+0x3c>
    80003d20:	449c                	lw	a5,8(s1)
    80003d22:	00f05d63          	blez	a5,80003d3c <iunlock+0x3c>
  releasesleep(&ip->lock);
    80003d26:	854a                	mv	a0,s2
    80003d28:	00001097          	auipc	ra,0x1
    80003d2c:	c3c080e7          	jalr	-964(ra) # 80004964 <releasesleep>
}
    80003d30:	60e2                	ld	ra,24(sp)
    80003d32:	6442                	ld	s0,16(sp)
    80003d34:	64a2                	ld	s1,8(sp)
    80003d36:	6902                	ld	s2,0(sp)
    80003d38:	6105                	addi	sp,sp,32
    80003d3a:	8082                	ret
    panic("iunlock");
    80003d3c:	00005517          	auipc	a0,0x5
    80003d40:	93c50513          	addi	a0,a0,-1732 # 80008678 <syscalls+0x1b0>
    80003d44:	ffffd097          	auipc	ra,0xffffd
    80003d48:	80c080e7          	jalr	-2036(ra) # 80000550 <panic>

0000000080003d4c <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003d4c:	7179                	addi	sp,sp,-48
    80003d4e:	f406                	sd	ra,40(sp)
    80003d50:	f022                	sd	s0,32(sp)
    80003d52:	ec26                	sd	s1,24(sp)
    80003d54:	e84a                	sd	s2,16(sp)
    80003d56:	e44e                	sd	s3,8(sp)
    80003d58:	e052                	sd	s4,0(sp)
    80003d5a:	1800                	addi	s0,sp,48
    80003d5c:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80003d5e:	05850493          	addi	s1,a0,88
    80003d62:	08850913          	addi	s2,a0,136
    80003d66:	a021                	j	80003d6e <itrunc+0x22>
    80003d68:	0491                	addi	s1,s1,4
    80003d6a:	01248d63          	beq	s1,s2,80003d84 <itrunc+0x38>
    if(ip->addrs[i]){
    80003d6e:	408c                	lw	a1,0(s1)
    80003d70:	dde5                	beqz	a1,80003d68 <itrunc+0x1c>
      bfree(ip->dev, ip->addrs[i]);
    80003d72:	0009a503          	lw	a0,0(s3)
    80003d76:	00000097          	auipc	ra,0x0
    80003d7a:	90c080e7          	jalr	-1780(ra) # 80003682 <bfree>
      ip->addrs[i] = 0;
    80003d7e:	0004a023          	sw	zero,0(s1)
    80003d82:	b7dd                	j	80003d68 <itrunc+0x1c>
    }
  }

  if(ip->addrs[NDIRECT]){
    80003d84:	0889a583          	lw	a1,136(s3)
    80003d88:	e185                	bnez	a1,80003da8 <itrunc+0x5c>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003d8a:	0409aa23          	sw	zero,84(s3)
  iupdate(ip);
    80003d8e:	854e                	mv	a0,s3
    80003d90:	00000097          	auipc	ra,0x0
    80003d94:	de4080e7          	jalr	-540(ra) # 80003b74 <iupdate>
}
    80003d98:	70a2                	ld	ra,40(sp)
    80003d9a:	7402                	ld	s0,32(sp)
    80003d9c:	64e2                	ld	s1,24(sp)
    80003d9e:	6942                	ld	s2,16(sp)
    80003da0:	69a2                	ld	s3,8(sp)
    80003da2:	6a02                	ld	s4,0(sp)
    80003da4:	6145                	addi	sp,sp,48
    80003da6:	8082                	ret
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003da8:	0009a503          	lw	a0,0(s3)
    80003dac:	fffff097          	auipc	ra,0xfffff
    80003db0:	48a080e7          	jalr	1162(ra) # 80003236 <bread>
    80003db4:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80003db6:	05850493          	addi	s1,a0,88
    80003dba:	45850913          	addi	s2,a0,1112
    80003dbe:	a811                	j	80003dd2 <itrunc+0x86>
        bfree(ip->dev, a[j]);
    80003dc0:	0009a503          	lw	a0,0(s3)
    80003dc4:	00000097          	auipc	ra,0x0
    80003dc8:	8be080e7          	jalr	-1858(ra) # 80003682 <bfree>
    for(j = 0; j < NINDIRECT; j++){
    80003dcc:	0491                	addi	s1,s1,4
    80003dce:	01248563          	beq	s1,s2,80003dd8 <itrunc+0x8c>
      if(a[j])
    80003dd2:	408c                	lw	a1,0(s1)
    80003dd4:	dde5                	beqz	a1,80003dcc <itrunc+0x80>
    80003dd6:	b7ed                	j	80003dc0 <itrunc+0x74>
    brelse(bp);
    80003dd8:	8552                	mv	a0,s4
    80003dda:	fffff097          	auipc	ra,0xfffff
    80003dde:	77a080e7          	jalr	1914(ra) # 80003554 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003de2:	0889a583          	lw	a1,136(s3)
    80003de6:	0009a503          	lw	a0,0(s3)
    80003dea:	00000097          	auipc	ra,0x0
    80003dee:	898080e7          	jalr	-1896(ra) # 80003682 <bfree>
    ip->addrs[NDIRECT] = 0;
    80003df2:	0809a423          	sw	zero,136(s3)
    80003df6:	bf51                	j	80003d8a <itrunc+0x3e>

0000000080003df8 <iput>:
{
    80003df8:	1101                	addi	sp,sp,-32
    80003dfa:	ec06                	sd	ra,24(sp)
    80003dfc:	e822                	sd	s0,16(sp)
    80003dfe:	e426                	sd	s1,8(sp)
    80003e00:	e04a                	sd	s2,0(sp)
    80003e02:	1000                	addi	s0,sp,32
    80003e04:	84aa                	mv	s1,a0
  acquire(&icache.lock);
    80003e06:	00020517          	auipc	a0,0x20
    80003e0a:	42a50513          	addi	a0,a0,1066 # 80024230 <icache>
    80003e0e:	ffffd097          	auipc	ra,0xffffd
    80003e12:	f8e080e7          	jalr	-114(ra) # 80000d9c <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003e16:	4498                	lw	a4,8(s1)
    80003e18:	4785                	li	a5,1
    80003e1a:	02f70363          	beq	a4,a5,80003e40 <iput+0x48>
  ip->ref--;
    80003e1e:	449c                	lw	a5,8(s1)
    80003e20:	37fd                	addiw	a5,a5,-1
    80003e22:	c49c                	sw	a5,8(s1)
  release(&icache.lock);
    80003e24:	00020517          	auipc	a0,0x20
    80003e28:	40c50513          	addi	a0,a0,1036 # 80024230 <icache>
    80003e2c:	ffffd097          	auipc	ra,0xffffd
    80003e30:	040080e7          	jalr	64(ra) # 80000e6c <release>
}
    80003e34:	60e2                	ld	ra,24(sp)
    80003e36:	6442                	ld	s0,16(sp)
    80003e38:	64a2                	ld	s1,8(sp)
    80003e3a:	6902                	ld	s2,0(sp)
    80003e3c:	6105                	addi	sp,sp,32
    80003e3e:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003e40:	44bc                	lw	a5,72(s1)
    80003e42:	dff1                	beqz	a5,80003e1e <iput+0x26>
    80003e44:	05249783          	lh	a5,82(s1)
    80003e48:	fbf9                	bnez	a5,80003e1e <iput+0x26>
    acquiresleep(&ip->lock);
    80003e4a:	01048913          	addi	s2,s1,16
    80003e4e:	854a                	mv	a0,s2
    80003e50:	00001097          	auipc	ra,0x1
    80003e54:	abe080e7          	jalr	-1346(ra) # 8000490e <acquiresleep>
    release(&icache.lock);
    80003e58:	00020517          	auipc	a0,0x20
    80003e5c:	3d850513          	addi	a0,a0,984 # 80024230 <icache>
    80003e60:	ffffd097          	auipc	ra,0xffffd
    80003e64:	00c080e7          	jalr	12(ra) # 80000e6c <release>
    itrunc(ip);
    80003e68:	8526                	mv	a0,s1
    80003e6a:	00000097          	auipc	ra,0x0
    80003e6e:	ee2080e7          	jalr	-286(ra) # 80003d4c <itrunc>
    ip->type = 0;
    80003e72:	04049623          	sh	zero,76(s1)
    iupdate(ip);
    80003e76:	8526                	mv	a0,s1
    80003e78:	00000097          	auipc	ra,0x0
    80003e7c:	cfc080e7          	jalr	-772(ra) # 80003b74 <iupdate>
    ip->valid = 0;
    80003e80:	0404a423          	sw	zero,72(s1)
    releasesleep(&ip->lock);
    80003e84:	854a                	mv	a0,s2
    80003e86:	00001097          	auipc	ra,0x1
    80003e8a:	ade080e7          	jalr	-1314(ra) # 80004964 <releasesleep>
    acquire(&icache.lock);
    80003e8e:	00020517          	auipc	a0,0x20
    80003e92:	3a250513          	addi	a0,a0,930 # 80024230 <icache>
    80003e96:	ffffd097          	auipc	ra,0xffffd
    80003e9a:	f06080e7          	jalr	-250(ra) # 80000d9c <acquire>
    80003e9e:	b741                	j	80003e1e <iput+0x26>

0000000080003ea0 <iunlockput>:
{
    80003ea0:	1101                	addi	sp,sp,-32
    80003ea2:	ec06                	sd	ra,24(sp)
    80003ea4:	e822                	sd	s0,16(sp)
    80003ea6:	e426                	sd	s1,8(sp)
    80003ea8:	1000                	addi	s0,sp,32
    80003eaa:	84aa                	mv	s1,a0
  iunlock(ip);
    80003eac:	00000097          	auipc	ra,0x0
    80003eb0:	e54080e7          	jalr	-428(ra) # 80003d00 <iunlock>
  iput(ip);
    80003eb4:	8526                	mv	a0,s1
    80003eb6:	00000097          	auipc	ra,0x0
    80003eba:	f42080e7          	jalr	-190(ra) # 80003df8 <iput>
}
    80003ebe:	60e2                	ld	ra,24(sp)
    80003ec0:	6442                	ld	s0,16(sp)
    80003ec2:	64a2                	ld	s1,8(sp)
    80003ec4:	6105                	addi	sp,sp,32
    80003ec6:	8082                	ret

0000000080003ec8 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003ec8:	1141                	addi	sp,sp,-16
    80003eca:	e422                	sd	s0,8(sp)
    80003ecc:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003ece:	411c                	lw	a5,0(a0)
    80003ed0:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003ed2:	415c                	lw	a5,4(a0)
    80003ed4:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003ed6:	04c51783          	lh	a5,76(a0)
    80003eda:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003ede:	05251783          	lh	a5,82(a0)
    80003ee2:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003ee6:	05456783          	lwu	a5,84(a0)
    80003eea:	e99c                	sd	a5,16(a1)
}
    80003eec:	6422                	ld	s0,8(sp)
    80003eee:	0141                	addi	sp,sp,16
    80003ef0:	8082                	ret

0000000080003ef2 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003ef2:	497c                	lw	a5,84(a0)
    80003ef4:	0ed7e963          	bltu	a5,a3,80003fe6 <readi+0xf4>
{
    80003ef8:	7159                	addi	sp,sp,-112
    80003efa:	f486                	sd	ra,104(sp)
    80003efc:	f0a2                	sd	s0,96(sp)
    80003efe:	eca6                	sd	s1,88(sp)
    80003f00:	e8ca                	sd	s2,80(sp)
    80003f02:	e4ce                	sd	s3,72(sp)
    80003f04:	e0d2                	sd	s4,64(sp)
    80003f06:	fc56                	sd	s5,56(sp)
    80003f08:	f85a                	sd	s6,48(sp)
    80003f0a:	f45e                	sd	s7,40(sp)
    80003f0c:	f062                	sd	s8,32(sp)
    80003f0e:	ec66                	sd	s9,24(sp)
    80003f10:	e86a                	sd	s10,16(sp)
    80003f12:	e46e                	sd	s11,8(sp)
    80003f14:	1880                	addi	s0,sp,112
    80003f16:	8baa                	mv	s7,a0
    80003f18:	8c2e                	mv	s8,a1
    80003f1a:	8ab2                	mv	s5,a2
    80003f1c:	84b6                	mv	s1,a3
    80003f1e:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003f20:	9f35                	addw	a4,a4,a3
    return 0;
    80003f22:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80003f24:	0ad76063          	bltu	a4,a3,80003fc4 <readi+0xd2>
  if(off + n > ip->size)
    80003f28:	00e7f463          	bgeu	a5,a4,80003f30 <readi+0x3e>
    n = ip->size - off;
    80003f2c:	40d78b3b          	subw	s6,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003f30:	0a0b0963          	beqz	s6,80003fe2 <readi+0xf0>
    80003f34:	4981                	li	s3,0
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    m = min(n - tot, BSIZE - off%BSIZE);
    80003f36:	40000d13          	li	s10,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003f3a:	5cfd                	li	s9,-1
    80003f3c:	a82d                	j	80003f76 <readi+0x84>
    80003f3e:	020a1d93          	slli	s11,s4,0x20
    80003f42:	020ddd93          	srli	s11,s11,0x20
    80003f46:	05890613          	addi	a2,s2,88
    80003f4a:	86ee                	mv	a3,s11
    80003f4c:	963a                	add	a2,a2,a4
    80003f4e:	85d6                	mv	a1,s5
    80003f50:	8562                	mv	a0,s8
    80003f52:	fffff097          	auipc	ra,0xfffff
    80003f56:	904080e7          	jalr	-1788(ra) # 80002856 <either_copyout>
    80003f5a:	05950d63          	beq	a0,s9,80003fb4 <readi+0xc2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003f5e:	854a                	mv	a0,s2
    80003f60:	fffff097          	auipc	ra,0xfffff
    80003f64:	5f4080e7          	jalr	1524(ra) # 80003554 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003f68:	013a09bb          	addw	s3,s4,s3
    80003f6c:	009a04bb          	addw	s1,s4,s1
    80003f70:	9aee                	add	s5,s5,s11
    80003f72:	0569f763          	bgeu	s3,s6,80003fc0 <readi+0xce>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    80003f76:	000ba903          	lw	s2,0(s7)
    80003f7a:	00a4d59b          	srliw	a1,s1,0xa
    80003f7e:	855e                	mv	a0,s7
    80003f80:	00000097          	auipc	ra,0x0
    80003f84:	8b0080e7          	jalr	-1872(ra) # 80003830 <bmap>
    80003f88:	0005059b          	sext.w	a1,a0
    80003f8c:	854a                	mv	a0,s2
    80003f8e:	fffff097          	auipc	ra,0xfffff
    80003f92:	2a8080e7          	jalr	680(ra) # 80003236 <bread>
    80003f96:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003f98:	3ff4f713          	andi	a4,s1,1023
    80003f9c:	40ed07bb          	subw	a5,s10,a4
    80003fa0:	413b06bb          	subw	a3,s6,s3
    80003fa4:	8a3e                	mv	s4,a5
    80003fa6:	2781                	sext.w	a5,a5
    80003fa8:	0006861b          	sext.w	a2,a3
    80003fac:	f8f679e3          	bgeu	a2,a5,80003f3e <readi+0x4c>
    80003fb0:	8a36                	mv	s4,a3
    80003fb2:	b771                	j	80003f3e <readi+0x4c>
      brelse(bp);
    80003fb4:	854a                	mv	a0,s2
    80003fb6:	fffff097          	auipc	ra,0xfffff
    80003fba:	59e080e7          	jalr	1438(ra) # 80003554 <brelse>
      tot = -1;
    80003fbe:	59fd                	li	s3,-1
  }
  return tot;
    80003fc0:	0009851b          	sext.w	a0,s3
}
    80003fc4:	70a6                	ld	ra,104(sp)
    80003fc6:	7406                	ld	s0,96(sp)
    80003fc8:	64e6                	ld	s1,88(sp)
    80003fca:	6946                	ld	s2,80(sp)
    80003fcc:	69a6                	ld	s3,72(sp)
    80003fce:	6a06                	ld	s4,64(sp)
    80003fd0:	7ae2                	ld	s5,56(sp)
    80003fd2:	7b42                	ld	s6,48(sp)
    80003fd4:	7ba2                	ld	s7,40(sp)
    80003fd6:	7c02                	ld	s8,32(sp)
    80003fd8:	6ce2                	ld	s9,24(sp)
    80003fda:	6d42                	ld	s10,16(sp)
    80003fdc:	6da2                	ld	s11,8(sp)
    80003fde:	6165                	addi	sp,sp,112
    80003fe0:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003fe2:	89da                	mv	s3,s6
    80003fe4:	bff1                	j	80003fc0 <readi+0xce>
    return 0;
    80003fe6:	4501                	li	a0,0
}
    80003fe8:	8082                	ret

0000000080003fea <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003fea:	497c                	lw	a5,84(a0)
    80003fec:	10d7e763          	bltu	a5,a3,800040fa <writei+0x110>
{
    80003ff0:	7159                	addi	sp,sp,-112
    80003ff2:	f486                	sd	ra,104(sp)
    80003ff4:	f0a2                	sd	s0,96(sp)
    80003ff6:	eca6                	sd	s1,88(sp)
    80003ff8:	e8ca                	sd	s2,80(sp)
    80003ffa:	e4ce                	sd	s3,72(sp)
    80003ffc:	e0d2                	sd	s4,64(sp)
    80003ffe:	fc56                	sd	s5,56(sp)
    80004000:	f85a                	sd	s6,48(sp)
    80004002:	f45e                	sd	s7,40(sp)
    80004004:	f062                	sd	s8,32(sp)
    80004006:	ec66                	sd	s9,24(sp)
    80004008:	e86a                	sd	s10,16(sp)
    8000400a:	e46e                	sd	s11,8(sp)
    8000400c:	1880                	addi	s0,sp,112
    8000400e:	8baa                	mv	s7,a0
    80004010:	8c2e                	mv	s8,a1
    80004012:	8ab2                	mv	s5,a2
    80004014:	8936                	mv	s2,a3
    80004016:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80004018:	00e687bb          	addw	a5,a3,a4
    8000401c:	0ed7e163          	bltu	a5,a3,800040fe <writei+0x114>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80004020:	00043737          	lui	a4,0x43
    80004024:	0cf76f63          	bltu	a4,a5,80004102 <writei+0x118>
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80004028:	0a0b0863          	beqz	s6,800040d8 <writei+0xee>
    8000402c:	4a01                	li	s4,0
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    m = min(n - tot, BSIZE - off%BSIZE);
    8000402e:	40000d13          	li	s10,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80004032:	5cfd                	li	s9,-1
    80004034:	a091                	j	80004078 <writei+0x8e>
    80004036:	02099d93          	slli	s11,s3,0x20
    8000403a:	020ddd93          	srli	s11,s11,0x20
    8000403e:	05848513          	addi	a0,s1,88
    80004042:	86ee                	mv	a3,s11
    80004044:	8656                	mv	a2,s5
    80004046:	85e2                	mv	a1,s8
    80004048:	953a                	add	a0,a0,a4
    8000404a:	fffff097          	auipc	ra,0xfffff
    8000404e:	862080e7          	jalr	-1950(ra) # 800028ac <either_copyin>
    80004052:	07950263          	beq	a0,s9,800040b6 <writei+0xcc>
      brelse(bp);
      n = -1;
      break;
    }
    log_write(bp);
    80004056:	8526                	mv	a0,s1
    80004058:	00000097          	auipc	ra,0x0
    8000405c:	78e080e7          	jalr	1934(ra) # 800047e6 <log_write>
    brelse(bp);
    80004060:	8526                	mv	a0,s1
    80004062:	fffff097          	auipc	ra,0xfffff
    80004066:	4f2080e7          	jalr	1266(ra) # 80003554 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    8000406a:	01498a3b          	addw	s4,s3,s4
    8000406e:	0129893b          	addw	s2,s3,s2
    80004072:	9aee                	add	s5,s5,s11
    80004074:	056a7763          	bgeu	s4,s6,800040c2 <writei+0xd8>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
    80004078:	000ba483          	lw	s1,0(s7)
    8000407c:	00a9559b          	srliw	a1,s2,0xa
    80004080:	855e                	mv	a0,s7
    80004082:	fffff097          	auipc	ra,0xfffff
    80004086:	7ae080e7          	jalr	1966(ra) # 80003830 <bmap>
    8000408a:	0005059b          	sext.w	a1,a0
    8000408e:	8526                	mv	a0,s1
    80004090:	fffff097          	auipc	ra,0xfffff
    80004094:	1a6080e7          	jalr	422(ra) # 80003236 <bread>
    80004098:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    8000409a:	3ff97713          	andi	a4,s2,1023
    8000409e:	40ed07bb          	subw	a5,s10,a4
    800040a2:	414b06bb          	subw	a3,s6,s4
    800040a6:	89be                	mv	s3,a5
    800040a8:	2781                	sext.w	a5,a5
    800040aa:	0006861b          	sext.w	a2,a3
    800040ae:	f8f674e3          	bgeu	a2,a5,80004036 <writei+0x4c>
    800040b2:	89b6                	mv	s3,a3
    800040b4:	b749                	j	80004036 <writei+0x4c>
      brelse(bp);
    800040b6:	8526                	mv	a0,s1
    800040b8:	fffff097          	auipc	ra,0xfffff
    800040bc:	49c080e7          	jalr	1180(ra) # 80003554 <brelse>
      n = -1;
    800040c0:	5b7d                	li	s6,-1
  }

  if(n > 0){
    if(off > ip->size)
    800040c2:	054ba783          	lw	a5,84(s7)
    800040c6:	0127f463          	bgeu	a5,s2,800040ce <writei+0xe4>
      ip->size = off;
    800040ca:	052baa23          	sw	s2,84(s7)
    // write the i-node back to disk even if the size didn't change
    // because the loop above might have called bmap() and added a new
    // block to ip->addrs[].
    iupdate(ip);
    800040ce:	855e                	mv	a0,s7
    800040d0:	00000097          	auipc	ra,0x0
    800040d4:	aa4080e7          	jalr	-1372(ra) # 80003b74 <iupdate>
  }

  return n;
    800040d8:	000b051b          	sext.w	a0,s6
}
    800040dc:	70a6                	ld	ra,104(sp)
    800040de:	7406                	ld	s0,96(sp)
    800040e0:	64e6                	ld	s1,88(sp)
    800040e2:	6946                	ld	s2,80(sp)
    800040e4:	69a6                	ld	s3,72(sp)
    800040e6:	6a06                	ld	s4,64(sp)
    800040e8:	7ae2                	ld	s5,56(sp)
    800040ea:	7b42                	ld	s6,48(sp)
    800040ec:	7ba2                	ld	s7,40(sp)
    800040ee:	7c02                	ld	s8,32(sp)
    800040f0:	6ce2                	ld	s9,24(sp)
    800040f2:	6d42                	ld	s10,16(sp)
    800040f4:	6da2                	ld	s11,8(sp)
    800040f6:	6165                	addi	sp,sp,112
    800040f8:	8082                	ret
    return -1;
    800040fa:	557d                	li	a0,-1
}
    800040fc:	8082                	ret
    return -1;
    800040fe:	557d                	li	a0,-1
    80004100:	bff1                	j	800040dc <writei+0xf2>
    return -1;
    80004102:	557d                	li	a0,-1
    80004104:	bfe1                	j	800040dc <writei+0xf2>

0000000080004106 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80004106:	1141                	addi	sp,sp,-16
    80004108:	e406                	sd	ra,8(sp)
    8000410a:	e022                	sd	s0,0(sp)
    8000410c:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    8000410e:	4639                	li	a2,14
    80004110:	ffffd097          	auipc	ra,0xffffd
    80004114:	148080e7          	jalr	328(ra) # 80001258 <strncmp>
}
    80004118:	60a2                	ld	ra,8(sp)
    8000411a:	6402                	ld	s0,0(sp)
    8000411c:	0141                	addi	sp,sp,16
    8000411e:	8082                	ret

0000000080004120 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80004120:	7139                	addi	sp,sp,-64
    80004122:	fc06                	sd	ra,56(sp)
    80004124:	f822                	sd	s0,48(sp)
    80004126:	f426                	sd	s1,40(sp)
    80004128:	f04a                	sd	s2,32(sp)
    8000412a:	ec4e                	sd	s3,24(sp)
    8000412c:	e852                	sd	s4,16(sp)
    8000412e:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80004130:	04c51703          	lh	a4,76(a0)
    80004134:	4785                	li	a5,1
    80004136:	00f71a63          	bne	a4,a5,8000414a <dirlookup+0x2a>
    8000413a:	892a                	mv	s2,a0
    8000413c:	89ae                	mv	s3,a1
    8000413e:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    80004140:	497c                	lw	a5,84(a0)
    80004142:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80004144:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80004146:	e79d                	bnez	a5,80004174 <dirlookup+0x54>
    80004148:	a8a5                	j	800041c0 <dirlookup+0xa0>
    panic("dirlookup not DIR");
    8000414a:	00004517          	auipc	a0,0x4
    8000414e:	53650513          	addi	a0,a0,1334 # 80008680 <syscalls+0x1b8>
    80004152:	ffffc097          	auipc	ra,0xffffc
    80004156:	3fe080e7          	jalr	1022(ra) # 80000550 <panic>
      panic("dirlookup read");
    8000415a:	00004517          	auipc	a0,0x4
    8000415e:	53e50513          	addi	a0,a0,1342 # 80008698 <syscalls+0x1d0>
    80004162:	ffffc097          	auipc	ra,0xffffc
    80004166:	3ee080e7          	jalr	1006(ra) # 80000550 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    8000416a:	24c1                	addiw	s1,s1,16
    8000416c:	05492783          	lw	a5,84(s2)
    80004170:	04f4f763          	bgeu	s1,a5,800041be <dirlookup+0x9e>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004174:	4741                	li	a4,16
    80004176:	86a6                	mv	a3,s1
    80004178:	fc040613          	addi	a2,s0,-64
    8000417c:	4581                	li	a1,0
    8000417e:	854a                	mv	a0,s2
    80004180:	00000097          	auipc	ra,0x0
    80004184:	d72080e7          	jalr	-654(ra) # 80003ef2 <readi>
    80004188:	47c1                	li	a5,16
    8000418a:	fcf518e3          	bne	a0,a5,8000415a <dirlookup+0x3a>
    if(de.inum == 0)
    8000418e:	fc045783          	lhu	a5,-64(s0)
    80004192:	dfe1                	beqz	a5,8000416a <dirlookup+0x4a>
    if(namecmp(name, de.name) == 0){
    80004194:	fc240593          	addi	a1,s0,-62
    80004198:	854e                	mv	a0,s3
    8000419a:	00000097          	auipc	ra,0x0
    8000419e:	f6c080e7          	jalr	-148(ra) # 80004106 <namecmp>
    800041a2:	f561                	bnez	a0,8000416a <dirlookup+0x4a>
      if(poff)
    800041a4:	000a0463          	beqz	s4,800041ac <dirlookup+0x8c>
        *poff = off;
    800041a8:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    800041ac:	fc045583          	lhu	a1,-64(s0)
    800041b0:	00092503          	lw	a0,0(s2)
    800041b4:	fffff097          	auipc	ra,0xfffff
    800041b8:	756080e7          	jalr	1878(ra) # 8000390a <iget>
    800041bc:	a011                	j	800041c0 <dirlookup+0xa0>
  return 0;
    800041be:	4501                	li	a0,0
}
    800041c0:	70e2                	ld	ra,56(sp)
    800041c2:	7442                	ld	s0,48(sp)
    800041c4:	74a2                	ld	s1,40(sp)
    800041c6:	7902                	ld	s2,32(sp)
    800041c8:	69e2                	ld	s3,24(sp)
    800041ca:	6a42                	ld	s4,16(sp)
    800041cc:	6121                	addi	sp,sp,64
    800041ce:	8082                	ret

00000000800041d0 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    800041d0:	711d                	addi	sp,sp,-96
    800041d2:	ec86                	sd	ra,88(sp)
    800041d4:	e8a2                	sd	s0,80(sp)
    800041d6:	e4a6                	sd	s1,72(sp)
    800041d8:	e0ca                	sd	s2,64(sp)
    800041da:	fc4e                	sd	s3,56(sp)
    800041dc:	f852                	sd	s4,48(sp)
    800041de:	f456                	sd	s5,40(sp)
    800041e0:	f05a                	sd	s6,32(sp)
    800041e2:	ec5e                	sd	s7,24(sp)
    800041e4:	e862                	sd	s8,16(sp)
    800041e6:	e466                	sd	s9,8(sp)
    800041e8:	1080                	addi	s0,sp,96
    800041ea:	84aa                	mv	s1,a0
    800041ec:	8b2e                	mv	s6,a1
    800041ee:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    800041f0:	00054703          	lbu	a4,0(a0)
    800041f4:	02f00793          	li	a5,47
    800041f8:	02f70363          	beq	a4,a5,8000421e <namex+0x4e>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    800041fc:	ffffe097          	auipc	ra,0xffffe
    80004200:	be8080e7          	jalr	-1048(ra) # 80001de4 <myproc>
    80004204:	15853503          	ld	a0,344(a0)
    80004208:	00000097          	auipc	ra,0x0
    8000420c:	9f8080e7          	jalr	-1544(ra) # 80003c00 <idup>
    80004210:	89aa                	mv	s3,a0
  while(*path == '/')
    80004212:	02f00913          	li	s2,47
  len = path - s;
    80004216:	4b81                	li	s7,0
  if(len >= DIRSIZ)
    80004218:	4cb5                	li	s9,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    8000421a:	4c05                	li	s8,1
    8000421c:	a865                	j	800042d4 <namex+0x104>
    ip = iget(ROOTDEV, ROOTINO);
    8000421e:	4585                	li	a1,1
    80004220:	4505                	li	a0,1
    80004222:	fffff097          	auipc	ra,0xfffff
    80004226:	6e8080e7          	jalr	1768(ra) # 8000390a <iget>
    8000422a:	89aa                	mv	s3,a0
    8000422c:	b7dd                	j	80004212 <namex+0x42>
      iunlockput(ip);
    8000422e:	854e                	mv	a0,s3
    80004230:	00000097          	auipc	ra,0x0
    80004234:	c70080e7          	jalr	-912(ra) # 80003ea0 <iunlockput>
      return 0;
    80004238:	4981                	li	s3,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    8000423a:	854e                	mv	a0,s3
    8000423c:	60e6                	ld	ra,88(sp)
    8000423e:	6446                	ld	s0,80(sp)
    80004240:	64a6                	ld	s1,72(sp)
    80004242:	6906                	ld	s2,64(sp)
    80004244:	79e2                	ld	s3,56(sp)
    80004246:	7a42                	ld	s4,48(sp)
    80004248:	7aa2                	ld	s5,40(sp)
    8000424a:	7b02                	ld	s6,32(sp)
    8000424c:	6be2                	ld	s7,24(sp)
    8000424e:	6c42                	ld	s8,16(sp)
    80004250:	6ca2                	ld	s9,8(sp)
    80004252:	6125                	addi	sp,sp,96
    80004254:	8082                	ret
      iunlock(ip);
    80004256:	854e                	mv	a0,s3
    80004258:	00000097          	auipc	ra,0x0
    8000425c:	aa8080e7          	jalr	-1368(ra) # 80003d00 <iunlock>
      return ip;
    80004260:	bfe9                	j	8000423a <namex+0x6a>
      iunlockput(ip);
    80004262:	854e                	mv	a0,s3
    80004264:	00000097          	auipc	ra,0x0
    80004268:	c3c080e7          	jalr	-964(ra) # 80003ea0 <iunlockput>
      return 0;
    8000426c:	89d2                	mv	s3,s4
    8000426e:	b7f1                	j	8000423a <namex+0x6a>
  len = path - s;
    80004270:	40b48633          	sub	a2,s1,a1
    80004274:	00060a1b          	sext.w	s4,a2
  if(len >= DIRSIZ)
    80004278:	094cd463          	bge	s9,s4,80004300 <namex+0x130>
    memmove(name, s, DIRSIZ);
    8000427c:	4639                	li	a2,14
    8000427e:	8556                	mv	a0,s5
    80004280:	ffffd097          	auipc	ra,0xffffd
    80004284:	f5c080e7          	jalr	-164(ra) # 800011dc <memmove>
  while(*path == '/')
    80004288:	0004c783          	lbu	a5,0(s1)
    8000428c:	01279763          	bne	a5,s2,8000429a <namex+0xca>
    path++;
    80004290:	0485                	addi	s1,s1,1
  while(*path == '/')
    80004292:	0004c783          	lbu	a5,0(s1)
    80004296:	ff278de3          	beq	a5,s2,80004290 <namex+0xc0>
    ilock(ip);
    8000429a:	854e                	mv	a0,s3
    8000429c:	00000097          	auipc	ra,0x0
    800042a0:	9a2080e7          	jalr	-1630(ra) # 80003c3e <ilock>
    if(ip->type != T_DIR){
    800042a4:	04c99783          	lh	a5,76(s3)
    800042a8:	f98793e3          	bne	a5,s8,8000422e <namex+0x5e>
    if(nameiparent && *path == '\0'){
    800042ac:	000b0563          	beqz	s6,800042b6 <namex+0xe6>
    800042b0:	0004c783          	lbu	a5,0(s1)
    800042b4:	d3cd                	beqz	a5,80004256 <namex+0x86>
    if((next = dirlookup(ip, name, 0)) == 0){
    800042b6:	865e                	mv	a2,s7
    800042b8:	85d6                	mv	a1,s5
    800042ba:	854e                	mv	a0,s3
    800042bc:	00000097          	auipc	ra,0x0
    800042c0:	e64080e7          	jalr	-412(ra) # 80004120 <dirlookup>
    800042c4:	8a2a                	mv	s4,a0
    800042c6:	dd51                	beqz	a0,80004262 <namex+0x92>
    iunlockput(ip);
    800042c8:	854e                	mv	a0,s3
    800042ca:	00000097          	auipc	ra,0x0
    800042ce:	bd6080e7          	jalr	-1066(ra) # 80003ea0 <iunlockput>
    ip = next;
    800042d2:	89d2                	mv	s3,s4
  while(*path == '/')
    800042d4:	0004c783          	lbu	a5,0(s1)
    800042d8:	05279763          	bne	a5,s2,80004326 <namex+0x156>
    path++;
    800042dc:	0485                	addi	s1,s1,1
  while(*path == '/')
    800042de:	0004c783          	lbu	a5,0(s1)
    800042e2:	ff278de3          	beq	a5,s2,800042dc <namex+0x10c>
  if(*path == 0)
    800042e6:	c79d                	beqz	a5,80004314 <namex+0x144>
    path++;
    800042e8:	85a6                	mv	a1,s1
  len = path - s;
    800042ea:	8a5e                	mv	s4,s7
    800042ec:	865e                	mv	a2,s7
  while(*path != '/' && *path != 0)
    800042ee:	01278963          	beq	a5,s2,80004300 <namex+0x130>
    800042f2:	dfbd                	beqz	a5,80004270 <namex+0xa0>
    path++;
    800042f4:	0485                	addi	s1,s1,1
  while(*path != '/' && *path != 0)
    800042f6:	0004c783          	lbu	a5,0(s1)
    800042fa:	ff279ce3          	bne	a5,s2,800042f2 <namex+0x122>
    800042fe:	bf8d                	j	80004270 <namex+0xa0>
    memmove(name, s, len);
    80004300:	2601                	sext.w	a2,a2
    80004302:	8556                	mv	a0,s5
    80004304:	ffffd097          	auipc	ra,0xffffd
    80004308:	ed8080e7          	jalr	-296(ra) # 800011dc <memmove>
    name[len] = 0;
    8000430c:	9a56                	add	s4,s4,s5
    8000430e:	000a0023          	sb	zero,0(s4)
    80004312:	bf9d                	j	80004288 <namex+0xb8>
  if(nameiparent){
    80004314:	f20b03e3          	beqz	s6,8000423a <namex+0x6a>
    iput(ip);
    80004318:	854e                	mv	a0,s3
    8000431a:	00000097          	auipc	ra,0x0
    8000431e:	ade080e7          	jalr	-1314(ra) # 80003df8 <iput>
    return 0;
    80004322:	4981                	li	s3,0
    80004324:	bf19                	j	8000423a <namex+0x6a>
  if(*path == 0)
    80004326:	d7fd                	beqz	a5,80004314 <namex+0x144>
  while(*path != '/' && *path != 0)
    80004328:	0004c783          	lbu	a5,0(s1)
    8000432c:	85a6                	mv	a1,s1
    8000432e:	b7d1                	j	800042f2 <namex+0x122>

0000000080004330 <dirlink>:
{
    80004330:	7139                	addi	sp,sp,-64
    80004332:	fc06                	sd	ra,56(sp)
    80004334:	f822                	sd	s0,48(sp)
    80004336:	f426                	sd	s1,40(sp)
    80004338:	f04a                	sd	s2,32(sp)
    8000433a:	ec4e                	sd	s3,24(sp)
    8000433c:	e852                	sd	s4,16(sp)
    8000433e:	0080                	addi	s0,sp,64
    80004340:	892a                	mv	s2,a0
    80004342:	8a2e                	mv	s4,a1
    80004344:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80004346:	4601                	li	a2,0
    80004348:	00000097          	auipc	ra,0x0
    8000434c:	dd8080e7          	jalr	-552(ra) # 80004120 <dirlookup>
    80004350:	e93d                	bnez	a0,800043c6 <dirlink+0x96>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80004352:	05492483          	lw	s1,84(s2)
    80004356:	c49d                	beqz	s1,80004384 <dirlink+0x54>
    80004358:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000435a:	4741                	li	a4,16
    8000435c:	86a6                	mv	a3,s1
    8000435e:	fc040613          	addi	a2,s0,-64
    80004362:	4581                	li	a1,0
    80004364:	854a                	mv	a0,s2
    80004366:	00000097          	auipc	ra,0x0
    8000436a:	b8c080e7          	jalr	-1140(ra) # 80003ef2 <readi>
    8000436e:	47c1                	li	a5,16
    80004370:	06f51163          	bne	a0,a5,800043d2 <dirlink+0xa2>
    if(de.inum == 0)
    80004374:	fc045783          	lhu	a5,-64(s0)
    80004378:	c791                	beqz	a5,80004384 <dirlink+0x54>
  for(off = 0; off < dp->size; off += sizeof(de)){
    8000437a:	24c1                	addiw	s1,s1,16
    8000437c:	05492783          	lw	a5,84(s2)
    80004380:	fcf4ede3          	bltu	s1,a5,8000435a <dirlink+0x2a>
  strncpy(de.name, name, DIRSIZ);
    80004384:	4639                	li	a2,14
    80004386:	85d2                	mv	a1,s4
    80004388:	fc240513          	addi	a0,s0,-62
    8000438c:	ffffd097          	auipc	ra,0xffffd
    80004390:	f08080e7          	jalr	-248(ra) # 80001294 <strncpy>
  de.inum = inum;
    80004394:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004398:	4741                	li	a4,16
    8000439a:	86a6                	mv	a3,s1
    8000439c:	fc040613          	addi	a2,s0,-64
    800043a0:	4581                	li	a1,0
    800043a2:	854a                	mv	a0,s2
    800043a4:	00000097          	auipc	ra,0x0
    800043a8:	c46080e7          	jalr	-954(ra) # 80003fea <writei>
    800043ac:	872a                	mv	a4,a0
    800043ae:	47c1                	li	a5,16
  return 0;
    800043b0:	4501                	li	a0,0
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800043b2:	02f71863          	bne	a4,a5,800043e2 <dirlink+0xb2>
}
    800043b6:	70e2                	ld	ra,56(sp)
    800043b8:	7442                	ld	s0,48(sp)
    800043ba:	74a2                	ld	s1,40(sp)
    800043bc:	7902                	ld	s2,32(sp)
    800043be:	69e2                	ld	s3,24(sp)
    800043c0:	6a42                	ld	s4,16(sp)
    800043c2:	6121                	addi	sp,sp,64
    800043c4:	8082                	ret
    iput(ip);
    800043c6:	00000097          	auipc	ra,0x0
    800043ca:	a32080e7          	jalr	-1486(ra) # 80003df8 <iput>
    return -1;
    800043ce:	557d                	li	a0,-1
    800043d0:	b7dd                	j	800043b6 <dirlink+0x86>
      panic("dirlink read");
    800043d2:	00004517          	auipc	a0,0x4
    800043d6:	2d650513          	addi	a0,a0,726 # 800086a8 <syscalls+0x1e0>
    800043da:	ffffc097          	auipc	ra,0xffffc
    800043de:	176080e7          	jalr	374(ra) # 80000550 <panic>
    panic("dirlink");
    800043e2:	00004517          	auipc	a0,0x4
    800043e6:	3e650513          	addi	a0,a0,998 # 800087c8 <syscalls+0x300>
    800043ea:	ffffc097          	auipc	ra,0xffffc
    800043ee:	166080e7          	jalr	358(ra) # 80000550 <panic>

00000000800043f2 <namei>:

struct inode*
namei(char *path)
{
    800043f2:	1101                	addi	sp,sp,-32
    800043f4:	ec06                	sd	ra,24(sp)
    800043f6:	e822                	sd	s0,16(sp)
    800043f8:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    800043fa:	fe040613          	addi	a2,s0,-32
    800043fe:	4581                	li	a1,0
    80004400:	00000097          	auipc	ra,0x0
    80004404:	dd0080e7          	jalr	-560(ra) # 800041d0 <namex>
}
    80004408:	60e2                	ld	ra,24(sp)
    8000440a:	6442                	ld	s0,16(sp)
    8000440c:	6105                	addi	sp,sp,32
    8000440e:	8082                	ret

0000000080004410 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80004410:	1141                	addi	sp,sp,-16
    80004412:	e406                	sd	ra,8(sp)
    80004414:	e022                	sd	s0,0(sp)
    80004416:	0800                	addi	s0,sp,16
    80004418:	862e                	mv	a2,a1
  return namex(path, 1, name);
    8000441a:	4585                	li	a1,1
    8000441c:	00000097          	auipc	ra,0x0
    80004420:	db4080e7          	jalr	-588(ra) # 800041d0 <namex>
}
    80004424:	60a2                	ld	ra,8(sp)
    80004426:	6402                	ld	s0,0(sp)
    80004428:	0141                	addi	sp,sp,16
    8000442a:	8082                	ret

000000008000442c <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    8000442c:	1101                	addi	sp,sp,-32
    8000442e:	ec06                	sd	ra,24(sp)
    80004430:	e822                	sd	s0,16(sp)
    80004432:	e426                	sd	s1,8(sp)
    80004434:	e04a                	sd	s2,0(sp)
    80004436:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80004438:	00022917          	auipc	s2,0x22
    8000443c:	a3890913          	addi	s2,s2,-1480 # 80025e70 <log>
    80004440:	02092583          	lw	a1,32(s2)
    80004444:	03092503          	lw	a0,48(s2)
    80004448:	fffff097          	auipc	ra,0xfffff
    8000444c:	dee080e7          	jalr	-530(ra) # 80003236 <bread>
    80004450:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80004452:	03492683          	lw	a3,52(s2)
    80004456:	cd34                	sw	a3,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80004458:	02d05763          	blez	a3,80004486 <write_head+0x5a>
    8000445c:	00022797          	auipc	a5,0x22
    80004460:	a4c78793          	addi	a5,a5,-1460 # 80025ea8 <log+0x38>
    80004464:	05c50713          	addi	a4,a0,92
    80004468:	36fd                	addiw	a3,a3,-1
    8000446a:	1682                	slli	a3,a3,0x20
    8000446c:	9281                	srli	a3,a3,0x20
    8000446e:	068a                	slli	a3,a3,0x2
    80004470:	00022617          	auipc	a2,0x22
    80004474:	a3c60613          	addi	a2,a2,-1476 # 80025eac <log+0x3c>
    80004478:	96b2                	add	a3,a3,a2
    hb->block[i] = log.lh.block[i];
    8000447a:	4390                	lw	a2,0(a5)
    8000447c:	c310                	sw	a2,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    8000447e:	0791                	addi	a5,a5,4
    80004480:	0711                	addi	a4,a4,4
    80004482:	fed79ce3          	bne	a5,a3,8000447a <write_head+0x4e>
  }
  bwrite(buf);
    80004486:	8526                	mv	a0,s1
    80004488:	fffff097          	auipc	ra,0xfffff
    8000448c:	08e080e7          	jalr	142(ra) # 80003516 <bwrite>
  brelse(buf);
    80004490:	8526                	mv	a0,s1
    80004492:	fffff097          	auipc	ra,0xfffff
    80004496:	0c2080e7          	jalr	194(ra) # 80003554 <brelse>
}
    8000449a:	60e2                	ld	ra,24(sp)
    8000449c:	6442                	ld	s0,16(sp)
    8000449e:	64a2                	ld	s1,8(sp)
    800044a0:	6902                	ld	s2,0(sp)
    800044a2:	6105                	addi	sp,sp,32
    800044a4:	8082                	ret

00000000800044a6 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    800044a6:	00022797          	auipc	a5,0x22
    800044aa:	9fe7a783          	lw	a5,-1538(a5) # 80025ea4 <log+0x34>
    800044ae:	0af05d63          	blez	a5,80004568 <install_trans+0xc2>
{
    800044b2:	7139                	addi	sp,sp,-64
    800044b4:	fc06                	sd	ra,56(sp)
    800044b6:	f822                	sd	s0,48(sp)
    800044b8:	f426                	sd	s1,40(sp)
    800044ba:	f04a                	sd	s2,32(sp)
    800044bc:	ec4e                	sd	s3,24(sp)
    800044be:	e852                	sd	s4,16(sp)
    800044c0:	e456                	sd	s5,8(sp)
    800044c2:	e05a                	sd	s6,0(sp)
    800044c4:	0080                	addi	s0,sp,64
    800044c6:	8b2a                	mv	s6,a0
    800044c8:	00022a97          	auipc	s5,0x22
    800044cc:	9e0a8a93          	addi	s5,s5,-1568 # 80025ea8 <log+0x38>
  for (tail = 0; tail < log.lh.n; tail++) {
    800044d0:	4a01                	li	s4,0
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    800044d2:	00022997          	auipc	s3,0x22
    800044d6:	99e98993          	addi	s3,s3,-1634 # 80025e70 <log>
    800044da:	a035                	j	80004506 <install_trans+0x60>
      bunpin(dbuf);
    800044dc:	8526                	mv	a0,s1
    800044de:	fffff097          	auipc	ra,0xfffff
    800044e2:	154080e7          	jalr	340(ra) # 80003632 <bunpin>
    brelse(lbuf);
    800044e6:	854a                	mv	a0,s2
    800044e8:	fffff097          	auipc	ra,0xfffff
    800044ec:	06c080e7          	jalr	108(ra) # 80003554 <brelse>
    brelse(dbuf);
    800044f0:	8526                	mv	a0,s1
    800044f2:	fffff097          	auipc	ra,0xfffff
    800044f6:	062080e7          	jalr	98(ra) # 80003554 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800044fa:	2a05                	addiw	s4,s4,1
    800044fc:	0a91                	addi	s5,s5,4
    800044fe:	0349a783          	lw	a5,52(s3)
    80004502:	04fa5963          	bge	s4,a5,80004554 <install_trans+0xae>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80004506:	0209a583          	lw	a1,32(s3)
    8000450a:	014585bb          	addw	a1,a1,s4
    8000450e:	2585                	addiw	a1,a1,1
    80004510:	0309a503          	lw	a0,48(s3)
    80004514:	fffff097          	auipc	ra,0xfffff
    80004518:	d22080e7          	jalr	-734(ra) # 80003236 <bread>
    8000451c:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    8000451e:	000aa583          	lw	a1,0(s5)
    80004522:	0309a503          	lw	a0,48(s3)
    80004526:	fffff097          	auipc	ra,0xfffff
    8000452a:	d10080e7          	jalr	-752(ra) # 80003236 <bread>
    8000452e:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80004530:	40000613          	li	a2,1024
    80004534:	05890593          	addi	a1,s2,88
    80004538:	05850513          	addi	a0,a0,88
    8000453c:	ffffd097          	auipc	ra,0xffffd
    80004540:	ca0080e7          	jalr	-864(ra) # 800011dc <memmove>
    bwrite(dbuf);  // write dst to disk
    80004544:	8526                	mv	a0,s1
    80004546:	fffff097          	auipc	ra,0xfffff
    8000454a:	fd0080e7          	jalr	-48(ra) # 80003516 <bwrite>
    if(recovering == 0)
    8000454e:	f80b1ce3          	bnez	s6,800044e6 <install_trans+0x40>
    80004552:	b769                	j	800044dc <install_trans+0x36>
}
    80004554:	70e2                	ld	ra,56(sp)
    80004556:	7442                	ld	s0,48(sp)
    80004558:	74a2                	ld	s1,40(sp)
    8000455a:	7902                	ld	s2,32(sp)
    8000455c:	69e2                	ld	s3,24(sp)
    8000455e:	6a42                	ld	s4,16(sp)
    80004560:	6aa2                	ld	s5,8(sp)
    80004562:	6b02                	ld	s6,0(sp)
    80004564:	6121                	addi	sp,sp,64
    80004566:	8082                	ret
    80004568:	8082                	ret

000000008000456a <initlog>:
{
    8000456a:	7179                	addi	sp,sp,-48
    8000456c:	f406                	sd	ra,40(sp)
    8000456e:	f022                	sd	s0,32(sp)
    80004570:	ec26                	sd	s1,24(sp)
    80004572:	e84a                	sd	s2,16(sp)
    80004574:	e44e                	sd	s3,8(sp)
    80004576:	1800                	addi	s0,sp,48
    80004578:	892a                	mv	s2,a0
    8000457a:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    8000457c:	00022497          	auipc	s1,0x22
    80004580:	8f448493          	addi	s1,s1,-1804 # 80025e70 <log>
    80004584:	00004597          	auipc	a1,0x4
    80004588:	13458593          	addi	a1,a1,308 # 800086b8 <syscalls+0x1f0>
    8000458c:	8526                	mv	a0,s1
    8000458e:	ffffd097          	auipc	ra,0xffffd
    80004592:	98a080e7          	jalr	-1654(ra) # 80000f18 <initlock>
  log.start = sb->logstart;
    80004596:	0149a583          	lw	a1,20(s3)
    8000459a:	d08c                	sw	a1,32(s1)
  log.size = sb->nlog;
    8000459c:	0109a783          	lw	a5,16(s3)
    800045a0:	d0dc                	sw	a5,36(s1)
  log.dev = dev;
    800045a2:	0324a823          	sw	s2,48(s1)
  struct buf *buf = bread(log.dev, log.start);
    800045a6:	854a                	mv	a0,s2
    800045a8:	fffff097          	auipc	ra,0xfffff
    800045ac:	c8e080e7          	jalr	-882(ra) # 80003236 <bread>
  log.lh.n = lh->n;
    800045b0:	4d3c                	lw	a5,88(a0)
    800045b2:	d8dc                	sw	a5,52(s1)
  for (i = 0; i < log.lh.n; i++) {
    800045b4:	02f05563          	blez	a5,800045de <initlog+0x74>
    800045b8:	05c50713          	addi	a4,a0,92
    800045bc:	00022697          	auipc	a3,0x22
    800045c0:	8ec68693          	addi	a3,a3,-1812 # 80025ea8 <log+0x38>
    800045c4:	37fd                	addiw	a5,a5,-1
    800045c6:	1782                	slli	a5,a5,0x20
    800045c8:	9381                	srli	a5,a5,0x20
    800045ca:	078a                	slli	a5,a5,0x2
    800045cc:	06050613          	addi	a2,a0,96
    800045d0:	97b2                	add	a5,a5,a2
    log.lh.block[i] = lh->block[i];
    800045d2:	4310                	lw	a2,0(a4)
    800045d4:	c290                	sw	a2,0(a3)
  for (i = 0; i < log.lh.n; i++) {
    800045d6:	0711                	addi	a4,a4,4
    800045d8:	0691                	addi	a3,a3,4
    800045da:	fef71ce3          	bne	a4,a5,800045d2 <initlog+0x68>
  brelse(buf);
    800045de:	fffff097          	auipc	ra,0xfffff
    800045e2:	f76080e7          	jalr	-138(ra) # 80003554 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    800045e6:	4505                	li	a0,1
    800045e8:	00000097          	auipc	ra,0x0
    800045ec:	ebe080e7          	jalr	-322(ra) # 800044a6 <install_trans>
  log.lh.n = 0;
    800045f0:	00022797          	auipc	a5,0x22
    800045f4:	8a07aa23          	sw	zero,-1868(a5) # 80025ea4 <log+0x34>
  write_head(); // clear the log
    800045f8:	00000097          	auipc	ra,0x0
    800045fc:	e34080e7          	jalr	-460(ra) # 8000442c <write_head>
}
    80004600:	70a2                	ld	ra,40(sp)
    80004602:	7402                	ld	s0,32(sp)
    80004604:	64e2                	ld	s1,24(sp)
    80004606:	6942                	ld	s2,16(sp)
    80004608:	69a2                	ld	s3,8(sp)
    8000460a:	6145                	addi	sp,sp,48
    8000460c:	8082                	ret

000000008000460e <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    8000460e:	1101                	addi	sp,sp,-32
    80004610:	ec06                	sd	ra,24(sp)
    80004612:	e822                	sd	s0,16(sp)
    80004614:	e426                	sd	s1,8(sp)
    80004616:	e04a                	sd	s2,0(sp)
    80004618:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    8000461a:	00022517          	auipc	a0,0x22
    8000461e:	85650513          	addi	a0,a0,-1962 # 80025e70 <log>
    80004622:	ffffc097          	auipc	ra,0xffffc
    80004626:	77a080e7          	jalr	1914(ra) # 80000d9c <acquire>
  while(1){
    if(log.committing){
    8000462a:	00022497          	auipc	s1,0x22
    8000462e:	84648493          	addi	s1,s1,-1978 # 80025e70 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    80004632:	4979                	li	s2,30
    80004634:	a039                	j	80004642 <begin_op+0x34>
      sleep(&log, &log.lock);
    80004636:	85a6                	mv	a1,s1
    80004638:	8526                	mv	a0,s1
    8000463a:	ffffe097          	auipc	ra,0xffffe
    8000463e:	fba080e7          	jalr	-70(ra) # 800025f4 <sleep>
    if(log.committing){
    80004642:	54dc                	lw	a5,44(s1)
    80004644:	fbed                	bnez	a5,80004636 <begin_op+0x28>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    80004646:	549c                	lw	a5,40(s1)
    80004648:	0017871b          	addiw	a4,a5,1
    8000464c:	0007069b          	sext.w	a3,a4
    80004650:	0027179b          	slliw	a5,a4,0x2
    80004654:	9fb9                	addw	a5,a5,a4
    80004656:	0017979b          	slliw	a5,a5,0x1
    8000465a:	58d8                	lw	a4,52(s1)
    8000465c:	9fb9                	addw	a5,a5,a4
    8000465e:	00f95963          	bge	s2,a5,80004670 <begin_op+0x62>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80004662:	85a6                	mv	a1,s1
    80004664:	8526                	mv	a0,s1
    80004666:	ffffe097          	auipc	ra,0xffffe
    8000466a:	f8e080e7          	jalr	-114(ra) # 800025f4 <sleep>
    8000466e:	bfd1                	j	80004642 <begin_op+0x34>
    } else {
      log.outstanding += 1;
    80004670:	00022517          	auipc	a0,0x22
    80004674:	80050513          	addi	a0,a0,-2048 # 80025e70 <log>
    80004678:	d514                	sw	a3,40(a0)
      release(&log.lock);
    8000467a:	ffffc097          	auipc	ra,0xffffc
    8000467e:	7f2080e7          	jalr	2034(ra) # 80000e6c <release>
      break;
    }
  }
}
    80004682:	60e2                	ld	ra,24(sp)
    80004684:	6442                	ld	s0,16(sp)
    80004686:	64a2                	ld	s1,8(sp)
    80004688:	6902                	ld	s2,0(sp)
    8000468a:	6105                	addi	sp,sp,32
    8000468c:	8082                	ret

000000008000468e <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    8000468e:	7139                	addi	sp,sp,-64
    80004690:	fc06                	sd	ra,56(sp)
    80004692:	f822                	sd	s0,48(sp)
    80004694:	f426                	sd	s1,40(sp)
    80004696:	f04a                	sd	s2,32(sp)
    80004698:	ec4e                	sd	s3,24(sp)
    8000469a:	e852                	sd	s4,16(sp)
    8000469c:	e456                	sd	s5,8(sp)
    8000469e:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    800046a0:	00021497          	auipc	s1,0x21
    800046a4:	7d048493          	addi	s1,s1,2000 # 80025e70 <log>
    800046a8:	8526                	mv	a0,s1
    800046aa:	ffffc097          	auipc	ra,0xffffc
    800046ae:	6f2080e7          	jalr	1778(ra) # 80000d9c <acquire>
  log.outstanding -= 1;
    800046b2:	549c                	lw	a5,40(s1)
    800046b4:	37fd                	addiw	a5,a5,-1
    800046b6:	0007891b          	sext.w	s2,a5
    800046ba:	d49c                	sw	a5,40(s1)
  if(log.committing)
    800046bc:	54dc                	lw	a5,44(s1)
    800046be:	efb9                	bnez	a5,8000471c <end_op+0x8e>
    panic("log.committing");
  if(log.outstanding == 0){
    800046c0:	06091663          	bnez	s2,8000472c <end_op+0x9e>
    do_commit = 1;
    log.committing = 1;
    800046c4:	00021497          	auipc	s1,0x21
    800046c8:	7ac48493          	addi	s1,s1,1964 # 80025e70 <log>
    800046cc:	4785                	li	a5,1
    800046ce:	d4dc                	sw	a5,44(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    800046d0:	8526                	mv	a0,s1
    800046d2:	ffffc097          	auipc	ra,0xffffc
    800046d6:	79a080e7          	jalr	1946(ra) # 80000e6c <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    800046da:	58dc                	lw	a5,52(s1)
    800046dc:	06f04763          	bgtz	a5,8000474a <end_op+0xbc>
    acquire(&log.lock);
    800046e0:	00021497          	auipc	s1,0x21
    800046e4:	79048493          	addi	s1,s1,1936 # 80025e70 <log>
    800046e8:	8526                	mv	a0,s1
    800046ea:	ffffc097          	auipc	ra,0xffffc
    800046ee:	6b2080e7          	jalr	1714(ra) # 80000d9c <acquire>
    log.committing = 0;
    800046f2:	0204a623          	sw	zero,44(s1)
    wakeup(&log);
    800046f6:	8526                	mv	a0,s1
    800046f8:	ffffe097          	auipc	ra,0xffffe
    800046fc:	082080e7          	jalr	130(ra) # 8000277a <wakeup>
    release(&log.lock);
    80004700:	8526                	mv	a0,s1
    80004702:	ffffc097          	auipc	ra,0xffffc
    80004706:	76a080e7          	jalr	1898(ra) # 80000e6c <release>
}
    8000470a:	70e2                	ld	ra,56(sp)
    8000470c:	7442                	ld	s0,48(sp)
    8000470e:	74a2                	ld	s1,40(sp)
    80004710:	7902                	ld	s2,32(sp)
    80004712:	69e2                	ld	s3,24(sp)
    80004714:	6a42                	ld	s4,16(sp)
    80004716:	6aa2                	ld	s5,8(sp)
    80004718:	6121                	addi	sp,sp,64
    8000471a:	8082                	ret
    panic("log.committing");
    8000471c:	00004517          	auipc	a0,0x4
    80004720:	fa450513          	addi	a0,a0,-92 # 800086c0 <syscalls+0x1f8>
    80004724:	ffffc097          	auipc	ra,0xffffc
    80004728:	e2c080e7          	jalr	-468(ra) # 80000550 <panic>
    wakeup(&log);
    8000472c:	00021497          	auipc	s1,0x21
    80004730:	74448493          	addi	s1,s1,1860 # 80025e70 <log>
    80004734:	8526                	mv	a0,s1
    80004736:	ffffe097          	auipc	ra,0xffffe
    8000473a:	044080e7          	jalr	68(ra) # 8000277a <wakeup>
  release(&log.lock);
    8000473e:	8526                	mv	a0,s1
    80004740:	ffffc097          	auipc	ra,0xffffc
    80004744:	72c080e7          	jalr	1836(ra) # 80000e6c <release>
  if(do_commit){
    80004748:	b7c9                	j	8000470a <end_op+0x7c>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000474a:	00021a97          	auipc	s5,0x21
    8000474e:	75ea8a93          	addi	s5,s5,1886 # 80025ea8 <log+0x38>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80004752:	00021a17          	auipc	s4,0x21
    80004756:	71ea0a13          	addi	s4,s4,1822 # 80025e70 <log>
    8000475a:	020a2583          	lw	a1,32(s4)
    8000475e:	012585bb          	addw	a1,a1,s2
    80004762:	2585                	addiw	a1,a1,1
    80004764:	030a2503          	lw	a0,48(s4)
    80004768:	fffff097          	auipc	ra,0xfffff
    8000476c:	ace080e7          	jalr	-1330(ra) # 80003236 <bread>
    80004770:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80004772:	000aa583          	lw	a1,0(s5)
    80004776:	030a2503          	lw	a0,48(s4)
    8000477a:	fffff097          	auipc	ra,0xfffff
    8000477e:	abc080e7          	jalr	-1348(ra) # 80003236 <bread>
    80004782:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80004784:	40000613          	li	a2,1024
    80004788:	05850593          	addi	a1,a0,88
    8000478c:	05848513          	addi	a0,s1,88
    80004790:	ffffd097          	auipc	ra,0xffffd
    80004794:	a4c080e7          	jalr	-1460(ra) # 800011dc <memmove>
    bwrite(to);  // write the log
    80004798:	8526                	mv	a0,s1
    8000479a:	fffff097          	auipc	ra,0xfffff
    8000479e:	d7c080e7          	jalr	-644(ra) # 80003516 <bwrite>
    brelse(from);
    800047a2:	854e                	mv	a0,s3
    800047a4:	fffff097          	auipc	ra,0xfffff
    800047a8:	db0080e7          	jalr	-592(ra) # 80003554 <brelse>
    brelse(to);
    800047ac:	8526                	mv	a0,s1
    800047ae:	fffff097          	auipc	ra,0xfffff
    800047b2:	da6080e7          	jalr	-602(ra) # 80003554 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800047b6:	2905                	addiw	s2,s2,1
    800047b8:	0a91                	addi	s5,s5,4
    800047ba:	034a2783          	lw	a5,52(s4)
    800047be:	f8f94ee3          	blt	s2,a5,8000475a <end_op+0xcc>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    800047c2:	00000097          	auipc	ra,0x0
    800047c6:	c6a080e7          	jalr	-918(ra) # 8000442c <write_head>
    install_trans(0); // Now install writes to home locations
    800047ca:	4501                	li	a0,0
    800047cc:	00000097          	auipc	ra,0x0
    800047d0:	cda080e7          	jalr	-806(ra) # 800044a6 <install_trans>
    log.lh.n = 0;
    800047d4:	00021797          	auipc	a5,0x21
    800047d8:	6c07a823          	sw	zero,1744(a5) # 80025ea4 <log+0x34>
    write_head();    // Erase the transaction from the log
    800047dc:	00000097          	auipc	ra,0x0
    800047e0:	c50080e7          	jalr	-944(ra) # 8000442c <write_head>
    800047e4:	bdf5                	j	800046e0 <end_op+0x52>

00000000800047e6 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    800047e6:	1101                	addi	sp,sp,-32
    800047e8:	ec06                	sd	ra,24(sp)
    800047ea:	e822                	sd	s0,16(sp)
    800047ec:	e426                	sd	s1,8(sp)
    800047ee:	e04a                	sd	s2,0(sp)
    800047f0:	1000                	addi	s0,sp,32
  int i;

  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
    800047f2:	00021717          	auipc	a4,0x21
    800047f6:	6b272703          	lw	a4,1714(a4) # 80025ea4 <log+0x34>
    800047fa:	47f5                	li	a5,29
    800047fc:	08e7c063          	blt	a5,a4,8000487c <log_write+0x96>
    80004800:	84aa                	mv	s1,a0
    80004802:	00021797          	auipc	a5,0x21
    80004806:	6927a783          	lw	a5,1682(a5) # 80025e94 <log+0x24>
    8000480a:	37fd                	addiw	a5,a5,-1
    8000480c:	06f75863          	bge	a4,a5,8000487c <log_write+0x96>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80004810:	00021797          	auipc	a5,0x21
    80004814:	6887a783          	lw	a5,1672(a5) # 80025e98 <log+0x28>
    80004818:	06f05a63          	blez	a5,8000488c <log_write+0xa6>
    panic("log_write outside of trans");

  acquire(&log.lock);
    8000481c:	00021917          	auipc	s2,0x21
    80004820:	65490913          	addi	s2,s2,1620 # 80025e70 <log>
    80004824:	854a                	mv	a0,s2
    80004826:	ffffc097          	auipc	ra,0xffffc
    8000482a:	576080e7          	jalr	1398(ra) # 80000d9c <acquire>
  for (i = 0; i < log.lh.n; i++) {
    8000482e:	03492603          	lw	a2,52(s2)
    80004832:	06c05563          	blez	a2,8000489c <log_write+0xb6>
    if (log.lh.block[i] == b->blockno)   // log absorbtion
    80004836:	44cc                	lw	a1,12(s1)
    80004838:	00021717          	auipc	a4,0x21
    8000483c:	67070713          	addi	a4,a4,1648 # 80025ea8 <log+0x38>
  for (i = 0; i < log.lh.n; i++) {
    80004840:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorbtion
    80004842:	4314                	lw	a3,0(a4)
    80004844:	04b68d63          	beq	a3,a1,8000489e <log_write+0xb8>
  for (i = 0; i < log.lh.n; i++) {
    80004848:	2785                	addiw	a5,a5,1
    8000484a:	0711                	addi	a4,a4,4
    8000484c:	fec79be3          	bne	a5,a2,80004842 <log_write+0x5c>
      break;
  }
  log.lh.block[i] = b->blockno;
    80004850:	0631                	addi	a2,a2,12
    80004852:	060a                	slli	a2,a2,0x2
    80004854:	00021797          	auipc	a5,0x21
    80004858:	61c78793          	addi	a5,a5,1564 # 80025e70 <log>
    8000485c:	963e                	add	a2,a2,a5
    8000485e:	44dc                	lw	a5,12(s1)
    80004860:	c61c                	sw	a5,8(a2)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80004862:	8526                	mv	a0,s1
    80004864:	fffff097          	auipc	ra,0xfffff
    80004868:	d7e080e7          	jalr	-642(ra) # 800035e2 <bpin>
    log.lh.n++;
    8000486c:	00021717          	auipc	a4,0x21
    80004870:	60470713          	addi	a4,a4,1540 # 80025e70 <log>
    80004874:	5b5c                	lw	a5,52(a4)
    80004876:	2785                	addiw	a5,a5,1
    80004878:	db5c                	sw	a5,52(a4)
    8000487a:	a83d                	j	800048b8 <log_write+0xd2>
    panic("too big a transaction");
    8000487c:	00004517          	auipc	a0,0x4
    80004880:	e5450513          	addi	a0,a0,-428 # 800086d0 <syscalls+0x208>
    80004884:	ffffc097          	auipc	ra,0xffffc
    80004888:	ccc080e7          	jalr	-820(ra) # 80000550 <panic>
    panic("log_write outside of trans");
    8000488c:	00004517          	auipc	a0,0x4
    80004890:	e5c50513          	addi	a0,a0,-420 # 800086e8 <syscalls+0x220>
    80004894:	ffffc097          	auipc	ra,0xffffc
    80004898:	cbc080e7          	jalr	-836(ra) # 80000550 <panic>
  for (i = 0; i < log.lh.n; i++) {
    8000489c:	4781                	li	a5,0
  log.lh.block[i] = b->blockno;
    8000489e:	00c78713          	addi	a4,a5,12
    800048a2:	00271693          	slli	a3,a4,0x2
    800048a6:	00021717          	auipc	a4,0x21
    800048aa:	5ca70713          	addi	a4,a4,1482 # 80025e70 <log>
    800048ae:	9736                	add	a4,a4,a3
    800048b0:	44d4                	lw	a3,12(s1)
    800048b2:	c714                	sw	a3,8(a4)
  if (i == log.lh.n) {  // Add new block to log?
    800048b4:	faf607e3          	beq	a2,a5,80004862 <log_write+0x7c>
  }
  release(&log.lock);
    800048b8:	00021517          	auipc	a0,0x21
    800048bc:	5b850513          	addi	a0,a0,1464 # 80025e70 <log>
    800048c0:	ffffc097          	auipc	ra,0xffffc
    800048c4:	5ac080e7          	jalr	1452(ra) # 80000e6c <release>
}
    800048c8:	60e2                	ld	ra,24(sp)
    800048ca:	6442                	ld	s0,16(sp)
    800048cc:	64a2                	ld	s1,8(sp)
    800048ce:	6902                	ld	s2,0(sp)
    800048d0:	6105                	addi	sp,sp,32
    800048d2:	8082                	ret

00000000800048d4 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    800048d4:	1101                	addi	sp,sp,-32
    800048d6:	ec06                	sd	ra,24(sp)
    800048d8:	e822                	sd	s0,16(sp)
    800048da:	e426                	sd	s1,8(sp)
    800048dc:	e04a                	sd	s2,0(sp)
    800048de:	1000                	addi	s0,sp,32
    800048e0:	84aa                	mv	s1,a0
    800048e2:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    800048e4:	00004597          	auipc	a1,0x4
    800048e8:	e2458593          	addi	a1,a1,-476 # 80008708 <syscalls+0x240>
    800048ec:	0521                	addi	a0,a0,8
    800048ee:	ffffc097          	auipc	ra,0xffffc
    800048f2:	62a080e7          	jalr	1578(ra) # 80000f18 <initlock>
  lk->name = name;
    800048f6:	0324b423          	sd	s2,40(s1)
  lk->locked = 0;
    800048fa:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800048fe:	0204a823          	sw	zero,48(s1)
}
    80004902:	60e2                	ld	ra,24(sp)
    80004904:	6442                	ld	s0,16(sp)
    80004906:	64a2                	ld	s1,8(sp)
    80004908:	6902                	ld	s2,0(sp)
    8000490a:	6105                	addi	sp,sp,32
    8000490c:	8082                	ret

000000008000490e <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    8000490e:	1101                	addi	sp,sp,-32
    80004910:	ec06                	sd	ra,24(sp)
    80004912:	e822                	sd	s0,16(sp)
    80004914:	e426                	sd	s1,8(sp)
    80004916:	e04a                	sd	s2,0(sp)
    80004918:	1000                	addi	s0,sp,32
    8000491a:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000491c:	00850913          	addi	s2,a0,8
    80004920:	854a                	mv	a0,s2
    80004922:	ffffc097          	auipc	ra,0xffffc
    80004926:	47a080e7          	jalr	1146(ra) # 80000d9c <acquire>
  while (lk->locked) {
    8000492a:	409c                	lw	a5,0(s1)
    8000492c:	cb89                	beqz	a5,8000493e <acquiresleep+0x30>
    sleep(lk, &lk->lk);
    8000492e:	85ca                	mv	a1,s2
    80004930:	8526                	mv	a0,s1
    80004932:	ffffe097          	auipc	ra,0xffffe
    80004936:	cc2080e7          	jalr	-830(ra) # 800025f4 <sleep>
  while (lk->locked) {
    8000493a:	409c                	lw	a5,0(s1)
    8000493c:	fbed                	bnez	a5,8000492e <acquiresleep+0x20>
  }
  lk->locked = 1;
    8000493e:	4785                	li	a5,1
    80004940:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80004942:	ffffd097          	auipc	ra,0xffffd
    80004946:	4a2080e7          	jalr	1186(ra) # 80001de4 <myproc>
    8000494a:	413c                	lw	a5,64(a0)
    8000494c:	d89c                	sw	a5,48(s1)
  release(&lk->lk);
    8000494e:	854a                	mv	a0,s2
    80004950:	ffffc097          	auipc	ra,0xffffc
    80004954:	51c080e7          	jalr	1308(ra) # 80000e6c <release>
}
    80004958:	60e2                	ld	ra,24(sp)
    8000495a:	6442                	ld	s0,16(sp)
    8000495c:	64a2                	ld	s1,8(sp)
    8000495e:	6902                	ld	s2,0(sp)
    80004960:	6105                	addi	sp,sp,32
    80004962:	8082                	ret

0000000080004964 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80004964:	1101                	addi	sp,sp,-32
    80004966:	ec06                	sd	ra,24(sp)
    80004968:	e822                	sd	s0,16(sp)
    8000496a:	e426                	sd	s1,8(sp)
    8000496c:	e04a                	sd	s2,0(sp)
    8000496e:	1000                	addi	s0,sp,32
    80004970:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004972:	00850913          	addi	s2,a0,8
    80004976:	854a                	mv	a0,s2
    80004978:	ffffc097          	auipc	ra,0xffffc
    8000497c:	424080e7          	jalr	1060(ra) # 80000d9c <acquire>
  lk->locked = 0;
    80004980:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004984:	0204a823          	sw	zero,48(s1)
  wakeup(lk);
    80004988:	8526                	mv	a0,s1
    8000498a:	ffffe097          	auipc	ra,0xffffe
    8000498e:	df0080e7          	jalr	-528(ra) # 8000277a <wakeup>
  release(&lk->lk);
    80004992:	854a                	mv	a0,s2
    80004994:	ffffc097          	auipc	ra,0xffffc
    80004998:	4d8080e7          	jalr	1240(ra) # 80000e6c <release>
}
    8000499c:	60e2                	ld	ra,24(sp)
    8000499e:	6442                	ld	s0,16(sp)
    800049a0:	64a2                	ld	s1,8(sp)
    800049a2:	6902                	ld	s2,0(sp)
    800049a4:	6105                	addi	sp,sp,32
    800049a6:	8082                	ret

00000000800049a8 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800049a8:	7179                	addi	sp,sp,-48
    800049aa:	f406                	sd	ra,40(sp)
    800049ac:	f022                	sd	s0,32(sp)
    800049ae:	ec26                	sd	s1,24(sp)
    800049b0:	e84a                	sd	s2,16(sp)
    800049b2:	e44e                	sd	s3,8(sp)
    800049b4:	1800                	addi	s0,sp,48
    800049b6:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    800049b8:	00850913          	addi	s2,a0,8
    800049bc:	854a                	mv	a0,s2
    800049be:	ffffc097          	auipc	ra,0xffffc
    800049c2:	3de080e7          	jalr	990(ra) # 80000d9c <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    800049c6:	409c                	lw	a5,0(s1)
    800049c8:	ef99                	bnez	a5,800049e6 <holdingsleep+0x3e>
    800049ca:	4481                	li	s1,0
  release(&lk->lk);
    800049cc:	854a                	mv	a0,s2
    800049ce:	ffffc097          	auipc	ra,0xffffc
    800049d2:	49e080e7          	jalr	1182(ra) # 80000e6c <release>
  return r;
}
    800049d6:	8526                	mv	a0,s1
    800049d8:	70a2                	ld	ra,40(sp)
    800049da:	7402                	ld	s0,32(sp)
    800049dc:	64e2                	ld	s1,24(sp)
    800049de:	6942                	ld	s2,16(sp)
    800049e0:	69a2                	ld	s3,8(sp)
    800049e2:	6145                	addi	sp,sp,48
    800049e4:	8082                	ret
  r = lk->locked && (lk->pid == myproc()->pid);
    800049e6:	0304a983          	lw	s3,48(s1)
    800049ea:	ffffd097          	auipc	ra,0xffffd
    800049ee:	3fa080e7          	jalr	1018(ra) # 80001de4 <myproc>
    800049f2:	4124                	lw	s1,64(a0)
    800049f4:	413484b3          	sub	s1,s1,s3
    800049f8:	0014b493          	seqz	s1,s1
    800049fc:	bfc1                	j	800049cc <holdingsleep+0x24>

00000000800049fe <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    800049fe:	1141                	addi	sp,sp,-16
    80004a00:	e406                	sd	ra,8(sp)
    80004a02:	e022                	sd	s0,0(sp)
    80004a04:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80004a06:	00004597          	auipc	a1,0x4
    80004a0a:	d1258593          	addi	a1,a1,-750 # 80008718 <syscalls+0x250>
    80004a0e:	00021517          	auipc	a0,0x21
    80004a12:	5b250513          	addi	a0,a0,1458 # 80025fc0 <ftable>
    80004a16:	ffffc097          	auipc	ra,0xffffc
    80004a1a:	502080e7          	jalr	1282(ra) # 80000f18 <initlock>
}
    80004a1e:	60a2                	ld	ra,8(sp)
    80004a20:	6402                	ld	s0,0(sp)
    80004a22:	0141                	addi	sp,sp,16
    80004a24:	8082                	ret

0000000080004a26 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80004a26:	1101                	addi	sp,sp,-32
    80004a28:	ec06                	sd	ra,24(sp)
    80004a2a:	e822                	sd	s0,16(sp)
    80004a2c:	e426                	sd	s1,8(sp)
    80004a2e:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004a30:	00021517          	auipc	a0,0x21
    80004a34:	59050513          	addi	a0,a0,1424 # 80025fc0 <ftable>
    80004a38:	ffffc097          	auipc	ra,0xffffc
    80004a3c:	364080e7          	jalr	868(ra) # 80000d9c <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80004a40:	00021497          	auipc	s1,0x21
    80004a44:	5a048493          	addi	s1,s1,1440 # 80025fe0 <ftable+0x20>
    80004a48:	00022717          	auipc	a4,0x22
    80004a4c:	53870713          	addi	a4,a4,1336 # 80026f80 <ftable+0xfc0>
    if(f->ref == 0){
    80004a50:	40dc                	lw	a5,4(s1)
    80004a52:	cf99                	beqz	a5,80004a70 <filealloc+0x4a>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80004a54:	02848493          	addi	s1,s1,40
    80004a58:	fee49ce3          	bne	s1,a4,80004a50 <filealloc+0x2a>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004a5c:	00021517          	auipc	a0,0x21
    80004a60:	56450513          	addi	a0,a0,1380 # 80025fc0 <ftable>
    80004a64:	ffffc097          	auipc	ra,0xffffc
    80004a68:	408080e7          	jalr	1032(ra) # 80000e6c <release>
  return 0;
    80004a6c:	4481                	li	s1,0
    80004a6e:	a819                	j	80004a84 <filealloc+0x5e>
      f->ref = 1;
    80004a70:	4785                	li	a5,1
    80004a72:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80004a74:	00021517          	auipc	a0,0x21
    80004a78:	54c50513          	addi	a0,a0,1356 # 80025fc0 <ftable>
    80004a7c:	ffffc097          	auipc	ra,0xffffc
    80004a80:	3f0080e7          	jalr	1008(ra) # 80000e6c <release>
}
    80004a84:	8526                	mv	a0,s1
    80004a86:	60e2                	ld	ra,24(sp)
    80004a88:	6442                	ld	s0,16(sp)
    80004a8a:	64a2                	ld	s1,8(sp)
    80004a8c:	6105                	addi	sp,sp,32
    80004a8e:	8082                	ret

0000000080004a90 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    80004a90:	1101                	addi	sp,sp,-32
    80004a92:	ec06                	sd	ra,24(sp)
    80004a94:	e822                	sd	s0,16(sp)
    80004a96:	e426                	sd	s1,8(sp)
    80004a98:	1000                	addi	s0,sp,32
    80004a9a:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004a9c:	00021517          	auipc	a0,0x21
    80004aa0:	52450513          	addi	a0,a0,1316 # 80025fc0 <ftable>
    80004aa4:	ffffc097          	auipc	ra,0xffffc
    80004aa8:	2f8080e7          	jalr	760(ra) # 80000d9c <acquire>
  if(f->ref < 1)
    80004aac:	40dc                	lw	a5,4(s1)
    80004aae:	02f05263          	blez	a5,80004ad2 <filedup+0x42>
    panic("filedup");
  f->ref++;
    80004ab2:	2785                	addiw	a5,a5,1
    80004ab4:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80004ab6:	00021517          	auipc	a0,0x21
    80004aba:	50a50513          	addi	a0,a0,1290 # 80025fc0 <ftable>
    80004abe:	ffffc097          	auipc	ra,0xffffc
    80004ac2:	3ae080e7          	jalr	942(ra) # 80000e6c <release>
  return f;
}
    80004ac6:	8526                	mv	a0,s1
    80004ac8:	60e2                	ld	ra,24(sp)
    80004aca:	6442                	ld	s0,16(sp)
    80004acc:	64a2                	ld	s1,8(sp)
    80004ace:	6105                	addi	sp,sp,32
    80004ad0:	8082                	ret
    panic("filedup");
    80004ad2:	00004517          	auipc	a0,0x4
    80004ad6:	c4e50513          	addi	a0,a0,-946 # 80008720 <syscalls+0x258>
    80004ada:	ffffc097          	auipc	ra,0xffffc
    80004ade:	a76080e7          	jalr	-1418(ra) # 80000550 <panic>

0000000080004ae2 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80004ae2:	7139                	addi	sp,sp,-64
    80004ae4:	fc06                	sd	ra,56(sp)
    80004ae6:	f822                	sd	s0,48(sp)
    80004ae8:	f426                	sd	s1,40(sp)
    80004aea:	f04a                	sd	s2,32(sp)
    80004aec:	ec4e                	sd	s3,24(sp)
    80004aee:	e852                	sd	s4,16(sp)
    80004af0:	e456                	sd	s5,8(sp)
    80004af2:	0080                	addi	s0,sp,64
    80004af4:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80004af6:	00021517          	auipc	a0,0x21
    80004afa:	4ca50513          	addi	a0,a0,1226 # 80025fc0 <ftable>
    80004afe:	ffffc097          	auipc	ra,0xffffc
    80004b02:	29e080e7          	jalr	670(ra) # 80000d9c <acquire>
  if(f->ref < 1)
    80004b06:	40dc                	lw	a5,4(s1)
    80004b08:	06f05163          	blez	a5,80004b6a <fileclose+0x88>
    panic("fileclose");
  if(--f->ref > 0){
    80004b0c:	37fd                	addiw	a5,a5,-1
    80004b0e:	0007871b          	sext.w	a4,a5
    80004b12:	c0dc                	sw	a5,4(s1)
    80004b14:	06e04363          	bgtz	a4,80004b7a <fileclose+0x98>
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004b18:	0004a903          	lw	s2,0(s1)
    80004b1c:	0094ca83          	lbu	s5,9(s1)
    80004b20:	0104ba03          	ld	s4,16(s1)
    80004b24:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    80004b28:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80004b2c:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004b30:	00021517          	auipc	a0,0x21
    80004b34:	49050513          	addi	a0,a0,1168 # 80025fc0 <ftable>
    80004b38:	ffffc097          	auipc	ra,0xffffc
    80004b3c:	334080e7          	jalr	820(ra) # 80000e6c <release>

  if(ff.type == FD_PIPE){
    80004b40:	4785                	li	a5,1
    80004b42:	04f90d63          	beq	s2,a5,80004b9c <fileclose+0xba>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    80004b46:	3979                	addiw	s2,s2,-2
    80004b48:	4785                	li	a5,1
    80004b4a:	0527e063          	bltu	a5,s2,80004b8a <fileclose+0xa8>
    begin_op();
    80004b4e:	00000097          	auipc	ra,0x0
    80004b52:	ac0080e7          	jalr	-1344(ra) # 8000460e <begin_op>
    iput(ff.ip);
    80004b56:	854e                	mv	a0,s3
    80004b58:	fffff097          	auipc	ra,0xfffff
    80004b5c:	2a0080e7          	jalr	672(ra) # 80003df8 <iput>
    end_op();
    80004b60:	00000097          	auipc	ra,0x0
    80004b64:	b2e080e7          	jalr	-1234(ra) # 8000468e <end_op>
    80004b68:	a00d                	j	80004b8a <fileclose+0xa8>
    panic("fileclose");
    80004b6a:	00004517          	auipc	a0,0x4
    80004b6e:	bbe50513          	addi	a0,a0,-1090 # 80008728 <syscalls+0x260>
    80004b72:	ffffc097          	auipc	ra,0xffffc
    80004b76:	9de080e7          	jalr	-1570(ra) # 80000550 <panic>
    release(&ftable.lock);
    80004b7a:	00021517          	auipc	a0,0x21
    80004b7e:	44650513          	addi	a0,a0,1094 # 80025fc0 <ftable>
    80004b82:	ffffc097          	auipc	ra,0xffffc
    80004b86:	2ea080e7          	jalr	746(ra) # 80000e6c <release>
  }
}
    80004b8a:	70e2                	ld	ra,56(sp)
    80004b8c:	7442                	ld	s0,48(sp)
    80004b8e:	74a2                	ld	s1,40(sp)
    80004b90:	7902                	ld	s2,32(sp)
    80004b92:	69e2                	ld	s3,24(sp)
    80004b94:	6a42                	ld	s4,16(sp)
    80004b96:	6aa2                	ld	s5,8(sp)
    80004b98:	6121                	addi	sp,sp,64
    80004b9a:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80004b9c:	85d6                	mv	a1,s5
    80004b9e:	8552                	mv	a0,s4
    80004ba0:	00000097          	auipc	ra,0x0
    80004ba4:	372080e7          	jalr	882(ra) # 80004f12 <pipeclose>
    80004ba8:	b7cd                	j	80004b8a <fileclose+0xa8>

0000000080004baa <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80004baa:	715d                	addi	sp,sp,-80
    80004bac:	e486                	sd	ra,72(sp)
    80004bae:	e0a2                	sd	s0,64(sp)
    80004bb0:	fc26                	sd	s1,56(sp)
    80004bb2:	f84a                	sd	s2,48(sp)
    80004bb4:	f44e                	sd	s3,40(sp)
    80004bb6:	0880                	addi	s0,sp,80
    80004bb8:	84aa                	mv	s1,a0
    80004bba:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    80004bbc:	ffffd097          	auipc	ra,0xffffd
    80004bc0:	228080e7          	jalr	552(ra) # 80001de4 <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    80004bc4:	409c                	lw	a5,0(s1)
    80004bc6:	37f9                	addiw	a5,a5,-2
    80004bc8:	4705                	li	a4,1
    80004bca:	04f76763          	bltu	a4,a5,80004c18 <filestat+0x6e>
    80004bce:	892a                	mv	s2,a0
    ilock(f->ip);
    80004bd0:	6c88                	ld	a0,24(s1)
    80004bd2:	fffff097          	auipc	ra,0xfffff
    80004bd6:	06c080e7          	jalr	108(ra) # 80003c3e <ilock>
    stati(f->ip, &st);
    80004bda:	fb840593          	addi	a1,s0,-72
    80004bde:	6c88                	ld	a0,24(s1)
    80004be0:	fffff097          	auipc	ra,0xfffff
    80004be4:	2e8080e7          	jalr	744(ra) # 80003ec8 <stati>
    iunlock(f->ip);
    80004be8:	6c88                	ld	a0,24(s1)
    80004bea:	fffff097          	auipc	ra,0xfffff
    80004bee:	116080e7          	jalr	278(ra) # 80003d00 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80004bf2:	46e1                	li	a3,24
    80004bf4:	fb840613          	addi	a2,s0,-72
    80004bf8:	85ce                	mv	a1,s3
    80004bfa:	05893503          	ld	a0,88(s2)
    80004bfe:	ffffd097          	auipc	ra,0xffffd
    80004c02:	eda080e7          	jalr	-294(ra) # 80001ad8 <copyout>
    80004c06:	41f5551b          	sraiw	a0,a0,0x1f
      return -1;
    return 0;
  }
  return -1;
}
    80004c0a:	60a6                	ld	ra,72(sp)
    80004c0c:	6406                	ld	s0,64(sp)
    80004c0e:	74e2                	ld	s1,56(sp)
    80004c10:	7942                	ld	s2,48(sp)
    80004c12:	79a2                	ld	s3,40(sp)
    80004c14:	6161                	addi	sp,sp,80
    80004c16:	8082                	ret
  return -1;
    80004c18:	557d                	li	a0,-1
    80004c1a:	bfc5                	j	80004c0a <filestat+0x60>

0000000080004c1c <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004c1c:	7179                	addi	sp,sp,-48
    80004c1e:	f406                	sd	ra,40(sp)
    80004c20:	f022                	sd	s0,32(sp)
    80004c22:	ec26                	sd	s1,24(sp)
    80004c24:	e84a                	sd	s2,16(sp)
    80004c26:	e44e                	sd	s3,8(sp)
    80004c28:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80004c2a:	00854783          	lbu	a5,8(a0)
    80004c2e:	c3d5                	beqz	a5,80004cd2 <fileread+0xb6>
    80004c30:	84aa                	mv	s1,a0
    80004c32:	89ae                	mv	s3,a1
    80004c34:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    80004c36:	411c                	lw	a5,0(a0)
    80004c38:	4705                	li	a4,1
    80004c3a:	04e78963          	beq	a5,a4,80004c8c <fileread+0x70>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004c3e:	470d                	li	a4,3
    80004c40:	04e78d63          	beq	a5,a4,80004c9a <fileread+0x7e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    80004c44:	4709                	li	a4,2
    80004c46:	06e79e63          	bne	a5,a4,80004cc2 <fileread+0xa6>
    ilock(f->ip);
    80004c4a:	6d08                	ld	a0,24(a0)
    80004c4c:	fffff097          	auipc	ra,0xfffff
    80004c50:	ff2080e7          	jalr	-14(ra) # 80003c3e <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004c54:	874a                	mv	a4,s2
    80004c56:	5094                	lw	a3,32(s1)
    80004c58:	864e                	mv	a2,s3
    80004c5a:	4585                	li	a1,1
    80004c5c:	6c88                	ld	a0,24(s1)
    80004c5e:	fffff097          	auipc	ra,0xfffff
    80004c62:	294080e7          	jalr	660(ra) # 80003ef2 <readi>
    80004c66:	892a                	mv	s2,a0
    80004c68:	00a05563          	blez	a0,80004c72 <fileread+0x56>
      f->off += r;
    80004c6c:	509c                	lw	a5,32(s1)
    80004c6e:	9fa9                	addw	a5,a5,a0
    80004c70:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004c72:	6c88                	ld	a0,24(s1)
    80004c74:	fffff097          	auipc	ra,0xfffff
    80004c78:	08c080e7          	jalr	140(ra) # 80003d00 <iunlock>
  } else {
    panic("fileread");
  }

  return r;
}
    80004c7c:	854a                	mv	a0,s2
    80004c7e:	70a2                	ld	ra,40(sp)
    80004c80:	7402                	ld	s0,32(sp)
    80004c82:	64e2                	ld	s1,24(sp)
    80004c84:	6942                	ld	s2,16(sp)
    80004c86:	69a2                	ld	s3,8(sp)
    80004c88:	6145                	addi	sp,sp,48
    80004c8a:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004c8c:	6908                	ld	a0,16(a0)
    80004c8e:	00000097          	auipc	ra,0x0
    80004c92:	422080e7          	jalr	1058(ra) # 800050b0 <piperead>
    80004c96:	892a                	mv	s2,a0
    80004c98:	b7d5                	j	80004c7c <fileread+0x60>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004c9a:	02451783          	lh	a5,36(a0)
    80004c9e:	03079693          	slli	a3,a5,0x30
    80004ca2:	92c1                	srli	a3,a3,0x30
    80004ca4:	4725                	li	a4,9
    80004ca6:	02d76863          	bltu	a4,a3,80004cd6 <fileread+0xba>
    80004caa:	0792                	slli	a5,a5,0x4
    80004cac:	00021717          	auipc	a4,0x21
    80004cb0:	27470713          	addi	a4,a4,628 # 80025f20 <devsw>
    80004cb4:	97ba                	add	a5,a5,a4
    80004cb6:	639c                	ld	a5,0(a5)
    80004cb8:	c38d                	beqz	a5,80004cda <fileread+0xbe>
    r = devsw[f->major].read(1, addr, n);
    80004cba:	4505                	li	a0,1
    80004cbc:	9782                	jalr	a5
    80004cbe:	892a                	mv	s2,a0
    80004cc0:	bf75                	j	80004c7c <fileread+0x60>
    panic("fileread");
    80004cc2:	00004517          	auipc	a0,0x4
    80004cc6:	a7650513          	addi	a0,a0,-1418 # 80008738 <syscalls+0x270>
    80004cca:	ffffc097          	auipc	ra,0xffffc
    80004cce:	886080e7          	jalr	-1914(ra) # 80000550 <panic>
    return -1;
    80004cd2:	597d                	li	s2,-1
    80004cd4:	b765                	j	80004c7c <fileread+0x60>
      return -1;
    80004cd6:	597d                	li	s2,-1
    80004cd8:	b755                	j	80004c7c <fileread+0x60>
    80004cda:	597d                	li	s2,-1
    80004cdc:	b745                	j	80004c7c <fileread+0x60>

0000000080004cde <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    80004cde:	00954783          	lbu	a5,9(a0)
    80004ce2:	14078563          	beqz	a5,80004e2c <filewrite+0x14e>
{
    80004ce6:	715d                	addi	sp,sp,-80
    80004ce8:	e486                	sd	ra,72(sp)
    80004cea:	e0a2                	sd	s0,64(sp)
    80004cec:	fc26                	sd	s1,56(sp)
    80004cee:	f84a                	sd	s2,48(sp)
    80004cf0:	f44e                	sd	s3,40(sp)
    80004cf2:	f052                	sd	s4,32(sp)
    80004cf4:	ec56                	sd	s5,24(sp)
    80004cf6:	e85a                	sd	s6,16(sp)
    80004cf8:	e45e                	sd	s7,8(sp)
    80004cfa:	e062                	sd	s8,0(sp)
    80004cfc:	0880                	addi	s0,sp,80
    80004cfe:	892a                	mv	s2,a0
    80004d00:	8aae                	mv	s5,a1
    80004d02:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    80004d04:	411c                	lw	a5,0(a0)
    80004d06:	4705                	li	a4,1
    80004d08:	02e78263          	beq	a5,a4,80004d2c <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004d0c:	470d                	li	a4,3
    80004d0e:	02e78563          	beq	a5,a4,80004d38 <filewrite+0x5a>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    80004d12:	4709                	li	a4,2
    80004d14:	10e79463          	bne	a5,a4,80004e1c <filewrite+0x13e>
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    80004d18:	0ec05e63          	blez	a2,80004e14 <filewrite+0x136>
    int i = 0;
    80004d1c:	4981                	li	s3,0
    80004d1e:	6b05                	lui	s6,0x1
    80004d20:	c00b0b13          	addi	s6,s6,-1024 # c00 <_entry-0x7ffff400>
    80004d24:	6b85                	lui	s7,0x1
    80004d26:	c00b8b9b          	addiw	s7,s7,-1024
    80004d2a:	a851                	j	80004dbe <filewrite+0xe0>
    ret = pipewrite(f->pipe, addr, n);
    80004d2c:	6908                	ld	a0,16(a0)
    80004d2e:	00000097          	auipc	ra,0x0
    80004d32:	25e080e7          	jalr	606(ra) # 80004f8c <pipewrite>
    80004d36:	a85d                	j	80004dec <filewrite+0x10e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004d38:	02451783          	lh	a5,36(a0)
    80004d3c:	03079693          	slli	a3,a5,0x30
    80004d40:	92c1                	srli	a3,a3,0x30
    80004d42:	4725                	li	a4,9
    80004d44:	0ed76663          	bltu	a4,a3,80004e30 <filewrite+0x152>
    80004d48:	0792                	slli	a5,a5,0x4
    80004d4a:	00021717          	auipc	a4,0x21
    80004d4e:	1d670713          	addi	a4,a4,470 # 80025f20 <devsw>
    80004d52:	97ba                	add	a5,a5,a4
    80004d54:	679c                	ld	a5,8(a5)
    80004d56:	cff9                	beqz	a5,80004e34 <filewrite+0x156>
    ret = devsw[f->major].write(1, addr, n);
    80004d58:	4505                	li	a0,1
    80004d5a:	9782                	jalr	a5
    80004d5c:	a841                	j	80004dec <filewrite+0x10e>
    80004d5e:	00048c1b          	sext.w	s8,s1
      int n1 = n - i;
      if(n1 > max)
        n1 = max;

      begin_op();
    80004d62:	00000097          	auipc	ra,0x0
    80004d66:	8ac080e7          	jalr	-1876(ra) # 8000460e <begin_op>
      ilock(f->ip);
    80004d6a:	01893503          	ld	a0,24(s2)
    80004d6e:	fffff097          	auipc	ra,0xfffff
    80004d72:	ed0080e7          	jalr	-304(ra) # 80003c3e <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004d76:	8762                	mv	a4,s8
    80004d78:	02092683          	lw	a3,32(s2)
    80004d7c:	01598633          	add	a2,s3,s5
    80004d80:	4585                	li	a1,1
    80004d82:	01893503          	ld	a0,24(s2)
    80004d86:	fffff097          	auipc	ra,0xfffff
    80004d8a:	264080e7          	jalr	612(ra) # 80003fea <writei>
    80004d8e:	84aa                	mv	s1,a0
    80004d90:	02a05f63          	blez	a0,80004dce <filewrite+0xf0>
        f->off += r;
    80004d94:	02092783          	lw	a5,32(s2)
    80004d98:	9fa9                	addw	a5,a5,a0
    80004d9a:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004d9e:	01893503          	ld	a0,24(s2)
    80004da2:	fffff097          	auipc	ra,0xfffff
    80004da6:	f5e080e7          	jalr	-162(ra) # 80003d00 <iunlock>
      end_op();
    80004daa:	00000097          	auipc	ra,0x0
    80004dae:	8e4080e7          	jalr	-1820(ra) # 8000468e <end_op>

      if(r < 0)
        break;
      if(r != n1)
    80004db2:	049c1963          	bne	s8,s1,80004e04 <filewrite+0x126>
        panic("short filewrite");
      i += r;
    80004db6:	013489bb          	addw	s3,s1,s3
    while(i < n){
    80004dba:	0349d663          	bge	s3,s4,80004de6 <filewrite+0x108>
      int n1 = n - i;
    80004dbe:	413a07bb          	subw	a5,s4,s3
      if(n1 > max)
    80004dc2:	84be                	mv	s1,a5
    80004dc4:	2781                	sext.w	a5,a5
    80004dc6:	f8fb5ce3          	bge	s6,a5,80004d5e <filewrite+0x80>
    80004dca:	84de                	mv	s1,s7
    80004dcc:	bf49                	j	80004d5e <filewrite+0x80>
      iunlock(f->ip);
    80004dce:	01893503          	ld	a0,24(s2)
    80004dd2:	fffff097          	auipc	ra,0xfffff
    80004dd6:	f2e080e7          	jalr	-210(ra) # 80003d00 <iunlock>
      end_op();
    80004dda:	00000097          	auipc	ra,0x0
    80004dde:	8b4080e7          	jalr	-1868(ra) # 8000468e <end_op>
      if(r < 0)
    80004de2:	fc04d8e3          	bgez	s1,80004db2 <filewrite+0xd4>
    }
    ret = (i == n ? n : -1);
    80004de6:	8552                	mv	a0,s4
    80004de8:	033a1863          	bne	s4,s3,80004e18 <filewrite+0x13a>
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004dec:	60a6                	ld	ra,72(sp)
    80004dee:	6406                	ld	s0,64(sp)
    80004df0:	74e2                	ld	s1,56(sp)
    80004df2:	7942                	ld	s2,48(sp)
    80004df4:	79a2                	ld	s3,40(sp)
    80004df6:	7a02                	ld	s4,32(sp)
    80004df8:	6ae2                	ld	s5,24(sp)
    80004dfa:	6b42                	ld	s6,16(sp)
    80004dfc:	6ba2                	ld	s7,8(sp)
    80004dfe:	6c02                	ld	s8,0(sp)
    80004e00:	6161                	addi	sp,sp,80
    80004e02:	8082                	ret
        panic("short filewrite");
    80004e04:	00004517          	auipc	a0,0x4
    80004e08:	94450513          	addi	a0,a0,-1724 # 80008748 <syscalls+0x280>
    80004e0c:	ffffb097          	auipc	ra,0xffffb
    80004e10:	744080e7          	jalr	1860(ra) # 80000550 <panic>
    int i = 0;
    80004e14:	4981                	li	s3,0
    80004e16:	bfc1                	j	80004de6 <filewrite+0x108>
    ret = (i == n ? n : -1);
    80004e18:	557d                	li	a0,-1
    80004e1a:	bfc9                	j	80004dec <filewrite+0x10e>
    panic("filewrite");
    80004e1c:	00004517          	auipc	a0,0x4
    80004e20:	93c50513          	addi	a0,a0,-1732 # 80008758 <syscalls+0x290>
    80004e24:	ffffb097          	auipc	ra,0xffffb
    80004e28:	72c080e7          	jalr	1836(ra) # 80000550 <panic>
    return -1;
    80004e2c:	557d                	li	a0,-1
}
    80004e2e:	8082                	ret
      return -1;
    80004e30:	557d                	li	a0,-1
    80004e32:	bf6d                	j	80004dec <filewrite+0x10e>
    80004e34:	557d                	li	a0,-1
    80004e36:	bf5d                	j	80004dec <filewrite+0x10e>

0000000080004e38 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004e38:	7179                	addi	sp,sp,-48
    80004e3a:	f406                	sd	ra,40(sp)
    80004e3c:	f022                	sd	s0,32(sp)
    80004e3e:	ec26                	sd	s1,24(sp)
    80004e40:	e84a                	sd	s2,16(sp)
    80004e42:	e44e                	sd	s3,8(sp)
    80004e44:	e052                	sd	s4,0(sp)
    80004e46:	1800                	addi	s0,sp,48
    80004e48:	84aa                	mv	s1,a0
    80004e4a:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004e4c:	0005b023          	sd	zero,0(a1)
    80004e50:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004e54:	00000097          	auipc	ra,0x0
    80004e58:	bd2080e7          	jalr	-1070(ra) # 80004a26 <filealloc>
    80004e5c:	e088                	sd	a0,0(s1)
    80004e5e:	c551                	beqz	a0,80004eea <pipealloc+0xb2>
    80004e60:	00000097          	auipc	ra,0x0
    80004e64:	bc6080e7          	jalr	-1082(ra) # 80004a26 <filealloc>
    80004e68:	00aa3023          	sd	a0,0(s4)
    80004e6c:	c92d                	beqz	a0,80004ede <pipealloc+0xa6>
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80004e6e:	ffffc097          	auipc	ra,0xffffc
    80004e72:	df0080e7          	jalr	-528(ra) # 80000c5e <kalloc>
    80004e76:	892a                	mv	s2,a0
    80004e78:	c125                	beqz	a0,80004ed8 <pipealloc+0xa0>
    goto bad;
  pi->readopen = 1;
    80004e7a:	4985                	li	s3,1
    80004e7c:	23352423          	sw	s3,552(a0)
  pi->writeopen = 1;
    80004e80:	23352623          	sw	s3,556(a0)
  pi->nwrite = 0;
    80004e84:	22052223          	sw	zero,548(a0)
  pi->nread = 0;
    80004e88:	22052023          	sw	zero,544(a0)
  initlock(&pi->lock, "pipe");
    80004e8c:	00004597          	auipc	a1,0x4
    80004e90:	8dc58593          	addi	a1,a1,-1828 # 80008768 <syscalls+0x2a0>
    80004e94:	ffffc097          	auipc	ra,0xffffc
    80004e98:	084080e7          	jalr	132(ra) # 80000f18 <initlock>
  (*f0)->type = FD_PIPE;
    80004e9c:	609c                	ld	a5,0(s1)
    80004e9e:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004ea2:	609c                	ld	a5,0(s1)
    80004ea4:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004ea8:	609c                	ld	a5,0(s1)
    80004eaa:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004eae:	609c                	ld	a5,0(s1)
    80004eb0:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004eb4:	000a3783          	ld	a5,0(s4)
    80004eb8:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004ebc:	000a3783          	ld	a5,0(s4)
    80004ec0:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004ec4:	000a3783          	ld	a5,0(s4)
    80004ec8:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004ecc:	000a3783          	ld	a5,0(s4)
    80004ed0:	0127b823          	sd	s2,16(a5)
  return 0;
    80004ed4:	4501                	li	a0,0
    80004ed6:	a025                	j	80004efe <pipealloc+0xc6>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    80004ed8:	6088                	ld	a0,0(s1)
    80004eda:	e501                	bnez	a0,80004ee2 <pipealloc+0xaa>
    80004edc:	a039                	j	80004eea <pipealloc+0xb2>
    80004ede:	6088                	ld	a0,0(s1)
    80004ee0:	c51d                	beqz	a0,80004f0e <pipealloc+0xd6>
    fileclose(*f0);
    80004ee2:	00000097          	auipc	ra,0x0
    80004ee6:	c00080e7          	jalr	-1024(ra) # 80004ae2 <fileclose>
  if(*f1)
    80004eea:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004eee:	557d                	li	a0,-1
  if(*f1)
    80004ef0:	c799                	beqz	a5,80004efe <pipealloc+0xc6>
    fileclose(*f1);
    80004ef2:	853e                	mv	a0,a5
    80004ef4:	00000097          	auipc	ra,0x0
    80004ef8:	bee080e7          	jalr	-1042(ra) # 80004ae2 <fileclose>
  return -1;
    80004efc:	557d                	li	a0,-1
}
    80004efe:	70a2                	ld	ra,40(sp)
    80004f00:	7402                	ld	s0,32(sp)
    80004f02:	64e2                	ld	s1,24(sp)
    80004f04:	6942                	ld	s2,16(sp)
    80004f06:	69a2                	ld	s3,8(sp)
    80004f08:	6a02                	ld	s4,0(sp)
    80004f0a:	6145                	addi	sp,sp,48
    80004f0c:	8082                	ret
  return -1;
    80004f0e:	557d                	li	a0,-1
    80004f10:	b7fd                	j	80004efe <pipealloc+0xc6>

0000000080004f12 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004f12:	1101                	addi	sp,sp,-32
    80004f14:	ec06                	sd	ra,24(sp)
    80004f16:	e822                	sd	s0,16(sp)
    80004f18:	e426                	sd	s1,8(sp)
    80004f1a:	e04a                	sd	s2,0(sp)
    80004f1c:	1000                	addi	s0,sp,32
    80004f1e:	84aa                	mv	s1,a0
    80004f20:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004f22:	ffffc097          	auipc	ra,0xffffc
    80004f26:	e7a080e7          	jalr	-390(ra) # 80000d9c <acquire>
  if(writable){
    80004f2a:	04090263          	beqz	s2,80004f6e <pipeclose+0x5c>
    pi->writeopen = 0;
    80004f2e:	2204a623          	sw	zero,556(s1)
    wakeup(&pi->nread);
    80004f32:	22048513          	addi	a0,s1,544
    80004f36:	ffffe097          	auipc	ra,0xffffe
    80004f3a:	844080e7          	jalr	-1980(ra) # 8000277a <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    80004f3e:	2284b783          	ld	a5,552(s1)
    80004f42:	ef9d                	bnez	a5,80004f80 <pipeclose+0x6e>
    release(&pi->lock);
    80004f44:	8526                	mv	a0,s1
    80004f46:	ffffc097          	auipc	ra,0xffffc
    80004f4a:	f26080e7          	jalr	-218(ra) # 80000e6c <release>
#ifdef LAB_LOCK
    freelock(&pi->lock);
    80004f4e:	8526                	mv	a0,s1
    80004f50:	ffffc097          	auipc	ra,0xffffc
    80004f54:	f64080e7          	jalr	-156(ra) # 80000eb4 <freelock>
#endif    
    kfree((char*)pi);
    80004f58:	8526                	mv	a0,s1
    80004f5a:	ffffc097          	auipc	ra,0xffffc
    80004f5e:	ad2080e7          	jalr	-1326(ra) # 80000a2c <kfree>
  } else
    release(&pi->lock);
}
    80004f62:	60e2                	ld	ra,24(sp)
    80004f64:	6442                	ld	s0,16(sp)
    80004f66:	64a2                	ld	s1,8(sp)
    80004f68:	6902                	ld	s2,0(sp)
    80004f6a:	6105                	addi	sp,sp,32
    80004f6c:	8082                	ret
    pi->readopen = 0;
    80004f6e:	2204a423          	sw	zero,552(s1)
    wakeup(&pi->nwrite);
    80004f72:	22448513          	addi	a0,s1,548
    80004f76:	ffffe097          	auipc	ra,0xffffe
    80004f7a:	804080e7          	jalr	-2044(ra) # 8000277a <wakeup>
    80004f7e:	b7c1                	j	80004f3e <pipeclose+0x2c>
    release(&pi->lock);
    80004f80:	8526                	mv	a0,s1
    80004f82:	ffffc097          	auipc	ra,0xffffc
    80004f86:	eea080e7          	jalr	-278(ra) # 80000e6c <release>
}
    80004f8a:	bfe1                	j	80004f62 <pipeclose+0x50>

0000000080004f8c <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004f8c:	7119                	addi	sp,sp,-128
    80004f8e:	fc86                	sd	ra,120(sp)
    80004f90:	f8a2                	sd	s0,112(sp)
    80004f92:	f4a6                	sd	s1,104(sp)
    80004f94:	f0ca                	sd	s2,96(sp)
    80004f96:	ecce                	sd	s3,88(sp)
    80004f98:	e8d2                	sd	s4,80(sp)
    80004f9a:	e4d6                	sd	s5,72(sp)
    80004f9c:	e0da                	sd	s6,64(sp)
    80004f9e:	fc5e                	sd	s7,56(sp)
    80004fa0:	f862                	sd	s8,48(sp)
    80004fa2:	f466                	sd	s9,40(sp)
    80004fa4:	f06a                	sd	s10,32(sp)
    80004fa6:	ec6e                	sd	s11,24(sp)
    80004fa8:	0100                	addi	s0,sp,128
    80004faa:	84aa                	mv	s1,a0
    80004fac:	8cae                	mv	s9,a1
    80004fae:	8b32                	mv	s6,a2
  int i;
  char ch;
  struct proc *pr = myproc();
    80004fb0:	ffffd097          	auipc	ra,0xffffd
    80004fb4:	e34080e7          	jalr	-460(ra) # 80001de4 <myproc>
    80004fb8:	892a                	mv	s2,a0

  acquire(&pi->lock);
    80004fba:	8526                	mv	a0,s1
    80004fbc:	ffffc097          	auipc	ra,0xffffc
    80004fc0:	de0080e7          	jalr	-544(ra) # 80000d9c <acquire>
  for(i = 0; i < n; i++){
    80004fc4:	0d605963          	blez	s6,80005096 <pipewrite+0x10a>
    80004fc8:	89a6                	mv	s3,s1
    80004fca:	3b7d                	addiw	s6,s6,-1
    80004fcc:	1b02                	slli	s6,s6,0x20
    80004fce:	020b5b13          	srli	s6,s6,0x20
    80004fd2:	4b81                	li	s7,0
    while(pi->nwrite == pi->nread + PIPESIZE){  //DOC: pipewrite-full
      if(pi->readopen == 0 || pr->killed){
        release(&pi->lock);
        return -1;
      }
      wakeup(&pi->nread);
    80004fd4:	22048a93          	addi	s5,s1,544
      sleep(&pi->nwrite, &pi->lock);
    80004fd8:	22448a13          	addi	s4,s1,548
    }
    if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004fdc:	5dfd                	li	s11,-1
    80004fde:	000b8d1b          	sext.w	s10,s7
    80004fe2:	8c6a                	mv	s8,s10
    while(pi->nwrite == pi->nread + PIPESIZE){  //DOC: pipewrite-full
    80004fe4:	2204a783          	lw	a5,544(s1)
    80004fe8:	2244a703          	lw	a4,548(s1)
    80004fec:	2007879b          	addiw	a5,a5,512
    80004ff0:	02f71b63          	bne	a4,a5,80005026 <pipewrite+0x9a>
      if(pi->readopen == 0 || pr->killed){
    80004ff4:	2284a783          	lw	a5,552(s1)
    80004ff8:	cbad                	beqz	a5,8000506a <pipewrite+0xde>
    80004ffa:	03892783          	lw	a5,56(s2)
    80004ffe:	e7b5                	bnez	a5,8000506a <pipewrite+0xde>
      wakeup(&pi->nread);
    80005000:	8556                	mv	a0,s5
    80005002:	ffffd097          	auipc	ra,0xffffd
    80005006:	778080e7          	jalr	1912(ra) # 8000277a <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    8000500a:	85ce                	mv	a1,s3
    8000500c:	8552                	mv	a0,s4
    8000500e:	ffffd097          	auipc	ra,0xffffd
    80005012:	5e6080e7          	jalr	1510(ra) # 800025f4 <sleep>
    while(pi->nwrite == pi->nread + PIPESIZE){  //DOC: pipewrite-full
    80005016:	2204a783          	lw	a5,544(s1)
    8000501a:	2244a703          	lw	a4,548(s1)
    8000501e:	2007879b          	addiw	a5,a5,512
    80005022:	fcf709e3          	beq	a4,a5,80004ff4 <pipewrite+0x68>
    if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80005026:	4685                	li	a3,1
    80005028:	019b8633          	add	a2,s7,s9
    8000502c:	f8f40593          	addi	a1,s0,-113
    80005030:	05893503          	ld	a0,88(s2)
    80005034:	ffffd097          	auipc	ra,0xffffd
    80005038:	b30080e7          	jalr	-1232(ra) # 80001b64 <copyin>
    8000503c:	05b50e63          	beq	a0,s11,80005098 <pipewrite+0x10c>
      break;
    pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80005040:	2244a783          	lw	a5,548(s1)
    80005044:	0017871b          	addiw	a4,a5,1
    80005048:	22e4a223          	sw	a4,548(s1)
    8000504c:	1ff7f793          	andi	a5,a5,511
    80005050:	97a6                	add	a5,a5,s1
    80005052:	f8f44703          	lbu	a4,-113(s0)
    80005056:	02e78023          	sb	a4,32(a5)
  for(i = 0; i < n; i++){
    8000505a:	001d0c1b          	addiw	s8,s10,1
    8000505e:	001b8793          	addi	a5,s7,1 # 1001 <_entry-0x7fffefff>
    80005062:	036b8b63          	beq	s7,s6,80005098 <pipewrite+0x10c>
    80005066:	8bbe                	mv	s7,a5
    80005068:	bf9d                	j	80004fde <pipewrite+0x52>
        release(&pi->lock);
    8000506a:	8526                	mv	a0,s1
    8000506c:	ffffc097          	auipc	ra,0xffffc
    80005070:	e00080e7          	jalr	-512(ra) # 80000e6c <release>
        return -1;
    80005074:	5c7d                	li	s8,-1
  }
  wakeup(&pi->nread);
  release(&pi->lock);
  return i;
}
    80005076:	8562                	mv	a0,s8
    80005078:	70e6                	ld	ra,120(sp)
    8000507a:	7446                	ld	s0,112(sp)
    8000507c:	74a6                	ld	s1,104(sp)
    8000507e:	7906                	ld	s2,96(sp)
    80005080:	69e6                	ld	s3,88(sp)
    80005082:	6a46                	ld	s4,80(sp)
    80005084:	6aa6                	ld	s5,72(sp)
    80005086:	6b06                	ld	s6,64(sp)
    80005088:	7be2                	ld	s7,56(sp)
    8000508a:	7c42                	ld	s8,48(sp)
    8000508c:	7ca2                	ld	s9,40(sp)
    8000508e:	7d02                	ld	s10,32(sp)
    80005090:	6de2                	ld	s11,24(sp)
    80005092:	6109                	addi	sp,sp,128
    80005094:	8082                	ret
  for(i = 0; i < n; i++){
    80005096:	4c01                	li	s8,0
  wakeup(&pi->nread);
    80005098:	22048513          	addi	a0,s1,544
    8000509c:	ffffd097          	auipc	ra,0xffffd
    800050a0:	6de080e7          	jalr	1758(ra) # 8000277a <wakeup>
  release(&pi->lock);
    800050a4:	8526                	mv	a0,s1
    800050a6:	ffffc097          	auipc	ra,0xffffc
    800050aa:	dc6080e7          	jalr	-570(ra) # 80000e6c <release>
  return i;
    800050ae:	b7e1                	j	80005076 <pipewrite+0xea>

00000000800050b0 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    800050b0:	715d                	addi	sp,sp,-80
    800050b2:	e486                	sd	ra,72(sp)
    800050b4:	e0a2                	sd	s0,64(sp)
    800050b6:	fc26                	sd	s1,56(sp)
    800050b8:	f84a                	sd	s2,48(sp)
    800050ba:	f44e                	sd	s3,40(sp)
    800050bc:	f052                	sd	s4,32(sp)
    800050be:	ec56                	sd	s5,24(sp)
    800050c0:	e85a                	sd	s6,16(sp)
    800050c2:	0880                	addi	s0,sp,80
    800050c4:	84aa                	mv	s1,a0
    800050c6:	892e                	mv	s2,a1
    800050c8:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    800050ca:	ffffd097          	auipc	ra,0xffffd
    800050ce:	d1a080e7          	jalr	-742(ra) # 80001de4 <myproc>
    800050d2:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    800050d4:	8b26                	mv	s6,s1
    800050d6:	8526                	mv	a0,s1
    800050d8:	ffffc097          	auipc	ra,0xffffc
    800050dc:	cc4080e7          	jalr	-828(ra) # 80000d9c <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800050e0:	2204a703          	lw	a4,544(s1)
    800050e4:	2244a783          	lw	a5,548(s1)
    if(pr->killed){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    800050e8:	22048993          	addi	s3,s1,544
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800050ec:	02f71463          	bne	a4,a5,80005114 <piperead+0x64>
    800050f0:	22c4a783          	lw	a5,556(s1)
    800050f4:	c385                	beqz	a5,80005114 <piperead+0x64>
    if(pr->killed){
    800050f6:	038a2783          	lw	a5,56(s4)
    800050fa:	ebc1                	bnez	a5,8000518a <piperead+0xda>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    800050fc:	85da                	mv	a1,s6
    800050fe:	854e                	mv	a0,s3
    80005100:	ffffd097          	auipc	ra,0xffffd
    80005104:	4f4080e7          	jalr	1268(ra) # 800025f4 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80005108:	2204a703          	lw	a4,544(s1)
    8000510c:	2244a783          	lw	a5,548(s1)
    80005110:	fef700e3          	beq	a4,a5,800050f0 <piperead+0x40>
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80005114:	09505263          	blez	s5,80005198 <piperead+0xe8>
    80005118:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    8000511a:	5b7d                	li	s6,-1
    if(pi->nread == pi->nwrite)
    8000511c:	2204a783          	lw	a5,544(s1)
    80005120:	2244a703          	lw	a4,548(s1)
    80005124:	02f70d63          	beq	a4,a5,8000515e <piperead+0xae>
    ch = pi->data[pi->nread++ % PIPESIZE];
    80005128:	0017871b          	addiw	a4,a5,1
    8000512c:	22e4a023          	sw	a4,544(s1)
    80005130:	1ff7f793          	andi	a5,a5,511
    80005134:	97a6                	add	a5,a5,s1
    80005136:	0207c783          	lbu	a5,32(a5)
    8000513a:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    8000513e:	4685                	li	a3,1
    80005140:	fbf40613          	addi	a2,s0,-65
    80005144:	85ca                	mv	a1,s2
    80005146:	058a3503          	ld	a0,88(s4)
    8000514a:	ffffd097          	auipc	ra,0xffffd
    8000514e:	98e080e7          	jalr	-1650(ra) # 80001ad8 <copyout>
    80005152:	01650663          	beq	a0,s6,8000515e <piperead+0xae>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80005156:	2985                	addiw	s3,s3,1
    80005158:	0905                	addi	s2,s2,1
    8000515a:	fd3a91e3          	bne	s5,s3,8000511c <piperead+0x6c>
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    8000515e:	22448513          	addi	a0,s1,548
    80005162:	ffffd097          	auipc	ra,0xffffd
    80005166:	618080e7          	jalr	1560(ra) # 8000277a <wakeup>
  release(&pi->lock);
    8000516a:	8526                	mv	a0,s1
    8000516c:	ffffc097          	auipc	ra,0xffffc
    80005170:	d00080e7          	jalr	-768(ra) # 80000e6c <release>
  return i;
}
    80005174:	854e                	mv	a0,s3
    80005176:	60a6                	ld	ra,72(sp)
    80005178:	6406                	ld	s0,64(sp)
    8000517a:	74e2                	ld	s1,56(sp)
    8000517c:	7942                	ld	s2,48(sp)
    8000517e:	79a2                	ld	s3,40(sp)
    80005180:	7a02                	ld	s4,32(sp)
    80005182:	6ae2                	ld	s5,24(sp)
    80005184:	6b42                	ld	s6,16(sp)
    80005186:	6161                	addi	sp,sp,80
    80005188:	8082                	ret
      release(&pi->lock);
    8000518a:	8526                	mv	a0,s1
    8000518c:	ffffc097          	auipc	ra,0xffffc
    80005190:	ce0080e7          	jalr	-800(ra) # 80000e6c <release>
      return -1;
    80005194:	59fd                	li	s3,-1
    80005196:	bff9                	j	80005174 <piperead+0xc4>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80005198:	4981                	li	s3,0
    8000519a:	b7d1                	j	8000515e <piperead+0xae>

000000008000519c <exec>:

static int loadseg(pde_t *pgdir, uint64 addr, struct inode *ip, uint offset, uint sz);

int
exec(char *path, char **argv)
{
    8000519c:	df010113          	addi	sp,sp,-528
    800051a0:	20113423          	sd	ra,520(sp)
    800051a4:	20813023          	sd	s0,512(sp)
    800051a8:	ffa6                	sd	s1,504(sp)
    800051aa:	fbca                	sd	s2,496(sp)
    800051ac:	f7ce                	sd	s3,488(sp)
    800051ae:	f3d2                	sd	s4,480(sp)
    800051b0:	efd6                	sd	s5,472(sp)
    800051b2:	ebda                	sd	s6,464(sp)
    800051b4:	e7de                	sd	s7,456(sp)
    800051b6:	e3e2                	sd	s8,448(sp)
    800051b8:	ff66                	sd	s9,440(sp)
    800051ba:	fb6a                	sd	s10,432(sp)
    800051bc:	f76e                	sd	s11,424(sp)
    800051be:	0c00                	addi	s0,sp,528
    800051c0:	84aa                	mv	s1,a0
    800051c2:	dea43c23          	sd	a0,-520(s0)
    800051c6:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG+1], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    800051ca:	ffffd097          	auipc	ra,0xffffd
    800051ce:	c1a080e7          	jalr	-998(ra) # 80001de4 <myproc>
    800051d2:	892a                	mv	s2,a0

  begin_op();
    800051d4:	fffff097          	auipc	ra,0xfffff
    800051d8:	43a080e7          	jalr	1082(ra) # 8000460e <begin_op>

  if((ip = namei(path)) == 0){
    800051dc:	8526                	mv	a0,s1
    800051de:	fffff097          	auipc	ra,0xfffff
    800051e2:	214080e7          	jalr	532(ra) # 800043f2 <namei>
    800051e6:	c92d                	beqz	a0,80005258 <exec+0xbc>
    800051e8:	84aa                	mv	s1,a0
    end_op();
    return -1;
  }
  ilock(ip);
    800051ea:	fffff097          	auipc	ra,0xfffff
    800051ee:	a54080e7          	jalr	-1452(ra) # 80003c3e <ilock>

  // Check ELF header
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    800051f2:	04000713          	li	a4,64
    800051f6:	4681                	li	a3,0
    800051f8:	e4840613          	addi	a2,s0,-440
    800051fc:	4581                	li	a1,0
    800051fe:	8526                	mv	a0,s1
    80005200:	fffff097          	auipc	ra,0xfffff
    80005204:	cf2080e7          	jalr	-782(ra) # 80003ef2 <readi>
    80005208:	04000793          	li	a5,64
    8000520c:	00f51a63          	bne	a0,a5,80005220 <exec+0x84>
    goto bad;
  if(elf.magic != ELF_MAGIC)
    80005210:	e4842703          	lw	a4,-440(s0)
    80005214:	464c47b7          	lui	a5,0x464c4
    80005218:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    8000521c:	04f70463          	beq	a4,a5,80005264 <exec+0xc8>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80005220:	8526                	mv	a0,s1
    80005222:	fffff097          	auipc	ra,0xfffff
    80005226:	c7e080e7          	jalr	-898(ra) # 80003ea0 <iunlockput>
    end_op();
    8000522a:	fffff097          	auipc	ra,0xfffff
    8000522e:	464080e7          	jalr	1124(ra) # 8000468e <end_op>
  }
  return -1;
    80005232:	557d                	li	a0,-1
}
    80005234:	20813083          	ld	ra,520(sp)
    80005238:	20013403          	ld	s0,512(sp)
    8000523c:	74fe                	ld	s1,504(sp)
    8000523e:	795e                	ld	s2,496(sp)
    80005240:	79be                	ld	s3,488(sp)
    80005242:	7a1e                	ld	s4,480(sp)
    80005244:	6afe                	ld	s5,472(sp)
    80005246:	6b5e                	ld	s6,464(sp)
    80005248:	6bbe                	ld	s7,456(sp)
    8000524a:	6c1e                	ld	s8,448(sp)
    8000524c:	7cfa                	ld	s9,440(sp)
    8000524e:	7d5a                	ld	s10,432(sp)
    80005250:	7dba                	ld	s11,424(sp)
    80005252:	21010113          	addi	sp,sp,528
    80005256:	8082                	ret
    end_op();
    80005258:	fffff097          	auipc	ra,0xfffff
    8000525c:	436080e7          	jalr	1078(ra) # 8000468e <end_op>
    return -1;
    80005260:	557d                	li	a0,-1
    80005262:	bfc9                	j	80005234 <exec+0x98>
  if((pagetable = proc_pagetable(p)) == 0)
    80005264:	854a                	mv	a0,s2
    80005266:	ffffd097          	auipc	ra,0xffffd
    8000526a:	c42080e7          	jalr	-958(ra) # 80001ea8 <proc_pagetable>
    8000526e:	8baa                	mv	s7,a0
    80005270:	d945                	beqz	a0,80005220 <exec+0x84>
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80005272:	e6842983          	lw	s3,-408(s0)
    80005276:	e8045783          	lhu	a5,-384(s0)
    8000527a:	c7ad                	beqz	a5,800052e4 <exec+0x148>
  uint64 argc, sz = 0, sp, ustack[MAXARG+1], stackbase;
    8000527c:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000527e:	4b01                	li	s6,0
    if(ph.vaddr % PGSIZE != 0)
    80005280:	6c85                	lui	s9,0x1
    80005282:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80005286:	def43823          	sd	a5,-528(s0)
    8000528a:	a42d                	j	800054b4 <exec+0x318>
    panic("loadseg: va must be page aligned");

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    8000528c:	00003517          	auipc	a0,0x3
    80005290:	4e450513          	addi	a0,a0,1252 # 80008770 <syscalls+0x2a8>
    80005294:	ffffb097          	auipc	ra,0xffffb
    80005298:	2bc080e7          	jalr	700(ra) # 80000550 <panic>
    if(sz - i < PGSIZE)
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    8000529c:	8756                	mv	a4,s5
    8000529e:	012d86bb          	addw	a3,s11,s2
    800052a2:	4581                	li	a1,0
    800052a4:	8526                	mv	a0,s1
    800052a6:	fffff097          	auipc	ra,0xfffff
    800052aa:	c4c080e7          	jalr	-948(ra) # 80003ef2 <readi>
    800052ae:	2501                	sext.w	a0,a0
    800052b0:	1aaa9963          	bne	s5,a0,80005462 <exec+0x2c6>
  for(i = 0; i < sz; i += PGSIZE){
    800052b4:	6785                	lui	a5,0x1
    800052b6:	0127893b          	addw	s2,a5,s2
    800052ba:	77fd                	lui	a5,0xfffff
    800052bc:	01478a3b          	addw	s4,a5,s4
    800052c0:	1f897163          	bgeu	s2,s8,800054a2 <exec+0x306>
    pa = walkaddr(pagetable, va + i);
    800052c4:	02091593          	slli	a1,s2,0x20
    800052c8:	9181                	srli	a1,a1,0x20
    800052ca:	95ea                	add	a1,a1,s10
    800052cc:	855e                	mv	a0,s7
    800052ce:	ffffc097          	auipc	ra,0xffffc
    800052d2:	248080e7          	jalr	584(ra) # 80001516 <walkaddr>
    800052d6:	862a                	mv	a2,a0
    if(pa == 0)
    800052d8:	d955                	beqz	a0,8000528c <exec+0xf0>
      n = PGSIZE;
    800052da:	8ae6                	mv	s5,s9
    if(sz - i < PGSIZE)
    800052dc:	fd9a70e3          	bgeu	s4,s9,8000529c <exec+0x100>
      n = sz - i;
    800052e0:	8ad2                	mv	s5,s4
    800052e2:	bf6d                	j	8000529c <exec+0x100>
  uint64 argc, sz = 0, sp, ustack[MAXARG+1], stackbase;
    800052e4:	4901                	li	s2,0
  iunlockput(ip);
    800052e6:	8526                	mv	a0,s1
    800052e8:	fffff097          	auipc	ra,0xfffff
    800052ec:	bb8080e7          	jalr	-1096(ra) # 80003ea0 <iunlockput>
  end_op();
    800052f0:	fffff097          	auipc	ra,0xfffff
    800052f4:	39e080e7          	jalr	926(ra) # 8000468e <end_op>
  p = myproc();
    800052f8:	ffffd097          	auipc	ra,0xffffd
    800052fc:	aec080e7          	jalr	-1300(ra) # 80001de4 <myproc>
    80005300:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    80005302:	05053d03          	ld	s10,80(a0)
  sz = PGROUNDUP(sz);
    80005306:	6785                	lui	a5,0x1
    80005308:	17fd                	addi	a5,a5,-1
    8000530a:	993e                	add	s2,s2,a5
    8000530c:	757d                	lui	a0,0xfffff
    8000530e:	00a977b3          	and	a5,s2,a0
    80005312:	e0f43423          	sd	a5,-504(s0)
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE)) == 0)
    80005316:	6609                	lui	a2,0x2
    80005318:	963e                	add	a2,a2,a5
    8000531a:	85be                	mv	a1,a5
    8000531c:	855e                	mv	a0,s7
    8000531e:	ffffc097          	auipc	ra,0xffffc
    80005322:	56a080e7          	jalr	1386(ra) # 80001888 <uvmalloc>
    80005326:	8b2a                	mv	s6,a0
  ip = 0;
    80005328:	4481                	li	s1,0
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE)) == 0)
    8000532a:	12050c63          	beqz	a0,80005462 <exec+0x2c6>
  uvmclear(pagetable, sz-2*PGSIZE);
    8000532e:	75f9                	lui	a1,0xffffe
    80005330:	95aa                	add	a1,a1,a0
    80005332:	855e                	mv	a0,s7
    80005334:	ffffc097          	auipc	ra,0xffffc
    80005338:	772080e7          	jalr	1906(ra) # 80001aa6 <uvmclear>
  stackbase = sp - PGSIZE;
    8000533c:	7c7d                	lui	s8,0xfffff
    8000533e:	9c5a                	add	s8,s8,s6
  for(argc = 0; argv[argc]; argc++) {
    80005340:	e0043783          	ld	a5,-512(s0)
    80005344:	6388                	ld	a0,0(a5)
    80005346:	c535                	beqz	a0,800053b2 <exec+0x216>
    80005348:	e8840993          	addi	s3,s0,-376
    8000534c:	f8840c93          	addi	s9,s0,-120
  sp = sz;
    80005350:	895a                	mv	s2,s6
    sp -= strlen(argv[argc]) + 1;
    80005352:	ffffc097          	auipc	ra,0xffffc
    80005356:	fb2080e7          	jalr	-78(ra) # 80001304 <strlen>
    8000535a:	2505                	addiw	a0,a0,1
    8000535c:	40a90933          	sub	s2,s2,a0
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80005360:	ff097913          	andi	s2,s2,-16
    if(sp < stackbase)
    80005364:	13896363          	bltu	s2,s8,8000548a <exec+0x2ee>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80005368:	e0043d83          	ld	s11,-512(s0)
    8000536c:	000dba03          	ld	s4,0(s11) # 8000 <_entry-0x7fff8000>
    80005370:	8552                	mv	a0,s4
    80005372:	ffffc097          	auipc	ra,0xffffc
    80005376:	f92080e7          	jalr	-110(ra) # 80001304 <strlen>
    8000537a:	0015069b          	addiw	a3,a0,1
    8000537e:	8652                	mv	a2,s4
    80005380:	85ca                	mv	a1,s2
    80005382:	855e                	mv	a0,s7
    80005384:	ffffc097          	auipc	ra,0xffffc
    80005388:	754080e7          	jalr	1876(ra) # 80001ad8 <copyout>
    8000538c:	10054363          	bltz	a0,80005492 <exec+0x2f6>
    ustack[argc] = sp;
    80005390:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80005394:	0485                	addi	s1,s1,1
    80005396:	008d8793          	addi	a5,s11,8
    8000539a:	e0f43023          	sd	a5,-512(s0)
    8000539e:	008db503          	ld	a0,8(s11)
    800053a2:	c911                	beqz	a0,800053b6 <exec+0x21a>
    if(argc >= MAXARG)
    800053a4:	09a1                	addi	s3,s3,8
    800053a6:	fb3c96e3          	bne	s9,s3,80005352 <exec+0x1b6>
  sz = sz1;
    800053aa:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    800053ae:	4481                	li	s1,0
    800053b0:	a84d                	j	80005462 <exec+0x2c6>
  sp = sz;
    800053b2:	895a                	mv	s2,s6
  for(argc = 0; argv[argc]; argc++) {
    800053b4:	4481                	li	s1,0
  ustack[argc] = 0;
    800053b6:	00349793          	slli	a5,s1,0x3
    800053ba:	f9040713          	addi	a4,s0,-112
    800053be:	97ba                	add	a5,a5,a4
    800053c0:	ee07bc23          	sd	zero,-264(a5) # ef8 <_entry-0x7ffff108>
  sp -= (argc+1) * sizeof(uint64);
    800053c4:	00148693          	addi	a3,s1,1
    800053c8:	068e                	slli	a3,a3,0x3
    800053ca:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    800053ce:	ff097913          	andi	s2,s2,-16
  if(sp < stackbase)
    800053d2:	01897663          	bgeu	s2,s8,800053de <exec+0x242>
  sz = sz1;
    800053d6:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    800053da:	4481                	li	s1,0
    800053dc:	a059                	j	80005462 <exec+0x2c6>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    800053de:	e8840613          	addi	a2,s0,-376
    800053e2:	85ca                	mv	a1,s2
    800053e4:	855e                	mv	a0,s7
    800053e6:	ffffc097          	auipc	ra,0xffffc
    800053ea:	6f2080e7          	jalr	1778(ra) # 80001ad8 <copyout>
    800053ee:	0a054663          	bltz	a0,8000549a <exec+0x2fe>
  p->trapframe->a1 = sp;
    800053f2:	060ab783          	ld	a5,96(s5)
    800053f6:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    800053fa:	df843783          	ld	a5,-520(s0)
    800053fe:	0007c703          	lbu	a4,0(a5)
    80005402:	cf11                	beqz	a4,8000541e <exec+0x282>
    80005404:	0785                	addi	a5,a5,1
    if(*s == '/')
    80005406:	02f00693          	li	a3,47
    8000540a:	a029                	j	80005414 <exec+0x278>
  for(last=s=path; *s; s++)
    8000540c:	0785                	addi	a5,a5,1
    8000540e:	fff7c703          	lbu	a4,-1(a5)
    80005412:	c711                	beqz	a4,8000541e <exec+0x282>
    if(*s == '/')
    80005414:	fed71ce3          	bne	a4,a3,8000540c <exec+0x270>
      last = s+1;
    80005418:	def43c23          	sd	a5,-520(s0)
    8000541c:	bfc5                	j	8000540c <exec+0x270>
  safestrcpy(p->name, last, sizeof(p->name));
    8000541e:	4641                	li	a2,16
    80005420:	df843583          	ld	a1,-520(s0)
    80005424:	160a8513          	addi	a0,s5,352
    80005428:	ffffc097          	auipc	ra,0xffffc
    8000542c:	eaa080e7          	jalr	-342(ra) # 800012d2 <safestrcpy>
  oldpagetable = p->pagetable;
    80005430:	058ab503          	ld	a0,88(s5)
  p->pagetable = pagetable;
    80005434:	057abc23          	sd	s7,88(s5)
  p->sz = sz;
    80005438:	056ab823          	sd	s6,80(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    8000543c:	060ab783          	ld	a5,96(s5)
    80005440:	e6043703          	ld	a4,-416(s0)
    80005444:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80005446:	060ab783          	ld	a5,96(s5)
    8000544a:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    8000544e:	85ea                	mv	a1,s10
    80005450:	ffffd097          	auipc	ra,0xffffd
    80005454:	af4080e7          	jalr	-1292(ra) # 80001f44 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80005458:	0004851b          	sext.w	a0,s1
    8000545c:	bbe1                	j	80005234 <exec+0x98>
    8000545e:	e1243423          	sd	s2,-504(s0)
    proc_freepagetable(pagetable, sz);
    80005462:	e0843583          	ld	a1,-504(s0)
    80005466:	855e                	mv	a0,s7
    80005468:	ffffd097          	auipc	ra,0xffffd
    8000546c:	adc080e7          	jalr	-1316(ra) # 80001f44 <proc_freepagetable>
  if(ip){
    80005470:	da0498e3          	bnez	s1,80005220 <exec+0x84>
  return -1;
    80005474:	557d                	li	a0,-1
    80005476:	bb7d                	j	80005234 <exec+0x98>
    80005478:	e1243423          	sd	s2,-504(s0)
    8000547c:	b7dd                	j	80005462 <exec+0x2c6>
    8000547e:	e1243423          	sd	s2,-504(s0)
    80005482:	b7c5                	j	80005462 <exec+0x2c6>
    80005484:	e1243423          	sd	s2,-504(s0)
    80005488:	bfe9                	j	80005462 <exec+0x2c6>
  sz = sz1;
    8000548a:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    8000548e:	4481                	li	s1,0
    80005490:	bfc9                	j	80005462 <exec+0x2c6>
  sz = sz1;
    80005492:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    80005496:	4481                	li	s1,0
    80005498:	b7e9                	j	80005462 <exec+0x2c6>
  sz = sz1;
    8000549a:	e1643423          	sd	s6,-504(s0)
  ip = 0;
    8000549e:	4481                	li	s1,0
    800054a0:	b7c9                	j	80005462 <exec+0x2c6>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz)) == 0)
    800054a2:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800054a6:	2b05                	addiw	s6,s6,1
    800054a8:	0389899b          	addiw	s3,s3,56
    800054ac:	e8045783          	lhu	a5,-384(s0)
    800054b0:	e2fb5be3          	bge	s6,a5,800052e6 <exec+0x14a>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    800054b4:	2981                	sext.w	s3,s3
    800054b6:	03800713          	li	a4,56
    800054ba:	86ce                	mv	a3,s3
    800054bc:	e1040613          	addi	a2,s0,-496
    800054c0:	4581                	li	a1,0
    800054c2:	8526                	mv	a0,s1
    800054c4:	fffff097          	auipc	ra,0xfffff
    800054c8:	a2e080e7          	jalr	-1490(ra) # 80003ef2 <readi>
    800054cc:	03800793          	li	a5,56
    800054d0:	f8f517e3          	bne	a0,a5,8000545e <exec+0x2c2>
    if(ph.type != ELF_PROG_LOAD)
    800054d4:	e1042783          	lw	a5,-496(s0)
    800054d8:	4705                	li	a4,1
    800054da:	fce796e3          	bne	a5,a4,800054a6 <exec+0x30a>
    if(ph.memsz < ph.filesz)
    800054de:	e3843603          	ld	a2,-456(s0)
    800054e2:	e3043783          	ld	a5,-464(s0)
    800054e6:	f8f669e3          	bltu	a2,a5,80005478 <exec+0x2dc>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    800054ea:	e2043783          	ld	a5,-480(s0)
    800054ee:	963e                	add	a2,a2,a5
    800054f0:	f8f667e3          	bltu	a2,a5,8000547e <exec+0x2e2>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz)) == 0)
    800054f4:	85ca                	mv	a1,s2
    800054f6:	855e                	mv	a0,s7
    800054f8:	ffffc097          	auipc	ra,0xffffc
    800054fc:	390080e7          	jalr	912(ra) # 80001888 <uvmalloc>
    80005500:	e0a43423          	sd	a0,-504(s0)
    80005504:	d141                	beqz	a0,80005484 <exec+0x2e8>
    if(ph.vaddr % PGSIZE != 0)
    80005506:	e2043d03          	ld	s10,-480(s0)
    8000550a:	df043783          	ld	a5,-528(s0)
    8000550e:	00fd77b3          	and	a5,s10,a5
    80005512:	fba1                	bnez	a5,80005462 <exec+0x2c6>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80005514:	e1842d83          	lw	s11,-488(s0)
    80005518:	e3042c03          	lw	s8,-464(s0)
  for(i = 0; i < sz; i += PGSIZE){
    8000551c:	f80c03e3          	beqz	s8,800054a2 <exec+0x306>
    80005520:	8a62                	mv	s4,s8
    80005522:	4901                	li	s2,0
    80005524:	b345                	j	800052c4 <exec+0x128>

0000000080005526 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80005526:	7179                	addi	sp,sp,-48
    80005528:	f406                	sd	ra,40(sp)
    8000552a:	f022                	sd	s0,32(sp)
    8000552c:	ec26                	sd	s1,24(sp)
    8000552e:	e84a                	sd	s2,16(sp)
    80005530:	1800                	addi	s0,sp,48
    80005532:	892e                	mv	s2,a1
    80005534:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  if(argint(n, &fd) < 0)
    80005536:	fdc40593          	addi	a1,s0,-36
    8000553a:	ffffe097          	auipc	ra,0xffffe
    8000553e:	968080e7          	jalr	-1688(ra) # 80002ea2 <argint>
    80005542:	04054063          	bltz	a0,80005582 <argfd+0x5c>
    return -1;
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80005546:	fdc42703          	lw	a4,-36(s0)
    8000554a:	47bd                	li	a5,15
    8000554c:	02e7ed63          	bltu	a5,a4,80005586 <argfd+0x60>
    80005550:	ffffd097          	auipc	ra,0xffffd
    80005554:	894080e7          	jalr	-1900(ra) # 80001de4 <myproc>
    80005558:	fdc42703          	lw	a4,-36(s0)
    8000555c:	01a70793          	addi	a5,a4,26
    80005560:	078e                	slli	a5,a5,0x3
    80005562:	953e                	add	a0,a0,a5
    80005564:	651c                	ld	a5,8(a0)
    80005566:	c395                	beqz	a5,8000558a <argfd+0x64>
    return -1;
  if(pfd)
    80005568:	00090463          	beqz	s2,80005570 <argfd+0x4a>
    *pfd = fd;
    8000556c:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80005570:	4501                	li	a0,0
  if(pf)
    80005572:	c091                	beqz	s1,80005576 <argfd+0x50>
    *pf = f;
    80005574:	e09c                	sd	a5,0(s1)
}
    80005576:	70a2                	ld	ra,40(sp)
    80005578:	7402                	ld	s0,32(sp)
    8000557a:	64e2                	ld	s1,24(sp)
    8000557c:	6942                	ld	s2,16(sp)
    8000557e:	6145                	addi	sp,sp,48
    80005580:	8082                	ret
    return -1;
    80005582:	557d                	li	a0,-1
    80005584:	bfcd                	j	80005576 <argfd+0x50>
    return -1;
    80005586:	557d                	li	a0,-1
    80005588:	b7fd                	j	80005576 <argfd+0x50>
    8000558a:	557d                	li	a0,-1
    8000558c:	b7ed                	j	80005576 <argfd+0x50>

000000008000558e <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    8000558e:	1101                	addi	sp,sp,-32
    80005590:	ec06                	sd	ra,24(sp)
    80005592:	e822                	sd	s0,16(sp)
    80005594:	e426                	sd	s1,8(sp)
    80005596:	1000                	addi	s0,sp,32
    80005598:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    8000559a:	ffffd097          	auipc	ra,0xffffd
    8000559e:	84a080e7          	jalr	-1974(ra) # 80001de4 <myproc>
    800055a2:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    800055a4:	0d850793          	addi	a5,a0,216 # fffffffffffff0d8 <end+0xffffffff7ffd40b0>
    800055a8:	4501                	li	a0,0
    800055aa:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    800055ac:	6398                	ld	a4,0(a5)
    800055ae:	cb19                	beqz	a4,800055c4 <fdalloc+0x36>
  for(fd = 0; fd < NOFILE; fd++){
    800055b0:	2505                	addiw	a0,a0,1
    800055b2:	07a1                	addi	a5,a5,8
    800055b4:	fed51ce3          	bne	a0,a3,800055ac <fdalloc+0x1e>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    800055b8:	557d                	li	a0,-1
}
    800055ba:	60e2                	ld	ra,24(sp)
    800055bc:	6442                	ld	s0,16(sp)
    800055be:	64a2                	ld	s1,8(sp)
    800055c0:	6105                	addi	sp,sp,32
    800055c2:	8082                	ret
      p->ofile[fd] = f;
    800055c4:	01a50793          	addi	a5,a0,26
    800055c8:	078e                	slli	a5,a5,0x3
    800055ca:	963e                	add	a2,a2,a5
    800055cc:	e604                	sd	s1,8(a2)
      return fd;
    800055ce:	b7f5                	j	800055ba <fdalloc+0x2c>

00000000800055d0 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    800055d0:	715d                	addi	sp,sp,-80
    800055d2:	e486                	sd	ra,72(sp)
    800055d4:	e0a2                	sd	s0,64(sp)
    800055d6:	fc26                	sd	s1,56(sp)
    800055d8:	f84a                	sd	s2,48(sp)
    800055da:	f44e                	sd	s3,40(sp)
    800055dc:	f052                	sd	s4,32(sp)
    800055de:	ec56                	sd	s5,24(sp)
    800055e0:	0880                	addi	s0,sp,80
    800055e2:	89ae                	mv	s3,a1
    800055e4:	8ab2                	mv	s5,a2
    800055e6:	8a36                	mv	s4,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    800055e8:	fb040593          	addi	a1,s0,-80
    800055ec:	fffff097          	auipc	ra,0xfffff
    800055f0:	e24080e7          	jalr	-476(ra) # 80004410 <nameiparent>
    800055f4:	892a                	mv	s2,a0
    800055f6:	12050f63          	beqz	a0,80005734 <create+0x164>
    return 0;

  ilock(dp);
    800055fa:	ffffe097          	auipc	ra,0xffffe
    800055fe:	644080e7          	jalr	1604(ra) # 80003c3e <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80005602:	4601                	li	a2,0
    80005604:	fb040593          	addi	a1,s0,-80
    80005608:	854a                	mv	a0,s2
    8000560a:	fffff097          	auipc	ra,0xfffff
    8000560e:	b16080e7          	jalr	-1258(ra) # 80004120 <dirlookup>
    80005612:	84aa                	mv	s1,a0
    80005614:	c921                	beqz	a0,80005664 <create+0x94>
    iunlockput(dp);
    80005616:	854a                	mv	a0,s2
    80005618:	fffff097          	auipc	ra,0xfffff
    8000561c:	888080e7          	jalr	-1912(ra) # 80003ea0 <iunlockput>
    ilock(ip);
    80005620:	8526                	mv	a0,s1
    80005622:	ffffe097          	auipc	ra,0xffffe
    80005626:	61c080e7          	jalr	1564(ra) # 80003c3e <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    8000562a:	2981                	sext.w	s3,s3
    8000562c:	4789                	li	a5,2
    8000562e:	02f99463          	bne	s3,a5,80005656 <create+0x86>
    80005632:	04c4d783          	lhu	a5,76(s1)
    80005636:	37f9                	addiw	a5,a5,-2
    80005638:	17c2                	slli	a5,a5,0x30
    8000563a:	93c1                	srli	a5,a5,0x30
    8000563c:	4705                	li	a4,1
    8000563e:	00f76c63          	bltu	a4,a5,80005656 <create+0x86>
    panic("create: dirlink");

  iunlockput(dp);

  return ip;
}
    80005642:	8526                	mv	a0,s1
    80005644:	60a6                	ld	ra,72(sp)
    80005646:	6406                	ld	s0,64(sp)
    80005648:	74e2                	ld	s1,56(sp)
    8000564a:	7942                	ld	s2,48(sp)
    8000564c:	79a2                	ld	s3,40(sp)
    8000564e:	7a02                	ld	s4,32(sp)
    80005650:	6ae2                	ld	s5,24(sp)
    80005652:	6161                	addi	sp,sp,80
    80005654:	8082                	ret
    iunlockput(ip);
    80005656:	8526                	mv	a0,s1
    80005658:	fffff097          	auipc	ra,0xfffff
    8000565c:	848080e7          	jalr	-1976(ra) # 80003ea0 <iunlockput>
    return 0;
    80005660:	4481                	li	s1,0
    80005662:	b7c5                	j	80005642 <create+0x72>
  if((ip = ialloc(dp->dev, type)) == 0)
    80005664:	85ce                	mv	a1,s3
    80005666:	00092503          	lw	a0,0(s2)
    8000566a:	ffffe097          	auipc	ra,0xffffe
    8000566e:	43c080e7          	jalr	1084(ra) # 80003aa6 <ialloc>
    80005672:	84aa                	mv	s1,a0
    80005674:	c529                	beqz	a0,800056be <create+0xee>
  ilock(ip);
    80005676:	ffffe097          	auipc	ra,0xffffe
    8000567a:	5c8080e7          	jalr	1480(ra) # 80003c3e <ilock>
  ip->major = major;
    8000567e:	05549723          	sh	s5,78(s1)
  ip->minor = minor;
    80005682:	05449823          	sh	s4,80(s1)
  ip->nlink = 1;
    80005686:	4785                	li	a5,1
    80005688:	04f49923          	sh	a5,82(s1)
  iupdate(ip);
    8000568c:	8526                	mv	a0,s1
    8000568e:	ffffe097          	auipc	ra,0xffffe
    80005692:	4e6080e7          	jalr	1254(ra) # 80003b74 <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80005696:	2981                	sext.w	s3,s3
    80005698:	4785                	li	a5,1
    8000569a:	02f98a63          	beq	s3,a5,800056ce <create+0xfe>
  if(dirlink(dp, name, ip->inum) < 0)
    8000569e:	40d0                	lw	a2,4(s1)
    800056a0:	fb040593          	addi	a1,s0,-80
    800056a4:	854a                	mv	a0,s2
    800056a6:	fffff097          	auipc	ra,0xfffff
    800056aa:	c8a080e7          	jalr	-886(ra) # 80004330 <dirlink>
    800056ae:	06054b63          	bltz	a0,80005724 <create+0x154>
  iunlockput(dp);
    800056b2:	854a                	mv	a0,s2
    800056b4:	ffffe097          	auipc	ra,0xffffe
    800056b8:	7ec080e7          	jalr	2028(ra) # 80003ea0 <iunlockput>
  return ip;
    800056bc:	b759                	j	80005642 <create+0x72>
    panic("create: ialloc");
    800056be:	00003517          	auipc	a0,0x3
    800056c2:	0d250513          	addi	a0,a0,210 # 80008790 <syscalls+0x2c8>
    800056c6:	ffffb097          	auipc	ra,0xffffb
    800056ca:	e8a080e7          	jalr	-374(ra) # 80000550 <panic>
    dp->nlink++;  // for ".."
    800056ce:	05295783          	lhu	a5,82(s2)
    800056d2:	2785                	addiw	a5,a5,1
    800056d4:	04f91923          	sh	a5,82(s2)
    iupdate(dp);
    800056d8:	854a                	mv	a0,s2
    800056da:	ffffe097          	auipc	ra,0xffffe
    800056de:	49a080e7          	jalr	1178(ra) # 80003b74 <iupdate>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    800056e2:	40d0                	lw	a2,4(s1)
    800056e4:	00003597          	auipc	a1,0x3
    800056e8:	0bc58593          	addi	a1,a1,188 # 800087a0 <syscalls+0x2d8>
    800056ec:	8526                	mv	a0,s1
    800056ee:	fffff097          	auipc	ra,0xfffff
    800056f2:	c42080e7          	jalr	-958(ra) # 80004330 <dirlink>
    800056f6:	00054f63          	bltz	a0,80005714 <create+0x144>
    800056fa:	00492603          	lw	a2,4(s2)
    800056fe:	00003597          	auipc	a1,0x3
    80005702:	0aa58593          	addi	a1,a1,170 # 800087a8 <syscalls+0x2e0>
    80005706:	8526                	mv	a0,s1
    80005708:	fffff097          	auipc	ra,0xfffff
    8000570c:	c28080e7          	jalr	-984(ra) # 80004330 <dirlink>
    80005710:	f80557e3          	bgez	a0,8000569e <create+0xce>
      panic("create dots");
    80005714:	00003517          	auipc	a0,0x3
    80005718:	09c50513          	addi	a0,a0,156 # 800087b0 <syscalls+0x2e8>
    8000571c:	ffffb097          	auipc	ra,0xffffb
    80005720:	e34080e7          	jalr	-460(ra) # 80000550 <panic>
    panic("create: dirlink");
    80005724:	00003517          	auipc	a0,0x3
    80005728:	09c50513          	addi	a0,a0,156 # 800087c0 <syscalls+0x2f8>
    8000572c:	ffffb097          	auipc	ra,0xffffb
    80005730:	e24080e7          	jalr	-476(ra) # 80000550 <panic>
    return 0;
    80005734:	84aa                	mv	s1,a0
    80005736:	b731                	j	80005642 <create+0x72>

0000000080005738 <sys_dup>:
{
    80005738:	7179                	addi	sp,sp,-48
    8000573a:	f406                	sd	ra,40(sp)
    8000573c:	f022                	sd	s0,32(sp)
    8000573e:	ec26                	sd	s1,24(sp)
    80005740:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80005742:	fd840613          	addi	a2,s0,-40
    80005746:	4581                	li	a1,0
    80005748:	4501                	li	a0,0
    8000574a:	00000097          	auipc	ra,0x0
    8000574e:	ddc080e7          	jalr	-548(ra) # 80005526 <argfd>
    return -1;
    80005752:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80005754:	02054363          	bltz	a0,8000577a <sys_dup+0x42>
  if((fd=fdalloc(f)) < 0)
    80005758:	fd843503          	ld	a0,-40(s0)
    8000575c:	00000097          	auipc	ra,0x0
    80005760:	e32080e7          	jalr	-462(ra) # 8000558e <fdalloc>
    80005764:	84aa                	mv	s1,a0
    return -1;
    80005766:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80005768:	00054963          	bltz	a0,8000577a <sys_dup+0x42>
  filedup(f);
    8000576c:	fd843503          	ld	a0,-40(s0)
    80005770:	fffff097          	auipc	ra,0xfffff
    80005774:	320080e7          	jalr	800(ra) # 80004a90 <filedup>
  return fd;
    80005778:	87a6                	mv	a5,s1
}
    8000577a:	853e                	mv	a0,a5
    8000577c:	70a2                	ld	ra,40(sp)
    8000577e:	7402                	ld	s0,32(sp)
    80005780:	64e2                	ld	s1,24(sp)
    80005782:	6145                	addi	sp,sp,48
    80005784:	8082                	ret

0000000080005786 <sys_read>:
{
    80005786:	7179                	addi	sp,sp,-48
    80005788:	f406                	sd	ra,40(sp)
    8000578a:	f022                	sd	s0,32(sp)
    8000578c:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    8000578e:	fe840613          	addi	a2,s0,-24
    80005792:	4581                	li	a1,0
    80005794:	4501                	li	a0,0
    80005796:	00000097          	auipc	ra,0x0
    8000579a:	d90080e7          	jalr	-624(ra) # 80005526 <argfd>
    return -1;
    8000579e:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800057a0:	04054163          	bltz	a0,800057e2 <sys_read+0x5c>
    800057a4:	fe440593          	addi	a1,s0,-28
    800057a8:	4509                	li	a0,2
    800057aa:	ffffd097          	auipc	ra,0xffffd
    800057ae:	6f8080e7          	jalr	1784(ra) # 80002ea2 <argint>
    return -1;
    800057b2:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800057b4:	02054763          	bltz	a0,800057e2 <sys_read+0x5c>
    800057b8:	fd840593          	addi	a1,s0,-40
    800057bc:	4505                	li	a0,1
    800057be:	ffffd097          	auipc	ra,0xffffd
    800057c2:	706080e7          	jalr	1798(ra) # 80002ec4 <argaddr>
    return -1;
    800057c6:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800057c8:	00054d63          	bltz	a0,800057e2 <sys_read+0x5c>
  return fileread(f, p, n);
    800057cc:	fe442603          	lw	a2,-28(s0)
    800057d0:	fd843583          	ld	a1,-40(s0)
    800057d4:	fe843503          	ld	a0,-24(s0)
    800057d8:	fffff097          	auipc	ra,0xfffff
    800057dc:	444080e7          	jalr	1092(ra) # 80004c1c <fileread>
    800057e0:	87aa                	mv	a5,a0
}
    800057e2:	853e                	mv	a0,a5
    800057e4:	70a2                	ld	ra,40(sp)
    800057e6:	7402                	ld	s0,32(sp)
    800057e8:	6145                	addi	sp,sp,48
    800057ea:	8082                	ret

00000000800057ec <sys_write>:
{
    800057ec:	7179                	addi	sp,sp,-48
    800057ee:	f406                	sd	ra,40(sp)
    800057f0:	f022                	sd	s0,32(sp)
    800057f2:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    800057f4:	fe840613          	addi	a2,s0,-24
    800057f8:	4581                	li	a1,0
    800057fa:	4501                	li	a0,0
    800057fc:	00000097          	auipc	ra,0x0
    80005800:	d2a080e7          	jalr	-726(ra) # 80005526 <argfd>
    return -1;
    80005804:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    80005806:	04054163          	bltz	a0,80005848 <sys_write+0x5c>
    8000580a:	fe440593          	addi	a1,s0,-28
    8000580e:	4509                	li	a0,2
    80005810:	ffffd097          	auipc	ra,0xffffd
    80005814:	692080e7          	jalr	1682(ra) # 80002ea2 <argint>
    return -1;
    80005818:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    8000581a:	02054763          	bltz	a0,80005848 <sys_write+0x5c>
    8000581e:	fd840593          	addi	a1,s0,-40
    80005822:	4505                	li	a0,1
    80005824:	ffffd097          	auipc	ra,0xffffd
    80005828:	6a0080e7          	jalr	1696(ra) # 80002ec4 <argaddr>
    return -1;
    8000582c:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argaddr(1, &p) < 0)
    8000582e:	00054d63          	bltz	a0,80005848 <sys_write+0x5c>
  return filewrite(f, p, n);
    80005832:	fe442603          	lw	a2,-28(s0)
    80005836:	fd843583          	ld	a1,-40(s0)
    8000583a:	fe843503          	ld	a0,-24(s0)
    8000583e:	fffff097          	auipc	ra,0xfffff
    80005842:	4a0080e7          	jalr	1184(ra) # 80004cde <filewrite>
    80005846:	87aa                	mv	a5,a0
}
    80005848:	853e                	mv	a0,a5
    8000584a:	70a2                	ld	ra,40(sp)
    8000584c:	7402                	ld	s0,32(sp)
    8000584e:	6145                	addi	sp,sp,48
    80005850:	8082                	ret

0000000080005852 <sys_close>:
{
    80005852:	1101                	addi	sp,sp,-32
    80005854:	ec06                	sd	ra,24(sp)
    80005856:	e822                	sd	s0,16(sp)
    80005858:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    8000585a:	fe040613          	addi	a2,s0,-32
    8000585e:	fec40593          	addi	a1,s0,-20
    80005862:	4501                	li	a0,0
    80005864:	00000097          	auipc	ra,0x0
    80005868:	cc2080e7          	jalr	-830(ra) # 80005526 <argfd>
    return -1;
    8000586c:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    8000586e:	02054463          	bltz	a0,80005896 <sys_close+0x44>
  myproc()->ofile[fd] = 0;
    80005872:	ffffc097          	auipc	ra,0xffffc
    80005876:	572080e7          	jalr	1394(ra) # 80001de4 <myproc>
    8000587a:	fec42783          	lw	a5,-20(s0)
    8000587e:	07e9                	addi	a5,a5,26
    80005880:	078e                	slli	a5,a5,0x3
    80005882:	97aa                	add	a5,a5,a0
    80005884:	0007b423          	sd	zero,8(a5)
  fileclose(f);
    80005888:	fe043503          	ld	a0,-32(s0)
    8000588c:	fffff097          	auipc	ra,0xfffff
    80005890:	256080e7          	jalr	598(ra) # 80004ae2 <fileclose>
  return 0;
    80005894:	4781                	li	a5,0
}
    80005896:	853e                	mv	a0,a5
    80005898:	60e2                	ld	ra,24(sp)
    8000589a:	6442                	ld	s0,16(sp)
    8000589c:	6105                	addi	sp,sp,32
    8000589e:	8082                	ret

00000000800058a0 <sys_fstat>:
{
    800058a0:	1101                	addi	sp,sp,-32
    800058a2:	ec06                	sd	ra,24(sp)
    800058a4:	e822                	sd	s0,16(sp)
    800058a6:	1000                	addi	s0,sp,32
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    800058a8:	fe840613          	addi	a2,s0,-24
    800058ac:	4581                	li	a1,0
    800058ae:	4501                	li	a0,0
    800058b0:	00000097          	auipc	ra,0x0
    800058b4:	c76080e7          	jalr	-906(ra) # 80005526 <argfd>
    return -1;
    800058b8:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    800058ba:	02054563          	bltz	a0,800058e4 <sys_fstat+0x44>
    800058be:	fe040593          	addi	a1,s0,-32
    800058c2:	4505                	li	a0,1
    800058c4:	ffffd097          	auipc	ra,0xffffd
    800058c8:	600080e7          	jalr	1536(ra) # 80002ec4 <argaddr>
    return -1;
    800058cc:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0 || argaddr(1, &st) < 0)
    800058ce:	00054b63          	bltz	a0,800058e4 <sys_fstat+0x44>
  return filestat(f, st);
    800058d2:	fe043583          	ld	a1,-32(s0)
    800058d6:	fe843503          	ld	a0,-24(s0)
    800058da:	fffff097          	auipc	ra,0xfffff
    800058de:	2d0080e7          	jalr	720(ra) # 80004baa <filestat>
    800058e2:	87aa                	mv	a5,a0
}
    800058e4:	853e                	mv	a0,a5
    800058e6:	60e2                	ld	ra,24(sp)
    800058e8:	6442                	ld	s0,16(sp)
    800058ea:	6105                	addi	sp,sp,32
    800058ec:	8082                	ret

00000000800058ee <sys_link>:
{
    800058ee:	7169                	addi	sp,sp,-304
    800058f0:	f606                	sd	ra,296(sp)
    800058f2:	f222                	sd	s0,288(sp)
    800058f4:	ee26                	sd	s1,280(sp)
    800058f6:	ea4a                	sd	s2,272(sp)
    800058f8:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800058fa:	08000613          	li	a2,128
    800058fe:	ed040593          	addi	a1,s0,-304
    80005902:	4501                	li	a0,0
    80005904:	ffffd097          	auipc	ra,0xffffd
    80005908:	5e2080e7          	jalr	1506(ra) # 80002ee6 <argstr>
    return -1;
    8000590c:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000590e:	10054e63          	bltz	a0,80005a2a <sys_link+0x13c>
    80005912:	08000613          	li	a2,128
    80005916:	f5040593          	addi	a1,s0,-176
    8000591a:	4505                	li	a0,1
    8000591c:	ffffd097          	auipc	ra,0xffffd
    80005920:	5ca080e7          	jalr	1482(ra) # 80002ee6 <argstr>
    return -1;
    80005924:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005926:	10054263          	bltz	a0,80005a2a <sys_link+0x13c>
  begin_op();
    8000592a:	fffff097          	auipc	ra,0xfffff
    8000592e:	ce4080e7          	jalr	-796(ra) # 8000460e <begin_op>
  if((ip = namei(old)) == 0){
    80005932:	ed040513          	addi	a0,s0,-304
    80005936:	fffff097          	auipc	ra,0xfffff
    8000593a:	abc080e7          	jalr	-1348(ra) # 800043f2 <namei>
    8000593e:	84aa                	mv	s1,a0
    80005940:	c551                	beqz	a0,800059cc <sys_link+0xde>
  ilock(ip);
    80005942:	ffffe097          	auipc	ra,0xffffe
    80005946:	2fc080e7          	jalr	764(ra) # 80003c3e <ilock>
  if(ip->type == T_DIR){
    8000594a:	04c49703          	lh	a4,76(s1)
    8000594e:	4785                	li	a5,1
    80005950:	08f70463          	beq	a4,a5,800059d8 <sys_link+0xea>
  ip->nlink++;
    80005954:	0524d783          	lhu	a5,82(s1)
    80005958:	2785                	addiw	a5,a5,1
    8000595a:	04f49923          	sh	a5,82(s1)
  iupdate(ip);
    8000595e:	8526                	mv	a0,s1
    80005960:	ffffe097          	auipc	ra,0xffffe
    80005964:	214080e7          	jalr	532(ra) # 80003b74 <iupdate>
  iunlock(ip);
    80005968:	8526                	mv	a0,s1
    8000596a:	ffffe097          	auipc	ra,0xffffe
    8000596e:	396080e7          	jalr	918(ra) # 80003d00 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80005972:	fd040593          	addi	a1,s0,-48
    80005976:	f5040513          	addi	a0,s0,-176
    8000597a:	fffff097          	auipc	ra,0xfffff
    8000597e:	a96080e7          	jalr	-1386(ra) # 80004410 <nameiparent>
    80005982:	892a                	mv	s2,a0
    80005984:	c935                	beqz	a0,800059f8 <sys_link+0x10a>
  ilock(dp);
    80005986:	ffffe097          	auipc	ra,0xffffe
    8000598a:	2b8080e7          	jalr	696(ra) # 80003c3e <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    8000598e:	00092703          	lw	a4,0(s2)
    80005992:	409c                	lw	a5,0(s1)
    80005994:	04f71d63          	bne	a4,a5,800059ee <sys_link+0x100>
    80005998:	40d0                	lw	a2,4(s1)
    8000599a:	fd040593          	addi	a1,s0,-48
    8000599e:	854a                	mv	a0,s2
    800059a0:	fffff097          	auipc	ra,0xfffff
    800059a4:	990080e7          	jalr	-1648(ra) # 80004330 <dirlink>
    800059a8:	04054363          	bltz	a0,800059ee <sys_link+0x100>
  iunlockput(dp);
    800059ac:	854a                	mv	a0,s2
    800059ae:	ffffe097          	auipc	ra,0xffffe
    800059b2:	4f2080e7          	jalr	1266(ra) # 80003ea0 <iunlockput>
  iput(ip);
    800059b6:	8526                	mv	a0,s1
    800059b8:	ffffe097          	auipc	ra,0xffffe
    800059bc:	440080e7          	jalr	1088(ra) # 80003df8 <iput>
  end_op();
    800059c0:	fffff097          	auipc	ra,0xfffff
    800059c4:	cce080e7          	jalr	-818(ra) # 8000468e <end_op>
  return 0;
    800059c8:	4781                	li	a5,0
    800059ca:	a085                	j	80005a2a <sys_link+0x13c>
    end_op();
    800059cc:	fffff097          	auipc	ra,0xfffff
    800059d0:	cc2080e7          	jalr	-830(ra) # 8000468e <end_op>
    return -1;
    800059d4:	57fd                	li	a5,-1
    800059d6:	a891                	j	80005a2a <sys_link+0x13c>
    iunlockput(ip);
    800059d8:	8526                	mv	a0,s1
    800059da:	ffffe097          	auipc	ra,0xffffe
    800059de:	4c6080e7          	jalr	1222(ra) # 80003ea0 <iunlockput>
    end_op();
    800059e2:	fffff097          	auipc	ra,0xfffff
    800059e6:	cac080e7          	jalr	-852(ra) # 8000468e <end_op>
    return -1;
    800059ea:	57fd                	li	a5,-1
    800059ec:	a83d                	j	80005a2a <sys_link+0x13c>
    iunlockput(dp);
    800059ee:	854a                	mv	a0,s2
    800059f0:	ffffe097          	auipc	ra,0xffffe
    800059f4:	4b0080e7          	jalr	1200(ra) # 80003ea0 <iunlockput>
  ilock(ip);
    800059f8:	8526                	mv	a0,s1
    800059fa:	ffffe097          	auipc	ra,0xffffe
    800059fe:	244080e7          	jalr	580(ra) # 80003c3e <ilock>
  ip->nlink--;
    80005a02:	0524d783          	lhu	a5,82(s1)
    80005a06:	37fd                	addiw	a5,a5,-1
    80005a08:	04f49923          	sh	a5,82(s1)
  iupdate(ip);
    80005a0c:	8526                	mv	a0,s1
    80005a0e:	ffffe097          	auipc	ra,0xffffe
    80005a12:	166080e7          	jalr	358(ra) # 80003b74 <iupdate>
  iunlockput(ip);
    80005a16:	8526                	mv	a0,s1
    80005a18:	ffffe097          	auipc	ra,0xffffe
    80005a1c:	488080e7          	jalr	1160(ra) # 80003ea0 <iunlockput>
  end_op();
    80005a20:	fffff097          	auipc	ra,0xfffff
    80005a24:	c6e080e7          	jalr	-914(ra) # 8000468e <end_op>
  return -1;
    80005a28:	57fd                	li	a5,-1
}
    80005a2a:	853e                	mv	a0,a5
    80005a2c:	70b2                	ld	ra,296(sp)
    80005a2e:	7412                	ld	s0,288(sp)
    80005a30:	64f2                	ld	s1,280(sp)
    80005a32:	6952                	ld	s2,272(sp)
    80005a34:	6155                	addi	sp,sp,304
    80005a36:	8082                	ret

0000000080005a38 <sys_unlink>:
{
    80005a38:	7151                	addi	sp,sp,-240
    80005a3a:	f586                	sd	ra,232(sp)
    80005a3c:	f1a2                	sd	s0,224(sp)
    80005a3e:	eda6                	sd	s1,216(sp)
    80005a40:	e9ca                	sd	s2,208(sp)
    80005a42:	e5ce                	sd	s3,200(sp)
    80005a44:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80005a46:	08000613          	li	a2,128
    80005a4a:	f3040593          	addi	a1,s0,-208
    80005a4e:	4501                	li	a0,0
    80005a50:	ffffd097          	auipc	ra,0xffffd
    80005a54:	496080e7          	jalr	1174(ra) # 80002ee6 <argstr>
    80005a58:	18054163          	bltz	a0,80005bda <sys_unlink+0x1a2>
  begin_op();
    80005a5c:	fffff097          	auipc	ra,0xfffff
    80005a60:	bb2080e7          	jalr	-1102(ra) # 8000460e <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80005a64:	fb040593          	addi	a1,s0,-80
    80005a68:	f3040513          	addi	a0,s0,-208
    80005a6c:	fffff097          	auipc	ra,0xfffff
    80005a70:	9a4080e7          	jalr	-1628(ra) # 80004410 <nameiparent>
    80005a74:	84aa                	mv	s1,a0
    80005a76:	c979                	beqz	a0,80005b4c <sys_unlink+0x114>
  ilock(dp);
    80005a78:	ffffe097          	auipc	ra,0xffffe
    80005a7c:	1c6080e7          	jalr	454(ra) # 80003c3e <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005a80:	00003597          	auipc	a1,0x3
    80005a84:	d2058593          	addi	a1,a1,-736 # 800087a0 <syscalls+0x2d8>
    80005a88:	fb040513          	addi	a0,s0,-80
    80005a8c:	ffffe097          	auipc	ra,0xffffe
    80005a90:	67a080e7          	jalr	1658(ra) # 80004106 <namecmp>
    80005a94:	14050a63          	beqz	a0,80005be8 <sys_unlink+0x1b0>
    80005a98:	00003597          	auipc	a1,0x3
    80005a9c:	d1058593          	addi	a1,a1,-752 # 800087a8 <syscalls+0x2e0>
    80005aa0:	fb040513          	addi	a0,s0,-80
    80005aa4:	ffffe097          	auipc	ra,0xffffe
    80005aa8:	662080e7          	jalr	1634(ra) # 80004106 <namecmp>
    80005aac:	12050e63          	beqz	a0,80005be8 <sys_unlink+0x1b0>
  if((ip = dirlookup(dp, name, &off)) == 0)
    80005ab0:	f2c40613          	addi	a2,s0,-212
    80005ab4:	fb040593          	addi	a1,s0,-80
    80005ab8:	8526                	mv	a0,s1
    80005aba:	ffffe097          	auipc	ra,0xffffe
    80005abe:	666080e7          	jalr	1638(ra) # 80004120 <dirlookup>
    80005ac2:	892a                	mv	s2,a0
    80005ac4:	12050263          	beqz	a0,80005be8 <sys_unlink+0x1b0>
  ilock(ip);
    80005ac8:	ffffe097          	auipc	ra,0xffffe
    80005acc:	176080e7          	jalr	374(ra) # 80003c3e <ilock>
  if(ip->nlink < 1)
    80005ad0:	05291783          	lh	a5,82(s2)
    80005ad4:	08f05263          	blez	a5,80005b58 <sys_unlink+0x120>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80005ad8:	04c91703          	lh	a4,76(s2)
    80005adc:	4785                	li	a5,1
    80005ade:	08f70563          	beq	a4,a5,80005b68 <sys_unlink+0x130>
  memset(&de, 0, sizeof(de));
    80005ae2:	4641                	li	a2,16
    80005ae4:	4581                	li	a1,0
    80005ae6:	fc040513          	addi	a0,s0,-64
    80005aea:	ffffb097          	auipc	ra,0xffffb
    80005aee:	692080e7          	jalr	1682(ra) # 8000117c <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005af2:	4741                	li	a4,16
    80005af4:	f2c42683          	lw	a3,-212(s0)
    80005af8:	fc040613          	addi	a2,s0,-64
    80005afc:	4581                	li	a1,0
    80005afe:	8526                	mv	a0,s1
    80005b00:	ffffe097          	auipc	ra,0xffffe
    80005b04:	4ea080e7          	jalr	1258(ra) # 80003fea <writei>
    80005b08:	47c1                	li	a5,16
    80005b0a:	0af51563          	bne	a0,a5,80005bb4 <sys_unlink+0x17c>
  if(ip->type == T_DIR){
    80005b0e:	04c91703          	lh	a4,76(s2)
    80005b12:	4785                	li	a5,1
    80005b14:	0af70863          	beq	a4,a5,80005bc4 <sys_unlink+0x18c>
  iunlockput(dp);
    80005b18:	8526                	mv	a0,s1
    80005b1a:	ffffe097          	auipc	ra,0xffffe
    80005b1e:	386080e7          	jalr	902(ra) # 80003ea0 <iunlockput>
  ip->nlink--;
    80005b22:	05295783          	lhu	a5,82(s2)
    80005b26:	37fd                	addiw	a5,a5,-1
    80005b28:	04f91923          	sh	a5,82(s2)
  iupdate(ip);
    80005b2c:	854a                	mv	a0,s2
    80005b2e:	ffffe097          	auipc	ra,0xffffe
    80005b32:	046080e7          	jalr	70(ra) # 80003b74 <iupdate>
  iunlockput(ip);
    80005b36:	854a                	mv	a0,s2
    80005b38:	ffffe097          	auipc	ra,0xffffe
    80005b3c:	368080e7          	jalr	872(ra) # 80003ea0 <iunlockput>
  end_op();
    80005b40:	fffff097          	auipc	ra,0xfffff
    80005b44:	b4e080e7          	jalr	-1202(ra) # 8000468e <end_op>
  return 0;
    80005b48:	4501                	li	a0,0
    80005b4a:	a84d                	j	80005bfc <sys_unlink+0x1c4>
    end_op();
    80005b4c:	fffff097          	auipc	ra,0xfffff
    80005b50:	b42080e7          	jalr	-1214(ra) # 8000468e <end_op>
    return -1;
    80005b54:	557d                	li	a0,-1
    80005b56:	a05d                	j	80005bfc <sys_unlink+0x1c4>
    panic("unlink: nlink < 1");
    80005b58:	00003517          	auipc	a0,0x3
    80005b5c:	c7850513          	addi	a0,a0,-904 # 800087d0 <syscalls+0x308>
    80005b60:	ffffb097          	auipc	ra,0xffffb
    80005b64:	9f0080e7          	jalr	-1552(ra) # 80000550 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005b68:	05492703          	lw	a4,84(s2)
    80005b6c:	02000793          	li	a5,32
    80005b70:	f6e7f9e3          	bgeu	a5,a4,80005ae2 <sys_unlink+0xaa>
    80005b74:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005b78:	4741                	li	a4,16
    80005b7a:	86ce                	mv	a3,s3
    80005b7c:	f1840613          	addi	a2,s0,-232
    80005b80:	4581                	li	a1,0
    80005b82:	854a                	mv	a0,s2
    80005b84:	ffffe097          	auipc	ra,0xffffe
    80005b88:	36e080e7          	jalr	878(ra) # 80003ef2 <readi>
    80005b8c:	47c1                	li	a5,16
    80005b8e:	00f51b63          	bne	a0,a5,80005ba4 <sys_unlink+0x16c>
    if(de.inum != 0)
    80005b92:	f1845783          	lhu	a5,-232(s0)
    80005b96:	e7a1                	bnez	a5,80005bde <sys_unlink+0x1a6>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005b98:	29c1                	addiw	s3,s3,16
    80005b9a:	05492783          	lw	a5,84(s2)
    80005b9e:	fcf9ede3          	bltu	s3,a5,80005b78 <sys_unlink+0x140>
    80005ba2:	b781                	j	80005ae2 <sys_unlink+0xaa>
      panic("isdirempty: readi");
    80005ba4:	00003517          	auipc	a0,0x3
    80005ba8:	c4450513          	addi	a0,a0,-956 # 800087e8 <syscalls+0x320>
    80005bac:	ffffb097          	auipc	ra,0xffffb
    80005bb0:	9a4080e7          	jalr	-1628(ra) # 80000550 <panic>
    panic("unlink: writei");
    80005bb4:	00003517          	auipc	a0,0x3
    80005bb8:	c4c50513          	addi	a0,a0,-948 # 80008800 <syscalls+0x338>
    80005bbc:	ffffb097          	auipc	ra,0xffffb
    80005bc0:	994080e7          	jalr	-1644(ra) # 80000550 <panic>
    dp->nlink--;
    80005bc4:	0524d783          	lhu	a5,82(s1)
    80005bc8:	37fd                	addiw	a5,a5,-1
    80005bca:	04f49923          	sh	a5,82(s1)
    iupdate(dp);
    80005bce:	8526                	mv	a0,s1
    80005bd0:	ffffe097          	auipc	ra,0xffffe
    80005bd4:	fa4080e7          	jalr	-92(ra) # 80003b74 <iupdate>
    80005bd8:	b781                	j	80005b18 <sys_unlink+0xe0>
    return -1;
    80005bda:	557d                	li	a0,-1
    80005bdc:	a005                	j	80005bfc <sys_unlink+0x1c4>
    iunlockput(ip);
    80005bde:	854a                	mv	a0,s2
    80005be0:	ffffe097          	auipc	ra,0xffffe
    80005be4:	2c0080e7          	jalr	704(ra) # 80003ea0 <iunlockput>
  iunlockput(dp);
    80005be8:	8526                	mv	a0,s1
    80005bea:	ffffe097          	auipc	ra,0xffffe
    80005bee:	2b6080e7          	jalr	694(ra) # 80003ea0 <iunlockput>
  end_op();
    80005bf2:	fffff097          	auipc	ra,0xfffff
    80005bf6:	a9c080e7          	jalr	-1380(ra) # 8000468e <end_op>
  return -1;
    80005bfa:	557d                	li	a0,-1
}
    80005bfc:	70ae                	ld	ra,232(sp)
    80005bfe:	740e                	ld	s0,224(sp)
    80005c00:	64ee                	ld	s1,216(sp)
    80005c02:	694e                	ld	s2,208(sp)
    80005c04:	69ae                	ld	s3,200(sp)
    80005c06:	616d                	addi	sp,sp,240
    80005c08:	8082                	ret

0000000080005c0a <sys_open>:

uint64
sys_open(void)
{
    80005c0a:	7131                	addi	sp,sp,-192
    80005c0c:	fd06                	sd	ra,184(sp)
    80005c0e:	f922                	sd	s0,176(sp)
    80005c10:	f526                	sd	s1,168(sp)
    80005c12:	f14a                	sd	s2,160(sp)
    80005c14:	ed4e                	sd	s3,152(sp)
    80005c16:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  if((n = argstr(0, path, MAXPATH)) < 0 || argint(1, &omode) < 0)
    80005c18:	08000613          	li	a2,128
    80005c1c:	f5040593          	addi	a1,s0,-176
    80005c20:	4501                	li	a0,0
    80005c22:	ffffd097          	auipc	ra,0xffffd
    80005c26:	2c4080e7          	jalr	708(ra) # 80002ee6 <argstr>
    return -1;
    80005c2a:	54fd                	li	s1,-1
  if((n = argstr(0, path, MAXPATH)) < 0 || argint(1, &omode) < 0)
    80005c2c:	0c054163          	bltz	a0,80005cee <sys_open+0xe4>
    80005c30:	f4c40593          	addi	a1,s0,-180
    80005c34:	4505                	li	a0,1
    80005c36:	ffffd097          	auipc	ra,0xffffd
    80005c3a:	26c080e7          	jalr	620(ra) # 80002ea2 <argint>
    80005c3e:	0a054863          	bltz	a0,80005cee <sys_open+0xe4>

  begin_op();
    80005c42:	fffff097          	auipc	ra,0xfffff
    80005c46:	9cc080e7          	jalr	-1588(ra) # 8000460e <begin_op>

  if(omode & O_CREATE){
    80005c4a:	f4c42783          	lw	a5,-180(s0)
    80005c4e:	2007f793          	andi	a5,a5,512
    80005c52:	cbdd                	beqz	a5,80005d08 <sys_open+0xfe>
    ip = create(path, T_FILE, 0, 0);
    80005c54:	4681                	li	a3,0
    80005c56:	4601                	li	a2,0
    80005c58:	4589                	li	a1,2
    80005c5a:	f5040513          	addi	a0,s0,-176
    80005c5e:	00000097          	auipc	ra,0x0
    80005c62:	972080e7          	jalr	-1678(ra) # 800055d0 <create>
    80005c66:	892a                	mv	s2,a0
    if(ip == 0){
    80005c68:	c959                	beqz	a0,80005cfe <sys_open+0xf4>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80005c6a:	04c91703          	lh	a4,76(s2)
    80005c6e:	478d                	li	a5,3
    80005c70:	00f71763          	bne	a4,a5,80005c7e <sys_open+0x74>
    80005c74:	04e95703          	lhu	a4,78(s2)
    80005c78:	47a5                	li	a5,9
    80005c7a:	0ce7ec63          	bltu	a5,a4,80005d52 <sys_open+0x148>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80005c7e:	fffff097          	auipc	ra,0xfffff
    80005c82:	da8080e7          	jalr	-600(ra) # 80004a26 <filealloc>
    80005c86:	89aa                	mv	s3,a0
    80005c88:	10050263          	beqz	a0,80005d8c <sys_open+0x182>
    80005c8c:	00000097          	auipc	ra,0x0
    80005c90:	902080e7          	jalr	-1790(ra) # 8000558e <fdalloc>
    80005c94:	84aa                	mv	s1,a0
    80005c96:	0e054663          	bltz	a0,80005d82 <sys_open+0x178>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80005c9a:	04c91703          	lh	a4,76(s2)
    80005c9e:	478d                	li	a5,3
    80005ca0:	0cf70463          	beq	a4,a5,80005d68 <sys_open+0x15e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80005ca4:	4789                	li	a5,2
    80005ca6:	00f9a023          	sw	a5,0(s3)
    f->off = 0;
    80005caa:	0209a023          	sw	zero,32(s3)
  }
  f->ip = ip;
    80005cae:	0129bc23          	sd	s2,24(s3)
  f->readable = !(omode & O_WRONLY);
    80005cb2:	f4c42783          	lw	a5,-180(s0)
    80005cb6:	0017c713          	xori	a4,a5,1
    80005cba:	8b05                	andi	a4,a4,1
    80005cbc:	00e98423          	sb	a4,8(s3)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005cc0:	0037f713          	andi	a4,a5,3
    80005cc4:	00e03733          	snez	a4,a4
    80005cc8:	00e984a3          	sb	a4,9(s3)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80005ccc:	4007f793          	andi	a5,a5,1024
    80005cd0:	c791                	beqz	a5,80005cdc <sys_open+0xd2>
    80005cd2:	04c91703          	lh	a4,76(s2)
    80005cd6:	4789                	li	a5,2
    80005cd8:	08f70f63          	beq	a4,a5,80005d76 <sys_open+0x16c>
    itrunc(ip);
  }

  iunlock(ip);
    80005cdc:	854a                	mv	a0,s2
    80005cde:	ffffe097          	auipc	ra,0xffffe
    80005ce2:	022080e7          	jalr	34(ra) # 80003d00 <iunlock>
  end_op();
    80005ce6:	fffff097          	auipc	ra,0xfffff
    80005cea:	9a8080e7          	jalr	-1624(ra) # 8000468e <end_op>

  return fd;
}
    80005cee:	8526                	mv	a0,s1
    80005cf0:	70ea                	ld	ra,184(sp)
    80005cf2:	744a                	ld	s0,176(sp)
    80005cf4:	74aa                	ld	s1,168(sp)
    80005cf6:	790a                	ld	s2,160(sp)
    80005cf8:	69ea                	ld	s3,152(sp)
    80005cfa:	6129                	addi	sp,sp,192
    80005cfc:	8082                	ret
      end_op();
    80005cfe:	fffff097          	auipc	ra,0xfffff
    80005d02:	990080e7          	jalr	-1648(ra) # 8000468e <end_op>
      return -1;
    80005d06:	b7e5                	j	80005cee <sys_open+0xe4>
    if((ip = namei(path)) == 0){
    80005d08:	f5040513          	addi	a0,s0,-176
    80005d0c:	ffffe097          	auipc	ra,0xffffe
    80005d10:	6e6080e7          	jalr	1766(ra) # 800043f2 <namei>
    80005d14:	892a                	mv	s2,a0
    80005d16:	c905                	beqz	a0,80005d46 <sys_open+0x13c>
    ilock(ip);
    80005d18:	ffffe097          	auipc	ra,0xffffe
    80005d1c:	f26080e7          	jalr	-218(ra) # 80003c3e <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80005d20:	04c91703          	lh	a4,76(s2)
    80005d24:	4785                	li	a5,1
    80005d26:	f4f712e3          	bne	a4,a5,80005c6a <sys_open+0x60>
    80005d2a:	f4c42783          	lw	a5,-180(s0)
    80005d2e:	dba1                	beqz	a5,80005c7e <sys_open+0x74>
      iunlockput(ip);
    80005d30:	854a                	mv	a0,s2
    80005d32:	ffffe097          	auipc	ra,0xffffe
    80005d36:	16e080e7          	jalr	366(ra) # 80003ea0 <iunlockput>
      end_op();
    80005d3a:	fffff097          	auipc	ra,0xfffff
    80005d3e:	954080e7          	jalr	-1708(ra) # 8000468e <end_op>
      return -1;
    80005d42:	54fd                	li	s1,-1
    80005d44:	b76d                	j	80005cee <sys_open+0xe4>
      end_op();
    80005d46:	fffff097          	auipc	ra,0xfffff
    80005d4a:	948080e7          	jalr	-1720(ra) # 8000468e <end_op>
      return -1;
    80005d4e:	54fd                	li	s1,-1
    80005d50:	bf79                	j	80005cee <sys_open+0xe4>
    iunlockput(ip);
    80005d52:	854a                	mv	a0,s2
    80005d54:	ffffe097          	auipc	ra,0xffffe
    80005d58:	14c080e7          	jalr	332(ra) # 80003ea0 <iunlockput>
    end_op();
    80005d5c:	fffff097          	auipc	ra,0xfffff
    80005d60:	932080e7          	jalr	-1742(ra) # 8000468e <end_op>
    return -1;
    80005d64:	54fd                	li	s1,-1
    80005d66:	b761                	j	80005cee <sys_open+0xe4>
    f->type = FD_DEVICE;
    80005d68:	00f9a023          	sw	a5,0(s3)
    f->major = ip->major;
    80005d6c:	04e91783          	lh	a5,78(s2)
    80005d70:	02f99223          	sh	a5,36(s3)
    80005d74:	bf2d                	j	80005cae <sys_open+0xa4>
    itrunc(ip);
    80005d76:	854a                	mv	a0,s2
    80005d78:	ffffe097          	auipc	ra,0xffffe
    80005d7c:	fd4080e7          	jalr	-44(ra) # 80003d4c <itrunc>
    80005d80:	bfb1                	j	80005cdc <sys_open+0xd2>
      fileclose(f);
    80005d82:	854e                	mv	a0,s3
    80005d84:	fffff097          	auipc	ra,0xfffff
    80005d88:	d5e080e7          	jalr	-674(ra) # 80004ae2 <fileclose>
    iunlockput(ip);
    80005d8c:	854a                	mv	a0,s2
    80005d8e:	ffffe097          	auipc	ra,0xffffe
    80005d92:	112080e7          	jalr	274(ra) # 80003ea0 <iunlockput>
    end_op();
    80005d96:	fffff097          	auipc	ra,0xfffff
    80005d9a:	8f8080e7          	jalr	-1800(ra) # 8000468e <end_op>
    return -1;
    80005d9e:	54fd                	li	s1,-1
    80005da0:	b7b9                	j	80005cee <sys_open+0xe4>

0000000080005da2 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005da2:	7175                	addi	sp,sp,-144
    80005da4:	e506                	sd	ra,136(sp)
    80005da6:	e122                	sd	s0,128(sp)
    80005da8:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80005daa:	fffff097          	auipc	ra,0xfffff
    80005dae:	864080e7          	jalr	-1948(ra) # 8000460e <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80005db2:	08000613          	li	a2,128
    80005db6:	f7040593          	addi	a1,s0,-144
    80005dba:	4501                	li	a0,0
    80005dbc:	ffffd097          	auipc	ra,0xffffd
    80005dc0:	12a080e7          	jalr	298(ra) # 80002ee6 <argstr>
    80005dc4:	02054963          	bltz	a0,80005df6 <sys_mkdir+0x54>
    80005dc8:	4681                	li	a3,0
    80005dca:	4601                	li	a2,0
    80005dcc:	4585                	li	a1,1
    80005dce:	f7040513          	addi	a0,s0,-144
    80005dd2:	fffff097          	auipc	ra,0xfffff
    80005dd6:	7fe080e7          	jalr	2046(ra) # 800055d0 <create>
    80005dda:	cd11                	beqz	a0,80005df6 <sys_mkdir+0x54>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005ddc:	ffffe097          	auipc	ra,0xffffe
    80005de0:	0c4080e7          	jalr	196(ra) # 80003ea0 <iunlockput>
  end_op();
    80005de4:	fffff097          	auipc	ra,0xfffff
    80005de8:	8aa080e7          	jalr	-1878(ra) # 8000468e <end_op>
  return 0;
    80005dec:	4501                	li	a0,0
}
    80005dee:	60aa                	ld	ra,136(sp)
    80005df0:	640a                	ld	s0,128(sp)
    80005df2:	6149                	addi	sp,sp,144
    80005df4:	8082                	ret
    end_op();
    80005df6:	fffff097          	auipc	ra,0xfffff
    80005dfa:	898080e7          	jalr	-1896(ra) # 8000468e <end_op>
    return -1;
    80005dfe:	557d                	li	a0,-1
    80005e00:	b7fd                	j	80005dee <sys_mkdir+0x4c>

0000000080005e02 <sys_mknod>:

uint64
sys_mknod(void)
{
    80005e02:	7135                	addi	sp,sp,-160
    80005e04:	ed06                	sd	ra,152(sp)
    80005e06:	e922                	sd	s0,144(sp)
    80005e08:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005e0a:	fffff097          	auipc	ra,0xfffff
    80005e0e:	804080e7          	jalr	-2044(ra) # 8000460e <begin_op>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80005e12:	08000613          	li	a2,128
    80005e16:	f7040593          	addi	a1,s0,-144
    80005e1a:	4501                	li	a0,0
    80005e1c:	ffffd097          	auipc	ra,0xffffd
    80005e20:	0ca080e7          	jalr	202(ra) # 80002ee6 <argstr>
    80005e24:	04054a63          	bltz	a0,80005e78 <sys_mknod+0x76>
     argint(1, &major) < 0 ||
    80005e28:	f6c40593          	addi	a1,s0,-148
    80005e2c:	4505                	li	a0,1
    80005e2e:	ffffd097          	auipc	ra,0xffffd
    80005e32:	074080e7          	jalr	116(ra) # 80002ea2 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80005e36:	04054163          	bltz	a0,80005e78 <sys_mknod+0x76>
     argint(2, &minor) < 0 ||
    80005e3a:	f6840593          	addi	a1,s0,-152
    80005e3e:	4509                	li	a0,2
    80005e40:	ffffd097          	auipc	ra,0xffffd
    80005e44:	062080e7          	jalr	98(ra) # 80002ea2 <argint>
     argint(1, &major) < 0 ||
    80005e48:	02054863          	bltz	a0,80005e78 <sys_mknod+0x76>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    80005e4c:	f6841683          	lh	a3,-152(s0)
    80005e50:	f6c41603          	lh	a2,-148(s0)
    80005e54:	458d                	li	a1,3
    80005e56:	f7040513          	addi	a0,s0,-144
    80005e5a:	fffff097          	auipc	ra,0xfffff
    80005e5e:	776080e7          	jalr	1910(ra) # 800055d0 <create>
     argint(2, &minor) < 0 ||
    80005e62:	c919                	beqz	a0,80005e78 <sys_mknod+0x76>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005e64:	ffffe097          	auipc	ra,0xffffe
    80005e68:	03c080e7          	jalr	60(ra) # 80003ea0 <iunlockput>
  end_op();
    80005e6c:	fffff097          	auipc	ra,0xfffff
    80005e70:	822080e7          	jalr	-2014(ra) # 8000468e <end_op>
  return 0;
    80005e74:	4501                	li	a0,0
    80005e76:	a031                	j	80005e82 <sys_mknod+0x80>
    end_op();
    80005e78:	fffff097          	auipc	ra,0xfffff
    80005e7c:	816080e7          	jalr	-2026(ra) # 8000468e <end_op>
    return -1;
    80005e80:	557d                	li	a0,-1
}
    80005e82:	60ea                	ld	ra,152(sp)
    80005e84:	644a                	ld	s0,144(sp)
    80005e86:	610d                	addi	sp,sp,160
    80005e88:	8082                	ret

0000000080005e8a <sys_chdir>:

uint64
sys_chdir(void)
{
    80005e8a:	7135                	addi	sp,sp,-160
    80005e8c:	ed06                	sd	ra,152(sp)
    80005e8e:	e922                	sd	s0,144(sp)
    80005e90:	e526                	sd	s1,136(sp)
    80005e92:	e14a                	sd	s2,128(sp)
    80005e94:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005e96:	ffffc097          	auipc	ra,0xffffc
    80005e9a:	f4e080e7          	jalr	-178(ra) # 80001de4 <myproc>
    80005e9e:	892a                	mv	s2,a0
  
  begin_op();
    80005ea0:	ffffe097          	auipc	ra,0xffffe
    80005ea4:	76e080e7          	jalr	1902(ra) # 8000460e <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    80005ea8:	08000613          	li	a2,128
    80005eac:	f6040593          	addi	a1,s0,-160
    80005eb0:	4501                	li	a0,0
    80005eb2:	ffffd097          	auipc	ra,0xffffd
    80005eb6:	034080e7          	jalr	52(ra) # 80002ee6 <argstr>
    80005eba:	04054b63          	bltz	a0,80005f10 <sys_chdir+0x86>
    80005ebe:	f6040513          	addi	a0,s0,-160
    80005ec2:	ffffe097          	auipc	ra,0xffffe
    80005ec6:	530080e7          	jalr	1328(ra) # 800043f2 <namei>
    80005eca:	84aa                	mv	s1,a0
    80005ecc:	c131                	beqz	a0,80005f10 <sys_chdir+0x86>
    end_op();
    return -1;
  }
  ilock(ip);
    80005ece:	ffffe097          	auipc	ra,0xffffe
    80005ed2:	d70080e7          	jalr	-656(ra) # 80003c3e <ilock>
  if(ip->type != T_DIR){
    80005ed6:	04c49703          	lh	a4,76(s1)
    80005eda:	4785                	li	a5,1
    80005edc:	04f71063          	bne	a4,a5,80005f1c <sys_chdir+0x92>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005ee0:	8526                	mv	a0,s1
    80005ee2:	ffffe097          	auipc	ra,0xffffe
    80005ee6:	e1e080e7          	jalr	-482(ra) # 80003d00 <iunlock>
  iput(p->cwd);
    80005eea:	15893503          	ld	a0,344(s2)
    80005eee:	ffffe097          	auipc	ra,0xffffe
    80005ef2:	f0a080e7          	jalr	-246(ra) # 80003df8 <iput>
  end_op();
    80005ef6:	ffffe097          	auipc	ra,0xffffe
    80005efa:	798080e7          	jalr	1944(ra) # 8000468e <end_op>
  p->cwd = ip;
    80005efe:	14993c23          	sd	s1,344(s2)
  return 0;
    80005f02:	4501                	li	a0,0
}
    80005f04:	60ea                	ld	ra,152(sp)
    80005f06:	644a                	ld	s0,144(sp)
    80005f08:	64aa                	ld	s1,136(sp)
    80005f0a:	690a                	ld	s2,128(sp)
    80005f0c:	610d                	addi	sp,sp,160
    80005f0e:	8082                	ret
    end_op();
    80005f10:	ffffe097          	auipc	ra,0xffffe
    80005f14:	77e080e7          	jalr	1918(ra) # 8000468e <end_op>
    return -1;
    80005f18:	557d                	li	a0,-1
    80005f1a:	b7ed                	j	80005f04 <sys_chdir+0x7a>
    iunlockput(ip);
    80005f1c:	8526                	mv	a0,s1
    80005f1e:	ffffe097          	auipc	ra,0xffffe
    80005f22:	f82080e7          	jalr	-126(ra) # 80003ea0 <iunlockput>
    end_op();
    80005f26:	ffffe097          	auipc	ra,0xffffe
    80005f2a:	768080e7          	jalr	1896(ra) # 8000468e <end_op>
    return -1;
    80005f2e:	557d                	li	a0,-1
    80005f30:	bfd1                	j	80005f04 <sys_chdir+0x7a>

0000000080005f32 <sys_exec>:

uint64
sys_exec(void)
{
    80005f32:	7145                	addi	sp,sp,-464
    80005f34:	e786                	sd	ra,456(sp)
    80005f36:	e3a2                	sd	s0,448(sp)
    80005f38:	ff26                	sd	s1,440(sp)
    80005f3a:	fb4a                	sd	s2,432(sp)
    80005f3c:	f74e                	sd	s3,424(sp)
    80005f3e:	f352                	sd	s4,416(sp)
    80005f40:	ef56                	sd	s5,408(sp)
    80005f42:	0b80                	addi	s0,sp,464
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  if(argstr(0, path, MAXPATH) < 0 || argaddr(1, &uargv) < 0){
    80005f44:	08000613          	li	a2,128
    80005f48:	f4040593          	addi	a1,s0,-192
    80005f4c:	4501                	li	a0,0
    80005f4e:	ffffd097          	auipc	ra,0xffffd
    80005f52:	f98080e7          	jalr	-104(ra) # 80002ee6 <argstr>
    return -1;
    80005f56:	597d                	li	s2,-1
  if(argstr(0, path, MAXPATH) < 0 || argaddr(1, &uargv) < 0){
    80005f58:	0c054a63          	bltz	a0,8000602c <sys_exec+0xfa>
    80005f5c:	e3840593          	addi	a1,s0,-456
    80005f60:	4505                	li	a0,1
    80005f62:	ffffd097          	auipc	ra,0xffffd
    80005f66:	f62080e7          	jalr	-158(ra) # 80002ec4 <argaddr>
    80005f6a:	0c054163          	bltz	a0,8000602c <sys_exec+0xfa>
  }
  memset(argv, 0, sizeof(argv));
    80005f6e:	10000613          	li	a2,256
    80005f72:	4581                	li	a1,0
    80005f74:	e4040513          	addi	a0,s0,-448
    80005f78:	ffffb097          	auipc	ra,0xffffb
    80005f7c:	204080e7          	jalr	516(ra) # 8000117c <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80005f80:	e4040493          	addi	s1,s0,-448
  memset(argv, 0, sizeof(argv));
    80005f84:	89a6                	mv	s3,s1
    80005f86:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    80005f88:	02000a13          	li	s4,32
    80005f8c:	00090a9b          	sext.w	s5,s2
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80005f90:	00391513          	slli	a0,s2,0x3
    80005f94:	e3040593          	addi	a1,s0,-464
    80005f98:	e3843783          	ld	a5,-456(s0)
    80005f9c:	953e                	add	a0,a0,a5
    80005f9e:	ffffd097          	auipc	ra,0xffffd
    80005fa2:	e6a080e7          	jalr	-406(ra) # 80002e08 <fetchaddr>
    80005fa6:	02054a63          	bltz	a0,80005fda <sys_exec+0xa8>
      goto bad;
    }
    if(uarg == 0){
    80005faa:	e3043783          	ld	a5,-464(s0)
    80005fae:	c3b9                	beqz	a5,80005ff4 <sys_exec+0xc2>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80005fb0:	ffffb097          	auipc	ra,0xffffb
    80005fb4:	cae080e7          	jalr	-850(ra) # 80000c5e <kalloc>
    80005fb8:	85aa                	mv	a1,a0
    80005fba:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80005fbe:	cd11                	beqz	a0,80005fda <sys_exec+0xa8>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005fc0:	6605                	lui	a2,0x1
    80005fc2:	e3043503          	ld	a0,-464(s0)
    80005fc6:	ffffd097          	auipc	ra,0xffffd
    80005fca:	e94080e7          	jalr	-364(ra) # 80002e5a <fetchstr>
    80005fce:	00054663          	bltz	a0,80005fda <sys_exec+0xa8>
    if(i >= NELEM(argv)){
    80005fd2:	0905                	addi	s2,s2,1
    80005fd4:	09a1                	addi	s3,s3,8
    80005fd6:	fb491be3          	bne	s2,s4,80005f8c <sys_exec+0x5a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005fda:	10048913          	addi	s2,s1,256
    80005fde:	6088                	ld	a0,0(s1)
    80005fe0:	c529                	beqz	a0,8000602a <sys_exec+0xf8>
    kfree(argv[i]);
    80005fe2:	ffffb097          	auipc	ra,0xffffb
    80005fe6:	a4a080e7          	jalr	-1462(ra) # 80000a2c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005fea:	04a1                	addi	s1,s1,8
    80005fec:	ff2499e3          	bne	s1,s2,80005fde <sys_exec+0xac>
  return -1;
    80005ff0:	597d                	li	s2,-1
    80005ff2:	a82d                	j	8000602c <sys_exec+0xfa>
      argv[i] = 0;
    80005ff4:	0a8e                	slli	s5,s5,0x3
    80005ff6:	fc040793          	addi	a5,s0,-64
    80005ffa:	9abe                	add	s5,s5,a5
    80005ffc:	e80ab023          	sd	zero,-384(s5)
  int ret = exec(path, argv);
    80006000:	e4040593          	addi	a1,s0,-448
    80006004:	f4040513          	addi	a0,s0,-192
    80006008:	fffff097          	auipc	ra,0xfffff
    8000600c:	194080e7          	jalr	404(ra) # 8000519c <exec>
    80006010:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80006012:	10048993          	addi	s3,s1,256
    80006016:	6088                	ld	a0,0(s1)
    80006018:	c911                	beqz	a0,8000602c <sys_exec+0xfa>
    kfree(argv[i]);
    8000601a:	ffffb097          	auipc	ra,0xffffb
    8000601e:	a12080e7          	jalr	-1518(ra) # 80000a2c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80006022:	04a1                	addi	s1,s1,8
    80006024:	ff3499e3          	bne	s1,s3,80006016 <sys_exec+0xe4>
    80006028:	a011                	j	8000602c <sys_exec+0xfa>
  return -1;
    8000602a:	597d                	li	s2,-1
}
    8000602c:	854a                	mv	a0,s2
    8000602e:	60be                	ld	ra,456(sp)
    80006030:	641e                	ld	s0,448(sp)
    80006032:	74fa                	ld	s1,440(sp)
    80006034:	795a                	ld	s2,432(sp)
    80006036:	79ba                	ld	s3,424(sp)
    80006038:	7a1a                	ld	s4,416(sp)
    8000603a:	6afa                	ld	s5,408(sp)
    8000603c:	6179                	addi	sp,sp,464
    8000603e:	8082                	ret

0000000080006040 <sys_pipe>:

uint64
sys_pipe(void)
{
    80006040:	7139                	addi	sp,sp,-64
    80006042:	fc06                	sd	ra,56(sp)
    80006044:	f822                	sd	s0,48(sp)
    80006046:	f426                	sd	s1,40(sp)
    80006048:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    8000604a:	ffffc097          	auipc	ra,0xffffc
    8000604e:	d9a080e7          	jalr	-614(ra) # 80001de4 <myproc>
    80006052:	84aa                	mv	s1,a0

  if(argaddr(0, &fdarray) < 0)
    80006054:	fd840593          	addi	a1,s0,-40
    80006058:	4501                	li	a0,0
    8000605a:	ffffd097          	auipc	ra,0xffffd
    8000605e:	e6a080e7          	jalr	-406(ra) # 80002ec4 <argaddr>
    return -1;
    80006062:	57fd                	li	a5,-1
  if(argaddr(0, &fdarray) < 0)
    80006064:	0e054063          	bltz	a0,80006144 <sys_pipe+0x104>
  if(pipealloc(&rf, &wf) < 0)
    80006068:	fc840593          	addi	a1,s0,-56
    8000606c:	fd040513          	addi	a0,s0,-48
    80006070:	fffff097          	auipc	ra,0xfffff
    80006074:	dc8080e7          	jalr	-568(ra) # 80004e38 <pipealloc>
    return -1;
    80006078:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    8000607a:	0c054563          	bltz	a0,80006144 <sys_pipe+0x104>
  fd0 = -1;
    8000607e:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80006082:	fd043503          	ld	a0,-48(s0)
    80006086:	fffff097          	auipc	ra,0xfffff
    8000608a:	508080e7          	jalr	1288(ra) # 8000558e <fdalloc>
    8000608e:	fca42223          	sw	a0,-60(s0)
    80006092:	08054c63          	bltz	a0,8000612a <sys_pipe+0xea>
    80006096:	fc843503          	ld	a0,-56(s0)
    8000609a:	fffff097          	auipc	ra,0xfffff
    8000609e:	4f4080e7          	jalr	1268(ra) # 8000558e <fdalloc>
    800060a2:	fca42023          	sw	a0,-64(s0)
    800060a6:	06054863          	bltz	a0,80006116 <sys_pipe+0xd6>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800060aa:	4691                	li	a3,4
    800060ac:	fc440613          	addi	a2,s0,-60
    800060b0:	fd843583          	ld	a1,-40(s0)
    800060b4:	6ca8                	ld	a0,88(s1)
    800060b6:	ffffc097          	auipc	ra,0xffffc
    800060ba:	a22080e7          	jalr	-1502(ra) # 80001ad8 <copyout>
    800060be:	02054063          	bltz	a0,800060de <sys_pipe+0x9e>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    800060c2:	4691                	li	a3,4
    800060c4:	fc040613          	addi	a2,s0,-64
    800060c8:	fd843583          	ld	a1,-40(s0)
    800060cc:	0591                	addi	a1,a1,4
    800060ce:	6ca8                	ld	a0,88(s1)
    800060d0:	ffffc097          	auipc	ra,0xffffc
    800060d4:	a08080e7          	jalr	-1528(ra) # 80001ad8 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800060d8:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800060da:	06055563          	bgez	a0,80006144 <sys_pipe+0x104>
    p->ofile[fd0] = 0;
    800060de:	fc442783          	lw	a5,-60(s0)
    800060e2:	07e9                	addi	a5,a5,26
    800060e4:	078e                	slli	a5,a5,0x3
    800060e6:	97a6                	add	a5,a5,s1
    800060e8:	0007b423          	sd	zero,8(a5)
    p->ofile[fd1] = 0;
    800060ec:	fc042503          	lw	a0,-64(s0)
    800060f0:	0569                	addi	a0,a0,26
    800060f2:	050e                	slli	a0,a0,0x3
    800060f4:	9526                	add	a0,a0,s1
    800060f6:	00053423          	sd	zero,8(a0)
    fileclose(rf);
    800060fa:	fd043503          	ld	a0,-48(s0)
    800060fe:	fffff097          	auipc	ra,0xfffff
    80006102:	9e4080e7          	jalr	-1564(ra) # 80004ae2 <fileclose>
    fileclose(wf);
    80006106:	fc843503          	ld	a0,-56(s0)
    8000610a:	fffff097          	auipc	ra,0xfffff
    8000610e:	9d8080e7          	jalr	-1576(ra) # 80004ae2 <fileclose>
    return -1;
    80006112:	57fd                	li	a5,-1
    80006114:	a805                	j	80006144 <sys_pipe+0x104>
    if(fd0 >= 0)
    80006116:	fc442783          	lw	a5,-60(s0)
    8000611a:	0007c863          	bltz	a5,8000612a <sys_pipe+0xea>
      p->ofile[fd0] = 0;
    8000611e:	01a78513          	addi	a0,a5,26
    80006122:	050e                	slli	a0,a0,0x3
    80006124:	9526                	add	a0,a0,s1
    80006126:	00053423          	sd	zero,8(a0)
    fileclose(rf);
    8000612a:	fd043503          	ld	a0,-48(s0)
    8000612e:	fffff097          	auipc	ra,0xfffff
    80006132:	9b4080e7          	jalr	-1612(ra) # 80004ae2 <fileclose>
    fileclose(wf);
    80006136:	fc843503          	ld	a0,-56(s0)
    8000613a:	fffff097          	auipc	ra,0xfffff
    8000613e:	9a8080e7          	jalr	-1624(ra) # 80004ae2 <fileclose>
    return -1;
    80006142:	57fd                	li	a5,-1
}
    80006144:	853e                	mv	a0,a5
    80006146:	70e2                	ld	ra,56(sp)
    80006148:	7442                	ld	s0,48(sp)
    8000614a:	74a2                	ld	s1,40(sp)
    8000614c:	6121                	addi	sp,sp,64
    8000614e:	8082                	ret

0000000080006150 <kernelvec>:
    80006150:	7111                	addi	sp,sp,-256
    80006152:	e006                	sd	ra,0(sp)
    80006154:	e40a                	sd	sp,8(sp)
    80006156:	e80e                	sd	gp,16(sp)
    80006158:	ec12                	sd	tp,24(sp)
    8000615a:	f016                	sd	t0,32(sp)
    8000615c:	f41a                	sd	t1,40(sp)
    8000615e:	f81e                	sd	t2,48(sp)
    80006160:	fc22                	sd	s0,56(sp)
    80006162:	e0a6                	sd	s1,64(sp)
    80006164:	e4aa                	sd	a0,72(sp)
    80006166:	e8ae                	sd	a1,80(sp)
    80006168:	ecb2                	sd	a2,88(sp)
    8000616a:	f0b6                	sd	a3,96(sp)
    8000616c:	f4ba                	sd	a4,104(sp)
    8000616e:	f8be                	sd	a5,112(sp)
    80006170:	fcc2                	sd	a6,120(sp)
    80006172:	e146                	sd	a7,128(sp)
    80006174:	e54a                	sd	s2,136(sp)
    80006176:	e94e                	sd	s3,144(sp)
    80006178:	ed52                	sd	s4,152(sp)
    8000617a:	f156                	sd	s5,160(sp)
    8000617c:	f55a                	sd	s6,168(sp)
    8000617e:	f95e                	sd	s7,176(sp)
    80006180:	fd62                	sd	s8,184(sp)
    80006182:	e1e6                	sd	s9,192(sp)
    80006184:	e5ea                	sd	s10,200(sp)
    80006186:	e9ee                	sd	s11,208(sp)
    80006188:	edf2                	sd	t3,216(sp)
    8000618a:	f1f6                	sd	t4,224(sp)
    8000618c:	f5fa                	sd	t5,232(sp)
    8000618e:	f9fe                	sd	t6,240(sp)
    80006190:	b45fc0ef          	jal	ra,80002cd4 <kerneltrap>
    80006194:	6082                	ld	ra,0(sp)
    80006196:	6122                	ld	sp,8(sp)
    80006198:	61c2                	ld	gp,16(sp)
    8000619a:	7282                	ld	t0,32(sp)
    8000619c:	7322                	ld	t1,40(sp)
    8000619e:	73c2                	ld	t2,48(sp)
    800061a0:	7462                	ld	s0,56(sp)
    800061a2:	6486                	ld	s1,64(sp)
    800061a4:	6526                	ld	a0,72(sp)
    800061a6:	65c6                	ld	a1,80(sp)
    800061a8:	6666                	ld	a2,88(sp)
    800061aa:	7686                	ld	a3,96(sp)
    800061ac:	7726                	ld	a4,104(sp)
    800061ae:	77c6                	ld	a5,112(sp)
    800061b0:	7866                	ld	a6,120(sp)
    800061b2:	688a                	ld	a7,128(sp)
    800061b4:	692a                	ld	s2,136(sp)
    800061b6:	69ca                	ld	s3,144(sp)
    800061b8:	6a6a                	ld	s4,152(sp)
    800061ba:	7a8a                	ld	s5,160(sp)
    800061bc:	7b2a                	ld	s6,168(sp)
    800061be:	7bca                	ld	s7,176(sp)
    800061c0:	7c6a                	ld	s8,184(sp)
    800061c2:	6c8e                	ld	s9,192(sp)
    800061c4:	6d2e                	ld	s10,200(sp)
    800061c6:	6dce                	ld	s11,208(sp)
    800061c8:	6e6e                	ld	t3,216(sp)
    800061ca:	7e8e                	ld	t4,224(sp)
    800061cc:	7f2e                	ld	t5,232(sp)
    800061ce:	7fce                	ld	t6,240(sp)
    800061d0:	6111                	addi	sp,sp,256
    800061d2:	10200073          	sret
    800061d6:	00000013          	nop
    800061da:	00000013          	nop
    800061de:	0001                	nop

00000000800061e0 <timervec>:
    800061e0:	34051573          	csrrw	a0,mscratch,a0
    800061e4:	e10c                	sd	a1,0(a0)
    800061e6:	e510                	sd	a2,8(a0)
    800061e8:	e914                	sd	a3,16(a0)
    800061ea:	6d0c                	ld	a1,24(a0)
    800061ec:	7110                	ld	a2,32(a0)
    800061ee:	6194                	ld	a3,0(a1)
    800061f0:	96b2                	add	a3,a3,a2
    800061f2:	e194                	sd	a3,0(a1)
    800061f4:	4589                	li	a1,2
    800061f6:	14459073          	csrw	sip,a1
    800061fa:	6914                	ld	a3,16(a0)
    800061fc:	6510                	ld	a2,8(a0)
    800061fe:	610c                	ld	a1,0(a0)
    80006200:	34051573          	csrrw	a0,mscratch,a0
    80006204:	30200073          	mret
	...

000000008000620a <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    8000620a:	1141                	addi	sp,sp,-16
    8000620c:	e422                	sd	s0,8(sp)
    8000620e:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80006210:	0c0007b7          	lui	a5,0xc000
    80006214:	4705                	li	a4,1
    80006216:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    80006218:	c3d8                	sw	a4,4(a5)
}
    8000621a:	6422                	ld	s0,8(sp)
    8000621c:	0141                	addi	sp,sp,16
    8000621e:	8082                	ret

0000000080006220 <plicinithart>:

void
plicinithart(void)
{
    80006220:	1141                	addi	sp,sp,-16
    80006222:	e406                	sd	ra,8(sp)
    80006224:	e022                	sd	s0,0(sp)
    80006226:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80006228:	ffffc097          	auipc	ra,0xffffc
    8000622c:	b90080e7          	jalr	-1136(ra) # 80001db8 <cpuid>
  
  // set uart's enable bit for this hart's S-mode. 
  *(uint32*)PLIC_SENABLE(hart)= (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80006230:	0085171b          	slliw	a4,a0,0x8
    80006234:	0c0027b7          	lui	a5,0xc002
    80006238:	97ba                	add	a5,a5,a4
    8000623a:	40200713          	li	a4,1026
    8000623e:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80006242:	00d5151b          	slliw	a0,a0,0xd
    80006246:	0c2017b7          	lui	a5,0xc201
    8000624a:	953e                	add	a0,a0,a5
    8000624c:	00052023          	sw	zero,0(a0)
}
    80006250:	60a2                	ld	ra,8(sp)
    80006252:	6402                	ld	s0,0(sp)
    80006254:	0141                	addi	sp,sp,16
    80006256:	8082                	ret

0000000080006258 <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80006258:	1141                	addi	sp,sp,-16
    8000625a:	e406                	sd	ra,8(sp)
    8000625c:	e022                	sd	s0,0(sp)
    8000625e:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80006260:	ffffc097          	auipc	ra,0xffffc
    80006264:	b58080e7          	jalr	-1192(ra) # 80001db8 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80006268:	00d5179b          	slliw	a5,a0,0xd
    8000626c:	0c201537          	lui	a0,0xc201
    80006270:	953e                	add	a0,a0,a5
  return irq;
}
    80006272:	4148                	lw	a0,4(a0)
    80006274:	60a2                	ld	ra,8(sp)
    80006276:	6402                	ld	s0,0(sp)
    80006278:	0141                	addi	sp,sp,16
    8000627a:	8082                	ret

000000008000627c <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    8000627c:	1101                	addi	sp,sp,-32
    8000627e:	ec06                	sd	ra,24(sp)
    80006280:	e822                	sd	s0,16(sp)
    80006282:	e426                	sd	s1,8(sp)
    80006284:	1000                	addi	s0,sp,32
    80006286:	84aa                	mv	s1,a0
  int hart = cpuid();
    80006288:	ffffc097          	auipc	ra,0xffffc
    8000628c:	b30080e7          	jalr	-1232(ra) # 80001db8 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    80006290:	00d5151b          	slliw	a0,a0,0xd
    80006294:	0c2017b7          	lui	a5,0xc201
    80006298:	97aa                	add	a5,a5,a0
    8000629a:	c3c4                	sw	s1,4(a5)
}
    8000629c:	60e2                	ld	ra,24(sp)
    8000629e:	6442                	ld	s0,16(sp)
    800062a0:	64a2                	ld	s1,8(sp)
    800062a2:	6105                	addi	sp,sp,32
    800062a4:	8082                	ret

00000000800062a6 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    800062a6:	1141                	addi	sp,sp,-16
    800062a8:	e406                	sd	ra,8(sp)
    800062aa:	e022                	sd	s0,0(sp)
    800062ac:	0800                	addi	s0,sp,16
  if(i >= NUM)
    800062ae:	479d                	li	a5,7
    800062b0:	06a7c963          	blt	a5,a0,80006322 <free_desc+0x7c>
    panic("free_desc 1");
  if(disk.free[i])
    800062b4:	00021797          	auipc	a5,0x21
    800062b8:	d4c78793          	addi	a5,a5,-692 # 80027000 <disk>
    800062bc:	00a78733          	add	a4,a5,a0
    800062c0:	6789                	lui	a5,0x2
    800062c2:	97ba                	add	a5,a5,a4
    800062c4:	0187c783          	lbu	a5,24(a5) # 2018 <_entry-0x7fffdfe8>
    800062c8:	e7ad                	bnez	a5,80006332 <free_desc+0x8c>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    800062ca:	00451793          	slli	a5,a0,0x4
    800062ce:	00023717          	auipc	a4,0x23
    800062d2:	d3270713          	addi	a4,a4,-718 # 80029000 <disk+0x2000>
    800062d6:	6314                	ld	a3,0(a4)
    800062d8:	96be                	add	a3,a3,a5
    800062da:	0006b023          	sd	zero,0(a3)
  disk.desc[i].len = 0;
    800062de:	6314                	ld	a3,0(a4)
    800062e0:	96be                	add	a3,a3,a5
    800062e2:	0006a423          	sw	zero,8(a3)
  disk.desc[i].flags = 0;
    800062e6:	6314                	ld	a3,0(a4)
    800062e8:	96be                	add	a3,a3,a5
    800062ea:	00069623          	sh	zero,12(a3)
  disk.desc[i].next = 0;
    800062ee:	6318                	ld	a4,0(a4)
    800062f0:	97ba                	add	a5,a5,a4
    800062f2:	00079723          	sh	zero,14(a5)
  disk.free[i] = 1;
    800062f6:	00021797          	auipc	a5,0x21
    800062fa:	d0a78793          	addi	a5,a5,-758 # 80027000 <disk>
    800062fe:	97aa                	add	a5,a5,a0
    80006300:	6509                	lui	a0,0x2
    80006302:	953e                	add	a0,a0,a5
    80006304:	4785                	li	a5,1
    80006306:	00f50c23          	sb	a5,24(a0) # 2018 <_entry-0x7fffdfe8>
  wakeup(&disk.free[0]);
    8000630a:	00023517          	auipc	a0,0x23
    8000630e:	d0e50513          	addi	a0,a0,-754 # 80029018 <disk+0x2018>
    80006312:	ffffc097          	auipc	ra,0xffffc
    80006316:	468080e7          	jalr	1128(ra) # 8000277a <wakeup>
}
    8000631a:	60a2                	ld	ra,8(sp)
    8000631c:	6402                	ld	s0,0(sp)
    8000631e:	0141                	addi	sp,sp,16
    80006320:	8082                	ret
    panic("free_desc 1");
    80006322:	00002517          	auipc	a0,0x2
    80006326:	4ee50513          	addi	a0,a0,1262 # 80008810 <syscalls+0x348>
    8000632a:	ffffa097          	auipc	ra,0xffffa
    8000632e:	226080e7          	jalr	550(ra) # 80000550 <panic>
    panic("free_desc 2");
    80006332:	00002517          	auipc	a0,0x2
    80006336:	4ee50513          	addi	a0,a0,1262 # 80008820 <syscalls+0x358>
    8000633a:	ffffa097          	auipc	ra,0xffffa
    8000633e:	216080e7          	jalr	534(ra) # 80000550 <panic>

0000000080006342 <virtio_disk_init>:
{
    80006342:	1101                	addi	sp,sp,-32
    80006344:	ec06                	sd	ra,24(sp)
    80006346:	e822                	sd	s0,16(sp)
    80006348:	e426                	sd	s1,8(sp)
    8000634a:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    8000634c:	00002597          	auipc	a1,0x2
    80006350:	4e458593          	addi	a1,a1,1252 # 80008830 <syscalls+0x368>
    80006354:	00023517          	auipc	a0,0x23
    80006358:	dd450513          	addi	a0,a0,-556 # 80029128 <disk+0x2128>
    8000635c:	ffffb097          	auipc	ra,0xffffb
    80006360:	bbc080e7          	jalr	-1092(ra) # 80000f18 <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80006364:	100017b7          	lui	a5,0x10001
    80006368:	4398                	lw	a4,0(a5)
    8000636a:	2701                	sext.w	a4,a4
    8000636c:	747277b7          	lui	a5,0x74727
    80006370:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80006374:	0ef71163          	bne	a4,a5,80006456 <virtio_disk_init+0x114>
     *R(VIRTIO_MMIO_VERSION) != 1 ||
    80006378:	100017b7          	lui	a5,0x10001
    8000637c:	43dc                	lw	a5,4(a5)
    8000637e:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80006380:	4705                	li	a4,1
    80006382:	0ce79a63          	bne	a5,a4,80006456 <virtio_disk_init+0x114>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80006386:	100017b7          	lui	a5,0x10001
    8000638a:	479c                	lw	a5,8(a5)
    8000638c:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 1 ||
    8000638e:	4709                	li	a4,2
    80006390:	0ce79363          	bne	a5,a4,80006456 <virtio_disk_init+0x114>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    80006394:	100017b7          	lui	a5,0x10001
    80006398:	47d8                	lw	a4,12(a5)
    8000639a:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000639c:	554d47b7          	lui	a5,0x554d4
    800063a0:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    800063a4:	0af71963          	bne	a4,a5,80006456 <virtio_disk_init+0x114>
  *R(VIRTIO_MMIO_STATUS) = status;
    800063a8:	100017b7          	lui	a5,0x10001
    800063ac:	4705                	li	a4,1
    800063ae:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800063b0:	470d                	li	a4,3
    800063b2:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    800063b4:	4b94                	lw	a3,16(a5)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    800063b6:	c7ffe737          	lui	a4,0xc7ffe
    800063ba:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47fd3737>
    800063be:	8f75                	and	a4,a4,a3
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    800063c0:	2701                	sext.w	a4,a4
    800063c2:	d398                	sw	a4,32(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800063c4:	472d                	li	a4,11
    800063c6:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800063c8:	473d                	li	a4,15
    800063ca:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_GUEST_PAGE_SIZE) = PGSIZE;
    800063cc:	6705                	lui	a4,0x1
    800063ce:	d798                	sw	a4,40(a5)
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    800063d0:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    800063d4:	5bdc                	lw	a5,52(a5)
    800063d6:	2781                	sext.w	a5,a5
  if(max == 0)
    800063d8:	c7d9                	beqz	a5,80006466 <virtio_disk_init+0x124>
  if(max < NUM)
    800063da:	471d                	li	a4,7
    800063dc:	08f77d63          	bgeu	a4,a5,80006476 <virtio_disk_init+0x134>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    800063e0:	100014b7          	lui	s1,0x10001
    800063e4:	47a1                	li	a5,8
    800063e6:	dc9c                	sw	a5,56(s1)
  memset(disk.pages, 0, sizeof(disk.pages));
    800063e8:	6609                	lui	a2,0x2
    800063ea:	4581                	li	a1,0
    800063ec:	00021517          	auipc	a0,0x21
    800063f0:	c1450513          	addi	a0,a0,-1004 # 80027000 <disk>
    800063f4:	ffffb097          	auipc	ra,0xffffb
    800063f8:	d88080e7          	jalr	-632(ra) # 8000117c <memset>
  *R(VIRTIO_MMIO_QUEUE_PFN) = ((uint64)disk.pages) >> PGSHIFT;
    800063fc:	00021717          	auipc	a4,0x21
    80006400:	c0470713          	addi	a4,a4,-1020 # 80027000 <disk>
    80006404:	00c75793          	srli	a5,a4,0xc
    80006408:	2781                	sext.w	a5,a5
    8000640a:	c0bc                	sw	a5,64(s1)
  disk.desc = (struct virtq_desc *) disk.pages;
    8000640c:	00023797          	auipc	a5,0x23
    80006410:	bf478793          	addi	a5,a5,-1036 # 80029000 <disk+0x2000>
    80006414:	e398                	sd	a4,0(a5)
  disk.avail = (struct virtq_avail *)(disk.pages + NUM*sizeof(struct virtq_desc));
    80006416:	00021717          	auipc	a4,0x21
    8000641a:	c6a70713          	addi	a4,a4,-918 # 80027080 <disk+0x80>
    8000641e:	e798                	sd	a4,8(a5)
  disk.used = (struct virtq_used *) (disk.pages + PGSIZE);
    80006420:	00022717          	auipc	a4,0x22
    80006424:	be070713          	addi	a4,a4,-1056 # 80028000 <disk+0x1000>
    80006428:	eb98                	sd	a4,16(a5)
    disk.free[i] = 1;
    8000642a:	4705                	li	a4,1
    8000642c:	00e78c23          	sb	a4,24(a5)
    80006430:	00e78ca3          	sb	a4,25(a5)
    80006434:	00e78d23          	sb	a4,26(a5)
    80006438:	00e78da3          	sb	a4,27(a5)
    8000643c:	00e78e23          	sb	a4,28(a5)
    80006440:	00e78ea3          	sb	a4,29(a5)
    80006444:	00e78f23          	sb	a4,30(a5)
    80006448:	00e78fa3          	sb	a4,31(a5)
}
    8000644c:	60e2                	ld	ra,24(sp)
    8000644e:	6442                	ld	s0,16(sp)
    80006450:	64a2                	ld	s1,8(sp)
    80006452:	6105                	addi	sp,sp,32
    80006454:	8082                	ret
    panic("could not find virtio disk");
    80006456:	00002517          	auipc	a0,0x2
    8000645a:	3ea50513          	addi	a0,a0,1002 # 80008840 <syscalls+0x378>
    8000645e:	ffffa097          	auipc	ra,0xffffa
    80006462:	0f2080e7          	jalr	242(ra) # 80000550 <panic>
    panic("virtio disk has no queue 0");
    80006466:	00002517          	auipc	a0,0x2
    8000646a:	3fa50513          	addi	a0,a0,1018 # 80008860 <syscalls+0x398>
    8000646e:	ffffa097          	auipc	ra,0xffffa
    80006472:	0e2080e7          	jalr	226(ra) # 80000550 <panic>
    panic("virtio disk max queue too short");
    80006476:	00002517          	auipc	a0,0x2
    8000647a:	40a50513          	addi	a0,a0,1034 # 80008880 <syscalls+0x3b8>
    8000647e:	ffffa097          	auipc	ra,0xffffa
    80006482:	0d2080e7          	jalr	210(ra) # 80000550 <panic>

0000000080006486 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80006486:	7159                	addi	sp,sp,-112
    80006488:	f486                	sd	ra,104(sp)
    8000648a:	f0a2                	sd	s0,96(sp)
    8000648c:	eca6                	sd	s1,88(sp)
    8000648e:	e8ca                	sd	s2,80(sp)
    80006490:	e4ce                	sd	s3,72(sp)
    80006492:	e0d2                	sd	s4,64(sp)
    80006494:	fc56                	sd	s5,56(sp)
    80006496:	f85a                	sd	s6,48(sp)
    80006498:	f45e                	sd	s7,40(sp)
    8000649a:	f062                	sd	s8,32(sp)
    8000649c:	ec66                	sd	s9,24(sp)
    8000649e:	e86a                	sd	s10,16(sp)
    800064a0:	1880                	addi	s0,sp,112
    800064a2:	892a                	mv	s2,a0
    800064a4:	8d2e                	mv	s10,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800064a6:	00c52c83          	lw	s9,12(a0)
    800064aa:	001c9c9b          	slliw	s9,s9,0x1
    800064ae:	1c82                	slli	s9,s9,0x20
    800064b0:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    800064b4:	00023517          	auipc	a0,0x23
    800064b8:	c7450513          	addi	a0,a0,-908 # 80029128 <disk+0x2128>
    800064bc:	ffffb097          	auipc	ra,0xffffb
    800064c0:	8e0080e7          	jalr	-1824(ra) # 80000d9c <acquire>
  for(int i = 0; i < 3; i++){
    800064c4:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    800064c6:	4c21                	li	s8,8
      disk.free[i] = 0;
    800064c8:	00021b97          	auipc	s7,0x21
    800064cc:	b38b8b93          	addi	s7,s7,-1224 # 80027000 <disk>
    800064d0:	6b09                	lui	s6,0x2
  for(int i = 0; i < 3; i++){
    800064d2:	4a8d                	li	s5,3
  for(int i = 0; i < NUM; i++){
    800064d4:	8a4e                	mv	s4,s3
    800064d6:	a051                	j	8000655a <virtio_disk_rw+0xd4>
      disk.free[i] = 0;
    800064d8:	00fb86b3          	add	a3,s7,a5
    800064dc:	96da                	add	a3,a3,s6
    800064de:	00068c23          	sb	zero,24(a3)
    idx[i] = alloc_desc();
    800064e2:	c21c                	sw	a5,0(a2)
    if(idx[i] < 0){
    800064e4:	0207c563          	bltz	a5,8000650e <virtio_disk_rw+0x88>
  for(int i = 0; i < 3; i++){
    800064e8:	2485                	addiw	s1,s1,1
    800064ea:	0711                	addi	a4,a4,4
    800064ec:	25548063          	beq	s1,s5,8000672c <virtio_disk_rw+0x2a6>
    idx[i] = alloc_desc();
    800064f0:	863a                	mv	a2,a4
  for(int i = 0; i < NUM; i++){
    800064f2:	00023697          	auipc	a3,0x23
    800064f6:	b2668693          	addi	a3,a3,-1242 # 80029018 <disk+0x2018>
    800064fa:	87d2                	mv	a5,s4
    if(disk.free[i]){
    800064fc:	0006c583          	lbu	a1,0(a3)
    80006500:	fde1                	bnez	a1,800064d8 <virtio_disk_rw+0x52>
  for(int i = 0; i < NUM; i++){
    80006502:	2785                	addiw	a5,a5,1
    80006504:	0685                	addi	a3,a3,1
    80006506:	ff879be3          	bne	a5,s8,800064fc <virtio_disk_rw+0x76>
    idx[i] = alloc_desc();
    8000650a:	57fd                	li	a5,-1
    8000650c:	c21c                	sw	a5,0(a2)
      for(int j = 0; j < i; j++)
    8000650e:	02905a63          	blez	s1,80006542 <virtio_disk_rw+0xbc>
        free_desc(idx[j]);
    80006512:	f9042503          	lw	a0,-112(s0)
    80006516:	00000097          	auipc	ra,0x0
    8000651a:	d90080e7          	jalr	-624(ra) # 800062a6 <free_desc>
      for(int j = 0; j < i; j++)
    8000651e:	4785                	li	a5,1
    80006520:	0297d163          	bge	a5,s1,80006542 <virtio_disk_rw+0xbc>
        free_desc(idx[j]);
    80006524:	f9442503          	lw	a0,-108(s0)
    80006528:	00000097          	auipc	ra,0x0
    8000652c:	d7e080e7          	jalr	-642(ra) # 800062a6 <free_desc>
      for(int j = 0; j < i; j++)
    80006530:	4789                	li	a5,2
    80006532:	0097d863          	bge	a5,s1,80006542 <virtio_disk_rw+0xbc>
        free_desc(idx[j]);
    80006536:	f9842503          	lw	a0,-104(s0)
    8000653a:	00000097          	auipc	ra,0x0
    8000653e:	d6c080e7          	jalr	-660(ra) # 800062a6 <free_desc>
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80006542:	00023597          	auipc	a1,0x23
    80006546:	be658593          	addi	a1,a1,-1050 # 80029128 <disk+0x2128>
    8000654a:	00023517          	auipc	a0,0x23
    8000654e:	ace50513          	addi	a0,a0,-1330 # 80029018 <disk+0x2018>
    80006552:	ffffc097          	auipc	ra,0xffffc
    80006556:	0a2080e7          	jalr	162(ra) # 800025f4 <sleep>
  for(int i = 0; i < 3; i++){
    8000655a:	f9040713          	addi	a4,s0,-112
    8000655e:	84ce                	mv	s1,s3
    80006560:	bf41                	j	800064f0 <virtio_disk_rw+0x6a>
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];

  if(write)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
    80006562:	20058713          	addi	a4,a1,512
    80006566:	00471693          	slli	a3,a4,0x4
    8000656a:	00021717          	auipc	a4,0x21
    8000656e:	a9670713          	addi	a4,a4,-1386 # 80027000 <disk>
    80006572:	9736                	add	a4,a4,a3
    80006574:	4685                	li	a3,1
    80006576:	0ad72423          	sw	a3,168(a4)
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    8000657a:	20058713          	addi	a4,a1,512
    8000657e:	00471693          	slli	a3,a4,0x4
    80006582:	00021717          	auipc	a4,0x21
    80006586:	a7e70713          	addi	a4,a4,-1410 # 80027000 <disk>
    8000658a:	9736                	add	a4,a4,a3
    8000658c:	0a072623          	sw	zero,172(a4)
  buf0->sector = sector;
    80006590:	0b973823          	sd	s9,176(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80006594:	7679                	lui	a2,0xffffe
    80006596:	963e                	add	a2,a2,a5
    80006598:	00023697          	auipc	a3,0x23
    8000659c:	a6868693          	addi	a3,a3,-1432 # 80029000 <disk+0x2000>
    800065a0:	6298                	ld	a4,0(a3)
    800065a2:	9732                	add	a4,a4,a2
    800065a4:	e308                	sd	a0,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    800065a6:	6298                	ld	a4,0(a3)
    800065a8:	9732                	add	a4,a4,a2
    800065aa:	4541                	li	a0,16
    800065ac:	c708                	sw	a0,8(a4)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800065ae:	6298                	ld	a4,0(a3)
    800065b0:	9732                	add	a4,a4,a2
    800065b2:	4505                	li	a0,1
    800065b4:	00a71623          	sh	a0,12(a4)
  disk.desc[idx[0]].next = idx[1];
    800065b8:	f9442703          	lw	a4,-108(s0)
    800065bc:	6288                	ld	a0,0(a3)
    800065be:	962a                	add	a2,a2,a0
    800065c0:	00e61723          	sh	a4,14(a2) # ffffffffffffe00e <end+0xffffffff7ffd2fe6>

  disk.desc[idx[1]].addr = (uint64) b->data;
    800065c4:	0712                	slli	a4,a4,0x4
    800065c6:	6290                	ld	a2,0(a3)
    800065c8:	963a                	add	a2,a2,a4
    800065ca:	05890513          	addi	a0,s2,88
    800065ce:	e208                	sd	a0,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    800065d0:	6294                	ld	a3,0(a3)
    800065d2:	96ba                	add	a3,a3,a4
    800065d4:	40000613          	li	a2,1024
    800065d8:	c690                	sw	a2,8(a3)
  if(write)
    800065da:	140d0063          	beqz	s10,8000671a <virtio_disk_rw+0x294>
    disk.desc[idx[1]].flags = 0; // device reads b->data
    800065de:	00023697          	auipc	a3,0x23
    800065e2:	a226b683          	ld	a3,-1502(a3) # 80029000 <disk+0x2000>
    800065e6:	96ba                	add	a3,a3,a4
    800065e8:	00069623          	sh	zero,12(a3)
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    800065ec:	00021817          	auipc	a6,0x21
    800065f0:	a1480813          	addi	a6,a6,-1516 # 80027000 <disk>
    800065f4:	00023517          	auipc	a0,0x23
    800065f8:	a0c50513          	addi	a0,a0,-1524 # 80029000 <disk+0x2000>
    800065fc:	6114                	ld	a3,0(a0)
    800065fe:	96ba                	add	a3,a3,a4
    80006600:	00c6d603          	lhu	a2,12(a3)
    80006604:	00166613          	ori	a2,a2,1
    80006608:	00c69623          	sh	a2,12(a3)
  disk.desc[idx[1]].next = idx[2];
    8000660c:	f9842683          	lw	a3,-104(s0)
    80006610:	6110                	ld	a2,0(a0)
    80006612:	9732                	add	a4,a4,a2
    80006614:	00d71723          	sh	a3,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80006618:	20058613          	addi	a2,a1,512
    8000661c:	0612                	slli	a2,a2,0x4
    8000661e:	9642                	add	a2,a2,a6
    80006620:	577d                	li	a4,-1
    80006622:	02e60823          	sb	a4,48(a2)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80006626:	00469713          	slli	a4,a3,0x4
    8000662a:	6114                	ld	a3,0(a0)
    8000662c:	96ba                	add	a3,a3,a4
    8000662e:	03078793          	addi	a5,a5,48
    80006632:	97c2                	add	a5,a5,a6
    80006634:	e29c                	sd	a5,0(a3)
  disk.desc[idx[2]].len = 1;
    80006636:	611c                	ld	a5,0(a0)
    80006638:	97ba                	add	a5,a5,a4
    8000663a:	4685                	li	a3,1
    8000663c:	c794                	sw	a3,8(a5)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    8000663e:	611c                	ld	a5,0(a0)
    80006640:	97ba                	add	a5,a5,a4
    80006642:	4809                	li	a6,2
    80006644:	01079623          	sh	a6,12(a5)
  disk.desc[idx[2]].next = 0;
    80006648:	611c                	ld	a5,0(a0)
    8000664a:	973e                	add	a4,a4,a5
    8000664c:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80006650:	00d92223          	sw	a3,4(s2)
  disk.info[idx[0]].b = b;
    80006654:	03263423          	sd	s2,40(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80006658:	6518                	ld	a4,8(a0)
    8000665a:	00275783          	lhu	a5,2(a4)
    8000665e:	8b9d                	andi	a5,a5,7
    80006660:	0786                	slli	a5,a5,0x1
    80006662:	97ba                	add	a5,a5,a4
    80006664:	00b79223          	sh	a1,4(a5)

  __sync_synchronize();
    80006668:	0ff0000f          	fence

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    8000666c:	6518                	ld	a4,8(a0)
    8000666e:	00275783          	lhu	a5,2(a4)
    80006672:	2785                	addiw	a5,a5,1
    80006674:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80006678:	0ff0000f          	fence

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    8000667c:	100017b7          	lui	a5,0x10001
    80006680:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    80006684:	00492703          	lw	a4,4(s2)
    80006688:	4785                	li	a5,1
    8000668a:	02f71163          	bne	a4,a5,800066ac <virtio_disk_rw+0x226>
    sleep(b, &disk.vdisk_lock);
    8000668e:	00023997          	auipc	s3,0x23
    80006692:	a9a98993          	addi	s3,s3,-1382 # 80029128 <disk+0x2128>
  while(b->disk == 1) {
    80006696:	4485                	li	s1,1
    sleep(b, &disk.vdisk_lock);
    80006698:	85ce                	mv	a1,s3
    8000669a:	854a                	mv	a0,s2
    8000669c:	ffffc097          	auipc	ra,0xffffc
    800066a0:	f58080e7          	jalr	-168(ra) # 800025f4 <sleep>
  while(b->disk == 1) {
    800066a4:	00492783          	lw	a5,4(s2)
    800066a8:	fe9788e3          	beq	a5,s1,80006698 <virtio_disk_rw+0x212>
  }

  disk.info[idx[0]].b = 0;
    800066ac:	f9042903          	lw	s2,-112(s0)
    800066b0:	20090793          	addi	a5,s2,512
    800066b4:	00479713          	slli	a4,a5,0x4
    800066b8:	00021797          	auipc	a5,0x21
    800066bc:	94878793          	addi	a5,a5,-1720 # 80027000 <disk>
    800066c0:	97ba                	add	a5,a5,a4
    800066c2:	0207b423          	sd	zero,40(a5)
    int flag = disk.desc[i].flags;
    800066c6:	00023997          	auipc	s3,0x23
    800066ca:	93a98993          	addi	s3,s3,-1734 # 80029000 <disk+0x2000>
    800066ce:	00491713          	slli	a4,s2,0x4
    800066d2:	0009b783          	ld	a5,0(s3)
    800066d6:	97ba                	add	a5,a5,a4
    800066d8:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    800066dc:	854a                	mv	a0,s2
    800066de:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    800066e2:	00000097          	auipc	ra,0x0
    800066e6:	bc4080e7          	jalr	-1084(ra) # 800062a6 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    800066ea:	8885                	andi	s1,s1,1
    800066ec:	f0ed                	bnez	s1,800066ce <virtio_disk_rw+0x248>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    800066ee:	00023517          	auipc	a0,0x23
    800066f2:	a3a50513          	addi	a0,a0,-1478 # 80029128 <disk+0x2128>
    800066f6:	ffffa097          	auipc	ra,0xffffa
    800066fa:	776080e7          	jalr	1910(ra) # 80000e6c <release>
}
    800066fe:	70a6                	ld	ra,104(sp)
    80006700:	7406                	ld	s0,96(sp)
    80006702:	64e6                	ld	s1,88(sp)
    80006704:	6946                	ld	s2,80(sp)
    80006706:	69a6                	ld	s3,72(sp)
    80006708:	6a06                	ld	s4,64(sp)
    8000670a:	7ae2                	ld	s5,56(sp)
    8000670c:	7b42                	ld	s6,48(sp)
    8000670e:	7ba2                	ld	s7,40(sp)
    80006710:	7c02                	ld	s8,32(sp)
    80006712:	6ce2                	ld	s9,24(sp)
    80006714:	6d42                	ld	s10,16(sp)
    80006716:	6165                	addi	sp,sp,112
    80006718:	8082                	ret
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
    8000671a:	00023697          	auipc	a3,0x23
    8000671e:	8e66b683          	ld	a3,-1818(a3) # 80029000 <disk+0x2000>
    80006722:	96ba                	add	a3,a3,a4
    80006724:	4609                	li	a2,2
    80006726:	00c69623          	sh	a2,12(a3)
    8000672a:	b5c9                	j	800065ec <virtio_disk_rw+0x166>
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    8000672c:	f9042583          	lw	a1,-112(s0)
    80006730:	20058793          	addi	a5,a1,512
    80006734:	0792                	slli	a5,a5,0x4
    80006736:	00021517          	auipc	a0,0x21
    8000673a:	97250513          	addi	a0,a0,-1678 # 800270a8 <disk+0xa8>
    8000673e:	953e                	add	a0,a0,a5
  if(write)
    80006740:	e20d11e3          	bnez	s10,80006562 <virtio_disk_rw+0xdc>
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
    80006744:	20058713          	addi	a4,a1,512
    80006748:	00471693          	slli	a3,a4,0x4
    8000674c:	00021717          	auipc	a4,0x21
    80006750:	8b470713          	addi	a4,a4,-1868 # 80027000 <disk>
    80006754:	9736                	add	a4,a4,a3
    80006756:	0a072423          	sw	zero,168(a4)
    8000675a:	b505                	j	8000657a <virtio_disk_rw+0xf4>

000000008000675c <virtio_disk_intr>:

void
virtio_disk_intr()
{
    8000675c:	1101                	addi	sp,sp,-32
    8000675e:	ec06                	sd	ra,24(sp)
    80006760:	e822                	sd	s0,16(sp)
    80006762:	e426                	sd	s1,8(sp)
    80006764:	e04a                	sd	s2,0(sp)
    80006766:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80006768:	00023517          	auipc	a0,0x23
    8000676c:	9c050513          	addi	a0,a0,-1600 # 80029128 <disk+0x2128>
    80006770:	ffffa097          	auipc	ra,0xffffa
    80006774:	62c080e7          	jalr	1580(ra) # 80000d9c <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80006778:	10001737          	lui	a4,0x10001
    8000677c:	533c                	lw	a5,96(a4)
    8000677e:	8b8d                	andi	a5,a5,3
    80006780:	d37c                	sw	a5,100(a4)

  __sync_synchronize();
    80006782:	0ff0000f          	fence

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80006786:	00023797          	auipc	a5,0x23
    8000678a:	87a78793          	addi	a5,a5,-1926 # 80029000 <disk+0x2000>
    8000678e:	6b94                	ld	a3,16(a5)
    80006790:	0207d703          	lhu	a4,32(a5)
    80006794:	0026d783          	lhu	a5,2(a3)
    80006798:	06f70163          	beq	a4,a5,800067fa <virtio_disk_intr+0x9e>
    __sync_synchronize();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    8000679c:	00021917          	auipc	s2,0x21
    800067a0:	86490913          	addi	s2,s2,-1948 # 80027000 <disk>
    800067a4:	00023497          	auipc	s1,0x23
    800067a8:	85c48493          	addi	s1,s1,-1956 # 80029000 <disk+0x2000>
    __sync_synchronize();
    800067ac:	0ff0000f          	fence
    int id = disk.used->ring[disk.used_idx % NUM].id;
    800067b0:	6898                	ld	a4,16(s1)
    800067b2:	0204d783          	lhu	a5,32(s1)
    800067b6:	8b9d                	andi	a5,a5,7
    800067b8:	078e                	slli	a5,a5,0x3
    800067ba:	97ba                	add	a5,a5,a4
    800067bc:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    800067be:	20078713          	addi	a4,a5,512
    800067c2:	0712                	slli	a4,a4,0x4
    800067c4:	974a                	add	a4,a4,s2
    800067c6:	03074703          	lbu	a4,48(a4) # 10001030 <_entry-0x6fffefd0>
    800067ca:	e731                	bnez	a4,80006816 <virtio_disk_intr+0xba>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    800067cc:	20078793          	addi	a5,a5,512
    800067d0:	0792                	slli	a5,a5,0x4
    800067d2:	97ca                	add	a5,a5,s2
    800067d4:	7788                	ld	a0,40(a5)
    b->disk = 0;   // disk is done with buf
    800067d6:	00052223          	sw	zero,4(a0)
    wakeup(b);
    800067da:	ffffc097          	auipc	ra,0xffffc
    800067de:	fa0080e7          	jalr	-96(ra) # 8000277a <wakeup>

    disk.used_idx += 1;
    800067e2:	0204d783          	lhu	a5,32(s1)
    800067e6:	2785                	addiw	a5,a5,1
    800067e8:	17c2                	slli	a5,a5,0x30
    800067ea:	93c1                	srli	a5,a5,0x30
    800067ec:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    800067f0:	6898                	ld	a4,16(s1)
    800067f2:	00275703          	lhu	a4,2(a4)
    800067f6:	faf71be3          	bne	a4,a5,800067ac <virtio_disk_intr+0x50>
  }

  release(&disk.vdisk_lock);
    800067fa:	00023517          	auipc	a0,0x23
    800067fe:	92e50513          	addi	a0,a0,-1746 # 80029128 <disk+0x2128>
    80006802:	ffffa097          	auipc	ra,0xffffa
    80006806:	66a080e7          	jalr	1642(ra) # 80000e6c <release>
}
    8000680a:	60e2                	ld	ra,24(sp)
    8000680c:	6442                	ld	s0,16(sp)
    8000680e:	64a2                	ld	s1,8(sp)
    80006810:	6902                	ld	s2,0(sp)
    80006812:	6105                	addi	sp,sp,32
    80006814:	8082                	ret
      panic("virtio_disk_intr status");
    80006816:	00002517          	auipc	a0,0x2
    8000681a:	08a50513          	addi	a0,a0,138 # 800088a0 <syscalls+0x3d8>
    8000681e:	ffffa097          	auipc	ra,0xffffa
    80006822:	d32080e7          	jalr	-718(ra) # 80000550 <panic>

0000000080006826 <statswrite>:
int statscopyin(char*, int);
int statslock(char*, int);
  
int
statswrite(int user_src, uint64 src, int n)
{
    80006826:	1141                	addi	sp,sp,-16
    80006828:	e422                	sd	s0,8(sp)
    8000682a:	0800                	addi	s0,sp,16
  return -1;
}
    8000682c:	557d                	li	a0,-1
    8000682e:	6422                	ld	s0,8(sp)
    80006830:	0141                	addi	sp,sp,16
    80006832:	8082                	ret

0000000080006834 <statsread>:

int
statsread(int user_dst, uint64 dst, int n)
{
    80006834:	7179                	addi	sp,sp,-48
    80006836:	f406                	sd	ra,40(sp)
    80006838:	f022                	sd	s0,32(sp)
    8000683a:	ec26                	sd	s1,24(sp)
    8000683c:	e84a                	sd	s2,16(sp)
    8000683e:	e44e                	sd	s3,8(sp)
    80006840:	e052                	sd	s4,0(sp)
    80006842:	1800                	addi	s0,sp,48
    80006844:	892a                	mv	s2,a0
    80006846:	89ae                	mv	s3,a1
    80006848:	84b2                	mv	s1,a2
  int m;

  acquire(&stats.lock);
    8000684a:	00023517          	auipc	a0,0x23
    8000684e:	7b650513          	addi	a0,a0,1974 # 8002a000 <stats>
    80006852:	ffffa097          	auipc	ra,0xffffa
    80006856:	54a080e7          	jalr	1354(ra) # 80000d9c <acquire>

  if(stats.sz == 0) {
    8000685a:	00024797          	auipc	a5,0x24
    8000685e:	7c67a783          	lw	a5,1990(a5) # 8002b020 <stats+0x1020>
    80006862:	cbb5                	beqz	a5,800068d6 <statsread+0xa2>
#endif
#ifdef LAB_LOCK
    stats.sz = statslock(stats.buf, BUFSZ);
#endif
  }
  m = stats.sz - stats.off;
    80006864:	00024797          	auipc	a5,0x24
    80006868:	79c78793          	addi	a5,a5,1948 # 8002b000 <stats+0x1000>
    8000686c:	53d8                	lw	a4,36(a5)
    8000686e:	539c                	lw	a5,32(a5)
    80006870:	9f99                	subw	a5,a5,a4
    80006872:	0007869b          	sext.w	a3,a5

  if (m > 0) {
    80006876:	06d05e63          	blez	a3,800068f2 <statsread+0xbe>
    if(m > n)
    8000687a:	8a3e                	mv	s4,a5
    8000687c:	00d4d363          	bge	s1,a3,80006882 <statsread+0x4e>
    80006880:	8a26                	mv	s4,s1
    80006882:	000a049b          	sext.w	s1,s4
      m  = n;
    if(either_copyout(user_dst, dst, stats.buf+stats.off, m) != -1) {
    80006886:	86a6                	mv	a3,s1
    80006888:	00023617          	auipc	a2,0x23
    8000688c:	79860613          	addi	a2,a2,1944 # 8002a020 <stats+0x20>
    80006890:	963a                	add	a2,a2,a4
    80006892:	85ce                	mv	a1,s3
    80006894:	854a                	mv	a0,s2
    80006896:	ffffc097          	auipc	ra,0xffffc
    8000689a:	fc0080e7          	jalr	-64(ra) # 80002856 <either_copyout>
    8000689e:	57fd                	li	a5,-1
    800068a0:	00f50a63          	beq	a0,a5,800068b4 <statsread+0x80>
      stats.off += m;
    800068a4:	00024717          	auipc	a4,0x24
    800068a8:	75c70713          	addi	a4,a4,1884 # 8002b000 <stats+0x1000>
    800068ac:	535c                	lw	a5,36(a4)
    800068ae:	014787bb          	addw	a5,a5,s4
    800068b2:	d35c                	sw	a5,36(a4)
  } else {
    m = -1;
    stats.sz = 0;
    stats.off = 0;
  }
  release(&stats.lock);
    800068b4:	00023517          	auipc	a0,0x23
    800068b8:	74c50513          	addi	a0,a0,1868 # 8002a000 <stats>
    800068bc:	ffffa097          	auipc	ra,0xffffa
    800068c0:	5b0080e7          	jalr	1456(ra) # 80000e6c <release>
  return m;
}
    800068c4:	8526                	mv	a0,s1
    800068c6:	70a2                	ld	ra,40(sp)
    800068c8:	7402                	ld	s0,32(sp)
    800068ca:	64e2                	ld	s1,24(sp)
    800068cc:	6942                	ld	s2,16(sp)
    800068ce:	69a2                	ld	s3,8(sp)
    800068d0:	6a02                	ld	s4,0(sp)
    800068d2:	6145                	addi	sp,sp,48
    800068d4:	8082                	ret
    stats.sz = statslock(stats.buf, BUFSZ);
    800068d6:	6585                	lui	a1,0x1
    800068d8:	00023517          	auipc	a0,0x23
    800068dc:	74850513          	addi	a0,a0,1864 # 8002a020 <stats+0x20>
    800068e0:	ffffa097          	auipc	ra,0xffffa
    800068e4:	6e6080e7          	jalr	1766(ra) # 80000fc6 <statslock>
    800068e8:	00024797          	auipc	a5,0x24
    800068ec:	72a7ac23          	sw	a0,1848(a5) # 8002b020 <stats+0x1020>
    800068f0:	bf95                	j	80006864 <statsread+0x30>
    stats.sz = 0;
    800068f2:	00024797          	auipc	a5,0x24
    800068f6:	70e78793          	addi	a5,a5,1806 # 8002b000 <stats+0x1000>
    800068fa:	0207a023          	sw	zero,32(a5)
    stats.off = 0;
    800068fe:	0207a223          	sw	zero,36(a5)
    m = -1;
    80006902:	54fd                	li	s1,-1
    80006904:	bf45                	j	800068b4 <statsread+0x80>

0000000080006906 <statsinit>:

void
statsinit(void)
{
    80006906:	1141                	addi	sp,sp,-16
    80006908:	e406                	sd	ra,8(sp)
    8000690a:	e022                	sd	s0,0(sp)
    8000690c:	0800                	addi	s0,sp,16
  initlock(&stats.lock, "stats");
    8000690e:	00002597          	auipc	a1,0x2
    80006912:	faa58593          	addi	a1,a1,-86 # 800088b8 <syscalls+0x3f0>
    80006916:	00023517          	auipc	a0,0x23
    8000691a:	6ea50513          	addi	a0,a0,1770 # 8002a000 <stats>
    8000691e:	ffffa097          	auipc	ra,0xffffa
    80006922:	5fa080e7          	jalr	1530(ra) # 80000f18 <initlock>

  devsw[STATS].read = statsread;
    80006926:	0001f797          	auipc	a5,0x1f
    8000692a:	5fa78793          	addi	a5,a5,1530 # 80025f20 <devsw>
    8000692e:	00000717          	auipc	a4,0x0
    80006932:	f0670713          	addi	a4,a4,-250 # 80006834 <statsread>
    80006936:	f398                	sd	a4,32(a5)
  devsw[STATS].write = statswrite;
    80006938:	00000717          	auipc	a4,0x0
    8000693c:	eee70713          	addi	a4,a4,-274 # 80006826 <statswrite>
    80006940:	f798                	sd	a4,40(a5)
}
    80006942:	60a2                	ld	ra,8(sp)
    80006944:	6402                	ld	s0,0(sp)
    80006946:	0141                	addi	sp,sp,16
    80006948:	8082                	ret

000000008000694a <sprintint>:
  return 1;
}

static int
sprintint(char *s, int xx, int base, int sign)
{
    8000694a:	1101                	addi	sp,sp,-32
    8000694c:	ec22                	sd	s0,24(sp)
    8000694e:	1000                	addi	s0,sp,32
    80006950:	882a                	mv	a6,a0
  char buf[16];
  int i, n;
  uint x;

  if(sign && (sign = xx < 0))
    80006952:	c299                	beqz	a3,80006958 <sprintint+0xe>
    80006954:	0805c163          	bltz	a1,800069d6 <sprintint+0x8c>
    x = -xx;
  else
    x = xx;
    80006958:	2581                	sext.w	a1,a1
    8000695a:	4301                	li	t1,0

  i = 0;
    8000695c:	fe040713          	addi	a4,s0,-32
    80006960:	4501                	li	a0,0
  do {
    buf[i++] = digits[x % base];
    80006962:	2601                	sext.w	a2,a2
    80006964:	00002697          	auipc	a3,0x2
    80006968:	f5c68693          	addi	a3,a3,-164 # 800088c0 <digits>
    8000696c:	88aa                	mv	a7,a0
    8000696e:	2505                	addiw	a0,a0,1
    80006970:	02c5f7bb          	remuw	a5,a1,a2
    80006974:	1782                	slli	a5,a5,0x20
    80006976:	9381                	srli	a5,a5,0x20
    80006978:	97b6                	add	a5,a5,a3
    8000697a:	0007c783          	lbu	a5,0(a5)
    8000697e:	00f70023          	sb	a5,0(a4)
  } while((x /= base) != 0);
    80006982:	0005879b          	sext.w	a5,a1
    80006986:	02c5d5bb          	divuw	a1,a1,a2
    8000698a:	0705                	addi	a4,a4,1
    8000698c:	fec7f0e3          	bgeu	a5,a2,8000696c <sprintint+0x22>

  if(sign)
    80006990:	00030b63          	beqz	t1,800069a6 <sprintint+0x5c>
    buf[i++] = '-';
    80006994:	ff040793          	addi	a5,s0,-16
    80006998:	97aa                	add	a5,a5,a0
    8000699a:	02d00713          	li	a4,45
    8000699e:	fee78823          	sb	a4,-16(a5)
    800069a2:	0028851b          	addiw	a0,a7,2

  n = 0;
  while(--i >= 0)
    800069a6:	02a05c63          	blez	a0,800069de <sprintint+0x94>
    800069aa:	fe040793          	addi	a5,s0,-32
    800069ae:	00a78733          	add	a4,a5,a0
    800069b2:	87c2                	mv	a5,a6
    800069b4:	0805                	addi	a6,a6,1
    800069b6:	fff5061b          	addiw	a2,a0,-1
    800069ba:	1602                	slli	a2,a2,0x20
    800069bc:	9201                	srli	a2,a2,0x20
    800069be:	9642                	add	a2,a2,a6
  *s = c;
    800069c0:	fff74683          	lbu	a3,-1(a4)
    800069c4:	00d78023          	sb	a3,0(a5)
  while(--i >= 0)
    800069c8:	177d                	addi	a4,a4,-1
    800069ca:	0785                	addi	a5,a5,1
    800069cc:	fec79ae3          	bne	a5,a2,800069c0 <sprintint+0x76>
    n += sputc(s+n, buf[i]);
  return n;
}
    800069d0:	6462                	ld	s0,24(sp)
    800069d2:	6105                	addi	sp,sp,32
    800069d4:	8082                	ret
    x = -xx;
    800069d6:	40b005bb          	negw	a1,a1
  if(sign && (sign = xx < 0))
    800069da:	4305                	li	t1,1
    x = -xx;
    800069dc:	b741                	j	8000695c <sprintint+0x12>
  while(--i >= 0)
    800069de:	4501                	li	a0,0
    800069e0:	bfc5                	j	800069d0 <sprintint+0x86>

00000000800069e2 <snprintf>:

int
snprintf(char *buf, int sz, char *fmt, ...)
{
    800069e2:	7171                	addi	sp,sp,-176
    800069e4:	fc86                	sd	ra,120(sp)
    800069e6:	f8a2                	sd	s0,112(sp)
    800069e8:	f4a6                	sd	s1,104(sp)
    800069ea:	f0ca                	sd	s2,96(sp)
    800069ec:	ecce                	sd	s3,88(sp)
    800069ee:	e8d2                	sd	s4,80(sp)
    800069f0:	e4d6                	sd	s5,72(sp)
    800069f2:	e0da                	sd	s6,64(sp)
    800069f4:	fc5e                	sd	s7,56(sp)
    800069f6:	f862                	sd	s8,48(sp)
    800069f8:	f466                	sd	s9,40(sp)
    800069fa:	f06a                	sd	s10,32(sp)
    800069fc:	ec6e                	sd	s11,24(sp)
    800069fe:	0100                	addi	s0,sp,128
    80006a00:	e414                	sd	a3,8(s0)
    80006a02:	e818                	sd	a4,16(s0)
    80006a04:	ec1c                	sd	a5,24(s0)
    80006a06:	03043023          	sd	a6,32(s0)
    80006a0a:	03143423          	sd	a7,40(s0)
  va_list ap;
  int i, c;
  int off = 0;
  char *s;

  if (fmt == 0)
    80006a0e:	ca0d                	beqz	a2,80006a40 <snprintf+0x5e>
    80006a10:	8baa                	mv	s7,a0
    80006a12:	89ae                	mv	s3,a1
    80006a14:	8a32                	mv	s4,a2
    panic("null fmt");

  va_start(ap, fmt);
    80006a16:	00840793          	addi	a5,s0,8
    80006a1a:	f8f43423          	sd	a5,-120(s0)
  int off = 0;
    80006a1e:	4481                	li	s1,0
  for(i = 0; off < sz && (c = fmt[i] & 0xff) != 0; i++){
    80006a20:	4901                	li	s2,0
    80006a22:	02b05763          	blez	a1,80006a50 <snprintf+0x6e>
    if(c != '%'){
    80006a26:	02500a93          	li	s5,37
      continue;
    }
    c = fmt[++i] & 0xff;
    if(c == 0)
      break;
    switch(c){
    80006a2a:	07300b13          	li	s6,115
      off += sprintint(buf+off, va_arg(ap, int), 16, 1);
      break;
    case 's':
      if((s = va_arg(ap, char*)) == 0)
        s = "(null)";
      for(; *s && off < sz; s++)
    80006a2e:	02800d93          	li	s11,40
  *s = c;
    80006a32:	02500d13          	li	s10,37
    switch(c){
    80006a36:	07800c93          	li	s9,120
    80006a3a:	06400c13          	li	s8,100
    80006a3e:	a01d                	j	80006a64 <snprintf+0x82>
    panic("null fmt");
    80006a40:	00001517          	auipc	a0,0x1
    80006a44:	5e850513          	addi	a0,a0,1512 # 80008028 <etext+0x28>
    80006a48:	ffffa097          	auipc	ra,0xffffa
    80006a4c:	b08080e7          	jalr	-1272(ra) # 80000550 <panic>
  int off = 0;
    80006a50:	4481                	li	s1,0
    80006a52:	a86d                	j	80006b0c <snprintf+0x12a>
  *s = c;
    80006a54:	009b8733          	add	a4,s7,s1
    80006a58:	00f70023          	sb	a5,0(a4)
      off += sputc(buf+off, c);
    80006a5c:	2485                	addiw	s1,s1,1
  for(i = 0; off < sz && (c = fmt[i] & 0xff) != 0; i++){
    80006a5e:	2905                	addiw	s2,s2,1
    80006a60:	0b34d663          	bge	s1,s3,80006b0c <snprintf+0x12a>
    80006a64:	012a07b3          	add	a5,s4,s2
    80006a68:	0007c783          	lbu	a5,0(a5)
    80006a6c:	0007871b          	sext.w	a4,a5
    80006a70:	cfd1                	beqz	a5,80006b0c <snprintf+0x12a>
    if(c != '%'){
    80006a72:	ff5711e3          	bne	a4,s5,80006a54 <snprintf+0x72>
    c = fmt[++i] & 0xff;
    80006a76:	2905                	addiw	s2,s2,1
    80006a78:	012a07b3          	add	a5,s4,s2
    80006a7c:	0007c783          	lbu	a5,0(a5)
    if(c == 0)
    80006a80:	c7d1                	beqz	a5,80006b0c <snprintf+0x12a>
    switch(c){
    80006a82:	05678c63          	beq	a5,s6,80006ada <snprintf+0xf8>
    80006a86:	02fb6763          	bltu	s6,a5,80006ab4 <snprintf+0xd2>
    80006a8a:	0b578763          	beq	a5,s5,80006b38 <snprintf+0x156>
    80006a8e:	0b879b63          	bne	a5,s8,80006b44 <snprintf+0x162>
      off += sprintint(buf+off, va_arg(ap, int), 10, 1);
    80006a92:	f8843783          	ld	a5,-120(s0)
    80006a96:	00878713          	addi	a4,a5,8
    80006a9a:	f8e43423          	sd	a4,-120(s0)
    80006a9e:	4685                	li	a3,1
    80006aa0:	4629                	li	a2,10
    80006aa2:	438c                	lw	a1,0(a5)
    80006aa4:	009b8533          	add	a0,s7,s1
    80006aa8:	00000097          	auipc	ra,0x0
    80006aac:	ea2080e7          	jalr	-350(ra) # 8000694a <sprintint>
    80006ab0:	9ca9                	addw	s1,s1,a0
      break;
    80006ab2:	b775                	j	80006a5e <snprintf+0x7c>
    switch(c){
    80006ab4:	09979863          	bne	a5,s9,80006b44 <snprintf+0x162>
      off += sprintint(buf+off, va_arg(ap, int), 16, 1);
    80006ab8:	f8843783          	ld	a5,-120(s0)
    80006abc:	00878713          	addi	a4,a5,8
    80006ac0:	f8e43423          	sd	a4,-120(s0)
    80006ac4:	4685                	li	a3,1
    80006ac6:	4641                	li	a2,16
    80006ac8:	438c                	lw	a1,0(a5)
    80006aca:	009b8533          	add	a0,s7,s1
    80006ace:	00000097          	auipc	ra,0x0
    80006ad2:	e7c080e7          	jalr	-388(ra) # 8000694a <sprintint>
    80006ad6:	9ca9                	addw	s1,s1,a0
      break;
    80006ad8:	b759                	j	80006a5e <snprintf+0x7c>
      if((s = va_arg(ap, char*)) == 0)
    80006ada:	f8843783          	ld	a5,-120(s0)
    80006ade:	00878713          	addi	a4,a5,8
    80006ae2:	f8e43423          	sd	a4,-120(s0)
    80006ae6:	639c                	ld	a5,0(a5)
    80006ae8:	c3b1                	beqz	a5,80006b2c <snprintf+0x14a>
      for(; *s && off < sz; s++)
    80006aea:	0007c703          	lbu	a4,0(a5)
    80006aee:	db25                	beqz	a4,80006a5e <snprintf+0x7c>
    80006af0:	0134de63          	bge	s1,s3,80006b0c <snprintf+0x12a>
    80006af4:	009b86b3          	add	a3,s7,s1
  *s = c;
    80006af8:	00e68023          	sb	a4,0(a3)
        off += sputc(buf+off, *s);
    80006afc:	2485                	addiw	s1,s1,1
      for(; *s && off < sz; s++)
    80006afe:	0785                	addi	a5,a5,1
    80006b00:	0007c703          	lbu	a4,0(a5)
    80006b04:	df29                	beqz	a4,80006a5e <snprintf+0x7c>
    80006b06:	0685                	addi	a3,a3,1
    80006b08:	fe9998e3          	bne	s3,s1,80006af8 <snprintf+0x116>
      off += sputc(buf+off, c);
      break;
    }
  }
  return off;
}
    80006b0c:	8526                	mv	a0,s1
    80006b0e:	70e6                	ld	ra,120(sp)
    80006b10:	7446                	ld	s0,112(sp)
    80006b12:	74a6                	ld	s1,104(sp)
    80006b14:	7906                	ld	s2,96(sp)
    80006b16:	69e6                	ld	s3,88(sp)
    80006b18:	6a46                	ld	s4,80(sp)
    80006b1a:	6aa6                	ld	s5,72(sp)
    80006b1c:	6b06                	ld	s6,64(sp)
    80006b1e:	7be2                	ld	s7,56(sp)
    80006b20:	7c42                	ld	s8,48(sp)
    80006b22:	7ca2                	ld	s9,40(sp)
    80006b24:	7d02                	ld	s10,32(sp)
    80006b26:	6de2                	ld	s11,24(sp)
    80006b28:	614d                	addi	sp,sp,176
    80006b2a:	8082                	ret
        s = "(null)";
    80006b2c:	00001797          	auipc	a5,0x1
    80006b30:	4f478793          	addi	a5,a5,1268 # 80008020 <etext+0x20>
      for(; *s && off < sz; s++)
    80006b34:	876e                	mv	a4,s11
    80006b36:	bf6d                	j	80006af0 <snprintf+0x10e>
  *s = c;
    80006b38:	009b87b3          	add	a5,s7,s1
    80006b3c:	01a78023          	sb	s10,0(a5)
      off += sputc(buf+off, '%');
    80006b40:	2485                	addiw	s1,s1,1
      break;
    80006b42:	bf31                	j	80006a5e <snprintf+0x7c>
  *s = c;
    80006b44:	009b8733          	add	a4,s7,s1
    80006b48:	01a70023          	sb	s10,0(a4)
      off += sputc(buf+off, c);
    80006b4c:	0014871b          	addiw	a4,s1,1
  *s = c;
    80006b50:	975e                	add	a4,a4,s7
    80006b52:	00f70023          	sb	a5,0(a4)
      off += sputc(buf+off, c);
    80006b56:	2489                	addiw	s1,s1,2
      break;
    80006b58:	b719                	j	80006a5e <snprintf+0x7c>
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

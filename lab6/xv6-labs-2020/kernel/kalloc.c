// Physical memory allocator, for user processes,
// kernel stacks, page-table pages,
// and pipe buffers. Allocates whole 4096-byte pages.

#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "riscv.h"
#include "defs.h"

void freerange(void *pa_start, void *pa_end);

extern char end[]; // first address after kernel.
                   // defined by kernel.ld.
// get cnt Array index
#define PA2IDX(p) (((uint64)(p)) / PGSIZE)

struct {
  struct spinlock lock; // spinlock to ensure concurrency safety
  int refCnt[PHYSTOP / PGSIZE]; // page ref cnt array
} pageRef;

struct run {
  struct run *next;
};

struct {
  struct spinlock lock;
  struct run *freelist;
} kmem;

void
kinit()
{
  initlock(&kmem.lock, "kmem");
  initlock(&pageRef.lock, "pageRef"); // initialize the lock for pageRef
  freerange(end, (void*)PHYSTOP);
}

void
freerange(void *pa_start, void *pa_end)
{
  char *p;
  p = (char*)PGROUNDUP((uint64)pa_start);
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    kfree(p);
}

// Free the page of physical memory pointed at by v,
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    panic("kfree");

  acquire(&pageRef.lock); // acquire the lock for pageRef

  // not referred now
  if(--pageRef.refCnt[PA2IDX(pa)] <= 0) {
    memset(pa, 1, PGSIZE);    // fill with junk
    r = (struct run*)pa;

    acquire(&kmem.lock);
    r->next = kmem.freelist;
    kmem.freelist = r;
    release(&kmem.lock);    
  }
  release(&pageRef.lock);
}


// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
  struct run *r;

  acquire(&kmem.lock);
  r = kmem.freelist;
  if(r)
    kmem.freelist = r->next;
  release(&kmem.lock);

  if(r){
    memset((char*)r, 5, PGSIZE); // fill with junk
    pageRef.refCnt[PA2IDX(r)] = 1;
    }
  return (void*)r;
}
// if clone is needed
void *kTry_pgclone(void *pa) {
    acquire(&pageRef.lock);

    // if it only belongs to me
    if(pageRef.refCnt[PA2IDX(pa)] <= 1) {
        release(&pageRef.lock);
        return pa;
    }

    // apply for a new page
    uint64 newpa = (uint64)kalloc();

    if(newpa == 0) {
        release(&pageRef.lock);
        return 0;
    }

    // copy old data to new one
    memmove((void*)newpa, (void*)pa, PGSIZE);

    // refCnt of old page dec
    pageRef.refCnt[PA2IDX(pa)]--;

    release(&pageRef.lock);
    return (void*)newpa;
}

// inc the refCnt
void kparef_inc(void *pa) {
    acquire(&pageRef.lock);
    pageRef.refCnt[PA2IDX(pa)]++;
    release(&pageRef.lock);
}


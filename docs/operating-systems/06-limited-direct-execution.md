## Terminology
- User mode: code that runs in user mode is restricted in what it can do
- Kernel mode: OS runs in kernel mode, code can do what it likes including privileged instructions such as issuing I/O requests
- Kernel: refers to the core part of OS software, the code that runs in kernel mode with full privileges (contains trap/interrupt handlers, system call implementations, process management)
- Kernel stack: a small, protected call stack that the OS kernel uses when executing in kernel mode—such as during system calls, traps, exceptions, or context switches—kept separate from a program's user-space stack
  - typically 8KB to 16KB per thread
  - they are per process, each process has its own kernel stack that we may push and pop off of
- PCB: Process Control Block
  - contains all metadata needed to run the OS to run a process, such as PID, state, page table, saved kernel context 
  - During context switch, during the trap part the process’s USER registers are saved to kernel stack
  - During the context switch part between process A and B, the processes’s KERNEL registers are to PCB.
  - Why do we need both PCB and kernel stack, why cant we have one data structure for everything (user register, kernel registers) for a process?
    - We could store both sets of registers in one structure, but we'd still need a stack: the kernel stack is where kernel code for that process runs (function calls, local variables)
    - we need a stack because: eg. when the timer interrupt fires while process A is running, A's kernel stack holds the trap frame (A's user registers), then a frame for the timer interrupt handler, then a frame for the scheduler, all of which stay there while B runs and get popped once A is switched back in.
- Trap (as described in OSTEP):
  - any event that stops user code and forces the CPU in kernel mode (eg. system call, interrupts, exceptions)
  - when trap is executed, OS must save caller’s registers to return correctly
  - when finished, OS executes return-from-trap instruction
- Trap table:
  - the general category for any kernel routine that catches a transition from user mode into kernel mode
  - trap table is a lookup table initialized by the kernel at boot time, keyed by system-call identifiers and value is the memory address of trap handler
    -eg. On **Linux x86-64**, executing `syscall` with **`1` in `rax`** triggers the kernel's trap entry (`entry_SYSCALL_64`), which saves your user registers, looks up index `1` in `sys_call_table` to run `ksys_write(fd, buf, count)`, writes the byte count back into `rax`, and returns control to your program.
- System call: specific type of trap that requests privileged OS services (eg. brk, mmap which are called during malloc, write which is called during std::cout) 
  - Each system call has a system call number that is saved to CPU register when switching from user
- Procedure call: executes code entirely inside your program's own **user-mode** address space (eg. ```foo()```)
  - many C Api’s look like systems calls (eg. open()), and wrap the system call in a trap instruction and other various things including putting arguments in well-known locations, putting system call number in well-known location (eg. stack/register)
    - often hard-coded in assembly 

## The goal: virtualize the CPU in a way in which
1. user-mode processes do not have access to privileged instructions
2. the OS can regain control of the CPU between different processes 
## 
The first problem is addressed by allowing the CPU to have two different modes: user-mode and kernel-mode. 

The second problem is addressed in two ways: 
- Cooperative approach
  - OS wait for a system call/illegal operation (such as exit())
    - if the process gets stuck in infinite loop, must reboot system
- Non-cooperative approach
  - Thus, we use a non-cooperative approach since we don't want to reboot the system in case of uncooperative programs
  - The OS uses a timer interrupt: timer device is programmed to raise interrupt every some milliseconds and halts the process and the interrupt handler runs (ISR/Interrupt service routine)
  - OS starts timer during boot sequence.
  - The hardware must save the context (registers) of the currently running program when an interrupt occurs (or generally on any trap into the OS, including system calls) so it can be resumed later
    -  If the OS decides to switch processes (decision made in part by CPU scheduler), it performs a context switch: saves the current process's registers and restores the next one's
      -  Aside: how does the scheduler decide whether to switch programs or continue running current one?
        -  1. Check if currently running task can resume
         - 2. Evaluate scheduling policy.
         - 3. Weight the switch cost
           4. Dispatch or return 
      -  Aside 2: This is an example of separating low-level mechanisms from high-level policies: high-level policies (such as CPU scheduling policies) decide *which* process runs, and low-level mechanisms (such as the context switch) carry out *how* the switch happens
    - What happens during a context switch from process A to B
    1. Trap into kernel: timer interrupt (or system call) causes the CPU to switch to kernel mode; hardware saves A's **user** registers onto A's kernel stack and jumps to the trap handler
    2. Scheduler picks next process: inside kernel, scheduler updates Process A’s status and selects process B from the ready queue
    3. Save and restore kernel context:
       - runs a context switch routine
       - pushes Process A's remaining **kernel-mode** cpu registers (stack pointer, program counter, callee-saved registers) into Process A's PCB
       - loads process A’s kernel-mode cpu registers from its PCB, cpu is now running on process B’s kernel stack 
    4. Switch to virtual memory: update MMU base register to point to process B’s page table
    5. Return to user mode: pop’s process B’s user registers from kernel stack and executes a return-from-trap instruction
    - user registers saved to kernel stack through hardware, kernel registers saved to PCB through software 
How can we handle interrupts occurring in the middle of handling an interrupt?
- disable interrupts during interrupt handling
- add new interrupt to a queue

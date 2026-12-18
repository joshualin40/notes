## Terminology
- User mode: code that runs in user mode is restricted in what it can do
- Kernel mode: OS runs in kernel mode, code can do what it likes including privileged instructions such as issuing I/O requests
- Trap (as described in OSTEP):
  - any event that stops user code and forces the CPU in kernel mode
  - when trap is executed, OS must save caller’s registers to return correctly
  - when finished, OS executes return-from-trap instruction
- Trap table:
  - the general category for any kernel routine that catches a transition from user mode into kernel mode
  - trap table is a lookup table initialized by the kernel at boot time, it maps *event/vector numbers*(interrupts, exceptions, and traps) to handler addresses—not individual trap instructions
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
    -  If the OS decides to switch processes, it performs a context switch: saves the current process's registers and restores the next one's


What happens when a CPU switches from user to kernel mode and vice versa? 

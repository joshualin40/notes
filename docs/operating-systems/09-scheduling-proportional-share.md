## Terminology
Proportional Share Scheduler
- Type of scheduler where each job obtains a certain percentage of CPU time (eg. lottery)

## Ticket Mechanisms 
- ticket currency: OS can convert per-user tickets to global currency
- ticket transfer: processes can hand off tickets to other processes
  - client process sends a message to a server asking it to do some work on the client’s behalf
- ticket inflation: process can inflate its own dedicated tickets
  - can be applied in an environment where a group of processes trust one another

## Determinism
* stride scheduling: each process has a **stride**, which is a large constant divided by its number of tickets (more tickets = smaller stride)
    * each time a process runs for a time slice, we add its stride to its **pass** value, which represents its progress
    * the scheduler always runs the process with the lowest pass]
* stride vs lottery: lottery has no global state, so new processes are easy to add (just update total tickets)
  * in stride, pass measures progress relative to other processes, so there's no obvious starting value for a new process
  * eg. if its pass is set to 0, it will monopolize the CPU until it catches up to the others
* 
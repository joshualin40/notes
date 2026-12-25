## Microprocessor architecture
- cache: small, fast memories that hold popular data
- temporal locality: when data is accessed, it is likely to be accessed again in the future
- spatial locality: when data location x is accessed, items near x are also likely to be accessed
- cache coherence: with multiple processors each with their own cache, it is possible that a processor fetches a value from main memory, stores a value in its cache, modifies it, and after another processor loads the value from main memory without the first processor having updated the value
  - bus snooping: each cache pays attention memory updates by observing the physical bus that connects them to main memory. when a value in its cache has been modified, the cpu notices and update or invalidates the cached value
## cache affinity:
  - since processes hold state in their caches, it is best to resume execution of a process in the same cpu core. different cpu core means reloading the state every time it runs
## Single-Queue Scheduling
- reuse the framework for single-processor scheduling
- problem 1: scalability
  - requires locking for synchronization
    - can greatly reduce performance due to increased overhead
- problem 2: cache affinity
  - jobs can end up bouncing around different processors which decrease performance because it must load the process’s state for each time slice
    - ![[operating-systems/2026-12-23_19-56-10.png]]
    - most SQMS schedulers have an affinity mechanism to encourage a process to continue running on the same cpu
## Multi-Queue Scheduling
- each processor has its own queue, with its own scheduling policy
- more scalable: more processors means more queues
  - lock and cache contention isn’t an issue
  - inherently provides cache affinity
- issue: load imbalance
  - if some processes on a core are shorter than others, then:
      - a process can receive much more cpu time than others
      - a processor can be left idle
- solution: migration, which is moving jobs around
  - work stealing: source queue looks at target queue, and if the target queue is notably more busy than source, it will steal job(s) to help load balance
    - tradeoff between frequency of checking other queue, and maintaining balanced loads between processors
    
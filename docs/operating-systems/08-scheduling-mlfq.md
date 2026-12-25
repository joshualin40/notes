https://medium.com/@d24dce158/cpu-scheduling-in-modern-systems-beyond-round-robin-770375631d26## 
## Terminology
Allotment

Time-slice/Quantum 

Timer interrupt interval 

interval <= time-slice <= allotment 

Multi-level feedback Queue (MLFQ) addresses two problems: 
1.  Optimize turnaround time
2.  Minimize response time

- multiple queues corresponding to different priority levels
- MFLQ varies the priority of a job based on its observed behaviour
  - learns about its behaviour as it runs, uses history of job to predict future behaviour
- Rule 1: If Priority(A) > Priority(B), A runs (B doesn’t).
- Rule 2: If Priority(A) = Priority(B), A & B run in RR.


## Attempt 1:
Rules: 
- Rule 3: When a job enters the system, it is placed at the highest priority (the topmost queue).
- Rule 4a: If a job uses up an entire time slice while running, its priority is reduced (i.e., it moves down one queue).
• Rule 4b: If a job gives up the CPU before the time slice is up, it stays at the same priority level.

Problems with current MLFQ:
- if shorter jobs keep on coming, the bottom priority jobs will never get done: starvation
- user can “trick” the scheduler into making job stay at high priority
  - eg. repeatedly doing I/O to some useless file to stay at high priority
- job’s behaviour can change over time 
## Attempt 2: Priority boost
- Rule 5: After some time period S, we move all jobs in the system to the topmost queue
- difficult to set S correctly
![[operating-systems/2026-12-23_14-16-18.png]]
## Attempt 3: Better accounting
- Rule 4: Once a job uses up its time allotment at a given level (regardless of how many times it has given up the CPU), its priority is reduced (i.e., it moves down one queue).
  - CPU time is summed across all bursts at that level (I/O doesn't reset it), and the job is demoted once the sum reaches the allotment
## Tuning the MLFQ
- time slices can vary across different levels of the MLFQ
  - high priority: short slices (interactive jobs, so switch quickly for responsiveness)
  * low priority: long slices (CPU-bound jobs, so fewer switches to amortize the overhead)
- different schedulers calculate parameters differently
  - Solaris MLFQ allows user configuration through a table
  - FreeBSD uses a formula to calculate the current priority level of a job

# Terminology
Scheduling policy:  the high-level rules the OS scheduler uses to 
decide which ready process runs next and for how long

Workload: the set of running processes

Turnaround time: a scheduling metric defined as: 
- Tturnaround =  Tcompletion − Tarrival
- a performance metric, as opposed to a fairness metric


## FIFO Scheduling
- best for jobs with similar lengths
- inefficient if we have one very long job, as that job grossly increases the average turnaround time for all jobs
  - the convoy effect: a number of relatively-short potential consumers of a resource get queued behind a heavyweight resource consumer
- eg. if we have Job A: 100 secs, Job 2: 10 seconds Job 3: 10 seconds and A is first, the average turnaround time is:
    - (100 + 110 + 120) / 3 = 110 secs
## Shortest Job First
- can reduce time drastically compared to the FIFO scheduling
- eg. from previous example:
    - (10 + 20 + 120) / 3 = 50 secs. much less than 110
- if we relax the assumption that all jobs arrive at the same time, then:
    - one long job will never get done if shorter jobs keep arriving
    - a long job that arrives first blocks shorter jobs that arrive just after it, since SJF is non-preemptive (convoy problem)
    - preemptive: scheduling can forcibly pause running task and hand the processor to another task
    - eg, if job A goes first, then we’re back to the FIFO scheduling order:
        - (100 + 110 + 120) / 3 = 110 secs
## Shortest Time to Completion 
- this is a preemptive scheduling mechanism, can preempt a process than continue it at a later time 
- as a new job enters the system, the scheduler determines which remaining jobs has the least time left and run that one.
- if job A is first and Job B and C are sent when A is running, then
- ![[operating-systems/2026-12-18_18-12-55.png]]
## Response time: 
- time in between the job arrival and when it is first run
- calculated as Tresponse = Tfirstrun− Tarrival
- STCF and other related methods are good for turnaround time but bad for **response time** (time from arrival to first run): if three jobs of equal length arrive at the same time, B has to wait for all of A to finish, and C has to wait for all of A and B, before they're first run
- important for processes that require user interaction
## Round Robin
- runs job for time slices, where each time slice is a multiple of the timer interrupt period
- good for response time. using RR scheduling, three jobs of length 5 seconds will have 0, 1, and 2 second turn around times
- **Context switch overhead:** time slices should be long enough to amortize switching cost, but short enough to stay responsive
  - Aside: amortization: measuring the worst-case time complexity over many operations, but doesn’t assume random inputs.
    - Eg. `push_back()` for `std::vector` is amortized O(1): starting from empty, any N push\_backs cost O(N) total, since capacity grows geometrically and the O(n) reallocations are rare
    - amortized analysis is helpful when the **cost per operation is uneven**, and looking only at the worst single operation would overstate the total
    - Difference between average/amortized:
      -  **average:** expected cost over random inputs
      -  **amortized:** worst-case total cost of N operations / N, starting from an "empty" data structure
-  bad for turnaround time
-  Generally, fair policies (eg. RR) perform poorly on turnaround time
  - recall: fairness means the CPU is evenly divided among processes, even over a short time period
- I/O requests add decisions for the scheduler, as the process that issued the I/O is blocked and not using the CPU
  - While it's blocked, the scheduler can run another process (overlap), giving better CPU utilization
  - When the I/O completes, an interrupt is raised and the OS moves the process from blocked to ready. The scheduler then decides whether to run it right away or continue the current process
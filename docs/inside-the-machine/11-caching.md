## Caching basics
- Consumer-producer model: CPU consumes data provided by RAM and hard disks
- CPU’s have improved at a faster rate than memory: consumption is much faster than production
  - Aside: what is a CPU clock cycle?
    - indicator of processor speed: basic unit of time between two pulses of processors internal clock signal
    - what happens during a clock cycle:
      - CPU’s stateful elements (eg, flip-flop/registers) latch their inputs on an active clock edge, signals propagate through combinatorial logic (adders, multiplexers, decoders) to prepare the next state

## L1 Cache
- made of the fastest and most expensive type of static RAM (SRAM)
  - high cost per bit: each SRAM memory cell is made up of four to six transistors (compared to the one-transistor-per-cell configuration of DRAM)
    - Aside: SRAM vs DRAM?
      - a microscopic electronic switch that opens or closes electrical paths to store, read, or write binary data (0s and 1s)
      - more transistors per bit (like SRAM vs. DRAM) makes RAM faster
- Sits on same silicon as the processor in modern CPUs
  - Advantage: extremely fast access
  - Disadvantage: main memory is just as far away from processor as L1 cache, cache misses will take a while to retrieve memory
![[inside-the-machine/2026-12-23_22-42-12.png]]
## L2 Cache
- the solution to the disadvantage of L1 cache is to add more cache, but L1 cache is expensive. we don’t want to add more L1 cache at the point where its cost outweighs the speed benefits.
- processors have an L2 cache that sit between L1 and main memory (P4, G4E)
- L1 subsets L2: L2 has all of L1
- cache hierarchy: from lower caches all the way up to registers
  - data in one level is usually mirrored in all levels below
## What happens when CPU executes load instruction? 
- requests from L1, if not found it is propagated to L2, L3, and then main memory
- if not in main memory, it is _paged_ from hard disk
- when found in main memory, then it is copied along with its neighbouring bytes in a cache line into L2 and L1
  - when it is requested again, we have a cache hit as it will already be in L1
## Cache Misses
- compulsory miss: desired data was never in the cache and therefore must be paged in for the first time in a program’s execution
  - compulsory as it generally cannot be avoided
- conflict miss: two or more memory addresses map to the same cache set, forcing evictions even if other parts of cache are empty 

## Locality of Reference: 
- Spatial locality: if CPU needs an item from memory, it is likely to need its neighbours next
  - Spatial Locality of Data: 
    - eg. during media consumption, if we access 1:00 of a song/video, we will likely need 1:01, 1:02, etc.
    - eg. business applications like word processors, opened files are stored in contiguous memory, and can be brought into cache in batches by CPU
  - Spatial Locality of Code:
      - in applications, segments of code for one action have good spatial locality, while segments for neighboring actions may not
      - large instruction caches are needed for business applications to store most frequently used code that corresponds to freq. used actions 
      - L1 cache is split into I-cache (instruction) and D-cache
- Temporal locality: if an item was accessed once, it is likely to be accessed again in the future
  - small loops that iterate through large datasets have code temporal locality of code, such as a photoshop filter
  - large datasets give poor temporal locality of data, as a streaming a song is generally not repeated many times
    - filling up cache with data that wont be used again is called _polluting_ the cache, something media applications are guilty of
      - working set: code and/or data that the CPU uses and reuses over a period of time in order to complete a task
    - performance benefit of cache depends on the working set and num of cpu operations to complete task
- temporal locality implies spatial locality:
  - when data is reused, it collets into clumps in the cache but neighbouring clumps around an item are not necessarily repeatedly used
- applications may access code and data in different ways, and can have poor locality of code while having strong locality of data
  - inspired the divide of cache into D-cache and I-cache
## Cache Organization: Blocks and Block Frames
- when data item is requested, _critical word_ is fetched along with its neighbouring bytes, the cache line
- cache block: basic unit of cache organization
![[inside-the-machine/2026-12-24_20-55-28.png]]
- cache placement policy: which RAM blocks can be placed in which cache block frames
  - eg. (FIFO, LRU, LFU, MRU)
## Tag RAM 
- CPU needs to determine the following when requesting block from RAM:
    - if needed block is already in cache (determines miss/hit)
    - location of block in cache (if hit)
    - location of critical word in block (if hit)
- tag: per block frame, contains information about the block currently stored in the frame, helps cpu determine the above info
  - stored in tag RAM, special type of RAM, fast RAM: SRAM 
  - can add unwanted access latency to the cache
## Fully Associative Mapping
- any RAM block can be stored in any available block frame
- requires checking tag of all block frames, searching through thousands of frames can add latency
  - latency increases with larger cache
## Direct Mapping
- each block frame can cache only a certain subset of the blocks in main memory
![[inside-the-machine/2026-12-25_10-51-07.png]]
- eg. above, every 8th RAM block can be placed into a cache block frame
  - advantage: greatly reduces the number of tags to be checked for each frame
  - disadvantage: if our working contains multiple blocks that can only be stored in the same frame, CPU must continually swap them in and out as it works on different parts of the set
    - other block frames can remained unused
    - this is referred to as _collision_ (cpu would like to store multiple blocks but can only be stored in one frame)
      - misses that result from this are called conflict misses
## -Way Set Associative Mapping
### Four-Way
- we would like the benefits of direct mapping without wasting cache space from collisions: restrict the caching of main memory blocks to a subset of the available cache frames
- four-way set associative mapping
![[inside-the-machine/2026-12-25_11-06-43.png]]
- any red block can go to any red block frame, vice versa 
- still reduces the amount of tags to be checked (4 per fetch) while reducing collisions
  - collision only happens when set is full and we are looking for another block that maps to set
- n-way associative mapping means a set has n block frames
  - low access latency: will only have to search through n frames per fetch
  - relative search efficiency scales with cache size (as n/cache size) decreases
### Two-Way
- we can increase num. sets by decreasing blocks/set (4 vs 2)
- vs direct-mapped
  - reduces num of potential collisions
  - doubles num of tags for each fetch (2 vs 1)
  - may/may not increase cache’s overall latency to the point that decreases conflict miss rate is worth it
- vs. four-way
  - less tags searched for each fetch, but higher collision rate (and thus miss rate)
- Generally, between direct, Two-Way, Four-Way, and N-way, there is a trade-off between the latency of associativity (size of N) and decrease in conflict miss rate
  - 2 <= N <= 8 is optimal for most
## Replacement/Eviction Policies and Block Sizes
- replacement policy: dictates which of the blocks currently in cache will be replaced by any new block that gets fetched in
- FIFO, LIFO, random don’t consider temporal locality
- we would like to evict the one that will not be used again for longest
  - guess: LRU (least recently used)
    - checking can add latency, so pseudo-LRU algorithm is often used
    - increase block dirtiness over time
  - capacity miss: miss that results when block containing needed data was evicted due to lack of capacity
### Block Sizes
- intuitively, bigger block sizes -> better spatial locality
  - however, if cache size is constant, num. blocks in cache decreases
    - fewer blocks means collisions, and thus misses are more likely
    - less likely that block CPU needs will be in cache
- smaller block sizes lead to less cache pollution and fine-grained control of the cache
- large block sizes eat up memory bus bandwidth when fetched
## Write Policies: Write-Through vs Write-Back
- the following section explains stores in single-processor systems with just L1
- when data received by CPU is modified, must be written back out to main memory: two ways to handle:
1. immediately update all copies of modified data in each level of the cache hierarchy.
- called write-through. can greatly increase memory traffic 
2. write-back policy
- changes propagate down when cache blocks are evicted. data updated in L1 will not be reflected in L2 until the block is evicted from L1 
# 2. Commodity Hardware Today 
- scaling is most often horizontally than vertically
  - more economical to use smaller, connected commodity computers instead of a few really large and fast systems
- Computers have a chipset with two parts 


## 2.1 Ram Types
- where are there both static ram (SRAM) and dynamic RAM (DRAM) in the same machine?
  - SRAM is much faster, but more costly
### 2.1.1 Static RAM  ![[2026-12-25_16-13-29.png]]
- one cell of SRAM -> 6 transistors
- maintaining state of cell requires constant power
- cell state is available for reading almost immediately once word access line WL is raised
  - WL: horizontal control wire that selects an entire row of memory cells at once so data can be read/written to them 
- cell state is stable
### 2.1.2 Dynamic RAM 
- much simpler than static RAM
  ![[2026-12-25_16-18-29.png]]
- consists of one transistor and one capacitor
- DRAM cells must be constantly refreshed due to “leakage”, which happens because reading a cell discharges the capacitor, and so it only takes a short time for the capacity to dissipate
### 2.1.3 DRAM Access
- memory location is selected based on virtual address, processor translates this into physical address and then the memory controller selects the RAM chip corresponding to that address

- offset bits -> determine the specific byte within a cache line.
- tag bits -> indicate which specific memory block is currently sitting inside a cache line 
- index bits -> choose which set to look in
# 3. CPU Caches
- CPU frequency has increased a lot. it is possible for RAM to increase as well, but would magnitudes more expensive
- a solution is to dedicate a certain area of address space of processor to SRAM, and the rest DRAM
  - impractical: requires per-process bookkeeping, poor portability across CPUs, and synchronization overhead 
- thus, SRAM is not under OS/user, but rather it is a resource administered by processors
- temporal and spatial locality is the basis of why CPU caches exist
- size of SRAM used for caches: generally 1/1000th of main memory
- constraint: limited size of cache
  - thus we need strategies to determine what should and should not be in the cache at a given time (eg. prefetching, admission, eviction)
![[2026-12-25_18-33-41.png]]
- CPU is not directly connected to main memory, so generally, loads and stores must go through caches
- von Neumann architecture: doesn’t separate code and data at all
  - modified Harvard (modern CPUs): L2, L3 and RAM behave like von Neumann machine while L1 splits into instruction and data cache
![[2026-12-25_18-37-23.png]]
- modern architecture:
  - Apple M-Series put a System Level Cache next to memory controller
- core vs thread:
  - separate cores have separate copies of (almost) all hardware resources
    - on most mainstream CPUs, all cores on the same die share one L3 pool (die: small flat rectangle of silicon that holds actual etched transistors and circuits of a chip)
## 3.2 Cache Operation at High Level
- By default all data read or written by the CPU cores is stored in the cache (except for a few exceptions which we don’t worry about)
- if CPU needs a data word, first caches are searched.
  - each cache entry is tagged using the address (virtual/physical depending on cache implementation) of the data word in the main memory
  - note the address stored is just the tag part, not the full memory address
  - a request to write/read to address can search caches for tag
  ![[2026-12-25_18-47-01.png]]
- tag bits tell apart multiple memory blocks within one set
  - not unique to all cache lines, but unique within a set
- set index: tells us which set a block can be in
  - middle bits of the memory address
- offset: to find exact byte within the cache line
- Additional memory is needed to store the tags -> tag RAM: fast SRAM directory
- dirty: signifying that a cache line has been modified without writing it back to main memory
  - stored in the cache controller's metadata/tag SRAM
- loading into cache often requires eviction:
  - for exclusive caches (not subsetting each other): 
    - can push from L1->L2, L2->L3, L3->main memory, each eviction getting increasingly expensive
    - L3 eviction never invalidates L1
    - loading a new cache line only has to touch L1
  - for inclusive caches
    - if clean, we can stop at L1/L2. much faster
    - if enough L2 cache, the price of more memory storing same thing outweighs speed increase from L1 evictions
    - L3 eviction can force back-invalidation up to L1 and L2
  - CPUs may manage caches however they like (eg. proactively write dirty cache lines back to main memory)
  - cache coherency (SMP systems):
    - CPU caches must expose a consistent view of memory
    - cores don't read each other's caches directly; they observe writes and invalidate matching local lines
  - sophisticated cache implementations allow dirty cache lines to transfer between processors bypassing main memory
  - cache coherency protocols:
    - a dirty cache line is not present in any other processor’s cache
    - clean copies of the same cache line can reside in arbitrarily many caches
  - **CPU instruction pipeline:** Stages that decode, prepare, and execute instructions in parallel.
    * Starts loads once the address is known, hiding latency if data arrives before a dependent instruction needs it (often L1d; L2 on deeper pipelines).
    * Cannot fully hide latency when memory units are busy or the address depends on an unfinished instruction.
    * Measured table numbers are larger than what a program usually feels because of pipeline hiding.
    * Queues writes in a **store buffer** instead of waiting, keeping the illusion via **store-to-load forwarding** straight to matching younger loads.
      * store buffer: around 50 to 104 pending store entries
    ## 3.3 CPU Cache Implementation Details
    - every cell in huge main memory potentially has to be cached
    ### 3.3.31 Associativity
    - Fully associative cache: any block frame can hold any cache line
    ![[2026-12-25_19-59-11.png]]
- 
![[2026-12-25_20-08-23.png]]
- page 18
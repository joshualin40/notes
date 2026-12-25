## Caching basics
- Consumer-producer model: CPU consumes data provided by RAM and hard disks
- CPU’s have improved at a faster rate than memory: consumption is much faster than production
  - Aside: what is a CPU clock cycle?

## L1 Cache
- made of the fastest and most expensive type of static RAM (SRAM)
  - high cost per bit: each SRAM memory cell is made up of four to six transistors (compared to the one-transistor-per-cell configuration of DRAM)
    - Aside: how does that work?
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
- 
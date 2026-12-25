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



- offset bits -> determine the specific byte within a cache line.
- tag bits -> indicate which specific memory block is currently sitting inside a cache line 
- index bits -> choose which set to look in
# 3. CPU Caches
- CPU frequency has increased a lot. it is possible for RAM to increase as well, but would magnitudes more expensive
- 
Modern Computer
- heart is microprocessor/cpu
  - network of gates (transistors) and channels (wires/lines)]
## Calculator Model of Computing
- computer takes stream of instructions (code) and a stream of data as input, and produces stream of results as output
## File-Clerk Model of Computing
-A computer is a device that shuffles numbers around from place to
place, reading, writing, erasing, and rewriting different numbers in
different locations according to a set of inputs [read], a fixed set of rules for processing those inputs [modify], and the prior history of all the inputs that the computer has seen since it was last reset
[write], until a predefined set of criteria are met that cause the
computer to halt.
## The Stored Program Computer
- Storage: area to put our numbers
- Arithmetic Logic Unit: part of the computer that does arithmetic operations
- Bus
  - Data bus: how ALU reads and writes from storage area
  - Instruction bus: how instructions arrive at ALU
![[inside-the-machine/2026-12-25_21-38-22.png]]
- See how instructions flow in through instruction bus, data flows through input bus, and results flow back to the storage device
## Refining the File-clerk model
- When we give ALU _add_ instruction:
  1\. Obtain the two numbers to be added (the input operands) from data storage.
  2\. Add the numbers.
  3\. Place the results back into data storage.
## The Register File
- the amount of storage near CPU is constrained
- most computers have small amounts of storage near CPU, called registers, arrayed in a storage file called a register file
- now we can refine the _add_ instruction:
1. Obtain the two numbers to be added (the input operands) from two source registers.
2. Add the numbers.
3. Place the results back in a destination register. 
## RAM: when registers alone won’t cut it 
- main memory, always some type of random access memory, stores the data set on which the computer operates
- only a small portion of that data set at a time is moved to the registers for easy access
- memory bus: connects processor and RAM, takes a relatively long time to move from main memory and processor
## The File-Clerk Model Revisited and Expanded
- main memory: document storage room on another floor
- registers: filing cabinet
- LSU/cache controller/bus interface unit: secretary that moves data from storage room and gives to clerk (processor)
## An Example: Adding Two Numbers
- To add two numbers stored in main memory, computer must:
1. Load numbers into source registers
2. Add two registers with ALU and store result in destination register
3. Write from destination register back to main memory
# A Closer Look at the code stream: the program
- program: an ordered sequence of instructions, as it does more than tell the ALU what operation to perform
## General Instruction Types
- for a programmer to tell computer to add two numbers, they must write program consisting of load, add, and store instructions
  - arithmetic (add, sub, mul, div)
  - memory access (load, store, etc.)
  - branch instructions (jmp, call, etc.)
## The DLW-1’s Basic Architecture and Arithmetic Instruction Format
- this microprocessor consists of an ALU attached to four registers
### The DLW-1’s Arithmetic Instruction Format
```
instruction source1, source2, destination
```
- four fields. instruction field specifies operation type, two source fields contain operands, destination field specifies where result is to be placed
### The DLW-1’s Memory Instruction Format
- 

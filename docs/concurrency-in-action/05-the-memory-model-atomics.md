## Terminology 
Volatile type qualifier: 

Memory location: 
- the storage occupied by either an object of scalar type that is not a bit-field, or largest contiguous sequence of bit-fields of non zero widths
  - adding a zero-width bit-field in the middle of two data members of a struct forces them to be in different memory locations, preventing data races
  - forces next bit-field to align to the **allocation unit** 

```c++
struct Test { 
  unsigned a : 1; 
  long long : 0; // Aligns to alignof(long long) 
  unsigned b : 1; 
};
```
- above, the zero-width bit field forces b to start at a multiple of sizeof(long long), which is 8 bytes in most implementations. 

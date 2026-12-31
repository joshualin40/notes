https://www.youtube.com/watch?v=QyrL4AgfXMY

What is auto?
- keyword used for type deduction in C++

Benefits of using auto over typenames?
- forces explicit initialization. prevents junk such as int x;
- more concise if typename is long. same for return type
- with templated function, auto return type allows return type to depend on parameter types ([] operator is different for vector<int> vs. vector<bool>)

Can auto deduce undesired types? 
- stripping references and top-level cv qualifiers
- deducing proxy types instead of underlying type when [] into a vector<bool> (the flip side of previous question)
- as of C++17, auto deducing a braced initializer list using an equals sign is a std::initializer_list, but unknowing users may think it is an int 

How big is a char in C++?
- one byte, must be one byte as standard defines a “byte” as the size of a char
- signed-ness is implementation defined
  - how to check?
    - use <type_traits> and std::is_same_v;
      - actually you can’t, the vid made a mistake. can’t check against uint8_t / int8_t because char, signed char, and unsigned char are three distinct types in C++
      - use std::is_signed_v<char> 
https://godbolt.org/z/7v8cWarM7

Difference between vector and array? 
- array’s size must be known at compile time, storage is on the stack
- vector is dynamically resizable and it’s storage for items is on the heap

Can compiler deduce the size of a array?
```c++
std::array a = {1, 2, 3}; // compiler deduces size of 3 through CTAD
```
- CTAD is all or nothing, in terms of template arguments

What is a trailing return type and when might it be useful? 
- return type comes after the parameter list
  - useful when return type depends on the parameters
```c++
auto max(T a, U b) -> 
```





```c++
void foo(const char*); 
void foo(short); 

foo(0); // both are standard conversions in the conversions category, so the call is ambiguous, compiler error
```
- not a numeric promotion
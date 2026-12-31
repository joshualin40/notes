closure type: 
- unique, unnamed, non-union, non-aggregate class type that compiler generates for a lambda expression

issues from initializations: 
  - int x; // junk
  - typename std::iterator_traits<It>::value_type currValue = *b; // long type name
  - cannot explicitly declare a closure, because only known to compiler
  - auto forces you to give explicit value.
```c++
int x1; // junk
auto x2; // error
auto x3 = 0; // well-defined, 
```


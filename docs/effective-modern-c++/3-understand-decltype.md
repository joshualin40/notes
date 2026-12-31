Decltype (declared type): C++11 keyword that asks compiler for exact type of entity/expression at compile time 
- preserves top-level const, volatile, references

decltype(auto) -> introduced in C++14

- decltype is useful for when return type of function depends on parameter
  - eg. [] operator in vector<bool> returns a std::vector<bool>::reference, not a reference
```c++
template<typename Container, typename Index> // works, but
auto authAndAccess(Container& c, Index i) -> decltype(c[i]) {
  authenticateUser();
  return c[i];
}
```
- trailing return type (->)
  - return type depends on func parameters
  - since C++14, auto or decltype(auto) without -> tells compiler to deduce return type directly
- in the example, [] generally returns a reference to T, but auto type deduction removes references
  - so something like _authandAccess(d, 5) = 10;_ // doesn’t work, attempts to assign r-value, so must use decltype(auto)
- we can also use delctype(auto) to declare variables

- aside: universal reference is when when deduction applies directly to cv-unqualified `T&&` (or `auto&&`). not r-value reference
  - inside the function, param is treated like l-value unless we do std::forward (which the book does)
    - generally std::forward is not needed as most containers behave the same for l-value and r-value []
C++11: must use -> decltype() if we want to deduce function return type

int x = 0; 
decltype(x) -> int
decltype((x)) -> int& 
  
Remember: 
- “for l-value expressions of type T other than names, decltype always reports a type of T&“ 
- decltype(auto) is useful for deducing return type
- generally it gives the type of a variable, preserving top-level cv/ref


decltype does not evaluate expressions. 
https://getcracked.io/question/1205/i-really-really-hate-decltype
  
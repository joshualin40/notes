https://getcracked.io/question/848/two-typeids
- https://en.cppreference.com/cpp/language/typeid
  - static storage duration, so it lives in data segment
    - more specifically .data.rel.ro because it is immutable but holds internal pointers that dynamic linker must patch at load time 
  - gives example:
```c++
const std::type_info& ti1 = typeid(A);
const std::type_info& ti2 = typeid(A);

assert(&ti1 == &ti2); // not guaranteed
assert(ti1 == ti2); // guaranteed
assert(ti1.hash_code() == ti2.hash\_code()); // guaranteed
assert(std::type_index(ti1) == std::type\_index(ti2)); // guaranteed
```
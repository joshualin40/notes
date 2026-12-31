IDE
- hover your cursor over variable
- but why do we need more?
  - IDE’s use different linters than our actual compilers, which can mismatch in newer 20/23 features such as concepts
Compiler diagnostics
- use the type to get error
- if we want to see type for x; do: 
```c++
template <typename T> 
class TD; // will instantiate error because no definition

TD<decltype(x)> xType; // will cause error that shows us type of x
```
Runtime output:
- `typeid(x).name()` (via `std::type_info::name`) is handy for quick checks, though output format is implementation-defined (mangled on GCC/Clang, readable on MSVC) and requires RTTI
  - The `typeid` operator strips references and top-level `const`/`volatile` (just like passing to a by-value template parameter `template <typename T> void f(T)`)
    - remember: by-value template type deduction strips top-level const and references 
    - Low-level qualifiers stay intact (e.g., `const int*` keeps its `const`)
    - Unlike by-value template deduction, arrays and functions do not decay to pointers
- Boost TypeIndex library
  - designed to succeed!


**Remember**
- Using IDE editor, Compiler Diagnostics and <typeinfo> can be misleading
- Use boost. and understand type deduction well. 
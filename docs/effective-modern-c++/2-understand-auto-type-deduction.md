
- auto type deduction _is_ template type deduction (one exception: braces)
  - const auto& x = 4; is equivalent to
  ```c++
  template <typename T>
  void func(const T& param);
  func(4); // auto plays the role of T, both are int
  ```
- auto&& -> universal reference
- function type and array decay happens in type deduction
```c++
const char name[] = "R. N. Briggs";  // name's type is const char\[13\]
auto arr1 = name; // arr1's type is const char*
auto& arr2 = name; // arr2's type is const char (&)[13]
```

## The std::initializer_list debacle

Remember: as of C++17, `auto` only interprets {} as std::initializer_list with = syntax. Otherwise, it's the type of the single element within the braces (more than one is an error).
- all elements must be the same type: `auto x = {1, 2.0};` is an error
- in templates, T can't be deduced as std::initializer\_list from {} directly, unless the param is written as `std::initializer_list<T>` (then T is the element type)
- `auto` in a function return type or lambda parameter follows template rules, so {} is an error

```c++
template<typename T> void f(T param);
f({1, 2, 3});                      // error

auto make() { return {1, 2, 3}; }  // error
```
- only difference between auto and template type deduction: auto variables can deduce from {}, templates can't (= -> std::initializer_list, direct -> underlying type)

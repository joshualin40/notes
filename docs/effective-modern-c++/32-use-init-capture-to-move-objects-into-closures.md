# Item 32: Use init capture to move objects into closures

Unlike C++11, C++14 lets you move objects into closures:

```cpp
auto func = [pw = std::move(pw)]
            { return pw->isValidated() && pw->isArchived(); };
```

## What "closure class" means

When you write a lambda expression, the compiler generates an unnamed class type (the closure type) and instantiates an object of it (the closure). Captured variables become private data members of that class, and the lambda body becomes its `operator()`.

## std::bind

`std::bind` creates a new callable by fixing parameters, reordering parameters, or binding member functions.

```cpp
using namespace std::placeholders;

int add(int a, int b) { return a + b; }

auto add_ten = std::bind(add, 10, _1);
auto res = add_ten(5); // 15
```

## Notes

- Think of lambda captures as the member variables of the closure class.
- The closure class's `operator()` is `const` by default, so the data members are `const` inside the lambda body.
- To emulate a const vs. `mutable` `operator()`, make the inner lambda's reference parameter const or non-const (`const T&` vs. `T&`).

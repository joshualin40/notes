# Item 31: Avoid default capture modes

## Terms

- **Lambda expression**: syntax for writing an anonymous (unnamed) function in source code.
- **Closure**: the runtime object created by the lambda.
- **Closure class**: the class a closure is instantiated from.

There can be many closures of one closure type, all from a single lambda.

## Default by-reference capture

If a closure outlives a variable it captured by reference, that reference dangles. So avoid default capture modes, and capture the variables you need explicitly.

## Default by-value capture and `this`

Captures apply only to non-static local variables visible in the scope where the lambda is created. Non-static member variables can't be captured.

So what happens with a lambda in a member function that uses default by-value capture?

```cpp
// Widget has a private member: int divisor
void Widget::addFilter() const
{
    filters.emplace_back(
        [=](int value) { return value % divisor == 0; }
    );
}
```

It captures Widget's `this` pointer, not `divisor`. When the Widget is destroyed, `filters` holds a closure with a dangling pointer.

Solution: make a local copy of the data member you want to capture.

> Any member variable used in a lambda (declared in a member function) that uses default by-value capture is captured through the `this` pointer; no copy is made.

## Statics

Default by-value capture doesn't mean everything in the lambda body is shielded from outside changes. Statics are visible inside the lambda, aren't copied, and can be modified outside it.

## TL;DR

Capture the variables you need explicitly, or risk dangling references/pointers and unexpected behaviour.

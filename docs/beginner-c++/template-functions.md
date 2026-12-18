# Template functions

## Overload resolution

With normal function-call syntax, a non-template function is preferred over a function template. The template wins when the non-template would need a conversion and the template can match exactly.

## Function signature vs. template function signature

- A **function signature** is the name, the number/order/types of parameters, and cv/ref qualifiers for member functions, but NOT the return type.
- A **function template signature** includes all of that, plus the template parameter list and the return type.

This means two function templates can differ only in return type, while normal functions can't be overloaded that way.

## SFINAE

When the compiler substitutes template arguments into a function template's signature (return type, parameter types, template parameters) and the result is invalid, that template is silently removed from the overload set instead of causing an error. Overload resolution continues with the remaining candidates.

- SFINAE is commonly done with type traits and `std::enable_if`. Type traits are templates that inspect or transform type properties at compile time, with zero runtime overhead.
- The modern equivalent is **concepts** (C++20).

## 
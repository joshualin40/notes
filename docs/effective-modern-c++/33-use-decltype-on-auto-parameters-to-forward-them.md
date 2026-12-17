# Item 33: Use decltype on auto&& parameters to std::forward them

**Generic lambdas**: lambdas that use `auto` in their parameter specifications.

- Their closure class's `operator()` is a template.

- point: many people of used template type deduction without knowing how it works under the hood
- function template:
```c++
template <typename T> 
void f(ParamType param); 

f(expr); // call
```
- compilers use expr to deduce type of T and ParamType
  - often different because ParamType has cv qualifiers, ref qualifiers, etc.
- type deduced for T is dependent on both ParamType and expression

## Case 1: ParamType is a pointer or reference type, but not universal reference.
  1. If expr’s type is a reference, ignore the reference part. 
  2. Then pattern-match expr’s type against ParamType to determine T.
- when we pass const objects to reference parameters, we expect object to remain unmodifiable 
  - at least one const between ParamType and T if expr is const
  - same with pointer

**Remember (Case 1): one const between ParamType and T if expr is const (for `T*`: if what expr points to is const), one \* between ParamType and T if expr is *, ignore expr's ref FOR ALL CASES.**

## Case 2: ParamType is a universal reference.
1. If expr is an lvalue, both T and ParamType are deduced to be lvalue references.
   - Only situation where T is a reference
2. If expr is an rvalue, the “normal” (i.e, Case 1) rules apply.

- why do ```const int cx```; and ```const int& rx```; behave the same way when passed to universal reference?
  - ref’s are ignored

**Remember: due to reference collapsing, an lvalue into a universal reference causes both ParamType and T to be lvalue refs. **

## Case 3: ParamType is neither a pointer nor a reference. 
- ignore CV qualifiers
- only low level const (ie what pointer is pointing to) is preserved. a const pointer’s const will be ignored. 

## Array Arguments (not very important)
- C-cycle arrays decay into a pointer to first element

```c++
void myFunc(int param[]);
void myFunc(int* param); // same thing!
```
- functions can declare parameters that are reference to C-style arrays ```const char (&)[13]```
- generally better to use std::array 

## Function Arguments (also not very important)
- function types can also decay into pointers

## Things To Remember
- EXPR’S REFS ARE ALWAYS IGNORED
- L-value passed to Universal Reference (both ParamType and T are lvalue ref)
- Top-level CV qualifiers stripped in by-value



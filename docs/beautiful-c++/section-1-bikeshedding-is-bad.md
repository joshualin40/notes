Bikeshedding: the habit of spending way too much time debating minor, easy-to-understand details while glossing over big, complex decisions

# 1.1 Write in ISO Standard C++
## History
- First ISO standard was published in 1998; starting with C++11, a new standard is published every 3 years
## Encapsulating Variations
- C++ has no requirement of an OS, file storage, or screen 
- Core logic can be fully portable, but OS/GUI/hardware code cannot—encapsulate platform differences behind interfaces
## Variants in C++ language level and Compiler
- Conforming compilers must diagnose syntax/constraint violations, though flags (e.g., `-fno-exceptions`) and partial support create variants
  - Identifiers with `__` anywhere (or `_` + uppercase letter) are reserved for compiler/library extensions
  - User code and third-party libraries cannot add new declarations to `std` (only allowed specializations for program-defined types)
## Extensions to C++
- Qt adds custom syntax macros (`Q_OBJECT`, `signals`, `slots`, `emit`) processed by `moc` into standard C++
- Language and toolchain extensions may not be portable across compilers or build setups
## Safety in header files
- `#pragma once`
  - NON-STANDARD preprocessor directive that tells the toolchain to include a header at most once per translation unit (a `.cpp` file after preprocessing)
  - its meaning can differ across platforms
  - standard recommends using header guards (#ifndef, #define)
```
#ifndef MATH_UTILS_HPP
#define MATH_UTILS_HPP

int add(int a, int b);

#endif
```
- tells preprocessor to include the code that follows only when a given macro name hasn't been defined yet in the current translation unit
C++ Core Guidelines — SF.8: “Use `#include` guards for all `.h` files.” SF.8: “Use#include guards for all .h files.”
- practically, #pragma once is widely supported across compilers and should be fine to use
  - it is optimized on gcc
## Variations in fundamental types
- Width of arithmetic types (int, char) are not standardized
  - before <cstdint> we had to use typedef, and change only the typedef line across platforms
- prefer using i32 = std::int32_t; over typedef
## Regulatory constraints
- sometimes we cannot use ISO standard C++, eg. in performance-critical and safety-critical sections dynamic allocation can be forbidden as it is non deterministic
## Learning the old ways
- C++ is backwards compatible for the most part
- Plan for the future: assume your code will run for a looong time
## Staying on top of developments to the standard
- resources:
  - IsoCpp.org
  - Conferences (CppCon, ACCU, Meeting C++, Youtube)
  - https://cpplang.slack.com, https://www.includecpp.org


# 1.2. F.51: Where there is a choice, prefer default arguments over overloading
## Intro
- “code should be self-documenting”
- naming is hard as codebases grow
- if you want a function to be called with a different set of parameters, can we express that difference in terms of a default argument?
  - would make API simpler to understand
```
office make_office(float floor_space, int staff, bool two_floors = false); // default argument of false 

office make_office(float floor_space, int staff, std::string const& building_name); 

auto eh_office = make_office(24000.f, 200, "Eagle heights"); 
```
- first overload is called, which is not the behaviour we want
## The subtleties of Overload Resolution
- difficult!
- first chooses an appropriate amount of parameters (more if rest are default arguments, or less and an ellipses parameter)
- must satisfies requires clause, and correct reference binding
  - we rank a set of functions by parameters
    - F1 > F2 -> if implicit conversions for all arguments of F1 are not worse than those of F2, and at least one is better than F2
- compiler prefers standard conversion over user-defined conversion
    - standard conversions (from best to worst)
      - Exact Match (identity, l->rvalue, array->pointer, qualification)
        - lvalue to rvalue conversion: when an l-value is used where a prvalue is expected, the value stored in the object is read, giving a rvalue
```c++
void take(int v); 
int main() { int x =42; take(x); lvalue to rvalue conversion}
```

      - Promotion (integral/floating point) 
        - widening the representation of the type (eg. short to int)
      - Conversion (integral/floating point, floating-integral, pointer, pointer->member, boolean)
        -they may _change_ value, which can reduce precision 
  - user-defined conversion sequence, in this order: 
    1 An optional standard conversion sequence
    2 One user-defined conversion (non-explicit constructor or conversion operator)
        -converts to or from a class type (anything defined w/ class, struct, or union)
    3 An optional second standard conversion sequence

    *  note: a user-defined type is any class or enum type, including classes from the std namespace like std::string
    *  note: an explicit constructor prevents implicit conversions
## The example:
“Function takes both const std::string& and bool, and we pass string literal into it” 
- our desired behaviour is the const std::string& overload, but it is a user-defined conversion sequence (nonexplicit constructor) which is less preferred over standard conversion (boolean)
- it is technically the user’s fault, as adding an ‘s’ suffix would specify that it is a std::string, but our interface should be “easy to use correctly, and hard to use incorrectly”
- can we replace the bool with a better type? eg. enum
  - it is unnecessary and less clear than a simple default argument
## The unambiguous nature of default arguments
- any conversion is immediately apparent on inspection, no ambiguity
- single function:
    - avoids code replication, as overloaded functions can often overlap in functionality
- drawback: once a parameter has a default argument, every parameter after it needs one too, since arguments are matched left to right
- if we must use overloads, don’t mix it with default parameters
## Alternatives to overloading
- create a separate function
- again, overloading is very complicated
## Sometimes you must overload
- eg. for constructors, operators
- don’t mix!
## Summary
- a default argument should be preferred to an overloaded function where possible, mixing is very risky 

Example from Mock interview: 
```c++
void foo(const char*); 
void foo(short); 

foo(0); // both are standard conversions in the conversions category, so the call is ambiguous 
```

# Chapter 1.3. C.45: Don’t define a default constructor that only initializes data members; use in-class member initializers instead
## Why have default constructors anyway? 
- Consider Core Guideline NR.5 “Don’t use two-phase initialization”
  - constructing an object and then calling an initialization function (like init() or open())
  - originally problem: in C, we allocated then initialized object, which is problematic if we do stuff in between (using an object before it is ready for use)
  - in C++, engineers still construct objects and then do stuff after to make it ready
- default constructors avoid two-phase initialization only if the default state is valid and usable; otherwise they cause it
    - if there isn't one, don't write a default constructor; require the arguments instead
## How do you initialize a data member? 
- initialization: memory is reserved, then constructor is invoked
   1. If your class has no constructor, the compiler generates one that default-initializes each member.
  2. What default-initializing does depends on the member's type:
    *   **class type:** its default constructor runs
    *   **built-in type:** nothing happens, so the value is garbage
  - can result in non-deterministic behaviour 
- Desync bug: in a multiplayer game were each player’s machine were required to have identical state, bugs would be caused because user’s had different garbage values for built in types that weren’t initialized: don’t have junk!
- determinism is your ally when debugging, ensure determinism with deterministic construction of all objects and initialize every item of member data
- we can initialize data members in 3 places:
    - body of constructor
      - not optimal, data members are first default-initialized and then assigned
      - compilers can optimize this away, but it shouldn’t be relied on 
    - member list
      - members are constructed directly from our arguments
    - definition of class
      - it is much better, as we don’t have to maintain default constructor when members are added, and less boilerplate bloat
      - cost: changing these values can cause recompilation of other files if they depend on this file
## What happens when two people maintain a class?
- ideally, one person maintains a class
### Hotch-potch of constructors
```c++
class piano
{
public:
    piano()
    : number_of_keys(88)
    , mechanical(true)
    , manufacturer("Yamaha")
    {}
    piano(int number_of_keys_, bool mechanical_,
          std::string manufacturer_ = "Yamaha")
    : number_of_keys(number_of_keys_)
    , mechanical(mechanical_)
    , manufacturer(std::move(manufacturer_))
    {}
    piano(int number_of_keys_) {
        number_of_keys = number_of_keys_;
        mechanical = false;
        manufacturer = "";
    }
private:
    int number_of_keys;
    bool mechanical;
    std::string manufacturer;
};
```
- this is gross, but gets majorly simplified when we use the in-class member initializers:
```c++
class piano
{
public:
    piano() = default;
    piano(int number_of_keys_, bool mechanical_, std::string manufacturer_)
    : number_of_keys(number_of_keys_)
    , mechanical(mechanical_)
    , manufacturer(manufacturer_)
    {}
    piano(int number_of_keys_) {
        number_of_keys = number_of_keys_;
    }
private:
    int number_of_keys = 88;
    bool mechanical = true;
    std::string manufacturer = "Yamaha";
};
```

## Default parameters can confuse matters in overloaded functions
- cognitive distance between default value for a member and it’s declaration
## Summary
- Default constructors should be an active choice. Not all classes have meaningful default values


Q: When should/shouldn’t we have a default constructor? 
-should:when defaults have meaning eg:
```
class Stopwatch {
    double elapsed_seconds = 0.0;
    bool running = false;
};
```

- shouldn’t: when we have a meaningless default, eg:
```c++
class Email {
    std::string recipient = "";
    std::string body = "";
};
```
- it leads to two-phase initialization, since someone has to fill in the real values later
* when a member has no possible default, eg. a reference: here we usually *can't* have one
```c++
```c++
struct Musician {
    Violin& violin;
    std::string name = "Anonymous";

    Musician() = default;
};
```

# Chapter 1.4. C.131: Avoid trivial getters and setters
# Chapter 3: Sharing data between threads

If data is not read-only and several threads modify it, we must take care that everything works out.

- **Invariants**: statements that are always true about a particular data structure.
- **Race condition**: the outcome depends on which thread gets there first, i.e. on the relative ordering of operations on two or more threads.
  - Often hard to find and reproduce, because the window of opportunity is small.
  - Can disappear under a debugger, since the debugger changes the program's timing.

The simplest way to deal with invariants:

> wrap your data structure with a protection mechanism to ensure that only the thread performing a modification can see the intermediate states where the invariants are broken.

(i.e. a mutex, locks)

Another way: redesign the data structure and its invariants so that modifications are a series of indivisible changes. This is **lock-free programming**.

- **Mutual exclusion**: only one thread can access the shared resource / critical section at a time.
- **`lock_guard`**: implements RAII for a mutex; locks on construction and unlocks on destruction.

## lock_guard and CTAD

C++17 has class template argument deduction:

```cpp
std::mutex mu;

void foo()
{
    {
        std::lock_guard<std::mutex> lock(mu);
    }
    {
        std::lock_guard lock2(mu); // equivalent (CTAD deduces std::mutex)
    }
    // note: locking mu twice in the same scope would deadlock (std::mutex is not recursive)
}
```

## Interface design: don't leak protected data

Protecting data with a mutex needs careful interface design. If a protected function returns a pointer or reference to the protected data, the data can be reached without locking the mutex.

```cpp
int protected_int{};
std::mutex mu;

int *f()
{
    std::lock_guard lock(mu);
    ++protected_int;       // protected
    return &protected_int; // now reachable outside the lock
}

void bad()
{
    int *p = f(); // lock released when f returns
    *p = 42;      // unprotected write: races with any other thread calling f()
}
```

Also check that you don't pass these pointers or references into functions you call that aren't under your control.

> Don't pass pointers and references to protected data outside the scope of a lock, whether by returning them from a function, storing them in externally visible memory, or passing them as arguments to user-supplied functions.

## Race conditions inherent in interfaces: a thread-safe stack

```cpp
struct empty_stack : std::exception
{
    const char *what() const noexcept; // overrides std::exception::what()
};

template <typename T>
class threadsafe_stack
{
private:
    std::stack<T> data;
    mutable std::mutex m;

public:
    threadsafe_stack() {}
    threadsafe_stack(const threadsafe_stack &other)
    {
        std::lock_guard lock(other.m);
        data = other.data;
    }
    threadsafe_stack &operator=(const threadsafe_stack &) = delete; // no assignment

    void push(T new_value)
    {
        std::lock_guard lock(m);
        data.push(std::move(new_value));
    }
    std::shared_ptr<T> pop()
    {
        std::lock_guard lock(m);
        if (data.empty())
            throw empty_stack();
        std::shared_ptr<T> const res(std::make_shared<T>(data.top()));
        data.pop();
        return res;
    }
    void pop(T &value)
    {
        std::lock_guard lock{m};
        if (data.empty())
            throw empty_stack();
        value = data.top(); // is this line even needed?
        data.pop();
    }
    bool empty() const
    {
        std::lock_guard lock(m);
        return data.empty();
    }
};
```

## Deadlock

Each of a pair of threads needs to lock both of a pair of mutexes, each holds one, and each waits for the other. Think of two children, one drum and one drumstick.

Common advice is to always lock A before B, but that can backfire:

```cpp
struct X {};
void exchange(X &lhs, X &rhs) {} // always locks lhs before rhs
```

1. Thread A calls `exchange(object1, object2)` and locks object 1's mutex.
2. Thread B calls `exchange(object2, object1)` and locks object 2's mutex.

Deadlock!

### std::lock

`std::lock` locks several lockables at once using a deadlock-avoidance algorithm.

Risky version:

```cpp
std::mutex m1;
std::mutex m2;

void foo()
{
    // ⚠️ RISKY IF EXCEPTIONS OCCUR BETWEEN LINES
    std::lock(m1, m2);

    // if an exception or early return happens here,
    // m1 and m2 stay locked forever!

    std::unique_lock<std::mutex> lock1(m1, std::adopt_lock);
    std::unique_lock<std::mutex> lock2(m2, std::adopt_lock);
}
```

Exception-safe version (C++11):

```cpp
void foo()
{
    std::unique_lock<std::mutex> lock1(m1, std::defer_lock);
    std::unique_lock<std::mutex> lock2(m2, std::defer_lock);

    // std::lock can safely lock unique_locks.
    // if an exception is thrown in here, RAII cleans everything up.
    std::lock(lock1, lock2);
}
```

Swap with `std::lock`:

```cpp
class some_big_object {};
void swap(some_big_object &lhs, some_big_object &rhs) {}

class X
{
private:
    some_big_object some_detail;
    std::mutex m;

public:
    X(some_big_object const &sd) : some_detail(sd) {}
    friend void swap(X &lhs, X &rhs)
    {
        if (&lhs == &rhs)
            return;
        std::lock(lhs.m, rhs.m);
        std::lock_guard<std::mutex> lock_a(lhs.m, std::adopt_lock);
        std::lock_guard<std::mutex> lock_b(rhs.m, std::adopt_lock);
        swap(lhs.some_detail, rhs.some_detail);
    }
};
```

### Avoiding deadlock

Deadlocks are nasty problems, and they can happen between threads even without locks: don't wait for a thread if there's a chance it's waiting for you.

- Avoid nested locks.
- Avoid calling user-supplied code while holding a lock.
- Acquire locks in a fixed order.
  - Think about a stack.
  - Think about swap: the fixed order can still deadlock; luckily `std::scoped_lock`, which acquires both at once, solves this.
  - Think about a doubly linked list: with a mutex per node, threads traversing the list can easily deadlock. Same when deleting a node: the deleting thread can deadlock with a thread traversing the list. One fix is to define an order of traversal.
- Use a lock hierarchy, defined with a `hierarchical_mutex` type. The book's example shows three levels of functions and their mutexes.

`std::lock_guard<>` also works with user-defined mutex types, as long as they have `lock()`, `unlock()` and `try_lock()`.

## lock_guard vs. unique_lock

`unique_lock` is not necessarily owning:

- Can defer locking with `std::defer_lock`.
- Can take an already-locked mutex with `std::adopt_lock`.
- Has an internal bool flag saying whether it owns the lock it wraps.

How the flag changes:

- On construction:
  - With `std::defer_lock`, the flag is `false`.
  - Locking normally or with `std::adopt_lock`, the flag is `true`.
- During execution:
  - `lock.unlock()` sets it to `false`.
  - `lock.lock()` sets it to `true`.
- On destruction:
  - The destructor checks the flag: `if (owns_lock_) { mtx->unlock(); }`. If it's `false`, the destructor does nothing to the mutex.

`lock_guard` is strictly owning:

- Always unlocks in its destructor.
- Less overhead.

## Transferring mutex ownership between scopes

A function can lock a mutex and transfer ownership of the lock to its caller.

```cpp
// gateway pattern: locks some mutex and returns the lock to the caller
std::unique_lock<std::mutex> get_lock()
{
    extern std::mutex some_mutex;
    std::unique_lock<std::mutex> lk(some_mutex);
    // prepare data
    return lk;
}
```

## Lock granularity

- A **fine-grained** lock protects a small amount of data; a **coarse-grained** lock protects a large amount.
- Granularity isn't only about the amount of data, but also how long the lock is held and what operations run under it. It is a performance concept.
- But not only a performance concept: too fine a granularity can break an operation that should be one atomic step into pieces, letting other threads change things in between (as in the `operator==` example).

## Protecting shared data during initialization

If shared data is read-only, it only needs protection while it's initialized. Locking a mutex on every read is then an unnecessary performance hit. C++ provides a mechanism for protecting data only during initialization.

`std::call_once` calls a function once and signals to all other threads, through a `std::once_flag`, that it has been called. Other threads wait until it finishes and are guaranteed to see its results.

With a mutex:

```cpp
std::unique_ptr<std::ofstream> log_file;
std::mutex log_mutex;

void log(const std::string &msg)
{
    std::unique_lock<std::mutex> lk(log_mutex); // every call locks
    if (!log_file)
    {
        log_file = std::make_unique<std::ofstream>("mutex.log");
    }
    lk.unlock();
    // write msg (needs its own sync if multiple threads write)
}
```

With `std::call_once`:

```cpp
std::unique_ptr<std::ofstream> log_file;
std::once_flag log_flag;

void open_log()
{
    log_file = std::make_unique<std::ofstream>("call_once.log");
}

void log(const std::string &msg)
{
    std::call_once(log_flag, open_log); // opens once, cheap check after
    // write msg (needs its own sync if multiple threads write)
}
```

*Left off at page 66.*

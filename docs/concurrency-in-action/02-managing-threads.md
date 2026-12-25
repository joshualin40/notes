# Chapter 2: Managing threads

## Launching threads

`std::thread` works with any callable type.

```cpp
void do_something()
{
    std::print("Hello");
}

class background_task
{
public:
    void operator()() const
    {
        do_something();
    }
};

background_task f;
std::thread my_thread(f);
my_thread.join();
```

Be careful of the **most vexing parse**: the compiler reads what looks like an object instantiation as a function declaration.

```cpp
std::thread my_thread(background_task());  // ambiguous, can be read as a function declaration
std::thread my_thread2{background_task()}; // use {}
my_thread2.join();
```

Lambda expressions also avoid this problem.

## join vs. detach

- You must decide whether to join or detach a thread before the `std::thread` object is destroyed.
  - If you detach and the thread is still running, it may keep running after the object is destroyed, and only stops when its function returns.
  - The detach exception: if you explicitly call `.detach()` before the object is destroyed, the OS thread survives and keeps running in the background.
- `join()` waits for the thread to finish. `detach()` forgets about it completely.
- If you `detach()`, you must make sure the data the thread accesses stays valid.
  - It's a bad idea to create a thread inside a function that uses that function's local variables, unless the thread is guaranteed to finish before the function exits.
- A thread can only be joined once. Check `joinable()`.
- If the thread's function throws, the program can terminate before the thread is joined, so catch exceptions and join in that case.
- To make sure a thread is finished at the end of a scope, use a `thread_guard`, which uses the RAII idiom.
- Detached threads are called **daemon threads**. Ownership and control pass to the C++ runtime library.

## Passing arguments

- The `std::thread` constructor first copies each argument into the new thread's internal storage, then passes them to `f`.
- `std::thread` passes the copied arguments as rvalues. When the thread function takes a non-const reference, use `std::ref`.

## Ownership

- A `std::thread` can be moved to transfer ownership.
- A `std::thread` is not the same as a thread. It is a wrapper that manages an OS-level thread, and its lifetime is not necessarily tied to the thread it manages.

## Transferring ownership

```cpp
void some_function() {}
void some_other_function() {}

std::thread t1(some_function);
std::thread t2 = std::move(t1);
t1 = std::thread(some_other_function); // moving from temporaries is automatic and implicit

std::thread t3;
t3 = std::move(t2);

// t1 = std::move(t3);  // t1 already has an associated thread: std::terminate is called

t3.join();
t1.join();
```

Ownership can be transferred out of a function:

```cpp
std::thread f()
{
    // passes responsibility for its lifecycle (joining or detaching) to the caller
    return std::thread(some_function);
}

void some_other_function(int a) {}

std::thread g()
{
    std::thread t(some_other_function, 42);
    return t;
}

void foo()
{
    auto x = g(); // return value of g is moved into x
    x.join();
}
```

Functions can also take `std::thread` as a parameter:

```cpp
f(std::thread(some_function)); // passing a temporary: no std::move needed, it's an rvalue
f(t);                          // passing a named variable without std::move: does not compile, std::thread is move-only
```

## thread_guard

Uses RAII to make sure a thread is joined before it goes out of scope.

- `thread_guard` doesn't own the thread; it takes a reference to it.
- Why: if the program throws, a `t.join();` line after the throw may never run, leaving a dangling thread.

```cpp
class thread_guard
{
public:
    explicit thread_guard(std::thread &t) : m_t(t) {}

    ~thread_guard()
    {
        if (m_t.joinable())
            m_t.join();
    }

    thread_guard(const thread_guard &other) = delete;
    thread_guard &operator=(const thread_guard &other) = delete;

private:
    std::thread &m_t;
};
```

## scoped_thread

Unlike `thread_guard`, `scoped_thread` owns the thread:

> "avoids any unpleasant consequences should the thread_guard object outlive the thread it was referencing, and it also means that no one else can join or detach the thread once ownership has been transferred into the object."

```cpp
class scoped_thread
{
public:
    explicit scoped_thread(std::thread t_) : t(std::move(t_))
    {
        if (!t.joinable())
            throw std::logic_error("No thread");
    }

    ~scoped_thread()
    {
        // no joinable() check needed: scoped_thread fully encapsulates the thread it owns
        t.join();
    }

    scoped_thread(scoped_thread const &) = delete;
    scoped_thread &operator=(scoped_thread const &) = delete;

private:
    std::thread t;
};
```

Note: C++20 has `std::jthread`, which joins automatically at the end of its lifetime.

## Aside: emplace_back vs. push_back

```cpp
void do_work(unsigned id) {}

void f()
{
    std::vector<std::thread> threads;
    for (unsigned i = 0; i < 20; ++i)
    {
        threads.emplace_back(do_work, i);
    }
    for (auto &entry : threads)
        entry.join();
}
```

- `push_back` expects an already-constructed object: the compiler creates a temporary on the stack and moves it in.
- `emplace_back` constructs the object directly in the vector's memory. Slightly faster, and preferred in modern C++.
- `push_back` fails immediately with immovable types; `emplace_back` likely fails later, when the vector grows and must move into a bigger block of contiguous memory.
- `std::vector` is move-aware: when resizing it moves elements instead of deep copying them.

## Choosing the number of threads at runtime

```cpp
std::cout << std::thread::hardware_concurrency() << '\n';
```

Aside: `std::accumulate` takes an initial value and combines it, in order, with every element in the range.

```cpp
template <typename Iterator, typename T>
struct accumulate_block
{
    void operator()(Iterator first, Iterator last, T &result)
    {
        result = std::accumulate(first, last, result);
    }
};

template <typename Iterator, typename T>
T parallel_accumulate(Iterator first, Iterator last, T init)
{
    unsigned long const length = std::distance(first, last);
    if (!length)
        return init;
    unsigned long const min_per_thread = 25;
    unsigned long const max_threads =
        (length + min_per_thread - 1) / min_per_thread;
    unsigned long const hardware_threads =
        std::thread::hardware_concurrency();
    unsigned long const num_threads =
        std::min(hardware_threads != 0 ? hardware_threads : 2, max_threads);
    unsigned long const block_size = length / num_threads;
    std::vector<T> results(num_threads);
    std::vector<std::thread> threads(num_threads - 1);
    Iterator block_start = first;
    for (unsigned long i = 0; i < (num_threads - 1); ++i)
    {
        Iterator block_end = block_start;
        std::advance(block_end, block_size);
        threads[i] = std::thread(
            accumulate_block<Iterator, T>(),
            block_start, block_end, std::ref(results[i]));
        block_start = block_end;
    }
    accumulate_block<Iterator, T>()(
        block_start, last, results[num_threads - 1]);
    for (auto &entry : threads)
        entry.join();
    return std::accumulate(results.begin(), results.end(), init);
}
```

## Identifying threads

```cpp
std::cout << std::this_thread::get_id();
```

- `std::thread::id` values support virtually any comparison.
- They can be used as hash keys.
- They can associate behaviour or data with particular threads, e.g. "used as keys into associative containers where specific data needs to be associated with a thread".

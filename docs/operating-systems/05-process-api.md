Process: a abstraction of a running program. consists of: 
- its own address space
- one or more threads
- associated resources, including: open files, sockets, attributes

Sequential process: one thread
Concurrent process: multiple threads

Shells have several API’s for managing processes:

1. fork()
- Creates a child process (an independent copy of the parent's address space, file descriptors, and registers) that resumes execution right after the fork() call
  - the child process has its own address space, registers, PC, etc. 
- returns -1 on failure, 0 for child thread, and the child’s PID for parent
- non-deterministic, meaning the order of the child thread execution and the parent thread continuing to execute program depends on CPU scheduler 
2. wait()
  - if we would like to make the order deterministic, we can use wait() process API to wait for child thread to finish
3. exec()
- specifies the program we want to run, if we would like to run a different program than the parent
- loads code (and static data) from that executable and overwrites its current code segment (and current static data) with it; the heap and stack and other parts of the memory space of the program are re-initialized

These API’s form the basis of a UNIX shell: 
- when we run a program from the shell, it calls fork()to create a new child process to run the command, calls some variant of exec() to run the command, and then waits for the command to complete by calling wait()
- since fork() and exec() are separating, the shell can do things between the calls, including redirecting program output to a file, 
```c
15 else if (rc == 0) { // child: redirect standard output to a file
16 close(STDOUT_FILENO);
17 open("./p4.output", O_CREAT|O_WRONLY|O_TRUNC, S_IRWXU);
18
19 // now exec "wc"...
20 char *myargs[3];
21 myargs[0] = strdup("wc"); // program: "wc" (word count)
22 myargs[1] = strdup("p4.c"); // argument: file to count
23 myargs[2] = NULL; // marks end of array
24 execvp(myargs[0], myargs); // runs word count
  ```
  
  
TODO: read about zsh 
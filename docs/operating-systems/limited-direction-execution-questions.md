## What is limited direct execution?
    
## Where is the OS stored?
    
## What are the steps an OS performs before your program begins execution, and after it completes?

*   What are the issues with limited direct execution?
    
    *   How does the OS handle requests by the user to perform restricted operations?
        
        *   What are the two modes of execution in an OS?
            
            *   What table is used to map system calls to privilaged OS function call handlers?
                
    *   How does the OS switch between processes?
        
        *   What is the difference between a cooperating approach, and a non-cooperative approach?
            
            *   How does the OS achieve a non-cooperative approach?
                
                *   What are the benefits of disabling the primary mechanism used for enforicing non-cooperation (only applicable to some contexts)?
                    
        *   How is context saved and restored?
            
        *   Which component of the operating system is resposingle for determining which process runs next?
            
            *   What is the process of switching between two processes called?
                
                *   How long does the process take?
                    
                *   Does `sched_setaffinity` on Linux do, and why might it be useful when trying to measure the cost of a restoring and resuming a process?
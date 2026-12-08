# Runs before main(). A bare CPU has no operating system to set things up.
    .section .init,"ax"
    .globl _start
_start:
    li   sp, 0x10000        # put the stack at the top of our 64 KB of memory
    call main               # run the C program
    li   t0, 0x10000000     # a made-up address the testbench watches
    sw   a0, 0(t0)          # send main's answer there. This means "I'm done"
1:  j    1b                 # loop forever

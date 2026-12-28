.section .text.entry # Marks this as beloining in the .text section with sublabel .entry
.global _start # This exports _start to global access, needed in linker and also makes it visible in c as exteren function

_start:
    csrr t0, mhartid # Grab hartid and push into t0 
    bnez t0, _wait # If hartid is not 0 we branch to infinite loop as we want just a single cpu for now

    .option push # We push a GNU option 
    .option norelax # The option is to relax so this assembly is not changed
    la gp, __global_pointer$ # Load our global pointer adress into gp
    .option pop # We revert the norelax option
    la sp, _stack_top  # Load stack top in to stack pointer

    # load .data into RAM
    la t0, _sidata
    la t1, _sdata
    la t2, _edata
    
1:
    bgeu t1, t2, 2f
    lw t3, 0(t0)
    sw t3, 0(t1)
    addi t0, t0, 4
    addi t1, t1, 4
    j 1b

# clear .bss
2:
    la t0, _sbss
    la t1, _ebss

3: 
    bgeu t0, t1, 4f
    sw zero, 0(t0)
    addi t0, t0, 4
    j 3b

4:
    call kmain

_wait:
    wfi
    j _wait
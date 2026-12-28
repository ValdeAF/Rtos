OUTPUT_ARCH("riscv")
OUTPUT_FORMAT("elf32-littleriscv")
ENTRY(_start)

MEMORY {
  FLASH (rx)  : ORIGIN = 0x20000000, LENGTH = 32M  /* adjust to your board */
  RAM   (rwx) : ORIGIN = 0x80000000, LENGTH = 128M  /* adjust to your board */
}

SECTIONS {
  /* --- Code & Read-Only Data --- */
  .text : ALIGN(16) {
    KEEP(*(.text.entry))
    *(.text .text.*)
    . = ALIGN(8);
    *(.rodata .rodata.*)
  } > FLASH

  /* --- Initialized Data (LMA in FLASH, VMA in RAM) --- */
  .data : ALIGN(16) {
    _sdata = .;
    *(.data .data.*)

    /* Small data & global pointer */
    . = ALIGN(8);
    PROVIDE(__global_pointer$ = . + 0x800);
    *(.srodata .srodata.*)
    *(.sdata .sdata.*)

    . = ALIGN(8);
    _edata = .;
  } > RAM AT> FLASH
  _sidata = LOADADDR(.data);

  /* --- Uninitialized / Zero-Initialized Data --- */
  .bss (NOLOAD) : ALIGN(16) {
    _sbss = .;
    *(.sbss .sbss.*)
    *(.bss .bss.*)
    *(COMMON)
    . = ALIGN(8);
    _ebss = .;
  } > RAM

  /* --- Stack Region (grows downward from _stack_top to _stack_bottom) --- */
  .stack (NOLOAD) : ALIGN(16) {
    _stack_bottom = .;
    . += 0x10000; /* 64 KB */
    . = ALIGN(16);
    _stack_top = .;
  } > RAM
}
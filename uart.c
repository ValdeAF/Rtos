#include <stddef.h>
#include <stdint.h>
#include "uart.h"

#define baseREG ((struct registers*) 0x10000000)

struct registers {
  union {
    volatile const uint8_t RBR;
    volatile uint8_t THR; //THis
    volatile uint8_t DLL;
  };
  union {
    volatile uint8_t IER;
    volatile uint8_t DLM;
  };
  union {
    volatile const uint8_t IIR;
    volatile uint8_t FCR;
  };
    
  volatile uint8_t LCR;
  volatile uint8_t MCR;
  volatile uint8_t LSR; //This is good
  volatile uint8_t MSR;
  volatile uint8_t SCR;
};

_Static_assert(offsetof(struct registers, SCR) == 7, "SCR must be at offset 7");
_Static_assert(offsetof(struct registers, LSR) == 5, "LSR must be at offset 5");
_Static_assert(sizeof(struct registers) == 8, "Registers most total size of 8 Byte");

volatile struct registers * const reg = baseREG;

void uart_putc(char c){
    while (!(reg->LSR & (1U << 5))) {}

    reg->THR = (uint8_t)c;
}

void uart_puts(const char *c){
  while (*c != '\0') {
    uart_putc(*c);
    c++;
  }
}
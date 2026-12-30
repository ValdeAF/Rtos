#include  <stdatomic.h> 
#include <stdint.h>
#include <stddef.h>
#include <stdbool.h>
#include "uart.h"

void kmain(void) {
    uart_puts("Test\n");
    uart_puts("test");
    uart_puts("test");
}
// Freestanding example. The platform must map SoCLink as ordered device memory.
#include <stdint.h>
#define REG(a) (*(volatile uint32_t *)(uintptr_t)(a))
#define GPIO  0x40000000u
#define TIMER 0x40001000u
#define UART  0x40002000u
#define BANK  0x40003000u

void start_timer(uint32_t ticks) {
    REG(TIMER+4) = 0;
    REG(TIMER+12) = 1;
    REG(TIMER) = ticks;
    REG(TIMER+4) = 7;
}
void timer_ack(void) { REG(TIMER+12) = 1; }

int demo(void) {
    REG(BANK) = 0x12345678;
    if (REG(BANK) != 0x12345678) return -1;
    REG(GPIO+8) = 1;
    REG(GPIO+4) = (REG(GPIO) >> 1) & 1;
    start_timer(50000);
    REG(UART+12) = 434;  // Example for 50 MHz and approximately 115200 baud
    for (unsigned i=0; i<100000; ++i) {
        if (!(REG(UART+8) & 1)) {
            REG(UART) = 'S';
            return 0;
        }
    }
    return -2;
}
int try_receive(void) {
    if (!(REG(UART+8) & 2)) return -1;
    return (int)(REG(UART+4) & 255);
}

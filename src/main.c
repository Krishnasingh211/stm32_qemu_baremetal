// MAIN APPLICATION

#include "semihosting.h"
#include <stdint.h>

/*  Global variables to test RAM initialization during the boot sequence.
 * initialized will be copied from Flash to the .data section in SRAM.
 * 'uninitialized' will be placed in the .bss section and zero-initialized.
 */
int initialized = 123;       /* Expected to retain the value 123  */
int uninitialized;           

/* * SysTick Timer Counter
 * Declared as volatile because it is modified inside an Interrupt Service Routine (ISR)[cite: 90].
 */
volatile uint32_t msTicks = 0; 

/* SysTick Hardware Registers (Bare-metal addresses)
 * These are defined using the standard Cortex-M4 memory map for the System Control Space.
 */

#define SCT_BASE          0xE000E000
#define SYST_CSR          (*(volatile uint32_t*)(SCT_BASE + 0x10))
#define SYST_RVR          (*(volatile uint32_t*)(SCT_BASE + 0x14))

/*  SysTick_Handler_C
  This interrupt handler is called periodically by the SysTick timer hardware.
  We have configured the hardware to trigger this routine every 1 millisecond.
 */
void SysTick_Handler_C(void) {
    msTicks++;
   /* Print a verifiable output message every 1000 ticks (equivalent to 1 second) */
    if (msTicks % 1000 == 0) {
        sh_puts("SysTick Interrupt: 1 Second Passed!\r\n");
    }
}
/* main
  The main execution function called by the assembly Reset_Handler after memory setup.
 */

int main(void) {
   /* Print an initial boot success message using the semihosting breakpoint */
    sh_puts("Boot OK\r\n");
    sh_puts("Boot OK\r\n");

   /* PART B Verification: Check if .data and .bss are correctly initialized.
     The startup code should have copied 123 into 'initialized' and 0 into 'uninitialized' .
     */

    if (initialized == 123 && uninitialized == 0) {
        sh_puts("Data/BSS verified successfully!\r\n");
    } else {
        sh_puts("Error: Memory init failed!\r\n");
    }

   /*PART E: Configure SysTick Interrupt
     * QEMU STM32 models generally run around a 16MHz clock. 
     * To get a 1ms interrupt, the reload value is (SystemClock / 1000).
     */
    SYST_RVR = 16000 - 1; 
    /* Enable SysTick (Bit 0), Enable SysTick Exception (Bit 1), and Use CPU Clock (Bit 2).
     * 0x07 corresponds to setting all three of these control bits to 1.
     */
    SYST_CSR = 0x07;                

    /* Infinite loop so the program doesn't exit */
    while (1) {
        /* Do nothing, let SysTick interrupts happen */
    }
    return 0;
}
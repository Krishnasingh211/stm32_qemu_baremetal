/* ========================================================================
 * STARTUP FILE (Bare Metal Boot Sequence)
*Description: This assembly file contains the fundamental boot sequence
 * for the STM32F4 (Cortex-M4F) microcontroller. It is responsible for
 * initializing the system immediately after a hardware reset, preparing
 * the runtime memory environment, and eventually transferring execution
 * control to the C main() function.
 * ======================================================================== */

 /*
 * Assembler Directives
 * We specify the unified assembly syntax, the target CPU architecture
 * (Cortex-M4), and restrict the instruction set to Thumb mode, as the
 * Cortex-M architecture only executes Thumb instructions.
 */

.syntax unified
.cpu cortex-m4
.thumb

/* External symbols from linker script */
.word _sidata
.word _sdata
.word _edata
.word _sbss
.word _ebss
.word _estack

/* Exporting symbols so they can be referenced by the linker script */

.global g_pfnVectors
.global Reset_Handler

/* ========================================================================
 * PART A: Vector Table and Exception Handlers 
 * The Cortex-M vector table must be placed at the very beginning of the
 * code memory (Flash). It contains the initial stack pointer and the
 * addresses of the exception/interrupt handlers.
 * ======================================================================== */

.section .isr_vector, "a", %progbits
g_pfnVectors:
    .word _estack            /* Initial Stack Pointer */
    .word Reset_Handler      /* Reset Vector */
    .word NMI_Handler
    .word HardFault_Handler
    .word 0                  /* Reserved */
    .word 0                  /* Reserved */
    .word 0                  /* Reserved */
    .word 0                  /* Reserved */
    .word 0                  /* Reserved */
    .word 0                  /* Reserved */
    .word 0                  /* Reserved */
    .word SVC_Handler
    .word 0                  /* Reserved */
    .word 0                  /* Reserved */
    .word PendSV_Handler
    .word SysTick_Handler    /* SysTick Interrupt */

.section .text.Reset_Handler, "ax", %progbits
.type Reset_Handler, %function

Reset_Handler:
    /*
     * 1. Copy the .data section from Flash to SRAM.
     * The .data section contains initialized global and static variables.
     * We load the source address (Flash LMA), destination address (SRAM VMA),
     * and the end address of the destination to drive the copy loop.
     */

    ldr r0, =_sidata
    ldr r1, =_sdata
    ldr r2, =_edata
copy_data:
    cmp r1, r2
    bcc do_copy
    b zero_bss
do_copy:
    ldr r3, [r0], #4
    str r3, [r1], #4
    b copy_data

   /*
     * 2. Zero-initialize the .bss section in SRAM
     * The .bss section contains uninitialized global and static variables,
     * which the C standard dictates must be initialized to zero.
     */
     
zero_bss:
    ldr r1, =_sbss
    ldr r2, =_ebss
    movs r3, #0
bss_loop:
    cmp r1, r2
    bcc do_zero
    b jump_main
do_zero:
    str r3, [r1], #4
    b bss_loop

   /*
     * 3. Call the main application.
     * At this point, the runtime environment is fully configured. We use
     * Branch with Link (bl) to safely call the C main() function.
     */

jump_main:
    bl main                  /* Transfer execution to the C code */
    b .

/* ========================================================================
 * Default Exception Handlers
 * Weakly defined infinite loops for unexpected exceptions. If a fault
 * occurs and no specific handler is defined, the CPU gets trapped here.
 * ======================================================================== */

.thumb_func
NMI_Handler: b .
.thumb_func
HardFault_Handler: b .
.thumb_func
SVC_Handler: b .
.thumb_func
PendSV_Handler: b .

/*
 * SysTick Handler
 * Branches to the C implementation defined in main.c
 */
 
.thumb_func
SysTick_Handler: 
    /* Placeholder for the C handler */
    b SysTick_Handler_C
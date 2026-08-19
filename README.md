# Assignment 1: Bare-Metal Boot-Up of STM32F4 on QEMU

**Course:** Embedded Systems
**Target MCU:** STM32F4 (Cortex-M4F)
**Execution Platform:** QEMU (olimex-stm32-h405)
**Name**-Krishna Mohan Singh(2025EET2477)-Sagar Suman(2025EET2473)-Piyush Meena(2025EET2487)
---

## 1. Memory Map Used
[cite_start]The custom linker script defines the following memory regions for the STM32F405 microcontroller based on its hardware specifications[cite: 60]:
* **FLASH (rx):** `ORIGIN = 0x08000000`, `LENGTH = 1024K` (1 MB Flash Memory)
* **SRAM (rwx):** `ORIGIN = 0x20000000`, `LENGTH = 128K` (128 KB Main Internal SRAM)

## 2. QEMU Run and Debug Commands
[cite_start]To compile the bare-metal firmware using the provided Makefile [cite: 148-151]:
`make`

[cite_start]To run the firmware and observe the semihosting serial output [cite: 109, 129, 204-205]:
`qemu-system-arm -M olimex-stm32-h405 -kernel firmware.bin -nographic -semihosting-config enable=on,target=native`

[cite_start]To debug the early boot sequence using GDB, use two separate terminals [cite: 109, 136-140]:
**Terminal 1 (Start QEMU in a halted state):**
`qemu-system-arm -M olimex-stm32-h405 -kernel firmware.bin -S -gdb tcp::3333 -nographic`

**Terminal 2 (Launch GDB and connect to QEMU):**
`arm-none-eabi-gdb firmware.elf`
`(gdb) target remote :3333`
`(gdb) monitor reset halt`
`(gdb) x/2xw 0x08000000`
`(gdb) stepi`

## 3. Boot Sequence Explanation
[cite_start]The following sequence details the bare-metal initialization from hardware reset to the `main()` function execution [cite: 110, 206-216]:

1. [cite_start]**Hardware Reset:** Upon reset, the Cortex-M4 processor fetches the initial Main Stack Pointer (MSP) value from the very first word of the vector table at address `0x08000000` [cite: 207-208].
2. [cite_start]**Fetch Reset Vector:** The processor fetches the `Reset_Handler` execution address (Program Counter) from the second word of the vector table at address `0x08000004` [cite: 209-211].
3. **Thumb State Verification:** The hardware checks the Least Significant Bit (LSB) of the fetched Reset Vector address. Because it is set to 1 (an odd memory address), the processor safely transitions into the Thumb instruction execution state.
4. **Branch to Reset Handler:** The CPU jumps to the `Reset_Handler` routine to begin the software initialization phase.
5. [cite_start]**Data Section Relocation:** The startup assembly code iterates through the `.data` section, copying initialized global and static variables from their Load Memory Address (LMA) in Flash to their runtime Virtual Memory Address (VMA) in SRAM[cite: 212].
6. [cite_start]**BSS Zero-Initialization:** The startup code iterates through the `.bss` section in SRAM, initializing all uninitialized global and static variables to zero[cite: 213].
7. [cite_start]**Branch to Main:** With the runtime environment fully prepared, the startup script uses the branch with link (`bl`) instruction to call the C `main()` function[cite: 214].
8. **System Verification:** Inside `main()`, the code verifies memory integrity by checking the values of `.data` and `.bss` variables, and utilizes a semihosting breakpoint mechanism to print "Boot OK" to the console.
9. [cite_start]**SysTick Configuration:** The SysTick timer's Reload Value Register (RVR) and Control and Status Register (CSR) are configured to generate an interrupt every 1 millisecond based on the system clock[cite: 215].
10. **Interrupt Handling:** The CPU enters an infinite `while(1)` loop. [cite_start]The `SysTick_Handler` periodically preempts the loop to update a counter and prints a status message every 1 second[cite: 216].

## 4. GDB Evidence
[cite_start]The attached screenshot (`gdb_evidence.png`) demonstrates the successful verification of the early boot constraints:
* **Stack Pointer:** The `x/2xw 0x08000000` command confirms the SP is initialized to the top of the SRAM (`0x20020000`).
* **Thumb Bit:** The second word (Reset Vector) is shown as an odd address (e.g., `0x0800012d`), proving the Thumb bit is properly set.
* **Execution:** The `stepi` command successfully steps into the first instruction of the `Reset_Handler` without triggering a `HardFault`.
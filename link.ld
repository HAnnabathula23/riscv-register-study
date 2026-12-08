/* Where each part of the program goes in memory. Code starts at address 0. */
ENTRY(_start)
SECTIONS {
  . = 0;
  .text   : { *(.init) *(.text*) }
  .rodata : { *(.rodata*) *(.srodata*) }
  .data   : { *(.data*) *(.sdata*) }
  .bss    : { *(.bss*) *(.sbss*) *(COMMON) }
}

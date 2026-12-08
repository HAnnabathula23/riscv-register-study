#!/bin/bash
# Compiles each program twice and runs it on the matching CPU.
set -e
CROSS=${CROSS:-riscv64-elf-}      # start of the compiler's name
EXTRA=${EXTRA:-}                  # extra compiler flags to try
for prog in fib crc32 sort xtea average sha256 chacha; do
  for setup in "rv32i ilp32 1" "rv32e ilp32e 0"; do
    read -r arch abi regs <<< "$setup"
    name="$prog-$arch"
    ${CROSS}gcc -march=$arch -mabi=$abi -O2 $EXTRA -ffreestanding \
      -fno-tree-loop-distribute-patterns -nostdlib -Wl,--build-id=none \
      -T link.ld start.S $prog.c -o $name.elf
    ${CROSS}objcopy -O verilog $name.elf $name.hex
    iverilog -P tb.REGS32=$regs -s tb -o $name.vvp tb.v picorv32.v
    echo -n "$name  "
    vvp $name.vvp +hex=$name.hex
  done
done

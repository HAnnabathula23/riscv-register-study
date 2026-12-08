#!/bin/bash
# Compiles each program twice and runs it on the matching CPU.
set -e
for prog in sort chacha; do
  for setup in "rv32i ilp32 1" "rv32e ilp32e 0"; do
    read -r arch abi regs <<< "$setup"
    name="$prog-$arch"
    riscv64-elf-gcc -march=$arch -mabi=$abi -O2 -ffreestanding \
      -fno-tree-loop-distribute-patterns -nostdlib -Wl,--build-id=none \
      -T link.ld start.S $prog.c -o $name.elf
    riscv64-elf-objcopy -O verilog $name.elf $name.hex
    iverilog -P tb.REGS32=$regs -s tb -o $name.vvp tb.v picorv32.v
    echo -n "$name  "
    vvp $name.vvp +hex=$name.hex
  done
done

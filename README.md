# What happens when you cut a CPU's registers in half?

I compared a RISC-V with 32 register to the same CPU with 16 registers.

##Results so far

| Program | 32 registers | 16 registers | Extra cycles |
|---|---|---|---|
riscv-speed
cd ~/riscv-speed
cat > README.md << 'EOF'
# What happens when you cut a CPU's registers in half?

I compared a RISC-V with 32 register to the same CPU with 16 registers.

##Results so far

| Program | 32 registers | 16 registers | Extra cycles |
|---|---|---|---|

cd ~/riscv-speed
cat > README.md << 'EOF'
# What happens when you cut a CPU's registers in half?

I compared a RISC-V CPU with 32 registers to the same CPU with 16.

## Results so far

| Program | 32 registers | 16 registers | Extra cycles |
|---|---|---|---|
| Sort | 7,903 | 7,903 | 0% |
| ChaCha20 mixing | 9,607 | 12,096 | 25.9% |

The 16-register CPU used 27% fewer cells (6,887 vs. 9,444).

## Limits
- Only two programs so far
- Cell count is not the same as real chip area

## Run it
Needs Icarus Verilog, Yosys, and riscv64-elf-gcc. Then run `bash run.sh`.

## Credits
The CPU is PicoRV32 by Claire Xenia Wolf (YosysHQ). Claude helped write the test code and this README.

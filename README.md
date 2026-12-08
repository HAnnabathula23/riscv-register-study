
cat > README.md <<'EOF'
# What Happens When You Cut a CPU's Registers in Half?

I compared two versions of the same RISC-V CPU: one with 32 registers and another with 16. The goal was to investigate how reducing the register count affects hardware size and program performance.

## Results

| Benchmark | 32 Registers | 16 Registers | Performance Change |
|---|---:|---:|---:|
| Sort | 7,903 cycles | 7,903 cycles | 0% |
| ChaCha20 Mixing | 9,607 cycles | 12,096 cycles | +25.9% |

## Hardware Comparison

The 16-register CPU used **27% fewer hardware cells** compared to the original design.

| Configuration | Hardware Cells |
|---|---:|
| 32 Registers | 9,444 |
| 16 Registers | 6,887 |

## Key Findings

- **Sort:** Performance remained unchanged.
- **ChaCha20:** Execution required 25.9% more cycles with 16 registers.
- **Hardware:** Reducing the register count resulted in 27% fewer synthesized cells.

These results suggest that different workloads respond differently to changes in CPU register availability.

## Limitations

- Only two programs have been tested.
- Cell count is not equivalent to physical chip area.
- Results may vary across workloads and hardware implementations.

## Running the Experiment

### Requirements

- Icarus Verilog
- Yosys
- riscv64-elf-gcc

### Run

```bash
bash run.sh
```

## Credits

- **CPU Architecture:** [PicoRV32](https://github.com/YosysHQ/picorv32) by Claire Xenia Wolf (YosysHQ).
- **AI Assistance:** Claude helped develop the test code and documentation.
EOF

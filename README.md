
# What Happens When You Cut a CPU's Registers in Half?

I compared two versions of the same RISC-V CPU: one with 32 registers and another with 16. 

## Results

| Benchmark | 32 Registers | 16 Registers | Extra Cycles |
|---|---:|---:|---:|
| Fibonacci | 1,150 | 1,150 | 0% |
| CRC32 | 2,600 | 2,600 | 0% |
| Sort | 7,907 | 7,907 | 0% |
| XTEA | 4,161 | 4,161 | 0% |
| Moving Average | 12,561 | 13,052 | +3.9% |
| SHA-256 | 27,843 | 37,056 | +33.1% |
| ChaCha20 Mixing | 9,607 | 16,848 | +75.4% |

Compiled with GCC 13.2 at `-O2`. Every answer was checked against a normal computer, and both CPUs always agreed. Full output is in `results-gcc13.txt`.

### The compiler matters a lot

ChaCha20 on 16 registers, same code and same CPU:

| Compiler | Extra Cycles vs. 32 Registers |
|---|---:|
| GCC 13.2, `-O2` | +75.4% |
| GCC on my Mac, `-O2` (first run, `results.txt`) | +25.9% |
| GCC 13.2, `-O2 -fno-schedule-insns` | +20.1% |

That last flag turns off a step where GCC reorders instructions before picking registers. Turning it off also cut SHA-256's slowdown from 33.1% to 3.3%.

## Hardware Comparison

The 16-register CPU used **27% fewer hardware cells** compared to the original design.

| Configuration | Hardware Cells |
|---|---:|
| 32 Registers | 9,444 |
| 16 Registers | 6,887 |

## Key Findings

- **Small programs:** Four of the seven ran at the same speed with half the registers.
- **Register-heavy programs:** SHA-256 and ChaCha20 slowed down the most. They also made many more trips to memory. ChaCha20 went from 28 loads and stores to 1,011.
- **Compiler:** With GCC 13.2, instruction reordering caused most of the slowdown in both.
- **Hardware:** Reducing the register count resulted in 27% fewer synthesized cells.

## Limitations

- Only seven small programs have been tested, and none use multiplication.
- Cell count is not equivalent to physical chip area.
- Results change with the compiler version and settings.
- Slower memory would make the 16-register CPU look worse.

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
- **AI Assistance:** Claude helped develop the test code and documentation, wrote the benchmark programs, and ran the GCC 13.2 tests.


# What Happens When You Cut a CPU's Registers in Half?

I compared two versions of the same RISC-V CPU: one with 32 registers and another with 16. 

## Results

![Bar chart of extra cycles with 16 registers. ChaCha20: 75.4% on GCC 13.2, 25.9% on GCC 16.2, 70.4% on GCC 16.2 with the old setting. SHA-256: 33.1%, 8.1%, and 8.6%.](slowdown.png)

Extra cycles on the 16-register CPU, compiled at `-O2`:

| Benchmark | GCC 13.2 | GCC 16.2 | GCC 13.2, no reordering | GCC 16.2, no reordering |
|---|---:|---:|---:|---:|
| Fibonacci | 0% | 0% | 0% | 0% |
| CRC32 | 0% | 0% | 0% | 0% |
| Sort | 0% | 0% | 0% | 0% |
| XTEA | 0% | +0.4% | 0% | +0.4% |
| Moving Average | +3.9% | +3.9% | +3.9% | +3.9% |
| SHA-256 | +33.1% | +8.1% | +3.3% | +3.3% |
| ChaCha20 Mixing | +75.4% | +25.9% | +20.1% | +21.7% |

"No reordering" means `-fno-schedule-insns`, which turns off a step where GCC reorders instructions before picking registers. Both CPUs gave the same answer every time.

Raw cycle counts: `results-gcc13.txt` (both GCC 13.2 columns), `results-mac.txt` and `results-mac-nosched.txt` (GCC 16.2), and `results-mac-oldsched.txt` (GCC 16.2, old setting). `results.txt` is the first two-program run.

### Why the newer compiler does better

GCC added a setting in December 2024 that changes how reordering handles spilling. Turning the old behavior back on in GCC 16.2 (`--param=cycle-accurate-model=1`):

| 16-register cycles | GCC 13.2 | GCC 16.2 | GCC 16.2, old setting |
|---|---:|---:|---:|
| ChaCha20 Mixing | 16,848 | 12,096 | 16,366 |
| SHA-256 | 37,056 | 30,050 | 30,204 |

That one setting accounts for about 90% of the ChaCha20 gap between the two compilers, but only about 2% of the SHA-256 gap. Something else changed for SHA-256, and this project has not found it yet.

## Hardware Comparison

The 16-register CPU used **27% fewer hardware cells** compared to the original design.

| Configuration | Hardware Cells |
|---|---:|
| 32 Registers | 9,444 |
| 16 Registers | 6,887 |

## Key Findings

- **Programs that use few values:** Five of the seven slowed down by less than 4%.
- **Programs that use many values:** SHA-256 and ChaCha20 slowed down the most. They ran out of registers and made many more trips to memory.
- **Compiler:** The same code on the same CPU went from 75.4% extra cycles to 25.9% just by changing the GCC version. With reordering off, the two versions nearly agree.
- **Hardware:** Reducing the register count resulted in 27% fewer synthesized cells.

## Related Work

- The [RISC-V manual](https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32e.html) says removing the upper 16 registers saves about 25% of a small core's area. This project measured 27% fewer cells.
- [Cheng et al. 2022](https://doi.org/10.1007/s11390-022-0910-x) compared 16- and 32-register versions of their RV16 core. They did not report a compiler version or test compiler settings.
- [Lozano and Schulte 2019](https://doi.org/10.1145/3200920) survey why reordering instructions first can raise register pressure.
- GCC developers reported that reordering caused heavy spilling on 64-bit RISC-V ([bug 114729](https://gcc.gnu.org/bugzilla/show_bug.cgi?id=114729)) and [added a setting for it](https://www.mail-archive.com/gcc-patches@gcc.gnu.org/msg358984.html) in December 2024. It explains most of the ChaCha20 gap above.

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

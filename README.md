# FIR-filter

A real-time digital signal processing (DSP) audio pipeline implemented in SystemVerilog for the **Intel DE1-SoC (Cyclone V)** FPGA. The system interfaces with the on-board Audio CODEC to filter noise from live audio streams using a moving-average Finite Impulse Response (FIR) filter, and includes a ROM-based C4 tone generator for hardware testing.

## Key Features
* **Moving-Average FIR Filter (`task3`):** Computes a real-time $N$-sample moving average using arithmetic right-shift scaling (avoiding hardware division), subtracting outgoing FIFO samples from a zero-initialized running accumulator.
* **Custom Circular-Queue FIFO (`fifo`):** Modular design combining a zero-initialized register file (`reg_file`) and pointer/flag controller (`fifo_cntrl`) supporting `full`/`empty` status flags, overflow protection, and simultaneous read/write operations.
* **Audio CODEC Handshaking (`part1`):** Synchronizes left/right stereo data transfers with the Audio CODEC interface by gating reads and writes on both `read_ready` and `write_ready`.
* **ROM Tone Generator (`task2`):** Instantiates a 1-port Quartus IP ROM loaded with a 480-word `.mif` C4 tone generated via Python, continuously looping addresses `0`–`479`.

## System Architecture

![Top-Level Block Diagram](docs/block_diagram.png)

### Hardware I/O Mapping (`DE1-SoC`)
| Signal | Pin / Resource | Direction | Description |
| :--- | :--- | :--- | :--- |
| `CLOCK_50` / `CLOCK2_50` | System Clocks | Input | 50 MHz system clock and Audio CODEC clock generator |
| `SW[9]` | Slide Switch | Input | Audio source select (`1` = ROM C4 tone, `0` = external audio input) |
| `SW[8]` | Slide Switch | Input | FIR filter toggle (`1` = filter enabled, `0` = bypass) |
| `KEY[0]` | Push Button | Input | Synchronous reset (clears accumulator and resets FIFO to zeros) |
| `AUD_*` / `I2C_*` | Audio CODEC | In/Out | Stereo ADC/DAC data, bit/LR clocks, and I2C configuration |

## Verification (ModelSim)

The FIR filter and circular-queue FIFO were verified in ModelSim across normal operation and edge cases:

* **FIR Filter (`task3`):** Verified moving-average ramp-up from a zero-initialized buffer, enable gating when `read`/`write` are low (ignoring input `500`), signed negative-number arithmetic (`-100`), and synchronous reset back to `0`.
  ![FIR Filter Waveform](docs/fir_waveform.png)

* **Circular-Queue FIFO (`fifo`):** Verified `full` flag assertion at capacity, write-overflow protection (rejecting writes when full), `empty` flag assertion and underflow protection, and simultaneous read/write pointer advancement.
  ![FIFO Buffer Waveform](docs/fifo_waveform.png)

## Synthesis Results (Quartus Prime)
| Resource | Usage |
| :--- | :--- |
| **Target Device** | Cyclone V (`5CSEMA5F31C6`) |
| **Logic Utilization (ALMs)** | 594 / 32,070 (2 %) |
| **Total Registers** | 997 |
| **Total Block Memory Bits** | 23,808 / 4,065,280 (< 1 %) |
| **Total PLLs** | 1 / 6 (17 %) |
| **Total Pins** | 13 / 457 (3 %) |

## Repository Structure
```text
├── rtl/    # Synthesizable SystemVerilog/Verilog modules (part1, task2, task3, fifo, fifo_cntrl, reg_file) and Python .mif script
├── tb/     # ModelSim testbenches and .do simulation scripts
└── docs/   # Top-level block diagram and ModelSim waveforms

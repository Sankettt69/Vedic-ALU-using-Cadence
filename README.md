<h1 align="center">Vedic ALU Using Cadence (Genus & Innovus)</h1>

<p align="center">
<b>VLSI Design | Verilog HDL | Vedic Mathematics | Cadence Genus | Cadence Innovus | 90 nm</b>
</p>

---

## 📌 Project Overview

This project implements an **8-bit Vedic mathematics ALU** and takes it through a complete **RTL-to-GDSII ASIC flow** on a 90 nm standard-cell library: simulation in NC-Sim/SimVision, synthesis in **Cadence Genus**, and place and route in **Cadence Innovus**.

A conventional 8-bit ALU with the same interface and opcode map was run through the identical flow, so the two designs could be compared fairly after synthesis and after layout.

Both ALUs take two 8-bit operands and a 4-bit opcode, support **14 operations** (arithmetic, logic, shift/transfer), and produce a 16-bit result with four flags: **Zero, Carry, Overflow and Valid**.

> 📄 Accompanies the paper **"Optimized 8-bit ALU Implementation using Vedic Mathematics"**, Vidyalankar Institute of Technology, Mumbai. Full results and analysis are in the paper.

FPGA version of the same design: [Vedic-ALU-using-Vivado](https://github.com/Sankettt69/Vedic-ALU-using-Vivado)

---

## ✨ Highlights

Post-layout, Vedic ALU compared with the conventional ALU:

| Metric | Vedic vs. Conventional |
|--------|------------------------|
| Critical path | 1.51% shorter |
| Maximum frequency | 1.53% higher |
| Switching power | 13.54% lower |
| Cell area | 13.54% larger |
| Leakage power | 19.71% higher |

The Vedic ALU gives a modest speed and dynamic-power gain in exchange for more area and leakage power.

---

## 🛠️ Tools & Technologies

| Component | Technology |
|-----------|------------|
| HDL | Verilog |
| Simulation | Cadence NC-Sim / SimVision |
| Synthesis | Cadence Genus 21.14 |
| Place & Route | Cadence Innovus 21.15 |
| Technology | 90 nm standard-cell library |
| Clock constraint | 100 ns (10 MHz) |

---

## ⚙️ Design

### Operations

| Opcode | Operation | Opcode | Operation | Opcode | Operation |
|--------|-----------|--------|-----------|--------|-----------|
| `0000` | ADD | `0110` | XOR | `1010` | NOR |
| `0001` | SUB | `0111` | XNOR | `1101` | SHL |
| `0010` | MUL | `1000` | NOT | `1110` | SHR |
| `0011` | DIV | `1001` | NAND | `1111` | PASS A |
| `0100` | AND | `0101` | OR | | |

`1011` and `1100` are unused. `DIV` returns `{quotient, remainder}`, and dividing by zero drives `valid_flag` low.

### Vedic Sutras Used

| Sutra | Used for |
|-------|----------|
| Urdhva-Tiryagbhyam | Multiplication (hierarchical 2×2 → 4×4 → 8×8) |
| Paravartya-Yojayet | Division |
| Nikhilam Navatashcaramam Dashatah | Subtraction and complement operations |
| Sankalana-Vyavakalanabhyam | Addition |

### Module Hierarchy

```text
alu_vedic
├── vedic_8x8             (Urdhva-Tiryagbhyam multiplier)
│   └── vedic_4x4
│       └── vedic_2x2
└── vedic_div_8           (Paravartya-Yojayet divider)
```

The conventional baseline uses an array multiplier (`array_mult_8x8.v`) and a restoring divider (`restoring_div_8.v`) inside `alu_normal.v`.

---

## 🔁 Design Flow

```text
RTL (Verilog) → NC-Sim → Genus → Innovus → Reports / GDS
```

| Stage | Tool | Description |
|-------|------|-------------|
| Simulation | NC-Sim / SimVision | Functional verification with a common testbench |
| Synthesis | Genus | `syn_generic`, `syn_map`, `syn_opt` on the 90 nm library |
| Place & Route | Innovus | Floorplan (70% utilization), power grid, placement, CTS, routing, DRC and connectivity checks, GDS export |

---

## 📁 Repository Structure

```text
Vedic-ALU-using-Cadence/
├── rtl/            # Verilog source files
├── nc_launch/      # NC-Sim launch / configuration files
├── synthesis/      # Genus synthesis files
├── pnr/            # Innovus place-and-route files
├── reports/        # Timing, area, and power reports
├── scripts/        # Automation and execution scripts
├── ScreenShots/    # Waveforms and layouts
└── README.md
```

---

## 🚀 How to Run

1. Clone the repository:
   ```bash
   git clone https://github.com/Sankettt69/Vedic-ALU-using-Cadence.git
   cd Vedic-ALU-using-Cadence
   ```
2. Simulate the RTL in NC-Sim using the files in `nc_launch/`.
3. Synthesize with Genus using the script in `scripts/`.
4. Place and route with Innovus using the generated netlist and SDC.
5. Check the reports in `reports/`.

> Requires licensed Cadence tools (NC-Sim, Genus, Innovus) and the 90 nm standard-cell library.

---

## 🖼️ Screenshots


> ![Vedic ALU Simulation](ScreenShots/<Graph>.png)
> ![Vedic ALU Layout](ScreenShots/<Layout>.png)


---

## 🔮 Future Work

- 16-bit and 32-bit versions.
- Other technology nodes and process corners.
- Pipelined Vedic ALU.
- Power estimation with simulated switching activity.

---

## 👨‍💻 Author

**Sanket**
GitHub: [@Sankettt69](https://github.com/Sankettt69)

---

⭐ If you find this project useful, consider giving the repository a star!

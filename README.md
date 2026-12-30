<h1 align="center">Vedic ALU Using Cadence (Genus & Innovus)</h1>

<p align="center">
<b>VLSI Design | Verilog HDL | Vedic Mathematics | Cadence Genus | Cadence Innovus | 90 nm</b>
</p>

---

## 📌 Project Overview

This project implements an **8-bit Arithmetic Logic Unit (ALU) based on Vedic mathematics** and takes it through a complete **RTL-to-GDSII ASIC flow** on a **90 nm** standard-cell library: functional simulation in Cadence NC-Sim/SimVision, logic synthesis in **Cadence Genus 21.14**, and place and route in **Cadence Innovus 21.15**.

To measure the effect of Vedic arithmetic, a **conventional 8-bit ALU** with the same interface and opcode map was implemented through the identical flow under identical constraints, and the two designs were compared after synthesis and again after layout with routing parasitics included.

Both ALUs take two 8-bit operands and a 4-bit opcode, support **14 operations**, and produce a 16-bit result with four flags: **Zero, Carry, Overflow and Valid** (Valid goes low on division by zero).

> 📄 This repository accompanies the paper **"Optimized 8-bit ALU Implementation using Vedic Mathematics"** (Vidyalankar Institute of Technology, Mumbai).

The same Vedic RTL was also implemented on an FPGA: [Vedic-ALU-using-Vivado](https://github.com/Sankettt69/Vedic-ALU-using-Vivado).

### Key Results (Post-Layout, Vedic vs. Conventional)

| Metric | Change | Better design |
|--------|--------|---------------|
| Critical path | **−1.51%** (20.962 ns vs 21.284 ns) | Vedic |
| Maximum frequency | **+1.53%** | Vedic |
| Internal power | **−7.55%** | Vedic |
| Switching power | **−13.54%** | Vedic |
| Leakage power | +19.71% | Conventional |
| Total power | +4.94% | Conventional |
| Cell area | +13.54% (+83 cells) | Conventional |

The Vedic ALU gives a modest speed and dynamic-power advantage, in exchange for more area and leakage power.

---

## 🎯 Objectives

- Design an 8-bit ALU in Verilog using four Vedic mathematics sutras.
- Build a conventional ALU with an identical interface and opcode map as a baseline.
- Run both designs through the same Genus and Innovus flow under the same constraints.
- Compare timing, area, and power after synthesis and after layout.
- Quantify the speed, area, and power trade-off of Vedic arithmetic in a standard-cell ASIC flow.

---

## 🛠️ Tools & Technologies

| Component | Technology |
|-----------|------------|
| Hardware Description Language | Verilog HDL |
| Simulation | Cadence NC-Sim / SimVision |
| Logic Synthesis | Cadence Genus 21.14 |
| Place & Route | Cadence Innovus 21.15 |
| Technology | 90 nm standard-cell library (`slow.lib`, 0.9 V, slow operating condition) |
| Clock constraint | 100 ns (10 MHz) |
| Arithmetic Style | Vedic mathematics |

---

## ⚙️ Design Implementation

### Interface

| Signal | Direction | Width | Description |
|--------|-----------|-------|-------------|
| `a` | Input | 8 | First operand |
| `b` | Input | 8 | Second operand |
| `opcode` | Input | 4 | Operation select |
| `result` | Output | 16 | Operation result |
| `zero_flag` | Output | 1 | Set when `result` is zero |
| `carry_flag` | Output | 1 | Carry out (add, sub) or bit shifted out (shifts) |
| `overflow_flag` | Output | 1 | Signed overflow (add, sub) |
| `valid_flag` | Output | 1 | Cleared to `0` on divide-by-zero |

### Opcode Map (identical for both ALUs)

| Opcode | Operation | Description | Flags affected |
|--------|-----------|-------------|----------------|
| `0000` | ADD | `a + b` (8-bit result, carry out in `carry_flag`) | Z, C, V |
| `0001` | SUB | Vedic: `a + (~b + 1)`, two's complement (Nikhilam-style). Conventional: direct subtraction | Z, C, V |
| `0010` | MUL | Full 16-bit product | Z |
| `0011` | DIV | `result = {quotient, remainder}` | Z, Valid |
| `0100` | AND | `a & b` | Z |
| `0101` | OR | `a \| b` | Z |
| `0110` | XOR | `a ^ b` | Z |
| `0111` | XNOR | `~(a ^ b)` | Z |
| `1000` | NOT | `~a` (operand A only) | Z |
| `1001` | NAND | `~(a & b)` | Z |
| `1010` | NOR | `~(a \| b)` | Z |
| `1011`, `1100` | Unused | Result is `0` | Z |
| `1101` | SHL | `a << 1`, bit 7 goes to `carry_flag` | Z, C |
| `1110` | SHR | `a >> 1`, bit 0 goes to `carry_flag` | Z, C |
| `1111` | PASS | Passes `a` through unchanged | Z |

**Divide-by-zero:** when `b = 0` on a DIV, the ALU sets `result = 16'hFFFF` and drives `valid_flag` low.

### Conventional ALU (baseline)

- **Multiplier:** array multiplier (`array_mult_8x8.v`). Eight partial products (A ANDed with each bit of B, shifted by bit position) are summed sequentially through a ripple-carry adder chain.
- **Divider:** restoring divider (`restoring_div_8.v`), an eight-step iterative subtract-and-shift process.
- **Top module:** `alu_normal.v`.

### Vedic ALU

| Sutra | Used for | Idea |
|-------|----------|------|
| **Urdhva-Tiryagbhyam** ("vertically and crosswise") | Multiplication | Partial products are formed vertically and crosswise and accumulated column by column. Built hierarchically: four 2×2 blocks form a 4×4 block, and four 4×4 blocks form the 8×8 block. |
| **Paravartya-Yojayet** ("transpose and apply") | Division | The divisor is complemented and applied to the dividend through successive complement-addition and subtract cycles. |
| **Nikhilam Navatashcaramam Dashatah** | Subtraction, NOT / NAND / NOR / XNOR | Expresses a number through its complement with respect to a base. |
| **Sankalana-Vyavakalanabhyam** | Addition | Groups digits and manages the carry in parallel. |

AND, OR, XOR and the shifts use conventional Boolean and base-2 shift logic and do not follow a sutra.

At each level of the hierarchical multiplier, several sub-multiplications run in parallel and their outputs are combined by adders, so the critical path passes through one level at a time instead of rippling through all partial-product additions.

### Module Hierarchy

```text
alu_vedic                 (opcode decoder, flags, ADD/SUB/logic/shift)
├── vedic_8x8             (Urdhva-Tiryagbhyam multiplier)
│   └── vedic_4x4
│       └── vedic_2x2
└── vedic_div_8           (Paravartya-Yojayet divider)
```

The designs are purely combinational, so the ALU itself is the top module for synthesis and place and route.

---

## 🔁 Design Flow

```text
RTL (Verilog) → NC-Sim → Genus (syn_generic → syn_map → syn_opt) → Innovus → Reports / GDS
```

| Stage | Tool | Details |
|-------|------|---------|
| 1. RTL Design | Verilog HDL | Modular, mostly behavioural style with structural hierarchy. Same opcode map for both ALUs. |
| 2. Simulation | NC-Sim / SimVision | Functional verification of both ALUs with a common testbench. |
| 3. Logic Synthesis | Genus 21.14 | Three stages: `syn_generic`, `syn_map`, `syn_opt`, on a 90 nm library with a 100 ns clock. |
| 4. Place & Route | Innovus 21.15 | Floorplan, power grid, placement, pre-CTS optimization, routing, post-route optimization, DRC and connectivity verification, GDS export. |
| 5. Analysis | Genus / Innovus | Timing, area, power, and gate-count reports after synthesis and after layout. |

### Constraints and Settings

- **Clock:** 100 ns (10 MHz).
- **I/O delays:** 2 ns on inputs and outputs against a virtual clock (the designs are combinational).
- **Floorplan:** aspect ratio 1.0, 70% core utilization.
- Identical library, constraints, and settings were used for both designs.

---

## 🔬 Simulation & Verification

Both ALUs were verified with a common testbench in Cadence NC-Sim, and the output waveforms were viewed in SimVision. Simulation launch and configuration files are in `nc_launch/`.

> **TODO:** Add the SimVision waveform screenshots from `ScreenShots/`, for example:
>
> ![Vedic ALU Simulation](ScreenShots/<Graph>.png)


---

## 📊 Results

### Post-Synthesis Comparison (Genus, 90 nm)

| Parameter | Normal | Vedic | Interpretation |
|-----------|--------|-------|----------------|
| Cell count | 579 | 662 | Vedic +83 cells |
| Cell area (µm²) | 3343.23 | 3795.85 | Vedic +13.54% |
| Critical path (ns) | 18.717 | 17.982 | Vedic 3.93% faster |
| Fmax (MHz) | 53.43 | 55.61 | Vedic +4.08% |
| Leakage power (µW) | 13.67 | 16.37 | Normal lower |
| Internal power (µW) | 7.567 | 7.009 | Vedic lower |
| Switching power (µW) | 4.257 | 3.995 | Vedic lower |
| Total power (µW) | 25.49 | 27.37 | Normal lower |
| Timing met | Yes | Yes | Both pass |

### Post-Layout Comparison (Innovus, 90 nm)

| Parameter | Normal | Vedic | Interpretation |
|-----------|--------|-------|----------------|
| Cell count | 579 | 662 | Vedic +83 cells |
| Critical path (ns) | 21.284 | 20.962 | Vedic 1.51% faster |
| Fmax (MHz) | 46.99 | 47.71 | Vedic +1.53% |
| Internal power (µW) | 7.68 | 7.10 | Vedic 7.55% lower |
| Switching power (µW) | 5.76 | 4.98 | Vedic 13.54% lower |
| Leakage power (µW) | 13.70 | 16.40 | Normal 19.71% lower |
| Total power (µW) | 27.14 | 28.48 | Normal 4.94% lower |
| Timing met | Yes | Yes | Both pass |

Fmax is estimated as the reciprocal of the critical path delay.

### Summary of Differences (Vedic relative to Normal)

| Metric | Change | Better design |
|--------|--------|---------------|
| Critical path, Genus | −3.93% | Vedic |
| Critical path, Innovus | −1.51% | Vedic |
| Fmax, Genus | +4.08% | Vedic |
| Fmax, Innovus | +1.53% | Vedic |
| Internal power | −7.55% | Vedic |
| Switching power | −13.54% | Vedic |
| Leakage power | +19.71% | Normal |
| Total power | +4.94% | Normal |
| Cell area | +13.54% | Normal |

---

## 🧠 Analysis

- **Timing:** The Vedic ALU has the shorter critical path at both stages. In the conventional design the critical path runs through the ripple-carry adder chain of the array multiplier, a sequence of 13 full-adder stages where each waits for the previous carry. The hierarchical Vedic multiplier forms partial products in parallel at each level, which reduces the depth of this path.
- **Effect of layout:** The speed advantage shrinks from 3.93% after synthesis to 1.51% after layout. Routing parasitics add 2.567 ns to the conventional ALU (18.717 → 21.284 ns) and 2.980 ns to the Vedic ALU (17.982 → 20.962 ns). The Vedic design's larger cell count and extra interconnect between sub-blocks are consistent with its slightly larger increase.
- **Area and leakage:** The Vedic ALU uses 83 more cells and 452.62 µm² more area (+13.54%), because the hierarchical multiplier needs extra logic at each level to combine sub-block results. Leakage scales with transistor count, so it rises by 19.71% and outweighs the dynamic-power savings, leaving total power 4.94% higher.
- **Dynamic power:** Internal power is 7.55% lower and switching power 13.54% lower for the Vedic ALU. A plausible explanation is that the localized parallel partial-product structure causes fewer signal transitions than the long ripple-carry chain, but this was not verified with switching-activity data.

### Limitations

- The timing gain after layout is modest (1.51%).
- Power figures use default (vectorless) switching activity.
- Results apply to an 8-bit width, one library corner, and a single 100 ns constraint.

---

## 🖼️ Layouts

> ### Vedic ALU Layout
> ![Vedic ALU Layout](ScreenShots/<Layout>.png)


---

## 📁 Repository Structure

```text
Vedic-ALU-using-Cadence/
│
├── rtl/            # Verilog RTL source files
├── nc_launch/      # NC-Sim launch / configuration files
├── synthesis/      # Genus synthesis files
├── pnr/            # Innovus place-and-route files
├── reports/        # Timing, area, and power reports
├── scripts/        # Automation and execution scripts
├── ScreenShots/    # Waveforms, layouts, and tool screenshots
└── README.md
```

---

## 🚀 How to Run the Project

1. Clone this repository:
   ```bash
   git clone https://github.com/Sankettt69/Vedic-ALU-using-Cadence.git
   cd Vedic-ALU-using-Cadence
   ```
2. **Simulate** the RTL in NC-Sim using the files in `nc_launch/`.
3. **Synthesize** with Genus, using the script in `scripts/` (runs `syn_generic`, `syn_map` and `syn_opt`):
   ```bash
   genus -f <synthesis_script>.tcl
   ```
4. **Place and route** with Innovus, using the netlist and SDC produced by Genus:
   ```bash
   innovus -init <pnr_script>.tcl
   ```
5. Check the timing, area, and power reports in `reports/`.

> Requires licensed Cadence tools (NC-Sim, Genus, Innovus) and the 90 nm standard-cell library.

---

## 📚 Key Learning Outcomes

- Applying Vedic mathematics to digital arithmetic hardware.
- Writing synthesizable, hierarchical Verilog.
- Running an RTL-to-GDSII flow with Cadence Genus and Innovus.
- Writing synthesis constraints for combinational designs (virtual clock, I/O delays).
- Comparing designs fairly using identical libraries, constraints, and settings.
- Interpreting post-synthesis versus post-layout timing, area, and power.


---


## 👨‍💻 Author

**Sanket Giribuva**
GitHub: [@Sankettt69](https://github.com/Sankettt69)

---

⭐ If you find this project useful, consider giving the repository a star!

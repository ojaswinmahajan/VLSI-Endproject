# VLSI Design Course Project: Results (Ojaswin Mahajan, 2026122002)

All numbers come from the testbenches in this folder (ngspice, TSMC 0.18 µm models, VDD = 1.8 V, 27 °C).
**Pre-layout** = schematic netlist (`*_pre.sp`). **Post-layout** = netlist extracted from the Magic layout with all parasitic capacitances (`*_post.spice`, unchanged ext2spice output).
Common conditions: 100 ps input and clock edges; every output drives the assignment's Wp/Wn = 20λ/10λ inverter; delays measured between 50 % VDD points; λ = 0.09 µm.

## Part I: 4-bit CLA

### Q3/Q5. Logic cells: worst-case propagation delay

Each cell's testbench toggles the input and side-input combination that gave the largest delay (all sensitising cases were tried pre-layout).

| Cell | Worst case | tpLH pre | tpHL pre | tpd pre | tpLH post | tpHL post | tpd post | Δtpd |
|---|---|---|---|---|---|---|---|---|
| INV (4/10) | in1 toggles | 59.8 | 53.9 | 56.8 | 61.9 | 55.9 | 58.9 | +3.6% |
| Load INV (10/20) | in1 toggles | 48.4 | 41.0 | 44.7 | 50.1 | 42.7 | 46.4 | +3.8% |
| NAND2 | in1 toggles (in2=1) | 83.4 | 62.6 | 73.0 | 81.0 | 59.8 | 70.4 | -3.5% |
| NOR2 | in1 toggles (in2=0) | 81.1 | 90.1 | 85.6 | 78.7 | 86.8 | 82.8 | -3.3% |
| AOI21 | b toggles (a=1, c=0) | 106.8 | 97.2 | 102.0 | 111.1 | 101.3 | 106.2 | +4.2% |
| OAI21 | c toggles (a=0, b=1) | 65.1 | 106.8 | 86.0 | 65.9 | 106.9 | 86.4 | +0.5% |
| XOR (6T) | a toggles (b=1) | 55.0 | 114.4 | 84.7 | 56.3 | 119.6 | 87.9 | +3.8% |
| XNOR (6T) | a toggles (b=0) | 144.8 | 53.6 | 99.2 | 149.5 | 54.1 | 101.8 | +2.6% |

All times in ps. NAND/NOR come out slightly *faster* post-layout: the pre-layout netlist assumes every transistor has its own contacted diffusion (AD = 5·W), but the layout shares diffusions between series transistors, so the real junction capacitance is smaller and outweighs the added wire capacitance in such small cells.

### Q4/Q5. TSPC D flip-flop

| Parameter | Pre-layout | Post-layout | Definition |
|---|---|---|---|
| t_clk→Q, Q rising | 123.9 ps | 141.8 ps | D settled 1 ns before the edge |
| t_clk→Q, Q falling | 156.9 ps | 195.8 ps | (worst) |
| Setup time | 90 ps | 120 ps | smallest D-to-clock offset with t_clk→Q ≤ 1.1 × nominal (D falling = worst polarity) |
| Hold time | 55 ps | 70 ps | smallest clock-to-D-change offset that still keeps t_clk→Q ≤ 1.1 × nominal (capturing 0 = worst) |

Sweep step is 5 ps near the boundary; the full tables print when you run `tb_dff_setup.cir` / `tb_dff_hold.cir`.

### Q3/Q9. 4-bit CLA alone (cell `cla4`): worst-case delay

| Netlist | PDF vector (A=1111, B=0000, C0 toggling) | True worst vector (C0=1, B=0000, A=1110↔1111) | tpd,max |
|---|---|---|---|
| Your original hand-written schematic netlist | 532.9 ps | 597.9 ps | **597.9 ps** |
| Pre-layout (from the layout, matches line by line) | 553.2 ps | 612.9 ps | **612.9 ps** |
| Post-layout (extracted) | 592.6 ps | 665.3 ps | **665.3 ps** |

Pre-layout vs your original netlist: +2.5%. The difference is the as-built pin assignment (AOI/OAI a↔b and NOR in1↔in2 swaps made during wiring). Layout parasitics add +8.5%.
The critical path starts at **a0**, not C0: a0 must pass through the 6T XOR (p0) before the carry chain, while C0 enters at the AOI. The extracted CLA was also checked exhaustively: all 512 input combinations give the correct sum and carry.

### Q6/Q8/Q9. Complete registered adder (`cla_dff`: 9 input + 5 output flops, 5 load inverters)

Functional check (12 vectors incl. worst case, 250 MHz): pre-layout **0 wrong bits**, post-layout **0 wrong bits** (`tb_top_function.cir`).

tpd,max is measured inside the registered circuit, from the 50 % point of the launching flop's Q to the 50 % point of the CLA output (= D pin of the output flop):

| | Pre-layout | Post-layout |
|---|---|---|
| tpd,max (worst: a0 launch) | 634.6 ps | **707.8 ps** |
| tpd, PDF vector (C0 launch) | 508.9 ps | 559.4 ps |

### Q10. Maximum clock frequency

| | Pre-layout | Post-layout |
|---|---|---|
| PDF formula: fmax = 1/(tpd,max + tsetup + thold) | 1/(634.6+90+55) ps = 1.283 GHz | 1/(707.8+120+70) ps = 1.114 GHz |
| Standard: fmax = 1/(t_clk→Q + tpd,max + tsetup) | 1/(156.9+634.6+90) ps = 1.134 GHz | 1/(195.8+707.8+120) ps = 0.977 GHz |
| **Simulated** (shortest period that still adds correctly) | T = 844 ps → **1.185 GHz** | T = 959 ps → **1.043 GHz** |

Simulated fmax: clock period binary-searched on the worst-case vector stream (every cycle toggles all five outputs). Post-layout it works at 959 ps and fails at 955 ps (`tb_top_fmax.cir` prints 0 wrong bits, `tb_top_fmax_fail.cir` prints 3).
The PDF formula is optimistic here: it leaves out the clock-to-Q delay, which is a real part of every cycle, and the circuit fails at the period it predicts. The standard formula is slightly pessimistic, because the worst t_clk→Q and the worst tpd do not occur on the same path. **All post-layout power numbers below use the verified fmax = 1.043 GHz.**

### Q11. Power and PDP (post-layout, at fmax)

Worst-case activity: inputs alternate between the a0-launch and C0-launch vectors, so all five outputs toggle every cycle. Pavg = VDD × average supply current over 10 clock cycles.

| | Pre-layout (at its fmax) | Post-layout (at its fmax) |
|---|---|---|
| Clock | 1.185 GHz | 1.043 GHz |
| Pavg | 997.5 µW | **1072.7 µW** |
| PDP = Pavg × tpd,max | 997.5 µW × 634.6 ps = 633.0 fJ | 1072.7 µW × 707.8 ps = **759.3 fJ** |
| Energy per cycle = Pavg × T | 841.9 fJ | 1028.7 fJ |

### Q8. Schematic vs post-layout summary

| Quantity | Pre-layout | Post-layout | Change |
|---|---|---|---|
| DFF t_clk→Q (worst) | 156.9 ps | 195.8 ps | +24.8% |
| DFF setup / hold | 90 / 55 ps | 120 / 70 ps | |
| CLA alone, tpd,max | 612.9 ps | 665.3 ps | +8.5% |
| Registered adder, tpd,max | 634.6 ps | 707.8 ps | +11.5% |
| fmax (simulated) | 1.185 GHz | 1.043 GHz | -12.0% |
| Pavg at fmax | 997.5 µW | 1072.7 µW | +7.5% |
| PDP | 633.0 fJ | 759.3 fJ | +19.9% |

### Q7. Floor plan and pitches

- **Rows / vertical pitch:** standard-cell rows, 65λ tall cells; neighbouring rows are mirrored and share their Vdd or Gnd rail, so the **row pitch is 60λ (5.4 µm)**. Every cell uses the same rail positions (Gnd 0–5λ, Vdd 60–65λ), so cells abut without extra wiring.
- **Bit slices:** the CLA uses one row per bit: row *i* holds that bit's XOR (p<sub>i</sub>), NAND (g<sub>i</sub>), the prefix gate(s) and the sum XOR/XNOR (`sim/floorplan/cla4_floorplan.png`).
- **Horizontal pitch:** contacted gate pitch 8λ (contact 4λ + 1λ + poly 2λ + 1λ). Cell widths are multiples of it plus edges: INV 30λ, NAND/NOR 38λ, AOI 62λ, OAI/XNOR 66λ, XOR 65λ, DFF 103λ.
- **Routing:** metal1 inside cells, metal2 pins. Between cells, **metal4 runs horizontally and metal5 vertically** on a 7λ track pitch (3λ wire + 4λ space), with via stacks beside each pin.
- **Sizes:** `cla4` 358 × 278λ (32.2 × 25.0 µm, 806 µm²); `cla_dff` 924 × 280λ (83.2 × 25.2 µm, 2096 µm²).

## Part II: SIMD-reconfigurable 8-bit adder

**Carry-gating cell (`cgate`), 5 transistors:** a transmission gate passes Cout0 to Cin1 when SIMD_MODE = 0 (nMOS 8λ gated by SIMD_bar, pMOS 15λ gated by SIMD). An nMOS pull-down (8λ) ties Cin1 to Gnd when SIMD_MODE = 1, and a minimum inverter makes SIMD_bar. Only one pass gate sits on the carry path. The mode is static, so the inverter is off the critical path.

Cell alone (20/10 load): tpLH 28.6/29.9 ps, tpHL 31.5/33.3 ps (pre/post). In mode 1 the output stays at 0 V (max 0.22 µV).

**Layouts:** `base8` = CLA0 + CLA1 (two `cla4` instances), with CLA0's Cout wired straight to CLA1's Cin. `simd8` = the same placement plus `cgate` at the end of CLA0's top row, with the carry passing through it. The 9 outputs drive 20/10 load inverters in the testbenches. Functional check: 40 random + corner vectors are correct for the baseline, SIMD mode 0, and SIMD mode 1 (two independent 4-bit sums).

### Q3/Q4a. Worst-case delay (post-layout; pre-layout in brackets)

| | Baseline (direct) | SIMD, mode 0 (8-bit) | SIMD, mode 1 (dual 4-bit) |
|---|---|---|---|
| Cin0 → S7, A=0xFF, B=0x00, Cin0 0→1 | 1135.3 (1041.8) ps | 1243.9 (1131.6) ps | S7 does not toggle (stays 1.8 V) |
| Cin0 → S7, Cin0 1→0 | 1200.3 (1101.4) ps | 1304.7 (1188.5) ps | n/a |
| tpd,max over all measured paths | **1272.7** (1161.1) ps | **1377.4** (1248.2) ps | **692.3** (644.5) ps |

**Delay penalty (Cin0 → S7, worst edge):** Δtpd = 1304.7 − 1200.3 = **104.4 ps → 8.7 %**.
Over the whole adder (tpd,max): 1377.4 − 1272.7 = 104.7 ps (8.2 %).
The pass gate itself adds only about 30 ps. The rest of the penalty comes from the carry having to reach the gate cell and come back (longer wire, more capacitance), driven through the pass gate's on-resistance.
In mode 1 the critical path is a single 4-bit half: 692.3 ps (upper half: bit 4 generates and the carry ripples to S7).

### Q4b/Q4c. Power penalty and EDP (post-layout)

fmax for the 8-bit adder uses the standard formula with the baseline's delay: T = t_clk→Q + tpd,max(baseline) + tsetup = 195.8 + 1272.7 + 120 = 1589 ps → **629 MHz**. (The PDF formula would give 684 MHz; Part I showed that formula is optimistic.) Same frequency and same input activity (A=0xFF, B=0x00, Cin0 toggling every cycle) for all three runs; Pavg averaged over 10 cycles.

| | Pavg | vs baseline | tpd,max | EDP = Pavg × tpd² |
|---|---|---|---|---|
| Baseline (direct) | 380.3 µW | — | 1272.7 ps | 6.160e-22 J·s |
| SIMD, mode 0 | 395.6 µW | +4.0% | 1377.4 ps | 7.505e-22 J·s |
| SIMD, mode 1 | 181.7 µW | -52.2% | 692.3 ps | 8.707e-23 J·s |

**Power penalty (mode 0):** (395.6 − 380.3) / 380.3 = **4.0 %**: the gate's switching and the extra carry-wire capacitance.
**EDP:** SIMD mode 0 is +21.8 % worse than the baseline (delay enters squared). Mode 1 halves the power (-52.2%) because the upper adder stops switching, and its EDP is about 7× lower. That is the payoff of SIMD operation when 4-bit precision is enough.

**Area:** the gate cell is 83 × 69λ. The `simd8` bounding box is 2089 µm² vs 1647 µm² for `base8`, larger only because the gate cell sits beside CLA0.

## R+C post-layout extraction (wire resistance added)

All post-layout numbers above use Magic's C-only extraction (`sim/`). This section repeats every post-layout simulation with wire and contact resistance added (`sim_rc/`, method in `README.md`). Same testbenches, inputs and loads; only the netlist changes.

### Part I

| Quantity | Post-layout C only | Post-layout R+C | Change |
|---|---|---|---|
| INV tpd (tpLH / tpHL) | 58.9 (61.9 / 55.9) ps | 58.7 (61.6 / 55.7) ps | -0.4 % |
| Load INV tpd | 46.4 (50.1 / 42.7) ps | 46.3 (50.0 / 42.5) ps | -0.2 % |
| NAND2 tpd | 70.4 (81.0 / 59.8) ps | 70.2 (80.7 / 59.6) ps | -0.3 % |
| NOR2 tpd | 82.8 (78.7 / 86.8) ps | 82.6 (78.6 / 86.7) ps | -0.2 % |
| AOI21 tpd | 106.2 (111.1 / 101.3) ps | 106.2 (111.2 / 101.2) ps | 0.0 % |
| OAI21 tpd | 86.4 (65.9 / 106.9) ps | 86.5 (65.8 / 107.1) ps | +0.1 % |
| XOR tpd | 87.9 (56.3 / 119.6) ps | 88.3 (57.2 / 119.4) ps | +0.4 % |
| XNOR tpd | 101.8 (149.5 / 54.1) ps | 101.8 (149.2 / 54.3) ps | 0.0 % |
| DFF t_clk→Q, Q rising / falling | 141.8 / 195.8 ps | 142.3 / 196.3 ps | +0.3 % |
| DFF setup / hold | 120 / 70 ps | 120 / 70 ps | none |
| CLA alone (`cla4`), tpd,max | 665.3 ps | **669.3 ps** | +0.6 % |
| CLA alone, all 512 input combinations | correct | correct | |
| Registered adder tpd,max | 707.8 ps | **710.1 ps** | +0.3 % |
| Registered adder function (250 MHz) | 0 wrong bits | 0 wrong bits | |
| fmax, simulated | 959 ps → 1.043 GHz (fails at 955) | **966 ps → 1.035 GHz** (fails at 964) | -0.7 % |
| fmax, PDF formula 1/(tpd + tsetup + thold) | 1.114 GHz | 1.111 GHz | -0.3 % |
| fmax, standard 1/(t_clk→Q + tpd + tsetup) | 0.977 GHz | 0.974 GHz | -0.3 % |
| Pavg at its own fmax | 1072.7 µW | 1056.8 µW | -1.5 % |
| Energy per cycle (Pavg × T) | 1028.7 fJ | 1020.9 fJ | -0.8 % |
| PDP (Pavg × tpd,max) | 759.3 fJ | 750.5 fJ | -1.2 % |

The R+C circuit fails at the old 959 ps period (3 wrong output bits), so its power is measured at its own fmax, 966 ps (`tb_top_power_rc.cir`). Pavg is lower mainly because the clock is slower: the energy per cycle changes by only 0.8 %.

### Part II

| Quantity | Post-layout C only | Post-layout R+C |
|---|---|---|
| Gating cell tpd | 31.6 ps | 31.4 ps |
| Baseline `base8`: Cin0 → S7 / tpd,max | 1200.3 / 1272.7 ps | 1197.5 / 1270.2 ps |
| SIMD `simd8` mode 0: Cin0 → S7 / tpd,max | 1304.7 / 1377.4 ps | 1292.2 / 1364.3 ps |
| SIMD `simd8` mode 1: tpd,max | 692.3 ps | 688.1 ps |
| **Delay penalty** (Cin0 → S7) | +104.4 ps (+8.7 %) | **+94.7 ps (+7.9 %)** |
| Delay penalty (tpd,max) | +104.7 ps (+8.2 %) | +94.1 ps (+7.4 %) |
| Clock period T = t_clk→Q + tpd,max(base8) + tsetup | 1589 ps (629 MHz) | 1586 ps (630.5 MHz) |
| Pavg: base8 / simd8 mode 0 / simd8 mode 1 | 380.3 / 395.6 / 181.7 µW | 380.2 / 396.0 / 181.4 µW |
| **Power penalty** (mode 0) | +4.0 % | **+4.2 %** |
| EDP: base8 / simd8 mode 0 / simd8 mode 1 | 6.160e-22 / 7.505e-22 / 8.707e-23 J·s | 6.134e-22 / 7.371e-22 / 8.589e-23 J·s |
| **EDP penalty** (mode 0) | +21.8 % | **+20.2 %** |

### Observations

1. **Wire resistance hardly matters here.** The largest total resistance of any net is about 400 Ω (mostly polysilicon gate fingers and contacts, at 7.7 Ω/square and about 11–16 Ω per contact; metal is only 0.07–0.08 Ω/square). A switched-on transistor of these sizes has a resistance of several kΩ, so the extra RC delay is a fraction of a picosecond per stage.
2. **The R+C netlist is extracted from the flattened layout,** and flattening alone shifts some numbers slightly. Extracting the flattened cells without resistance gives a CLA delay of 664.1 ps (vs 665.3 ps from the normal extraction), base8 1261.7 ps (vs 1272.7) and simd8 1354.7 ps (vs 1377.4). Measured against that flattened C-only extraction, adding resistance increases the CLA, registered-adder and 8-bit delays by +0.7 % to +1.0 % and the single-gate delays by 0 to +0.8 %. That is the true effect of R. In Part II the flattening shift is larger than the effect of R, which is why the R+C delays there come out slightly *below* the C-only ones and the SIMD delay penalty drops from 8.7 % to 7.9 %.
3. **Conclusions are unchanged.** The critical path, the worst-case vectors, setup and hold, the functional results and the Part II trade-off (≈8 % delay, ≈4 % power, ≈20 % EDP penalty in mode 0; half the power in mode 1) are the same with or without resistance.

## Assumptions (state these in the report)

1. Cin is registered like a and b (9 input flops). The 20/10 inverter load is on each output flop's Q (Part I) and on each adder output (Part II).
2. Pre-layout netlists are generated from the extracted device list (same names and sizes), with no wiring capacitance and junction areas AD = AS = 5·W, PD = PS = 2·W + 10 (λ), the same formula as your original schematic.
3. Part II has no registers (the PDF asks for the adders driving the load inverters). fmax for its power runs uses the Part I flop numbers.
4. Cells are characterised standalone inside small tap wrappers (`layout/*_tap.mag`: the cell plus a well/substrate tap and port labels), so their bodies are tied exactly as in the full layout.

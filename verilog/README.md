# Part III (Ojaswin Mahajan, 2026122002)

| File | What it is |
|---|---|
| `cla4bit.v` | 4-bit CLA (behavioural, generate/propagate lookahead) |
| `clatop.v` | registered CLA: input flip-flops → CLA → output flip-flops |
| `simd8bit.v` | SIMD adder: CLA0, carry-gating cell, CLA1 |
| `simd8bitTop.v` | registered SIMD adder |
| `cla_tb.v`, `simd_tb.v` | testbenches |
| `cla_top.v`, `simd_top.v` | board top modules |
| `debounce.v` | button debouncer used by both tops |
| `boolean.xdc` | the Boolean master constraints file, with the lines these tops use switched on and Pmod A/B added |

## Simulation in Vivado

1. **Design sources:** `cla4bit.v`, `clatop.v`, `simd8bit.v`, `simd8bitTop.v`.
2. **Simulation sources:** `cla_tb.v`, `simd_tb.v`. Right-click one → **Set as Top**.
3. **Run Behavioral Simulation**, then in the Tcl console: `restart`, then `run all`.
4. **Expected:**
   - CLA: `PASS: 522 vectors … 0 mismatches`.
   - SIMD: `PASS: 262158 vectors … 0 mismatches`.

## Board

1. **Design sources:** the four adder files plus `debounce.v`, `cla_top.v` and `simd_top.v`.
2. **Constraints:** `boolean.xdc`.
3. **Choose the design:** **Set as Top** on `cla_top` or `simd_top`.
4. **Build and program:** **Generate Bitstream** → **Program Device**.

| | CLA (`cla_top`) | SIMD (`simd_top`) |
|---|---|---|
| A | sw[3:0] | sw[7:0] |
| B | sw[7:4] | sw[15:8] |
| **btn0** | press = toggle Cin | press = toggle Cin |
| **btn1** | **hold** = Cin keeps toggling (10 µs high, 10 µs low) | same |
| btn2 | — | press = toggle SIMD_MODE (led14) |
| LEDs | led[3:0] sum, led4 cout, led15 Cin | led[7:0] sum, led8 cout, led9 lower-half carry, led14 SIMD_MODE, led15 Cin |

### Where Cin and cout are

| Signal | Pmod nets (ports in `boolean.xdc`) | Servo header |
|---|---|---|
| **Cin** | JA1_P, JA1_N, JA2_P, JA2_N (`ja[3:0]`); JB1_P … JB2_N (`jb[3:0]`) | servo0 |
| **cout** | JA3_P, JA3_N, JA4_P, JA4_N (`ja[7:4]`); JB3_P … JB4_N (`jb[7:4]`) | servo1 |

On the Pmod socket (pins 1–6 on the top row, 7–12 on the bottom row):
- **pins 1 and 2 are Cin** and **pins 9 and 10 are cout** for both usual Pmod wirings;
- **GND is pin 5 or 11**;
- pins 6 and 12 are 3.3 V, so don't touch them.

If a pin shows nothing, try the other Pmod socket. The servo headers' signal pins are a fallback; their GND pin is on the same header.

## Oscilloscope (EDUX1052A)

1. **Connect:** CH1 to **Cin**, CH2 to **cout**, both ground clips to GND.
2. **Probes:** set each to **10:1** in the channel menu. DC coupling, **2 V/div**.
3. **Timebase:** **5 µs/div**.
4. **Trigger:** CH1, rising edge, ≈ 1.6 V.
5. **Set the inputs:**
   - CLA: A = F, B = 0 (sw[3:0] up, sw[7:4] down).
   - SIMD: A = FF, B = 00 (sw[7:0] up, sw[15:8] down).
6. **Hold btn1.** Cin becomes a square wave, and cout follows it **2 µs later**. That is two cycles of the 1 MHz adder clock: one in the input flip-flops, one in the output flip-flops.
7. **Measure:** **[Meas] → Delay (1→2)** or cursors. Press **[Single]** and save with **[Save/Recall] → PNG**.
8. **SIMD:** press **btn2** (led14 on) and hold btn1 again. cout now **stays at 0**, because the gating cell stops the carry at bit 4. That is the SIMD result.

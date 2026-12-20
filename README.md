
# 🔋 Battery Management System (BMS)
### Embedded Smartphone Mini-Project | Zynq-7000 | ZedBoard

![Vivado](https://img.shields.io/badge/Vivado-2022.2-blue)
![Vitis](https://img.shields.io/badge/Vitis-2022.2-orange)
![FPGA](https://img.shields.io/badge/FPGA-Zynq--7000-red)
![VHDL](https://img.shields.io/badge/HDL-VHDL-purple)
![Status](https://img.shields.io/badge/Status-Implementation%20Complete-success)

**Module 3 — PMIC & Li-ion 1S Battery Management**

---

# 📌 1. Project Overview

This project implements a **Battery Management System (BMS)** for a single-cell Lithium-ion battery (1S), targeting the **Zynq-7000 SoC on the ZedBoard (xc7z020clg484-1)**.

The architecture combines hardware-based battery monitoring and protection with embedded software running on the ARM processor.

### Main Features

- 🔋 Multi-stage battery charging management.
- ⚡ Constant Current (CC) and Constant Voltage (CV) charging.
- 📊 State of Charge (SOC) estimation using Coulomb Counting.
- 🛡️ Hardware protection against OV, UV, OC and OT.
- 🔄 Digital filtering of voltage, current and temperature.
- 🔗 AXI4-Lite communication between PS and PL.

---

# 🏗️ 2. System Architecture

The system uses a hardware/software co-design architecture:

- **PS7 (ARM Cortex-A9):** Executes the C application, initializes the BMS, reads registers and communicates through UART.
- **PL (FPGA):** Implements the BMS logic, including filtering, protection, charging FSM and SOC estimation.
- **AXI4-Lite:** Provides communication between the ARM processor and the custom BMS IP.

### Architecture Diagram

```text
                 ZYNQ-7000 (ZedBoard)
┌──────────────────────────┬──────────────────────────┐
│      Processing System   │   Programmable Logic     │
│          (PS7)            │          (PL)            │
│                          │                          │
│   ARM Cortex-A9           │       bms_top            │
│       │                  │          │               │
│   C Application           │    Digital Filters       │
│       │                  │          │               │
│   AXI4-Lite Master ◄─────┼──── Protection Logic     │
│       │                  │          │               │
│   XADC Interface          │      Charging FSM        │
│       │                  │          │               │
│   UART Terminal           │    Coulomb Counter       │
│                          │          │               │
│                          │    AXI4-Lite Slave       │
└──────────────────────────┴──────────────────────────┘
```

### 📸 Vivado Block Design

![Vivado Block Design](screenshots/capture5_block_design.png)

*Figure 1 — Vivado Block Design showing the Zynq Processing System, AXI interconnect and custom BMS IP.*

---

# 📂 3. Repository Structure

```text
bms-project/
│
├── README.md
├── .gitignore
│
├── vhdl/
│   ├── bms_wrapper.vhd
│   ├── bms_top.vhd
│   ├── bms_fsm.vhd
│   ├── protection.vhd
│   ├── digital_filter.vhd
│   ├── coulomb_counter.vhd
│   └── bms_axi_vhd.vhd
│
├── testbench/
│   ├── tb_bms_fsm.vhd
│   └── tb_bms_top_new.vhd
│
├── constraints/
│   └── bms_pins.xdc
│
├── software/
│   └── main.c
│
├── docs/
│   ├── rapport_complet.pdf
│   └── Presentation_BMS.pptx
│
└── screenshots/
    ├── capture1_sources.png
    ├── capture2_waveform_fsm.png
    ├── capture3_fault_ov.png
    ├── capture4_waveform_soc.png
    ├── capture5_block_design.png
    ├── capture7_timing_summary.png
    ├── capture8_drc.png
    ├── capture9_bitstream.png
    └── capture10_device.png
```

---

# 🔧 4. Hardware Implementation — IP-Soft

The custom BMS architecture is implemented using VHDL modules.

| VHDL Module | Description |
|---|---|
| `bms_wrapper.vhd` | Top-level hardware wrapper |
| `bms_top.vhd` | Main BMS architecture |
| `bms_fsm.vhd` | Battery charging FSM |
| `protection.vhd` | Hardware fault detection |
| `digital_filter.vhd` | Moving-average digital filter |
| `coulomb_counter.vhd` | SOC estimation |
| `bms_axi_vhd.vhd` | AXI4-Lite slave interface |

### 📸 Vivado Sources Hierarchy

![Vivado Sources](screenshots/capture1_sources.png)

*Figure 2 — Vivado Sources showing the top-level module and custom VHDL blocks.*

---

# 🧠 5. Battery Charging FSM

The charging controller is implemented as a Finite State Machine (FSM).

### Charging States

```text
          ┌─────────┐
          │  IDLE   │
          └────┬────┘
               │ charge_enable
               ▼
         ┌────────────┐
         │ PRECHARGE  │
         └─────┬──────┘
               │ precharge_ok
               ▼
          ┌─────────┐
          │   CC    │
          └────┬────┘
               │ cc_to_cv
               ▼
          ┌─────────┐
          │   CV    │
          └────┬────┘
               │ charge_done
               ▼
          ┌─────────┐
          │  DONE   │
          └─────────┘

          ┌─────────┐
          │  FAULT  │
          └─────────┘

OV / UV / OC / OT → FAULT
```

### State Description

| State | Function |
|---|---|
| IDLE | Waiting for charging activation |
| PRECHARGE | Initial low-current charging |
| CC | Constant Current charging |
| CV | Constant Voltage charging |
| DONE | Charging completed |
| FAULT | Fault detected; charging disabled |

### 📸 FSM Simulation

![FSM Waveform](screenshots/capture2_waveform_fsm.png)

*Figure 3 — Simulation waveform showing the transitions between charging states.*

---

# 🛡️ 6. Hardware Protection

The protection module continuously monitors battery operating conditions.

| Protection | Description | Threshold | Hysteresis |
|---|---|---:|---:|
| OV | Overvoltage | 4250 mV | 50 mV |
| UV | Undervoltage | 2800 mV | 100 mV |
| OC | Overcurrent | 2000 mA | 100 mA |
| OT | Overtemperature | 45 °C | 5 °C |

### Protection Strategy

When a critical fault is detected:

- `fault_flag` is asserted.
- `charger_en` is disabled.
- The FSM enters the `FAULT` state.
- Protection logic takes priority over normal charging transitions.

### 📸 Overvoltage Fault Simulation

![Overvoltage Fault](screenshots/capture3_fault_ov.png)

*Figure 4 — Overvoltage fault injection showing fault activation and charger shutdown.*

---

# 📊 7. Digital Filtering and SOC Estimation

### Digital Filtering

The digital filter uses a moving-average approach to reduce noise in:

- Battery voltage.
- Battery current.
- Battery temperature.

The filtering stage improves the stability of measurements used by the protection and monitoring modules.

### Coulomb Counting

The battery State of Charge is estimated using current integration.

\[
SOC(t)=SOC(0)+\frac{100}{C_{nom}}\int_0^t I(\tau)d\tau
\]

The implementation uses a simplified Coulomb Counter suitable for the project demonstration.

### 📸 SOC Simulation

![SOC Waveform](screenshots/capture4_waveform_soc.png)

*Figure 5 — Simulation waveform illustrating SOC evolution during battery charging and discharging.*

---

# 🔗 8. AXI4-Lite Register Map

The custom BMS IP communicates with the ARM processor through an AXI4-Lite interface.

| Offset | Register | Access | Description |
|---|---|---|---|
| `0x00` | `CTRL` | R/W | Bit 0: charge_enable |
| `0x04` | `V_MEAS` | R | Filtered voltage (mV) |
| `0x08` | `I_MEAS` | R | Filtered current (mA) |
| `0x0C` | `T_MEAS` | R | Filtered temperature (°C) |
| `0x10` | `SOC` | R | State of Charge (%) |
| `0x14` | `STATUS` | R | Fault and charger status |
| `0x18` | `V_RAW` | R | Raw voltage (mV) |
| `0x1C` | `T_RAW` | R | Raw temperature (°C) |

---

# 🧪 9. Simulation and Verification

Two self-checking VHDL testbenches are used to validate the design.

### Testbench 1 — FSM Verification

File: `tb_bms_fsm.vhd`

Tests:

- Charging state transitions.
- Normal operating conditions.
- Fault injection: OV, UV, OC and OT.

### Testbench 2 — Full BMS Verification

File: `tb_bms_top_new.vhd`

Tests:

- FSM integration.
- Protection logic.
- Digital filtering.
- SOC estimation.

### Expected Test Result

```text
RESULT: ALL FSM TESTS PASSED
```

---

# ⚙️ 10. FPGA Implementation Results

The design was synthesized and implemented using Vivado 2022.2.

### Timing Summary

| Metric | Value |
|---|---:|
| WNS | `inf` |
| WHS | `inf` |
| TNS | `0.000 ns` |
| THS | `0.000 ns` |
| Failing Endpoints | `0` |

*Note: Timing values should be interpreted together with the applied timing constraints and timing analysis reports.*

### 📸 Timing Summary

![Timing Summary](screenshots/capture7_timing_summary.png)

*Figure 6 — Vivado timing analysis report.*

### 📸 Design Rule Check (DRC)

![DRC Report](screenshots/capture8_drc.png)

*Figure 7 — Vivado DRC report showing the design rule check results.*

### 📸 Bitstream Generation

![Bitstream Generation](screenshots/capture9_bitstream.png)

*Figure 8 — Successful FPGA bitstream generation.*

### 📸 FPGA Device View

![FPGA Device](screenshots/capture10_device.png)

*Figure 9 — FPGA device implementation and placement view.*

---

# 🚀 11. How to Reproduce the Project

### Requirements

| Tool | Version |
|---|---|
| Vivado | 2022.2 |
| Vitis | 2022.2 |
| FPGA | Zynq-7000 XC7Z020 |
| Board | ZedBoard |
| HDL | VHDL |
| Software | C |

### Step 1 — Open Vivado

```bash
vivado BMS_Project.xpr
```

In Vivado:

1. Verify `bms_wrapper` as the top module.
2. Run Synthesis.
3. Run Implementation.
4. Check timing and DRC reports.
5. Generate Bitstream.

### Step 2 — Export Hardware

In Vivado:

1. File → Export → Export Hardware.
2. Enable Include Bitstream.
3. Export the `.xsa` file.

### Step 3 — Vitis Integration (Optional)

1. Launch Vitis 2022.2.
2. Create a Platform Project.
3. Import the exported `.xsa` file.
4. Select standalone OS.
5. Select `ps7_cortexa9_0`.
6. Create an Application Project.
7. Add `software/main.c`.
8. Build the application.

---

# ⚠️ 12. Current Limitations

- Physical hardware demonstration has not been tested on a ZedBoard.
- Vitis software integration has been prepared but not validated on hardware.
- SOC estimation uses simplified Coulomb Counting.
- No OCV-based correction or equivalent RC battery model is included.
- Real battery and sensor calibration require further validation.

---

# 📚 13. References

1. Mini-Project Brief: *Conception d'un smartphone embarqué – Version simplifiée*, September 2025.
2. Xilinx Zynq-7000 SoC Technical Reference Manual.
3. Xilinx XADC Wizard Product Guide.
4. ARM AMBA AXI Protocol Specification.
5. Vivado Design Suite Documentation.
6. Vitis Unified Software Platform Documentation.

---

# 👨‍💻 14. Author

**Zaid Hajji**

Embedded Systems Mini-Project — 2026

**Technical Areas:**
- FPGA Design
- VHDL Development
- Embedded Systems
- Zynq-7000 SoC
- Battery Management Systems
- Hardware/Software Co-Design

---

# 📄 15. License

Academic project — 2026.

Developed for educational and academic purposes.

---

⭐ **Explore the source code, simulation waveforms and FPGA implementation evidence to discover the complete BMS architecture.**

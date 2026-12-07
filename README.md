```markdown
# ECE 506 Formal Verification Project: 4-Port Round-Robin Arbiter

**Author:** Krishnavardhan Raju Godugu (PSU ID: 904179101)  
**Instructor:** Dr. Xiaoyu Song  
**Institution:** Portland State University — Department of Electrical and Computer Engineering  
**Term:** Fall 2026  

---

## 1. Project Overview

This repository contains the RTL, SystemVerilog Assertions (SVA), Tcl automation scripts, and exported verification reports for the **Formal Property Verification (FPV)** and **Automatic Extracted Property (AEP) / Superlint** analysis of a standalone 4-Port Round-Robin Arbiter (`rr_arbiter_4port.sv`).

Using **Cadence JasperGold (v2024.06p002)** and **Synopsys VC Formal (vV-2023.12-SP2-3)** on the PSU ECE Linux server (`mo.ece.pdx.edu`), this project compares:
1. **Baseline RTL (`rtl/arbiter_baseline.sv`):** Contains three intentional defects—a zero-delay combinational feedback loop, mask-exhaustion/wrap-around deadlock, and Port 0 priority lock-in causing unbounded starvation of Ports 1–3.
2. **Improved RTL (`rtl/arbiter_improved.sv`):** A dual-path, thermometer-masked round-robin arbiter that eliminates all three defects and achieves **100% unconstrained proof closure** across both tools.

---

## 2. Repository Structure

```text
.
├── rtl/
│   ├── arbiter_baseline.sv       # Buggy baseline 4-port arbiter (3 intentional defects)
│   └── arbiter_improved.sv       # Fixed dual-path thermometer-masked 4-port arbiter
├── sva/
│   ├── arbiter_sva.sv            # 4 fairness assumptions, 9 assertions, 1 reachability cover
│   └── arbiter_bind.sv           # Non-intrusive SystemVerilog bind wrapper
├── scripts/
│   ├── jg_superlint_baseline.tcl # JasperGold Superlint (LINT + AUTO_FORMAL) on baseline
│   ├── jg_superlint_improved.tcl # JasperGold Superlint (LINT + AUTO_FORMAL) on improved
│   ├── jg_fpv_baseline.tcl       # JasperGold FPV on baseline (with stopat loop isolation)
│   ├── jg_fpv_improved.tcl       # JasperGold FPV on improved (100% unconstrained)
│   ├── vcf_aep_baseline.tcl      # VC Formal Setup & AEP on baseline
│   ├── vcf_aep_improved.tcl      # VC Formal Setup & AEP on improved
│   ├── vcf_fpv_baseline.tcl      # VC Formal FPV on baseline
│   └── vcf_fpv_improved.tcl      # VC Formal FPV on improved
└── reports/                      # Auto-generated JasperGold & VC Formal verification reports

```

---

## 3. Prerequisites & Environment Notes

* **Server:** Portland State University ECE Linux cluster (`mo.ece.pdx.edu`) with Cadence JasperGold and Synopsys VC Formal loaded in your environment.
* **Path Hygiene:** Ensure the repository is cloned into a **space-free directory path** (e.g., `ECE_506/Final`). Spaces in parent directory names cause Synopsys VCS (`vcst_rtdb`) to fail with `Error-[SFCOR]`.
* **SystemVerilog-2012:** JasperGold scripts use `analyze -sv12` to support the IEEE 1800-2012 `s_eventually` liveness operator.

---

## 4. How to Run

Navigate into the `scripts/` directory first so all relative paths (`../rtl`, `../sva`, `../reports`) resolve cleanly:

```bash
cd scripts

```

### Cadence JasperGold (Superlint & FPV)

```bash
# Stage 1: Structural / AEP Analysis (unmodified RTL)
jg jg_superlint_baseline.tcl
jg jg_superlint_improved.tcl

# Stage 2: Formal Property Verification (FPV)
jg jg_fpv_baseline.tcl
jg jg_fpv_improved.tcl

```

> **Note on Baseline FPV Loop Isolation:** Running `jg_fpv_baseline.tcl` directly on the unmodified baseline RTL halts `prove -all` due to the intentional combinational feedback loop (`gnt <-> mask_eff`). To keep `arbiter_baseline.sv` untouched for Superlint/AEP while exposing the deadlock and starvation bugs in FPV, `jg_fpv_baseline.tcl` applies `stopat mask_eff` with `assume -name asm_break_combo_loop {mask_eff == mask_q}` strictly during baseline FPV. The improved run (`jg_fpv_improved.tcl`) is 100% unconstrained.

### Synopsys VC Formal (Setup/AEP & FPV with Verdi GUI)

```bash
# Stage 1: Formal Setup (Combinational Loop Check) & AEP
vcf -f vcf_aep_baseline.tcl -gui
vcf -f vcf_aep_improved.tcl -gui

# Stage 2: Formal Property Verification (FPV)
vcf -f vcf_fpv_baseline.tcl -gui
vcf -f vcf_fpv_improved.tcl -gui

```

All generated reports are automatically saved to `../reports/`.

---

## 5. Summary of Verification Results

| Verification Check | Baseline (JasperGold) | Baseline (VC Formal) | Improved (JasperGold) | Improved (VC Formal) |
| --- | --- | --- | --- | --- |
| **Combinational Loops (AEP / Setup)** | **FAIL** (`MOD_IS_FCMB`) | **FAIL** (1 Osc. / 2 Total) | **PASS** (0 Loops) | **PASS** (0 Loops) |
| **`ast_reset_state`** | Proven | Proven (NV) | Proven | Proven (NV) |
| **`ast_mutex_grant`** | Proven | Proven | Proven | Proven |
| **`ast_valid_grant`** | Proven | Proven | Proven | Proven |
| **`ast_no_deadlock`** | **CEX** (Bound 2) | **Falsified** (Depth 2) | **Proven** | **Proven** (NV) |
| **`ast_rr_rotation`** | **CEX** (Bound 2) | **Falsified** (Depth 2) | **Proven** | **Proven** (NV) |
| **`ast_live_port0`** | Proven | Proven (NV) | Proven | Proven (NV) |
| **`ast_live_port1`** | **CEX** (`1+1` Lasso) | **Falsified** (Depth 2) | **Proven** | **Proven** (NV) |
| **`ast_live_port2`** | **CEX** (`1+1` Lasso) | **Falsified** (Depth 2) | **Proven** | **Proven** (NV) |
| **`ast_live_port3`** | **CEX** (`1+1` Lasso) | **Falsified** (Depth 2) | **Proven** | **Proven** (NV) |
| **`cov_full_rr`** | **Unreachable** | **Uncoverable** | **Covered** (Depth 4) | **Covered** (Depth 4) |
| **Overall Proof Convergence** | **4/9 Assertions (44.4%)** | **4/9 Assertions (11/11 NV)** | **9/9 Proven (100%)** | **9/9 Proven (11/11 NV)** |

* **Overall 12-Property Score:** Improved from **41.7% (5/12)** on baseline to **100% (12/12)** on the improved RTL with **100% cross-tool convergence**.
* **Trade-Offs:** Adding a parallel unmasked fallback priority encoder and 2:1 output multiplexer introduces a modest combinational area increase in exchange for deadlock-free, 3-cycle-bounded round-robin fairness. In JasperGold, proving unbounded LTL liveness (`0.025 s`/port via Engine `N`) required ~2–2.5× the engine time of safety invariants (`0.000–0.013 s` via `PRE`/`Hp`).

---

## 6. Collaborators & Submission

Shared with Dr. Xiaoyu Song (`songx@pdx.edu`) and Pratibha (`pratibha@pdx.edu`) per ECE 506 final submission guidelines.

```

```

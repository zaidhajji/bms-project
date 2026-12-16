# Battery Management System (BMS) – Embedded Smartphone Mini-Project

**Module 3 : PMIC & batterie Li-ion 1S · Zynq-7000 (ZedBoard)**

## Auteur
- Zaid Hajji

## Description
Ce projet implémente un Battery Management System (BMS) pour une cellule Li-ion 1S sur ZedBoard (xc7z020clg484-1). La protection est entièrement câblée dans le PL (FPGA) pour ne jamais dépendre du logiciel.

## Architecture
- **PS7 (ARM Cortex-A9)** : exécute le code C, communique via AXI4-Lite.
- **PL (FPGA)** : contient la logique BMS :
  - `bms_fsm` : machine à états de charge (IDLE → PRECHARGE → CC → CV → DONE + FAULT)
  - `protection` : comparateurs hardware (OV, UV, OC, OT) avec hystérésis
  - `digital_filter` (×3) : filtres moyenne glissante (V, I, T)
  - `coulomb_counter` : intégration du courant → SOC
  - `bms_axi_vhd` : interface AXI4-Lite (registres CTRL, STATUS, V_MEAS, I_MEAS, T_MEAS, SOC)

## Fichiers
- `vhdl/` : code VHDL du design (IP-soft)
- `testbench/` : testbenches self-checking (`tb_bms_fsm`, `tb_bms_top_new`)
- `constraints/` : `bms_pins.xdc` (contraintes de broches)
- `software/` : code C pour Vitis (lecture/écriture des registres AXI)
- `docs/` : rapport PDF et présentation
- `screenshots/` : captures d'écran des preuves (waveforms, timing, DRC, bitstream)

## Résultats
- ✅ Synthèse : 0 erreur, 0 critical warning
- ✅ Implémentation : Complete
- ✅ Timing : WNS = inf, WHS = inf, 0 failing endpoints
- ✅ DRC : 0 violation
- ✅ Bitstream : `mon_bitstream.bit` généré avec succès
- ✅ Simulation : `tb_bms_fsm` (PASS), `tb_bms_top_new` (PASS)

## Comment reproduire
1. Ouvrir `BMS_Project.xpr` dans Vivado 2022.2.
2. Vérifier que `bms_wrapper` est le Top.
3. Lancer **Run Synthesis** → **Run Implementation** → **Generate Bitstream**.
4. Exporter le hardware : **File → Export → Export Hardware** (cocher "Include bitstream").
5. Dans Vitis 2022.2, créer une plateforme à partir du fichier `.xsa` et une application C (`software/main.c`).
6. Programmer la ZedBoard.

## Limites
- Démo hardware non testée (carte ZedBoard indisponible).
- Interface AXI partiellement testée.
- Compteur de coulombs simplifié (pas de table OCV).

## Licence
Projet académique – 2026.

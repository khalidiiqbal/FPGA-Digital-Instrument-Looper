# Build, programming and operating guide

## Board and project

- **Board:** Terasic DE1-SoC
- **FPGA:** Intel/Altera Cyclone V SoC, **5CSEMA5F31C6**
- **Clock:** CLOCK_50 at 50 MHz
- **Quartus project:** `digital_instrument_looper.qpf`
- **Top-level entity:** `digital_instrument_ms2_top`
- **VGA framebuffer:** 160×120, 3-bit RGB, University of Toronto `vga_adapter`
- **Tools:** Quartus Prime Lite (original project used 18.1), ModelSim or Icarus Verilog

## Required external hardware libraries

The repository **intentionally excludes University of Toronto-provided board interfaces**:

- PS/2: `PS2_Controller` plus `Altera_UP_PS2_Data_In` and `Altera_UP_PS2_Command_Out`;
- Audio: `Audio_Controller`, `Audio_Clock` and the `Altera_UP_Audio_*` / `Altera_UP_SYNC_FIFO` submodules;
- Codec configuration: `avconf`, `I2C_Controller`;
- VGA: `vga_adapter`, `vga_controller`, `vga_pll`, `vga_address_translator`.

Place authorized copies under `course_ip/` as referenced by `digital_instrument_looper.qsf`, or edit the corresponding paths in the QSF. Do not redistribute the original teaching-library files without permission.

## Quartus compilation and board test

1. Open `digital_instrument_looper.qpf` in Quartus.
2. Verify top-level **`digital_instrument_ms2_top`** and device **`5CSEMA5F31C6`**.
3. Ensure `rtl/input/ps2_looper_controls.v` appears in the Project Navigator and the QSF.
4. Check `constraints/de1_soc_pins.qsf` and `constraints/clock_50.sdc`. The port-level pin map is for the DE1-SoC.
5. Run **Processing → Start Compilation**. Review Fitter, timing, clock and ignored-assignment warnings before programming.
6. In **Tools → Programmer**, load the latest `output_files/digital_instrument_looper.sof`, program at 100%, then press/release KEY0.
7. Connect the PS/2 keyboard, VGA monitor and speaker/headphones to the board.

The Milestone 2 build and the subsequent final revision (with VGA text/graphics, direct editing, presets and mute controls) were demonstrated working on the DE1-SoC by the project team in December 2026. This guide remains reproducible setup documentation; local Quartus build artifacts are intentionally not version-controlled.

## Controls

### Existing FPGA switches/buttons

| Input | Use |
| --- | --- |
| KEY0 | Reset all state and erase drum patterns |
| KEY1 | Kick sound |
| KEY2 | Snare sound |
| KEY3 | Hi-hat sound |
| SW0, SW1 | Synth octave, 00=C3, 01=C4, 10=C5, 11=C6 |
| SW2 | Square (0) / triangle (1) |
| SW3 | Run (1) / Stop (0) |
| SW4 | Enable timing-based live recording, with SW3=1 and EDIT off |
| SW5 | Clear entire drum sequence on UP transition |
| SW6–SW9 | Tempo: 60 + 8×switch_value BPM, up to 180 |

### PS/2 shortcuts

| Input | Function |
| --- | --- |
| **F1** | Enter/exit EDIT mode |
| **Left/Right arrows** | Move edit cursor one step, wrapping 1↔16 |
| **Up/Down arrows** | Move editor among kick/snare/hi-hat tracks |
| **Space** | Toggle highlighted cell ON/OFF while editing |
| **F5** | Load next pattern: ROCK → DANCE → EMPTY (EDIT mode only) |
| **F2** | Mute/unmute kick playback |
| **F3** | Mute/unmute snare playback |
| **F4** | Mute/unmute hi-hat playback |

Extended PS/2 scan codes (`E0`) are handled for arrows; release (`F0`) and held-key repeats are filtered so Space does not accidentally toggle a cell repeatedly.

### Programming a beat without timing presses

1. Keep **SW3 DOWN** to stop the sequencer (optional; you can also edit while it runs).
2. Press **F1** to enter EDIT mode. The VGA state changes to **EDIT**.
3. Use **↑↓** to choose KICK, SNARE or HAT; use **←→** to choose steps 1–16.
4. Press **Space** to add or remove the highlighted drum hit.
5. Set SW3 UP to start looping. The **yellow** frame indicates the playhead while the **white** frame shows your edit cell.
6. Press **F1** again to return to LIVE mode and play synth notes over the repeated beat.
7. Use **F2/F3/F4** to selectively mute sequenced drum tracks. Press again to unmute.
8. Press **F5 in EDIT mode** to cycle preloaded patterns. **Loading replaces the current beat**, so keep any important pattern before using F5.

### VGA reading guide

The display includes the text **LOOPER**, transport state **STOP/PLAY/EDIT**, three-digit **BPM**, **REC ON/OFF**, **M:KSH** mute indicators, **NOTE** pitch label, three pixel-art drum rows with 16 steps, and a white/black piano keyboard.

- Red K / S / H in `M:KSH`: sequenced playback muted for that drum; green: unmuted.
- Colored beat cell: stored note; blue cell: no note (or muted track).
- Yellow cell outline: playback step.
- White cell outline: current edit selection.
- Green piano key: currently held synth note; the header prints its pitch with accidental and octave.

## Verilog testbenches

From the repo root, with **ModelSim/Questa**:

```tcl
do sim/run_all.do
do sim/run_milestone2.do
```

The second script includes the final `tb_ps2_looper_controls`, updated pattern-memory behavior, and final VGA pixel renderer. GitHub Actions also attempts these using Icarus Verilog on each push.

These tests exercise core custom RTL only; they do **not** replace a full Quartus timing closure check or physical FPGA verification.

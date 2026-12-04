# FPGA Digital Instrument Looper

**FPGA synthesizer · 16-step drum machine · VGA performance interface**

**Hardware:** Terasic DE1-SoC · Intel/Altera Cyclone V SoC **5CSEMA5F31C6** · 50 MHz · Verilog HDL

A real-time musical instrument built entirely with FPGA logic: a keyboard-driven DDS synth, custom kick/snare/hi-hat sounds, 16-step drum looping, live pattern recording, **direct step editing**, presets, per-track muting, and a compact pixel-art VGA interface.

> **Final status (December 2026):** The final integrated design was demonstrated operating on the DE1-SoC, including the revised VGA, step editor, drum presets, and live synthesizer. Hardware operation is reported by the project team; the repository also contains the complete RTL, Quartus setup, and automated simulation tests. Quartus-generated output files and third-party course IP are intentionally excluded.

## Features

| Feature | Status |
| --- | --- |
| 12-note PS/2 keyboard synthesizer (square/triangle DDS and octave selection) | Board-tested in MS2 |
| Live kick, snare and hi-hat synthesis and audio mixing | Board-tested in MS2 |
| 16-step drum sequencer, 60–180 BPM, event recording and automatic looping | Board-tested in MS2 |
| Direct 3×16 beat editor (F1, arrow keys, Space) | **Implemented and board-demonstrated** |
| Three presets: EMPTY, ROCK, DANCE (F5) | **Implemented and board-demonstrated** |
| Independent drum playback muting (F2, F3, F4) | **Implemented and board-demonstrated** |
| VGA text: EDIT / PLAY / STOP, REC ON/OFF, BPM, NOTE name | **Implemented and board-demonstrated** |
| 12×12 pixel-art drum icons and full piano keyboard (7 white + 5 black) | **Implemented and board-demonstrated** |

## Keyboard and board controls

### Board switches

| Control | Action |
| --- | --- |
| **KEY0** | Reset and erase current drum pattern |
| **KEY1 / KEY2 / KEY3** | Live kick / snare / hi-hat |
| **SW0–SW1** | Synth octave (C3–B3, C4–B4, C5–B5, C6–B6) |
| **SW2** | Square / triangle synth waveform |
| **SW3** | Start / stop the 16-step drum loop |
| **SW4** | Enable timing-based live drum recording (when not editing) |
| **SW5** | Clear patterns on rising edge (UP then DOWN) |
| **SW6–SW9** | Tempo in 8 BPM increments from 60 to 180 |

### PS/2 keyboard — new final controls

| Key | Action |
| --- | --- |
| **F1** | Toggle **EDIT / LIVE** mode |
| **← / →** | Move edit cursor to previous/next of 16 steps (wraps) |
| **↑ / ↓** | Select kick, snare or hi-hat row (wraps) |
| **Space** | Toggle the highlighted beat **on/off** in EDIT mode |
| **F5** | While editing, cycle **ROCK → DANCE → EMPTY**; replaces current pattern |
| **F2** | Mute/unmute kick **playback** |
| **F3** | Mute/unmute snare **playback** |
| **F4** | Mute/unmute hi-hat **playback** |

The original piano-note keyboard works in LIVE mode. In EDIT mode, the PS/2 notes are temporarily silent so the keyboard can be used for precise pattern programming. Physical KEY1–KEY3 still play the drum sounds live. Muting suppresses **sequenced** hits without erasing the stored notes or suppressing live drum button presses.

## VGA display (160×120)

The final screen is rendered entirely in Verilog using a **5×7 bitmap font**, three 12×12 drum icons, and layered piano keys. No external graphics ROM is needed.

- **LOOPER** header and **EDIT / PLAY / STOP** state.
- **BPM 060–180** in numerals, matching SW6–SW9.
- **REC ON/OFF** status; recording applies to timed live hits, not edit-mode cell toggling.
- **M:KSH** shows the three playback tracks: green = unmuted, red = muted.
- **NOTE C#4**-style live synthesizer note readout; dashes when no key is held.
- Three labeled rows: **KICK / SNARE / HAT**, each with its own 12×12 pixel-art instrument.
- Sixteen color-coded cells per row. **Yellow** shows the playback position; **white** outlines the editor cursor.
- A piano-style keyboard with seven white keys and five overlaid black keys, illuminated green when pressed.

## System layout

```mermaid
flowchart LR
    K["PS/2 scan codes"] --> E["Keyboard editor / mute controls"]
    K --> N["Live note decoder"]
    N --> SYN["DDS synthesizer"]
    E --> MEM["3 x 16-bit pattern memory"]
    SW["Run / Record / Tempo switches"] --> CLOCK["16-step clock"]
    CLOCK --> MEM
    BUTTONS["Drum buttons"] --> MEM
    MEM --> GATE["Playback mute mask"]
    GATE --> DRUM["Kick / Snare / Hi-hat"]
    BUTTONS --> DRUM
    SYN --> MIX["Digital PCM mixer"]
    DRUM --> MIX
    MIX --> AUDIO["Audio codec / speakers"]
    MEM --> VGA["Text + pixel-art VGA renderer"]
    CLOCK --> VGA
    N --> VGA
    E --> VGA
```

## Repository contents

```text
rtl/
  top/digital_instrument_ms2_top.v    FPGA integrated top
  input/
    ps2_note_decoder.v               Note mapping
    ps2_looper_controls.v            Edit arrows, Space, F1–F5
  sequencer/
    drum_step_clock.v                Sixteenth-note counter
    drum_pattern_memory.v            Recording, editing, presets
  audio/
    synth_dds.v                       Musical tone generator
    drum_audio_engine_looper.v        Live/loop triggers and mixer
    drums/                            Kick, snare, hi-hat generators
  video/vga_looper_display.v         Bitmap font, graphics, piano
sim/                                 ModelSim / Icarus testbenches
constraints/                         Board pins and clock constraint
docs/BUILD.md                        Build and keyboard instructions
docs/FINAL_SCOPE.md                  Feature-scope and validation plan
.github/workflows/verilog-tests.yml  Automated Verilog simulation
digital_instrument_looper.qpf/.qsf   Quartus project
```

The original Milestone 1 modules are retained as references.

## Build and verification

Follow [docs/BUILD.md](docs/BUILD.md) for configuration, external IP dependencies, the `digital_instrument_ms2_top` entity, simulation commands and programming.

The custom RTL is covered by unit testbenches, including controls, pattern editing, presets, drum playback and VGA pixels. **The final revision was subsequently demonstrated on the FPGA board.** The automated RTL tests also run in GitHub Actions. Generated Quartus reports and programming files are not distributed.

### External University of Toronto IP

The hardware design uses **University of Toronto-provided** `PS2_Controller`, `Audio_Controller`, `avconf` and `vga_adapter` interfaces and their helper modules. These are not part of the original instrument logic and **their source is not redistributed** in this repository; obtain compatible authorized copies separately and follow the build guide.

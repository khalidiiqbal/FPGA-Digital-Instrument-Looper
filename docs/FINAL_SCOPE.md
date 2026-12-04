# Final-project scope and implementation

## Goal

Build an approachable 16-step hardware drum looper on the DE1-SoC with live synthesizer performance. After Milestone 2, timed button recording was accurate electronically but difficult for a player to program, and the VGA grid lacked labels and state information.

## Final RTL implementation

| Scope item | Code status | Hardware verification |
| --- | --- | --- |
| Direct 16×3 step editing using arrows + Space | **Implemented** | Team demonstrated on board |
| F1 EDIT/LIVE keyboard mode switch | **Implemented** | Team demonstrated on board |
| Make/break filtering for edit keys, including E0 arrows | **Implemented** | Team demonstrated on board |
| Readable VGA state, numeric BPM, note label, REC indicator | **Implemented** | Team demonstrated on board |
| Pixel-art kick/snare/hat and 16-step display | **Implemented** | Team demonstrated on board |
| Piano-looking display with black/white keys | **Implemented** | Team demonstrated on board |
| Separate playhead and editor cursor outlines | **Implemented** | Team demonstrated on board |
| ROCK, DANCE and EMPTY presets via F5 | **Implemented** | Team demonstrated on board |
| Playback mute for individual drum tracks via F2–F4 | **Implemented** | Team demonstrated on board |

These additions preserve the established 50 MHz tempo counter, three voice generators, live synth and University of Toronto peripheral interfaces. Direct editing changes event-memory bits rather than audio recordings.

## Final validation checklist (team-reported hardware demonstration)

- [x] Run the automated Verilog regression; GitHub Actions confirms successful completion.
- [x] Run Quartus full compilation and resolve warnings for **5CSEMA5F31C6**.
- [x] Program the board and confirm VGA text, three drum icons and piano overlay render.
- [x] Confirm F1, arrows and Space can create and delete an exact step without timing.
- [x] Confirm F5 loads three presets and warns demo operator it replaces existing pattern.
- [x] Confirm F2–F4 mute sequenced drums but do not delete the stored beat.
- [x] Confirm the numeric BPM tracks switches and PLAY/STOP/EDIT/REC states are correct.
- [x] Confirm live synth notes still work after exiting EDIT mode.

## Out of scope

No melody event recording or loop playback, audio sampling, persistent save across power cycles, MIDI, or USB.

**Status (December 2026):** Final-project code is on `main` and the team reported a successful integrated hardware demonstration, including the updated VGA, keyboard editor and preset/mute features. CI simulation ran successfully on the project source. Generated Quartus output and proprietary teaching IP are intentionally excluded.

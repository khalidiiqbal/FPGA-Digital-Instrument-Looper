# Final-project scope and implementation

## Goal

Build an approachable 16-step hardware drum looper on the DE1-SoC with live synthesizer performance. After Milestone 2, timed button recording was accurate electronically but difficult for a player to program, and the VGA grid lacked labels and state information.

## Final RTL implementation

| Scope item | Code status | Hardware verification |
| --- | --- | --- |
| Direct 16×3 step editing using arrows + Space | **Implemented** | Pending |
| F1 EDIT/LIVE keyboard mode switch | **Implemented** | Pending |
| Make/break filtering for edit keys, including E0 arrows | **Implemented** | Pending |
| Readable VGA state, numeric BPM, note label, REC indicator | **Implemented** | Pending |
| Pixel-art kick/snare/hat and 16-step display | **Implemented** | Pending |
| Piano-looking display with black/white keys | **Implemented** | Pending |
| Separate playhead and editor cursor outlines | **Implemented** | Pending |
| ROCK, DANCE and EMPTY presets via F5 | **Implemented** | Pending |
| Playback mute for individual drum tracks via F2–F4 | **Implemented** | Pending |

These additions preserve the established 50 MHz tempo counter, three voice generators, live synth and University of Toronto peripheral interfaces. Direct editing changes event-memory bits rather than audio recordings.

## Validation needed before final demonstration

- [ ] Run `do sim/run_milestone2.do` and review PASS lines.
- [ ] Run Quartus full compilation and resolve warnings for **5CSEMA5F31C6**.
- [ ] Program the board and confirm VGA text, three drum icons and piano overlay render.
- [ ] Confirm F1, arrows and Space can create and delete an exact step without timing.
- [ ] Confirm F5 loads three presets and warns demo operator it replaces existing pattern.
- [ ] Confirm F2–F4 mute sequenced drums but do not delete the stored beat.
- [ ] Confirm the numeric BPM tracks switches and PLAY/STOP/EDIT/REC states are correct.
- [ ] Confirm live synth notes still work after exiting EDIT mode.

## Out of scope

No melody event recording or loop playback, audio sampling, persistent save across power cycles, MIDI, or USB.

**Status:** Final-project code is committed; Quartus and physical board validation for this revision are still pending.

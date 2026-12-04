# Development progress

## Milestone 1 — Completed on hardware

- PS/2 keyboard and 12-note DDS synthesizer.
- Kick, snare and hi-hat modules mixed with synth output.
- VGA piano-note indicators.

## Milestone 2 — Demonstrated on hardware

- 16-step rhythm counter at 60–180 BPM.
- Three 16-bit patterns, one for each drum.
- Timing-based recording via KEY1–KEY3, SW3/SW4 controls.
- Automatic drum repetition with live PS/2 synth playing over it.
- VGA grid with basic sequence indicators.

## Final project — Implemented and demonstrated on hardware

- Keyboard-driven **EDIT** mode (F1).
- Arrow-key navigation of drum lanes and sixteen beats.
- Space toggling any selected hit, eliminating timing-based programming.
- F5 preset sequencing through ROCK, DANCE and EMPTY.
- F2/F3/F4 per-track playback mute.
- 5×7 text rendering for EDIT, PLAY, STOP, REC, BPM and pitch labels.
- Kick/snare/hi-hat mini pixel-art graphics.
- True piano-shaped white and black key overlay, green on active notes.
- Different colors/outlines for edit cursor and moving playback step.

The project team demonstrated the integrated final version on the DE1-SoC, including the upgraded VGA display, editable drum patterns, presets and live synth. The source and automated simulation tests are committed on `main`. See [BUILD.md](BUILD.md) for controls and setup and [FINAL_SCOPE.md](FINAL_SCOPE.md) for final scope and the team-reported validation checklist.

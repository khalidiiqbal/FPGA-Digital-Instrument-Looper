// Final-project 160x120 VGA pixel writer for the external U of T vga_adapter.
// The entire screen is written using registered, frame-consistent state.
// All text is an on-chip 5x7 bitmap font; no external ROM or VGA asset is needed.
// Header: LOOPER, EDIT/PLAY/STOP, BPM 060..180, REC ON/OFF, M:KSH, NOTE.
// Drum grid: 16-step tracks, pixel-art instruments, moving playhead, edit cursor.
// Bottom: seven full-width white piano keys and five overlaid black keys.
module vga_looper_display (
    input wire clk,
    input wire reset,
    input wire [11:0] held_notes,
    input wire [15:0] kick_pattern,
    input wire [15:0] snare_pattern,
    input wire [15:0] hihat_pattern,
    input wire [3:0] step_index,
    input wire running,
    input wire recording,
    input wire [3:0] tempo_sel,
    input wire edit_mode,
    input wire [3:0] edit_step,
    input wire [1:0] edit_track,
    input wire [2:0] mute_mask,
    input wire note_valid,
    input wire [3:0] note_index,
    input wire [1:0] note_octave,
    output wire [7:0] x,
    output wire [6:0] y,
    output reg [2:0] colour,
    output wire plot
);
    reg drawing;
    reg [7:0] draw_x;
    reg [6:0] draw_y;
    reg [11:0] frame_keys;
    reg [15:0] frame_kick, frame_snare, frame_hihat;
    reg [3:0] frame_step, frame_tempo, frame_edit_step, frame_note;
    reg [1:0] frame_edit_track, frame_octave;
    reg [2:0] frame_mute;
    reg frame_running, frame_recording, frame_edit, frame_note_valid;

    assign x = draw_x;
    assign y = draw_y;
    assign plot = drawing;

    // One frame-buffer sweep takes 19,200 clock cycles (~0.384ms @ 50MHz).
    // Copy new input state only BETWEEN sweeps to prevent mixed frames.
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            drawing <= 1'b1;
            draw_x <= 0; draw_y <= 0;
            frame_keys <= 0;
            frame_kick <= 0; frame_snare <= 0; frame_hihat <= 0;
            frame_step <= 0; frame_tempo <= 0;
            frame_edit_step <= 0; frame_edit_track <= 0;
            frame_note <= 0; frame_octave <= 0; frame_mute <= 0;
            frame_running <= 0; frame_recording <= 0;
            frame_edit <= 0; frame_note_valid <= 0;
        end else if (drawing) begin
            if (draw_x == 8'd159) begin
                draw_x <= 0;
                if (draw_y == 7'd119)
                    drawing <= 0;
                else
                    draw_y <= draw_y + 7'd1;
            end else begin
                draw_x <= draw_x + 8'd1;
            end
        end else if (frame_keys != held_notes ||
                     frame_kick != kick_pattern ||
                     frame_snare != snare_pattern ||
                     frame_hihat != hihat_pattern ||
                     frame_step != step_index ||
                     frame_tempo != tempo_sel ||
                     frame_edit_step != edit_step ||
                     frame_edit_track != edit_track ||
                     frame_mute != mute_mask ||
                     frame_note != note_index ||
                     frame_octave != note_octave ||
                     frame_note_valid != note_valid ||
                     frame_running != running ||
                     frame_recording != recording ||
                     frame_edit != edit_mode) begin
            frame_keys <= held_notes;
            frame_kick <= kick_pattern; frame_snare <= snare_pattern;
            frame_hihat <= hihat_pattern;
            frame_step <= step_index; frame_tempo <= tempo_sel;
            frame_edit_step <= edit_step; frame_edit_track <= edit_track;
            frame_note <= note_index; frame_octave <= note_octave;
            frame_mute <= mute_mask; frame_note_valid <= note_valid;
            frame_running <= running; frame_recording <= recording;
            frame_edit <= edit_mode;
            draw_x <= 0; draw_y <= 0; drawing <= 1;
        end
    end

    // Font: 35 bits per glyph, seven rows of five bits, MSB at top left.
    function [4:0] font_row;
        input [7:0] ch;
        input [2:0] row;
        reg [34:0] bits;
        begin
            case (ch)
                "0": bits = 35'b01110_10001_10011_10101_11001_10001_01110;
                "1": bits = 35'b00100_01100_00100_00100_00100_00100_01110;
                "2": bits = 35'b01110_10001_00001_00010_00100_01000_11111;
                "3": bits = 35'b11110_00001_00001_01110_00001_00001_11110;
                "4": bits = 35'b00010_00110_01010_10010_11111_00010_00010;
                "5": bits = 35'b11111_10000_10000_11110_00001_00001_11110;
                "6": bits = 35'b01110_10000_10000_11110_10001_10001_01110;
                "7": bits = 35'b11111_00001_00010_00100_01000_01000_01000;
                "8": bits = 35'b01110_10001_10001_01110_10001_10001_01110;
                "9": bits = 35'b01110_10001_10001_01111_00001_00001_01110;
                "A": bits = 35'b01110_10001_10001_11111_10001_10001_10001;
                "B": bits = 35'b11110_10001_10001_11110_10001_10001_11110;
                "C": bits = 35'b01111_10000_10000_10000_10000_10000_01111;
                "D": bits = 35'b11110_10001_10001_10001_10001_10001_11110;
                "E": bits = 35'b11111_10000_10000_11110_10000_10000_11111;
                "F": bits = 35'b11111_10000_10000_11110_10000_10000_10000;
                "G": bits = 35'b01111_10000_10000_10111_10001_10001_01110;
                "H": bits = 35'b10001_10001_10001_11111_10001_10001_10001;
                "I": bits = 35'b11111_00100_00100_00100_00100_00100_11111;
                "J": bits = 35'b00111_00010_00010_00010_10010_10010_01100;
                "K": bits = 35'b10001_10010_10100_11000_10100_10010_10001;
                "L": bits = 35'b10000_10000_10000_10000_10000_10000_11111;
                "M": bits = 35'b10001_11011_10101_10101_10001_10001_10001;
                "N": bits = 35'b10001_11001_11001_10101_10011_10011_10001;
                "O": bits = 35'b01110_10001_10001_10001_10001_10001_01110;
                "P": bits = 35'b11110_10001_10001_11110_10000_10000_10000;
                "Q": bits = 35'b01110_10001_10001_10001_10101_10010_01101;
                "R": bits = 35'b11110_10001_10001_11110_10100_10010_10001;
                "S": bits = 35'b01111_10000_10000_01110_00001_00001_11110;
                "T": bits = 35'b11111_00100_00100_00100_00100_00100_00100;
                "U": bits = 35'b10001_10001_10001_10001_10001_10001_01110;
                "V": bits = 35'b10001_10001_10001_10001_10001_01010_00100;
                "W": bits = 35'b10001_10001_10001_10101_10101_11011_10001;
                "X": bits = 35'b10001_10001_01010_00100_01010_10001_10001;
                "Y": bits = 35'b10001_10001_01010_00100_00100_00100_00100;
                "Z": bits = 35'b11111_00001_00010_00100_01000_10000_11111;
                ":": bits = 35'b00000_00100_00100_00000_00100_00100_00000;
                "#": bits = 35'b01010_01010_11111_01010_11111_01010_01010;
                "-": bits = 35'b00000_00000_00000_11111_00000_00000_00000;
                default: bits = 35'b0;
            endcase
            font_row = bits >> ((6 - row) * 5);
        end
    endfunction

    // Exact BPM text lookup: avoids division/modulo in the pixel datapath.
    function [23:0] bpm_ascii;
        input [3:0] sel;
        begin
            case (sel)
                0: bpm_ascii = {"0","6","0"};
                1: bpm_ascii = {"0","6","8"};
                2: bpm_ascii = {"0","7","6"};
                3: bpm_ascii = {"0","8","4"};
                4: bpm_ascii = {"0","9","2"};
                5: bpm_ascii = {"1","0","0"};
                6: bpm_ascii = {"1","0","8"};
                7: bpm_ascii = {"1","1","6"};
                8: bpm_ascii = {"1","2","4"};
                9: bpm_ascii = {"1","3","2"};
                10: bpm_ascii = {"1","4","0"};
                11: bpm_ascii = {"1","4","8"};
                12: bpm_ascii = {"1","5","6"};
                13: bpm_ascii = {"1","6","4"};
                14: bpm_ascii = {"1","7","2"};
                15: bpm_ascii = {"1","8","0"};
                default: bpm_ascii = {"1","2","0"};
            endcase
        end
    endfunction

    function [7:0] digit;
        input [3:0] value;
        begin
            digit = (value <= 9) ? (8'd48 + value) : "-";
        end
    endfunction

    function [7:0] note_letter;
        input [3:0] idx;
        begin
            case (idx)
                0,1: note_letter = "C";
                2,3: note_letter = "D";
                4: note_letter = "E";
                5,6: note_letter = "F";
                7,8: note_letter = "G";
                9,10: note_letter = "A";
                11: note_letter = "B";
                default: note_letter = "-";
            endcase
        end
    endfunction

    function sharp_note;
        input [3:0] idx;
        begin
            sharp_note = (idx == 1 || idx == 3 || idx == 6 ||
                          idx == 8 || idx == 10);
        end
    endfunction

    function [3:0] white_note_index;
        input [2:0] idx;
        begin
            case (idx)
                0: white_note_index = 0;
                1: white_note_index = 2;
                2: white_note_index = 4;
                3: white_note_index = 5;
                4: white_note_index = 7;
                5: white_note_index = 9;
                default: white_note_index = 11;
            endcase
        end
    endfunction

    function [7:0] white_letter;
        input [2:0] idx;
        begin
            case (idx)
                0: white_letter = "C";
                1: white_letter = "D";
                2: white_letter = "E";
                3: white_letter = "F";
                4: white_letter = "G";
                5: white_letter = "A";
                default: white_letter = "B";
            endcase
        end
    endfunction

    // A tiny 12x12 monochrome icon ROM for each drum.
    // 0=bass drum, 1=snare drum, 2=hi-hat on stand.
    function [11:0] drum_icon;
        input [1:0] kind;
        input [3:0] row;
        begin
            drum_icon = 12'b0;
            case (kind)
                2'd0: case (row)
                    0: drum_icon=12'b000011110000;
                    1: drum_icon=12'b001100001100;
                    2: drum_icon=12'b010000000010;
                    3: drum_icon=12'b100000000001;
                    4: drum_icon=12'b100001100001;
                    5: drum_icon=12'b100010010001;
                    6: drum_icon=12'b100010010001;
                    7: drum_icon=12'b100001100001;
                    8: drum_icon=12'b100000000001;
                    9: drum_icon=12'b010000000010;
                    10:drum_icon=12'b001100001100;
                    11:drum_icon=12'b000011110000;
                    default: drum_icon=0;
                endcase
                2'd1: case (row)
                    0: drum_icon=12'b001111111100;
                    1: drum_icon=12'b010000000010;
                    2: drum_icon=12'b111111111111;
                    3: drum_icon=12'b110000000011;
                    4: drum_icon=12'b011111111110;
                    5: drum_icon=12'b001000000100;
                    6: drum_icon=12'b001000000100;
                    7: drum_icon=12'b000111111000;
                    8: drum_icon=12'b000001100000;
                    9: drum_icon=12'b000001100000;
                    10:drum_icon=12'b000010010000;
                    11:drum_icon=12'b000100001000;
                    default: drum_icon=0;
                endcase
                2'd2: case (row)
                    0: drum_icon=12'b000001100000;
                    1: drum_icon=12'b001111111100;
                    2: drum_icon=12'b111111111111;
                    3: drum_icon=12'b000011110000;
                    4: drum_icon=12'b000001100000;
                    5: drum_icon=12'b000001100000;
                    6: drum_icon=12'b000001100000;
                    7: drum_icon=12'b000001100000;
                    8: drum_icon=12'b000001100000;
                    9: drum_icon=12'b000001100000;
                    10:drum_icon=12'b000111111000;
                    11:drum_icon=12'b001000000100;
                    default: drum_icon=0;
                endcase
                default: drum_icon=0;
            endcase
        end
    endfunction

    integer i;
    reg [23:0] bpm_text;
    integer zone, char_pos, glyph_x, glyph_y;
    integer row_top, row_type, cell_x;
    integer white_idx, white_x;
    integer sharp_x;
    reg text_active;
    reg [7:0] active_char;
    reg [2:0] text_colour;
    reg [4:0] glyph_bits;
    reg [11:0] icon_bits;
    reg [15:0] row_pattern;
    reg [2:0] row_colour;
    reg [3:0] cell_step;
    reg cell_found;
    reg black_found;
    reg [3:0] black_note;

    always @(*) begin
        // Default assignments in every combinational path prevent latches.
        colour = 3'b000;
        bpm_text = bpm_ascii(frame_tempo);
        zone = -1; char_pos = 0; glyph_x = 0; glyph_y = 0;
        text_active = 0; active_char = " "; text_colour = 3'b111;
        glyph_bits = 0; icon_bits = 0;
        row_top = 0; row_type = 0; cell_x = 0;
        row_pattern = 0; row_colour = 3'b111;
        cell_step = 0; cell_found = 0;
        white_idx = 0; white_x = 0;
        sharp_x = 0; black_note = 0; black_found = 0;

        // Section dividers.
        if (draw_y == 7'd10 || draw_y == 7'd22 ||
            draw_y == 7'd82 || draw_y == 7'd89)
            colour = 3'b001;

        // 16-cell drum grid. Each step is 6px wide + 1px gap.
        // Three rows at y 33, 50, 67.
        if (draw_y >= 7'd33 && draw_y <= 7'd45) begin
            row_top=33; row_type=0; row_colour=3'b100;
            row_pattern=frame_kick;
        end else if (draw_y >= 7'd50 && draw_y <= 7'd62) begin
            row_top=50; row_type=1; row_colour=3'b101;
            row_pattern=frame_snare;
        end else if (draw_y >= 7'd67 && draw_y <= 7'd79) begin
            row_top=67; row_type=2; row_colour=3'b011;
            row_pattern=frame_hihat;
        end

        if (row_top != 0) begin
            if (draw_x >= 8'd2 && draw_x < 8'd14 &&
                draw_y >= (row_top+1)) begin
                icon_bits = drum_icon(row_type[1:0], draw_y-row_top-1);
                if (icon_bits[11-(draw_x-2)])
                    colour = row_colour;
            end
            for (i=0; i<16; i=i+1) begin
                if (draw_x >= (47+i*7) && draw_x < (53+i*7)) begin
                    cell_found = 1;
                    cell_step = i[3:0];
                    cell_x = draw_x-(47+i*7);
                end
            end
            if (cell_found) begin
                // Muted tracks are dimmed but their stored hits remain visible.
                if (row_pattern[cell_step])
                    colour = frame_mute[row_type] ? 3'b001 : row_colour;
                else
                    colour = 3'b001;
                // Outer YELLOW frame identifies the moving playhead.
                if (frame_running && frame_step == cell_step &&
                    (draw_y == row_top || draw_y == row_top+12))
                    colour = 3'b110;
                // Inner WHITE frame identifies the editor's selected cell.
                if (frame_edit && frame_edit_step == cell_step &&
                    frame_edit_track == row_type &&
                    (cell_x==0 || cell_x==5 ||
                     draw_y==row_top+1 || draw_y==row_top+11))
                    colour = 3'b111;
            end
        end

        // Full piano octave at the bottom: seven white keys with black-key
        // overlays at C#, D#, F#, G#, A#. Both key types turn green if held.
        if (draw_y >= 7'd91 && draw_y <= 7'd118 &&
            draw_x >= 8'd10 && draw_x < 8'd150) begin
            white_idx = (draw_x-10)/20;
            white_x = (draw_x-10)%20;
            colour = (white_x == 19) ? 3'b000 :
                     (frame_keys[white_note_index(white_idx[2:0])] ?
                     3'b010 : 3'b111);
        end

        if (draw_y >= 7'd91 && draw_y <= 7'd105) begin
            if (draw_x >= 25 && draw_x < 35) begin
                black_found=1; black_note=1;
            end else if (draw_x >= 45 && draw_x < 55) begin
                black_found=1; black_note=3;
            end else if (draw_x >= 85 && draw_x < 95) begin
                black_found=1; black_note=6;
            end else if (draw_x >= 105 && draw_x < 115) begin
                black_found=1; black_note=8;
            end else if (draw_x >= 125 && draw_x < 135) begin
                black_found=1; black_note=10;
            end
            if (black_found)
                colour = frame_keys[black_note] ? 3'b010 : 3'b000;
        end

        // 5x7 bitmap text overlay. 6px character cells include 1px spacing.
        if (draw_y >= 1 && draw_y <= 7) begin
            glyph_y = draw_y-1;
            if (draw_x >= 2 && draw_x < 38) begin
                zone=0; char_pos=(draw_x-2)/6; glyph_x=(draw_x-2)%6;
            end else if (draw_x >= 49 && draw_x < 73) begin
                zone=1; char_pos=(draw_x-49)/6; glyph_x=(draw_x-49)%6;
                text_colour=frame_edit ? 3'b011 :
                            (frame_running ? 3'b010 : 3'b110);
            end else if (draw_x >= 98 && draw_x < 116) begin
                zone=2; char_pos=(draw_x-98)/6; glyph_x=(draw_x-98)%6;
            end else if (draw_x >= 122 && draw_x < 140) begin
                zone=3; char_pos=(draw_x-122)/6; glyph_x=(draw_x-122)%6;
                text_colour=3'b011;
            end
        end else if (draw_y >= 13 && draw_y <= 19) begin
            glyph_y = draw_y-13;
            if (draw_x >= 2 && draw_x < 20) begin
                zone=4; char_pos=(draw_x-2)/6; glyph_x=(draw_x-2)%6;
            end else if (draw_x >= 26 && draw_x < 44) begin
                zone=5; char_pos=(draw_x-26)/6; glyph_x=(draw_x-26)%6;
                text_colour=frame_recording ? 3'b100 : 3'b011;
            end else if (draw_x >= 53 && draw_x < 65) begin
                zone=6; char_pos=(draw_x-53)/6; glyph_x=(draw_x-53)%6;
            end else if (draw_x >= 70 && draw_x < 88) begin
                zone=7; char_pos=(draw_x-70)/6; glyph_x=(draw_x-70)%6;
                text_colour=frame_mute[char_pos] ? 3'b100 : 3'b010;
            end else if (draw_x >= 96 && draw_x < 120) begin
                zone=8; char_pos=(draw_x-96)/6; glyph_x=(draw_x-96)%6;
            end else if (draw_x >= 130 && draw_x < 148) begin
                zone=9; char_pos=(draw_x-130)/6; glyph_x=(draw_x-130)%6;
                text_colour=frame_note_valid ? 3'b010 : 3'b011;
            end
        end else if (draw_y >= 24 && draw_y <= 30) begin
            glyph_y = draw_y-24;
            if (draw_x >= 47 && draw_x < 59) begin
                zone=14; char_pos=(draw_x-47)/6; glyph_x=(draw_x-47)%6;
            end else if (draw_x >= 75 && draw_x < 87) begin
                zone=15; char_pos=(draw_x-75)/6; glyph_x=(draw_x-75)%6;
            end else if (draw_x >= 103 && draw_x < 115) begin
                zone=16; char_pos=(draw_x-103)/6; glyph_x=(draw_x-103)%6;
            end else if (draw_x >= 131 && draw_x < 143) begin
                zone=17; char_pos=(draw_x-131)/6; glyph_x=(draw_x-131)%6;
            end
        end else if (draw_y >= 36 && draw_y <= 42 &&
                     draw_x >= 16 && draw_x < 40) begin
            glyph_y=draw_y-36;
            zone=10; char_pos=(draw_x-16)/6; glyph_x=(draw_x-16)%6;
        end else if (draw_y >= 53 && draw_y <= 59 &&
                     draw_x >= 16 && draw_x < 46) begin
            glyph_y=draw_y-53;
            zone=11; char_pos=(draw_x-16)/6; glyph_x=(draw_x-16)%6;
        end else if (draw_y >= 70 && draw_y <= 76 &&
                     draw_x >= 16 && draw_x < 34) begin
            glyph_y=draw_y-70;
            zone=12; char_pos=(draw_x-16)/6; glyph_x=(draw_x-16)%6;
        end else if (draw_y >= 82 && draw_y <= 88 &&
                     draw_x >= 2 && draw_x < 32) begin
            glyph_y=draw_y-82;
            zone=13; char_pos=(draw_x-2)/6; glyph_x=(draw_x-2)%6;
        end else if (draw_y >= 111 && draw_y <= 117 &&
                     draw_x >= 10 && draw_x < 150) begin
            glyph_y=draw_y-111;
            white_idx=(draw_x-10)/20;
            white_x=(draw_x-10)%20;
            if (white_x >= 7 && white_x < 12) begin
                zone=18;
                char_pos=white_idx;
                glyph_x=white_x-7;
                text_colour=3'b000;
            end
        end

        // Text character selection.
        case (zone)
            0: begin
                case (char_pos)
                    0: active_char = "L";
                    1: active_char = "O";
                    2: active_char = "O";
                    3: active_char = "P";
                    4: active_char = "E";
                    5: active_char = "R";
                    default: active_char = " ";
                endcase
            end
            2: begin
                case (char_pos)
                    0: active_char = "B";
                    1: active_char = "P";
                    2: active_char = "M";
                    default: active_char = " ";
                endcase
            end
            4: begin
                case (char_pos)
                    0: active_char = "R";
                    1: active_char = "E";
                    2: active_char = "C";
                    default: active_char = " ";
                endcase
            end
            6: begin
                case (char_pos)
                    0: active_char = "M";
                    1: active_char = ":";
                    default: active_char = " ";
                endcase
            end
            7: begin
                case (char_pos)
                    0: active_char = "K";
                    1: active_char = "S";
                    2: active_char = "H";
                    default: active_char = " ";
                endcase
            end
            8: begin
                case (char_pos)
                    0: active_char = "N";
                    1: active_char = "O";
                    2: active_char = "T";
                    3: active_char = "E";
                    default: active_char = " ";
                endcase
            end
            10: begin
                case (char_pos)
                    0: active_char = "K";
                    1: active_char = "I";
                    2: active_char = "C";
                    3: active_char = "K";
                    default: active_char = " ";
                endcase
            end
            11: begin
                case (char_pos)
                    0: active_char = "S";
                    1: active_char = "N";
                    2: active_char = "A";
                    3: active_char = "R";
                    4: active_char = "E";
                    default: active_char = " ";
                endcase
            end
            12: begin
                case (char_pos)
                    0: active_char = "H";
                    1: active_char = "A";
                    2: active_char = "T";
                    default: active_char = " ";
                endcase
            end
            13: begin
                case (char_pos)
                    0: active_char = "P";
                    1: active_char = "I";
                    2: active_char = "A";
                    3: active_char = "N";
                    4: active_char = "O";
                    default: active_char = " ";
                endcase
            end
            1: begin
                if (frame_edit) begin
                    case (char_pos)
                        0:active_char="E"; 1:active_char="D";
                        2:active_char="I"; 3:active_char="T";
                        default:active_char=" ";
                    endcase
                end else if (frame_running) begin
                    case (char_pos)
                        0:active_char="P"; 1:active_char="L";
                        2:active_char="A"; 3:active_char="Y";
                        default:active_char=" ";
                    endcase
                end else begin
                    case (char_pos)
                        0:active_char="S"; 1:active_char="T";
                        2:active_char="O"; 3:active_char="P";
                        default:active_char=" ";
                    endcase
                end
            end
            3: case (char_pos)
                0: active_char=bpm_text[23:16];
                1: active_char=bpm_text[15:8];
                2: active_char=bpm_text[7:0];
                default:active_char=" ";
            endcase
            5: begin
                if (frame_recording) begin
                    case (char_pos)
                        0:active_char="O"; 1:active_char="N";
                        default:active_char=" ";
                    endcase
                end else begin
                    case (char_pos)
                        0:active_char="O"; 1:active_char="F";
                        2:active_char="F"; default:active_char=" ";
                    endcase
                end
            end
            9: begin
                if (!frame_note_valid) begin
                    active_char="-";
                end else case (char_pos)
                    0: active_char=note_letter(frame_note);
                    1: active_char=sharp_note(frame_note) ? "#" : " ";
                    2: active_char=digit({2'b00,frame_octave}+4'd3);
                    default:active_char=" ";
                endcase
            end
            14: active_char=(char_pos==0) ? "0" : "1";
            15: active_char=(char_pos==0) ? "0" : "5";
            16: active_char=(char_pos==0) ? "0" : "9";
            17: active_char=(char_pos==0) ? "1" : "3";
            18: active_char=white_letter(char_pos[2:0]);
            default: begin end
        endcase

        if (zone >= 0 && glyph_x < 5 && glyph_y < 7) begin
            glyph_bits = font_row(active_char,glyph_y[2:0]);
            if (glyph_bits[4-glyph_x])
                colour = text_colour;
        end
    end
endmodule

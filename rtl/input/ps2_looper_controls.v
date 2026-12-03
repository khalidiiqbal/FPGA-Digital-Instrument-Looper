// Keyboard control plane for the final-project 16-step drum editor.
// Receives Set-2 scan bytes from University of Toronto PS2_Controller.
// F1: edit/live; arrows: cell selection; Space: toggle cell;
// F2/F3/F4: mute kick/snare/hat playback; F5: cycle drum presets.
// All toggles use first-make detection; Set-2 autorepeat is ignored until F0.
module ps2_looper_controls (
    input wire clk,
    input wire reset,
    input wire [7:0] scan_code,
    input wire scan_valid,
    output reg edit_mode,
    output reg [3:0] edit_step,
    output reg [1:0] edit_track,
    output reg edit_toggle,
    output reg [2:0] mute_mask,
    output reg preset_load,
    output reg [1:0] preset_index
);
    reg break_pending, extended_pending;
    reg f1_down, f2_down, f3_down, f4_down, f5_down, space_down;
    reg left_down, right_down, up_down, down_down;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            edit_mode <= 1'b0;
            edit_step <= 4'd0;
            edit_track <= 2'd0;
            edit_toggle <= 1'b0;
            mute_mask <= 3'b000;
            preset_load <= 1'b0;
            preset_index <= 2'd0;
            break_pending <= 1'b0;
            extended_pending <= 1'b0;
            f1_down <= 0; f2_down <= 0; f3_down <= 0;
            f4_down <= 0; f5_down <= 0; space_down <= 0;
            left_down <= 0; right_down <= 0;
            up_down <= 0; down_down <= 0;
        end else begin
            edit_toggle <= 1'b0;
            preset_load <= 1'b0;
            if (scan_valid) begin
                if (scan_code == 8'hE0) begin
                    extended_pending <= 1'b1;
                end else if (scan_code == 8'hF0) begin
                    break_pending <= 1'b1;
                end else begin
                    if (!extended_pending) begin
                        case (scan_code)
                            8'h05: begin // F1
                                if (break_pending) f1_down <= 0;
                                else if (!f1_down) begin
                                    f1_down <= 1;
                                    edit_mode <= !edit_mode;
                                end
                            end
                            8'h06: begin // F2, toggle kick mute
                                if (break_pending) f2_down <= 0;
                                else if (!f2_down) begin
                                    f2_down <= 1;
                                    mute_mask[0] <= !mute_mask[0];
                                end
                            end
                            8'h04: begin // F3, toggle snare mute
                                if (break_pending) f3_down <= 0;
                                else if (!f3_down) begin
                                    f3_down <= 1;
                                    mute_mask[1] <= !mute_mask[1];
                                end
                            end
                            8'h0C: begin // F4, toggle hi-hat mute
                                if (break_pending) f4_down <= 0;
                                else if (!f4_down) begin
                                    f4_down <= 1;
                                    mute_mask[2] <= !mute_mask[2];
                                end
                            end
                            8'h03: begin // F5, cycle EMPTY -> ROCK -> DANCE
                                if (break_pending) f5_down <= 0;
                                else if (!f5_down && edit_mode) begin
                                    f5_down <= 1;
                                    preset_index <= (preset_index == 2'd2) ?
                                                     2'd0 : preset_index + 2'd1;
                                    preset_load <= 1'b1;
                                end else if (!f5_down) begin
                                    f5_down <= 1;
                                end
                            end
                            8'h29: begin // Spacebar, toggle selected cell
                                if (break_pending) space_down <= 0;
                                else if (!space_down) begin
                                    space_down <= 1;
                                    if (edit_mode) edit_toggle <= 1'b1;
                                end
                            end
                            default: begin end
                        endcase
                    end else begin
                        // Extended make / break scancodes for arrow keys.
                        case (scan_code)
                            8'h6B: begin // Left
                                if (break_pending) left_down <= 0;
                                else if (!left_down) begin
                                    left_down <= 1;
                                    if (edit_mode) edit_step <= edit_step - 4'd1;
                                end
                            end
                            8'h74: begin // Right
                                if (break_pending) right_down <= 0;
                                else if (!right_down) begin
                                    right_down <= 1;
                                    if (edit_mode) edit_step <= edit_step + 4'd1;
                                end
                            end
                            8'h75: begin // Up
                                if (break_pending) up_down <= 0;
                                else if (!up_down) begin
                                    up_down <= 1;
                                    if (edit_mode)
                                        edit_track <= (edit_track == 0) ?
                                                      2'd2 : edit_track - 2'd1;
                                end
                            end
                            8'h72: begin // Down
                                if (break_pending) down_down <= 0;
                                else if (!down_down) begin
                                    down_down <= 1;
                                    if (edit_mode)
                                        edit_track <= (edit_track == 2) ?
                                                      2'd0 : edit_track + 2'd1;
                                end
                            end
                            default: begin end
                        endcase
                    end
                    break_pending <= 1'b0;
                    extended_pending <= 1'b0;
                end
            end
        end
    end
endmodule

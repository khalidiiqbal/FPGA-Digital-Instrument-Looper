// 48-bit (3 x 16) drum pattern memory with live recording and direct editing.
// Preset 0 = EMPTY, preset 1 = ROCK, preset 2 = DANCE.
// A live hit adds a note; Space in edit mode toggles exactly one selected bit.
// Clearing and preset loading take priority over editing and recording.
module drum_pattern_memory (
    input wire clk,
    input wire reset,
    input wire run,
    input wire record_enable,
    input wire clear_pulse,
    input wire [3:0] step_index,
    input wire step_tick,
    input wire [2:0] live_triggers,
    input wire edit_enable,
    input wire edit_toggle,
    input wire [1:0] edit_track,
    input wire [3:0] edit_step,
    input wire preset_load,
    input wire [1:0] preset_index,
    output reg [15:0] kick_pattern,
    output reg [15:0] snare_pattern,
    output reg [15:0] hihat_pattern,
    output wire [2:0] playback_triggers
);
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            kick_pattern <= 16'h0000;
            snare_pattern <= 16'h0000;
            hihat_pattern <= 16'h0000;
        end else if (clear_pulse) begin
            kick_pattern <= 16'h0000;
            snare_pattern <= 16'h0000;
            hihat_pattern <= 16'h0000;
        end else if (preset_load) begin
            case (preset_index)
                2'd1: begin // 4/4 rock: kick quarters, snare on 2+4, eighth hats
                    kick_pattern <= 16'h1111;
                    snare_pattern <= 16'h1010;
                    hihat_pattern <= 16'h5555;
                end
                2'd2: begin // Dance: straight kick, backbeat, sixteenth hats
                    kick_pattern <= 16'h1111;
                    snare_pattern <= 16'h1010;
                    hihat_pattern <= 16'hFFFF;
                end
                default: begin // Empty
                    kick_pattern <= 16'h0000;
                    snare_pattern <= 16'h0000;
                    hihat_pattern <= 16'h0000;
                end
            endcase
        end else if (edit_enable && edit_toggle) begin
            case (edit_track)
                2'd0: kick_pattern[edit_step] <= !kick_pattern[edit_step];
                2'd1: snare_pattern[edit_step] <= !snare_pattern[edit_step];
                2'd2: hihat_pattern[edit_step] <= !hihat_pattern[edit_step];
                default: begin end
            endcase
        end else if (run && record_enable && !edit_enable) begin
            if (live_triggers[0]) kick_pattern[step_index] <= 1'b1;
            if (live_triggers[1]) snare_pattern[step_index] <= 1'b1;
            if (live_triggers[2]) hihat_pattern[step_index] <= 1'b1;
        end
    end

    assign playback_triggers = (run && step_tick && !clear_pulse) ?
        {hihat_pattern[step_index], snare_pattern[step_index],
         kick_pattern[step_index]} : 3'b000;
endmodule

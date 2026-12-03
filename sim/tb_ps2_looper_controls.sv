`timescale 1ns/1ps
module tb_ps2_looper_controls;
    reg clk=0;
    always #5 clk=~clk;
    reg reset=1, scan_valid=0;
    reg [7:0] scan_code=0;
    wire edit_mode,edit_toggle,preset_load;
    wire [3:0] edit_step;
    wire [1:0] edit_track,preset_index;
    wire [2:0] mute_mask;

    ps2_looper_controls dut (
        .clk(clk),.reset(reset),.scan_code(scan_code),
        .scan_valid(scan_valid),.edit_mode(edit_mode),
        .edit_step(edit_step),.edit_track(edit_track),
        .edit_toggle(edit_toggle),.mute_mask(mute_mask),
        .preset_load(preset_load),.preset_index(preset_index)
    );

    task send_byte(input [7:0] b);
        begin
            @(negedge clk); scan_code=b; scan_valid=1;
            @(negedge clk); scan_valid=0;
            #1;
        end
    endtask
    task press(input [7:0] code);
        begin
            send_byte(code);
            send_byte(8'hF0);
            send_byte(code);
        end
    endtask
    task ext_press(input [7:0] code);
        begin
            send_byte(8'hE0);send_byte(code);
            send_byte(8'hE0);send_byte(8'hF0);send_byte(code);
        end
    endtask

    initial begin
        repeat(3) @(negedge clk); reset=0;
        if(edit_mode !== 0 || edit_step !== 0 ||
           edit_track !== 0 || mute_mask !== 0)
            $fatal(1,"Editor reset failed");
        send_byte(8'h05); // First F1 make
        if (edit_mode !== 1) $fatal(1,"F1 did not enter edit mode");
        send_byte(8'h05); // Auto-repeat must not toggle mode again
        if (edit_mode !== 1) $fatal(1,"F1 repeat toggled mode");
        send_byte(8'hF0); send_byte(8'h05);

        ext_press(8'h74); // right -> 1
        if (edit_step !== 1) $fatal(1,"Right arrow failed");
        ext_press(8'h6B); // left -> 0
        if (edit_step !== 0) $fatal(1,"Left arrow failed");
        ext_press(8'h75); // up wraps kick->hat
        if (edit_track !== 2) $fatal(1,"Up arrow wrap failed");
        ext_press(8'h72); // down wraps hat->kick
        if (edit_track !== 0) $fatal(1,"Down arrow wrap failed");

        send_byte(8'h29);
        if (edit_toggle !== 1) $fatal(1,"Space did not pulse");
        send_byte(8'h29); // Repeat should be ignored
        if (edit_toggle !== 0) $fatal(1,"Space repeat toggled twice");
        send_byte(8'hF0);send_byte(8'h29);

        send_byte(8'h03); // F5 cycles 0->1
        if (!preset_load || preset_index !== 1)
            $fatal(1,"F5 did not load preset 1");
        send_byte(8'hF0);send_byte(8'h03);
        send_byte(8'h03); // 1->2
        if (!preset_load || preset_index !== 2)
            $fatal(1,"F5 did not load preset 2");
        send_byte(8'hF0);send_byte(8'h03);
        send_byte(8'h03); // 2->0
        if (!preset_load || preset_index !== 0)
            $fatal(1,"F5 did not return to EMPTY");
        send_byte(8'hF0);send_byte(8'h03);

        press(8'h06); // F2
        press(8'h04); // F3
        press(8'h0C); // F4
        if (mute_mask !== 3'b111)
            $fatal(1,"All three mute toggles failed");
        press(8'h06);
        if (mute_mask !== 3'b110)
            $fatal(1,"Kick unmute failed");
        press(8'h05); // F1 exit edit mode
        if (edit_mode !== 0) $fatal(1,"F1 did not leave edit mode");
        $display("PASS tb_ps2_looper_controls: F1 mode, arrows, Space, F5 presets and mute");
        $finish;
    end
endmodule

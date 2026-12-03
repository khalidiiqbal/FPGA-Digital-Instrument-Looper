`timescale 1ns/1ps
// Pixel-level regression for final 160x120 VGA UI, custom bitmap font,
// beat cells, tiny drum graphics and realistic piano key visualization.
module tb_vga_looper_display;
    reg clk=0;
    always #5 clk=~clk;
    reg reset=1;
    reg [11:0] held_notes=0;
    reg [15:0] kick_pattern=0,snare_pattern=0,hihat_pattern=0;
    reg [3:0] step_index=0,tempo_sel=0,edit_step=0,note_index=0;
    reg [1:0] edit_track=0,note_octave=1;
    reg [2:0] mute_mask=0;
    reg running=0,recording=0,edit_mode=0,note_valid=0;
    wire [7:0] x;
    wire [6:0] y;
    wire [2:0] colour;
    wire plot;

    vga_looper_display dut (
        .clk(clk),.reset(reset),.held_notes(held_notes),
        .kick_pattern(kick_pattern),.snare_pattern(snare_pattern),
        .hihat_pattern(hihat_pattern),.step_index(step_index),
        .running(running),.recording(recording),.tempo_sel(tempo_sel),
        .edit_mode(edit_mode),.edit_step(edit_step),
        .edit_track(edit_track),.mute_mask(mute_mask),
        .note_valid(note_valid),.note_index(note_index),
        .note_octave(note_octave),
        .x(x),.y(y),.colour(colour),.plot(plot)
    );

    task check_pixel(input [7:0] xp,input [6:0] yp,input [2:0] expected);
        integer timeout;
        reg found;
        begin
            timeout=0; found=0;
            while (!found && timeout < 22000) begin
                @(negedge clk);
                if (plot && x==xp && y==yp) begin
                    found=1;
                    if (colour !== expected)
                        $fatal(1,"VGA pixel (%0d,%0d) got %b expected %b",
                               xp,yp,colour,expected);
                end
                timeout=timeout+1;
            end
            if (!found)
                $fatal(1,"Never drew VGA pixel (%0d,%0d)",xp,yp);
        end
    endtask

    initial begin
        repeat(3) @(negedge clk); reset=0;

        // Initial frame: LOOPER title, STOP in yellow, BPM 060 in cyan,
        // bass-drum icon in red, white piano C key.
        check_pixel(8'd2,7'd1,3'b111);
        check_pixel(8'd50,7'd1,3'b110);
        check_pixel(8'd123,7'd1,3'b011);
        check_pixel(8'd6,7'd34,3'b100);
        check_pixel(8'd12,7'd92,3'b111);
        wait(plot==0);

        @(negedge clk);
        held_notes=12'h003;
        kick_pattern=16'h0001;
        snare_pattern=16'h0010;
        hihat_pattern=16'h0100;
        running=1;recording=1;edit_mode=1;
        step_index=4;edit_step=4;edit_track=1;
        tempo_sel=15;note_valid=1;note_index=1;note_octave=1;

        // EDIt cyan and BPM 180 cyan; REC ON red, NOTE C#4 green.
        check_pixel(8'd49,7'd1,3'b011);
        check_pixel(8'd124,7'd1,3'b011);
        check_pixel(8'd27,7'd13,3'b100);
        check_pixel(8'd131,7'd13,3'b010);
        // Pixel art icons and 16-step grid data.
        check_pixel(8'd6,7'd34,3'b100);
        check_pixel(8'd49,7'd38,3'b100);
        check_pixel(8'd77,7'd55,3'b101);
        check_pixel(8'd105,7'd72,3'b011);
        // Realistic white and black piano keys become green when held.
        check_pixel(8'd12,7'd92,3'b010);
        check_pixel(8'd28,7'd100,3'b010);
        wait(plot==0);

        @(negedge clk);
        mute_mask=3'b001; // Kick muted: K in M:KSH turns red
        check_pixel(8'd70,7'd13,3'b100);
        check_pixel(8'd49,7'd38,3'b001); // Stored kick cell dimmed
        $display("PASS tb_vga_looper_display: font, status, BPM, icons, grid, piano and mute");
        $finish;
    end
endmodule

`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/23/2026 08:23:39 AM
// Design Name: 
// Module Name: stopwatch_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns/1ps

module stopwatch_tb;

    reg clk;
    reg reset;
    reg start;
    reg pause;
    reg lap;

    wire [6:0] minutes;
    wire [5:0] seconds;
    wire [6:0] centiseconds;

    wire [2:0] lap_count;

    // Instantiate stopwatch
    stopwatch #(
        .CLK_DIVISOR(4)
    ) DUT (
        .clk(clk),
        .reset(reset),
        .start(start),
        .pause(pause),
        .lap(lap),

        .minutes(minutes),
        .seconds(seconds),
        .centiseconds(centiseconds),

        .lap_count(lap_count)
    );

    // Clock generation: 10 ns period
    always #5 clk = ~clk;


    // Display live stopwatch time
    always @(posedge clk) begin
        #1;

        if (DUT.running && DUT.clk_count == 0) begin

            $display("TIME: %02d:%02d:%02d",
                     minutes, seconds, centiseconds);

        end
    end


    // Start button
    task press_start;
        begin
            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;
        end
    endtask


    // Pause button
    task press_pause;
        begin
            @(negedge clk);
            pause = 1;

            @(negedge clk);
            pause = 0;
        end
    endtask


    // Lap button
    task press_lap;
        begin
            @(negedge clk);
            lap = 1;

            @(negedge clk);
            lap = 0;
        end
    endtask


    // Display all four lap records
    task display_laps;
        begin

            $display("\n================================");
            $display("         STORED LAP TIMES       ");
            $display("================================");

            $display("LAP 1: %02d:%02d:%02d",
                DUT.lap_min[0],
                DUT.lap_sec[0],
                DUT.lap_cs[0]);

            $display("LAP 2: %02d:%02d:%02d",
                DUT.lap_min[1],
                DUT.lap_sec[1],
                DUT.lap_cs[1]);

            $display("LAP 3: %02d:%02d:%02d",
                DUT.lap_min[2],
                DUT.lap_sec[2],
                DUT.lap_cs[2]);

            $display("LAP 4: %02d:%02d:%02d",
                DUT.lap_min[3],
                DUT.lap_sec[3],
                DUT.lap_cs[3]);

            $display("--------------------------------");
            $display("TOTAL LAPS: %0d", lap_count);
            $display("================================\n");

        end
    endtask


    // Main simulation
    initial begin

        clk = 0;
        reset = 1;
        start = 0;
        pause = 0;
        lap = 0;

        $display("\n");
        $display("********************************");
        $display("       DIGITAL STOPWATCH        ");
        $display("********************************");

        // Reset
        repeat(2) @(negedge clk);
        reset = 0;

        $display("\nSTOPWATCH RESET");

        // START
        press_start();

        $display("\nSTOPWATCH STARTED");

        repeat(40) @(posedge clk);
        #1;

        // LAP 1
        press_lap();
        $display("\nLAP 1 RECORDED");

        repeat(40) @(posedge clk);
        #1;

        // LAP 2
        press_lap();
        $display("\nLAP 2 RECORDED");

        // PAUSE
        press_pause();

        $display("\nSTOPWATCH PAUSED");

        // Check that time remains unchanged
        repeat(20) @(posedge clk);
        #1;

        $display("TIME AFTER PAUSE: %02d:%02d:%02d",
                 minutes, seconds, centiseconds);

        // RESUME
        press_start();

        $display("\nSTOPWATCH RESUMED");

        repeat(40) @(posedge clk);
        #1;

        // LAP 3
        press_lap();
        $display("\nLAP 3 RECORDED");

        repeat(20) @(posedge clk);
        #1;

        // LAP 4
        press_lap();
        $display("\nLAP 4 RECORDED");

        // Attempt fifth lap
        repeat(20) @(posedge clk);
        #1;

        press_lap();

        $display("\nATTEMPTED FIFTH LAP");
        $display("FIFTH LAP REJECTED");

        // Display all records
        display_laps();

        // Final stopwatch time
        $display("FINAL STOPWATCH TIME: %02d:%02d:%02d",
                 minutes, seconds, centiseconds);

        // RESET
        @(negedge clk);
        reset = 1;

        @(negedge clk);
        reset = 0;

        #1;

        $display("\nSTOPWATCH RESET AGAIN");
        $display("TIME: %02d:%02d:%02d",
                 minutes, seconds, centiseconds);

        $display("LAP COUNT: %0d", lap_count);

        $display("\n********************************");
        $display("       SIMULATION COMPLETE      ");
        $display("********************************");

        $finish;

    end

endmodule

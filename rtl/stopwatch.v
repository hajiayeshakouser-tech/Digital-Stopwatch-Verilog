`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/23/2026 08:22:38 AM
// Design Name: 
// Module Name: stopwatch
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

module stopwatch #(
    parameter CLK_DIVISOR = 4
)(
    input clk,
    input reset,
    input start,
    input pause,
    input lap,

    output reg [6:0] minutes,
    output reg [5:0] seconds,
    output reg [6:0] centiseconds,

    output reg [2:0] lap_count
);

    // Control register
    reg running;

    // Clock divider
    reg [31:0] clk_count;

    // Four lap memories
    reg [6:0] lap_min [0:3];
    reg [5:0] lap_sec [0:3];
    reg [6:0] lap_cs [0:3];

    integer i;

    always @(posedge clk) begin

        if (reset) begin

            running <= 0;
            clk_count <= 0;

            minutes <= 0;
            seconds <= 0;
            centiseconds <= 0;

            lap_count <= 0;

            for (i = 0; i < 4; i = i + 1) begin
                lap_min[i] <= 0;
                lap_sec[i] <= 0;
                lap_cs[i] <= 0;
            end

        end

        else begin

            // Start and pause control
            if (pause)
                running <= 0;

            else if (start)
                running <= 1;

            // Stopwatch counting
            if (running && !pause) begin

                if (clk_count == CLK_DIVISOR - 1) begin

                    clk_count <= 0;

                    if (centiseconds == 99) begin

                        centiseconds <= 0;

                        if (seconds == 59) begin

                            seconds <= 0;

                            if (minutes == 99)
                                minutes <= 0;
                            else
                                minutes <= minutes + 1;

                        end

                        else begin
                            seconds <= seconds + 1;
                        end

                    end

                    else begin
                        centiseconds <= centiseconds + 1;
                    end

                end

                else begin
                    clk_count <= clk_count + 1;
                end

            end

            // Lap recording
            if (lap && running && lap_count < 4) begin

                lap_min[lap_count] <= minutes;
                lap_sec[lap_count] <= seconds;
                lap_cs[lap_count] <= centiseconds;

                lap_count <= lap_count + 1;

            end

        end

    end

endmodule

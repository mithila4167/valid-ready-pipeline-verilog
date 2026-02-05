`timescale 1ns/1ps

module tb_pipe_stage;

parameter WIDTH = 32;
parameter DEPTH = 2048;

//--------------------------------------------------
// Clock
//--------------------------------------------------
reg clk = 0;
always #5 clk = ~clk;

//--------------------------------------------------
// DUT signals
//--------------------------------------------------
reg rst_n;
reg flush;
reg enable;

reg in_valid;
wire in_ready;
reg [WIDTH-1:0] in_data;

wire out_valid;
reg out_ready;
wire [WIDTH-1:0] out_data;

//--------------------------------------------------
// Instantiate DUT
//--------------------------------------------------
pipe_stage #(.WIDTH(WIDTH)) dut (
.clk(clk),
.rst_n(rst_n),
.flush(flush),
.enable(enable),
.in_valid(in_valid),
.in_ready(in_ready),
.in_data(in_data),
.out_valid(out_valid),
.out_ready(out_ready),
.out_data(out_data)
);

//==================================================
// SCOREBOARD (Functional Correctness)
//==================================================
reg [WIDTH-1:0] sb_mem [0:DEPTH-1];
integer wr_ptr = 0;
integer rd_ptr = 0;
integer sent_count = 0;
integer recv_count = 0;

//==================================================
// LATENCY MONITOR (Performance Characterization)
//==================================================
integer cycle = 0;
always @(posedge clk) cycle = cycle + 1;

integer enter_cycle [0:DEPTH-1];
integer latency;
integer min_lat = 999999;
integer max_lat = 0;
integer total_lat = 0;

//==================================================
// RANDOM GENERATORS
//==================================================
task drive_input;
begin
if ($random % 3 != 0) begin
in_valid = 1;
in_data  = $random;
end
else
in_valid = 0;
end
endtask

task drive_output_ready;
begin
out_ready = $random % 2;
end
endtask

task drive_flush;
begin
if ($random % 40 == 0)
flush = 1;
else
flush = 0;
end
endtask

//==================================================
// PUSH INTO SCOREBOARD
//==================================================
always @(posedge clk) begin
if (rst_n && enable && in_valid && in_ready && !flush) begin
sb_mem[wr_ptr] <= in_data;
enter_cycle[wr_ptr] = cycle;   // timestamp
wr_ptr = wr_ptr + 1;
sent_count = sent_count + 1;
end
end

//==================================================
// POP + CHECK + LATENCY MEASURE
//==================================================
always @(posedge clk) begin
if (rst_n && out_valid && out_ready) begin


// Protocol safety
if (rd_ptr == wr_ptr) begin
    $display("ERROR: Output without input @%0t", $time);
    $finish;
end

// Functional correctness
if (out_data !== sb_mem[rd_ptr]) begin
    $display("ERROR: DATA MISMATCH time=%t exp=%h got=%h",
              $time, sb_mem[rd_ptr], out_data);
    $finish;
end

// Latency measurement
latency = cycle - enter_cycle[rd_ptr];
if (latency < min_lat) min_lat = latency;
if (latency > max_lat) max_lat = latency;
total_lat = total_lat + latency;

rd_ptr = rd_ptr + 1;
recv_count = recv_count + 1;


end
end

//==================================================
// TEST SEQUENCE
//==================================================
integer i;

initial begin
rst_n = 0;
enable = 1;
in_valid = 0;
out_ready = 0;
flush = 0;

repeat(5) @(posedge clk);
rst_n = 1;

// random traffic
for (i=0; i<1000; i=i+1) begin
@(posedge clk);
drive_input;
drive_output_ready;
drive_flush;
end

// drain
in_valid = 0;
out_ready = 1;
flush = 0;
repeat(30) @(posedge clk);

//==================================================
// RESULTS
//==================================================
if (rd_ptr == wr_ptr) begin
$display("TEST PASSED sent=%0d received=%0d", sent_count, recv_count);
$display("Latency: min=%0d max=%0d avg=%0f",
min_lat, max_lat, total_lat*1.0/recv_count);
end
else
$display("TEST FAILED remaining=%0d", wr_ptr-rd_ptr);

$finish;
end

endmodule

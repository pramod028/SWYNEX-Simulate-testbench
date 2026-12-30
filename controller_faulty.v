`timescale 1ns/1ns
// Faulty copy, only used to show that the testbench detects errors
module controller (
    input  wire reset, enable, input_a, input_b,
    output wire out
);
    assign out = enable & input_a & input_b;  // DELIBERATE BUG: reset ignored
endmodule

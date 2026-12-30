`timescale 1ns/1ns
// Design under test, carried over from Task 2
module controller (
    input  wire reset, enable, input_a, input_b,
    output wire out
);
    assign out = ~reset & enable & input_a & input_b;
endmodule

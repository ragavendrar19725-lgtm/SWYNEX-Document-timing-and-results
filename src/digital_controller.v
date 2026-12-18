// digital_controller.v
// SWYNEX VLSI Design Internship - Task 2: Write Verilog
//
// Small synthesizable combinational logic module for the simulated
// digital controller project.
//
// Function (derived from the supplied practice-data.csv truth table):
//   output_y = 1 only when reset = 0, enable = 1, input_a = 1, input_b = 1
//   output_y = 0 in every other case
//
// In words: reset has the highest priority and forces the output low.
// When the controller is not in reset, the output goes high only when
// the controller is enabled AND both inputs are high.

module digital_controller (
    input  wire reset,    // active-high reset, highest priority
    input  wire enable,   // controller enable
    input  wire input_a,  // first condition input
    input  wire input_b,  // second condition input
    output wire output_y  // controller output
);

    assign output_y = (~reset) & enable & input_a & input_b;

endmodule

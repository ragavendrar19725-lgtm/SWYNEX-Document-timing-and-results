// digital_controller_tb.v
// SWYNEX VLSI Design Internship - Task 3: Simulate testbench
//
// Self-checking testbench for the digital_controller module from Task 2.
// It simulates three groups of cases and compares the observed output
// against a golden reference model for every single check:
//   1. All 16 supplied practice cases (T01-T16) from practice-data.csv
//   2. Directed scenario sequences (reset assertion/release, enable
//      toggling, input changes while enabled) - synthetic examples
//   3. 200 pseudo-random input combinations (synthetic, fixed seed)
// Functional coverage is counted for every input combination and for
// output_y = 0 and output_y = 1, and reported at the end.

`timescale 1ns/1ps

module digital_controller_tb;

    reg  reset, enable, input_a, input_b;
    wire output_y;

    integer checks, errors, i, seed;
    reg expected;
    reg [0:15] expected_table;
    integer combo_seen [0:15];
    integer out0_seen, out1_seen, covered;

    digital_controller dut (
        .reset    (reset),
        .enable   (enable),
        .input_a  (input_a),
        .input_b  (input_b),
        .output_y (output_y)
    );

    // Golden reference model: the Task 2 specification.
    function ref_model;
        input r, e, a, b;
        begin
            ref_model = (~r) & e & a & b;
        end
    endfunction

    task apply_and_check;
        input [127:0] case_name;
        input r, e, a, b;
        begin
            {reset, enable, input_a, input_b} = {r, e, a, b};
            #10;
            expected = ref_model(r, e, a, b);
            checks = checks + 1;
            combo_seen[{r, e, a, b}] = combo_seen[{r, e, a, b}] + 1;
            if (output_y === 1'b0) out0_seen = out0_seen + 1;
            if (output_y === 1'b1) out1_seen = out1_seen + 1;
            if (output_y === expected) begin
                $display("%0s reset=%b enable=%b input_a=%b input_b=%b expected=%b observed=%b PASS",
                         case_name, r, e, a, b, expected, output_y);
            end else begin
                errors = errors + 1;
                $display("%0s reset=%b enable=%b input_a=%b input_b=%b expected=%b observed=%b FAIL",
                         case_name, r, e, a, b, expected, output_y);
            end
        end
    endtask

    initial begin
        $dumpfile("evidence/digital_controller_tb.vcd");
        $dumpvars(0, digital_controller_tb);
        checks = 0; errors = 0; out0_seen = 0; out1_seen = 0;
        for (i = 0; i < 16; i = i + 1) combo_seen[i] = 0;
        expected_table = 16'b0000_0001_0000_0000;

        $display("=== Group 1: supplied practice cases T01-T16 ===");
        for (i = 0; i < 16; i = i + 1) begin
            {reset, enable, input_a, input_b} = i[3:0];
            #10;
            checks = checks + 1;
            combo_seen[i] = combo_seen[i] + 1;
            if (output_y === 1'b0) out0_seen = out0_seen + 1;
            if (output_y === 1'b1) out1_seen = out1_seen + 1;
            if (output_y === expected_table[i])
                $display("T%02d reset=%b enable=%b input_a=%b input_b=%b expected=%b observed=%b PASS",
                         i + 1, reset, enable, input_a, input_b, expected_table[i], output_y);
            else begin
                errors = errors + 1;
                $display("T%02d reset=%b enable=%b input_a=%b input_b=%b expected=%b observed=%b FAIL",
                         i + 1, reset, enable, input_a, input_b, expected_table[i], output_y);
            end
        end

        $display("=== Group 2: directed scenarios (synthetic) ===");
        apply_and_check("S01_idle",            0,0,0,0);
        apply_and_check("S02_enable_only",     0,1,0,0);
        apply_and_check("S03_a_only",          0,1,1,0);
        apply_and_check("S04_both_on",         0,1,1,1);
        apply_and_check("S05_reset_assert",    1,1,1,1);
        apply_and_check("S06_reset_release",   0,1,1,1);
        apply_and_check("S07_disable",         0,0,1,1);
        apply_and_check("S08_reenable",        0,1,1,1);
        apply_and_check("S09_drop_a",          0,1,0,1);
        apply_and_check("S10_drop_b",          0,1,1,0);
        apply_and_check("S11_reset_idle",      1,0,0,0);
        apply_and_check("S12_back_to_on",      0,1,1,1);

        $display("=== Group 3: 200 pseudo-random cases (synthetic, seed 42) ===");
        seed = 42;
        for (i = 0; i < 200; i = i + 1) begin
            apply_and_check("RAND", $random(seed), $random(seed),
                            $random(seed), $random(seed));
        end

        covered = 0;
        for (i = 0; i < 16; i = i + 1)
            if (combo_seen[i] > 0) covered = covered + 1;

        $display("=== Summary ===");
        $display("Total checks: %0d, errors: %0d", checks, errors);
        $display("Input combination coverage: %0d of 16 (%.1f%%)",
                 covered, covered * 100.0 / 16.0);
        $display("output_y=0 seen %0d times, output_y=1 seen %0d times",
                 out0_seen, out1_seen);
        if (errors == 0)
            $display("ALL %0d TESTS PASSED", checks);
        else
            $display("%0d OF %0d TESTS FAILED", errors, checks);
        $finish;
    end

endmodule

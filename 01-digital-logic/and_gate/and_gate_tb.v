`timescale 1ns/1ps

module and_gate_tb;
    // Procedural stimulus uses reg; the DUT drives the output wire.
    reg a;
    reg b;
    wire y;
    integer tests_passed;

    and_gate dut (
        .a(a),
        .b(b),
        .y(y)
    );

    task check;
        input test_a;
        input test_b;
        input expected_y;
        begin
            a = test_a;
            b = test_b;
            #1; // Allow the combinational logic to settle before sampling.

            // Case inequality also catches unknown (x) and high-impedance (z).
            if (y !== expected_y) begin
                $fatal(1, "FAIL: a=%b b=%b y=%b expected=%b",
                       a, b, y, expected_y);
            end

            tests_passed = tests_passed + 1;
            $display("PASS: a=%b b=%b y=%b expected=%b",
                     a, b, y, expected_y);
        end
    endtask

    initial begin
        tests_passed = 0;

        // Explicit expected values from the AND truth table.
        check(1'b0, 1'b0, 1'b0);
        check(1'b0, 1'b1, 1'b0);
        check(1'b1, 1'b0, 1'b0);
        check(1'b1, 1'b1, 1'b1);

        $display("PASS: all %0d AND-gate test cases passed.", tests_passed);
        $finish;
    end
endmodule

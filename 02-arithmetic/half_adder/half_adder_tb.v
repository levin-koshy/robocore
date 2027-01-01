`timescale 1ns/1ps

module half_adder_tb;
    reg a;
    reg b;
    wire sum;
    wire carry;
    integer tests_passed;

    half_adder dut (
        .a(a),
        .b(b),
        .sum(sum),
        .carry(carry)
    );

    task check;
        input test_a;
        input test_b;
        input expected_sum;
        input expected_carry;
        begin
            a = test_a;
            b = test_b;
            #1; // Let the combinational outputs settle before sampling.

            // Fail if either output is incorrect, unknown, or high-impedance.
            if ((sum !== expected_sum) || (carry !== expected_carry)) begin
                $fatal(1, "FAIL: a=%b b=%b sum=%b carry=%b expected_sum=%b expected_carry=%b",
                       a, b, sum, carry, expected_sum, expected_carry);
            end

            tests_passed = tests_passed + 1;
            $display("PASS: a=%b b=%b sum=%b carry=%b",
                     a, b, sum, carry);
        end
    endtask

    initial begin
        tests_passed = 0;

        // Arguments: a, b, expected_sum, expected_carry.
        check(1'b0, 1'b0, 1'b0, 1'b0);
        check(1'b0, 1'b1, 1'b1, 1'b0);
        check(1'b1, 1'b0, 1'b1, 1'b0);
        check(1'b1, 1'b1, 1'b0, 1'b1);

        $display("PASS: all %0d half-adder test cases passed (sum and carry checked).", tests_passed);
        $finish;
    end
endmodule

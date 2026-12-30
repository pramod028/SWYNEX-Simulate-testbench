`timescale 1ns/1ns
// Self-checking testbench: reads cases from CSV, compares, writes results.
// An empty input field is driven as x and reported, never replaced by 0 or 1.
module tb_controller;
    reg reset, enable, input_a, input_b;
    wire out;
    integer out_fd, passed, failed;

    controller dut (.reset(reset), .enable(enable), .input_a(input_a),
                    .input_b(input_b), .out(out));

    // Read one CSV field into a single character; "-" means empty
    task read_field(input integer fd, output [7:0] ch, output integer last);
        integer c;
        begin
            ch = "-"; last = 0;
            c = $fgetc(fd);
            while (c != "," && c != 10 && c != -1) begin
                if (c != 13) ch = c;
                c = $fgetc(fd);
            end
            if (c != ",") last = 1;
        end
    endtask

    function to_bit(input [7:0] ch);
        case (ch)
            "0": to_bit = 1'b0;
            "1": to_bit = 1'b1;
            "z": to_bit = 1'bz;
            default: to_bit = 1'bx;
        endcase
    endfunction

    task run_file(input integer fd);
        integer c, last, i;
        reg [8*3-1:0] id;
        reg [7:0] f [0:4];
        reg expected;
        begin
            c = $fgetc(fd);                                  // skip header
            while (c != 10 && c != -1) c = $fgetc(fd);
            c = $fgetc(fd);
            while (c != -1) begin
                id = 0;
                while (c != "," && c != -1) begin id = {id[15:0], c[7:0]}; c = $fgetc(fd); end
                for (i = 0; i < 5; i = i + 1) read_field(fd, f[i], last);

                reset = to_bit(f[0]); enable = to_bit(f[1]);
                input_a = to_bit(f[2]); input_b = to_bit(f[3]);
                expected = to_bit(f[4]);
                #10;
                if (f[0] == "-" || f[1] == "-" || f[2] == "-" || f[3] == "-")
                    $display("NOTE %0s: empty input field, driven as x", id);
                if (out === expected) passed = passed + 1; else failed = failed + 1;
                $display("%0s r=%b en=%b a=%b b=%b expected=%b observed=%b %0s",
                         id, reset, enable, input_a, input_b, expected, out,
                         (out === expected) ? "PASS" : "FAIL");
                $fdisplay(out_fd, "%0s,%b,%b,%b,%b,%b,%b,%0s",
                          id, reset, enable, input_a, input_b, expected, out,
                          (out === expected) ? "PASS" : "FAIL");
                c = $fgetc(fd);
            end
            $fclose(fd);
        end
    endtask

    integer fd1, fd2;
    initial begin
        passed = 0; failed = 0;
        fd1 = $fopen("practice-data.csv", "r");
        fd2 = $fopen("synthetic-cases.csv", "r");
        out_fd = $fopen("results.csv", "w");
        if (fd1 == 0 || fd2 == 0 || out_fd == 0) begin
            $display("ERROR: cannot open CSV files");
            $finish;
        end
        $fdisplay(out_fd, "case_id,reset,enable,input_a,input_b,expected,observed,pass_fail");
        run_file(fd1);
        run_file(fd2);
        $fclose(out_fd);
        $display("TOTAL: %0d passed, %0d failed", passed, failed);
        $finish;
    end
endmodule

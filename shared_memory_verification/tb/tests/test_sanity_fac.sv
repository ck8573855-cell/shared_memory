// test_sanity_fac — Basic FAC write @ 80MHz + read back (uses verification agents)

`timescale 1ns / 1ps

import shared_memory_pkg::*;

task automatic test_sanity_fac(verification_env env, output int pass_count, output int fail_count);
    logic [31:0] wr_data;
    logic [31:0] rd_data;
    logic [31:0] base_addr;

    $display("\n=== TEST: test_sanity_fac (with agents) ===");

    base_addr = 32'h00000010;
    wr_data   = 32'hDEADBEEF;

    env.select_interface(SEL_FAC);
    env.fac.write_word(base_addr, wr_data);
    env.wait_idle();
    env.reader.read_word(base_addr, rd_data);

    if (rd_data === wr_data) begin
        $display("[PASS] FAC write/read: wrote %0h, read %0h", wr_data, rd_data);
        pass_count++;
    end else begin
        $error("[FAIL] FAC write/read mismatch: wrote %0h, read %0h", wr_data, rd_data);
        fail_count++;
    end

    // Burst of 4 words via FAC agent
    begin
        logic [31:0] burst_wr [4];
        logic [31:0] burst_rd [4];
        int i;

        burst_wr[0] = 32'h11111111;
        burst_wr[1] = 32'h22222222;
        burst_wr[2] = 32'h33333333;
        burst_wr[3] = 32'h44444444;

        env.fac.write_burst(32'h00000020, burst_wr, 4);
        env.wait_idle();
        env.reader.read_burst(32'h00000020, burst_rd, 4);

        for (i = 0; i < 4; i++) begin
            if (burst_rd[i] === burst_wr[i]) begin
                $display("[PASS] FAC burst[%0d]: %0h", i, burst_rd[i]);
                pass_count++;
            end else begin
                $error("[FAIL] FAC burst[%0d]: exp %0h got %0h", i, burst_wr[i], burst_rd[i]);
                fail_count++;
            end
        end
    end

    $display("=== test_sanity_fac done: pass=%0d fail=%0d ===\n", pass_count, fail_count);
endtask

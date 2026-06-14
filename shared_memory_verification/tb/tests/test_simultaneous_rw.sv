// test_simultaneous_rw — concurrent write and read on non-overlapping addresses

`timescale 1ns / 1ps

import shared_memory_pkg::*;

task automatic test_simultaneous_rw(shared_memory_vip vip, output int pass_count, output int fail_count);
    logic [31:0] rd_data;
    logic [31:0] wr_addr;
    logic [31:0] rd_addr;
    logic [31:0] wr_val;

    $display("\n=== TEST: test_simultaneous_rw ===");

    wr_addr = 32'h00000400;
    rd_addr = 32'h00000480;
    wr_val  = 32'h51004000;

    // Preload read address with known data via FAC
    vip.select_interface(SEL_FAC);
    vip.fac_write_word(rd_addr, 32'hPRELOADED);
    vip.wait_idle();

    fork
        begin
            vip.fac_write_word(wr_addr, wr_val);
        end
        begin
            repeat (5) @(posedge vip.mem_clk);
            vip.mem_read_word(rd_addr, rd_data);
        end
    join

    vip.mem_read_word(wr_addr, rd_data);
    if (rd_data === wr_val) begin
        $display("[PASS] Write address retained after concurrent R/W");
        pass_count++;
    end else begin
        $error("[FAIL] Write data after concurrent R/W: exp %0h got %0h", wr_val, rd_data);
        fail_count++;
    end

    $display("=== test_simultaneous_rw done: pass=%0d fail=%0d ===\n", pass_count, fail_count);
endtask

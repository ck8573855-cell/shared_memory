// test_reset_during_write — async reset during active write, recovery to Idle

`timescale 1ns / 1ps

import shared_memory_pkg::*;

task automatic test_reset_during_write(shared_memory_vip vip, output int pass_count, output int fail_count);
    $display("\n=== TEST: test_reset_during_write ===");

    vip.select_interface(SEL_FAC);

    @(posedge vip.fac_clk);
    vip.fac_wr_en      <= 1'b1;
    vip.fac_data_valid <= 1'b1;
    vip.fac_start_addr <= 32'h00000500;
    vip.fac_data       <= 32'hRESET_TEST;

    // Assert reset mid-write
    #20;
    vip.reset_n = 1'b0;
    repeat (3) @(posedge vip.mem_clk);
    vip.reset_n = 1'b1;
    vip.fac_wr_en      <= 1'b0;
    vip.fac_data_valid <= 1'b0;

    repeat (10) @(posedge vip.mem_clk);
    vip.drive_idle();
    repeat (10) @(posedge vip.mem_clk);

    if (mem_status_e'(vip.memory_status) == STATUS_IDLE) begin
        $display("[PASS] Recovered to IDLE after reset during write");
        pass_count++;
    end else begin
        $error("[FAIL] Status after reset: %0b (expected IDLE)", vip.memory_status);
        fail_count++;
    end

    // Sanity write after reset
    begin
        logic [31:0] rd;
        vip.fac_write_word(32'h00000510, 32'hAFTER_RST);
        vip.mem_read_word(32'h00000510, rd);
        if (rd === 32'hAFTER_RST) begin
            $display("[PASS] Write/read OK after reset recovery");
            pass_count++;
        end else begin
            $error("[FAIL] Post-reset write/read");
            fail_count++;
        end
    end

    $display("=== test_reset_during_write done: pass=%0d fail=%0d ===\n", pass_count, fail_count);
endtask

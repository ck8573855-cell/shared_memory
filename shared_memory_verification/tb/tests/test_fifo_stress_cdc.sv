// test_fifo_stress_cdc — fast WiFi bursts @ 120MHz to stress CDC FIFO

`timescale 1ns / 1ps

import shared_memory_pkg::*;

task automatic test_fifo_stress_cdc(shared_memory_vip vip, output int pass_count, output int fail_count);
    int i;
    logic [31:0] rd_data;
    logic [31:0] base;

    $display("\n=== TEST: test_fifo_stress_cdc ===");

    vip.select_interface(SEL_WIFI);
    base = 32'h00000600;

    // Burst of 8 WiFi 64-bit words (16 internal writes) — within FIFO depth budget per word
    for (i = 0; i < 8; i++) begin
        logic [63:0] wdata;
        wdata = {32'h6000_0000 + i, 32'h0000_0000 + i};
        vip.wifi_write_word(base + (i * 2), wdata);
    end

    for (i = 0; i < 8; i++) begin
        logic [31:0] exp_lo, exp_hi;
        exp_lo = 32'h0000_0000 + i;
        exp_hi = 32'h6000_0000 + i;

        vip.mem_read_word(base + (i * 2),     rd_data);
        if (rd_data !== exp_lo) begin
            $error("[FAIL] stress[%0d] lo: exp %0h got %0h", i, exp_lo, rd_data);
            fail_count++;
            continue;
        end

        vip.mem_read_word(base + (i * 2) + 1, rd_data);
        if (rd_data !== exp_hi) begin
            $error("[FAIL] stress[%0d] hi: exp %0h got %0h", i, exp_hi, rd_data);
            fail_count++;
            continue;
        end

        pass_count += 2;
    end

    $display("[INFO] FIFO stress completed 8 WiFi words");
    $display("=== test_fifo_stress_cdc done: pass=%0d fail=%0d ===\n", pass_count, fail_count);
endtask

// test_wifi_split — 64-bit WiFi data split into 2 sequential 32-bit locations (LE)

`timescale 1ns / 1ps

import shared_memory_pkg::*;

task automatic test_wifi_split(shared_memory_vip vip, output int pass_count, output int fail_count);
    logic [63:0] wr_data;
    logic [31:0] rd_lo, rd_hi;
    logic [31:0] base_addr;

    $display("\n=== TEST: test_wifi_split ===");

    base_addr = 32'h00000100;
    wr_data   = 64'hAABBCCDD_11223344;

    vip.select_interface(SEL_WIFI);
    vip.wifi_write_word(base_addr, wr_data);

    vip.mem_read_word(base_addr,     rd_lo);
    vip.mem_read_word(base_addr + 1, rd_hi);

    if (rd_lo === wr_data[31:0]) begin
        $display("[PASS] WiFi LE low word: %0h", rd_lo);
        pass_count++;
    end else begin
        $error("[FAIL] WiFi LE low: exp %0h got %0h", wr_data[31:0], rd_lo);
        fail_count++;
    end

    if (rd_hi === wr_data[63:32]) begin
        $display("[PASS] WiFi LE high word: %0h", rd_hi);
        pass_count++;
    end else begin
        $error("[FAIL] WiFi LE high: exp %0h got %0h", wr_data[63:32], rd_hi);
        fail_count++;
    end

    $display("=== test_wifi_split done: pass=%0d fail=%0d ===\n", pass_count, fail_count);
endtask

// test_bt_split — 96-bit BT data split into 3 sequential 32-bit locations (LE)

`timescale 1ns / 1ps

import shared_memory_pkg::*;

task automatic test_bt_split(shared_memory_vip vip, output int pass_count, output int fail_count);
    logic [95:0] wr_data;
    logic [31:0] rd0, rd1, rd2;
    logic [31:0] base_addr;

    $display("\n=== TEST: test_bt_split ===");

    base_addr = 32'h00000200;
    wr_data   = 96'h88776655_44332211_AABBCCDD;

    vip.select_interface(SEL_BT);
    vip.bt_write_word(base_addr, wr_data);

    vip.mem_read_word(base_addr,     rd0);
    vip.mem_read_word(base_addr + 1, rd1);
    vip.mem_read_word(base_addr + 2, rd2);

    if (rd0 === wr_data[31:0]) begin
        $display("[PASS] BT word0: %0h", rd0);
        pass_count++;
    end else begin
        $error("[FAIL] BT word0: exp %0h got %0h", wr_data[31:0], rd0);
        fail_count++;
    end

    if (rd1 === wr_data[63:32]) begin
        $display("[PASS] BT word1: %0h", rd1);
        pass_count++;
    end else begin
        $error("[FAIL] BT word1: exp %0h got %0h", wr_data[63:32], rd1);
        fail_count++;
    end

    if (rd2 === wr_data[95:64]) begin
        $display("[PASS] BT word2: %0h", rd2);
        pass_count++;
    end else begin
        $error("[FAIL] BT word2: exp %0h got %0h", wr_data[95:64], rd2);
        fail_count++;
    end

    $display("=== test_bt_split done: pass=%0d fail=%0d ===\n", pass_count, fail_count);
endtask

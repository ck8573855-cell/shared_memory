// test_interface_switch — toggle interface_select; non-selected writes blocked

`timescale 1ns / 1ps

import shared_memory_pkg::*;

task automatic test_interface_switch(shared_memory_vip vip, output int pass_count, output int fail_count);
    logic [31:0] rd_data;

    $display("\n=== TEST: test_interface_switch ===");

    // FAC selected — write should succeed
    vip.select_interface(SEL_FAC);
    vip.fac_write_word(32'h00000300, 32'hFAC00001);
    vip.mem_read_word(32'h00000300, rd_data);

    if (rd_data === 32'hFAC00001) begin
        $display("[PASS] FAC write while selected");
        pass_count++;
    end else begin
        $error("[FAIL] FAC write while selected");
        fail_count++;
    end

    // Switch to WiFi — FAC write should not land (write_error path)
    vip.select_interface(SEL_WIFI);
    @(posedge vip.fac_clk);
    vip.fac_wr_en      <= 1'b1;
    vip.fac_data_valid <= 1'b1;
    vip.fac_start_addr <= 32'h00000304;
    vip.fac_data       <= 32'hBAD00002;
    @(posedge vip.fac_clk);
    vip.fac_wr_en      <= 1'b0;
    vip.fac_data_valid <= 1'b0;
    repeat (30) @(posedge vip.mem_clk);

    vip.mem_read_word(32'h00000304, rd_data);
    if (rd_data !== 32'hBAD00002) begin
        $display("[PASS] FAC blocked after switch to WiFi (addr unchanged)");
        pass_count++;
    end else begin
        $error("[FAIL] FAC write went through while WiFi selected");
        fail_count++;
    end

    // WiFi write should work
    vip.wifi_write_word(32'h00000310, 64'h00000002_00000001);
    vip.mem_read_word(32'h00000310, rd_data);
    if (rd_data === 32'h00000001) begin
        $display("[PASS] WiFi write after switch");
        pass_count++;
    end else begin
        $error("[FAIL] WiFi write after switch");
        fail_count++;
    end

    $display("=== test_interface_switch done: pass=%0d fail=%0d ===\n", pass_count, fail_count);
endtask

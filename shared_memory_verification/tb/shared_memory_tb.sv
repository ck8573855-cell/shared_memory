// Shared Memory Block — top-level testbench
// Verification Plan: Chani Kraus and Shira Lang, 08/06/2026

`timescale 1ns / 1ps

import shared_memory_pkg::*;
import agent_pkg::*;

`include "tests/test_sanity_fac.sv"
`include "tests/test_wifi_split.sv"
`include "tests/test_bt_split.sv"
`include "tests/test_interface_switch.sv"
`include "tests/test_simultaneous_rw.sv"
`include "tests/test_reset_during_write.sv"
`include "tests/test_fifo_stress_cdc.sv"

module shared_memory_tb;

    shared_memory_vip vip();

    // Checker event taps
    logic wifi_wr_event;
    logic bt_wr_event;
    logic [31:0] wifi_evt_addr;
    logic [63:0] wifi_evt_data;
    logic [31:0] bt_evt_addr;
    logic [95:0] bt_evt_data;

    logic fac_write_error;
    logic wifi_write_error;
    logic bt_write_error;

    shared_memory dut (
        .reset_n          (vip.reset_n),
        .fac_clk          (vip.fac_clk),
        .fac_wr_en        (vip.fac_wr_en),
        .fac_data_valid   (vip.fac_data_valid),
        .fac_start_addr   (vip.fac_start_addr),
        .fac_data         (vip.fac_data),
        .fac_ready        (vip.fac_ready),
        .wifi_clk         (vip.wifi_clk),
        .wifi_wr_en       (vip.wifi_wr_en),
        .wifi_data_valid  (vip.wifi_data_valid),
        .wifi_start_addr  (vip.wifi_start_addr),
        .wifi_data        (vip.wifi_data),
        .wifi_ready       (vip.wifi_ready),
        .bt_clk           (vip.bt_clk),
        .bt_wr_en         (vip.bt_wr_en),
        .bt_data_valid    (vip.bt_data_valid),
        .bt_start_addr    (vip.bt_start_addr),
        .bt_data          (vip.bt_data),
        .bt_ready         (vip.bt_ready),
        .mem_clk          (vip.mem_clk),
        .o_rd_en          (vip.o_rd_en),
        .o_addr           (vip.o_addr),
        .o_data           (vip.o_data),
        .o_data_valid     (vip.o_data_valid),
        .o_ready          (vip.o_ready),
        .interface_select (vip.interface_select),
        .memory_status    (vip.memory_status)
    );

    shared_memory_checkers u_checkers (
        .mem_clk          (vip.mem_clk),
        .reset_n          (vip.reset_n),
        .memory_status    (vip.memory_status),
        .fac_write_error  (fac_write_error),
        .wifi_write_error (wifi_write_error),
        .bt_write_error   (bt_write_error),
        .wifi_wr_event    (wifi_wr_event),
        .wifi_start_addr  (wifi_evt_addr),
        .wifi_data        (wifi_evt_data),
        .bt_wr_event      (bt_wr_event),
        .bt_start_addr    (bt_evt_addr),
        .bt_data          (bt_evt_data)
    );

    // Tap WiFi/BT write events for checkers
    always @(posedge vip.wifi_clk) begin
        wifi_wr_event <= vip.wifi_wr_en && vip.wifi_data_valid && vip.wifi_ready;
        if (vip.wifi_wr_en && vip.wifi_data_valid && vip.wifi_ready) begin
            wifi_evt_addr <= vip.wifi_start_addr;
            wifi_evt_data <= vip.wifi_data;
        end
    end

    always @(posedge vip.bt_clk) begin
        bt_wr_event <= vip.bt_wr_en && vip.bt_data_valid && vip.bt_ready;
        if (vip.bt_wr_en && vip.bt_data_valid && vip.bt_ready) begin
            bt_evt_addr <= vip.bt_start_addr;
            bt_evt_data <= vip.bt_data;
        end
    end

    string test_name;
    int pass_count;
    int fail_count;
    verification_env env;

    initial begin
        $display("========================================");
        $display(" Shared Memory Block Verification TB");
        $display(" Agents: FAC, WiFi, BT, Read + Env");
        $display("========================================");

        env = new(vip);
        env.run_monitors();

        vip.reset_n = 1'b0;
        vip.drive_idle();

        if (!$value$plusargs("TEST=%s", test_name))
            test_name = "sanity_fac";

        repeat (5) @(posedge vip.mem_clk);
        vip.reset_n = 1'b1;
        repeat (5) @(posedge vip.mem_clk);

        pass_count = 0;
        fail_count = 0;

        case (test_name)
            "sanity_fac":       test_sanity_fac(env, pass_count, fail_count);
            "wifi_split":       test_wifi_split(vip, pass_count, fail_count);
            "bt_split":         test_bt_split(vip, pass_count, fail_count);
            "interface_switch": test_interface_switch(vip, pass_count, fail_count);
            "simultaneous_rw":  test_simultaneous_rw(vip, pass_count, fail_count);
            "reset_during_write": test_reset_during_write(vip, pass_count, fail_count);
            "fifo_stress_cdc":  test_fifo_stress_cdc(vip, pass_count, fail_count);
            "regression": begin
                test_sanity_fac(env, pass_count, fail_count);
                test_wifi_split(vip, pass_count, fail_count);
                test_bt_split(vip, pass_count, fail_count);
                test_interface_switch(vip, pass_count, fail_count);
                test_simultaneous_rw(vip, pass_count, fail_count);
                test_reset_during_write(vip, pass_count, fail_count);
                test_fifo_stress_cdc(vip, pass_count, fail_count);
            end
            default: begin
                $error("Unknown test: %s", test_name);
                fail_count++;
            end
        endcase

        $display("========================================");
        $display(" RESULT: PASS=%0d  FAIL=%0d  TEST=%s", pass_count, fail_count, test_name);
        $display("========================================");

        if (fail_count == 0)
            $display("*** ALL CHECKS PASSED ***");
        else
            $display("*** %0d CHECK(S) FAILED ***", fail_count);

        #100;
        $finish;
    end

    initial begin
        $dumpfile("shared_memory.vcd");
        $dumpvars(0, shared_memory_tb);
    end

endmodule

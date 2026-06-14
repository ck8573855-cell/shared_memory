// Verification VIP — clock generation and bus tasks for Shared Memory DUT

`timescale 1ns / 1ps

import shared_memory_pkg::*;

interface shared_memory_vip;
    logic reset_n;
    // Clocks
    logic fac_clk;
    logic wifi_clk;
    logic bt_clk;
    logic mem_clk;

    // FAC
    logic        fac_wr_en;
    logic        fac_data_valid;
    logic [31:0] fac_start_addr;
    logic [31:0] fac_data;
    logic        fac_ready;

    // WiFi
    logic        wifi_wr_en;
    logic        wifi_data_valid;
    logic [31:0] wifi_start_addr;
    logic [63:0] wifi_data;
    logic        wifi_ready;

    // BT
    logic        bt_wr_en;
    logic        bt_data_valid;
    logic [31:0] bt_start_addr;
    logic [95:0] bt_data;
    logic        bt_ready;

    // Read
    logic        o_rd_en;
    logic [31:0] o_addr;
    logic [31:0] o_data;
    logic        o_data_valid;
    logic        o_ready;

    // Control
    logic [1:0]  interface_select;
    logic [1:0]  memory_status;

    // Clock periods (ns)
    localparam real FAC_PERIOD  = 12.5;   // 80 MHz
    localparam real WIFI_PERIOD = 8.333;  // 120 MHz
    localparam real BT_PERIOD   = 35.714; // 28 MHz
    localparam real MEM_PERIOD  = 12.5;   // 80 MHz

    initial begin
        fac_clk  = 1'b0;
        wifi_clk = 1'b0;
        bt_clk   = 1'b0;
        mem_clk  = 1'b0;
        forever #(FAC_PERIOD / 2)  fac_clk  = ~fac_clk;
        forever #(WIFI_PERIOD / 2) wifi_clk = ~wifi_clk;
        forever #(BT_PERIOD / 2)   bt_clk   = ~bt_clk;
        forever #(MEM_PERIOD / 2)  mem_clk  = ~mem_clk;
    end

    task automatic drive_idle();
        fac_wr_en         = 1'b0;
        fac_data_valid    = 1'b0;
        fac_start_addr    = '0;
        fac_data          = '0;
        wifi_wr_en        = 1'b0;
        wifi_data_valid   = 1'b0;
        wifi_start_addr   = '0;
        wifi_data         = '0;
        bt_wr_en          = 1'b0;
        bt_data_valid     = 1'b0;
        bt_start_addr     = '0;
        bt_data           = '0;
        o_rd_en           = 1'b0;
        o_addr            = '0;
        interface_select  = SEL_FAC;
    endtask

    task automatic select_interface(input sel_e sel);
        @(posedge mem_clk);
        interface_select <= sel;
        repeat (4) @(posedge mem_clk);
    endtask

    task automatic wait_status(input mem_status_e expected, input int timeout_cycles = 200);
        int count;
        count = 0;
        while (mem_status_e'(memory_status) != expected) begin
            @(posedge mem_clk);
            count++;
            if (count >= timeout_cycles)
                $error("[VIP] Timeout waiting for status %0s (got %0b)", expected.name(), memory_status);
        end
    endtask

    task automatic wait_idle(input int timeout_cycles = 500);
        wait_status(STATUS_IDLE, timeout_cycles);
    endtask

    task automatic fac_write_word(input logic [31:0] addr, input logic [31:0] data);
        @(posedge fac_clk);
        wait (fac_ready);
        fac_wr_en      <= 1'b1;
        fac_data_valid <= 1'b1;
        fac_start_addr <= addr;
        fac_data       <= data;
        @(posedge fac_clk);
        fac_wr_en      <= 1'b0;
        fac_data_valid <= 1'b0;
        repeat (20) @(posedge mem_clk);
    endtask

    task automatic fac_write_burst(input logic [31:0] start_addr, input logic [31:0] data [], input int n);
        int i;
        for (i = 0; i < n; i++)
            fac_write_word(start_addr + i, data[i]);
        wait_idle();
    endtask

    task automatic wifi_write_word(input logic [31:0] addr, input logic [63:0] data);
        @(posedge wifi_clk);
        wait (wifi_ready);
        wifi_wr_en      <= 1'b1;
        wifi_data_valid <= 1'b1;
        wifi_start_addr <= addr;
        wifi_data       <= data;
        @(posedge wifi_clk);
        wifi_wr_en      <= 1'b0;
        wifi_data_valid <= 1'b0;
        repeat (30) @(posedge mem_clk);
        wait_idle();
    endtask

    task automatic bt_write_word(input logic [31:0] addr, input logic [95:0] data);
        @(posedge bt_clk);
        wait (bt_ready);
        bt_wr_en      <= 1'b1;
        bt_data_valid <= 1'b1;
        bt_start_addr <= addr;
        bt_data       <= data;
        @(posedge bt_clk);
        bt_wr_en      <= 1'b0;
        bt_data_valid <= 1'b0;
        repeat (40) @(posedge mem_clk);
        wait_idle();
    endtask

    task automatic mem_read_word(input logic [31:0] addr, output logic [31:0] data);
        @(posedge mem_clk);
        wait (o_ready);
        o_rd_en <= 1'b1;
        o_addr  <= addr;
        @(posedge mem_clk);
        o_rd_en <= 1'b0;
        @(posedge mem_clk);
        wait (o_data_valid);
        data = o_data;
        @(posedge mem_clk);
    endtask

    task automatic mem_read_burst(input logic [31:0] start_addr, output logic [31:0] data [], input int n);
        int i;
        @(posedge mem_clk);
        wait (o_ready);
        for (i = 0; i < n; i++) begin
            o_rd_en <= 1'b1;
            o_addr  <= start_addr + i;
            @(posedge mem_clk);
        end
        o_rd_en <= 1'b0;
        repeat (2) @(posedge mem_clk);
        for (i = 0; i < n; i++) begin
            wait (o_data_valid);
            data[i] = o_data;
            @(posedge mem_clk);
        end
    endtask

    task automatic assert_reset(input int hold_cycles = 5);
        reset_n = 1'b0;
        repeat (hold_cycles) @(posedge mem_clk);
        reset_n = 1'b1;
        repeat (5) @(posedge mem_clk);
    endtask

endinterface

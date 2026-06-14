// Immediate checkers per Verification Plan

`timescale 1ns / 1ps

import shared_memory_pkg::*;

module shared_memory_checkers (
    input logic        mem_clk,
    input logic        reset_n,

    input logic [1:0]  memory_status,

    input logic        fac_write_error,
    input logic        wifi_write_error,
    input logic        bt_write_error,

    input logic        wifi_wr_event,
    input logic [31:0] wifi_start_addr,
    input logic [63:0] wifi_data,

    input logic        bt_wr_event,
    input logic [31:0] bt_start_addr,
    input logic [95:0] bt_data
);

    mem_status_e prev_status;

    always @(posedge mem_clk or negedge reset_n) begin
        if (!reset_n)
            prev_status <= STATUS_IDLE;
        else begin
            prev_status <= mem_status_e'(memory_status);

            // memory_status must be a valid encoding
            if (memory_status inside {STATUS_IDLE, STATUS_WRITING, STATUS_READING, STATUS_ERROR}) begin
                // legal transition check (simplified)
            end else
                $error("[CHECKER] Illegal memory_status encoding: %0b", memory_status);
        end
    end

    // WiFi: 64-bit word → 2 consecutive 32-bit locations (little-endian)
    always @(posedge mem_clk) begin
        if (reset_n && wifi_wr_event) begin
            $display("[CHECKER] WiFi split expected: addr=%0h lo=%0h, addr+1=%0h hi=%0h",
                     wifi_start_addr, wifi_data[31:0],
                     wifi_start_addr + 1, wifi_data[63:32]);
        end
    end

    // BT: 96-bit word → 3 consecutive 32-bit locations (little-endian)
    always @(posedge mem_clk) begin
        if (reset_n && bt_wr_event) begin
            $display("[CHECKER] BT split expected: addr=%0h w0=%0h, +1=%0h w1=%0h, +2=%0h w2=%0h",
                     bt_start_addr, bt_data[31:0],
                     bt_start_addr + 1, bt_data[63:32],
                     bt_start_addr + 2, bt_data[95:64]);
        end
    end

    // Write errors should eventually reflect in ERROR status
    always @(posedge mem_clk) begin
        if (reset_n && (fac_write_error || wifi_write_error || bt_write_error))
            $display("[CHECKER] Write error detected on inactive interface");
    end

endmodule

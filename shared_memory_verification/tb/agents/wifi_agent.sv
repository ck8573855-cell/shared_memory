// WiFi Write Agent — driver + monitor for Interface 2 @ 120MHz (64-bit split)

`timescale 1ns / 1ps

import shared_memory_pkg::*;
import agent_pkg::*;

class wifi_agent;
    virtual shared_memory_vip vif;
    int txn_count;

    function new(virtual shared_memory_vip vif);
        this.vif = vif;
        this.txn_count = 0;
    endfunction

    task write_word(input logic [31:0] addr, input logic [63:0] data);
        wifi_txn_t txn;
        txn.addr = addr;
        txn.data = data;

        @(posedge vif.wifi_clk);
        wait (vif.wifi_ready);
        vif.wifi_wr_en      <= 1'b1;
        vif.wifi_data_valid <= 1'b1;
        vif.wifi_start_addr <= addr;
        vif.wifi_data       <= data;
        @(posedge vif.wifi_clk);
        vif.wifi_wr_en      <= 1'b0;
        vif.wifi_data_valid <= 1'b0;

        txn_count++;
        $display("[WIFI_AGENT] TX #%0d: addr=%0h data=%0h (expect 2 LE beats)", txn_count, addr, data);
        repeat (30) @(posedge vif.mem_clk);
    endtask

    task monitor_split(input logic [31:0] addr, input logic [63:0] data);
        $display("[WIFI_AGENT] Split check: [%0h]=%0h [%0h]=%0h",
                 addr, data[31:0], addr + 1, data[63:32]);
    endtask

endclass

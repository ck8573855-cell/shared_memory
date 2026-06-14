// Read Port Agent — driver + monitor for output interface @ 80MHz

`timescale 1ns / 1ps

import shared_memory_pkg::*;
import agent_pkg::*;

class read_agent;
    virtual shared_memory_vip vif;
    int txn_count;

    function new(virtual shared_memory_vip vif);
        this.vif = vif;
        this.txn_count = 0;
    endfunction

    task read_word(input logic [31:0] addr, output logic [31:0] data);
        read_txn_t txn;
        txn.addr = addr;

        @(posedge vif.mem_clk);
        wait (vif.o_ready);
        vif.o_rd_en <= 1'b1;
        vif.o_addr  <= addr;
        @(posedge vif.mem_clk);
        vif.o_rd_en <= 1'b0;
        @(posedge vif.mem_clk);
        wait (vif.o_data_valid);
        data = vif.o_data;
        txn.data = data;

        txn_count++;
        $display("[READ_AGENT] RX #%0d: addr=%0h data=%0h", txn_count, addr, data);
        @(posedge vif.mem_clk);
    endtask

    task read_burst(input logic [31:0] start_addr, output logic [31:0] data[], input int n);
        int i;
        for (i = 0; i < n; i++)
            read_word(start_addr + i, data[i]);
    endtask

    task monitor_status();
        mem_status_e prev;
        prev = STATUS_IDLE;
        forever @(posedge vif.mem_clk) begin
            if (mem_status_e'(vif.memory_status) != prev) begin
                $display("[READ_AGENT] memory_status: %s -> %s",
                         prev.name(), mem_status_e'(vif.memory_status).name());
                prev = mem_status_e'(vif.memory_status);
            end
        end
    endtask

endclass

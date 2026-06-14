// FAC Write Agent — driver + monitor for Interface 1 @ 80MHz

`timescale 1ns / 1ps

import shared_memory_pkg::*;
import agent_pkg::*;

class fac_agent;
    virtual shared_memory_vip vif;
    int txn_count;

    function new(virtual shared_memory_vip vif);
        this.vif = vif;
        this.txn_count = 0;
    endfunction

    task write_word(input logic [31:0] addr, input logic [31:0] data);
        fac_txn_t txn;
        txn.addr = addr;
        txn.data = data;

        @(posedge vif.fac_clk);
        wait (vif.fac_ready);
        vif.fac_wr_en      <= 1'b1;
        vif.fac_data_valid <= 1'b1;
        vif.fac_start_addr <= addr;
        vif.fac_data       <= data;
        @(posedge vif.fac_clk);
        vif.fac_wr_en      <= 1'b0;
        vif.fac_data_valid <= 1'b0;

        txn_count++;
        $display("[FAC_AGENT] TX #%0d: addr=%0h data=%0h", txn_count, addr, data);
        repeat (20) @(posedge vif.mem_clk);
    endtask

    task write_burst(input logic [31:0] start_addr, input logic [31:0] data[], input int n);
        int i;
        for (i = 0; i < n; i++)
            write_word(start_addr + i, data[i]);
    endtask

    task monitor_ready();
        forever @(posedge vif.fac_clk) begin
            if (vif.fac_wr_en && vif.fac_data_valid && !vif.fac_ready)
                $warning("[FAC_AGENT] Write attempted while not ready");
        end
    endtask

endclass
